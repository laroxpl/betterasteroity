const std = @import("std");
const rl = @import("raylib");
const load = @import("load.zig");
const allocator = std.heap.page_allocator;
const seed = &@import("gameState.zig").seed;

var debug_mode: bool = false;
var buttons: [4]Button = undefined;
var bg_state: BackgroundState = .{};
const BackgroundState = struct{
    asteroids_timer: f32 = 0,
    time_to_spawn: f32 = 1,
    asteroids: [20]AliveAsteroids = @splat(.{}),
    falling_star_timer: f32 = 0,
    falling_star_when_spawn: f32 = 2,
    falling_star: std.ArrayList(?FallingStar) = .empty,
};
pub fn PreLoad()void{
    buttons[0] = Button.create(.new_game);
    buttons[0].position = .{.x = 200, .y = 200};
    buttons[1] = Button.create(.load_game);
    buttons[1].position = .{.x = 200, .y = 300};
    buttons[2] = Button.create(.settings);
    buttons[2].position = .{.x = 200, .y = 400};
    buttons[3] = Button.create(.quit);
    buttons[3].position = .{.x = 200, .y = 500};
}
pub fn update()!void{
    debug_mode = true;

    bg_state.asteroids_timer += rl.GetFrameTime();
    bg_state.falling_star_timer += rl.GetFrameTime();
    if(bg_state.falling_star_timer >= bg_state.falling_star_when_spawn){
        bg_state.falling_star_timer = 0;
        bg_state.falling_star_when_spawn = @as(f32, @floatFromInt(seed.random().intRangeAtMost(i8, 4, 5)));

        const fs = FallingStar.init(seed.random());
        try bg_state.falling_star.append(
            allocator,
            fs,
        );
    }
    for(0..bg_state.falling_star.items.len)|i|{
        if(bg_state.falling_star.items[i])|*fs|{
            try fs.update();
            if(fs.shouldDestroy())
                _ = bg_state.falling_star.orderedRemove(i);
        }
    }
    for(&bg_state.asteroids, 0..)|*ast, i|{
        if(ast.interface != null){
            if(ast.interface.?.destroy()){
                ast.data = null;
                ast.interface = null;
                continue;
            }
            ast.interface.?.update();
        }
        if(ast.data == null){
            if(bg_state.asteroids_timer > bg_state.time_to_spawn){
                bg_state.asteroids_timer = 0;
                bg_state.time_to_spawn = 3 * seed.random().float(f32);
                ast.data = Asteroid.init(
                    seed.random(),
                    @floatFromInt(rl.GetRenderWidth()),
                    @floatFromInt(rl.GetRenderHeight()),
                );
                ast.interface = Interface.init(&ast.data);
                break;
            }
        }
    }
    for(&buttons)|*btn|{
        btn.update();
    }
}
pub fn draw()void{
    rl.DrawTextureEx(load.textures.menu_bg, .{.x = 0, .y = 0}, 0, 0.8, rl.WHITE);
    for(0..bg_state.falling_star.items.len)|i|{
        if(bg_state.falling_star.items[i])|fs|{
            fs.draw();
        }
    }
    if(debug_mode){
        std.debug.print("\x1Bc\n",.{});
        for(0..bg_state.falling_star.items.len)|i|{
            if(bg_state.falling_star.items[i])|fs|{
                std.debug.print(
                    "falling_star {d}: {any}, {any}\n",
                    .{i, fs.vector2,
                        fs.direction}
                );
            }
        }
    }
    for(bg_state.asteroids, 0..)|ast, i|{
        if(ast.data != null){
            ast.interface.?.draw();
        }
    }
    //if(debug_mode){
    //    for(bg_state.asteroids, 0..)|ast, i|{
    //        if(ast.data == null)
    //            std.debug.print("ast {d}: empty\n",.{i})
    //        else
    //            std.debug.print("asteroid {d}: {any}\n",.{i, ast.data.?.vector2});
    //    }
    //}
    for(buttons)|btn|{
        btn.draw();
    }
}
const AliveAsteroids = struct{
    interface: ?Interface = null,
    data: ?Asteroid = null,
};
const Interface = struct{
    ptr: *anyopaque,
    update_fn: *const fn(*anyopaque)void,
    draw_fn: *const fn(*anyopaque)void,
    destroy_fn: *const fn(*anyopaque)bool,

    pub fn init(self: anytype)Interface{
        const T = @TypeOf(self);

        const gen = struct{
            pub fn update(ptr: *anyopaque)void{
                const obj: T = @alignCast(@ptrCast(ptr));  
                return obj.*.?.update();
            }
            pub fn draw(ptr: *anyopaque)void{
                const obj: T = @alignCast(@ptrCast(ptr));  
                return obj.*.?.draw();
            }
            pub fn destroy(ptr: *anyopaque)bool{
                const obj: T = @alignCast(@ptrCast(ptr));  
                return obj.*.?.destroy();
            }
        };
        return .{
            .ptr = self,
            .update_fn = gen.update,
            .draw_fn = gen.draw,
            .destroy_fn = gen.destroy,
        };
    }
    pub fn update(self: Interface)void{
        self.update_fn(self.ptr);
    }
    pub fn draw(self: Interface)void{
        self.draw_fn(self.ptr);
    }
    pub fn destroy(self: Interface)bool{
        return self.destroy_fn(self.ptr);
    }
};

