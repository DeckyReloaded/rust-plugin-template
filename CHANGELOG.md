# Changelog

All notable changes to the template, newest first.

## [Unreleased]

### ✨ Added

- A Decky plugin template with a backend in Rust: the backend in `backend/` with the `drl-plugin` library, the panel from
  Decky's plugin template, `main.py` that runs the backend on Decky Loader, and `scripts/build.sh`, which tests, builds
  both processors without a C compiler and packs a ZIP as Decky's store does.
- `backend/Dockerfile` for Decky's store and a GitHub Actions workflow started by hand.
