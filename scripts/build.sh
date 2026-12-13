#!/usr/bin/env bash
# Tests and builds the plugin, then packs it as Decky's store does: out/<name>/ and out/<name>.zip, to install from
# Decky's developer settings. Needs rustup (cargo), Node.js and Python 3 (PYTHON, python3 by default); no C compiler.
set -euo pipefail
cd "$(dirname "$0")/.."
name=$(node -p "require('./package.json').name")
pnpm=(pnpm)
command -v pnpm >/dev/null || pnpm=(npx -y pnpm@10)

# the backend: tests, then both processors into backend/out, as the store's Docker build does
cargo test --locked --manifest-path backend/Cargo.toml
BACKEND=backend TARGET_DIR=target sh backend/entrypoint.sh

# main.py runs the backend on Decky Loader: drl-plugin's shim, kept as the library version has it
shim=$(cargo metadata --locked --format-version 1 --manifest-path backend/Cargo.toml |
    node -e 'let s="";process.stdin.on("data",d=>s+=d).on("end",()=>{
        const p=JSON.parse(s).packages.find(p=>p.name==="drl-plugin");
        console.log(require("path").join(require("path").dirname(p.manifest_path),"shim","main.py"))})')
if ! cmp -s "$shim" main.py; then
    cp "$shim" main.py
    echo "main.py updated from drl-plugin: commit it"
fi

# the panel
"${pnpm[@]}" install --frozen-lockfile
"${pnpm[@]}" run build

pack="out/$name"
rm -rf "$pack" "out/$name.zip"
mkdir -p "$pack/bin"
cp backend/out/backend-x86_64 backend/out/backend-aarch64 "$pack/bin/"
cp -r plugin.json package.json main.py dist LICENSE README.md "$pack/"
(cd out && "${PYTHON:-python3}" -m zipfile -c "$name.zip" "$name")
echo "out/$name.zip"
