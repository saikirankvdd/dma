# Provartec PR200 32-bit AXI DMA Controller: FPGA Implementation & ASIC Physical Design

[![Process: SkyWater 130nm](https://img.shields.io/badge/ASIC-SkyWater_130nm_(112.36_MHz)-purple.svg)](#-silicon-tapeout--timing-signoff-summary)
[![FPGA: ZedBoard Zynq-7000](https://img.shields.io/badge/FPGA-ZedBoard_Zynq--7000_(100_MHz)-brightgreen.svg)](#-fpga-implementation-point-of-view-vivado--vitis--zedboard)
[![Interactive Showcase](https://img.shields.io/badge/Web_Showcase-index.html-00e5ff.svg)](index.html)
[![Zero Violations](https://img.shields.io/badge/DRC%20%2F%20LVS-Zero_Violations_(Clean)-success.svg)](#-silicon-tapeout--timing-signoff-summary)
[![License: LGPL v2.1](https://img.shields.io/badge/License-GNU_LGPL_v2.1-orange.svg)](#-authors--acknowledgments)

A complete **dual-track hardware engineering repository** for the **Provartec PR200 32-bit Dual-Core AMBA AXI3 DMA Controller (`dma_axi32`)**, taking the exact same RTL through two complete real-world flows:

1. **FPGA Implementation Point of View ([`DMA for FPGA/`](DMA%20for%20FPGA/README.md)):** Verified in **AMD Vivado 2025.2 XSim**, integrated onto the **Digilent/Avnet ZedBoard (`xc7z020clg484-1` Zynq-7000 SoC)** at **100 MHz (`+1.131 ns` WNS)** with bare-metal **ARM Cortex-A9 firmware (`dma_test_app.elf`)** built in **Vitis Unified IDE 2025.2**, featuring live **USB-UART Serial Monitor telemetry + latched `LD0`–`LD7` board LEDs**.
2. **ASIC Physical Design Point of View (`dma_axi/` + `pd/`):** Hardened on the open-source **SkyWater 130nm CMOS process (`sky130_fd_sc_hd`)** using **Icarus Verilog $\to$ Yosys $\to$ OpenROAD v2.0 $\to$ OpenSTA $\to$ KLayout v0.28**, achieving **112.36 MHz Fmax**, **0 DRC/LVS violations**, and a **16 MB tapeout-ready GDSII**.

> ### 🌐 Interactive Project Showcase & Expected Output Simulator
> - **[`index.html`](index.html)** — Stylish electronics-themed dual-domain page explaining **what the DMA project is, why we built it**, interactive 32-byte burst trace, **FPGA POV vs. Physical Design POV**, all README checkpoints, and the full toolchain comparison. *(Enable **GitHub Pages** on `main` → `https://saikirankvdd.github.io/dma/` or open `index.html` locally in any browser.)*
> - **[`DMA for FPGA/expected_output.html`](DMA%20for%20FPGA/expected_output.html)** — Interactive **Simulate Vitis Run / Next Step / Reset** visualizer showing expected ZedBoard `LD0`–`LD7` LEDs and `115200` baud Serial Monitor output.
> - **[`DMA for FPGA/README.md`](DMA%20for%20FPGA/README.md)** — Complete Vivado → Bitstream → `.xsa` → Vitis → ZedBoard guide with all standalone RTL, `.xdc`, `.c`, `.xsa`, reports, and screenshots.

---

## 🔄 Two Points of View: FPGA Implementation vs. ASIC Physical Design

| Engineering Dimension | FPGA Implementation POV ([`DMA for FPGA/`](DMA%20for%20FPGA/README.md)) | ASIC Physical Design POV (`pd/` + `synth/`) |
| :--- | :--- | :--- |
| **Target Silicon / Board** | **ZedBoard Zynq-7000 (`xc7z020clg484-1`)** + Kintex-7 PL baseline | **SkyWater 130nm CMOS (`sky130_fd_sc_hd`)** custom die |
| **EDA Toolchain** | **AMD Vivado 2025.2**, **XSim**, **Vitis Unified IDE 2025.2** | **Icarus Verilog**, **GTKWave**, **Yosys**, **OpenROAD v2.0**, **OpenSTA**, **KLayout v0.28** |
| **Clock & Timing Signoff** | **`100.00 MHz`** (`WNS = +1.131 ns`, `WHS = +0.014 ns`, `0` failing) | **`50.00 MHz` target** (`WNS = +11.10 ns`, `WHS = +0.20 ns`, **`Fmax = 112.36 MHz`**) |
| **Scale & Resources** | `7,660` Slice LUTs (`14.40%`), `7,806` FFs (`7.34%`), `2` RAMB36E1, `1` PS7 | `9,315` std cells (`1,240` DFFs), `462.92 × 462.92 µm` die, `377` pins, `77,456` vias |
| **Memory & Host Control** | **ARM Cortex-A9 PS** + `AXI SmartConnect` + `APB Bridge` + `8 KB BRAM` + `GPIO` | Standalone **`dma_axi32`** hard macro (`met1`–`met5` BEOL + `14,144` fillers) |
| **Verification & Output** | XSim `TEST PASSED` (`20.7 µs`) + **115200 UART Terminal** + **ZedBoard `LD0`–`LD7`** | Self-checking bursts + 100+ stall stress + **0 DRC/LVS** |
| **Final Deliverables** | `.bit` (`4.04 MB`), `.xsa`, `dma_test_app.elf` (`54,029 B`), [`expected_output.html`](DMA%20for%20FPGA/expected_output.html) | `dma_axi32_routed.def` (`11 MB`) & **`dma_axi32_routed.gds` (`16 MB`)** |

---

## 📚 Reference Specifications & Standards

This project adheres directly to two foundational hardware and methodology standards:

1. **[Provartec PR200 Technical Reference Manual (TRM Rev 1.6)](docs/reference/PR200_trm_rev1.6.pdf)**  
   Official hardware specification, register programming map, AMBA AXI3/APB3 bus protocol definitions, and scatter-gather descriptor structures authored by **Eyal Hochberg** (Provartec Ltd. / OpenCores).
2. **ASIC Physical Design Flow Reference Methodology (Chapters 1–17)**  
   Complete industry-standard physical design lifecycle documented in [`docs/PR200_SOC_DMA_Architecture_and_Flow.md`](docs/PR200_SOC_DMA_Architecture_and_Flow.md) and [`docs/PR200_DMA_Physical_Design_Final_Report.md`](docs/PR200_DMA_Physical_Design_Final_Report.md), covering:
   * *Stage 1: Design Inputs & Constraints (SDC, Liberty, LEF, Gate Netlist)*
   * *Stage 2: Floorplanning & Perimeter Pin Assignment*
   * *Stage 3: Power Distribution Network (PDN / Power Mesh)*
   * *Stage 4: Standard Cell Placement & Welltap Continuous Arrays*
   * *Stage 5: Clock Tree Synthesis (CTS / 7-Level Balanced H-Tree)*
   * *Stage 6: Multi-Layer Detailed Routing (5 Metal Interconnect Stack)*
   * *Stage 7: Parasitic Extraction & Static Timing Analysis (STA Signoff)*
   * *Stage 8: Physical Verification (DRC, LVS, Antenna, Filler Insertion)*
   * *Stage 9: Silicon Deliverables (DEF Stream & Tapeout GDSII)*

---

## 🏛️ System Architecture: Provartec PR200 AXI DMA

In modern System-on-Chip (SoC) architectures, a central CPU (e.g., ARM Cortex or RISC-V) cannot afford to spend clock cycles copying bulk data between DDR memory, on-chip SRAM, and high-speed peripherals. The **PR200 DMA Controller** acts as an autonomous bus master that offloads high-throughput data movement over high-speed buses.

```
       +-----------------------------------------------------------+
       |                        System-on-Chip (SoC)               |
       |                                                           |
       |  +-----------+     +------------+      +---------------+  |
       |  | CPU Core  |     | On-Chip    |      |  DDR Memory   |  |
       |  | (ARM/RV)  |     | SRAM       |      |  Controller   |  |
       |  +-----+-----+     +-----+------+      +-------+-------+  |
       |        |                 |                     |          |
       |  ======v=================v=====================v========  |
       |              AMBA AXI3 High-Performance Bus Fabric        |
       |  ======^=======================================^========  |
       |        |                                       |          |
       |  +-----+-----+                           +-----+-----+    |
       |  | DMA Master| (PR200 dma_axi32 IP)      | Peripherals |  |
       |  | (Bus Mstr)|                           | (PCIe/Net)  |  |
       |  +-----+-----+                           +-----------+-+  |
       |        |                                       |          |
       |  ======v=======================================v========  |
       |              AMBA APB3 Low-Power Control Register Bus     |
       +-----------------------------------------------------------+
```

### Key Hardware Engine Features (PR200 TRM):
* **Dual Independent Execution Cores (`core0` and `core1`):** Simultaneous bi-directional memory-to-memory, peripheral-to-memory, and memory-to-peripheral transfers.
* **AMBA AXI3 Bus Master Interface:** 32-bit address/data channels supporting burst lengths from 1 to 16 beats (`INCR`, `WRAP`, and `FIXED` burst types).
* **AMBA APB3 Slave Interface:** Dedicated programming port for channel configuration, base addresses, transfer lengths, and interrupt masking.
* **Scatter-Gather Descriptor Engine:** Hardware-driven linked-list traversal; transfers chain automatically without software CPU intervention.
* **Asynchronous FIFO & Rate Matching:** Decouples read and write clock domains and absorbs peripheral bus latency.
* **Perimeter I/O Boundary:** 377 total pins routed on Metal 2 (vertical) and Metal 3 (horizontal) across all 4 die edges.

---

## 📊 Silicon Tapeout & Timing Signoff Summary

Every metric reported below is extracted directly from production OpenSTA signoff reports, OpenROAD execution logs, and KLayout DRC checks:

| Metric | Target Specification | Achieved Signoff Result | Status |
| :--- | :--- | :--- | :---: |
| **Foundry & Process Node** | SkyWater 130nm CMOS | **SkyWater 130A (`sky130_fd_sc_hd`)** | **MET ✅** |
| **Logic Cell Count** | Commercial High-Density | **9,315 Standard Cells** (1,240 DFFs) | **MET ✅** |
| **Die Dimensions (Footprint)** | Aspect Ratio 1.0 | **462.92 µm × 462.92 µm** (Die: 0.214 mm²) | **MET ✅** |
| **Core Area & Utilization** | High-Density Density Rule | **422.28 µm × 418.88 µm** (Core: 46.3% density) | **MET ✅** |
| **I/O Pin Count** | AMBA AXI3 + APB3 Boundary | **377 Perimeter Pins** (Metal 2 & Metal 3) | **MET ✅** |
| **Clock Tree Sinks** | Single Master Clock Domain | **1,625 Clock Sinks** (7-Level Balanced H-Tree) | **MET ✅** |
| **Clock Setup Skew** | Balanced Insertion Delay | **0.31 ns** setup skew across all sinks | **MET ✅** |
| **Clock Hold Skew** | Balanced Insertion Delay | **-0.38 ns** hold skew | **MET ✅** |
| **Target Clock Frequency** | Target Period T = 20.00 ns | **50.00 MHz Signoff Frequency** | **MET ✅** |
| **Worst Setup Slack (WNS)** | $\ge$ 0.00 ns at 50 MHz | **+11.10 ns** (Total Negative Slack = 0.00 ns) | **MET ✅** |
| **Worst Hold Slack (WNS)** | $\ge$ 0.00 ns at 50 MHz | **+0.20 ns** (Total Negative Slack = 0.00 ns) | **MET ✅** |
| **Max Operating Frequency** | Fmax = 1 / (T - WNS) | **112.36 MHz Maximum Achievable Fmax** | **MET ✅** |
| **Interconnect Metal Stack** | 5 Metal Layers (`met1`–`met5`) | **77,456 Vias**, **339,690 µm (34.0 cm)** Wirelength | **MET ✅** |
| **Physical Verification (DRC/LVS)**| 100% N-Well / Tap Continuity | **0 DRC Violations**, **14,144 Filler Cells** | **MET ✅** |
| **Tapeout Deliverables** | OpenROAD / KLayout | **Production DEF (11 MB)** & **GDSII (16 MB)** | **MET ✅** |

---

## 🛠️ Toolchain Prerequisites & Environment Setup

This flow runs natively on Linux (Ubuntu 20.04/22.04/Debian).

### 1. Install System EDA Packages
```bash
sudo apt-get update
sudo apt-get install -y iverilog gtkwave yosys build-essential python3-pip
```

### 2. Install OpenROAD v2.0 & KLayout v0.28+
Ensure `openroad` and `klayout` are accessible in your path. If installed to `~/.local`, configure your library paths:
```bash
export LD_LIBRARY_PATH="$HOME/.local/openroad/usr/lib:$HOME/.local/usr/lib/klayout:$HOME/.local/usr/lib/x86_64-linux-gnu:${LD_LIBRARY_PATH}"
export PATH="$HOME/.local/bin:${PATH}"
```

### 3. Install SkyWater 130nm Open-Source PDK via Volare
```bash
pip3 install volare
volare enable --pdk sky130 0fe599b2afb6708d281543108caf8310912f54af
```
*PDK Target Location:* `$HOME/.volare/sky130A`

---

## ⚡ 1-Minute Quick Start: Reproduce the Flow

Clone the repository and run any stage of the flow with single commands:

```bash
# 1. Clone the repository
git clone https://github.com/<your-username>/dma.git
cd dma

# 2. Run RTL Functional Simulation & Dump Waveforms
./scripts/run_sim_pr200.sh

# 3. Run Logic Synthesis (Yosys)
./scripts/run_synth_pr200.sh

# 4. Run Complete Physical Design Flow (Floorplan -> Placement -> CTS -> Route -> GDSII)
./scripts/run_pd_pr200.sh

# 5. Open Final GDSII Layout in KLayout
./scripts/view_gds_klayout.sh
```

---

## 🔬 RTL Verification & GTKWave Waveform Analysis

The PR200 controller was verified using cycle-accurate self-checking Verilog testbenches exercising multi-word burst transactions, backpressure stalls, and multi-channel interleaved transfers.

### 1. Functional Burst Verification (`tb_dma_axi32`)
Inspect baseline 8-word (32-byte) AXI burst read and write handshakes:
```bash
gtkwave sim/waveforms/dma_axi32.vcd &
```
![Baseline AXI Waveform](docs/images/gtkwave_baseline_waveform.png)

* **Key Observed Signals:**
  * **AXI Write Channels:** `AWVALID` asserts with target address `0x00000220`, acknowledged by `AWREADY`. `WVALID` bursts 8 consecutive 32-bit beats (`CAFE0007`), ending with `WLAST = 1` and write response `BVALID = 1`.
  * **AXI Read Channels:** `ARVALID` asserts for base address `0x00000120`, receiving streamed data beats until `RLAST = 1`.
  * **APB3 Programming:** Register configuration sequence asserting `psel` and `penable` for control register `0x0010`.

---

### 2. Multi-Tasking & Ultra-Stress Regression (`tb_dma_axi32_ultra_stress`)
Full stress regression exercising random backpressure stalls, unaligned transfers, and FIFO threshold triggers:
```bash
gtkwave sim/waveforms/dma_axi32_ultra_stress.vcd &
```
![Ultra Stress Waveform](docs/images/gtkwave_ultra_stress_waveform.png)

* **Robustness Proven:** Zero data corruption observed under 100+ random stall cycles (`inject_random_stalls`), proving descriptor engine stability and FIFO full/empty pointer consistency.

---

## 📐 OpenROAD Placed & Routed Layout Inspection

OpenROAD executes the physical design flow multi-threaded with native timing analysis:

```bash
# Launch interactive OpenROAD GUI with routed DEF and cell LEFs loaded
./scripts/view_openroad_gui.sh
```
![OpenROAD Routed GUI Layout](docs/images/openroad_routed_gui.png)

* **Visual Highlights in OpenROAD GUI:**
  * **Core Matrix:** 9,315 standard cells placed with optimal whitespace distribution for congestion relief.
  * **Power Mesh Grid:** Horizontal Metal 4 straps (cyan) strapped across vertical Metal 5 trunks.
  * **377 Perimeter Pins:** Uniformly assigned along the top, bottom, left, and right perimeter edges matching SoC padring constraints.

---

## 🔬 Silicon Physical Layer Gallery: The Complete Stack

In semiconductor manufacturing, an integrated circuit is built layer-by-layer on a raw silicon wafer. Below is the complete decomposition of the **PR200 AXI DMA** layout in KLayout, split between **Front-End of Line (FEOL - Silicon Devices)**, **Vertical Interconnects (Contacts & Vias)**, and **Back-End of Line (BEOL - 5-Metal Routing Stack)**.

Inspect any layer live with:
```bash
./scripts/view_layer.sh <layer_name>
```

---

### Part 1: Front-End of Line (FEOL) — Silicon & Transistors

#### 1. Wells (`wells`): Substrate Isolation
```bash
./scripts/view_layer.sh wells
```
![Wells Layer](docs/images/wells_nwell_pwell.png)
* **Physics & Function:** Shows N-well (`64/20`) and Deep N-well (`64/18`) tubs embedded in the P-substrate. N-wells create isolated regions where PMOS pull-up transistors can be fabricated without shorting to the surrounding NMOS substrate.

#### 2. Diffusion & Taps (`diff`): Active Source/Drain Regions
```bash
./scripts/view_layer.sh diff
```
![Diffusion and Taps](docs/images/diff_active_taps.png)
* **Physics & Function:** Green regions represent active diffusion (`65/20`) doped with donor/acceptor impurities forming NMOS/PMOS source/drain terminals. Yellow regions represent substrate/well taps (`65/44`) that connect power rails to the bulk silicon to eliminate CMOS latch-up.

#### 3. Polysilicon (`poly`): Transistor Gates
```bash
./scripts/view_layer.sh poly
```
![Polysilicon Gates](docs/images/poly_gates.png)
* **Physics & Function:** Red lines represent patterned polysilicon (`66/20`). Wherever a red poly stripe crosses an active diffusion region, a self-aligned **MOSFET transistor gate channel** is formed.

#### 4. Combined Silicon FEOL Stack (`feol`)
```bash
./scripts/view_layer.sh feol
```
![Combined FEOL Stack](docs/images/feol_silicon_combined.png)
* **Overview:** Combines all Wells + Diffusion + Welltaps + Polysilicon Gates in a single view, showing the complete active transistor landscape before metal routing.

---

### Part 2: Vertical Interconnects — Contacts & Vias

#### 5. Contacts & Local Interconnect (`contacts`): Silicon-to-Metal Interface
```bash
./scripts/view_layer.sh contacts
```
![Contacts and Local Interconnect](docs/images/contacts_licon_mcon.png)
* **Physics & Function:** Shows `licon` (`66/44`) tungsten plugs contacting silicon source/drain terminals, `li1` (`67/20`) titanium local interconnect lines, and `mcon` (`67/44`) plugs elevating connections to Metal 1.

#### 6. Inter-Metal Vias (`vias`): Inter-Layer Elevators
```bash
./scripts/view_layer.sh vias
```
![All Vias](docs/images/vias_all.png)
* **Physics & Function:** Shows all 77,456 interlayer vertical vias: `via1` (M1 $\to$ M2, cyan), `via2` (M2 $\to$ M3, yellow), `via3` (M3 $\to$ M4, magenta), and `via4` (M4 $\to$ M5, white). Vias allow orthogonal routing without planar shorts.

---

### Part 3: Back-End of Line (BEOL) — 5-Metal Routing Stack

SkyWater 130nm utilizes an alternating orthogonal routing grid:

#### 7. Metal 1 (`met1`): Standard Cell Power Rails & Local Nets
```bash
./scripts/view_layer.sh met1
```
![Metal 1](docs/images/met1_logic_rails.png)
* **Role:** Horizontal routing layer containing standard cell $V_{DD}$ and $V_{SS}$ abutted power rails and local intra-cell signal wires.

#### 8. Metal 2 (`met2`): Vertical Signal Interconnects & I/O Pins
```bash
./scripts/view_layer.sh met2
```
![Metal 2](docs/images/met2_vertical_routing.png)
* **Role:** Primary vertical signal routing layer connecting cell pins across horizontal standard cell rows. Also hosts the vertical perimeter I/O pins.

#### 9. Metal 3 (`met3`): Horizontal Long-Distance Bus Routing
```bash
./scripts/view_layer.sh met3
```
![Metal 3](docs/images/met3_horizontal_routing.png)
* **Role:** Horizontal interconnect carrying long-distance 32-bit AXI address/data bus signals and horizontal perimeter I/O pins.

#### 10. Metal 4 (`met4`): Upper Horizontal Power Straps
```bash
./scripts/view_layer.sh met4
```
![Metal 4](docs/images/met4_power_straps.png)
* **Role:** Thick intermediate horizontal metal layer dedicated to low-resistance power distribution straps that prevent IR drop across the chip core.

#### 11. Metal 5 (`met5`): Top Thick Vertical Power Distribution Grid
```bash
./scripts/view_layer.sh met5
```
![Metal 5](docs/images/met5_power_grid.png)
* **Role:** Topmost and thickest metal layer forming the primary vertical power delivery network mesh, feeding power from external pads down into the standard cell array.

---

### Part 4: Combined Silicon Views & Final Production GDSII

#### 12. All 5 Metal Layers Combined (`all`)
```bash
./scripts/view_layer.sh all
```
![All 5 Metals Combined](docs/images/metals_all_combined.png)
* **Overview:** Displays the complete orthogonal interconnect grid (M1 Blue, M2 Red, M3 Green, M4 Purple, M5 Orange).

#### 13. Complete Routing & Interconnect Stack (`routing`)
```bash
./scripts/view_layer.sh routing
```
![Complete Routing Stack](docs/images/beol_routing_stack_combined.png)
* **Overview:** Shows all 5 metal layers, all inter-metal vias, and contact plugs together in one unified routing view.

#### 14. Full Production Chip GDSII (Master PDK View)
```bash
./scripts/view_gds_klayout.sh
# or
./scripts/view_layer.sh full
```
![Full Production Chip GDSII](docs/images/full_chip_gds_pdk.png)
* **Overview:** The tapeout-ready master GDSII stream (`dma_axi32_routed.gds`, 16 MB) rendered with all SkyWater 130A PDK technology layer properties (wells, implants, diffusion, poly, contacts, metals, vias, seal rings, and boundary).

---

## 🕹️ Master Execution Guide: The 18 Verification & Layout Commands

Below is the complete, numbered index of the **18 commands** corresponding to every verification waveform, OpenROAD layout view, and KLayout silicon layer:

### Part 1: OpenROAD Layout (1 Command)
| # | What It Shows | Command |
| :---: | :--- | :--- |
| **1** | **OpenROAD Routed GUI Layout** (Placed standard cells, nets, and 377 perimeter pins) | `./scripts/view_openroad_gui.sh` |

### Part 2: GTKWave Simulation Waveforms (3 Commands)
| # | What It Shows | Command |
| :---: | :--- | :--- |
| **2** | **Baseline AXI Burst Handshake Waveforms** (8-word write/read bursts, APB3 configuration) | `gtkwave sim/waveforms/dma_axi32.vcd &` |
| **3** | **Random Stall Stress Regression Waveforms** (Backpressure injection, FIFO flags) | `gtkwave sim/waveforms/dma_axi32_stress.vcd &` |
| **4** | **Multi-Tasking Ultra-Stress Waveforms** (Continuous stress across interleaved channels) | `gtkwave sim/waveforms/dma_axi32_ultra_stress.vcd &` |

### Part 3: KLayout — Front-End Silicon Layers / FEOL (4 Commands)
| # | What It Shows | Script Command | Direct Command |
| :---: | :--- | :--- | :--- |
| **5** | **Wells Only** (N-well, P-well, Deep N-well) | `./scripts/view_layer.sh wells` | `klayout -l scripts/layers/wells.lyp pd/routing/dma_axi32_routed.gds 2>/dev/null &` |
| **6** | **Diffusion & Substrate Taps** (Active source/drain regions & welltaps) | `./scripts/view_layer.sh diff` | `klayout -l scripts/layers/diff.lyp pd/routing/dma_axi32_routed.gds 2>/dev/null &` |
| **7** | **Polysilicon Gates Only** (Transistor gate lines across the chip) | `./scripts/view_layer.sh poly` | `klayout -l scripts/layers/poly.lyp pd/routing/dma_axi32_routed.gds 2>/dev/null &` |
| **8** | **Combined Silicon Device Stack** (Wells + Diffusion + Taps + Poly Gates) | `./scripts/view_layer.sh feol` | `klayout -l scripts/layers/feol.lyp pd/routing/dma_axi32_routed.gds 2>/dev/null &` |

### Part 4: KLayout — Vertical Interconnects (2 Commands)
| # | What It Shows | Script Command | Direct Command |
| :---: | :--- | :--- | :--- |
| **9** | **Contacts & Local Interconnect** (licon, li1, and mcon to Metal 1) | `./scripts/view_layer.sh contacts` | `klayout -l scripts/layers/contacts.lyp pd/routing/dma_axi32_routed.gds 2>/dev/null &` |
| **10** | **All Inter-Metal Vias** (via1, via2, via3, via4 elevators) | `./scripts/view_layer.sh vias` | `klayout -l scripts/layers/vias.lyp pd/routing/dma_axi32_routed.gds 2>/dev/null &` |

### Part 5: KLayout — Back-End 5-Metal Stack / BEOL (5 Commands)
| # | What It Shows | Script Command | Direct Command |
| :---: | :--- | :--- | :--- |
| **11** | **Metal 1 Only** (Standard cell power/ground rails & local logic) | `./scripts/view_layer.sh met1` | `klayout -l scripts/layers/met1.lyp pd/routing/dma_axi32_routed.gds 2>/dev/null &` |
| **12** | **Metal 2 Only** (Vertical signal routing & perimeter I/O pins) | `./scripts/view_layer.sh met2` | `klayout -l scripts/layers/met2.lyp pd/routing/dma_axi32_routed.gds 2>/dev/null &` |
| **13** | **Metal 3 Only** (Horizontal long-distance bus routing & pins) | `./scripts/view_layer.sh met3` | `klayout -l scripts/layers/met3.lyp pd/routing/dma_axi32_routed.gds 2>/dev/null &` |
| **14** | **Metal 4 Only** (Upper horizontal low-resistance power straps) | `./scripts/view_layer.sh met4` | `klayout -l scripts/layers/met4.lyp pd/routing/dma_axi32_routed.gds 2>/dev/null &` |
| **15** | **Metal 5 Only** (Top thick vertical power distribution grid mesh) | `./scripts/view_layer.sh met5` | `klayout -l scripts/layers/met5.lyp pd/routing/dma_axi32_routed.gds 2>/dev/null &` |

### Part 6: KLayout — Combined Routing & Master Chip (3 Commands)
| # | What It Shows | Script Command | Direct Command |
| :---: | :--- | :--- | :--- |
| **16** | **All 5 Metals Combined** (Metals 1 through 5 together) | `./scripts/view_layer.sh all` | `klayout -l scripts/layers/metals_all.lyp pd/routing/dma_axi32_routed.gds 2>/dev/null &` |
| **17** | **Complete Routing Stack Combined** (Contacts + Vias + Metals 1 to 5) | `./scripts/view_layer.sh routing` | `klayout -l scripts/layers/routing_all.lyp pd/routing/dma_axi32_routed.gds 2>/dev/null &` |
| **18** | **Full Production Chip (PDK Master View)** (All silicon, vias, metals, boundary) | `./scripts/view_gds_klayout.sh` | `klayout -l $HOME/.volare/sky130A/libs.tech/klayout/tech/sky130A.lyp pd/routing/dma_axi32_routed.gds 2>/dev/null &` |

```bash
# 💡 One-Block Copy-Paste Suite to View Any Layer
./scripts/view_openroad_gui.sh            # 1. OpenROAD Layout
gtkwave sim/waveforms/dma_axi32.vcd &     # 2. Baseline Waveform
gtkwave sim/waveforms/dma_axi32_stress.vcd & # 3. Stress Waveform
gtkwave sim/waveforms/dma_axi32_ultra_stress.vcd & # 4. Ultra-Stress Waveform
./scripts/view_layer.sh wells             # 5. Wells
./scripts/view_layer.sh diff              # 6. Diffusion & Taps
./scripts/view_layer.sh poly              # 7. Polysilicon Gates
./scripts/view_layer.sh feol              # 8. Combined Silicon FEOL
./scripts/view_layer.sh contacts          # 9. Contacts (licon, mcon)
./scripts/view_layer.sh vias              # 10. All Vias (via1 to via4)
./scripts/view_layer.sh met1              # 11. Metal 1
./scripts/view_layer.sh met2              # 12. Metal 2
./scripts/view_layer.sh met3              # 13. Metal 3
./scripts/view_layer.sh met4              # 14. Metal 4
./scripts/view_layer.sh met5              # 15. Metal 5
./scripts/view_layer.sh all               # 16. All 5 Metals Combined
./scripts/view_layer.sh routing           # 17. Complete Routing Stack
./scripts/view_gds_klayout.sh             # 18. Full Production Chip GDSII
```

---

## ⚡ FPGA Implementation Point of View (Vivado + Vitis + ZedBoard)

> Full standalone Verilog RTL, XDC constraints, Vitis C source, exported `.xsa`, Vivado reports, screenshots, and setup instructions live inside **[`DMA for FPGA/`](DMA%20for%20FPGA/README.md)**.

### How the FPGA Implementation Works (`design_1` SoC + Dual Output)
1. **RTL Fix & XSim Proof:** Fixed floating `M0_AWID`, `M0_WID`, and `M0_ARID` ports in `dma_axi32_dual_core.v` (`= 0`) and implemented Block RAM (`RAMB36E1`) inference in [`axi3_bram_slave.v`](DMA%20for%20FPGA/rtl/axi3_bram_slave.v). [`tb_fpga_wrapper.v`](DMA%20for%20FPGA/sim/tb_fpga_wrapper.v) passed at `20,700 ns` (`mem[128..135] = cafe0000..cafe0007`).
2. **Vivado Block Design & Wrapper ([`dma_axi32_bd_wrap.v`](DMA%20for%20FPGA/rtl/dma_axi32_bd_wrap.v)):** Connected `processing_system7_0` (Zynq ARM PS @ 100 MHz), `smartconnect_0`, `axi_apb_bridge_0` (`0x43C00000`), `axi_bram_ctrl_0` + `blk_mem_gen_0` (`0x40000000`, 8 KB), `axi_gpio_0` (`0x41200000`), and `dma_axi32_bd_wrap_0`, plus latched hardware status LEDs **`LD0`–`LD7`** (`T22..U14`, `LVCMOS33` in [`timing.xdc`](DMA%20for%20FPGA/constraints/timing.xdc)).
3. **Timing, Power & Bitstream Signoff:** Achieved **`WNS = +1.131 ns`**, **`WHS = +0.014 ns`** at `100.00 MHz` (`0` failing endpoints, `0` DRC errors, `1.758 W` total on-chip power) and exported [`DMA_32_bit_design_1_wrapper.xsa`](DMA%20for%20FPGA/vitis/DMA_32_bit_design_1_wrapper.xsa) with bitstream included.
4. **Vitis 2025.2 Bare-Metal Firmware ([`helloworld.c`](DMA%20for%20FPGA/vitis/src/helloworld.c)):** Compiled `dma_test_app.elf` (`54,029 B`) to write test words to `0x40000100`, start `dma_axi32` over APB to burst 32 bytes to `0x40000200`, verify every destination word, print **`TEST PASSED`** over `115200` UART, and light **`LD6` (`PASS`)**.

| ZedBoard Block Design (`design_1`) | ZedBoard Routed Power (`1.758 W`) | Vitis `dma_test_app.elf` Build |
| :---: | :---: | :---: |
| ![ZedBoard Block Design](DMA%20for%20FPGA/docs/images/vivado_block_design.png) | ![ZedBoard Power Report](DMA%20for%20FPGA/docs/images/vivado_zedboard_power_report.jpg) | ![Vitis Build](DMA%20for%20FPGA/docs/images/vitis_dma_app_build.jpg) |

* **Expected Hardware Output Simulator:** Open **[`DMA for FPGA/expected_output.html`](DMA%20for%20FPGA/expected_output.html)** (interactive *Simulate Vitis Run / Next Step / Reset* visualizer showing the live ZedBoard `LD0`–`LD7` LEDs and `115200` Serial Monitor `TEST PASSED` output).
* **Full FPGA Guide & All 10 Captures:** See **[`DMA for FPGA/README.md`](DMA%20for%20FPGA/README.md)**.

---

## 📁 Repository Directory Structure

```text
dma/
├── README.md                            # Dual-Domain Guide (ASIC Physical Design + FPGA SoC)
├── index.html                           # Electronics-Themed Interactive Showcase (FPGA + ASIC PD)
├── DMA for FPGA/                        # Complete AMD Vivado + Vitis + ZedBoard Implementation
│   ├── README.md                        # Step-by-Step Vivado -> .bit -> .xsa -> Vitis -> ZedBoard Guide
│   ├── index.html                       # Project Showcase HTML (local mirror)
│   ├── expected_output.html             # Interactive Simulate Vitis Run / Next Step / Reset Visualizer
│   ├── rtl/                             # Provartec dma_axi32 RTL (incl. M0_*ID=0 fix), wrappers & BRAM slave
│   ├── sim/                             # tb_fpga_wrapper.v XSim self-checking testbench
│   ├── constraints/                     # timing.xdc (ZedBoard LD0..LD7 LVCMOS33 pinout)
│   ├── vitis/                           # helloworld.c ARM firmware & DMA_32_bit_design_1_wrapper.xsa
│   ├── reports/                         # ZedBoard SoC & Kintex-7 PL timing, utilization, power, DRC
│   └── docs/images/                     # Block design, schematics, waveforms, reports & Vitis captures
├── constraints/
│   └── dma_axi32.sdc                    # SDC Timing Constraints (50 MHz signoff clock)
├── dma_axi/
│   └── src/
│       └── dma_axi32/                   # Provartec PR200 32-bit RTL Verilog Sources (48 modules)
├── docs/
│   ├── PR200_DMA_Physical_Design_Final_Report.md  # Detailed Signoff Report with Timing & Power
│   ├── PR200_SOC_DMA_Architecture_and_Flow.md     # SoC Context & 17-Chapter PD Methodology
│   ├── PR200_DMA_Commands_and_Execution_Guide.md  # Command-line cheat sheet
│   ├── images/                          # High-resolution screenshots of all silicon layers
│   └── reference/
│       └── PR200_trm_rev1.6.pdf         # Official Provartec Hardware Reference Manual
├── pd/
│   ├── cts/                             # Clock Tree Synthesis DEF and reports
│   ├── floorplan/                       # Floorplanned DEF with 377 perimeter pins
│   ├── placement/                       # Placed DEF with welltap continuity
│   ├── reports/                         # Full OpenROAD execution logs and STA timing reports
│   ├── routing/
│   │   ├── dma_axi32_routed.def         # Final Routed DEF (11 MB)
│   │   └── dma_axi32_routed.gds         # Production Tapeout GDSII Stream (16 MB)
│   └── scripts/
│       ├── run_pd_flow.tcl              # Master OpenROAD Physical Design TCL flow script
│       └── run_resume_route.tcl         # Routing standalone resume script
├── scripts/
│   ├── layers/                          # Individual KLayout layer property files (.lyp)
│   ├── run_pd_pr200.sh                  # One-click physical design automation script
│   ├── run_resume_route.sh              # OpenROAD detailed routing execution script
│   ├── run_sim_pr200.sh                 # Icarus Verilog compilation & simulation script
│   ├── run_synth_pr200.sh               # Yosys logic synthesis automation script
│   ├── view_gds_klayout.sh              # Full-chip KLayout GDSII viewer
│   ├── view_layer.sh                    # Layer-by-layer isolated silicon inspector
│   └── view_openroad_gui.sh             # Interactive OpenROAD layout & DEF viewer
├── sim/
│   ├── logs/                            # Compilation and simulation logs
│   └── waveforms/                       # Dumped VCD waveform files (baseline, stress, ultra)
├── synth/
│   └── reports/                         # Yosys gate-level cell count and area reports
└── tb/
    ├── tb_dma_axi32.v                   # Baseline functional burst testbench
    ├── tb_dma_axi32_stress.v            # Random backpressure regression testbench
    └── tb_dma_axi32_ultra_stress.v      # High-density multi-tasking regression testbench
```

---

## 📜 Authors & Acknowledgments

* **Original RTL Architecture & IP Core:** **Eyal Hochberg**, **Provartec Ltd.** ([OpenCores.org](http://www.opencores.org)). Released under the GNU Lesser General Public License (LGPL v2.1).
* **ASIC Implementation & Physical Design:** **Physical Design & Verification Engineer**
* **Target Foundry:** SkyWater Technology (130nm High-Density CMOS)
* **ASIC EDA Toolchain:** OpenROAD Project, Yosys, KLayout, Icarus Verilog, GTKWave, Volare
* **FPGA Target & Toolchain:** Avnet ZedBoard (`xc7z020clg484-1`) — AMD Vivado 2025.2 & Vitis Unified IDE 2025.2
