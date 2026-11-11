#!/usr/bin/env python3
"""Sync Sundo canonical skills, rules, and MCP config to local AI tools."""

from __future__ import annotations

import argparse
import json
import os
import shutil
import sys
from datetime import datetime
from pathlib import Path

from adapters import (
    adapter_cursor_plugin,
    adapter_managed_markdown,
    adapter_plain_files,
    filter_rules_for_tool,
    parse_rule,
)

SCRIPT_DIR = Path(__file__).resolve().parent
CENTRAL_DIR = SCRIPT_DIR.parent.parent.parent
SUNDO_CONFIG_PATH = CENTRAL_DIR / "sundo.config.json"
CENTRAL_MCP_PATH = CENTRAL_DIR / "mcp_config.json"
# Optional, gitignored, machine-local file. Lets a user keep real secrets
# (e.g. GITHUB_PERSONAL_ACCESS_TOKEN) out of the git-tracked mcp_config.json
# while still having them synced to every tool. See README "Adding an MCP
# server" / troubleshooting for the override format.
CENTRAL_MCP_LOCAL_PATH = CENTRAL_DIR / "mcp_config.local.json"
# Generated, gitignored materialization of central + local override. This is
# the file each tool actually gets symlinked to, so the git-tracked
# mcp_config.json never has to contain real secret values.
CENTRAL_MCP_EFFECTIVE_PATH = CENTRAL_DIR / ".mcp_config.effective.json"
CENTRAL_SKILLS_PATH = CENTRAL_DIR / "skills"
CENTRAL_RULES_PATH = CENTRAL_DIR / "rules"
# Deliberately kept outside ~/.config/ai-agents: that path is a symlink managed
# by Sundo and (on a machine where the hub points at a git clone) resolves
# straight into the repository's working tree. Backups written there would
# physically live inside the repo (gitignored, but still on disk in a
# tracked working tree), which is how a plaintext secret ended up sitting in
# backups/ after a past MCP merge. ~/.sundo-backups is never part of any
# Sundo-managed symlink chain.
BACKUP_DIR = Path.home() / ".sundo-backups"


def expand_path(value: str | None) -> Path | None:
    if value is None:
        return None
    return Path(value).expanduser()


def load_sundo_config() -> dict:
    if not SUNDO_CONFIG_PATH.is_file():
        raise FileNotFoundError(f"Sundo config not found: {SUNDO_CONFIG_PATH}")
    with open(SUNDO_CONFIG_PATH, encoding="utf-8") as f:
        return json.load(f)


def load_canonical_rules() -> list[dict]:
    if not CENTRAL_RULES_PATH.is_dir():
        return []
    rules: list[dict] = []
    for path in sorted(CENTRAL_RULES_PATH.glob("*.md")):
        rules.append(parse_rule(path))
    return rules


def setup_central_dirs(dry_run: bool) -> None:
    if dry_run:
        return
    CENTRAL_DIR.mkdir(parents=True, exist_ok=True)
    CENTRAL_SKILLS_PATH.mkdir(parents=True, exist_ok=True)
    if not CENTRAL_MCP_PATH.exists():
        CENTRAL_MCP_PATH.write_text(
            json.dumps({"mcpServers": {}}, indent=2) + "\n", encoding="utf-8"
        )
        print(f"Initialized central MCP configuration at: {CENTRAL_MCP_PATH}")
    else:
        print(f"Using existing central configuration at: {CENTRAL_MCP_PATH}")


def backup_path(path: Path, dry_run: bool) -> None:
    if dry_run or not path.exists():
        return

    timestamp = datetime.now().strftime("%Y%m%d_%H%M%S")
    dest_dir = BACKUP_DIR / timestamp
    dest_dir.mkdir(parents=True, exist_ok=True)

    print(f"Creating backup of {path} at {dest_dir}...")
    if path.is_file():
        shutil.copy2(path, dest_dir / path.name)
    elif path.is_dir():
        shutil.copytree(path, dest_dir / path.name, symlinks=True, dirs_exist_ok=True)


