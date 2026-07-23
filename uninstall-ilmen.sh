#!/usr/bin/env bash

# Exit immediately if a command exits with a non-zero status
set -e

echo "=== Ilmen Framework & AI Centralizer Uninstall ==="

TARGET_DIR="${HOME}/.config/ai-agents"
SCRIPT_DIR="$( cd "$( dirname "$(readlink -f "${BASH_SOURCE[0]}")" )" && pwd )"
SKILLS_SOURCE="${SCRIPT_DIR}/ai-agents-config/skills"

# Define targets managed by AI Agent Linker
TARGETS=(
  "Antigravity|${HOME}/.gemini/config/mcp_config.json|${HOME}/.gemini/config/skills"
  "Cursor|${HOME}/.cursor/mcp.json|${HOME}/.cursor/skills"
  "Claude Desktop Linux|${HOME}/.config/Claude/claude_desktop_config.json|"
  "Claude Desktop Mac|${HOME}/Library/Application Support/Claude/claude_desktop_config.json|"
  "Claude Code||${HOME}/.claude/skills"
  "Codex|${HOME}/.agents/mcp.json|${HOME}/.agents/skills"
)

clean_symlink() {
  local target_path="$1"
  local is_dir="$2"

  if [ -n "${target_path}" ] && [ -L "${target_path}" ]; then
    local resolved
    resolved=$(readlink -f "${target_path}" || true)
    if [[ "${resolved}" == *ai-agents* || "${resolved}" == *ilmen* ]]; then
      echo "  - Removing symlink: ${target_path} (was pointing to ${resolved})"
      rm -f "${target_path}"

      if [ "${is_dir}" = "true" ]; then
        mkdir -p "${target_path}"
        # Restore non-ilmen general skills if available
        if [ -d "${SKILLS_SOURCE}" ]; then
          for skill_dir in "${SKILLS_SOURCE}"/*; do
            if [ -d "${skill_dir}" ]; then
              skill_name="$(basename "${skill_dir}")"
              if [[ "${skill_name}" != *"ilmen"* ]]; then
                cp -r "${skill_dir}" "${target_path}/"
                echo "    - Preserved general skill: ${skill_name}"
              fi
            fi
          done
        fi
        echo "  - Created clean skills directory: ${target_path}"
      else
        mkdir -p "$(dirname "${target_path}")"
        echo '{"mcpServers":{}}' > "${target_path}"
        echo "  - Created default clean JSON config: ${target_path}"
      fi
    fi
  fi
}

echo "1. Cleaning linked configurations across AI tools..."
for entry in "${TARGETS[@]}"; do
  IFS="|" read -r label config_path skills_path <<< "${entry}"
  
  if [ -n "${config_path}" ] && [ -L "${config_path}" ]; then
    clean_symlink "${config_path}" "false"
  fi
  
  if [ -n "${skills_path}" ] && [ -L "${skills_path}" ]; then
    clean_symlink "${skills_path}" "true"
  fi
done

echo "2. Cleaning central symlink..."
if [ -L "${TARGET_DIR}" ]; then
  resolved=$(readlink -f "${TARGET_DIR}" || true)
  echo "  - Removing symlink: ${TARGET_DIR} -> ${resolved}"
  rm -f "${TARGET_DIR}"
fi

echo "3. Cleaning backup directories..."
rm -rf "${HOME}/.config/ai-agents.backup."* 2>/dev/null || true

echo "=== Uninstall Completed Successfully! ==="
echo "All local references and symlinks to Ilmen have been cleaned."
echo "The repository itself remains untouched."
