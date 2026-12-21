# Dr. Atominus — PortMaster v2.2 BYOF (box64)

Metroidvania corto de Pikku-a (2020): 4 zonas, 5 jefes y 3 finales.
Español latino del propio juego y mando completo.

**Probado en RG40XX H con Knulli el 2026-12-21: arranca, funciona
bien y tiene español.** ROCKNIX sin probar todavía.

## Qué necesitas (BYOF)

Tu copia legal de Steam (app 1294750). El port no incluye archivos
del juego.

1. Instala `dratominus-v2.2.zip` desde `autoinstall/` abriendo
   PortMaster.
2. En tu PC pulsa Win+R y escribe `steam://open/console`.
3. En la consola de Steam escribe:
   `download_depot 1294750 1294752`
4. Cuando termine, abre
   `Steam\steamapps\content\app_1294750\depot_1294752\`
5. Copia **todo el contenido suelto** (no la carpeta) a
   `ports/dratominus/gamedata/`. Debe quedar, entre otros,
   `gamedata/dr_atominus` y `gamedata/assets/game.unx`.
6. Primer arranque con red: PortMaster descarga el runtime
   WestonPack si falta.

## Controles

Mando nativo del juego. Respaldo por teclado vía gptokeyb: cruceta o
stick izquierdo mover, A/B/X/Y = z/x/c/espacio, Start = Enter,
Select+Start salir.

## Técnica

El juego es GameMaker YYC, sin bytecode para gmloader. Corre el
runner Linux x86_64 original de tu copia traducido con **box64 +
WestonPack**, con runtime C++ x86_64 empaquetado. Steamworks se
desactiva durante la partida y se restaura al salir.

## Si falla

Pasa `ports/dratominus/log.txt` completo, con consola y firmware.
