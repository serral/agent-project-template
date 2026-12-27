#!/usr/bin/env bash
# Set up a fresh clone: install the git hooks. A language layer adds its own setup steps here.
set -euo pipefail

cd "$(git rev-parse --show-toplevel)"

pre-commit install
