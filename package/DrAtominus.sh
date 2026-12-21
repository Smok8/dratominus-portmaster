#!/bin/bash
# Dr. Atominus - PortMaster BYOF v2.2
# YYC confirmado (sin CODE): runner Linux del depot 1294752.
# SteamDB marca el depot Linux 64-bit: ruta probable box64+WestonPack.
# Si el runner resultara i386, ruta box86+WestonPack32 (patron Momodora).
# Se detecta por la clase ELF del runner, no se asume.
# Pre-escaneo para PORT_32BIT antes de mod_<CFW>.txt:
for _d in /userdata/roms/ports/dratominus /roms/ports/dratominus "$HOME/roms/ports/dratominus"; do
  for _f in "$_d"/gamedata/* "$_d"/gamedata/*/*; do
    [ -f "$_f" ] || continue
    _m=$(dd if="$_f" bs=1 count=5 2>/dev/null | od -An -tu1 | tr -s ' ')
    case "$_m" in *"127 69 76 70 1"*) export PORT_32BIT="Y";; esac
  done
done
XDG_DATA_HOME=${XDG_DATA_HOME:-$HOME/.local/share}
if [ -d "/opt/system/Tools/PortMaster/" ]; then controlfolder="/opt/system/Tools/PortMaster"
elif [ -d "/opt/tools/PortMaster/" ]; then controlfolder="/opt/tools/PortMaster"
elif [ -d "$XDG_DATA_HOME/PortMaster/" ]; then controlfolder="$XDG_DATA_HOME/PortMaster"
else controlfolder="/roms/ports/PortMaster"; fi
source $controlfolder/control.txt
[ -f "${controlfolder}/mod_${CFW_NAME}.txt" ] && source "${controlfolder}/mod_${CFW_NAME}.txt"
get_controls
GAMEDIR=/$directory/ports/dratominus
CONFDIR="$GAMEDIR/conf"
mkdir -p "$CONFDIR" "$GAMEDIR/gamedata"
cd "$GAMEDIR"
> "$GAMEDIR/log.txt" && exec > >(tee "$GAMEDIR/log.txt") 2>&1
echo "=== Dr. Atominus v2.2 BYOF box86/box64 ==="
if ! [ "$DISPLAY_WIDTH" -gt 0 ] 2>/dev/null || ! [ "$DISPLAY_HEIGHT" -gt 0 ] 2>/dev/null; then
  _fb=$(cat /sys/class/graphics/fb0/virtual_size 2>/dev/null); DISPLAY_WIDTH=${_fb%,*}; DISPLAY_HEIGHT=${_fb#*,}
fi
if ! [ "$DISPLAY_WIDTH" -gt 0 ] 2>/dev/null || ! [ "$DISPLAY_HEIGHT" -gt 0 ] 2>/dev/null; then DISPLAY_WIDTH=640; DISPLAY_HEIGHT=480; fi
export DISPLAY_WIDTH DISPLAY_HEIGHT
echo "CFW_NAME=$CFW_NAME directory=$directory DISPLAY=${DISPLAY_WIDTH}x${DISPLAY_HEIGHT} DEVICE_ARCH=$DEVICE_ARCH PORT_32BIT=${PORT_32BIT:-}"
# Localizar runner (ELF sin extension, el mayor) y .unx en gamedata
RUNNER=""; RUNNER_SIZE=0; RUNNER_CLASS=0; UNX=""
for f in "$GAMEDIR"/gamedata/* "$GAMEDIR"/gamedata/*/*; do
  [ -f "$f" ] || continue
  case "$f" in *.unx) UNX="$f";; esac
  _m=$(dd if="$f" bs=1 count=5 2>/dev/null | od -An -tu1 | tr -s ' ')
  case "$_m" in *"127 69 76 70 1"*|*"127 69 76 70 2"*)
    _s=$(stat -c%s "$f" 2>/dev/null || echo 0)
    if [ "$_s" -gt "$RUNNER_SIZE" ]; then RUNNER="$f"; RUNNER_SIZE=$_s; RUNNER_CLASS=$(echo "$_m" | awk '{print $5}'); fi;;
  esac
done
echo "Runner: $RUNNER (${RUNNER_SIZE} bytes, ELF class $RUNNER_CLASS)  UNX: $UNX"
ls -la "$GAMEDIR/gamedata" || true
if [ -z "$RUNNER" ] || [ -z "$UNX" ]; then
  echo "FALTAN DATOS: baja el depot Linux con download_depot 1294750 1294752 y copia TODO su contenido suelto en ports/dratominus/gamedata/ (runner + .unx + ogg/csv/ini). El depot Windows de v1.1 no sirve para v2."
  pm_message "Faltan datos Linux: download_depot 1294750 1294752 y copia todo a ports/dratominus/gamedata/"
  sleep 5; pm_finish; exit 1
