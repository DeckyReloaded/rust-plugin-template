# Rust plugin template guide

Everything that does not fit in the [README](../README.md). New here? Start with [Installation](../README.md#installation) and [Quick start](../README.md#quick-start).

**Use it:** [The files](#the-files) · [Troubleshooting](#troubleshooting) · [Updates](#updates)<br>
**Go deeper:** [What was tested](#what-was-tested) · [How it works](#how-it-works) · [Development](#development) · [Credits](#credits)

## The files

```
plugin.json              the manifest: name, flags, and decky_reloaded.backend, a program for each processor
package.json             the panel's packages; its name is the ZIP's folder
src/index.tsx            the panel
backend/Cargo.toml       the backend, a binary called `backend`, with drl-plugin
backend/src/main.rs      its methods and steps
backend/entrypoint.sh    builds both processors into backend/out (the store's Docker build and scripts/build.sh)
backend/Dockerfile       the image Decky's store builds with
main.py                  drl-plugin's shim: only Decky Loader runs it
scripts/build.sh         test, build and pack
```

### The backend

`backend/src/main.rs` builds a `Plugin` from methods and steps. The library's guide lists all of it:
[docs/plugins/rust.md](https://github.com/DeckyReloaded/decky-reloaded/blob/main/docs/plugins/rust.md) in DeckyReloaded.

| What | Python plugin | Here |
|---|---|---|
| a method the panel calls | `async def add(self, a, b)` | `.method("add", \|args\| async move { … })`; `Err(text)` is the error the panel gets |
| start, migration, stop, uninstall | `_main`, `_migration`, `_unload`, `_uninstall` | `.on_main`, `.on_migration`, `.on_unload`, `.on_uninstall` |
| an event for the panel | `await decky.emit("name", *args)` | `emit("name", vec![…])` |
| the log | `decky.logger.info(…)` | `info!`, `warn!`, `error!` |
| settings | `SettingsManager` | `Settings::open("name")`, the same file and format |

The uninstall step also runs when the plugin is updated or goes back to an earlier version, on both loaders. Settings,
data and logs stay then, so do not delete them in `.on_uninstall`.

Only DeckyReloaded sends events (a game starts or ends, sleep, wake-up) and offers `drl_plugin::restart()`; on Decky
Loader `.on_event` is never called.

### The panel

`src/index.tsx` is Decky's plugin template with the template's calls: `callable("add")` and `callable("count")` call
the backend's methods with a list of arguments (`api_version` 1), `addEventListener("game_start", …)` hears what the
backend emits.

### Testing

```sh
cargo test --manifest-path backend/Cargo.toml
```

`Plugin::call` in `backend/src/main.rs` runs a method as the panel would, on any computer, without a loader.

### Building

```sh
bash scripts/build.sh
```

1. `cargo test`;
2. `backend/entrypoint.sh` builds `x86_64` and `aarch64` (static musl, linked by `rust-lld`, so no C compiler; rustup
   adds the targets from `backend/rust-toolchain.toml`) into `backend/out`;
3. `main.py` is compared with the shim of the `drl-plugin` in `Cargo.lock` and replaced when it differs;
4. the panel is built with pnpm (`npx pnpm@10` when pnpm is missing);
5. `out/<name>/` gets `plugin.json`, `package.json`, `main.py`, `dist/`, `bin/backend-x86_64`, `bin/backend-aarch64`,
   `LICENSE` and `README.md`, and `out/<name>.zip` is packed from it.

On Windows run it in Git Bash with `PYTHON=python`.

## Troubleshooting

| What you see | What to do |
|---|---|
| `failed to authenticate when downloading repository` | `drl-plugin` comes from DeckyReloaded's repository on GitHub: sign in with git. `backend/.cargo/config.toml` lets cargo use git's own login. |
| `main.py updated from drl-plugin: commit it` | The library's `main.py` changed with its version; commit the new file. |
| `linker 'rust-lld' not found` | Install Rust with rustup: it brings `rust-lld`. |
| DeckyReloaded refuses the ZIP: no program for this device's processor | Both programs must be in `bin/` and in `decky_reloaded.backend`. |
| DeckyReloaded refuses the ZIP: it needs a newer DeckyReloaded | `decky_reloaded.protocol` is newer than the installed DeckyReloaded: update it. |
| The plugin shows an error in the panel on Decky Loader | Open its log in `~/homebrew/logs/<folder>/`: `main.py` writes there why the program did not start. |

**Reporting a problem:** open an issue with the device, the loader and its version, and the plugin's log from
`~/homebrew/logs/<folder>/`.

## Updates

A new version of the plugin is a new ZIP: raise `version` in `package.json`, build, install. Settings, data and logs
stay. When `drl-plugin` gets a new version, `cargo update -p drl-plugin` and a build bring its `main.py` along.

## What was tested

Built from scratch with `scripts/build.sh` on Windows 11 (Git Bash) and installed from the ZIP on DeckyReloaded on a
Legion Go 2 (SteamOS 3.9.8): the panel opens, both buttons answer from the backend, `game_start` reaches the panel, and
the count stays when the same ZIP is installed again.

The same library and `main.py` pass DeckyReloaded's contract test, which runs a backend in Rust on unmodified Decky
Loader and on DeckyReloaded and compares the answers.

Not tested: a plugin from this template on Decky Loader on a device, on an `aarch64` device, Decky's store build (`backend/Dockerfile`), and
the GitHub Actions workflow.

## How it works

`plugin.json` names a program for each processor in `decky_reloaded.backend`. DeckyReloaded reads it, checks that the
program is there for the device's processor, and runs it in place of Python, with the plugin's user and folders.
Decky Loader does not know that field: it runs `main.py`, which starts the same program and passes the panel's calls,
the events for the panel and the stop and uninstall steps between them. How DeckyReloaded does it:
[design/rust-plugins.md](https://github.com/DeckyReloaded/decky-reloaded/blob/main/docs/design/rust-plugins.md).

## Development

| Task | Command |
|---|---|
| test the backend | `cargo test --manifest-path backend/Cargo.toml` |
| build and pack | `bash scripts/build.sh` |
| watch the panel while editing | `pnpm run watch` |
| Decky's store build | `backend/Dockerfile` with `backend/entrypoint.sh` |
| CI | `.github/workflows/build.yml`, started by hand in the Actions tab; it uploads the ZIP |

## Credits

- [decky-plugin-template](https://github.com/SteamDeckHomebrew/decky-plugin-template) - the panel, its build and the
  license this template keeps.
- [Decky Loader](https://github.com/SteamDeckHomebrew/decky-loader) - the plugin format and the loader both build on.
- [DeckyReloaded](https://github.com/DeckyReloaded/decky-reloaded) - the `drl-plugin` library and `main.py`.
