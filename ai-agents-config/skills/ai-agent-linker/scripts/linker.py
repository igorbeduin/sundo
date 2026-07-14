#!/usr/bin/env python3
import os
import sys
import json
import shutil
from datetime import datetime
from pathlib import Path

# Paths
CENTRAL_BASE = Path.home() / ".config" / "ai-agents"
CENTRAL_DIR = CENTRAL_BASE / "ai-agents-config"
CENTRAL_CONFIG_PATH = CENTRAL_DIR / "mcp_config.json"
CENTRAL_SKILLS_PATH = CENTRAL_DIR / "skills"
BACKUP_DIR = CENTRAL_BASE / "backups"

# Configuration targets
TARGETS = {
    "Antigravity": {
        "config_path": Path.home() / ".gemini" / "config" / "mcp_config.json",
        "skills_path": Path.home() / ".gemini" / "config" / "skills",
        "base_dir": Path.home() / ".gemini" / "config"
    },
    "Cursor": {
        "config_path": Path.home() / ".cursor" / "mcp.json",
        "skills_path": Path.home() / ".cursor" / "skills",
        "base_dir": Path.home() / ".cursor"
    },
    "Claude Desktop (Linux)": {
        "config_path": Path.home() / ".config" / "Claude" / "claude_desktop_config.json",
        "skills_path": None,
        "base_dir": Path.home() / ".config" / "Claude"
    },
    "Claude Desktop (macOS)": {
        "config_path": Path.home() / "Library" / "Application Support" / "Claude" / "claude_desktop_config.json",
        "skills_path": None,
        "base_dir": Path.home() / "Library" / "Application Support" / "Claude"
    },
    "Claude Code": {
        "config_path": None,
        "skills_path": Path.home() / ".claude" / "skills",
        "base_dir": Path.home() / ".claude"
    },
    "Codex": {
        "config_path": Path.home() / ".agents" / "mcp.json",
        "skills_path": Path.home() / ".agents" / "skills",
        "base_dir": Path.home() / ".agents"
    }
}

def setup_central_dirs():
    """Ensure the centralized directories exist and are initialized."""
    CENTRAL_DIR.mkdir(parents=True, exist_ok=True)
    CENTRAL_SKILLS_PATH.mkdir(parents=True, exist_ok=True)
    
    if not CENTRAL_CONFIG_PATH.exists():
        with open(CENTRAL_CONFIG_PATH, "w") as f:
            json.dump({"mcpServers": {}}, f, indent=2)
        print(f"Initialized central MCP configuration at: {CENTRAL_CONFIG_PATH}")
    else:
        print(f"Using existing central configuration at: {CENTRAL_CONFIG_PATH}")

def backup_path(path: Path):
    """Back up a file or folder before modifying it."""
    if not path.exists():
        return
    
    timestamp = datetime.now().strftime("%Y%m%d_%H%M%S")
    dest_dir = BACKUP_DIR / timestamp
    dest_dir.mkdir(parents=True, exist_ok=True)
    
    print(f"Creating backup of {path} at {dest_dir}...")
    if path.is_file():
        shutil.copy2(path, dest_dir / path.name)
    elif path.is_dir():
        shutil.copytree(path, dest_dir / path.name, symlinks=True, dirs_exist_ok=True)

def merge_mcp_configs(source_path: Path, dest_path: Path):
    """Merge the target tool's mcpServers config into the centralized configuration file."""
    if not source_path.exists() or source_path.stat().st_size == 0:
        return
    
    try:
        with open(source_path, "r") as f:
            source_data = json.load(f)
    except Exception as e:
        print(f"Warning: Could not read source MCP config at {source_path}: {e}")
        return

    try:
        with open(dest_path, "r") as f:
            dest_data = json.load(f)
    except Exception as e:
        print(f"Warning: Could not read destination MCP config at {dest_path}: {e}")
        dest_data = {"mcpServers": {}}

    source_servers = source_data.get("mcpServers", {})
    dest_servers = dest_data.setdefault("mcpServers", {})

    merged_any = False
    for server_name, server_config in source_servers.items():
        if server_name not in dest_servers:
            dest_servers[server_name] = server_config
            merged_any = True
            print(f"Merged MCP server definition: '{server_name}'")
        else:
            print(f"MCP Server '{server_name}' already exists in central configuration. Skipping conflict.")

    if merged_any:
        with open(dest_path, "w") as f:
            json.dump(dest_data, f, indent=2)
        print(f"Saved merged configuration to: {dest_path}")

def migrate_skills(source_dir: Path, dest_dir: Path):
    """Move all files from the local skills directory into the centralized skills directory."""
    if not source_dir.exists() or not source_dir.is_dir():
        return
    
    print(f"Migrating skills from {source_dir} to {dest_dir}...")
    for item in source_dir.iterdir():
        target_path = dest_dir / item.name
        if target_path.exists():
            print(f"Skill '{item.name}' already exists in central directory. Skipping.")
            continue
        
        if item.is_file():
            shutil.move(str(item), str(target_path))
        elif item.is_dir():
            shutil.move(str(item), str(target_path))

def create_symlink(source_path: Path, target_path: Path, is_directory: bool = False):
    """Safely replace target_path with a symlink pointing to source_path."""
    if target_path.is_symlink():
        # Clean up existing symlink to recreate it correctly
        target_path.unlink()
    elif target_path.exists():
        backup_path(target_path)
        if is_directory and target_path.is_dir():
            shutil.rmtree(target_path)
        else:
            target_path.unlink()

    # Ensure parent directory of the symlink exists
    target_path.parent.mkdir(parents=True, exist_ok=True)
    target_path.symlink_to(source_path)
    print(f"Linked: {target_path} -> {source_path}")

def run_linker():
    setup_central_dirs()
    print("-" * 50)

    for tool_name, paths in TARGETS.items():
        base_dir = paths["base_dir"]
        config_path = paths["config_path"]
        skills_path = paths["skills_path"]

        # 1. Check if tool base directory exists to assume tool is installed
        if not base_dir.exists():
            print(f"[Skip] {tool_name} not detected (base dir {base_dir} does not exist).")
            continue

        print(f"[Configuring] {tool_name}...")

        # 2. Config linking
        if config_path:
            if config_path.is_symlink() and config_path.resolve() == CENTRAL_CONFIG_PATH.resolve():
                print(f"  Config: Already linked correctly ({config_path.resolve()})")
            else:
                if config_path.exists() and not config_path.is_symlink():
                    merge_mcp_configs(config_path, CENTRAL_CONFIG_PATH)
                create_symlink(CENTRAL_CONFIG_PATH, config_path, is_directory=False)

        # 3. Skills linking
        if skills_path:
            if skills_path.is_symlink() and skills_path.resolve() == CENTRAL_SKILLS_PATH.resolve():
                print(f"  Skills: Already linked correctly ({skills_path.resolve()})")
            else:
                if skills_path.exists() and not skills_path.is_symlink():
                    migrate_skills(skills_path, CENTRAL_SKILLS_PATH)
                create_symlink(CENTRAL_SKILLS_PATH, skills_path, is_directory=True)
                
        print(f"[Success] {tool_name} configured.")
        print("-" * 50)

if __name__ == "__main__":
    run_linker()
