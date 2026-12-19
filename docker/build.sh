#!/usr/bin/env bash
# Usage: ./build.sh [agents] [models] [tools]
#   Pass one or more categories, e.g. ./build.sh agents tools
#   No arguments builds all.
set -euo pipefail

selected="${*:-agents models tools}"
want() { [[ " $selected " == *" $1 "* ]]; }

if want agents; then
  echo "Building claude image..."
  docker build --target claude -t claude .

  echo "Building codex image..."
  docker build --target codex  -t codex .

  echo "Building antigravity image..."
  docker build --target antigravity -t antigravity .
fi

if want models; then
  echo "Building ollama image..."
  docker build --target ollama -t ollama .
fi

if want tools; then
  echo "Building pandoc image..."
  docker build --target pandoc -t pandoc .
fi
