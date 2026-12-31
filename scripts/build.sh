#!/usr/bin/env bash
# Builds the plugin into dist/: the module, named as manifest.json's wasm_file,
# beside a copy of manifest.json. Given a version, stamps it into manifest.json
# first, as a release does.
set -euo pipefail

cd "$(dirname "$0")/.."

if [ -n "${1:-}" ]; then
  jq --arg version "$1" '.version = $version' manifest.json > manifest.json.tmp
  mv manifest.json.tmp manifest.json
fi

cargo build --release --locked --target wasm32-unknown-unknown

module=$(cargo metadata --no-deps --format-version 1 |
  jq -r '"\(.target_directory)/wasm32-unknown-unknown/release/\(.packages[0].name | gsub("-"; "_")).wasm"')
rm -rf dist
mkdir dist
cp manifest.json dist/
cp "$module" "dist/$(jq -r .wasm_file manifest.json)"
