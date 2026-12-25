#!/usr/bin/env bash
# Starts the game with the .venv environment that setup.sh created.
# Usage: bash run_game.sh
set -euo pipefail

# The game loads Chess_images/ from the current folder, so always start it from here.
cd "$(dirname "$0")"

# Windows keeps the environment's Python in Scripts/, the others in bin/.
if [ -x .venv/bin/python ]; then
    exec .venv/bin/python game_UI.py
elif [ -x .venv/Scripts/python.exe ]; then
    exec .venv/Scripts/python.exe game_UI.py
else
    # TODO(human): decide what happens when the game is started before setup.sh has been run.
    echo "The game is not set up yet. Run this first: bash setup.sh" >&2
    exit 1
fi
