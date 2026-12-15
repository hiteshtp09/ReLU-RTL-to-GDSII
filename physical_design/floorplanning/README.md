# Floorplanning

This stage uses **OpenROAD** to generate the floorplan for the `relu` design and inspect its physical layout, floorplan parameters, area results, and power distribution.

The screenshots are stored in the GitHub repository at:

`physical_design/floorplanning/screenshots/`

This README is intended to be saved as `physical_design/floorplanning/README.md`.

All image references in this README use paths relative to the `physical_design/floorplanning/` directory. Keep the README in that directory for the links to resolve correctly.

## 1. Floorplanning Configuration

The `config.tcl` file specifies the design name and RTL source. Since `relu` is a clockless combinational design, the clock port is left empty and clock-tree synthesis is disabled.

The relevant configuration is:

| Parameter | Value |
|---|---:|
| `DESIGN_NAME` | `relu` |
| `VERILOG_FILES` | `$::env(DESIGN_DIR)/src/relu.v` |
| `CLOCK_PORT` | Empty |
| `RUN_CTS` | `0` |
| `FP_CORE_UTIL` | `10` |
| `PL_TARGET_DENSITY` | `0.60` |

![Floorplanning configuration](screenshots/floorplanning_config.tcl.png)

The core utilization setting is used during floorplan initialization, while the target density is supplied to the placement stage. These parameters guide floorplanning and placement. The configuration identifies the design as clockless by leaving `CLOCK_PORT` empty and setting `RUN_CTS` to `0`.

## 2. Generated Floorplan Overview

The OpenROAD layout shows the generated floorplan for the `relu` design. The die boundary represents the overall layout footprint, while the core is the inner region allocated for standard-cell placement. I/O pins are arranged around the design boundary.

![Floorplan overview](screenshots/floorplanning_overview.png)

### Floorplanning Results

| Metric | Result |
|---|---:|
| Die dimensions | **41.26 × 51.98 µm** |
| Die area | **2,145.89 µm²** |
| Core dimensions | **29.90 × 29.92 µm** |
| Core area | **894.61 µm²** |
| Detailed-placement utilization | **19%** |

**Area analysis:** The die area of **2,145.89 µm²** represents the complete physical footprint of the design. Within this boundary, the core occupies **894.61 µm²**, providing the region for standard-cell placement and implementation. The remaining die area accommodates the space outside the core, including peripheral physical-design requirements.

The core occupies approximately **41.7% of the total die area**. The detailed-placement utilization of **19%** indicates that the placed standard cells use a relatively small portion of the available core area, leaving room for routing and placement flexibility.

## 3. Terminal Verification of Floorplan Metrics

The terminal output captured from the OpenLane run directory reports the die dimensions, core dimensions, and placement utilization.

![Terminal floorplan metrics](screenshots/floorplan.png)

The terminal output confirms:

- Die dimensions: **41.26 × 51.98 µm**
- Core dimensions: **29.90 × 29.92 µm**
- Placement utilization: **19%**

This terminal capture provides a command-line record of the dimensions and utilization values summarized above.

## 4. Power Distribution – VPWR Net

The `VPWR` net is selected in OpenROAD to inspect the power distribution routing. The Inspector identifies it as a **POWER** net with **ROUTED** wire type and marks it as a special net.

![OpenROAD floorplan and VPWR routing](screenshots/floorplanning.png)

The highlighted horizontal shapes show the routed power structure across the design. The Inspector reports:

| Inspector property | Reported value |
|---|---|
| Net name | `VPWR` |
| Signal type | `POWER` |
| Wire type | `ROUTED` |
| Special | `True` |
| ITerms | **87 items** |
| BTerms | **1 item** |

The Inspector's terminal counts indicate the terminals associated with the selected power net.

## 5. Zoomed View of Power Routing

The zoomed layout provides a closer view of the power distribution structure, making the horizontal power rails, intersecting vertical routing shapes, and nearby pin labels easier to inspect.

![Zoomed VPWR power routing](screenshots/floorplanning_zoom.png)

This view provides additional detail on the physical arrangement and connectivity of the power-routing structures across the core.

## 6. Floorplan Generation Log

The OpenROAD scripting panel shows that the merged LEF and the `relu` DEF were read successfully. The log reports:

| Reported item | Count |
|---|---:|
| Technology layers | 14 |
| Technology vias | 25 |
| Library cells | 441 |
| Pins | 18 |
| Components | 50 |
| Component terminals | 211 |
| Special nets | 2 |
| Special-net connections | 174 |
| Signal nets | 23 |
| Signal-net connections | 36 |

These messages indicate that the floorplan database was populated with the technology information, design components, pins, nets, and connectivity information.

## 7. Additional Floorplan Capture

The repository also contains `floorplanning.png`, which is included above in the VPWR inspection section. The dedicated overview and zoom screenshots are documented separately in Sections 2 and 5.

## 8. Tools and File Formats Used

- **OpenROAD** – floorplan generation, physical-layout inspection, and power-net visualization.
- **OpenLane** – design-flow environment and run directory.
- **LEF/DEF** – technology and design data used by the physical-design flow.
- **TCL** – floorplanning and flow configuration.

## 9. Screenshot Files

The screenshot directory shown in the repository contains the following files:

| Screenshot file | Use in this README |
|---|---|
| `screenshots/floorplan.png` | Terminal floorplan dimensions and utilization metrics. |
| `screenshots/floorplanning.png` | OpenROAD layout and VPWR net inspection. |
| `screenshots/floorplanning_config.tcl.png` | Design and floorplanning configuration. |
| `screenshots/floorplanning_overview.png` | Generated floorplan overview. |
| `screenshots/floorplanning_zoom.png` | Zoomed view of the power-routing structure. |

All image paths correspond exactly to the filenames visible in the repository screenshot. The README is intended to be saved as `physical_design/floorplanning/README.md`, alongside the existing `screenshots/` directory. The three screenshots supplied in this chat are included in the accompanying ZIP as PNG files; the overview and zoom images are referenced by their existing repository filenames.
