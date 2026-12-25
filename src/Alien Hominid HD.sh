#!/usr/bin/env bash
set -euo pipefail

case ":${PATH:-}:" in *:/bin:*) ;; *) PATH="${PATH:+$PATH:}/usr/local/bin:/usr/bin:/bin";; esac
export PATH
export PM_SCRIPTNAME="${PM_SCRIPTNAME:-${0##*/}}"
script_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd -P) || exit 2
script_real=$0
if command -v readlink >/dev/null 2>&1; then
 script_real=$(readlink -f "$0" 2>/dev/null || printf '%s' "$0")
fi
real_dir=$(CDPATH= cd -- "$(dirname -- "$script_real")" && pwd -P 2>/dev/null || printf '%s' "$script_dir")
parent_dir=$(CDPATH= cd -- "$script_dir/.." && pwd -P 2>/dev/null || true)
grand_dir=$(CDPATH= cd -- "$script_dir/../.." && pwd -P 2>/dev/null || true)
pm_dir=
if [[ -n ${directory:-} ]]; then pm_dir="/${directory#/}"; fi
ahhd_root=
for base in \
 "$script_dir" "$real_dir" \
 "$pm_dir" "${HM_PORTS_DIR:-}" "${PORTS_DIR:-}" "${GAMEDIR:-}" "${TEMP_DATA_DIR:-}" "${EMU_DIR:-}" "${SDCARD_PATH:-}" "${ROM_DIR:-}" \
 "$parent_dir" "$grand_dir" /roms2/ports /roms/ports /roms2/.ports /roms/.ports /opt/roms/ports \
 /userdata/roms/ports /storage/roms/ports /storage/roms2/ports \
 /mnt/union/ports /mnt/sdcard/ports /mnt/mmc/ports /mnt/usb/ports \
 /mnt/union/ROMS/Ports /mnt/sdcard/ROMS/Ports /mnt/mmc/ROMS/Ports /mnt/usb/ROMS/Ports \
 /mnt/mmc/Roms/PORTS /mnt/sdcard/Roms/PORTS /mnt/mmc/Roms/Ports /mnt/sdcard/Roms/Ports \
 /mnt/SDCARD/Data/ports /mnt/SDCARD/Roms/PORTS /mnt/SDCARD/Roms/Ports /mnt/SDCARD/Ports \
 "/mnt/SDCARD/Roms/PORTS (PORTS)" "/mnt/SDCARD/Roms/Ports (PORTS)" \
 "${HOME:-/tmp}/retrodeck/roms/portmaster" "${HOME:-/tmp}/Ports" "${HOME:-/tmp}/ports"; do
 [[ -n $base ]] || continue
 for candidate in \
  "$base/alienhominidhd" "$base/.ports/alienhominidhd" \
  "$base/ports/alienhominidhd" "$base/ports/.ports/alienhominidhd" "$base/Ports/.ports/alienhominidhd" "$base/PORTS/.ports/alienhominidhd" \
  "$base/Ports/alienhominidhd" "$base/PORTS/alienhominidhd" \
  "$base/Roms/PORTS/alienhominidhd" "$base/Roms/Ports/alienhominidhd" \
  "$base/ROMS/Ports/alienhominidhd" "$base/ROMS/PORTS/alienhominidhd" \
  "$base/Data/ports/alienhominidhd" "$base/roms/.ports/alienhominidhd" "$base/Roms/PORTS (PORTS)/alienhominidhd" "$base/roms/ports/alienhominidhd" "$base/roms/portmaster/alienhominidhd"; do
  if [[ -r "$candidate/runtime/bin/alienhd.bin" && -r "$candidate/compat/portcompat.sh" ]]; then ahhd_root=$(CDPATH= cd -- "$candidate" && pwd -P); break 2; fi
 done
 if [[ ${base##*/} == "alienhominidhd" ]] && [[ -r "$base/runtime/bin/alienhd.bin" && -r "$base/compat/portcompat.sh" ]]; then ahhd_root=$(CDPATH= cd -- "$base" && pwd -P); break; fi
done

if [[ -z $ahhd_root ]]; then
    printf '%s\n' 'Falta la carpeta alienhominidhd con su motor y sus bibliotecas.' >&2
    exit 4
fi
root=$ahhd_root
if [[ $(uname -m) != aarch64 || ! -x $root/runtime/bin/alienhd.bin ]]; then
    echo "[alienhominidhd] Se requiere Linux ARM64 (aarch64) y runtime/bin/alienhd.bin." >&2
    exit 1
fi

mkdir -p "$root/state"
exec > "$root/log.txt" 2>&1
source "$root/compat/portcompat.sh"
source "$root/compat/portlibs.sh"
portcompat_detect
portcompat_load_control N
root=$ahhd_root
cd -- "$root"
portcompat_controls /opt/inttools/gamecontrollerdb.txt
portcompat_apply_backends
firmware_graphics_dir=
pid=
rk_tuned=0
orig_cpu_gov=

ahhd_cleanup(){
    if [[ $rk_tuned == 1 && -n $orig_cpu_gov ]]; then
        portcompat_priv bash -c 'for c in /sys/devices/system/cpu/cpu*/cpufreq/scaling_governor; do [ -w "$c" ] && echo "$1" > "$c" 2>/dev/null || true; done' _ "$orig_cpu_gov" || true
    fi
    if [[ $firmware_graphics_dir == /tmp/portlandia-graphics.* ]]; then
        rm -f -- "$firmware_graphics_dir"/{libEGL.so.1,libGLESv2.so.2,libgbm.so.1,libMali.so}
        rmdir -- "$firmware_graphics_dir" 2>/dev/null || true
    fi
    portcompat_finish
}
ahhd_signal(){
    if [[ -n $pid ]]; then kill -TERM "$pid" 2>/dev/null || true; wait "$pid" || true; fi
    exit 143
}
trap ahhd_cleanup EXIT
trap ahhd_signal INT TERM HUP
fail(){
    printf '%s\n' "$1" >&2
    if declare -F pm_message >/dev/null; then pm_message "$1" || true; sleep 4; fi
    exit 4
}
data=
for dir in "$root/gamedata" "$root/gamedata/data"; do
    if [[ -r "$dir/game/alien.pak" ]]; then data=$dir; break; fi
done
[[ -n $data ]] || fail 'Copia la carpeta data original de Alien Hominid HD para Windows dentro de gamedata.'
while IFS= read -r item; do
    [[ -s "$data/$item" ]] || fail "Falta el archivo original $item en gamedata."
done < "$root/runtime/required.txt"
# Safe CPU-only performance governor on RK3326 (separate VDD_ARM rail; never touches DMC/GPU devfreq).
if [[ ${AHHD_NO_CLOCKS:-0} != 1 ]] && portcompat_dt_has 'rockchip,rk3326'; then
    orig_cpu_gov=$(cat /sys/devices/system/cpu/cpu0/cpufreq/scaling_governor 2>/dev/null || true)
    if portcompat_priv bash -c 'for c in /sys/devices/system/cpu/cpu*/cpufreq/scaling_governor; do [ -w "$c" ] && echo performance > "$c" 2>/dev/null || true; done' 2>/dev/null; then
        rk_tuned=1
    fi
fi
source "$root/compat/native-graphics.sh"
engine="$root/runtime/bin/alienhd.bin"
portlibs_select "$root" "$engine" "${LD_LIBRARY_PATH:-}" || fail 'Revisa el controlador EGL/GLES y las bibliotecas ARM64. Consulta log.txt.'
portcompat_before_exec "$engine"
ulimit -c 0
ulimit -s 16384 2>/dev/null || true
if [[ -f "$root/formato_original.txt" ]]; then export AHHD_ORIGINAL=1; fi
save="$root/state/save.dat"
if [[ -n "${AHHD_SHOTS:-}" && -d "${AHHD_SHOTS:-}" ]]; then save="${AHHD_SHOTS:-}/save.dat"; fi
"${PORTLIBS_RUN[@]}" "$data" "$save" &
pid=$!
status=0
wait "$pid" || status=$?
pid=
printf '[alienhd] exit=%d\n' "$status"
exit "$status"