fi
chmod +x "$GAMEDIR/box86/box86" "$GAMEDIR/box64/box64" "$RUNNER" 2>/dev/null
[ -f "$GAMEDIR/gamedata/steam_appid.txt" ] || echo "1294750" > "$GAMEDIR/gamedata/steam_appid.txt" 2>/dev/null || true
# Guardados: GMS Linux usa ~/.config/<juego>; se enlaza conf/ a los nombres probables
for _n in "Dr. Atominus" "DrAtominus" "dr_atominus" "dratominus"; do bind_directories "$HOME/.config/$_n" "$CONFDIR" 2>/dev/null || true; done
# Audio OpenAL directo a ALSA hardware (leccion Momodora: default=Host is down)
ALSA_DEV="plughw:0,0"; [ -f "$CONFDIR/audio-default" ] && ALSA_DEV="default"; [ -f "$CONFDIR/audio-hw" ] && ALSA_DEV="hw:0,0"
if [ ! -f "$CONFDIR/audio-custom" ]; then printf '[general]\ndrivers = alsa\n[alsa]\ndevice = %s\nmmap = false\n' "$ALSA_DEV" > "$CONFDIR/alsoft.conf" 2>/dev/null || true; fi
echo "ALSA device: $ALSA_DEV"
# WestonPack
weston_dir=/tmp/weston; $ESUDO mkdir -p "${weston_dir}"; weston_runtime="weston_pkg_0.2"
if [ ! -f "$controlfolder/libs/${weston_runtime}.squashfs" ]; then
  if [ ! -f "$controlfolder/harbourmaster" ]; then pm_message "This port requires the latest PortMaster to run, please go to https://portmaster.games/ for more info."; sleep 5; exit 1; fi
  $ESUDO $controlfolder/harbourmaster --quiet --no-check runtime_check "${weston_runtime}.squashfs"
