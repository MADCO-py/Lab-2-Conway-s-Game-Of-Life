const rl = @import("raylib");
const std = @import("std");

// El framebuffer es MAS CHICO que la ventana (100x100), y despues lo
// escalamos para que se vea grande. Cada celda del juego = 1 pixel del framebuffer.
const fbWidth: i32 = 128;
const fbHeight: i32 = 64;
const scale: i32 = 6; // pixeles mas chicos que la version anterior
const screenWidth: i32 = fbWidth * scale;
const screenHeight: i32 = fbHeight * scale;

// colores estilo Flipper Zero: naranja de la carcasa + negro puro (LCD monocromatico)
const flipperOrange = rl.Color{ .r = 255, .g = 130, .b = 0, .a = 255 };

const Grid = [fbHeight][fbWidth]bool;

// ===================== LA UNICA FUNCION QUE DIBUJA =====================
// Todo lo que se pinta en pantalla pasa por aca. Pone un pixel en el
// framebuffer (una Image de raylib que vive en CPU), con chequeo de limites.
fn point(image: *rl.Image, x: i32, y: i32, color: rl.Color) void {
    if (x < 0 or x >= fbWidth or y < 0 or y >= fbHeight) return;
    rl.imageDrawPixel(image, x, y, color);
}

// Le da el color a una celda segun si esta viva o muerta.
fn getColor(alive: bool) rl.Color {
    return if (alive) .black else flipperOrange;
}

// Cuenta los 8 vecinos vivos de una celda, con el borde "enrollado"
// (toroidal): el lado derecho se conecta con el izquierdo, arriba con
// abajo. Esto da patrones mas interesantes (los gliders dan la vuelta
// entera al mapa en vez de desaparecer al llegar al borde).
fn countNeighbors(grid: *const Grid, r: i32, c: i32) u8 {
    var count: u8 = 0;
    var dr: i32 = -1;
    while (dr <= 1) : (dr += 1) {
        var dc: i32 = -1;
        while (dc <= 1) : (dc += 1) {
            if (dr == 0 and dc == 0) continue;
            const nr: usize = @intCast(@mod(r + dr, fbHeight));
            const nc: usize = @intCast(@mod(c + dc, fbWidth));
            if (grid[nr][nc]) count += 1;
        }
    }
    return count;
}

// ===================== EL ALGORITMO COMPLETO ACA =====================
// Recorre cada celda, aplica las 4 reglas de Conway, y dibuja el
// resultado con point(). Como se recorre TODO el framebuffer siempre,
// no hace falta limpiar nada antes: cada pixel se vuelve a pintar
// (blanco o negro) en cada frame.
fn render(image: *rl.Image, current: *const Grid, next: *Grid) void {
    var r: i32 = 0;
    while (r < fbHeight) : (r += 1) {
        var c: i32 = 0;
        while (c < fbWidth) : (c += 1) {
            const n = countNeighbors(current, r, c);
            const alive = current[@intCast(r)][@intCast(c)];

            // las 4 reglas de Conway:
            const willLive = if (alive)
                (n == 2 or n == 3) // sobrepoblacion / subpoblacion -> muere; 2-3 -> sobrevive
            else
                (n == 3); // reproduccion: nace con exactamente 3 vecinos

            next[@intCast(r)][@intCast(c)] = willLive;
            point(image, c, r, getColor(willLive));
        }
    }
}

fn placePattern(grid: *Grid, ox: i32, oy: i32, pattern: []const [2]i32) void {
    for (pattern) |cell| {
        const x = ox + cell[0];
        const y = oy + cell[1];
        if (x >= 0 and x < fbWidth and y >= 0 and y < fbHeight) {
            grid[@intCast(y)][@intCast(x)] = true;
        }
    }
}

// ==== los 10 organismos (generados desde su dibujo ascii estandar) ====

const pattern_glider = [_][2]i32{ .{ 1, 0 }, .{ 2, 1 }, .{ 0, 2 }, .{ 1, 2 }, .{ 2, 2 } };

const pattern_lwss = [_][2]i32{ .{ 1, 0 }, .{ 4, 0 }, .{ 0, 1 }, .{ 0, 2 }, .{ 4, 2 }, .{ 0, 3 }, .{ 1, 3 }, .{ 2, 3 }, .{ 3, 3 } };

const pattern_toad = [_][2]i32{ .{ 1, 0 }, .{ 2, 0 }, .{ 3, 0 }, .{ 0, 1 }, .{ 1, 1 }, .{ 2, 1 } };

const pattern_beacon = [_][2]i32{ .{ 0, 0 }, .{ 1, 0 }, .{ 0, 1 }, .{ 1, 1 }, .{ 2, 2 }, .{ 3, 2 }, .{ 2, 3 }, .{ 3, 3 } };

const pattern_pulsar = [_][2]i32{ .{ 2, 0 }, .{ 3, 0 }, .{ 4, 0 }, .{ 8, 0 }, .{ 9, 0 }, .{ 10, 0 }, .{ 0, 2 }, .{ 5, 2 }, .{ 7, 2 }, .{ 12, 2 }, .{ 0, 3 }, .{ 5, 3 }, .{ 7, 3 }, .{ 12, 3 }, .{ 0, 4 }, .{ 5, 4 }, .{ 7, 4 }, .{ 12, 4 }, .{ 2, 5 }, .{ 3, 5 }, .{ 4, 5 }, .{ 8, 5 }, .{ 9, 5 }, .{ 10, 5 }, .{ 2, 7 }, .{ 3, 7 }, .{ 4, 7 }, .{ 8, 7 }, .{ 9, 7 }, .{ 10, 7 }, .{ 0, 8 }, .{ 5, 8 }, .{ 7, 8 }, .{ 12, 8 }, .{ 0, 9 }, .{ 5, 9 }, .{ 7, 9 }, .{ 12, 9 }, .{ 0, 10 }, .{ 5, 10 }, .{ 7, 10 }, .{ 12, 10 }, .{ 2, 12 }, .{ 3, 12 }, .{ 4, 12 }, .{ 8, 12 }, .{ 9, 12 }, .{ 10, 12 } };

