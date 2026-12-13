# Decky's store builds the backend with this image: its CLI runs entrypoint.sh, and what lands in /backend/out goes
# to bin/ of the plugin. rustup reads backend/rust-toolchain.toml and adds both targets on the first build.
FROM rust:1-slim

ENTRYPOINT [ "/backend/entrypoint.sh" ]
