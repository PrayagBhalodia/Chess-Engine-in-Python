# Chess

A fully playable chess game built with Python and Pygame, featuring a human vs AI mode. The game implements all standard chess rules with a clean drag-and-drop interface.

## Features

- **All standard moves** — normal piece movement for all six piece types
- **Special moves** — en passant, castling (king-side and queen-side for both colors), and pawn promotion with a piece-selection overlay
- **Board perspective** — choose to play as White or Black at startup; the board flips automatically so your pieces are always at the bottom
- **Check detection** — the king's square is highlighted in red when in check
- **Checkmate & stalemate detection** — game ends automatically with a result banner
- **Draw rules** — threefold repetition and the 50-move rule are both enforced
- **Touch-move rule** — once you pick up a piece, you must place it on a legal square
- **Move animation** — the AI's chosen piece slides smoothly to its destination before the board updates
- **AI opponent** — plays the opposite color using minimax with alpha-beta pruning and the following evaluation:
  - Material scoring (standard piece values)
  - Piece-square tables for all six piece types (positional awareness)
  - King safety bonus for retaining castling rights
  - Search depth of 4 half-moves (plies)

## Controls

| Action | Input |
|---|---|
| Choose color | Press **W** (White) or **B** (Black) at the start screen |
| Pick up a piece | Click and hold |
| Place a piece | Release mouse button |

Legal move destinations are shown as highlighted circles when a piece is picked up. Castling destinations are shown separately for the king.

When a pawn reaches the back rank, a promotion overlay appears in the center of the board — click the desired piece (queen, rook, bishop, or knight) to complete the promotion.

## Requirements

- Windows, macOS or Linux
- Python 3.9 or newer
- [pygame-ce](https://pyga.me) (a drop-in version of Pygame that also supports the newest Python) and NumPy

You don't have to install the two packages yourself. The setup script below does it.

## Setup (one time only)

**1. Install what your system needs:**

| System | Install first |
|---|---|
| Windows | [Python](https://www.python.org/downloads/) and [Git for Windows](https://git-scm.com/downloads/win), which includes **Git Bash** |
| macOS | [Python](https://www.python.org/downloads/), and Git by running `xcode-select --install` |
| Ubuntu | Git, by running `sudo apt install git` |
| Arch | Git, by running `sudo pacman -S git` |

**2. Download the game and run the setup script** in a terminal (on Windows, in **Git Bash**):

```bash
git clone https://github.com/PrayagBhalodia/Chess-Engine-in-Python.git
cd Chess-Engine-in-Python
bash setup.sh
```

The script creates a virtual environment in `.venv` and installs the packages into it. On Ubuntu and Arch it also installs any missing part of Python, so it may ask for your password. You can run it again at any time, for example if the game stops starting after a Python update.

## Running the Game

```bash
bash run_game.sh
```

On Windows, run this in Git Bash too.

### Windows without Git Bash

Download the project as a ZIP from GitHub and extract it. Then open PowerShell or Command Prompt in that folder and run these commands. The first two are only needed once.

```powershell
py -m venv .venv
.venv\Scripts\python -m pip install -r requirements.txt
.venv\Scripts\python game_UI.py
```

## Project Structure

```
├── setup.sh              # One-time setup: creates .venv and installs the packages
├── run_game.sh           # Starts the game
├── requirements.txt      # Packages the game needs
├── game_UI.py            # Pygame window, event loop, rendering, animation
├── board.py              # Board state, move generation, check/castle logic, make/unmake for AI
├── move.py               # Move representation
├── SmartMoveFinder.py    # AI move selection (minimax with alpha-beta pruning)
└── Chess_images/         # SVG piece assets (king, queen, rook, bishop, knight, pawn — black & white)
```

## Implementation Notes

**Board representation.** The board uses a 120-element mailbox array (10×12) with sentinel `'x'` squares around the border to simplify out-of-bounds detection during move generation. White pieces are uppercase (`K`, `Q`, `R`, `B`, `N`, `P`) and black pieces are lowercase (`k`, `q`, `r`, `b`, `n`, `p`). Empty squares are `'-'`.

**Move legality.** Pseudo-legal moves are generated first, then each is tested by applying it on the board and checking whether the moving side's king is left in check. Castling legality additionally verifies that the king does not pass through or land on an attacked square.

**Make/unmake system.** The AI uses an incremental make/unmake approach (`make_ai_move` / `unmake_ai_move`) that pushes only the changed flags (en passant target, castling rights, half-move counter, and the move object itself) onto a stack rather than copying the entire board array, making the search significantly faster.

**AI search.** The minimax search (`MinMax_recursive` in `SmartMoveFinder.py`) runs to a fixed depth of 4 plies with alpha-beta pruning. Move order is randomized before each search so equally scored lines vary between games. The static evaluator sums material values and piece-square table bonuses for all pieces on the board, and adds a small bonus for each side that still retains castling rights.

**Window scaling.** On startup, `game_UI.py` reads the display height and sizes the board to 85% of the screen height, keeping the UI sharp at any resolution. On Windows, DPI scaling is explicitly disabled via `ctypes` to prevent blurry rendering.

**Threefold repetition hashing.** After every move the board is serialised to a string (piece layout + en passant target + castling flags + side to move) and stored in a dictionary; a draw is declared when any position reaches a count of three.