def merge_mcp_configs(source_path: Path, dest_path: Path, dry_run: bool) -> int:
    """Merge tool mcpServers into the central file. Returns count of newly merged servers."""
    if not source_path.exists() or source_path.stat().st_size == 0:
        return 0

    try:
        with open(source_path, encoding="utf-8") as f:
            source_data = json.load(f)
    except Exception as exc:
        print(f"Warning: Could not read source MCP config at {source_path}: {exc}")
        return 0

    try:
        with open(dest_path, encoding="utf-8") as f:
            dest_data = json.load(f)
    except Exception as exc:
        print(f"Warning: Could not read destination MCP config at {dest_path}: {exc}")
        dest_data = {"mcpServers": {}}

    source_servers = source_data.get("mcpServers", {})
    dest_servers = dest_data.setdefault("mcpServers", {})

    merged_count = 0
    for server_name, server_config in source_servers.items():
        if server_name not in dest_servers:
            dest_servers[server_name] = server_config
            merged_count += 1
            print(f"Merged MCP server definition: '{server_name}'")
        else:
            print(
                f"MCP Server '{server_name}' already exists in central configuration. Skipping conflict."
            )

    if merged_count and not dry_run:
        dest_path.write_text(json.dumps(dest_data, indent=2) + "\n", encoding="utf-8")
        print(f"Saved merged configuration to: {dest_path}")

    return merged_count


def deep_merge(base: dict, override: dict) -> dict:
    """Recursively merge override into base. Override wins on scalar/list
    conflicts; dicts are merged key by key so, for example, a single env var
    in mcp_config.local.json can override just that key without having to
    repeat the rest of a server's definition."""
    result = dict(base)
    for key, value in override.items():
        if (
            key in result
            and isinstance(result[key], dict)
            and isinstance(value, dict)
        ):
            result[key] = deep_merge(result[key], value)
        else:
            result[key] = value
    return result


def build_effective_mcp_config(dry_run: bool) -> Path:
    """Merge the gitignored local MCP override (if present) on top of the
    git-tracked central MCP config, and materialize the result. Tools are
    symlinked to the materialized file rather than to mcp_config.json
    directly, so real secrets never have to be written into a tracked file.
    """
    try:
        with open(CENTRAL_MCP_PATH, encoding="utf-8") as f:
            effective = json.load(f)
    except Exception as exc:
        print(f"Warning: Could not read central MCP config at {CENTRAL_MCP_PATH}: {exc}")
        effective = {"mcpServers": {}}

    if CENTRAL_MCP_LOCAL_PATH.is_file():
        try:
            with open(CENTRAL_MCP_LOCAL_PATH, encoding="utf-8") as f:
                local_override = json.load(f)
            effective = deep_merge(effective, local_override)
            print(f"Applied local MCP override: {CENTRAL_MCP_LOCAL_PATH}")
        except Exception as exc:
            print(
                f"Warning: Could not read local MCP override at "
                f"{CENTRAL_MCP_LOCAL_PATH}: {exc}"
            )

    if not dry_run:
        CENTRAL_MCP_EFFECTIVE_PATH.write_text(
            json.dumps(effective, indent=2) + "\n", encoding="utf-8"
        )

    return CENTRAL_MCP_EFFECTIVE_PATH


def create_symlink(source_path: Path, target_path: Path, dry_run: bool) -> None:
    """Replace target_path with a symlink pointing to source_path."""
    if target_path.is_symlink():
        target_path.unlink()
    elif target_path.exists():
        backup_path(target_path, dry_run)
        if target_path.is_dir():
            if not dry_run:
                shutil.rmtree(target_path)
        else:
            if not dry_run:
                target_path.unlink()

    if dry_run:
        print(f"[dry-run] Would link: {target_path} -> {source_path}")
        return

    target_path.parent.mkdir(parents=True, exist_ok=True)
    target_path.symlink_to(source_path)
    print(f"Linked: {target_path} -> {source_path}")


