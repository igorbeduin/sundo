#!/bin/bash
if [ -z "$1" ]; then
  echo "Erro: Forneça o caminho do novo projeto."
  echo "Uso: ./init-ilmen.sh /caminho/para/meu-novo-projeto"
  exit 1
fi
TARGET_DIR=$1
FRAMEWORK_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"

echo "✨ Inicializando estrutura Ilmen em $TARGET_DIR..."

mkdir -p "$TARGET_DIR/docs"

# Copia os templates reais ignorando as pastas de skills e evolution que ficam no motor
cp -r "$FRAMEWORK_DIR/docs/specs" "$TARGET_DIR/docs/"
cp -r "$FRAMEWORK_DIR/docs/architecture" "$TARGET_DIR/docs/"
cp -r "$FRAMEWORK_DIR/docs/planning" "$TARGET_DIR/docs/"
cp -r "$FRAMEWORK_DIR/docs/engineering" "$TARGET_DIR/docs/"
cp -r "$FRAMEWORK_DIR/docs/history" "$TARGET_DIR/docs/"

echo "✅ Estrutura de templates criada com sucesso! Abra o projeto e chame o Agente Arquiteto."
