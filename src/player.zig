const std = @import("std");
const rl = @import("raylib");
const load = @import("load.zig");

pub const Space = struct{
    position: rl.Vector2,
    scale: f32,
    current_speed: rl.Vector2,
    speed: f32,
    max_speed: f32,
    direction: rl.Vector2,
    pub fn spawn(pos: rl.Vector2)Space{
        return Space{
            .position = pos,
            .scale = 1,
            .current_speed = .{.x = 0, .y = 0},
            .speed = 0.5,
            .max_speed = 5,
            .direction = .{.x = 0, .y = 0},
        };
    }
    fn movePlayer(self: *Space)void{
        //if(self.current_speed.x == 0 and self.current_speed.y == 0)
        //    self.direction = .none;

        if(self.current_speed.x > 0){
            self.position.x += self.current_speed.x * self.direction.x;
        }
        if(self.direction.x < 0)
            self.direction.x += 0.2;
        if(self.direction.x > 0)
            self.direction.x -= 0.2;

        if(self.current_speed.y > 0){
            self.position.y += self.current_speed.y * self.direction.y;
        }
        if(self.direction.y < 0)
            self.direction.y += 0.2;
        if(self.direction.y > 0)
            self.direction.y -= 0.2;
    }
    pub fn handleInput(self: *Space)void{
        const before_input_speed: rl.Vector2 = self.current_speed;
        if(rl.IsKeyDown(rl.KEY_W)){
            self.current_speed.y += self.speed;
            self.direction.y = -1;
        }
        if(rl.IsKeyDown(rl.KEY_S)){
            self.current_speed.y += self.speed;
            self.direction.y = 1;
        }
        if(rl.IsKeyDown(rl.KEY_A)){
            self.current_speed.x += self.speed;
            self.direction.x = -1;
        }
        if(rl.IsKeyDown(rl.KEY_D)){
            self.current_speed.x += self.speed;
            self.direction.x = 1;
        }
        self.movePlayer();
        if(self.current_speed.x > self.max_speed) self.current_speed.x = self.max_speed;
        if(self.current_speed.y > self.max_speed) self.current_speed.y = self.max_speed;
        if(before_input_speed.x == self.current_speed.x and self.current_speed.x > 0)self.current_speed.x -= self.speed;
        if(before_input_speed.y == self.current_speed.y and self.current_speed.y > 0)self.current_speed.y -= self.speed;

        std.debug.print("current speed x: {d:.2}, y: {d:.2}\n",.{self.current_speed.x, self.current_speed.y});

        //if(self.current_speed.x == 0 and self.current_speed.y == 0)
        //    self.direction = .none;

        //if(self.current_speed.x > 0){
        //    self.position.x += self.current_speed.x * self.direction.x;
        //}
        //if(self.direction.x < 0)
        //    self.direction.x += 0.2;
        //if(self.direction.x > 0)
        //    self.direction.x -= 0.2;

        //if(self.current_speed.y > 0){
        //    self.position.y += self.current_speed.y * self.direction.y;
        //}
        //if(self.direction.y < 0)
        //    self.direction.y += 0.2;
        //if(self.direction.y > 0)
        //    self.direction.y -= 0.2;
        //switch(self.direction){
        //    .up => {
        //        self.position.y -= self.current_speed.y;
        //    },
        //    .down => {
        //        self.position.y += self.current_speed.y;
        //    },
        //    .left => {
        //        self.position.x -= self.current_speed.x;
        //    },
        //    .right => {
        //        self.position.x += self.current_speed.x;
        //    },
        //    else => return,
        //}
    }
};
const Direction = enum{
    up,
    down,
    left,
    right,
    none
};
