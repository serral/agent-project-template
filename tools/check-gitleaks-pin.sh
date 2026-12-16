#!/usr/bin/env bash
# Check that the local gitleaks hook and the CI secrets scan use the same gitleaks version.
#
# The version is pinned in two places: `rev:` of the gitleaks repo in .pre-commit-config.yaml,
# and GITLEAKS_VERSION in .github/workflows/secrets-scan.yml. Dependabot updates the first one
# only, so this check fails until the workflow is updated to match.
#
# Exit codes: 0 = versions match, 1 = versions differ, 2 = a version could not be read.
set -euo pipefail

cd "$(git rev-parse --show-toplevel)"

precommit_file=".pre-commit-config.yaml"
workflow_file=".github/workflows/secrets-scan.yml"

# The rev line that follows the gitleaks repo line, without the leading "v".
hook_version=$(awk '
  /repo: https:\/\/github.com\/gitleaks\/gitleaks$/ { in_block = 1; next }
  in_block && /^[[:space:]]*rev:/ { sub(/^[[:space:]]*rev:[[:space:]]*v?/, ""); print; exit }
  /^[[:space:]]*- repo:/ { in_block = 0 }
' "$precommit_file" 2>/dev/null || true)

ci_version=$(sed -n 's/^[[:space:]]*GITLEAKS_VERSION:[[:space:]]*v\{0,1\}\([^[:space:]#]*\).*/\1/p' \
  "$workflow_file" 2>/dev/null | head -n 1 || true)

if [[ -z "$hook_version" || -z "$ci_version" ]]; then
  echo "error: could not read the gitleaks version (hook: '${hook_version}', CI: '${ci_version}')" >&2
  exit 2
fi

if [[ "$hook_version" != "$ci_version" ]]; then
  echo "gitleaks versions differ: $precommit_file has $hook_version, $workflow_file has $ci_version" >&2
  echo "Update GITLEAKS_VERSION in $workflow_file to $hook_version." >&2
  exit 1
fi

echo "gitleaks versions match: $hook_version"
