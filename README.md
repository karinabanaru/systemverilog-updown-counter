# Up/Down Counter in SystemVerilog

A small project I built to practice digital design and verification. It's a parameterized up/down counter, along with a testbench that checks the design automatically.

## What the counter does

- Counts up or down, and wraps around at the ends (e.g. 9 → 0 when counting up, 0 → 9 when counting down)
- Width and maximum value are set through parameters (`WIDTH`, `MOD`), so the same module works as a decade counter, a 4-bit counter, and so on
- Synchronous reset, count enable and parallel load
- If a value outside the valid range is loaded, the counter goes to 0
- A `tc` (terminal count) output signals when the counter is about to wrap

When several control signals are active at the same time, reset wins over load, and load wins over enable.

## How it's tested

The testbench doesn't just generate waveforms to inspect by eye; it checks the results by itself:

- A simple reference model runs alongside the design, and the two outputs are compared on every clock cycle
- It starts with a few directed tests (reset, counting up, holding, counting down, loading a value, loading an out-of-range value)
- Then it runs 500 cycles of random inputs to catch cases the directed tests might miss

At the end of the simulation it prints either `TEST PASSED` or the number of errors found.

## Files

- `counter.sv` – the design
- `tb_counter.sv` – the testbench

## Running it

The easiest way is [EDA Playground](https://www.edaplayground.com): put `counter.sv` in the design window and `tb_counter.sv` in the testbench window, choose Aldec Riviera-PRO as the simulator and press Run.

With QuestaSim / ModelSim:

```
vlog counter.sv tb_counter.sv
vsim -c tb_counter -do "run -all; quit"
```
