#!/usr/bin/env bash
set -euo pipefail
APP_MODULE="app.main:app"
OUTPUT_DIR="dist"
PYTHON=${PYTHON:-python}

mkdir -p "$OUTPUT_DIR"

# Compile main entrypoint inside src so that 'app' package is discoverable at build time
mkdir -p src
cat > src/run_server.py <<'PYCODE'
from app.main import app
import uvicorn

if __name__ == "__main__":
  uvicorn.run(app, host="0.0.0.0", port=8000, log_level="info")
PYCODE

$PYTHON -m nuitka \
  --standalone \
  --follow-imports \
  --include-package=app \
  --remove-output \
  --output-dir="$OUTPUT_DIR" \
  src/run_server.py

DIST_DIR=$(find "$OUTPUT_DIR" -maxdepth 1 -type d -name 'run_server.*.dist' -print -quit)
if [ -z "$DIST_DIR" ]; then
  DIST_DIR="$OUTPUT_DIR/run_server.dist"
fi

BIN_FILE=$(find "$DIST_DIR" -maxdepth 1 -type f -perm -111 -name 'run_server*' | head -n1 || true)
echo "Built binaries in $OUTPUT_DIR (dist dir: $DIST_DIR)"
if [ -n "$BIN_FILE" ]; then
  echo "Executable: $BIN_FILE"
fi