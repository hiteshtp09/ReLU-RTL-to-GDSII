# ReLU Accelerator — RTL to GDSII

[![RTL](https://img.shields.io/badge/RTL-Verilog-blue)](https://github.com/hiteshtp09/ReLU-RTL-to-GDSII)
[![Flow](https://img.shields.io/badge/ASIC%20Flow-OpenLane%20%7C%20OpenROAD-orange)](https://github.com/The-OpenROAD-Project/OpenROAD)
[![PDK](https://img.shields.io/badge/PDK-SKY130A-green)](https://github.com/google/skywater-pdk)

A Verilog RTL implementation of an **8-bit signed ReLU (Rectified Linear Unit) accelerator**, taken through a complete open-source ASIC flow: simulation with Icarus Verilog and GTKWave, synthesis with Yosys, physical design (floorplanning, placement, routing) with OpenLane / OpenROAD on the **SKY130A** process, and a final GDSII layout inspected in Magic and KLayout.

---

## 1. What Is the ReLU Function?

ReLU is one of the most common activation functions in neural networks. It suppresses negative values and passes non-negative values through unchanged.

For an input `x`:

$$
\mathrm{ReLU}(x) = \max(0, x)
$$

Here:
- If `x < 0`, the output is `0`.
- If `x >= 0`, the output is `x`.

### Where and why is ReLU used?

ReLU is typically applied after a convolution or fully connected layer in a neural-network datapath. It is popular because it:
- is extremely cheap to compute (no multiplier, no exponential, no divider);
- introduces the non-linearity a network needs to learn complex patterns;
- keeps gradients simple during training.

Because it is so simple, it is a good candidate for a hardware accelerator and a good first block to take all the way to silicon.

---

## 2. How ReLU Maps to Hardware

The input is an **8-bit two's-complement signed number**. The most significant bit (`data_in[7]`) is the **sign bit**:

- `data_in[7] = 1` → the number is negative → output must be `0`
- `data_in[7] = 0` → the number is non-negative → output equals the input

So ReLU needs no comparator and no adder. It is just the sign bit gating each data bit:

```
data_out[7] = 0
data_out[i] = data_in[i] AND (NOT data_in[7])      for i = 0 .. 6
```

This is a purely **combinational** design: no clock, no reset, no state. The OpenLane configuration therefore leaves `CLOCK_PORT` empty and disables clock-tree synthesis (`RUN_CTS = 0`).

### Design Summary

| Parameter | Description |
|---|---|
| Design | ReLU accelerator |
| Top-level module | `relu` |
| RTL language | Verilog HDL |
| Input / output width | 8-bit signed in, 8-bit out |
| Function | `y = max(0, x)` |
| Design type | Clockless combinational logic |
| Physical-design flow | OpenLane / OpenROAD |
| Target technology | SKY130A |

---

## 3. Example Using the Testbench Inputs

The testbench applies three input values, one every 10 ns:

| Time | `data_in` (hex) | Signed value | Expected ReLU | `data_out` (hex) |
|---:|---:|---:|---:|---:|
| 0 ns | `00` | 0 | 0 | `00` |
| 10 ns | `F9` | -7 | 0 | `00` |
| 20 ns | `08` | +8 | 8 | `08` |

`F9` is `1111_1001` in binary. Its sign bit is 1, so it is the two's-complement representation of -7, and ReLU clamps it to zero. `08` has a sign bit of 0, so it passes through unchanged.

---

## 4. RTL-to-GDSII Implementation Flow

The flow converts the behavioral Verilog description into a physical layout made of SKY130 standard cells and metal interconnect. The stages covered in this project are:

1. **RTL Design** — describe ReLU in synthesizable Verilog.
2. **Functional Verification** — simulate with a testbench and inspect the waveforms in GTKWave.
3. **Logic Synthesis** — convert RTL into a gate-level netlist with Yosys.
4. **Floorplanning** — define the die and core area, the power grid and the I/O pins.
5. **Placement** — position the standard cells inside the core.
6. **Routing** — connect the cells with metal wires.
7. **Final GDSII Layout** — inspect the finished layout in Magic and KLayout.

---

## 5. Functional Simulation

The RTL is compiled and simulated with Icarus Verilog. The testbench (`relu_tb`) drives `data_in` with the three values from Section 3 and dumps a VCD file (`relu.vcd`) for inspection in GTKWave.

### GTKWave waveform

![GTKWave waveform of relu_tb showing data_in, data_out and the test loop variables](https://raw.githubusercontent.com/hiteshtp09/ReLU-RTL-to-GDSII/main/simulation/screenshots/relu_waveform.png)

The waveform confirms the expected behavior:

- **0 – 10 ns:** `data_in = 00`, `data_out = 00`.
- **10 – 20 ns:** `data_in = F9` (shown as `value = -7`). The output stays at `00`, so the negative input is suppressed.
- **20 – 30 ns:** `data_in = 08` (`value = 8`). The output becomes `08`, so the positive input passes through.

The helper signals `i`, `num_inputs`, `status` and `value` belong to the testbench loop: `i` counts the test vectors (0, 1, 2), `num_inputs` is 3, and `value` is the signed decimal interpretation of the current input.

---

## 6. Logic Synthesis (Yosys)

Yosys reads the RTL and maps it to a gate-level netlist (`synthesis/relu_synth.v`). Because ReLU is only a sign-bit mask, the synthesized result is very small.

### Synthesized netlist diagram

![Yosys netlist diagram showing seven ANDNOT gates and a constant zero for the MSB](https://raw.githubusercontent.com/hiteshtp09/ReLU-RTL-to-GDSII/main/synthesis/screenshots/yosys_synthesis.png)

How to read this diagram:

- The input bus `data_in` is split into individual bits (`0:0`, `1:1`, ..., `6:6`).
- Each of the seven lower bits feeds input **A** of an `$_ANDNOT_` gate, and the sign bit `7:7` feeds input **B** of every gate. Each gate computes `Y = A AND (NOT B)`, which is exactly `data_in[i] & ~data_in[7]`.
- The outputs of the gates are recombined into `data_out[6:0]`.
- The top output bit `data_out[7]` is tied to the constant `1'b0`, since a ReLU result can never be negative.

The result is seven two-input gates plus one constant, matching the hardware mapping in Section 2. Inside the OpenLane flow, these generic gates are mapped to real SKY130 standard cells.

---

## 7. Physical-Design Configuration

OpenLane is driven by a short `config.tcl`:

![config.tcl opened in nano showing the OpenLane configuration for relu](https://raw.githubusercontent.com/hiteshtp09/ReLU-RTL-to-GDSII/main/physical_design/floorplanning/screenshots/floorplanning_config.tcl.png)

| Configuration | Value | Purpose |
|---|---:|---|
| `DESIGN_NAME` | `relu` | Names the design |
| `VERILOG_FILES` | `$::env(DESIGN_DIR)/src/relu.v` | Selects the RTL source |
| `CLOCK_PORT` | `""` | The design has no clock port |
| `RUN_CTS` | `0` | Disables clock-tree synthesis |
| `FP_CORE_UTIL` | `10` | Floorplan core-utilization target (%) |
| `PL_TARGET_DENSITY` | `0.60` | Placement target density |

A low `FP_CORE_UTIL` of 10 leaves a lot of free space around the cells, which keeps routing easy for such a tiny block. These are configuration *targets*, not measured results from a run.

---

## 8. Floorplanning

Floorplanning defines the die and core boundary, creates the standard-cell rows, builds the power grid (`VPWR` and `VGND` stripes), and places the I/O pins around the boundary. At this stage only physical-only cells such as the `PHY_*` end-cap cells and tap cells are placed; the ReLU logic gates are placed in the next step.

### Floorplan overview

![OpenROAD view of the full floorplan with the VPWR net selected](https://raw.githubusercontent.com/hiteshtp09/ReLU-RTL-to-GDSII/main/physical_design/floorplanning/screenshots/floorplanning_overview.png)

The rectangle is the die, and the smaller block in the middle is the core where the cell rows live. The cyan horizontal stripes and maroon vertical stripes are the power grid, and the arrows around the boundary are the I/O pins (8 inputs, 8 outputs). With the `VPWR` net selected, the Inspector shows a `POWER` special net with a bounding box of `(5.28, 10.64)` to `(35.66, 41.04)` µm.

### Floorplan console log

![OpenROAD console log after loading the floorplan DEF, with the VPWR net in the Inspector](https://raw.githubusercontent.com/hiteshtp09/ReLU-RTL-to-GDSII/main/physical_design/floorplanning/screenshots/floorplanning.png)

Loading the floorplan DEF (`results/floorplan/relu.def`) reports the following:

| Item | Value |
|---|---:|
| Technology layers / vias / library cells | 14 / 25 / 441 |
| Pins | 18 (8 inputs, 8 outputs, `VPWR`, `VGND`) |
| Components | 50 |
| Component terminals | 211 |
| Special nets (power/ground) | 2, with 174 connections |
| Signal nets | 23, with 36 connections |

The `VPWR` net has 87 instance terminals at this stage. The placement step later increases this number because the logic cells are connected to the same rails.

### Floorplan in detail

![OpenROAD zoomed floorplan showing PHY end-cap cells and power stripes](https://raw.githubusercontent.com/hiteshtp09/ReLU-RTL-to-GDSII/main/physical_design/floorplanning/screenshots/floorplanning_zoom.png)

Zoomed in, the `PHY_*` labels along the left and right edges are the physical end-cap cells at the ends of each cell row. The cyan horizontal power stripes cross the maroon vertical stripes, and the yellow outlines mark the shapes of the selected `VPWR` net.

### Area summary

![Terminal output showing die area, core area and placement utilization](https://raw.githubusercontent.com/hiteshtp09/ReLU-RTL-to-GDSII/main/physical_design/floorplanning/screenshots/floorplan.png)

| Metric | Reported value |
|---|---:|
| Die area | 41.26 × 51.98 µm |
| Core area | 29.90 × 29.92 µm |
| Placement utilization | 19% |

These values come from the captured run and will change if the configuration or flow changes. The measured 19% utilization is higher than the 10% `FP_CORE_UTIL` target because the target is only used to size the core, while the measured value also counts the physical-only cells.

---

## 9. Placement

Placement positions the standard cells, including the ReLU logic gates and the input/output buffers, inside the rows created during floorplanning.

### Placement overview

![OpenROAD placement view with the Timing Report panel open](https://raw.githubusercontent.com/hiteshtp09/ReLU-RTL-to-GDSII/main/physical_design/placement/screenshots/placement_overview.png)

Compared with the floorplan, the core now contains cells. The Timing Report panel is empty, which is expected for this design: with no clock port and no timing constraints, there are no clocked paths to report.

### Placement console log and VGND net

![OpenROAD placement view with the VGND net selected and the DEF load log](https://raw.githubusercontent.com/hiteshtp09/ReLU-RTL-to-GDSII/main/physical_design/placement/screenshots/placement.png)

Loading `results/placement/relu.def` reports **65 components**, **301 component terminals**, 2 special nets with 234 connections, and 38 signal nets with 66 connections. Compared with the floorplan (50 components, 23 nets), the extra components and nets are the ReLU gates and the I/O buffers. The `VGND` net is a `GROUND` special net with 117 instance terminals.

### Placement in detail

![OpenROAD zoomed placement showing gate names such as _07_, _09_ and _15_ over the power grid](https://raw.githubusercontent.com/hiteshtp09/ReLU-RTL-to-GDSII/main/physical_design/placement/screenshots/placement_zoom.png)

The yellow labels (`_07_`, `_09_`, `_11_`, `_13_`, `_15_`, `_17_`, and others) are the logic gates produced by synthesis. The `VPWR` net now has 117 instance terminals, up from 87 at floorplan, because the new cells connect to the power rails.

---

## 10. Routing

Routing connects the placed cells to each other and to the I/O pins using the metal layers.

### Routed design overview

![OpenROAD routed design with green signal wires running to the I/O pins](https://raw.githubusercontent.com/hiteshtp09/ReLU-RTL-to-GDSII/main/physical_design/routing/screenshots/routing_overview.png)

The green lines are the signal wires, running vertically to the top and bottom pins and horizontally to the left and right pins, with red wires on the lower routing layer. The console reports 2 special nets with **542 connections** (up from 234 at placement), reflecting the completed power connections, along with the same 38 signal nets.

### Routing in detail

![OpenROAD zoomed routing view showing wires, vias and cell labels](https://raw.githubusercontent.com/hiteshtp09/ReLU-RTL-to-GDSII/main/physical_design/routing/screenshots/routing_zoom.png)

At this zoom you can see the individual wire segments, the vias between layers, and the filler cells (`FILLER_0_*`) that complete the rows. The `VPWR` net now has 271 instance terminals, because filler and decap cells are connected to the power rails.

---

## 11. Final GDSII Layout (Magic and KLayout)

After routing, the design is streamed out as GDSII. The flow produces two GDS files in `results/gds/`: `relu.magic.gds` (written by Magic) and `relu.klayout.gds` (written by KLayout). The final layout is inspected in both tools.

### Magic

The status bar in Magic shows `Loaded: relu`, `Technology: sky130A` and **`DRC=0`**, meaning no design-rule violations were found in the final layout.

#### Full layout

![Magic view of the complete routed ReLU layout](https://raw.githubusercontent.com/hiteshtp09/ReLU-RTL-to-GDSII/main/results/gds/screenshots/final_gdsii.png)

This is the complete standard-cell block. The purple bands are the cell rows, the teal columns are the well and tap/decap regions, and the pink lines are the routed metal wires leading to the pin boxes outside the block.

#### Layout with pin and power labels

![Magic full layout with data_in, data_out, VPWR and VGND labels](https://raw.githubusercontent.com/hiteshtp09/ReLU-RTL-to-GDSII/main/results/gds/screenshots/final_gds_overview.png)

With labels enabled, the input pins (`data_in[0]` to `data_in[3]` are visible) and output pins (`data_out[1]`, `data_out[2]`, `data_out[5]`, `data_out[7]`) can be seen on the boundary. The large `VPWR` / `VGND` text marks the alternating power and ground rails.

#### Zoomed layout

![Magic zoomed view of the VPWR and VGND rails over the cell rows](https://raw.githubusercontent.com/hiteshtp09/ReLU-RTL-to-GDSII/main/results/gds/screenshots/final_gdsii_zoom.png)

Zoomed in, the alternating `VPWR` and `VGND` vertical stripes run across the whole block and supply every standard cell. The individual cells (`decap`, `FILLER`, `and2`, `clkbuf`, `input`) and the well regions are visible, along with the contacts and vias that connect the metal layers.

### KLayout

KLayout is a lightweight GDSII viewer and editor. Opening the streamed-out layout (`relu.klayout.gds`) in it gives a second, independent view of the same final design, which is a useful cross-check that the layout is intact outside the tool that produced it.

![KLayout view of the final ReLU GDSII layout](https://raw.githubusercontent.com/hiteshtp09/ReLU-RTL-to-GDSII/main/results/gds/screenshots/final_gds_klayout.png)

---

## 12. Tools and Technology

| Tool / Technology | Role |
|---|---|
| Verilog HDL | RTL description of the ReLU function |
| Icarus Verilog | RTL functional simulation |
| GTKWave | Waveform viewing |
| Yosys | Logic synthesis |
| OpenLane | Flow orchestration and design configuration |
| OpenROAD | Floorplanning, placement, routing and layout viewing |
| Magic | Final GDSII layout inspection and DRC |
| KLayout | Final GDSII viewing and cross-check |
| SKY130A | Target process technology |

Tool versions and exact commands depend on the local OpenLane installation.

---

## Author

**Hitesh T P**

GitHub: [hiteshtp09](https://github.com/hiteshtp09)
