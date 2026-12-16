#!/usr/bin/env bash
# Check that the local markdownlint and the CI markdownlint are the same version.
#
# The local pre-commit hook runs the Homebrew markdownlint-cli. CI runs the version pinned in
# ci/package.json. Dependabot bumps the pin, and `brew upgrade` bumps the local binary, so the two
# can drift apart. CI cannot run this check, because the CI runner has no Homebrew.
#
# Exit codes: 0 = versions match, 1 = versions differ, 2 = a version could not be read.
set -euo pipefail

cd "$(git rev-parse --show-toplevel)"

manifest="ci/package.json"

# The exact version pinned for markdownlint-cli. A range such as ^0.50.1 is not read.
ci_version=$(sed -n 's/^[[:space:]]*"markdownlint-cli":[[:space:]]*"\([0-9][0-9.]*\)".*/\1/p' \
  "$manifest" 2>/dev/null | head -n 1 || true)

local_version=""
if command -v markdownlint >/dev/null 2>&1; then
  local_version=$(markdownlint --version 2>/dev/null | head -n 1 || true)
fi

if [[ -z "$ci_version" || -z "$local_version" ]]; then
  echo "error: could not read the markdownlint version (local: '${local_version}', CI: '${ci_version}')" >&2
  echo "Install it with: brew install markdownlint-cli. Pin an exact version in $manifest." >&2
  exit 2
fi

if [[ "$local_version" != "$ci_version" ]]; then
  echo "markdownlint versions differ: local has $local_version, $manifest has $ci_version" >&2
  echo "If the pin is newer, run: brew upgrade markdownlint-cli." >&2
  echo "If Homebrew is newer, wait for the Dependabot pull request, or update $manifest and its lock file." >&2
  exit 1
fi

echo "markdownlint versions match: $local_version"
