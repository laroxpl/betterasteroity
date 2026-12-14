const std = @import("std");
const rl = @import("raylib");

//loading all game textuers at the beginning (check main)
pub var textures: Texture = undefined;
const Texture = struct{
    bg_asteroid: rl.Texture2D,
    bg_falling_star: rl.Texture2D,
    menu_bg: rl.Texture2D,
    pub fn init()Texture{
        return Texture{
            .bg_asteroid = rl.LoadTexture("./src/Images/bgAsteroid.png"),
            .bg_falling_star = rl.LoadTexture("./src/Images/bgFallingStar.png"),
            .menu_bg = rl.LoadTexture("./src/Images/bg.png"),
        };
    }
};
