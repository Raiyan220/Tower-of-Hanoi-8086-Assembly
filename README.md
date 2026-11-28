# Tower of Hanoi — 8086 Assembly Visualizer

[![Course](https://img.shields.io/badge/Course-CSE%20341%20Microprocessor-blue?style=for-the-badge)](https://github.com/Raiyan220/Tower-of-Hanoi-8086-Assembly)
[![University](https://img.shields.io/badge/BRAC%20University-8086%20Assembly-purple?style=for-the-badge)](https://github.com/Raiyan220/Tower-of-Hanoi-8086-Assembly)
[![Emulator](https://img.shields.io/badge/Target-EMU8086%20%2F%20DOSBox-green?style=for-the-badge)](https://github.com/Raiyan220/Tower-of-Hanoi-8086-Assembly)

> **Microprocessor Course Project — CSE 341, BRAC University**

An interactive **8086 Assembly Language** implementation of the **Tower of Hanoi** puzzle featuring an array-based stack visualizer, ASCII disk rendering, move history logging, and **reverse playback** using DOS `INT 21H` interrupts.

---

## Overview of Features

- **Validated User Input (`1–6` Disks):** Prompts the user for the number of disks (`1` to `6`), rejecting invalid characters with a clear error message.
- **Array-Based Peg Stacks (`PEG_A`, `PEG_B`, `PEG_C`):** Models each peg as a 6-word array with dedicated stack-top pointers (`TOP_A`, `TOP_B`, `TOP_C`).
- **ASCII Disk Visualizer (`DRAW_DISK` & `DRAW_STATE`):** Renders each disk proportionally using `=` characters (e.g., Disk 3 renders as `===  Disk 3`) across all three pegs after every move, along with a live `Move: current / total` counter (`2^n - 1`).
- **Iterative 8086 Solver:** Solves the Tower of Hanoi iteratively without recursion, handling both even and odd disk counts cleanly.
- **Move History Logging (`HIST_DISK`, `HIST_SRC`, `HIST_DST`):** Records every move (up to `63` moves for `n = 6`) in parallel history arrays.
- **Interactive Reverse Playback (`R`):** After solving, press `R` to step backward through the recorded move history—popping from destination back to source—until the puzzle returns to its initial state.

---

## How It Works

1. **Macros (`DRAW_DISK`, `PRINT_STR`, `PRINT_NUM`, `DRAW_STATE`):**
   - `DRAW_DISK` loops `count` times printing `=` via `INT 21H / AH=2`.
   - `PRINT_NUM` handles 1- and 2-digit numbers by dividing `AX` by `10` (`DIV BL`) and converting digits to ASCII (`+ 30h`).
   - `DRAW_STATE` prints the current move counter and iterates top-to-bottom through `PEG_A`, `PEG_B`, and `PEG_C`.
2. **Data Structures (`.DATA`):**
   - `PEG_A`, `PEG_B`, `PEG_C`: `dw 6 dup(0)` arrays storing disk sizes.
   - `HIST_DISK`, `HIST_SRC`, `HIST_DST`: `dw 63 dup(0)` arrays storing the moved disk, source peg, and destination peg for each step.
3. **Execution Flow (`.CODE`):**
   - Initializes `DS`, reads disk count (`1–6`), computes `total_moves = 2^n - 1`, pushes disks `n..1` onto `PEG_A`, and displays the initial state.
   - Executes the iterative move loop, updating peg arrays, printing `Moving Disk X from Y to Z`, logging to history arrays, and redrawing all pegs.
   - Prompts `Press R to reverse playback, or any other key to exit:` and, if `R` is pressed, replays `hist_index` down to `0` in reverse.

---

## How to Run

### Option 1: EMU8086 (Recommended)
1. Open **EMU8086** on Windows.
2. Load [`tower_of_hanoi.asm`](./tower_of_hanoi.asm).
3. Click **Emulate** → **Run**.
4. Enter a number from `1` to `6` when prompted.

### Option 2: DOSBox + MASM / TASM
```bat
masm tower_of_hanoi.asm;
link tower_of_hanoi.obj;
tower_of_hanoi.exe
```

---

## Sample Output Preview

```text
Tower of Hanoi-An Array-based Visualizer
--------------------------------------------------------

Enter number of disks 1-6: 3

                         --------------------------------------------------------
                         Move: 0 / 7

                         PEG A:
                         =  Disk 1
                         ==  Disk 2
                         ===  Disk 3

                         PEG B:
                         Empty

                         PEG C:
                         Empty
```
