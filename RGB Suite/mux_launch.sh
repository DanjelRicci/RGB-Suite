#!/bin/bash
# HELP: RGB Suite - RGB lighting control (modes + Screen React)
# ICON: rgbsuite
# GRID: RGB

STAGE_OVERLAY=0 . /opt/muos/script/var/func.sh

echo app >/tmp/act_go

GOV_GO="/tmp/gov_go"
[ -e "$GOV_GO" ] && cat "$GOV_GO" >"$(GET_VAR "device" "cpu/governor")"

SETUP_SDL_ENVIRONMENT

LOVEDIR="$1"
cd "$LOVEDIR" || exit

# Arm boot persistence and make sure the always-on RGB daemon is running.
[ -x "$LOVEDIR/bin/install-init.sh" ] && "$LOVEDIR/bin/install-init.sh" install

SET_VAR "system" "foreground_process" "love"

# Pick the LOVE that runs the app: ours, or the system's if ours can't load. Ours borrows
# most of its libraries from MustardOS, and an update can rename one (libtheoradec.so.1
# did, December 2026), which stops it from starting. --version loads every library but
# opens no window; LD_BIND_NOW also catches a library that lost a function we need.
# The system's LOVE must NOT get our libs/ folder: it would load our liblove from there.
LOVE_BIN="./love"
LOVE_LIBS="$LOVEDIR/libs:$LD_LIBRARY_PATH"
if ! LD_BIND_NOW=1 LD_LIBRARY_PATH="$LOVE_LIBS" ./love --version >/dev/null 2>&1; then
	SYS_LOVE="$(command -v love)"
	if [ -n "$SYS_LOVE" ] && "$SYS_LOVE" --version >/dev/null 2>&1; then
		LOVE_BIN="$SYS_LOVE"
		LOVE_LIBS="$LD_LIBRARY_PATH"
	fi
fi
export LD_LIBRARY_PATH="$LOVE_LIBS"

PM_DIR="$(GET_VAR "device" "storage/rom/mount")/MUOS/PortMaster"
"$PM_DIR"/gptokeyb2 "love" &

CONFDIR="$LOVEDIR/conf/"
export XDG_DATA_HOME="$CONFDIR"

"$LOVE_BIN" rgbsuite
kill -9 "$(pidof gptokeyb2)"

unset SDL_ASSERT SDL_HQ_SCALER SDL_ROTATION SDL_BLITTER_DISABLED
