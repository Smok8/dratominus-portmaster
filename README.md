# ☢️ Dr. Atominus para PortMaster

![Portada de Dr. Atominus](screenshots/cover.png)

El doctor por fin consigue agrandar un átomo… pero el átomo está vivo y se escapa. Eres tú: sal del laboratorio, consigue habilidades nuevas y descubre para qué te necesita tan desesperadamente. Metroidvania corto de Pikku-a (2020): exploración sci-fi en **4 zonas, con 5 jefes y 3 finales**. Pequeñito y al grano, ideal para una tarde en la RG. Port no oficial **v2.2 BYOF** para consolas con PortMaster (Knulli / ROCKNIX): **el zip no trae el juego**, necesitas tu copia de Steam.

## 🖼️ Capturas en partida

|  |  |  |
| :---: | :---: | :---: |
| <a href="screenshots/screenshot-1.png"><img src="screenshots/screenshot-1.png" width="260" alt="Sala de bloques con una llave al fondo"></a><br>Bloques y llave | <a href="screenshots/screenshot-2.png"><img src="screenshots/screenshot-2.png" width="260" alt="Laboratorio con cadenas y plataformas"></a><br>El laboratorio | <a href="screenshots/screenshot-3.png"><img src="screenshots/screenshot-3.png" width="260" alt="Diálogo en español: Olvidé el control remoto en mi oficina"></a><br>Diálogos en español |

Capturas oficiales del juego en Steam; la portada de arriba es el artwork del paquete.

## ✨ Qué trae

- 🇪🇸 **Español latino del propio juego**
- 🎮 **Mando completo** nativo, con respaldo de teclado vía gptokeyb
- ✅ **BYOF:** aporta tu copia de Steam (app 1294750, depot **Linux** 1294752); sin datos del juego en el zip ni en este repo
- ✅ Confirmado en **RG40XX H/Knulli**: arranca y funciona bien (2026-12-21)
- 🔧 Técnica: el juego es GameMaker YYC (código compilado, sin bytecode para gmloader), así que se ejecuta el runner Linux x86_64 original de tu copia traducido con **box64 + WestonPack**; el lanzador detecta la clase ELF del runner y trae también la ruta box86 + WestonPack32 por si el runner fuera i386

## 📥 Instalación

1. Descarga `dratominus-v2.2.zip` de la [release v2.2](https://github.com/Smok8/dratominus-portmaster/releases/tag/v2.2) y cópialo a `ports/autoinstall` de la SD (Knulli: `/userdata/roms/ports/autoinstall`; ROCKNIX: `/roms/ports/autoinstall`). Abre PortMaster y se instala solo.
2. En tu PC pulsa Win+R y escribe `steam://open/console`.
3. En la consola de Steam escribe: `download_depot 1294750 1294752` — es el depot **Linux**; el de Windows no sirve aquí.
4. Abre `Steam\steamapps\content\app_1294750\depot_1294752\` y copia **todo el contenido suelto** (no la carpeta) a `ports/dratominus/gamedata/`: debe quedar, entre otros, `gamedata/dr_atominus` y `gamedata/assets/game.unx`.
5. Primer arranque con red: PortMaster descarga el runtime WestonPack si falta. Dale un minuto y a jugar.

🛒 Steam: https://store.steampowered.com/app/1294750/Dr_Atominus/?l=spanish

## 🎮 Controles

Mando nativo del juego:

- **Cruceta / stick izquierdo:** moverse
- **Select + Start:** salir

Respaldo por teclado vía gptokeyb (`package/dratominus/dratominus.gptk`): A/B/X/Y = z/x/c/espacio, Start = Enter, L3 = Esc.

## 📚 Cómo se ha hecho

- [COMO-SE-HIZO.md](COMO-SE-HIZO.md) — la técnica: por qué gmloader no vale (YYC), detección de la clase ELF del runner, box64/box86 + WestonPack, audio OpenAL y Steamworks
- [BUILD.md](BUILD.md) — contenido del paquete y hashes
- [ESTADO.md](ESTADO.md) — estado, hashes y qué queda sin probar
- [README-port.md](README-port.md) — readme del paquete tal cual va en el zip
- [docs/post-telegram.md](docs/post-telegram.md) — post del canal
- `package/` — lanzador, `dratominus.gptk`, metadatos y licencias, sin binarios ni datos del juego

## ⚠️ Limitaciones honestas

- ROCKNIX sin confirmar en hardware; confirmado solo en RG40XX H/Knulli.
- Primer arranque lento (descarga de WestonPack si falta) y necesita red esa primera vez.
- Steamworks se desactiva durante la partida y se restaura al salir: sin logros de Steam en la consola.
- Si falla, pasa `ports/dratominus/log.txt` completo, con consola y firmware.

## 📄 Licencias

Juego comercial de Pikku-a: sin datos del juego en el zip ni en este repo, BYOF con tu copia de Steam. box86/box64 y OpenAL con sus licencias en `package/dratominus/licences/`. Port no oficial, sin afiliación con Pikku-a.

SHA-256 de `dratominus-v2.2.zip`: `266d6f70d9ac334bde4f6d1f2dbe7d910c42f0e442bc5759a0d24f7b5d15de7b`
