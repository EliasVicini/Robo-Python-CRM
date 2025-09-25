#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")"

PY=".venv/bin/python"
[ -x "$PY" ] || PY="python"

# Instala chromium do Playwright (ignora erro)
$PY -m playwright install chromium >/dev/null 2>&1 || true

exec "$PY" main.py
