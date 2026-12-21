# 🔨 Dr. Atominus v2.2 — paquete

Paquete PortMaster BYOF: lanzador + traductores, sin datos del juego.

## Contenido de `dratominus-v2.2.zip`

- `DrAtominus.sh` — lanzador (detección ELF, box64/box86, WestonPack)
- `dratominus/port.json` — metadatos PortMaster (versión de esquema 4,
  runtime `weston_pkg_0.2.squashfs`, reqs `armhf`)
- `dratominus/gameinfo.xml`, `cover.png`, `screenshot.png`
- `dratominus/dratominus.gptk` — respaldo de teclado gptokeyb
- `dratominus/box64/` + `box64/lib/` — box64 y runtime C++ x86_64
- `dratominus/box86/` + `box86/lib/` — box86 y runtime i386 (ruta
  alternativa si el runner fuera de 32 bits)
- `dratominus/libs.armhf/` — OpenAL, ALSA y sndio armhf
- `dratominus/licences/` — licencias de box86/box64/OpenAL/libstdc++
- `dratominus/gamedata/` y `conf/` vacíos (`.gitkeep`): ahí van la
  copia de Steam del usuario y sus guardados/ajustes
- `cover.png` / `screenshot.png` también en la raíz del zip

En este repo, `package/` guarda el lanzador, los metadatos, el gptk
y las licencias. Los binarios de box86/box64 y las librerías no se
suben: van solo dentro del zip de la release.

## Hashes

- `dratominus-v2.2.zip` (8.704.980 bytes)
  SHA-256: `266d6f70d9ac334bde4f6d1f2dbe7d910c42f0e442bc5759a0d24f7b5d15de7b`
