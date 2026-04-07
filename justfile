default: run

build:
    zig build

run:
    zig build run

[linux]
build-x11:
    zig build -Dlinux_display_backend=X11

[linux]
run-x11:
    zig build run -Dlinux_display_backend=X11

build-web:
    zig build -Dtarget=wasm32-emscripten

[linux]
run-web: build-web
    (sleep 0.5 && xdg-open http://localhost:8080/zig-raylib-template.html) &
    python3 -m http.server 8080 --directory zig-out/web/

[macos]
run-web: build-web
    (sleep 0.5 && open http://localhost:8080/zig-raylib-template.html) &
    python3 -m http.server 8080 --directory zig-out/web/

[windows]
run-web: build-web
    start http://localhost:8080/zig-raylib-template.html
    python3 -m http.server 8080 --directory zig-out/web/

build-windows:
    zig build -Dtarget=x86_64-windows

build-windows-arm:
    zig build -Dtarget=aarch64-windows

build-linux-x86-wayland:
    zig build -Dtarget=x86_64-linux -Dlinux_display_backend=Wayland

build-linux-x86-x11:
    zig build -Dtarget=x86_64-linux -Dlinux_display_backend=X11

build-linux-arm-wayland:
    zig build -Dtarget=aarch64-linux -Dlinux_display_backend=Wayland

build-linux-arm-x11:
    zig build -Dtarget=aarch64-linux -Dlinux_display_backend=X11

build-mac:
    zig build -Dtarget=aarch64-macos

build-mac-x86:
    zig build -Dtarget=x86_64-macos
