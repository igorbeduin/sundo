#!/bin/bash

echo "🩺 Starting Ilmen Health Check..."
echo "----------------------------------------"

TARGET_DIR="${HOME}/.config/ai-agents"
CONFIG_DIR="${TARGET_DIR}/ai-agents-config"
LINKER_SCRIPT="${CONFIG_DIR}/skills/ai-agent-linker/scripts/linker.py"

# 1. Check Symlink
if [ -L "${TARGET_DIR}" ]; then
    echo "✅ [Symlink] Base directory linked correctly."
else
    echo "❌ [Symlink] Failure: ~/.config/ai-agents is not a symlink. Run ./setup.sh."
fi

# 2. Check Centralizer
if [ -d "${CONFIG_DIR}" ]; then
    echo "✅ [Config] AI Centralizer directory found."
else
    echo "❌ [Config] Failure: ai-agents-config directory is missing."
fi

# 3. Check Linker Permissions
if [ -x "${LINKER_SCRIPT}" ]; then
    echo "✅ [Permissions] Python linker has execute permissions."
else
    echo "⚠️ [Permissions] Warning: linker.py is not executable. Running chmod +x..."
    chmod +x "${LINKER_SCRIPT}" 2>/dev/null || echo "❌ Failed to apply permissions."
fi

echo "----------------------------------------"
echo "✅ Health Check completed."
