#!/usr/bin/env bash
# Points smithy-cli and smithy-desktop at a smithy release, both or neither.
# Usage: bin/bump-smithy.sh [version]   (default: the latest release)
# Exits 0 and changes nothing when both are already there, or while the release still lacks a file.
set -euo pipefail
shopt -s inherit_errexit 2>/dev/null || true # absent in macOS' bash 3.2

cd "$(dirname "$0")/.."
repo=https://github.com/sthbryan/smithy
formula=Formula/smithy-cli.rb
cask=Casks/smithy-desktop.rb

version=${1:-$(curl -fsSL -o /dev/null -w '%{url_effective}' "${repo}/releases/latest" | sed 's|.*/tag/||')}
version=${version#v}
[[ "${version}" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || {
  echo "not a release version: ${version}" >&2
  exit 1
}
if grep -q "/v${version}/" "${formula}" && grep -q "version \"${version}\"" "${cask}"
then
  echo "smithy ${version} is already here"
  exit 0
fi

tmp=$(mktemp -d)
trap 'rm -rf "${tmp}"' EXIT
# The desktop app is uploaded some minutes after the CLI: wait for the next run instead of splitting them.
for f in checksums.txt desktop-checksums.txt
do
  curl -fsSL -o "${tmp}/${f}" "${repo}/releases/download/v${version}/${f}" || {
    echo "smithy ${version} has no ${f} yet"
    exit 0
  }
done
sum()
{
  set -e
  local s
  s=$(awk -v f="$2" '$2 == f || $2 == "*" f { print $1 }' "${tmp}/$1")
  [[ "${s}" =~ ^[0-9a-f]{64}$ ]] || {
    echo "no checksum for $2 in $1" >&2
    exit 1
  }
  echo "${s}"
}

# Every url line of the formula names its asset; the sha256 of that asset is on the next line.
for asset in darwin-arm64 darwin-amd64 linux-arm64 linux-amd64
do
  s=$(sum checksums.txt "smithy-${asset}.tar.gz")
  V="${version}" A="smithy-${asset}.tar.gz" S="${s}" perl -0pi -e \
    's{/download/v[0-9.]+/\Q$ENV{A}\E"(\s+)sha256 "[0-9a-f]+"}{/download/v$ENV{V}/$ENV{A}"$1sha256 "$ENV{S}"}' "${formula}"
  grep -q "/v${version}/smithy-${asset}.tar.gz" "${formula}" && grep -q "${s}" "${formula}"
done
s=$(sum desktop-checksums.txt smithy-desktop-darwin-aarch64.dmg)
V="${version}" S="${s}" perl -pi -e \
  's{^  version "[^"]+"}{  version "$ENV{V}"}; s{^  sha256 "[0-9a-f]+"}{  sha256 "$ENV{S}"}' "${cask}"
V="${version}" perl -pi -e 's{\| [0-9.]+ \|}{| $ENV{V} |} if /^\| \[`smithy-(cli|desktop)`\]/' README.md
echo "smithy ${version}"
