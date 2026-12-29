# Am2940 DMA Address Generator: RTL and SystemVerilog Testbench

A Verilog model of the **Am2940**, an 8-bit DMA address generator, with a class-based SystemVerilog testbench. Built as a VLSI course project in Vivado 2024.2.

## What the chip does

During a DMA transfer, the Am2940 produces the memory addresses and tracks how many words have been moved. It holds a start address and a word count, steps both counters, and raises `done` when the transfer is complete.

| `instr` | Operation |
|---|---|
| `000` | Write control register |
| `001` | Read control register |
| `010` | Read word counter |
| `011` | Read address counter |
| `100` | Reinitialize counters |
| `101` | Load address |
| `110` | Load word count |
| `111` | Enable counters |

Control register bits 1:0 select how `done` is generated. Bit 2 selects whether the address counts up (`0`) or down (`1`).

## Testbench

```
generator -> driver -> DUT -> monitor -> scoreboard
                |                            ^
                +----- expected packets -----+
```

- **Generator**: random packets, with optional corner cases and bursts
- **Driver**: drives the interface, with optional random delays and idle gaps ("backpressure")
- **Monitor**: samples the DUT inputs and outputs
- **Scoreboard**: compares expected and observed packets

| Test | Packets | Enabled features |
|---|---|---|
| `basic` | 5 | none |
| `random_delay` | 25 | random delays |
| `all_random` | 50 | delays, backpressure, corner cases, bursts |
| `stress_back_pressure` | 100 | longer delays, backpressure, corner cases |

## Repository layout

```
hdl/      RTL: top level (am2940.v) and building blocks (lib_modules.v)
env/      testbench classes, interface and top.sv
tests/    the four tests
project/  Vivado project and waveform configuration
results/  saved simulation logs
docs/     this file, the interactive simulator and its preview
```

## Running it

1. Open `project/project.xpr` in Vivado 2024.2.
2. In `env/top.sv`, uncomment the test to run and comment out the others. The stress test is active by default.
3. Select **Run Simulation > Run Behavioral Simulation**.

## Status

Work in progress. The environment generates, drives and monitors traffic, but **the scoreboard does not pass yet**: the saved logs show 0 of 3 comparisons passing for `all_random` and 0 of 6 for `random_delay`. Both logs end before the test finishes.

Known issues in the testbench:

- **Packets lose alignment.** The driver sends every packet to the scoreboard, but the monitor skips `instr = 000`, so later packets are compared with the wrong partner.
- **Expected values do not model the chip.** The generator uses fixed values per instruction instead of tracking the registers and counters.
- **Idle cycles overwrite the control register.** The driver idles with `instr = 000` and `datain = 0`, which is a control register write, so only control mode 0 is exercised.

Next steps: add a reference model, fix packet matching, choose a safe idle instruction, then add checkers and functional coverage.
