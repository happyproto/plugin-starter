#!/usr/bin/env bash
# Builds the plugin and runs it in HappyView, beside the TypeScript
# interpreter. Downloads both into .happyview-test/ the first time.
#
#   scripts/happyview.sh test [filter] [--watch]
#     runs the test files under tests/happyview
#   scripts/happyview.sh dev <project>
#     serves a HappyView project at http://127.0.0.1:3000, or on $PORT
set -euo pipefail

HAPPYVIEW_VERSION="${HAPPYVIEW_VERSION:-3.0.0-beta.56}"
TYPESCRIPT_VERSION="${TYPESCRIPT_VERSION:-1.0.0}"

usage() {
  echo "usage: scripts/happyview.sh test [filter] [--watch] | dev <project>" >&2
  exit 2
}

[ $# -ge 1 ] || usage
command=$1
shift
case "$command" in
  test) ;;
  dev) [ $# -eq 1 ] || usage ;;
  *) usage ;;
esac

root=$(cd "$(dirname "$0")/.." && pwd)
cache="$root/.happyview-test"

case "$(uname -s)-$(uname -m)" in
  Linux-x86_64) target=x86_64-unknown-linux-gnu ;;
  Linux-aarch64) target=aarch64-unknown-linux-gnu ;;
  Darwin-arm64) target=aarch64-apple-darwin ;;
  Darwin-x86_64) target=x86_64-apple-darwin ;;
  *)
    echo "HappyView has no build for $(uname -s) $(uname -m)" >&2
    exit 2
    ;;
esac

happyview="$cache/happyview-$HAPPYVIEW_VERSION/happyview"
if [ ! -x "$happyview" ]; then
  archive="happyview-$target.tar.xz"
  url="https://github.com/gamesgamesgamesgamesgames/happyview/releases/download/v$HAPPYVIEW_VERSION/$archive"
  mkdir -p "$cache/happyview-$HAPPYVIEW_VERSION"
  curl -fsSL -o "$cache/$archive" "$url"
  curl -fsSL -o "$cache/$archive.sha256" "$url.sha256"
  (cd "$cache" && shasum -a 256 -c "$archive.sha256")
  tar -xJf "$cache/$archive" -C "$cache/happyview-$HAPPYVIEW_VERSION" --strip-components=1
  rm "$cache/$archive" "$cache/$archive.sha256"
fi

typescript="$cache/happyview-typescript-$TYPESCRIPT_VERSION"
if [ ! -f "$typescript/manifest.json" ]; then
  url="https://github.com/happyproto/plugins/releases/download/happyview-typescript-v$TYPESCRIPT_VERSION"
  mkdir -p "$typescript"
  curl -fsSL -o "$typescript/happyview-typescript.wasm" "$url/happyview-typescript.wasm"
  curl -fsSL -o "$typescript/manifest.json" "$url/manifest.json"
fi

"$root/scripts/build.sh"
rm -rf "$cache/plugins"
mkdir "$cache/plugins"
cp -R "$typescript" "$cache/plugins/happyview-typescript"
cp -R "$root/dist" "$cache/plugins/$(jq -r .id "$root/manifest.json")"

export PLUGIN_DIR="$cache/plugins"
if [ "$command" = test ]; then
  exec "$happyview" test "$root/tests/happyview" "$@"
fi
exec "$happyview" dev "$1"
