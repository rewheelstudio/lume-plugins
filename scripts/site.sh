#!/usr/bin/env bash
# Writes what plugins.lume.byrewheel.com serves: the published index and how
# many devices installed each plugin.
#
#   scripts/site.sh OUT
set -euo pipefail

cd "$(dirname "$0")/.."
out="${1:?where to}"
mkdir -p "$out"
gh release download _index --pattern repo.lume --dir "$out" --clobber
gh api --paginate "repos/{owner}/{repo}/releases" --jq '.[] | .tag_name as $id
  | .assets[] | select(.name == $id + ".count") | {($id): .download_count}' \
  | jq -s 'add // {}' > "$out/installs.json"
cat "$out/installs.json"
