#!/usr/bin/env bash
# Set up a fresh clone: create the Python environment, then install the git hooks.
set -euo pipefail

cd "$(git rev-parse --show-toplevel)"

# Python layer: create .venv from uv.lock
uv sync

pre-commit install
