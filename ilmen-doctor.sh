#!/bin/bash

echo "🩺 Iniciando Ilmen Health Check..."
echo "----------------------------------------"

TARGET_DIR="${HOME}/.config/ai-agents"
CONFIG_DIR="${TARGET_DIR}/ai-agents-config"
LINKER_SCRIPT="${CONFIG_DIR}/skills/ai-agent-linker/scripts/linker.py"

# 1. Checar Symlink
if [ -L "${TARGET_DIR}" ]; then
    echo "✅ [Symlink] Diretório base vinculado corretamente."
else
    echo "❌ [Symlink] Falha: ~/.config/ai-agents não é um symlink. Rode ./setup.sh."
fi

# 2. Checar Centralizador
if [ -d "${CONFIG_DIR}" ]; then
    echo "✅ [Config] Diretório do AI Centralizer encontrado."
else
    echo "❌ [Config] Falha: Diretório ai-agents-config ausente."
fi

# 3. Checar Permissões do Linker
if [ -x "${LINKER_SCRIPT}" ]; then
    echo "✅ [Permissões] Linker Python possui permissão de execução."
else
    echo "⚠️ [Permissões] Aviso: linker.py não é executável. Rodando chmod +x..."
    chmod +x "${LINKER_SCRIPT}" 2>/dev/null || echo "❌ Falha ao aplicar permissão."
fi

echo "----------------------------------------"
echo "✅ Health Check concluído."
