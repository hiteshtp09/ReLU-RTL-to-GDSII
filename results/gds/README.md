# ReLU Accelerator — Final GDSII Layout

This folder holds the final **GDSII** layout of the 8-bit signed ReLU accelerator (`relu`), the end product of the RTL-to-GDSII flow on the **SKY130A** process. The layout was inspected in two independent tools, **Magic** and **KLayout**, and the screenshots below walk through it from the full block down to the individual cells.

---

## 1. What Is GDSII?

GDSII (also written GDS) is the standard file format for exchanging the physical layout of an integrated circuit. It describes the chip as a stack of geometric shapes (polygons) on named layers: wells, diffusion, polysilicon, contacts, and the metal wiring layers. This is the information a foundry needs to manufacture the design, which is why GDSII is called the "tape-out" format.

Everything before this step (RTL, synthesis, floorplanning, placement, routing) exists to produce this file. The design in this folder is a tiny combinational block, but its GDSII has the same structure as one for a much larger chip: standard cells in rows, power rails, routed signal wires and I/O pins.

### Design recap

| Parameter | Value |
|---|---|
| Design | 8-bit signed ReLU, `y = max(0, x)` |
| Top-level module | `relu` |
| Type | Clockless combinational logic |
| Technology | SKY130A |
| Pins | 18 (8 inputs, 8 outputs, `VPWR`, `VGND`) |
| Die area | 41.26 × 51.98 µm |
| Core area | 29.90 × 29.92 µm |

The logic itself is seven AND-with-inverted-input gates (`data_in[i] & ~data_in[7]` for bits 0 to 6) and a constant zero on `data_out[7]`. Everything else in the layout is supporting structure: power rails, tap cells, decap cells, fillers, and I/O buffers.

---

## 2. Files in This Folder

| File | Description |
|---|---|
| `relu.gds` | Final GDSII layout of the design |
| `relu.magic.gds` | GDSII written by Magic |
| `relu.klayout.gds` | GDSII written by KLayout |
| `relu.lef` | Abstract layout view of the block (pin locations and size) used when the block is instantiated in a larger design |
| `relu.sdc` | Timing constraints used by the flow |
| `screenshots/` | Layout screenshots from Magic and KLayout, shown below |

The two GDS files come from two different tools, so comparing them in separate viewers is a useful consistency check.

---

## 3. Magic Layout Views

Magic is a layout editor with a built-in design-rule checker. In every Magic screenshot below, the title bar shows `layout1`, the status bar reads **`Loaded: relu  Editing: relu  Technology: sky130A`**, and the DRC indicator reads **`DRC=0`**.

> **`DRC=0` means Magic found zero design-rule violations.** The shapes in the layout satisfy the foundry's spacing, width and enclosure rules for SKY130A, which is the key sign-off check for a finished layout.

The panel on the right edge of every Magic screenshot is the **layer list** (`nwell`, `pwell`, `ndiffusion`, `pdiffusion`, `polysilicon`, `ndcontact`, `pdcontact`, and so on). Each layer can be switched on or off, which is how the different parts of the layout can be isolated.

### 3.1 Full layout

![Magic view of the complete routed ReLU layout](https://raw.githubusercontent.com/hiteshtp09/ReLU-RTL-to-GDSII/main/results/gds/screenshots/final_gdsii.png)

This is the complete block as one picture. Reading it from the inside out:

- **Rows of standard cells.** The horizontal purple bands are the standard-cell rows created during floorplanning. Cells are placed side by side along these rows, and each row sits between a power rail and a ground rail.
- **Vertical teal columns.** These are the regions where tap cells and decoupling-capacitor (decap) cells sit. They tie the wells to the supply and help stabilize the power rails.
- **Cell name labels.** Small text over the rows identifies the cells: `PHY_*` (physical end-cap cells at the ends of each row), `FILLER_*` (filler cells that close gaps so the rails and wells are continuous), `decap_*`, and `input*` / `output*` (the I/O buffer cells).
- **Pink vertical lines and grey boxes outside the block.** The pink lines are routed metal wires that run from the cells to the I/O pins, and the grey boxes at the edges are the pin shapes where signals enter and leave the block.

### 3.2 Layout with pin and power labels

![Magic full layout with data_in, data_out, VPWR and VGND labels](https://raw.githubusercontent.com/hiteshtp09/ReLU-RTL-to-GDSII/main/results/gds/screenshots/final_gds_overview.png)

With text labels switched on, the connections to the outside world are named:

- **Inputs** are visible as `data_in[1]`, `data_in[2]`, `data_in[0]` and `data_in[3]` around the block.
- **Outputs** are visible as `data_out[5]`, `data_out[2]`, `data_out[1]` and `data_out[7]`.
- **Power and ground** are labeled `VPWR` and `VGND`. The large text marks the alternating horizontal rails and the vertical power stripes that form the power grid over the cells.

Not every pin label is in view at this zoom level, but the 18 pins (8 inputs, 8 outputs, `VPWR`, `VGND`) are all present in the layout.

### 3.3 Zoomed layout

![Magic zoomed view of the VPWR and VGND rails over the cell rows](https://raw.githubusercontent.com/hiteshtp09/ReLU-RTL-to-GDSII/main/results/gds/screenshots/final_gdsii_zoom.png)

Zoomed in, the building blocks of the layout are visible:

- **Power stripes.** The big `VPWR` and `VGND` labels sit on the vertical stripes that alternate across the block, so every cell row is close to both supplies.
- **Individual standard cells.** Cell names are readable, for example `sky130_fd_sc_hd__and2b_1` (an AND gate with one inverted input, which matches the `AND-NOT` structure of ReLU), `sky130_fd_sc_hd__clkbuf_1`, `sky130_fd_sc_hd__decap_4` and `decap_12`, and `fill_2`. Instance names such as `_09_`, `_10_`, `_17_` and `_18_` are the logic gates generated by synthesis.
- **Contacts and vias.** The small square blocks with a hatched pattern are contacts and vias, which connect the diffusion and polysilicon layers to metal and connect one metal layer to the next.
- **Routing.** The pink and lavender bars are metal wires connecting cell pins to each other.

---

## 4. KLayout View

KLayout is a fast, widely used viewer and editor for GDSII files. The same layout was opened in it from `relu.klayout.gds`.

![KLayout view of the final ReLU GDSII layout](https://raw.githubusercontent.com/hiteshtp09/ReLU-RTL-to-GDSII/main/results/gds/screenshots/final_gds_klayout.png)

KLayout adds a second, independent check on the result:

- **Different tool, same layout.** Magic generated and checked the layout, while KLayout reads the GDSII file on its own. Seeing the same structure in both confirms that the exported file is intact and not tied to the tool that produced it.
- **Layer panel.** KLayout lists every GDS layer and datatype (wells, diffusion, poly, contacts, metals), and layers can be shown or hidden individually, which is useful for inspecting routing on a single metal layer.
- **Hierarchy.** KLayout shows the cell hierarchy, with the `relu` top cell containing the placed standard-cell instances.

---

## 5. Summary

- The final layout of the `relu` design is a complete, routed standard-cell block on SKY130A.
- Magic reports **`DRC=0`**, so the layout has no design-rule violations.
- The layout contains the 18 expected pins: `data_in[7:0]`, `data_out[7:0]`, `VPWR` and `VGND`.
- The same layout was viewed in KLayout from a separately exported GDS file as a cross-check.

---
