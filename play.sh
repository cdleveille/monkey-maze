#!/usr/bin/env bash

# 1. Dynamically locate script directory
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECTOR_DIR="$SCRIPT_DIR/Shockwave/PJ101"
LOCAL_WINE_DIR="$SCRIPT_DIR/Wine/bin"

# Ensure Wine binaries have execute permissions (fixes fresh git clones)
chmod +x "$LOCAL_WINE_DIR"/* 2>/dev/null

# 2. Add local Wine and libraries to environment paths
export PATH="$LOCAL_WINE_DIR:$PATH"
export LD_LIBRARY_PATH="$SCRIPT_DIR/Wine/lib:$SCRIPT_DIR/Wine/lib64:$LD_LIBRARY_PATH"

# 3. Change working directory so Projector finds its local DLLs and Xtras
cd "$PROJECTOR_DIR" || exit 1

# 4. Clean up local Wine server automatically on exit
trap '"$LOCAL_WINE_DIR/wineserver" -k >/dev/null 2>&1' EXIT INT TERM

# 5. Start local Wine server completely detached from terminal I/O
"$LOCAL_WINE_DIR/wineserver" -k >/dev/null 2>&1
"$LOCAL_WINE_DIR/wineserver" -p </dev/null >/dev/null 2>&1 &
disown

# 6. Rename window in background detached
(sleep 1.5 && wmctrl -r "gamescope" -T "Monkey Maze") </dev/null >/dev/null 2>&1 &
disown

# 7. Launch via Gamescope if available, otherwise fall back to direct native window
if command -v gamescope >/dev/null 2>&1; then
    gamescope -w 320 -h 288 -W 1280 -H 1152 -S fit -F pixel -- "$LOCAL_WINE_DIR/wine" Projector.exe "$SCRIPT_DIR/monkeymaze.dcr"
else
    "$LOCAL_WINE_DIR/wine" Projector.exe "$SCRIPT_DIR/monkeymaze.dcr"
fi

# 8. Clean up local Wine processes on exit
"$LOCAL_WINE_DIR/wineserver" -k >/dev/null 2>&1
exit 0
