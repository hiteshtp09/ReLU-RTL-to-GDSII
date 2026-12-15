# Routing

This stage uses **OpenROAD** to inspect the routed `relu` design and verify the generated routing database. Routing implements the physical interconnections between standard cells and design terminals using the available metal layers and vias. The completed routing data is written to the design's routed DEF file.

The screenshots are stored in:

`physical_design/routing/screenshots/`

Save this README as `physical_design/routing/README.md` so that the relative image paths resolve correctly.

## 1. Routing Overview

The full-layout view shows the routed `relu` design in OpenROAD. The colored shapes represent the physical layout and routing geometry across the core, while the surrounding green shapes show visible connections extending toward the design boundary. This overview is useful for checking the overall routing structure and the distribution of routing resources across the design.

![OpenROAD routing overview](screenshots/routing_overview.png)

The OpenROAD scripting panel confirms that the routing DEF was generated and read successfully. The displayed log reports:

| Reported item | Count |
|---|---:|
| Special nets | 2 |
| Special-net connections | 542 |
| Signal nets | 38 |
| Signal-net connections | 66 |

The log ends with:

`Finished DEF file: /work/results/routing/relu.def`

This confirms that OpenROAD completed writing the routed DEF database at the displayed run location.

## 2. Detailed Routing and VPWR Inspection

The zoomed view provides a closer look at the routing geometry within the core. It shows the horizontal power structures, intersecting routing shapes, and nearby cell and filler-instance labels. This detailed view helps inspect how the power distribution structures occupy the layout alongside the other physical-design geometry.

![Zoomed routing view and VPWR inspection](screenshots/routing_zoom.png)

The Inspector identifies the selected `VPWR` net with the following properties:

| Inspector property | Reported value |
|---|---|
| Net name | `VPWR` |
| Block | `relu` |
| Signal type | `POWER` |
| Source type | `NONE` |
| Wire type | `ROUTED` |
| Special | `True` |
| Dont Touch | `False` |
| ITerms | **271 items** |
| BTerms | **1 item** |
| Bounding box | `(5.28, 10.64), (35.66, 41.04)` |

`VPWR` is identified as a special power net, and its wire type is reported as `ROUTED`. The Inspector lists 271 instance terminals (ITerms) and one block terminal (BTerm) associated with this net. The bounding-box coordinates indicate the reported extent of the selected VPWR geometry in the layout coordinate system.

## 3. Routing in Brief

Routing is the physical-design stage that creates metal connections between the pins of placed cells and the design's ports. It follows placement and uses the technology's routing layers, design rules, and available routing resources.

The routing process broadly involves:

1. **Connection planning:** Determine physical paths for the nets that must connect cell pins and design terminals.
2. **Signal routing:** Create interconnect paths for functional signal nets using the available routing layers and vias.
3. **Power routing:** Implement the power-distribution network using special power nets such as `VPWR`.
4. **Database generation:** Store the resulting physical connectivity and geometry in the routed DEF database.

The supplied OpenROAD captures show the routed layout, the VPWR special-net properties, and the routing-stage completion log. They provide visual and database-level evidence of the routing result.

## 4. Tools and File Formats

- **OpenROAD** – routed-layout visualization, net inspection, and physical-design database handling.
- **DEF (Design Exchange Format)** – stores the physical design information, including components, pins, nets, and routing geometry.
- **LEF (Library Exchange Format)** – supplies technology and cell physical abstracts used by the physical-design flow.

## 5. Screenshot Files

| Screenshot | Description |
|---|---|
| `screenshots/routing_overview.png` | Full-layout view of the routed design and routing-stage completion log. |
| `screenshots/routing_zoom.png` | Zoomed routing geometry with the `VPWR` net selected in the Inspector. |

**Note:** The screenshots show the routing overview and a detailed inspection of `VPWR`. No separate routing congestion map, DRC report, antenna report, or timing report was supplied, so this README does not claim results for those checks.
