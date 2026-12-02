First time I've written FPGA hardware code. Code is 100% artisanal human-code in top.sv.

Makes the green LEDs blink in binary up to 15 since I only have four on the Artix-7 100T.

Actual logic in top.sv.

AI-generated readme:

A beginner FPGA project for the Digilent **Arty A7-100T**. It divides the 100 MHz board clock down to a 1 Hz tick, and uses that tick to drive a 4-bit counter shown in binary on the four green LEDs (LD4-LD7).

## Controls

| Input | Action |
|---|---|
| **SW0** (up) | Pause counting |
| **BTN3** | Reset the counter to 0 (works while paused too) |

The counter counts from 0 to 15 and then wraps back to 0. The RGB LEDs are driven off.

## How it works

`top.sv` has two counters, both clocked by `CLK100MHZ`:

1. **Clock divider:** `clock_cycle` counts from 0 to 99,999,999 and wraps, so it rolls over once per second.
2. **LED counter:** `led_counter` increments on each roll-over, wrapping after 15.

Both counters update on the same clock edge (no derived clocks), which is what makes the design fully synchronous.

## Files

| File | Purpose |
|---|---|
| `top.sv` | The design (SystemVerilog) |
| `arty_a7_100t.xdc` | Pin and clock constraints for the Arty A7-100T |
| `build.tcl` | Non-project Vivado script: synthesis, place & route, bitstream, and reports |

## Requirements

- [AMD Vivado](https://www.amd.com/en/products/software/adaptive-socs-and-fpgas/vivado.html) (the free Standard edition supports the Artix-7 100T), with `vivado` on your `PATH`
- [openFPGALoader](https://github.com/trabucayre/openFPGALoader), to program the board over USB

## Build

```bash
vivado -mode batch -nojournal -nolog -source build.tcl
```

This produces:

- `top.bit`: the bitstream
- `timing_summary.rpt`: timing results (check that WNS is non-negative)
- `utilization.rpt`: resources used
- `post_synth.v`: the synthesized netlist

## Flash

Plug the Arty in over its micro-USB port, then:

```bash
openFPGALoader -b arty_a7_100t top.bit
```

This loads the design into the FPGA's configuration memory, so it's lost when the board loses power. To write it to the onboard SPI flash so it survives power cycles, add `-f`:

```bash
openFPGALoader -b arty_a7_100t -f top.bit
```

On Linux, if openFPGALoader can't find the board without `sudo`, install its [udev rules](https://trabucayre.github.io/openFPGALoader/guide/install.html#udev-rules).
