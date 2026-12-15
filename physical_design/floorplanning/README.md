# Floor Planning and Placement

This stage uses **OpenROAD** to generate the floorplan for the `relu` design and inspect its physical layout, placement parameters, and power distribution.

## 1. Floorplanning Configuration

The `config.tcl` file specifies the design name and RTL source. Since `relu` is a clockless combinational design, the clock port is left empty and clock-tree synthesis is disabled. The floorplanning parameters are configured as follows:

| Parameter | Value |
|---|---:|
| `FP_CORE_UTIL` | 10% |
| `PL_TARGET_DENSITY` | 0.60 |

![Floorplanning configuration](screenshots/floorplanning_config.webp)

The core utilization setting is used during floorplan initialization, while the target density is supplied to the placement stage. These parameters guide the floorplanning and placement process.

## 2. Generated Floorplan and Area Results

The OpenROAD layout shows the generated floorplan for the `relu` design. The die boundary represents the overall layout footprint, while the core is the inner region allocated for standard-cell placement. I/O pins are arranged around the design boundary.

![Floorplan overview](screenshots/floorplan_overview.webp)

### Floorplanning Results

<table>
<tr><th align="left">Metric</th><th align="left">Result</th></tr>
<tr><td>Die dimensions</td><td><strong>41.26 × 51.98 µm</strong></td></tr>
<tr><td>Die area</td><td><strong>2,145.89 µm²</strong></td></tr>
<tr><td>Core dimensions</td><td><strong>29.90 × 29.92 µm</strong></td></tr>
<tr><td>Core area</td><td><strong>894.61 µm²</strong></td></tr>
<tr><td>Detailed-placement utilization</td><td><strong>19%</strong></td></tr>
</table>

**Area analysis:** The die area of **2,145.89 µm²** represents the complete physical footprint of the design. Within this boundary, the core occupies **894.61 µm²**, providing the region for standard-cell placement and implementation. The remaining die area accommodates the space outside the core, including peripheral physical-design requirements.

The core occupies approximately **41.7% of the total die area**. The detailed-placement utilization of **19%** indicates that the placed standard cells use a relatively small portion of the available core area, leaving room for routing and placement flexibility.

## 3. Power Distribution – VPWR Net

The `VPWR` net is selected in OpenROAD to inspect the power distribution routing. The Inspector identifies it as a **POWER** net with **ROUTED** wire type and marks it as a special net.

![VPWR power routing](screenshots/vpwr_routing_detail.webp)

The highlighted horizontal shapes show the routed power structure across the design. The Inspector reports **87 ITerms** and **1 BTerm**, indicating the terminals associated with the selected power net.

## 4. Zoomed View of Power Routing

The zoomed layout provides a closer view of the power distribution structure, making the horizontal power rails, intersecting vertical routing shapes, and nearby pin labels easier to inspect.

![Zoomed VPWR power routing](screenshots/vpwr_routing_zoom.webp)

This view provides additional detail on the physical arrangement and connectivity of the power-routing structures across the core.

## 5. Floorplan Generation Log

OpenROAD successfully reads the merged LEF and the `relu` DEF. The log reports:

| Reported item | Count |
|---|---:|
| Pins | 18 |
| Components | 50 |
| Component terminals | 211 |
| Special nets | 2 |
| Special-net connections | 174 |
| Signal nets | 23 |
| Signal-net connections | 36 |

These messages indicate that the floorplan database was populated with the design components, pins, nets, and connectivity information.

## 6. Tools Used

- **OpenROAD** – floorplan generation, physical layout inspection, and power-net visualization.
- **LEF/DEF** – technology and design data used by the physical-design flow.
