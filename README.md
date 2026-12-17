# Pokémon GBA Battle System in VHDL (FPGA Altera/INTEL DE1 kit)

A simplified Pokémon battle system implemented in **pure VHDL**, developed for the **Altera/Intel DE1** FPGA kit (`Cyclone II EP2C20F484C7`) for the final project for the **Advanced Techniques in Digital Electronics (TAED)** course at the Department of Electrical Engineering (DEE) of the Federal University of Ceará (UFC), 2026.2

## Overview & Integrated Peripherals

1. **VGA Monitor (`640x480 @ ~60 Hz`):** Renders the battle arena at native Game Boy Advance resolution (`240x160`) scaled 2× (`480x320` centered), featuring sprites, animated HP bars, dialog boxes, and status badges.
2. **PS/2 Keyboard:** Serial decoder with 3-stage synchronization, glitch filtering, frame timeout recovery, and odd parity checking. Controls: `W/A/S/D` or arrow keys (navigate), `Z`/`Enter` (confirm), and `X`/`Backspace` (back).

## Battle Features

## Module Architecture

## Resource Usage (Cyclone II `EP2C20F484C7`)

## Tools Used

* **Quartus II 13.0.1 SP1** (synthesis and FPGA programming)
* **GHDL** (simulation and verification testbenches)
