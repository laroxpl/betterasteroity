const std = @import("std");
const Io = std.Io;
const rl = @import("raylib");
const gs = @import("./gameState.zig");
const load = @import("./load.zig");

pub fn main(init: std.process.Init) !void {
    const io = init.io;
    rl.InitWindow(rl.GetScreenWidth(), rl.GetScreenHeight(), "300");
    defer rl.CloseWindow();
    rl.SetTargetFPS(60);
    //current window while initializing
    gs.state.render = .preload_menu; 
    //loading all textures
    load.textures = .init();
    //current time which is used as random number that'll create anything in the game (fr fr)
    gs.timestamp = @bitCast(@as(i64, std.Io.Timestamp.now(io, .real).toSeconds()));
    gs.seed = std.Random.Xoshiro256.init(gs.timestamp);
    while(!rl.WindowShouldClose()){
        rl.BeginDrawing();
        defer rl.EndDrawing();
        rl.ClearBackground(rl.BLACK);
        try gs.state.Current();
    }
}
