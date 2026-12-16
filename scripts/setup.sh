#!/usr/bin/env bash
# Set up a fresh clone: install the git hooks. A language layer adds its own setup steps here.
set -euo pipefail

cd "$(git rev-parse --show-toplevel)"

pre-commit install

# Warn, but do not stop, if the local markdownlint differs from the CI pin.
tools/check-markdownlint-pin.sh || echo "warning: fix the markdownlint version before you commit Markdown." >&2
