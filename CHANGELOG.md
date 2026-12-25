# Changelog

All notable changes to the template, newest first.

## [Unreleased]

### ✨ Added

- A Decky plugin template with a backend in Rust: the backend in `backend/` with the `drl-plugin` library, the panel from
  Decky's plugin template, `main.py` that runs the backend on Decky Loader, and `scripts/build.sh`, which tests, builds
  both processors without a C compiler and packs a ZIP that both loaders install.
- A GitHub Actions workflow that tests and builds every push and pull request.
