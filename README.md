# 8086-Compatible Memory Subsystem with Minimal CPU & MMIO Hardware Multiplier

This repository contains the Verilog implementation and behavioral verification of an 8086-compatible memory subsystem featuring a minimal Fetch–Decode–Execute CPU (`cpu_8086`), Even/Odd ROM & RAM banks, a 74LS138 address decoder, and a memory-mapped hardware accelerator (16-bit multiplier) with interrupt-driven handshaking.

## 🛠 Features

- **Minimal 8086 Control Unit:** 7-state Fetch–Decode–Execute FSM using `PC` (starting at `F0000h`), `IR`, and `AX` to fetch 16-bit instructions from ROM, decode 4-bit opcodes, transfer data between RAM and peripherals, and poll `INTR` (full x86 ISA/ALU/segmentation intentionally omitted).
- **Address Decoding:** 74LS138 decoder logic dividing the 20-bit address bus into RAM (`0xxxxH`), Accelerator (`2xxxxH`), and ROM (`FxxxxH`) regions.
- **Bank Organization:** Even and Odd 8-bit memory banks handling 16-bit word access via `BHE#` and `A0`.
- **MMIO Accelerator:** Memory-mapped 16-bit multiplier with operand (`A`, `B`), control, and result registers, asserting `INTR` upon computation completion.
- **Bus Contention Management:** Tri-state (`ZZZZ`) `cpu_data_bus` arbitration with proper write hold-time handling (`S_WRITE_END` → `S_WRITE_HOLD`).

## 📐 Architecture

![RTL Schematic](docs/schematic.png)

## ⏱ Simulation & Verification

Verified using Vivado Simulator (XSim) with `top_system` driven solely by `clk` and `rst_n`:

- `tb_memory_subsystem` initializes `RAM[00000h] = 0003h`, `RAM[00002h] = 0005h`, and loads an 8-instruction program into Even/Odd ROM (`F0000h`–`F000Eh`).
- `u_cpu` fetches instructions sequentially (`PC += 2`), reads operands from RAM into `AX`, and writes them to the accelerator (`20000h`, `20002h`).
- After `INTR` asserts, `u_cpu` reads the product `000Fh` (15) from `20008h` into `AX` and stores it back into `RAM[00004h]` before halting (`S_HALT`).

![Waveform](docs/simulation_wave.png)
