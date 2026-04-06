{
  description = "zig-raylib-template";
  inputs = {
    flake-parts.url = "github:hercules-ci/flake-parts";
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    zig-overlay.url = "github:mitchellh/zig-overlay";
    zls-overlay.url = "github:zigtools/zls/0.15.1";
  };
  outputs =
    {
      flake-parts,
      zig-overlay,
      zls-overlay,
      ...
    }@inputs:
    flake-parts.lib.mkFlake { inherit inputs; } {
      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "x86_64-darwin"
        "aarch64-darwin"
      ];
      perSystem =
        { pkgs, system, ... }:
        let
          zig = zig-overlay.packages.${system}."0.15.2";
          zls = zls-overlay.packages.${system}.zls;
          waylandDeps = with pkgs; [
            wayland
            libxkbcommon
            egl-wayland
          ];
          x11Deps = with pkgs; [
            libGL
            libx11
            libxcursor
            libxext
            libxfixes
            libxi
            libxinerama
            libxrandr
            libxrender
          ];
        in
        {
          devShells.default = pkgs.mkShell {
            name = "zig-raylib-template";
            packages = [
              zig
              zls
              pkgs.just
              pkgs.python3
            ]
            ++ pkgs.lib.optionals pkgs.stdenv.isLinux [
              pkgs.wayland-scanner
            ];
            buildInputs = pkgs.lib.optionals pkgs.stdenv.isLinux (waylandDeps ++ x11Deps);
          };
        };
    };
}
