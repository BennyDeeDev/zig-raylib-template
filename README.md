# Nix Zig Raylib Starter Template

A batteries-included starter template for building games with [Zig](https://ziglang.org/) and [Raylib](https://www.raylib.com/). Supports native builds (Linux Wayland/X11, macOS, Windows), web builds via Emscripten, and cross-compilation to Windows and Linux targets. Uses the official Raylib C library directly via `@cImport` — no third-party Zig bindings. The Nix flake provides a fully reproducible dev environment — clone and `direnv allow` and everything is ready, no manual toolchain setup.

## Requirements

- [Nix](https://nixos.org/) with flakes enabled
- [nix-ld](https://github.com/nix-community/nix-ld) enabled in your NixOS config (required for web builds — emsdk bundles its own clang binary which needs it to run on NixOS)
- [direnv](https://direnv.net/) (optional but recommended)

| Dependency | Version                 |
| ---------- | ----------------------- |
| Zig        | `0.15.2`                |
| ZLS        | `0.15.1`                |
| Raylib     | `5.6.0-dev` (`efda35b`) |
| emsdk      | `4.0.9`                 |

Zig and ZLS are provided by the flake via [zig-overlay](https://github.com/mitchellh/zig-overlay) and [zigtools/zls](https://github.com/zigtools/zls). No separate installs needed.

## Getting started

```sh
# Enter the dev shell
nix develop

# Or with direnv
direnv allow
```

Then build and run:

```sh
just            # build and run (default, Wayland)
just build      # build (Wayland)
just build-x11  # build (X11 — Linux only)
just run        # build and run (Wayland)
just run-x11    # build and run (X11 — use this if you're on an X11 session)
just build-web  # build for web — compiles to WASM via Emscripten, outputs to zig-out/web/
just run-web    # build for web, start a local HTTP server, and open the game in your browser (Linux/macOS/Windows)
```

Cross-compilation:

```sh
just build-linux-x86-wayland  # x86_64 Linux, Wayland
just build-linux-x86-x11      # x86_64 Linux, X11
just build-linux-arm-wayland  # aarch64 Linux, Wayland
just build-linux-arm-x11      # aarch64 Linux, X11
just build-windows             # x86_64 Windows
just build-windows-arm         # aarch64 Windows
just build-mac                 # aarch64 macOS (must run on a Mac — see note below)
just build-mac-x86             # x86_64 macOS (must run on a Mac — see note below)
```

> **Linux cross-compilation note:** Linux builds require Wayland/X11/EGL system libraries at link time. Zig's cross-compilation mode doesn't pick these up from the Nix shell automatically, so the Linux recipes only work when building natively on the target architecture. Use `just build` for a native Linux build instead.

> **macOS note:** macOS builds require Apple's SDK headers (`xcode_frameworks`), which Zig fetches as a lazy transitive dependency. This currently only works when building on a Mac. Cross-compiling to macOS from Linux or Windows is blocked by a [known Zig bug](https://github.com/ziglang/zig/issues/20716).

Or directly with Zig:

```sh
zig build run
```

## Scene structure

`main.zig` uses a tagged union to manage scenes:

```zig
const Scene = union(enum) {
    game: GameScene,
    // add more scenes here: menu: MenuScene, ...
};
```

Each scene implements `init`, `update`, and `draw`. The main loop calls them through the union. To add a new scene, define a struct with those three methods and add it as a variant to the union.
