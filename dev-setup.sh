#!/usr/bin/env bash
# Create a virtualenv with the dependencies needed to run the test suite.
#
# Prefers uv (works even without the python3-venv package installed);
# falls back to the standard-library venv module. Safe to re-run: it
# recreates .venv from scratch each time.
set -euo pipefail
cd "$(dirname "$0")"

# uv is not always on PATH in non-interactive shells (e.g. ssh).
UV="$(command -v uv || true)"
if [ -z "$UV" ] && [ -x "$HOME/.local/bin/uv" ]; then
    UV="$HOME/.local/bin/uv"
fi

rm -rf .venv

if [ -n "$UV" ]; then
    "$UV" venv .venv
    "$UV" pip install --python .venv/bin/python -r requirements-dev.txt
elif python3 -m venv .venv 2>/dev/null; then
    .venv/bin/pip install -r requirements-dev.txt
else
    rm -rf .venv
    echo "error: could not create a virtualenv." >&2
    echo "Install uv (https://github.com/astral-sh/uv) or the" >&2
    echo "python3-venv package (Debian/Ubuntu), then re-run." >&2
    exit 1
fi

echo
echo "Test environment ready. Run the suite with:"
echo "  .venv/bin/python -m pytest tests/ -v"