def sync_skill_symlink(source: Path, target: Path, dry_run: bool) -> bool:
    """Create or refresh a per-skill symlink. Returns True if linked or refreshed."""
    if not source.is_dir():
        return False

    try:
        if target.exists() and target.resolve() == source.resolve():
            return True
    except OSError:
        pass

    if target.is_symlink():
        if target.resolve() == source.resolve():
            if dry_run:
                print(f"[dry-run] Would refresh skill symlink: {target}")
            else:
                target.unlink()
                target.symlink_to(source)
                print(f"Refreshed skill symlink: {target} -> {source}")
            return True
        backup_path(target, dry_run)
        if not dry_run:
            target.unlink()
    elif target.exists():
        backup_path(target, dry_run)
        if target.is_dir():
            if not dry_run:
                shutil.rmtree(target)
        else:
            if not dry_run:
                target.unlink()

    if dry_run:
        print(f"[dry-run] Would link skill: {target} -> {source}")
        return True

    target.parent.mkdir(parents=True, exist_ok=True)
    target.symlink_to(source)
    print(f"Linked skill: {target} -> {source}")
    return True


def sync_skills(
    tool_id: str, skills_dir: Path | None, dry_run: bool
) -> int:
    if skills_dir is None:
        return 0

    if skills_dir.is_symlink():
        print(
            f"  ERROR [{tool_id}]: skills_dir is a legacy whole-directory symlink "
            f"({skills_dir}). Remove it (uninstall-sundo.sh) and re-run setup."
        )
        return 0

    if dry_run:
        print(f"[dry-run] Would ensure skills directory exists: {skills_dir}")
    else:
        skills_dir.mkdir(parents=True, exist_ok=True)

    if not CENTRAL_SKILLS_PATH.is_dir():
        return 0

    linked = 0
    for skill_path in sorted(CENTRAL_SKILLS_PATH.iterdir()):
        if not skill_path.is_dir():
            continue
        target = skills_dir / skill_path.name
        if sync_skill_symlink(skill_path, target, dry_run):
            linked += 1
    prune_stale_skill_symlinks(tool_id, skills_dir, dry_run)
    return linked


def prune_stale_skill_symlinks(tool_id: str, skills_dir: Path, dry_run: bool) -> None:
    """Remove broken symlinks that point into the hub's skills folder.

    A skill renamed or deleted in the hub leaves its old link behind in every
    tool. Only links whose target is inside CENTRAL_SKILLS_PATH and no longer
    exists are removed; anything else (real folders, links elsewhere) is kept.
    """
    if not skills_dir.is_dir():
        return
    central = CENTRAL_SKILLS_PATH.resolve()
    for entry in sorted(skills_dir.iterdir()):
        if not entry.is_symlink() or entry.exists():
            continue
        raw = Path(os.readlink(entry))
        target = raw if raw.is_absolute() else (entry.parent / raw)
        try:
            target.resolve(strict=False).relative_to(central)
        except ValueError:
            continue
        if dry_run:
            print(f"[dry-run] [{tool_id}] Would remove stale skill link: {entry}")
        else:
            entry.unlink()
            print(f"  [{tool_id}] Removed stale skill link: {entry.name}")


def sync_mcp(mcp_file: Path | None, dry_run: bool) -> tuple[int, bool]:
    """Merge tool MCP into central, apply local override, and symlink.
    Returns (merged_count, linked)."""
    if mcp_file is None:
        return 0, False

    effective_path = build_effective_mcp_config(dry_run)

    if mcp_file.is_symlink() and mcp_file.resolve() == effective_path.resolve():
        print(f"  MCP: Already linked correctly ({mcp_file.resolve()})")
        return 0, False

    merged = 0
    if mcp_file.exists() and not mcp_file.is_symlink():
        merged = merge_mcp_configs(mcp_file, CENTRAL_MCP_PATH, dry_run)
        if merged and not dry_run:
            effective_path = build_effective_mcp_config(dry_run)

    create_symlink(effective_path, mcp_file, dry_run)
    return merged, True


