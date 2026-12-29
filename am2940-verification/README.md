# My Am2940 project

Hi, I'm Robert. This is my VLSI course project: the Am2940, an 8-bit DMA address generator, written in Verilog, with a SystemVerilog testbench I built around it.

![The Am2940 moving six words, starting at address 40](docs/demo.gif)

**[Try the interactive simulator](https://Drexel7.github.io/am2940-verification/)**: pick an instruction, press Clock and watch the registers, counters and `done` change.

## The chip in one minute

When a device copies a block of data straight into memory, something has to say where each word goes and when to stop. That is the Am2940's job. You give it a start address and a word count. On every clock it moves to the next address and updates the count, then raises `done` on the last word.

The animation shows this: load address `40`, load `6` words, count, and `done` turns red at address `45`.

## What I built

```mermaid
flowchart LR
  G[Generator] --> D[Driver] --> C[Am2940] --> M[Monitor] --> S[Scoreboard]
  D -- expected packets --> S
```

- **The chip**: registers, multiplexers, counters, `done` logic and the instruction decoder, each as its own Verilog module.
- **The testbench**: a generator, driver, monitor and scoreboard, connected with mailboxes.
- **The tests**: a basic one, plus random delays, everything random, and stress with backpressure.

## Where it stands

It isn't finished. The testbench sends packets and observes the chip, but the scoreboard comparisons don't pass yet. The main reasons:

- The driver and monitor packets get out of step, so the scoreboard compares the wrong pairs.
- My expected values are fixed per instruction. They need to come from a model of the chip.

## What I took from it

I learned how the parts of a verification environment fit together, and that keeping expected and actual packets in sync is harder than generating them.

## What I want to do next

1. Get the packets in sync and add a reference model.
2. Split the scoreboard into separate checkers for instructions, data, control signals and timing.
3. Add functional coverage.

## Run it

Open `project/project.xpr` in Vivado 2024.2, choose a test in `env/top.sv`, and run the behavioral simulation. The instruction table, folder layout and full list of known issues are in [docs/TECHNICAL.md](docs/TECHNICAL.md).
