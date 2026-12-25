#!/usr/bin/env bash
# Adds the packages of a signed index to their plugin's release, and then the
# index itself to the release _index.
#
#   scripts/release.sh OUT/repo.lume
set -euo pipefail

cd "$(dirname "$0")/.."
index="${1:?the signed index}"
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT

# ensure TAG TITLE NOTES
ensure() {
  gh release view "$1" > /dev/null 2>&1 || gh release create "$1" --title "$2" --notes "$3" --latest=false
}
# digest TAG FILE: of the file in the release; empty if it is not there
digest() {
  gh release view "$1" --json assets --jq ".assets[] | select(.name == \"$2\") | .digest"
}

# publish ID FILE SHA256
publish() {
  local there
  there="$(digest "$1" "$2")"
  if [ -z "$there" ]; then
    gh release upload "$1" "packages/$2"
    echo "published $2"
  elif [ "$there" != "sha256:$3" ]; then
    echo "$2 is already published with other contents: raise its version" >&2
    exit 1
  fi
}

tail -n +2 "$index" | jq -r '.plugins[]
  | [.id, .version, .sha256, (.about.sha256 // "none"), (.title.en // .id)] | @tsv' > "$work/plugins"
while IFS=$'\t' read -r id version sha about title; do
  ensure "$id" "$title" "Packages for lume's store."
  if [ -z "$(digest "$id" "$id.count")" ]; then
    echo "Fetched once by each device that installs $id." > "$work/$id.count"
    gh release upload "$id" "$work/$id.count"
  fi
  publish "$id" "$id-$version.lume" "$sha"
  if [ "$about" != none ]; then
    publish "$id" "$id-$version.about" "$about"
  fi
done < "$work/plugins"

ensure _index "Index" "The signed list lume's store reads."
gh release upload _index "$index" --clobber
