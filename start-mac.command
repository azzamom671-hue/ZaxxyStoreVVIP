#!/bin/bash
# Ashok — one-click local launcher for macOS
# Double-click this file, or run ./start-mac.command in Terminal.
set -u

cd "$(dirname "$0")" || exit 1

echo ""
echo "=============================================="
echo "  ASHOK  -  starting up"
echo "=============================================="
echo ""

# --- 1. find a usable python3 -------------------------------------------------
PY=""
for cand in python3.12 python3.11 python3.10 python3.9 python3; do
    if command -v "$cand" >/dev/null 2>&1; then
        if "$cand" -c 'import sys; raise SystemExit(0 if sys.version_info[:2] >= (3,9) else 1)' 2>/dev/null; then
            PY="$cand"
            break
        fi
    fi
done

if [ -z "$PY" ]; then
    echo "No Python 3.9+ found on this Mac."
    echo ""
    echo "Install it once from https://www.python.org/downloads/ (get 3.12),"
    echo "then double-click this file again."
    echo ""
    read -r -p "Press Enter to close..." _
    exit 1
fi

PYVER="$("$PY" -c 'import sys; print("%d.%d" % sys.version_info[:2])')"
echo "Using Python $PYVER ($PY)"

case "$PYVER" in
    3.13)
        echo ""
        echo "Python 3.13 is too new for one of the pinned packages."
        echo "Install Python 3.12 from https://www.python.org/downloads/ and run this again."
        echo ""
        read -r -p "Press Enter to close..." _
        exit 1
        ;;
esac

# --- 2. virtualenv ------------------------------------------------------------
if [ ! -d ".venv" ]; then
    echo "First run: creating the local environment (about 1-2 minutes)..."
    "$PY" -m venv .venv || { echo "Could not create .venv"; read -r -p "Press Enter..." _; exit 1; }
fi

# shellcheck disable=SC1091
. ./.venv/bin/activate

# --- 3. dependencies ----------------------------------------------------------
if [ ! -f ".venv/.deps-ok" ]; then
    echo "Installing packages..."
    python -m pip install --quiet --upgrade pip >/dev/null 2>&1
    if ! python -m pip install --quiet -r requirements.txt; then
        echo ""
        echo "Package install failed. Scroll up for the error line, send it to me and I'll fix it."
        read -r -p "Press Enter to close..." _
        exit 1
    fi
    touch .venv/.deps-ok
fi

# --- 4. data folder -----------------------------------------------------------
mkdir -p data
export DATA_DIR="$PWD/data"
export PORT="${PORT:-8080}"

echo ""
echo "Starting the server. Keep this window open while you use it."
echo "Stop it with Ctrl+C."
echo ""

# open the dashboard once the port answers
(
    for _ in $(seq 1 60); do
        if curl -s -o /dev/null "http://127.0.0.1:${PORT}/api/ping" 2>/dev/null; then
            open "http://127.0.0.1:${PORT}/dashboard" 2>/dev/null
            break
        fi
        sleep 1
    done
) &

exec python app.py
