#!/usr/bin/env bash

# Exit immediately if a command exits with a non-zero status
set -e

# Get absolute physical path of this script's directory (Root of the repository)
SCRIPT_DIR="$( cd "$( dirname "$(readlink -f "${BASH_SOURCE[0]}")" )" && pwd )"
REPO_DIR="${SCRIPT_DIR}"
TARGET_DIR="${HOME}/.config/ai-agents"
BACKUP_DIR="${HOME}/.config/ai-agents.backup.$(date +%Y%m%d_%H%M%S)"

echo "=== Ilmen — AI Rules & Skills Hub Setup ==="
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

# 4. Make ilmen-linker Python scripts executable, then run the linker
LINKER_SCRIPTS_DIR="${REPO_DIR}/ai-agents-config/skills/ilmen-linker/scripts"
LINKER_SCRIPT="${LINKER_SCRIPTS_DIR}/linker.py"

if [ -d "${LINKER_SCRIPTS_DIR}" ]; then
    for py_script in "${LINKER_SCRIPTS_DIR}"/*.py; do
        if [ -f "${py_script}" ]; then
            chmod +x "${py_script}"
        fi
    done
fi

if [ -f "${LINKER_SCRIPT}" ]; then
    echo "Running ilmen-linker to propagate configuration..."
    python3 "${LINKER_SCRIPT}"
    echo "✔ ilmen-linker finished successfully."
else
    echo "❌ Error: Linker script not found at ${LINKER_SCRIPT}."
    exit 1
fi

echo "=== Setup Completed Successfully! ==="
