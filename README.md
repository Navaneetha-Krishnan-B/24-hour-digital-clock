# 24-Hour Digital Clock on Digilent Arty A7-100T

A synchronous 24-hour digital clock (`HH:MM:SS`) implemented in Verilog HDL and verified on the **Digilent Arty A7-100T (`xc7a100tcsg324-1`)** FPGA. Developed as part of the **NIELIT Calicut Lab Workshop on FPGA Architecture and Programming using Verilog HDL**.

The design counts from `00:00:00` through `23:59:59` before wrapping synchronously back to `00:00:00`, integrating Vivado's **Virtual Input/Output (VIO)** IP for remote reset control and **Integrated Logic Analyzer (ILA)** IP for live on-chip waveform capture over JTAG.

## Key Features & Objectives Compliance

- **Modular RTL Design:** Every functional block (`clock_divider`, `bit_selector`, `seconds_counter`, `minutes_counter`, `hours_counter`, and `digital_clock_top`) is implemented as a standalone Verilog module.
- **27-Bit Clock Divider:** Instantiates Vivado's 27-bit Binary Counter IP (`c_counter_binary_0`) paired with a combinational `assign`-based `bit_selector.v` tapping `clk_out[26]` (≈ 0.745 Hz, nominal ~1 Hz from the 100 MHz system clock).
- **Synchronous Counter Cascading:** Uses single-cycle rollover enable ticks (`sec_tick` → `min_tick`) instead of ripple clocking to ensure clean timing closure on FPGA fabric.
- **Divided-Clock ILA Verification:** A single 3-probe `ila_0` core monitors `sec[5:0]`, `min[5:0]`, and `hrs[4:0]` directly on `clk_div`, while `vio_0` and `dbg_hub` remain on the free-running 100 MHz clock (`clk_100m`) to maintain reliable JTAG communication.

## Repository Structure

```text
.
├── src/
│   ├── digital_clock_top.v     # Top-level wrapper (VIO, Clock Divider, Counters, ILA)
│   ├── clock_divider.v         # Wraps 27-bit c_counter_binary_0 IP & bit_selector
│   ├── bit_selector.v          # Combinational bit tap selector (clk_out[26] final)
│   ├── seconds_counter.v       # 0–59 counter with synchronous rollover tick
│   ├── minutes_counter.v       # 0–59 counter enabled by sec_tick
│   └── hours_counter.v         # 0–23 counter enabled by min_tick
├── sim/
│   └── tb_digital_clock.v      # Self-checking 86,400-tick (full 24-hour) testbench
├── constraints/
│   └── pins.xdc                # Arty A7-100T 100 MHz clock pin (E3, LVCMOS33)
├── screenshots/
│   ├── schematic.png
│   ├── Implemented_Device_Floorplan.png
│   ├── Utilization Report.png
│   ├── Design Timing Summary.png
│   ├── On-Chip Power Summary.png
│   ├── Second-to-Minute Rollover.png
│   └── Midnight Rollover.png
└── README.md
```

## System Architecture

### Vivado IP Configuration

| IP Core | Instance | Configuration |
| :--- | :--- | :--- |
| **Binary Counter** (`c_counter_binary_0`) | `u_counter` | 27-bit output width (`26:0`), Synchronous Clear (`SCLR`) enabled |
| **VIO** (`vio_0`) | `u_vio` | 1-bit active-high output (`probe_out0`) driving global `rst`, clocked by `clk_100m` |
| **ILA** (`ila_0`) | `u_ila` | 3 native probes (`sec[5:0]`, `min[5:0]`, `hrs[4:0]`), 1,024-sample depth, clocked by `clk_div` |

### Elaborated RTL Schematic

![RTL Elaborated Schematic](screenshots/schematic.png)

## Verification & Hardware Results

### 1. Pre-Synthesis Simulation (Icarus Verilog 14.0 & GTKWave)

An exhaustive 86,400-tick self-checking testbench (`tb_digital_clock.v`) verified every state from `00:00:00` through `23:59:59` and the synchronous wraparound back to `00:00:00` with **0 errors**.

#### Run Simulation Locally

```bash
iverilog -o sim.vvp src/bit_selector.v src/seconds_counter.v src/minutes_counter.v src/hours_counter.v sim/tb_digital_clock.v
vvp sim.vvp
gtkwave digital_clock.vcd
```

### 2. Post-Implementation Hardware Metrics (AMD Vivado 2024.1)

*Note: Hardware metrics and live ILA rollover captures below were collected with `u_ila/clk` wired to `clk_div` and `bit_selector.v` temporarily tapping `clk_out[1]` (25 MHz) so a full 86,400-tick day completes in 3.456 ms (rather than ~32.2 hours at `clk_out[26]`). The final archived RTL restores `clk_out[26]`.*

#### Resource Utilization (`xc7a100tcsg324-1`)

| Module / Group | Slice LUTs (63,400) | Slice Registers (126,800) | Slices (15,850) | BRAM Tile (135) |
| :--- | :---: | :---: | :---: | :---: |
| **Clock Logic** (`u_clkdiv`, `u_sec`, `u_min`, `u_hrs`) | 19 (~0.03%) | 21 (~0.02%) | — | 0 |
| **Debug IP** (`u_ila`, `u_vio`, `dbg_hub`) | 1,278 (~2.02%) | 2,173 (~1.71%) | — | 0.5 (0.37%) |
| **Total (`digital_clock_top`)** | **1,296 (2.04%)** | **2,194 (1.73%)** | **664 (4.19%)** | **0.5 (0.37%)** |

*(Additional primitives: 1 Bonded IOB, 3 BUFGCTRL, 1 BSCANE2.)*

![Post-Implementation Utilization Report](screenshots/Utilization%20Report.png)

#### Static Timing & On-Chip Power

- **Setup Slack (WNS):** `+3.708 ns` (0 / 3,709 failing endpoints)
- **Hold Slack (WHS):** `+0.068 ns` (0 / 3,693 failing endpoints)
- **Pulse Width Slack (WPWS):** `+3.750 ns` (0 / 2,089 failing endpoints)
- **Total On-Chip Power:** `0.095 W` (`0.084 W` Static / 89%, `0.011 W` Dynamic / 11%)
- **Junction Temperature:** `25.4 °C` (Thermal Margin: `59.6 °C`)

![Design Timing Summary](screenshots/Design%20Timing%20Summary.png)

![On-Chip Power Summary](screenshots/On-Chip%20Power%20Summary.png)

![Implemented Device Floorplan](screenshots/Implemented_Device_Floorplan.png)

### 3. Live On-Board ILA Captures

Programmed on the Arty A7-100T over JTAG (`3 MHz`). Advancing at **1 sample per tick** confirms that `u_ila` samples directly on `clk_div`:

- **Second-to-Minute Rollover:** Synchronous `05:23:59` → `05:24:00` transition at sample `512`.

![Live ILA Second-to-Minute Rollover](screenshots/Second-to-Minute%20Rollover.png)

- **Midnight Rollover:** Simultaneous `23:59:59` → `00:00:00` wraparound at sample `512`.

![Live ILA Midnight Rollover](screenshots/Midnight%20Rollover.png)

## Author

**Navaneethakrishnan B**  
B.Tech Electronics Engineering (VLSI Design and Technology) — VIT Chennai
