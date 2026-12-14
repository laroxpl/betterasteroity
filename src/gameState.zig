const std = @import("std");
const rl = @import("raylib");
const load = @import("load.zig");
const allocator = std.heap.page_allocator;
const Player = @import("player.zig");
const Menu = @import("menu.zig");

//reading what state game is currently in (of course...)
//add launching game state later (!important)
pub var state: State = undefined;
//random number which will be held for entirety of the session
pub var timestamp: u64 = undefined;
pub var seed: std.Random.Xoshiro256 = undefined;

const Render = enum{
    preload_menu,
    menu,
    load,
    game,
};
const State = struct{
    render: Render,
    timer: f32,
    pub fn Current(self: State)!void{
        switch(self.render){
            .preload_menu => {
                Menu.PreLoad();
                std.debug.print("loaded menu\n",.{});
                state.render = .menu;
            },
            .menu => {
                try Menu.update();
                Menu.draw();
            },
            .load => {
                return;
            },
            .game => {
                return;
            },
        }
    }
};
