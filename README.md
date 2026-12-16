# ReLU Accelerator — RTL to GDSII

[![RTL](https://img.shields.io/badge/RTL-Verilog-blue)](https://github.com/hiteshtp09/ReLU-RTL-to-GDSII)
[![Flow](https://img.shields.io/badge/ASIC%20Flow-OpenLane%20%7C%20OpenROAD-orange)](https://github.com/The-OpenROAD-Project/OpenROAD)
[![PDK](https://img.shields.io/badge/PDK-SKY130A-green)](https://github.com/google/skywater-pdk)

An end-to-end ASIC implementation of an **8-bit signed Rectified Linear Unit (ReLU) activation function**, written in Verilog HDL and taken through an RTL-to-GDSII physical-design flow using OpenLane and open-source VLSI tools.

The project demonstrates how a small combinational RTL block is transformed into a standard-cell layout, from functional RTL through physical implementation and layout inspection.

---

## 1. Project Overview

ReLU is a commonly used activation function in neural-network datapaths. It suppresses negative input values and passes non-negative values to the output.

For an input value \(x\), the ReLU operation is:

\[
\operatorname{ReLU}(x) = \max(0,x)
\]

For this project, the input is an **8-bit signed value**. The design is combinational and does not require a clock.

### Design Summary

| Parameter | Description |
|---|---|
| Design | ReLU accelerator |
| Top-level design name | `relu` |
| RTL language | Verilog HDL |
| Input representation | 8-bit signed |
| Function | \(y = \max(0,x)\) |
| Design type | Clockless combinational logic |
| Physical-design flow | OpenLane / OpenROAD |
| Target technology | SKY130A |

---

## 2. RTL-to-GDSII Implementation Flow

The RTL-to-GDSII process converts the behavioral Verilog description into a physical layout made from technology-specific standard cells and interconnect.

The major stages covered by this project are:

1. **RTL Design** — Describe the ReLU function using synthesizable Verilog.
2. **Functional Verification** — Exercise the design with testbench input patterns and check its output behavior.
3. **Logic Synthesis** — Convert the RTL into a gate-level netlist mapped to the target standard-cell library.
4. **Floorplanning** — Define the die/core region and establish the physical area available for implementation.
5. **Placement** — Position the standard cells within the core while considering placement constraints and density.
6. **Routing** — Create physical metal interconnections between pins and standard-cell terminals.
7. **Layout Inspection** — Inspect the generated physical layout and power connections using layout tools.

The design is configured as a clockless combinational block. Accordingly, the OpenLane configuration leaves `CLOCK_PORT` empty and disables clock-tree synthesis (`RUN_CTS = 0`).

---

## 3. Repository Structure

The repository is organized by implementation stage:

```text
ReLU-RTL-to-GDSII/
├── src/                         # Verilog RTL source
├── testbench/                   # RTL testbench
├── simulation/                  # Simulation-related files
├── synthesis/                   # Synthesis outputs and reports
├── timing/
│   └── reports/                 # Timing reports
├── physical_design/             # Physical-design stages and documentation
│   └── floorplanning/
│       ├── README.md
│       └── screenshots/         # Physical-design screenshots used below
├── results/                     # Generated implementation results
├── config.tcl                   # OpenLane design configuration
├── metrics.csv                  # Collected implementation metrics
└── README.md
```

Generated files and subdirectories may vary with the OpenLane run and the results retained in the working directory.

---

## 4. Physical-Design Configuration

The OpenLane configuration identifies the design, RTL source, and floorplanning targets.

Relevant settings from `config.tcl`:

| Configuration | Value | Purpose |
|---|---:|---|
| `DESIGN_NAME` | `relu` | Names the design |
| `VERILOG_FILES` | `$::env(DESIGN_DIR)/src/relu.v` | Selects the RTL source |
| `CLOCK_PORT` | `""` | Specifies that the design has no clock port |
| `RUN_CTS` | `0` | Disables clock-tree synthesis |
| `FP_CORE_UTIL` | `10` | Sets the configured floorplan core-utilization target |
| `PL_TARGET_DENSITY` | `0.60` | Sets the placement target density |

These are configuration targets; they should not be confused with measured utilization values reported by an individual implementation run.

---

## 5. Physical-Design Results and Layout Inspection

The following screenshots document the physical implementation and layout inspection of the ReLU design. The images are stored under `physical_design/floorplanning/screenshots/` and are referenced using repository-relative PNG paths.

### 5.1 Full Layout View

The full-chip layout view shows the overall arrangement of the ReLU standard-cell region, including the repeated placement rows, routing layers, and surrounding power connections. It provides a high-level view of the implemented physical structure.

![Full physical layout](physical_design/floorplanning/screenshots/floorplan.png)

### 5.2 Detailed Layout View

The zoomed layout view highlights individual physical structures within the design. It makes the cell regions, layer geometry, and local interconnect easier to inspect than in the full-layout view.

![Detailed physical layout](physical_design/floorplanning/screenshots/floorplanning_zoom.png)

### 5.3 Power-Net Connectivity

The layout view with power-net labels identifies the power and ground connections, including `VPWR` and `VGND`. These special nets distribute the power-supply connections through the physical design.

![Power-net layout](physical_design/floorplanning/screenshots/floorplanning_overview.png)

### 5.4 OpenROAD Physical-Design View

The OpenROAD view shows the design in the physical-design environment. The visible routing tracks and power connections provide a view of the implementation database and its physical connectivity.

![OpenROAD physical-design view](physical_design/floorplanning/screenshots/floorplanning_openroad.png)

### 5.5 Implementation Area Summary

The run-terminal screenshot records the reported die area, core area, and placement utilization for the captured run:

| Metric | Reported value |
|---|---:|
| Die area | 41.26 × 51.98 µm |
| Core area | 29.90 × 29.92 µm |
| Placement utilization | 19% |

These values describe the run shown in the screenshot and may differ if the design configuration or implementation flow is changed.

![Implementation area and utilization summary](physical_design/floorplanning/screenshots/floorplanning_metrics.png)

### 5.6 OpenLane Configuration

The configuration screenshot shows the key Tcl parameters used for this design, including the RTL source path, clockless-design settings, and floorplanning targets.

![OpenLane configuration](physical_design/floorplanning/screenshots/floorplanning_config.tcl.png)

---

## 6. Tools and Technology

| Tool / Technology | Role |
|---|---|
| Verilog HDL | RTL description of the ReLU function |
| Icarus Verilog / simulation environment | RTL functional simulation |
| Yosys | Logic synthesis |
| OpenLane | Flow orchestration and design configuration |
| OpenROAD | Physical-design implementation and routing |
| Magic / layout viewer | Physical layout inspection |
| SKY130A | Target process technology |

Tool versions and exact execution commands depend on the local OpenLane installation and run environment.

---

## 7. Key Takeaways

- Implemented an 8-bit signed ReLU activation function in Verilog.
- Used a clockless combinational implementation, with CTS disabled in the design configuration.
- Followed an ASIC implementation flow using OpenLane and OpenROAD.
- Inspected the physical layout and power-net connectivity in layout tools.
- Recorded implementation area and utilization values from the captured run.

---
## Author

**Hitesh T P**
