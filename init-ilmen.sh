#!/bin/bash
if [ -z "$1" ]; then
  echo "Erro: Forneça o caminho do novo projeto."
  echo "Uso: ./init-ilmen.sh /caminho/para/meu-novo-projeto"
  exit 1
fi
TARGET_DIR=$1
echo "✨ Inicializando estrutura Ilmen em $TARGET_DIR..."

mkdir -p "$TARGET_DIR/docs/specs"
mkdir -p "$TARGET_DIR/docs/architecture"
mkdir -p "$TARGET_DIR/docs/planning"
mkdir -p "$TARGET_DIR/docs/history"

touch "$TARGET_DIR/docs/specs/00-project-archetype.md"
touch "$TARGET_DIR/docs/specs/01-requirements.md"
touch "$TARGET_DIR/docs/specs/02-ui-ux.md"
touch "$TARGET_DIR/docs/specs/03-database-schema.md"
touch "$TARGET_DIR/docs/specs/04-api-contracts.ts"

touch "$TARGET_DIR/docs/architecture/01-stack-decisions.md"
touch "$TARGET_DIR/docs/architecture/02-patterns.md"
touch "$TARGET_DIR/docs/architecture/03-diagrams.md"
touch "$TARGET_DIR/docs/architecture/04-infrastructure.md"

touch "$TARGET_DIR/docs/planning/01-mvp-scope.md"
touch "$TARGET_DIR/docs/planning/02-backlog.md"

touch "$TARGET_DIR/docs/history/01-error-log.md"
touch "$TARGET_DIR/docs/history/02-decision-log.md"

echo "✅ Estrutura criada com sucesso! Abra o projeto na sua IDE e chame o Agente Arquiteto."