const pattern_pentadecathlon = [_][2]i32{ .{ 2, 0 }, .{ 7, 0 }, .{ 0, 1 }, .{ 1, 1 }, .{ 3, 1 }, .{ 4, 1 }, .{ 5, 1 }, .{ 6, 1 }, .{ 8, 1 }, .{ 9, 1 }, .{ 2, 2 }, .{ 7, 2 } };

const pattern_diehard = [_][2]i32{ .{ 6, 0 }, .{ 0, 1 }, .{ 1, 1 }, .{ 1, 2 }, .{ 2, 2 }, .{ 3, 2 }, .{ 7, 2 } };

const pattern_rpentomino = [_][2]i32{ .{ 1, 0 }, .{ 2, 0 }, .{ 0, 1 }, .{ 1, 1 }, .{ 1, 2 } };

const pattern_exploder = [_][2]i32{ .{ 0, 0 }, .{ 2, 0 }, .{ 4, 0 }, .{ 0, 1 }, .{ 4, 1 }, .{ 0, 2 }, .{ 4, 2 }, .{ 0, 3 }, .{ 4, 3 }, .{ 0, 4 }, .{ 2, 4 }, .{ 4, 4 } };

// el gosper glider gun: dispara un glider nuevo cada 30 generaciones, para siempre
const pattern_gosper_gun = [_][2]i32{ .{ 24, 0 }, .{ 22, 1 }, .{ 24, 1 }, .{ 12, 2 }, .{ 13, 2 }, .{ 20, 2 }, .{ 21, 2 }, .{ 34, 2 }, .{ 35, 2 }, .{ 11, 3 }, .{ 15, 3 }, .{ 20, 3 }, .{ 21, 3 }, .{ 34, 3 }, .{ 35, 3 }, .{ 0, 4 }, .{ 1, 4 }, .{ 10, 4 }, .{ 16, 4 }, .{ 20, 4 }, .{ 21, 4 }, .{ 0, 5 }, .{ 1, 5 }, .{ 10, 5 }, .{ 14, 5 }, .{ 16, 5 }, .{ 17, 5 }, .{ 22, 5 }, .{ 24, 5 }, .{ 10, 6 }, .{ 16, 6 }, .{ 24, 6 }, .{ 11, 7 }, .{ 15, 7 }, .{ 12, 8 }, .{ 13, 8 } };

pub fn main() anyerror!void {
    rl.initWindow(screenWidth, screenHeight, "juego de la vida - laboratorio (flipper zero)");
    defer rl.closeWindow();
    rl.setTargetFPS(30);

    var image = rl.genImageColor(fbWidth, fbHeight, flipperOrange);
    defer rl.unloadImage(image);

    var gridA: Grid = std.mem.zeroes(Grid);
    var gridB: Grid = std.mem.zeroes(Grid);

    // ---- patron inicial: 10 organismos clasicos distribuidos por el mapa ----
    placePattern(&gridA, 2, 2, &pattern_gosper_gun); // el cañon: no para de disparar gliders
    placePattern(&gridA, 60, 2, &pattern_pulsar); // oscilador grande, periodo 3
    placePattern(&gridA, 90, 5, &pattern_pentadecathlon); // oscilador periodo 15
    placePattern(&gridA, 110, 10, &pattern_rpentomino); // metusalen: dura 1103 generaciones
    placePattern(&gridA, 5, 45, &pattern_lwss); // naves livianas
    placePattern(&gridA, 30, 50, &pattern_lwss);
    placePattern(&gridA, 55, 45, &pattern_lwss);
    placePattern(&gridA, 100, 20, &pattern_glider);
    placePattern(&gridA, 15, 30, &pattern_glider);
    placePattern(&gridA, 80, 50, &pattern_glider);
    placePattern(&gridA, 45, 20, &pattern_toad); // oscilador simple
    placePattern(&gridA, 70, 30, &pattern_beacon); // oscilador simple
    placePattern(&gridA, 100, 40, &pattern_diehard); // metusalen: dura 130 generaciones
    placePattern(&gridA, 35, 35, &pattern_exploder);

    var current: *Grid = &gridA;
    var next: *Grid = &gridB;

    const texture = try rl.loadTextureFromImage(image);
    defer rl.unloadTexture(texture);
    rl.setTextureFilter(texture, .point); // pixelado nitido, no borroso al escalar

    // arranca corriendo solo, no hace falta apretar nada
    var running = true;
    var stepTimer: f32 = 0.0;
    const stepInterval: f32 = 0.08; // segundos entre generacion y generacion

    while (!rl.windowShouldClose()) {
        const dt = rl.getFrameTime();

        // SPACE es solo por si queres pausar para mirar algo con calma,
        // el juego arranca solo sin necesitar tocar nada
        if (rl.isKeyPressed(.space)) running = !running;

        if (running) {
            stepTimer += dt;
            if (stepTimer >= stepInterval) {
                stepTimer = 0.0;
                render(&image, current, next);
                rl.updateTexture(texture, image.data);
                const tmp = current;
                current = next;
                next = tmp;
            }
        }

        rl.beginDrawing();
        defer rl.endDrawing();
        rl.clearBackground(flipperOrange);
        rl.drawTextureEx(texture, .{ .x = 0, .y = 0 }, 0, @floatFromInt(scale), .white);
    }
}
