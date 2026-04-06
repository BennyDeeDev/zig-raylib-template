# zig-raylib-template

A batteries-included starter template for building games with [Zig](https://ziglang.org/) and [Raylib](https://www.raylib.com/), including web builds via Emscripten. The Nix flake provides a fully reproducible dev environment — clone and `direnv allow` and everything is ready, no manual toolchain setup.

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
just          # build and run (default)
just build    # build only
just run      # build and run (Wayland)
just run-x11  # build and run (X11)
just web      # build for web — compiles to WASM via Emscripten, outputs to zig-out/web/
just serve    # build for web, start a local HTTP server, and open the game in your browser
```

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
