<img width="800" height="449" alt="GIF" src="https://github.com/user-attachments/assets/7102ab01-642d-4939-a39c-fcac41172681" />
# Juego de la Vida (Conway) - Laboratorio

Implementado usando UNICAMENTE la funcion `point()` para dibujar (ver
`src/main.zig`). El framebuffer es de 100x100 (mas chico que la ventana,
600x600) y se escala 6x para visualizarlo.

## Arquitectura pedida por el enunciado

- `point(image, x, y, color)`: la unica funcion que dibuja. Pone un pixel
  en el framebuffer con chequeo de limites.
- `getColor(alive)`: da blanco si la celula esta viva, negro si esta muerta.
- `render(image, current, next)`: tiene el algoritmo completo. Recorre
  cada celda, cuenta vecinos, aplica las 4 reglas de Conway, y dibuja el
  resultado con `point()`. No hace falta limpiar el framebuffer antes:
  se recorre y se vuelve a pintar TODO cada frame.
- Bordes tipo "loop" (toroidal): el borde derecho conecta con el
  izquierdo, arriba con abajo (via `@mod` en `countNeighbors`).
- El juego arranca solo, sin necesitar tocar nada. `SPACE` pausa/reanuda
  por si queres mirar algo con calma.

## Patron inicial (10 organismos)

1. Gosper Glider Gun - dispara un glider nuevo cada 30 generaciones, para siempre
2. Pulsar - oscilador de periodo 3
3. Pentadecathlon - oscilador de periodo 15
4. 3x Lightweight Spaceship (LWSS) - naves que viajan en linea recta
5. 3x Glider - la nave mas simple
6. Toad - oscilador simple
7. Beacon - oscilador simple
8. Diehard - metusalen, tarda 130 generaciones en estabilizarse
9. R-pentomino - metusalen, tarda 1103 generaciones en estabilizarse
10. Exploder

## Como correr

```
zig build run
```

## Como grabar el GIF para la entrega

En Linux, con ffmpeg (`sudo apt install ffmpeg` si no lo tenes):

```bash
# 1. grabar un video corto de la pantalla (ajusta -video_size a tu resolucion)
ffmpeg -f x11grab -video_size 600x600 -framerate 30 -i :0.0+0,0 -t 15 grab.mp4

# 2. convertir el video a gif
ffmpeg -i grab.mp4 -vf "fps=15,scale=600:-1:flags=lanczos" -loop 0 out.gif
```

O mas simple: grabar con `SimpleScreenRecorder` (`sudo apt install
simplescreenrecorder`) y despues convertir el .mp4 a .gif con el segundo
comando de arriba.

El gif final va: (1) en este README, y (2) subido al servidor de Discord
de la clase, tal como pide el enunciado.
