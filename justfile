default: run

build:
    zig build

run:
    zig build run

run-x11:
    zig build run -Dlinux_display_backend=X11

web:
    zig build -Dtarget=wasm32-emscripten

[linux]
serve: web
    (sleep 0.5 && xdg-open http://localhost:8080/zig-raylib-template.html) &
    python3 -m http.server 8080 --directory zig-out/web/

[macos]
serve: web
    (sleep 0.5 && open http://localhost:8080/zig-raylib-template.html) &
    python3 -m http.server 8080 --directory zig-out/web/