fi
if [[ "$PM_CAN_MOUNT" != "N" ]]; then $ESUDO umount "${weston_dir}" 2>/dev/null; fi
$ESUDO mount "$controlfolder/libs/${weston_runtime}.squashfs" "${weston_dir}"
ls "$weston_dir" | head -20
cd "$(dirname "$RUNNER")"
export SDL_GAMECONTROLLERCONFIG="$sdl_controllerconfig"
UNX_REL=${UNX#$(dirname "$RUNNER")/}
echo "UNX_REL=$UNX_REL cwd=$(pwd)"
STEAM_SO=""; for _s in "$(dirname "$RUNNER")/assets/Steamworks.so" "$(dirname "$RUNNER")/Steamworks.so"; do [ -f "$_s" ] && STEAM_SO="$_s"; done
if [ -n "$STEAM_SO" ] && [ ! -f "$CONFDIR/keep-steamworks" ]; then mv "$STEAM_SO" "$STEAM_SO.disabled-by-port" && echo "Steamworks desactivado: $STEAM_SO"; fi
mkdir -p "$HOME/.steam/root" 2>/dev/null; [ -f "$HOME/.steam/root/steam.sh" ] || printf '#!/bin/sh\nexit 0\n' > "$HOME/.steam/root/steam.sh" 2>/dev/null; chmod +x "$HOME/.steam/root/steam.sh" 2>/dev/null; export SteamAppId=1294750 SteamGameId=1294750
if [ "$RUNNER_CLASS" = "1" ]; then
  echo "Ruta: box86 + WestonPack32 (runner i386)"
  $GPTOKEYB "box86" -c "$GAMEDIR/dratominus.gptk" &
  pm_platform_helper "$GAMEDIR/box86/box86"
  $ESUDO env WRAPPED_LIBRARY_PATH="$GAMEDIR/libs.armhf:/usr/lib:/usr/lib32" \
    CRUSTY_RESOLUTION="${DISPLAY_WIDTH}x${DISPLAY_HEIGHT}" CRUSTY_GLES=32 SDL_RENDER_VSYNC=0 SDL_HINT_RENDER_SCALE_QUALITY=0 \
    CRUSTY_FPS=1 CRUSTY_SHOW_CURSOR=0 WESTON_HEADLESS_WIDTH="$DISPLAY_WIDTH" WESTON_HEADLESS_HEIGHT="$DISPLAY_HEIGHT" \
    $weston_dir/westonwrap32.sh headless noop kiosk crusty_glx_gl4es \
    BOX86_LD_LIBRARY_PATH="$GAMEDIR/box86/lib:$GAMEDIR/gamedata:/usr/lib32:./:lib/" BOX86_LOG=0 BOX86_DYNAREC=1 BOX86_DLSYM_ERROR=0 \
    BOX86_DYNAREC_BIGBLOCK=2 BOX86_DYNAREC_FORWARD=512 BOX86_DYNAREC_STRONGMEM=0 BOX86_DYNAREC_SAFEFLAGS=0 \
    BOX86_DYNAREC_FASTNAN=1 BOX86_DYNAREC_FASTROUND=1 BOX86_DYNAREC_CALLRET=1 BOX86_SHOWSEGV=1 BOX86_SHOWBT=1 BOX86_ALLOWMISSINGLIBS=1 \
    LIBGL_NOBANNER=1 LIBGL_NOERROR=1 LIBGL_FORCE16BITS=1 LIBGL_MIPMAP=3 LIBGL_NOHIGHP=1 LIBGL_RECYCLEFBO=0 LIBGL_BATCH=1 LIBGL_VSYNC=0 \
    ALSOFT_DRIVERS=alsa ALSOFT_CONF="$CONFDIR/alsoft.conf" HOME="$HOME" XDG_CONFIG_HOME="$HOME/.config" \
    "$GAMEDIR/box86/box86" "$RUNNER" -game "$UNX_REL"
  EXIT_CODE=$?
  $ESUDO $weston_dir/westonwrap32.sh cleanup
else
  echo "Ruta: box64 + WestonPack (runner x86_64)"
  $GPTOKEYB "box64" -c "$GAMEDIR/dratominus.gptk" &
  pm_platform_helper "$GAMEDIR/box64/box64"
  $ESUDO env WRAPPED_LIBRARY_PATH="$GAMEDIR/libs.aarch64:/usr/lib" \
    CRUSTY_RESOLUTION="${DISPLAY_WIDTH}x${DISPLAY_HEIGHT}" CRUSTY_GLES=32 SDL_RENDER_VSYNC=0 SDL_HINT_RENDER_SCALE_QUALITY=0 \
    CRUSTY_FPS=1 CRUSTY_SHOW_CURSOR=0 WESTON_HEADLESS_WIDTH="$DISPLAY_WIDTH" WESTON_HEADLESS_HEIGHT="$DISPLAY_HEIGHT" \
    $weston_dir/westonwrap.sh headless noop kiosk crusty_glx_gl4es \
    BOX64_LD_LIBRARY_PATH="$GAMEDIR/box64/lib:$GAMEDIR/gamedata:./:lib/:lib64/" BOX64_LOG=0 BOX64_DYNAREC=1 BOX64_DLSYM_ERROR=0 \
    BOX64_DYNAREC_BIGBLOCK=2 BOX64_DYNAREC_FORWARD=512 BOX64_DYNAREC_STRONGMEM=0 BOX64_DYNAREC_SAFEFLAGS=0 \
    BOX64_DYNAREC_FASTNAN=1 BOX64_DYNAREC_FASTROUND=1 BOX64_DYNAREC_CALLRET=1 BOX64_SHOWSEGV=1 BOX64_SHOWBT=1 BOX64_ALLOWMISSINGLIBS=1 \
    LIBGL_NOBANNER=1 LIBGL_NOERROR=1 LIBGL_FORCE16BITS=1 LIBGL_MIPMAP=3 LIBGL_NOHIGHP=1 LIBGL_RECYCLEFBO=0 LIBGL_BATCH=1 LIBGL_VSYNC=0 \
    ALSOFT_DRIVERS=alsa ALSOFT_CONF="$CONFDIR/alsoft.conf" HOME="$HOME" XDG_CONFIG_HOME="$HOME/.config" \
    "$GAMEDIR/box64/box64" "$RUNNER" -game "$UNX_REL"
  EXIT_CODE=$?
  $ESUDO $weston_dir/westonwrap.sh cleanup
fi
[ -n "$STEAM_SO" ] && [ -f "$STEAM_SO.disabled-by-port" ] && mv "$STEAM_SO.disabled-by-port" "$STEAM_SO"
echo "Dr. Atominus exit code: $EXIT_CODE"
if [[ "$PM_CAN_MOUNT" != "N" ]]; then $ESUDO umount "${weston_dir}" 2>/dev/null; fi
pm_finish
