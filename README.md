<div align="center">

# Rust plugin template

[![Last commit](https://img.shields.io/github/last-commit/DeckyReloaded/rust-plugin-template?label=last%20commit&style=flat-square&logoColor=white&logo=git&color=0969DA)](https://github.com/DeckyReloaded/rust-plugin-template/commits/main)
[![License](https://img.shields.io/badge/license-BSD--3--Clause-9A6700?style=flat-square&logoColor=white&logo=opensourceinitiative)](LICENSE)<br>
[![Tested on](https://img.shields.io/badge/tested_on-Legion_Go_2-6E40C9?style=flat-square&logoColor=white&logo=lenovo)](#requirements)
[![Tested on SteamOS 3.9.8](https://img.shields.io/badge/SteamOS-3.9.8-0E7490?style=flat-square&logoColor=white&logo=steam)](#requirements)

**A starting point for a Decky plugin whose backend is a Rust program instead of `main.py`, for DeckyReloaded and Decky Loader.** On DeckyReloaded the backend runs without Python; on Decky Loader the bundled `main.py` starts it, so one ZIP works on both.

[Features](#features) · [Requirements](#requirements) · [Installation](#installation) · [Quick start](#quick-start) · [Common problems](#common-problems) · **[Full guide](docs/GUIDE.md)**

</div>

## Features

- **[A backend in Rust](docs/GUIDE.md#the-backend):** methods the panel calls, events for the panel, Decky's log format and settings files, through the `drl-plugin` library.
- **[The panel from Decky's template](docs/GUIDE.md#the-panel):** TypeScript with `@decky/ui` and `@decky/api`, as in any plugin.
- **[One build command](docs/GUIDE.md#building):** tests, both processors (`x86_64`, `aarch64`) without a C compiler, and a ZIP packed as Decky's store packs plugins.
- **[Runs on both loaders](docs/GUIDE.md#how-it-works):** DeckyReloaded starts the program itself; Decky Loader runs it through `main.py`.
- **[Tests without a device](docs/GUIDE.md#testing):** `cargo test` calls the backend's methods as the panel would.

## Requirements

| Requirement | Details |
|---|---|
| **Device** | Any SteamOS handheld with an `x86_64` or `aarch64` processor. Tested on Legion Go 2 |
| **System** | SteamOS in Gaming Mode. Tested on SteamOS 3.9.8 |
| **Plugin loader** | [DeckyReloaded](https://github.com/DeckyReloaded/decky-reloaded) or [Decky Loader](https://decky.xyz) |
| **To build** | [rustup](https://rustup.rs), Node.js 22 and Python 3, in bash. Tested on Windows 11 (Git Bash) |

Not checked yet: the plugin built from this template on Decky Loader on a device (its library and `main.py` pass DeckyReloaded's contract test against unmodified Decky Loader), on an `aarch64` device, in Decky's store build and in the GitHub Actions workflow.

## Installation

1. Click **Use this template** on GitHub, or copy the repository.
2. Rename the plugin: `name` in `plugin.json` and in `src/index.tsx`, `name` in `package.json` (the ZIP's folder), and the author.
3. Build it:

   ```sh
   bash scripts/build.sh
   ```

4. On the device, in **Decky → Settings → General**, turn on **Developer mode**, open **Developer**, choose **Install Plugin from ZIP** and select `out/<name>.zip`.

### Updating and uninstalling

- **Update:** build again and install the new ZIP the same way; the plugin's settings stay.
- **Uninstall:** in **Decky → Settings → Plugins**, open the plugin's menu and choose **Uninstall**.

## Quick start

1. Add a method in `backend/src/main.rs`: `.method("name", |args| async move { Ok(json!(…)) })`.
2. Call it from `src/index.tsx`: `const name = callable<[arg: number], number>("name");`.
3. Run `bash scripts/build.sh`, install the ZIP and open **Example Plugin** in the Quick Access Menu: **Add two numbers** and **Count, kept in settings** answer from the backend.

## Common problems

| What you see | What to do |
|---|---|
| `failed to authenticate when downloading repository` | Sign in to GitHub with git (`git ls-remote https://github.com/DeckyReloaded/decky-reloaded` must work) while `drl-plugin` comes from git. |
| `main.py updated from drl-plugin: commit it` | The library's `main.py` changed with its version; commit the new file. |
| DeckyReloaded refuses the ZIP: no program for this device's processor | Build with `scripts/build.sh`, which builds both; do not remove a `backend` entry from `plugin.json`. |

More answers are in the [full guide](docs/GUIDE.md#troubleshooting). Still stuck? [Open an issue](https://github.com/DeckyReloaded/rust-plugin-template/issues) with your device, system version and loader.

## AI disclosure

Most of this code was written by AI. What I tested, and what I haven't, is listed under [Requirements](#requirements), and every release is in the [changelog](CHANGELOG.md). I'm an IT engineer, I know what this code does, and I run it on my own hardware. Bugs are on me, not the AI.

## About this project

Released under the [BSD 3-Clause](LICENSE) license, as Decky's plugin template it builds on. Thanks to the [people and projects](docs/GUIDE.md#credits) it builds on. Not affiliated with Valve or Steam Deck Homebrew.
