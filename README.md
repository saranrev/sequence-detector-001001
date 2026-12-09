# 001001 Sequence Detector (Mealy FSM) in Verilog

A Mealy finite state machine that detects the serial bit sequence **001001**.
Written in Verilog and simulated in **AMD Vivado 2026.1**.

## Overview

| Property | Value |
|---|---|
| Sequence detected | `001001` |
| Input | 1 bit per clock cycle (`din`) |
| Machine type | Mealy (output depends on the current state and the current input) |
| Overlapping detection | Yes (`001001001` gives two detections) |
| Reset | Synchronous, active-high |
| Number of states | 7 (S0 to S6) |

## State Diagram

![State diagram](docs/state_diagram.jpeg)

Each arrow is labelled `input/output`.

### State meanings

| State | Bits matched so far |
|---|---|
| S0 | nothing |
| S1 | `0` |
| S2 | `00` |
| S3 | `001` |
| S4 | `0010` |
| S5 | `00100` |
| S6 | `001001` (sequence found) |

### State table

Each cell shows `next state / output`.

| Present state | din = 0 | din = 1 |
|---|---|---|
| S0 | S1 / 0 | S0 / 0 |
| S1 | S2 / 0 | S0 / 0 |
| S2 | S2 / 0 | S3 / 0 |
| S3 | S4 / 0 | S0 / 0 |
| S4 | S5 / 0 | S0 / 0 |
| S5 | S2 / 0 | S6 / **1** |
| S6 | S4 / 0 | S0 / 0 |

Notes:
- A wrong bit returns the machine to the closest state that still matches the latest bits, so only two self-loops remain (S0 on `1`, S2 on `0`).
- S6 on `0` goes to S4. The last bits `001` plus the new `0` already form `0010`, which is what makes overlapping detection work.

### Output logic

The only arrow with output 1 is `S5 --1/1--> S6`:

```verilog
assign dout = (state == S5) && din;
```

`dout` is 1 only when the machine is in S5 (the first five bits `00100` were received) and the current input bit is `1`.

## Ports

| Port | Direction | Width | Description |
|---|---|---|---|
| `clk` | input | 1 | Clock, state changes on the rising edge |
| `rst` | input | 1 | Synchronous reset, active-high |
| `din` | input | 1 | Serial data input |
| `dout` | output | 1 | High when `001001` has just been received |

## Repository Structure

```
sequence-detector-001001/
├── README.md
├── .gitignore
├── src/
│   └── sequence_detector.v        # design (Mealy FSM)
├── sim/
│   └── sequence_detector_tb.v     # testbench
└── docs/
    ├── state_diagram.jpeg         # hand-drawn state diagram
    ├── waveform.png               # Vivado simulation waveform
    └── tcl_console.png            # Vivado Tcl console output
```

## How to Run

### AMD Vivado

1. Create a new RTL project.
2. Add `src/sequence_detector.v` as a **Design Source**.
3. Add `sim/sequence_detector_tb.v` as a **Simulation Source**.
4. In Flow Navigator choose **Run Simulation → Run Behavioral Simulation**.
5. The testbench ends by itself at 260 ns. The **Tcl Console** prints each input bit and marks `<-- 001001 found` (see [Tcl Console Output](#tcl-console-output)).
6. If the console is empty, type `restart` and then `run all` in the Tcl Console.

### Icarus Verilog (optional)

```bash
iverilog -o sim.out src/sequence_detector.v sim/sequence_detector_tb.v
vvp sim.out
```

## Testbench and Results

The testbench applies a 10 ns clock, holds reset for the first 20 ns, then sends one bit per clock (changed on the falling edge):

| Input bits | Expected result |
|---|---|
| `0 0 1 0 0 1` | detected at 80 ns |
| `0 0 1` (continuing) | second detection at 110 ns, overlapping with the first |
| `1 0 1` | no detection |
| `0 0 1 0 0 0 1 0 0 1` | no detection for the first `001` or for the `1` after `001000`; detected on the last bit at 240 ns |

### Waveform

![Simulation waveform](docs/waveform.png)

The `dout` pulses are about half a clock wide because this is a Mealy output: it rises as soon as the 6th bit appears on `din` and falls at the next rising clock edge, when the state moves from S5 to S6.

### Tcl Console Output

![Tcl console output](docs/tcl_console.png)


- The first line is the idle `0` before the first bit is sent, and the last line is the final `1` held until the simulation stops.
- The three lines marked `<-- 001001 found` are the three detections: the 6th bit, the 9th bit (overlapping match) and the last bit of the stream.

## Tools

- AMD Vivado 2026.1
- Icarus Verilog (optional, for command-line simulation)

## Author

Saran
