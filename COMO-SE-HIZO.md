# ☢️ Dr. Atominus v2.2 — cómo se ha hecho

> Nota: este documento se ha reconstruido desde el lanzador y el
> readme del paquete v2.2 publicado. El pack de documentación
> completo del autor quedó pendiente de reenvío; cuando llegue,
> sustituirá a esta reconstrucción con el historial por versiones.

## El problema: GameMaker YYC

Dr. Atominus está hecho en GameMaker con compilación YYC: el código
va compilado a nativo dentro del runner, sin el bytecode que
GMLoaderNext/gmloader necesita para reinterpretarlo en ARM. Esa vía,
la habitual en ports GameMaker, aquí es imposible.

La alternativa es la del patrón Momodora: ejecutar el **runner Linux
original de la copia de Steam del usuario** (BYOF) traducido con
box64/box86 dentro de WestonPack, que aporta el entorno X11/GL
(crusty_glx_gl4es) sobre la Mali.

## BYOF y el depot correcto

- App de Steam: **1294750**. Depot Linux: **1294752**
  (`download_depot 1294750 1294752` en la consola de Steam).
- El zip no trae el juego: `gamedata/` va vacío (solo `.gitkeep`) y
  el usuario copia todo el contenido suelto del depot dentro.
- El lanzador comprueba que haya runner ELF y `.unx` en `gamedata/`;
  si faltan, avisa por pantalla con el comando del depot y sale. El
  depot de Windows no sirve para esta ruta.

## Detección de la clase ELF: box64 o box86

El lanzador no asume la arquitectura del runner: lee los 5 primeros
bytes de cada candidato en `gamedata/` (magic ELF + clase) y elige
el ELF mayor como runner.

- Clase 2 (x86_64) → **box64 + WestonPack** (`westonwrap.sh`), con el
  runtime C++ x86_64 empaquetado en `box64/lib/`. Es la ruta del
  depot Linux actual y la confirmada en hardware.
- Clase 1 (i386) → **box86 + WestonPack32** (`westonwrap32.sh`), con
  `libs.armhf/` (OpenAL, ALSA, sndio) y `PORT_32BIT=Y` detectado en
  un pre-escaneo antes de cargar el `mod_<CFW>.txt`, porque PortMaster
  decide el runtime de 32 bits muy pronto.

Ambas rutas comparten los ajustes dynarec que funcionaron en
Momodora (BIGBLOCK=2, FORWARD=512, STRONGMEM=0, SAFEFLAGS=0,
FASTNAN/FASTROUND, CALLRET) y los de gl4es (LIBGL_FORCE16BITS,
MIPMAP=3, NOHIGHP, BATCH).

## Audio, guardados y Steamworks

- **Audio:** OpenAL directo a ALSA hardware (`plughw:0,0`,
  `mmap = false`) vía `conf/alsoft.conf`, la lección de Momodora
  (con el `default` de Pulse/PipeWire salía «Host is down»).
  Interruptores en `conf/`: `audio-default`, `audio-hw` y
  `audio-custom` (este último deja tu propio `alsoft.conf` intacto).
- **Guardados:** GMS en Linux guarda en `~/.config/<juego>`; el
  lanzador enlaza `conf/` a los nombres probables (`Dr. Atominus`,
  `DrAtominus`, `dr_atominus`, `dratominus`) con `bind_directories`,
  así los guardados viven dentro del port y sobreviven a reinstalar.
- **Steamworks:** si aparece `Steamworks.so` en los datos, se aparta
  como `.disabled-by-port` durante la partida y se restaura al
  salir (interruptor `conf/keep-steamworks` para no tocarlo). Además
  se crea un `~/.steam/root/steam.sh` vacío y se exportan
  `SteamAppId`/`SteamGameId=1294750` y `steam_appid.txt`, para que el
  runner no se quede esperando a un cliente Steam que no existe.

## Controles

Mando nativo del juego (SDL_GAMECONTROLLERCONFIG de PortMaster).
gptokeyb va como respaldo de teclado: cruceta/stick = flechas,
A/B/X/Y = z/x/c/espacio, Start = Enter, L3/Guide = Esc, y
Select+Start sale como en el resto de ports.

## Pruebas

- ✅ RG40XX H/Knulli (2026-12-21): arranca, funciona bien y tiene
  español. Confirmado por el autor en hardware.
- ⏳ ROCKNIX sin probar. Otras consolas H700 sin probar.
- El log completo queda en `ports/dratominus/log.txt` en cada
  arranque: es lo primero que pedir si algo falla.
