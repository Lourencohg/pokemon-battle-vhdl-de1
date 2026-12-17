# Pokémon GBA Battle System in VHDL (FPGA Altera/INTEL DE1 kit)
## Note on Sprites (`.mif` Files)
Just for safety reasons, sprite and palette memory initialization files (`sprites.mif` and `paletas.mif`) are **not** included in this repository. To synthesize and run the project in Quartus II, you need to provide your own `64×64` (16-color / 4-bit indexed) sprite `.mif` files matching the expected memory format:

* `sprites.mif`: 16,384 words × 4 bits (4 sprites: 2 player back sprites + 2 opponent front sprites)
* `paletas.mif`: 64 words × 12 bits (`RRRRGGGGBBBB`, 16 colors per sprite)


A simplified Pokémon battle system implemented in **pure VHDL**, developed for the **Altera/Intel DE1** FPGA kit (`Cyclone II EP2C20F484C7`) for the final project for the **Advanced Techniques in Digital Electronics (TAED)** course at the Department of Electrical Engineering (DEE) of the Federal University of Ceará (UFC), 2026.2.

## Overview & Integrated Peripherals

1. **VGA Monitor:** Renders the battle arena at native Game Boy Advance resolution it does features sprites, animated HP bars, dialog boxes, and status
2. **PS/2 Keyboard:** Serial decoder. Controls: `W/A/S/D` or arrow keys (navigate), `Z`/`Enter` (confirm), and `X`/`Backspace` (back).

## Battle Features

* **Preset Teams:** Player (Squirtle & Pikachu) vs. Opponent AI (Charmander & Bulbasaur). It can be chanced in the files
* **Turn-Based Logic:** Pokémon switching, item usage, type-effectiveness and damage calculation (Water, Fire, Grass, Electric, Ice, and Normal), speed-based turn order, and end-of-turn status damage.
* **Status Conditions:** Poison (`ENV`), Sleep (`DOR`), and Paralysis (`PAR`).
* **Items:** 2 Potions and 1 Revive for the player; 2 Potions for the opponent.
* **Hardware Randomness:** 24-bit Galois LFSR ($x^{24}+x^{23}+x^{22}+x^{17}+1$) driving move accuracy, critical hits (1/16), damage variance, paralysis checks, sleep duration, and low-HP AI decisions.

## Module Architecture

* `top.bdf`: Top-level block diagram integrating the full system in Quartus II.
* `Teclado.vhd` / `teclas.vhd`: PS/2 protocol decoder and key event logic.
* `fsm_menu.vhd`: UI FSM and text RAM writer.
* `batalha.vhd`: Battle FSM handling rules, turn flow, "AI", and LFSR.
* `vga_sync.vhd` / `renderer.vhd`: VGA sync generator and 4-stage rendering pipeline using `.mif` ROMs.
* `ram_texto.vhd` / `rom_mif.vhd`: Memory blocks for the text box, fonts, and lookup tables.
* `pokedexpkg.vhd` / `spritespkg.vhd` / `textospkg.vhd`: VHDL packages with Pokémon stats, sprite positioning, and battle text.

## Resource Usage (Cyclone II `EP2C20F484C7`)

| Resource | Used | Available |
| :--- | :---: | :---: |
| Logic Elements | 2,907 (16%) | 18,752 |
| Memory Bits | 71,168 (30%) | 239,616 |
| 9-bit Multipliers | 9 (17%) | 52 |
| Pins | 18 (6%) | 315 |

## Tools Used

* **Quartus II 13.0.1 SP1** (synthesis and FPGA programming)
* **GHDL** (simulation and verification testbenches)
