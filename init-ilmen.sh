#!/bin/bash
if [ -z "$1" ]; then
  echo "Error: Provide the path to the new project."
  echo "Usage: ./init-ilmen.sh /path/to/my-new-project"
  exit 1
fi
TARGET_DIR=$1
FRAMEWORK_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"

echo "✨ Initializing Ilmen structure in $TARGET_DIR..."

mkdir -p "$TARGET_DIR/docs"

# Copy actual templates ignoring the skills and evolution folders which stay in the engine
cp -r "$FRAMEWORK_DIR/docs/specs" "$TARGET_DIR/docs/"
cp -r "$FRAMEWORK_DIR/docs/architecture" "$TARGET_DIR/docs/"
cp -r "$FRAMEWORK_DIR/docs/planning" "$TARGET_DIR/docs/"
cp -r "$FRAMEWORK_DIR/docs/engineering" "$TARGET_DIR/docs/"
cp -r "$FRAMEWORK_DIR/docs/history" "$TARGET_DIR/docs/"

echo "✅ Template structure created successfully! Open the project and call the Architect Agent."