def sync_rules(
    tool_id: str,
    adapter_name: str | None,
    rules_target: Path | None,
    all_rules: list[dict],
    dry_run: bool,
) -> int:
    if not adapter_name or rules_target is None:
        return 0

    tool_rules = filter_rules_for_tool(all_rules, tool_id)
    if dry_run:
        print(
            f"[dry-run] Would render {len(tool_rules)} rule(s) via {adapter_name} -> {rules_target}"
        )
        return len(tool_rules)

    if adapter_name == "managed_markdown":
        adapter_managed_markdown(tool_rules, rules_target)
    elif adapter_name == "plain_files":
        manifest_path = rules_target / ".sundo-manifest.json"
        adapter_plain_files(tool_rules, rules_target, manifest_path)
    elif adapter_name == "cursor_plugin":
        adapter_cursor_plugin(tool_rules, rules_target)
    else:
        print(f"Warning: Unknown rules_adapter '{adapter_name}' for tool '{tool_id}'. Skipping.")
        return 0

    print(f"  Rules: Rendered {len(tool_rules)} rule(s) via {adapter_name} -> {rules_target}")
    return len(tool_rules)


def run_linker(dry_run: bool = False, only: str | None = None) -> dict[str, dict[str, int]]:
    do_skills = only in (None, "skills")
    do_rules = only in (None, "rules")
    do_mcp = only in (None, "mcp")

    setup_central_dirs(dry_run)
    config = load_sundo_config()
    all_rules = load_canonical_rules() if do_rules else []

    summary: dict[str, dict[str, int]] = {}
    failed_tools: list[str] = []
    print("-" * 50)

    for tool_id, tool_cfg in config.get("tools", {}).items():
        if not tool_cfg.get("enabled", True):
            print(f"[Skip] {tool_id} is disabled in sundo.config.json.")
            continue

        base_dir = expand_path(tool_cfg.get("base_dir"))
        if base_dir is None or not base_dir.exists():
            print(
                f"[Skip] {tool_id} not detected (base dir {base_dir} does not exist)."
            )
            continue

        print(f"[Configuring] {tool_id}...")
        counts = {"skills": 0, "rules": 0, "mcp_merged": 0, "mcp_linked": 0}

        skills_dir = expand_path(tool_cfg.get("skills_dir"))
        mcp_file = expand_path(tool_cfg.get("mcp_file"))
        rules_adapter = tool_cfg.get("rules_adapter")
        rules_target = expand_path(tool_cfg.get("rules_target"))

        if do_skills:
            counts["skills"] = sync_skills(tool_id, skills_dir, dry_run)

        if do_mcp:
            merged, linked = sync_mcp(mcp_file, dry_run)
            counts["mcp_merged"] = merged
            counts["mcp_linked"] = 1 if linked else 0

        if do_rules:
            try:
                counts["rules"] = sync_rules(
                    tool_id, rules_adapter, rules_target, all_rules, dry_run
                )
            except (ValueError, FileNotFoundError) as exc:
                failed_tools.append(tool_id)
                print(
                    f"[Error] {tool_id}: rules sync failed, skipping this tool "
                    f"and continuing with the rest: {exc}",
                    file=sys.stderr,
                )
                summary[tool_id] = counts
                print("-" * 50)
                continue

        summary[tool_id] = counts
        print(f"[Success] {tool_id} configured.")
        print("-" * 50)

    print("\n=== Sync summary ===")
    for tool_id, counts in summary.items():
        print(
            f"  {tool_id}: skills={counts['skills']}, "
            f"rules={counts['rules']}, "
            f"mcp_merged={counts['mcp_merged']}, "
            f"mcp_linked={counts['mcp_linked']}"
        )
    if dry_run:
        print("(dry-run: no files were modified)")

    if failed_tools:
        print(
            f"\n❌ Rules sync failed for: {', '.join(failed_tools)}. "
            "All other tools were still processed; see errors above.",
            file=sys.stderr,
        )
        sys.exit(1)

    return summary


def main() -> None:
    parser = argparse.ArgumentParser(
        description="Sync Sundo skills, rules, and MCP configuration to local AI tools."
    )
    parser.add_argument(
        "--dry-run",
        action="store_true",
        help="Print planned actions without writing files or creating symlinks.",
    )
    parser.add_argument(
        "--only",
        choices=("skills", "rules", "mcp"),
        default=None,
        help="Run only one sync phase (skills, rules, or mcp).",
    )
    args = parser.parse_args()

    try:
        run_linker(dry_run=args.dry_run, only=args.only)
    except (FileNotFoundError, ValueError) as exc:
        print(f"Error: {exc}", file=sys.stderr)
        sys.exit(1)


if __name__ == "__main__":
    main()
