# SPI Slave with Single-Port RAM (Verilog)

Verilog RTL implementation of an **SPI Slave** interfaced with a **Single-Port RAM**, verified in **Siemens QuestaSim** and synthesized/implemented in **Xilinx Vivado (2018.2)** (with an **ILA debug core**) using a reference **Basys 3** constraints file.

## Architecture & Modules
- **`rtl/SPI.v`** — FSM-based SPI Slave controller managing serial communication and control handshaking with the memory.
- **`rtl/RAM.v`** — Single-port RAM storing and retrieving data over the SPI interface.
- **`rtl/spi_wrap.v`** — Top-level wrapper (`SPI_Wrapper`) integrating the SPI Slave and Single-Port RAM.
- **On-Chip Debug:** Vivado implementation includes an Integrated Logic Analyzer (`u_ila_0`) and debug hub (`dbg_hub`) for hardware probing.

## Repository Structure
- `rtl/` — Verilog design modules (`SPI.v`, `RAM.v`, `spi_wrap.v`)
- `tb/` — Testbench (`spi_tb.v`)
- `sim/` — QuestaSim simulation script (`run.do`)
- `constraints/` — Reference Basys 3 constraints (`Constraints_basys3_ref.xdc`)
- `reports/` — Vivado synthesis and implementation reports

## Verification (QuestaSim)
The testbench (`tb/spi_tb.v`) exercises the SPI Slave and Single-Port RAM wrapper across write and read operations.

### Running the Simulation
Open QuestaSim from the repository root and execute:
```tcl
do sim/run.do
```
*(Note: Ensure the source paths inside `sim/run.do` point to `rtl/*.v` and `tb/spi_tb.v`.)*

## Vivado Synthesis & Implementation Reports
Generated with **Vivado 2018.2** (top module: `SPI_Wrapper`, including the ILA debug core):
- **Synthesis Utilization:** [`reports/SPI_Wrapper_utilization_synth.rpt`](reports/SPI_Wrapper_utilization_synth.rpt)
- **Placed Utilization:** [`reports/SPI_Wrapper_utilization_placed.rpt`](reports/SPI_Wrapper_utilization_placed.rpt)
- **Routed Timing Summary:** [`reports/SPI_Wrapper_timing_summary_routed.rpt`](reports/SPI_Wrapper_timing_summary_routed.rpt)
