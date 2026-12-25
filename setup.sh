#!/usr/bin/env bash
# One-time setup: checks Python, creates the .venv environment and installs the packages.
# Works on Arch, Ubuntu/Debian, macOS and Windows (in Git Bash). Safe to re-run.
# Usage: bash setup.sh
set -euo pipefail

cd "$(dirname "$0")"

# ---------- 1. Python ----------

# Prints the command of a Python that is new enough and can create environments.
# Each one is run, not just looked up: Windows has a fake python3 that only opens the
# Microsoft Store, and Ubuntu's Python has no ensurepip until python3-venv is installed.
find_python() {
    local cmd
    for cmd in python3 python py; do
        if "$cmd" -c 'import ensurepip, sys, venv; sys.exit(sys.version_info < (3, 9))' >/dev/null 2>&1; then
            echo "$cmd"
            return
        fi
    done
    return 1
}

echo "[1/3] Checking Python..."
if ! PYTHON="$(find_python)"; then
    echo "No Python 3.9+ that can create environments was found."
    if command -v pacman >/dev/null; then
        sudo pacman -S --needed python
    elif command -v apt-get >/dev/null; then
        sudo apt-get update
        sudo apt-get install -y python3 python3-venv
    elif command -v brew >/dev/null; then
        brew install python
    fi

    if ! PYTHON="$(find_python)"; then
        echo "Install Python 3.9 or newer from https://www.python.org/downloads/ and run this script again." >&2
        exit 1
    fi
fi
"$PYTHON" --version

# ---------- 2. Environment ----------

# Prints the environment's Python if it works. Windows keeps it in Scripts/, the others in bin/.
venv_python() {
    local path
    for path in .venv/bin/python .venv/Scripts/python.exe; do
        if "$path" -c 'import pip' >/dev/null 2>&1; then
            echo "$path"
            return
        fi
    done
    return 1
}

echo "[2/3] Creating the .venv environment..."
if VENV_PYTHON="$(venv_python)"; then
    echo "Already created."
else
    # --clear replaces a .venv that stopped working, for example after a Python update.
    "$PYTHON" -m venv --clear .venv
    VENV_PYTHON="$(venv_python)"
fi

# ---------- 3. Packages ----------

echo "[3/3] Installing the packages..."
# Only ready-made packages, so nothing has to be compiled.
"$VENV_PYTHON" -m pip install --disable-pip-version-check --only-binary=:all: -r requirements.txt

echo "Setup complete. Start the game with: bash run_game.sh"
