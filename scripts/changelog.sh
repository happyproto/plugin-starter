#!/usr/bin/env bash
# Writes CHANGELOG.md for one version from its GitHub release notes, under the
# `## <version>` heading hpy publishes as the release's changelog. Needs `gh`
# signed in, or GH_TOKEN.
#
#   scripts/changelog.sh 1.2.0
set -euo pipefail

version=${1:?usage: scripts/changelog.sh <version>}
cd "$(dirname "$0")/.."

notes=$(gh release view "v$version" --json body --jq .body)
{
  printf '## %s\n\n' "$version"
  awk 'NR == 1 && /^##? / { next } { print }' <<<"$notes"
} > CHANGELOG.md