const Asteroid = struct{
    vector2: rl.Vector2,
    rgb: rl.Color,
    rotation: f32,
    texture: rl.Texture2D,
    speed: f32 = 1.4,
    scale: f32,

    pub fn init(rng: std.Random, x: f32, y: f32)Asteroid{
        var scaling = rng.float(f32);
        if(scaling < 0.05) scaling = 0.05;
        return Asteroid{
            .vector2 = .{.x = x, .y = y * rng.float(f32) + 50},
            .rgb = .{.r = 255, .g = 255, .b = 255, .a = 255},
            .rotation = scaling,
            .texture = load.textures.bg_asteroid,
            .scale = 3 * scaling,
        };
    }
    fn update(self: *Asteroid)void{
        self.vector2.x -= self.speed * self.scale;
    }
    fn draw(self: Asteroid)void{
        //rl.DrawTextureEx(self.texture, self.vector2, 360 * self.rotation, self.scale, rl.WHITE);
        const width: f32 = @floatFromInt(self.texture.width);
        const height: f32 = @floatFromInt(self.texture.width);
        rl.DrawTexturePro(
            self.texture,
            .{
                .x = 0,
                .y = 0,
                .width = width,
                .height = height,
            },
            .{
                .x = self.vector2.x,
                .y = self.vector2.y,
                .width = width * self.scale,
                .height = height * self.scale,
            },
            .{
                .x = width / 2,
                .y = height / 2,
            },
            360 * self.rotation,
            rl.WHITE,
        );
    }
    fn destroy(self: Asteroid)bool{
        if(self.vector2.x <= -300)
            return true;
        return false;
    }
    fn behaviour(self: *Asteroid)void{
        //move to left
        //change it later to very slow good looking asteroid to make it feel like its far away
        //and the speed is based on size, which should be added later
        self.vector2.x -= self.speed * self.scale;
    }
};
const Direction = enum{
    left,
    right,
    up,
    down,
};
const FallingStar = struct{
    vector2: rl.Vector2 = .{.x = -100, .y = -100},
    rgb: rl.Color = .{.r = 255, .g = 255, .b = 255, .a = 255},
    texture: rl.Texture2D,
    speedXY: rl.Vector2,
    scale: f32,
    //direction FROM WHICH falling star is coming from
    direction: Direction,
    tail: std.ArrayList(StarTailPoint) = .empty,

    pub fn init(rng: std.Random)FallingStar{
        const direction = rng.enumValue(Direction);
        const texture = load.textures.bg_falling_star;
        const scale = 2 * rng.float(f32);
        switch(direction){
            .left => {
                return FallingStar{
                    .vector2 = .{
                        .x = 0 - @as(f32, @floatFromInt(texture.width)),
                        .y = @as(f32, @floatFromInt(rl.GetScreenHeight())) * rng.float(f32), 
                    },
                    .texture = texture,
                    .speedXY = .{
                        .x = @floatFromInt(rng.intRangeAtMost(i8, 8, 15)),
                        .y = @floatFromInt(rng.intRangeAtMost(i8, -9, 9)),
                    },
                    .direction = direction,
                    .scale = scale,
                };
            },
            .right => {
                return FallingStar{
                    .vector2 = .{
                        .x = @as(f32, @floatFromInt(rl.GetScreenWidth())) + @as(f32, @floatFromInt(texture.width)),
                        .y = @as(f32, @floatFromInt(rl.GetScreenHeight())) * rng.float(f32), 
                    },
                    .texture = texture,
                    .speedXY = .{
                        .x = @floatFromInt(rng.intRangeAtMost(i8, -15, -8)),
                        .y = @floatFromInt(rng.intRangeAtMost(i8, -9, 9)),
                    },
                    .direction = direction,
                    .scale = scale,
                };
            },
            .up => {
                return FallingStar{
                    .vector2 = .{
                        .x = @as(f32, @floatFromInt(rl.GetScreenWidth())) * rng.float(f32),
                        .y = 0 - @as(f32, @floatFromInt(texture.height)), 
                    },
                    .texture = texture,
                    .speedXY = .{
                        .x = @floatFromInt(rng.intRangeAtMost(i8, -9, 9)),
                        .y = @floatFromInt(rng.intRangeAtMost(i8, 8, 15)),
                    },
                    .direction = direction,
                    .scale = scale,
                };
            },
            .down => {
                return FallingStar{
                    .vector2 = .{
                        .x = @as(f32, @floatFromInt(rl.GetScreenWidth())) * rng.float(f32),
                        .y = @as(f32, @floatFromInt(rl.GetScreenHeight())) + @as(f32, @floatFromInt(texture.height)), 
                    },
                    .texture = load.textures.bg_falling_star,
                    .speedXY = .{
                        .x = @floatFromInt(rng.intRangeAtMost(i8, -9, 9)),
                        .y = @floatFromInt(rng.intRangeAtMost(i8, -15, -8)),
                    },
                    .direction = direction,
                    .scale = scale,
                };
            },
        }
    }
    pub fn update(self: *FallingStar)!void{
        self.behaviour();
        try self.updateTail();
    }
    fn updateTail(self: *FallingStar)!void{
        const width = @as(f32, @floatFromInt(self.texture.width)) * self.scale;
        const height = @as(f32, @floatFromInt(self.texture.height)) * self.scale;
        try self.tail.append(allocator, .{
            .vector2 = .{
                .x = self.vector2.x + width / 2,
                .y = self.vector2.y + height / 2,
            },
            .alpha = 255,
            .scale = self.scale - 0.2,
        });
    }
    pub fn draw(self: FallingStar)void{
        //also creating line along the tail
        for(0..self.tail.items.len)|i|{
            const point = self.tail.items[i];
            const width = @as(f32, @floatFromInt(self.texture.width)) * point.scale;
            const height = @as(f32, @floatFromInt(self.texture.height)) * point.scale;

            rl.DrawTexturePro(
                self.texture,
                .{
                    .x = 0,
                    .y = 0,
                    .width = @floatFromInt(self.texture.width),
                    .height = @floatFromInt(self.texture.height),
                },
                .{
                    .x = point.vector2.x,
                    .y = point.vector2.y,
                    .width = width,
                    .height = height,
                },
                .{
                    .x = width / 2,
                    .y = height / 2,
                },
                0,
                .{
                    .r = 255,
                    .g = 255,
                    .b = 255,
                    .a = point.alpha,
                });
            if(i > 0){
                const previous = self.tail.items[i - 1];
                const current = point;
                const thickness = current.scale * 3;
                if(thickness <= 0.1) continue;
                rl.DrawLineEx(
                    previous.vector2,
                    current.vector2,
                    thickness, 
                    rl.WHITE,
                );
            }
        }
    }
    pub fn shouldDestroy(self: FallingStar)bool{
        switch(self.direction){
            .left => {
                if(self.vector2.x >= @as(f32, @floatFromInt(rl.GetScreenWidth())) + 200)
                    return true;
                },
                .right => {
                    if(self.vector2.x <= -200)
                        return true;
                    },
                .up => {
                if(self.vector2.y >= @as(f32, @floatFromInt(rl.GetScreenHeight())) + 200)
                    return true;
                },
                .down => {
                    if(self.vector2.y <= -200)
                        return true;
                    },
                }
        return false;
    }
    fn behaviour(self: *FallingStar)void{
        //falling star
        self.vector2.x += self.speedXY.x; 
        self.vector2.y += self.speedXY.y; 

        //tail
        if(self.tail.items.len > 25){
            _ = self.tail.orderedRemove(0);
        }
        for(0..self.tail.items.len)|i|{
            if(self.tail.items[i].alpha > 15)
                self.tail.items[i].alpha -= 15;

            if(self.tail.items[i].scale >= 0)
                self.tail.items[i].scale -= 0.1;
        }
    }
};
const StarTailPoint = struct{
    vector2: rl.Vector2,
    alpha: u8 = 255,
    scale: f32 = 0.6,
};
const BtnType = enum{
    none,
    new_game,
    load_game,
    settings,
    quit,
    unique,
};
const Button = struct{
    position: rl.Vector2,
    size: rl.Vector2,
    hover: bool,
    typ: BtnType,  
    color: rl.Color,
    pub fn create(t: BtnType)Button{
        return .{
            .position = .{.x = 0, .y = 0},
            .size = .{.x = 200, .y = 80},
            .hover = false,
            .typ = t,
            .color = .{.r = 255, .g = 255, .b = 255, .a = 255},
        };
    }
    pub fn update(self: *Button)void{
        self.hover_over();
    }
    pub fn draw(self: Button)void{
        switch(self.typ){
            .none => return,
            .new_game =>{
                rl.DrawRectangleV(self.position, self.size, self.color); 
            },
            .load_game=>{
                rl.DrawRectangleV(self.position, self.size, self.color); 
            },
            .settings=>{
                rl.DrawRectangleV(self.position, self.size, self.color); 
            },
            .quit=>{
                rl.DrawRectangleV(self.position, self.size, self.color); 
            },
            else => return,
        }
    }
    fn hover_over(self: *Button)void{
        const mouse_pos = rl.GetMousePosition();
        if(mouse_pos.x >= self.position.x and self.position.x + self.size.x > mouse_pos.x
            and mouse_pos.y >= self.position.y and self.position.y + self.size.y > mouse_pos.y){
            self.color = rl.YELLOW;
        }else{
            self.color = rl.WHITE;
        }
    }
};
