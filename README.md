# Two-Way Traffic Light Controller (FSM)

A timed two-way traffic light controller implemented as a 6-state Moore finite state machine (FSM) in Verilog HDL, targeting the Digilent Arty A7-100T board (100 MHz clock) in Vivado v2025.2.

## Modeling Style

| Module | File | Modeling Style | Details |
| --- | --- | --- | --- |
| `light_controller` (top) | `traffic_light.srcs/sources_1/new/light_controller.v` | **Structural + Behavioral** | Structurally instantiates `clk_division` and `timing`; implements a 3-`always`-block Moore FSM (sequential state register, combinational next-state logic, combinational output decoder). |
| `clk_division` | `traffic_light.srcs/sources_1/new/clk_division.v` | **Behavioral** | 27-bit synchronous counter with asynchronous active-low reset (`reset_n`) dividing a 100 MHz clock down to a single-cycle `tick_1sec` enable pulse. |
| `timing` | `traffic_light.srcs/sources_1/new/timing.v` | **Behavioral** | Shared per-state timer combining a combinational duration lookup (`always @(*)`) and a sequential elapsed-second counter (`always @(posedge clk or negedge reset_n)`). |

*Note: Dataflow, gate-level, and switch-level modeling are not used in this project.*

## Project Structure

```text
traffic_light/
├── traffic_light.xpr
├── traffic_light.srcs/
│   └── sources_1/new/
│       ├── clk_division.v
│       ├── light_controller.v
│       └── timing.v
├── .gitignore
└── README.md
```

## FSM States & Timing

Total full cycle duration: **72 seconds** (`45 + 5 + 2 + 15 + 3 + 2`).

| State | Encoding | Road 1 (`y1`) | Road 2 (`y2`) | Duration | Next State |
| --- | --- | --- | --- | --- | --- |
| `A` | `3'b000` | `GREEN` (`3'b001`) | `RED` (`3'b100`) | 45 s | `B` |
| `B` | `3'b001` | `YELLOW` (`3'b010`) | `RED` (`3'b100`) | 5 s | `C` |
| `C` | `3'b010` | `RED` (`3'b100`) | `RED` (`3'b100`) | 2 s | `D` |
| `D` | `3'b011` | `RED` (`3'b100`) | `GREEN` (`3'b001`) | 15 s | `E` |
| `E` | `3'b100` | `RED` (`3'b100`) | `YELLOW` (`3'b010`) | 3 s | `F` |
| `F` | `3'b101` | `RED` (`3'b100`) | `RED` (`3'b100`) | 2 s | `A` |

All-red clearance intervals (`C` and `F`, 2 s each) prevent conflicting green/yellow transitions between the two roads.

## Module Ports

### `light_controller` (Top Module)
- **Inputs:**
  - `clk` — 100 MHz system clock
  - `reset_n` — asynchronous active-low reset (resets FSM to state `A`)
- **Outputs:**
  - `y1 [2:0]` — Road 1 lights (`GREEN = 3'b001`, `YELLOW = 3'b010`, `RED = 3'b100`)
  - `y2 [2:0]` — Road 2 lights (`GREEN = 3'b001`, `YELLOW = 3'b010`, `RED = 3'b100`)

### `clk_division`
- Counts `0` to `99,999,999` (`27'd99_999_999`) to emit a single-cycle `tick_1sec` clock-enable pulse every 1 second at 100 MHz (avoids creating a gated/derived clock).

### `timing`
- Resets `elapsed` whenever `state != previous_state`.
- Increments `elapsed` on each `tick_1sec` pulse and emits a 1-cycle `time_done` pulse when `elapsed == duration - 1`.

## Tool & Target Info

- **EDA Tool:** AMD Xilinx Vivado v2025.2 (64-bit)
- **Target Part:** `xc7a100tcsg324-1`
- **Board:** Digilent Arty A7-100T (`digilentinc.com:arty-a7-100:part0:1.1`)
- **Timescale:** `1ns / 1ps`

## Status & Notes

- **Synthesis:** Verified in Vivado (`synth_1` completed with 0 errors, 0 critical warnings, 0 warnings).
- **Testbench / Constraints:** This project does not currently include a dedicated simulation testbench under `sim_1/` or a user `.xdc` pin constraint file under `constrs_1/` (add an Arty A7-100T `.xdc` mapping `clk`, `reset_n`, `y1`, and `y2` before programming hardware). For faster behavioral simulation, temporarily reduce the terminal count in `clk_division.v`.
