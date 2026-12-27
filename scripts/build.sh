#!/usr/bin/env bash
# Tests and builds the plugin, then packs it as a plugin ZIP: out/<name>/ and out/<name>.zip, to install from
# the loader's settings (README.md). Needs rustup (cargo), Node.js and Python 3 (PYTHON, python3 by default); no C compiler.
set -euo pipefail
cd "$(dirname "$0")/.."
name=$(node -p "require('./package.json').name")
pnpm=(pnpm)
command -v pnpm >/dev/null || pnpm=(npx -y pnpm@10)

# the backend: tests, then both processors; cargo runs in backend/ to read its .cargo/config.toml and toolchain
(
    cd backend
    cargo test --locked
    for cpu in x86_64 aarch64; do
        cargo build --release --locked --target "$cpu-unknown-linux-musl"
    done
)

# main.py runs the backend on Decky Loader: drl-plugin's shim, kept as the library version has it
shim=$((cd backend && cargo metadata --locked --format-version 1) |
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
for cpu in x86_64 aarch64; do
    cp "backend/target/$cpu-unknown-linux-musl/release/backend" "$pack/bin/backend-$cpu"
done
cp -r plugin.json package.json main.py dist LICENSE README.md "$pack/"
(cd out && "${PYTHON:-python3}" -m zipfile -c "$name.zip" "$name")
echo "out/$name.zip"
