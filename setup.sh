#!/usr/bin/env bash

# Exit immediately if a command exits with a non-zero status
set -e

# Get absolute physical path of this script's directory (Root of the repository)
SCRIPT_DIR="$( cd "$( dirname "$(readlink -f "${BASH_SOURCE[0]}")" )" && pwd )"
REPO_DIR="${SCRIPT_DIR}"
TARGET_DIR="${HOME}/.config/ai-agents"
BACKUP_DIR="${HOME}/.config/ai-agents.backup.$(date +%Y%m%d_%H%M%S)"

echo "=== Ilmen Framework & AI Centralizer Setup ==="
echo "Repository Directory: ${REPO_DIR}"
echo "Target Configuration Directory: ${TARGET_DIR}"

# 1. Ensure ~/.config exists
mkdir -p "${HOME}/.config"

# 2. Handle existing ~/.config/ai-agents
if [ -e "${TARGET_DIR}" ] || [ -L "${TARGET_DIR}" ]; then
    if [ -L "${TARGET_DIR}" ]; then
        RESOLVED_LINK=$(readlink -f "${TARGET_DIR}")
        if [ "${RESOLVED_LINK}" = "${REPO_DIR}" ]; then
            echo "✔ Symlink already correctly set up pointing to this repository."
        else
            echo "⚠ Found existing symlink pointing to another location: ${RESOLVED_LINK}"
            echo "Recreating symlink to point here..."
            rm "${TARGET_DIR}"
        fi
    else
        echo "⚠ Found existing physical directory at ${TARGET_DIR}."
        echo "Backing it up to ${BACKUP_DIR}..."
        mv "${TARGET_DIR}" "${BACKUP_DIR}"
        echo "✔ Backup created."
    fi
fi

# 3. Create the symlink (Linking the entire repository)
if [ ! -e "${TARGET_DIR}" ] && [ ! -L "${TARGET_DIR}" ]; then
    echo "Creating symlink: ${TARGET_DIR} -> ${REPO_DIR}"
    ln -s "${REPO_DIR}" "${TARGET_DIR}"
    echo "✔ Central config directory symlinked."
fi

# 4. Trigger the Python AI Agent Linker script
LINKER_SCRIPT="${TARGET_DIR}/ai-agents-config/skills/ai-agent-linker/scripts/linker.py"

if [ -f "${LINKER_SCRIPT}" ]; then
    echo "Running AI Agent Linker to propagate configuration..."
    chmod +x "${LINKER_SCRIPT}"
    python3 "${LINKER_SCRIPT}"
    echo "✔ AI Agent Linker finished successfully."
else
    echo "❌ Error: Linker script not found at ${LINKER_SCRIPT}."
    exit 1
fi

echo "=== Setup Completed Successfully! ==="
