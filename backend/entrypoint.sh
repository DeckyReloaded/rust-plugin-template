#!/bin/sh
# Builds the backend for both processors into /backend/out (Decky's store and scripts/build.sh).
set -e
cd "${BACKEND:-/backend}"
mkdir -p out
for cpu in x86_64 aarch64; do
    cargo build --release --locked --target "$cpu-unknown-linux-musl" --target-dir "${TARGET_DIR:-target}"
    cp "${TARGET_DIR:-target}/$cpu-unknown-linux-musl/release/backend" "out/backend-$cpu"
done
