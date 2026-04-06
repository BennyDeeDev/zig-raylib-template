const rl = @cImport({
    @cInclude("raylib.h");
});

const screen_width = 800;
const screen_height = 450;

const GameScene = struct {
    fn init() GameScene {
        return .{};
    }

    fn update(self: *GameScene) void {
        _ = self;
    }

    fn draw(self: GameScene) void {
        _ = self;
        rl.DrawText("Hello, World!", 190, 200, 20, rl.LIGHTGRAY);
    }
};

const Scene = union(enum) {
    game: GameScene,

    fn init() Scene {
        return .{ .game = GameScene.init() };
    }

    fn update(self: *Scene) void {
        switch (self.*) {
            .game => |*s| s.update(),
        }
    }

    fn draw(self: Scene) void {
        switch (self) {
            .game => |s| s.draw(),
        }
    }
};

pub fn main() void {
    rl.SetConfigFlags(rl.FLAG_WINDOW_HIGHDPI);
    rl.InitWindow(screen_width, screen_height, "zig-raylib-template");
    defer rl.CloseWindow();

    rl.SetTargetFPS(60);

    var scene = Scene.init();

    while (!rl.WindowShouldClose()) {
        scene.update();
        rl.BeginDrawing();
        defer rl.EndDrawing();
        rl.ClearBackground(rl.BLACK);
        scene.draw();
    }
}
