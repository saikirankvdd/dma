# Provartec PR200 32-bit AXI3 DMA — FPGA Implementation (AMD Vivado & Vitis 2025.2)

Complete FPGA RTL verification, Zynq-7000 SoC block integration, timing/power signoff, and bare-metal ARM Cortex-A9 firmware for the **Provartec PR200 32-bit AXI3 DMA Controller (`dma_axi32`)** targeting the **Avnet / Digilent ZedBoard (`xc7z020clg484-1`)** (plus standalone Kintex-7 PL baseline).

> **Interactive Project Pages (Open in Any Browser / GitHub Pages):**
> - [**Full Interactive Project Showcase (`index.html`)**](index.html) — Electronics-themed dual-domain overview (FPGA + ASIC Physical Design)
> - [**Expected ZedBoard Output Simulator (`expected_output.html`)**](expected_output.html) — Interactive *Simulate Vitis Run / Next Step / Reset* visualizer showing the live bus flow, `LD0`–`LD7` LEDs, and `115200` baud Serial Monitor output

---

## Folder Contents (`DMA for FPGA/`)

```text
DMA for FPGA/
├── README.md                              # This complete Vivado -> Vitis -> ZedBoard guide
├── index.html                             # Interactive project showcase (FPGA + ASIC PD)
├── expected_output.html                   # Interactive Simulate Vitis Run / Next Step / Reset visualizer
├── rtl/
│   ├── dma_axi32/                         # All 48 Provartec dma_axi32 Verilog modules (incl. fixed M0_*ID=0)
│   ├── dma_axi32_bd_wrap.v                # Zynq IP Integrator wrapper (AXI3 + APB3 + latched LD0..LD7)
│   ├── fpga_wrapper.v                     # Standalone PL wrapper (Kintex-7 baseline)
│   └── axi3_bram_slave.v                  # Block RAM (RAMB36E1) inferred AXI3 memory slave
├── sim/
│   └── tb_fpga_wrapper.v                  # Self-checking Vivado XSim testbench
├── constraints/
│   └── timing.xdc                         # ZedBoard LED pin constraints (T22..U14, LVCMOS33)
├── vitis/
│   ├── DMA_32_bit_design_1_wrapper.xsa    # Exported hardware platform (.bit + .hwh + ps7_init)
│   └── src/
│       └── helloworld.c                   # ARM Cortex-A9 bare-metal DMA test + UART + GPIO PASS/FAIL
├── reports/
│   ├── zedboard/                          # Routed ZedBoard timing, utilization, power, and DRC reports
│   └── kintex7_baseline/                  # Kintex-7 standalone PL timing, utilization, power, and DRC reports
└── docs/
    └── images/                            # Vivado schematics, waveforms, reports, and Vitis build captures
```

---

## End-to-End FPGA Architecture & Dual Output (ZedBoard `design_1`)

Unlike simulation where a Verilog testbench drives stimulus, a real **Zynq-7000 SoC** pairs a **Dual-Core ARM Cortex-A9 Processing System (PS)** with **Programmable Logic (PL)**. Our design uses **Option A (Physical Board LEDs) + Option B (PC UART Terminal)** simultaneously:

1. **ARM CPU (`processing_system7_0`)** initializes `0xCAFE0000..0xCAFE0007` inside shared 8 KB BRAM (`0x40000100`).
2. **ARM CPU** configures `dma_axi32_bd_wrap_0` over **AXI SmartConnect → AXI-to-APB Bridge (`0x43C00000`)** and triggers `CORE0_START`.
3. **`dma_axi32`** acts as a **32-bit AXI3 Master**, bursting 32 bytes from `0x40000100` to `0x40000200` across `smartconnect_0` independently of the CPU.
4. **ARM CPU** reads back `0x40000200..0x4000021C`, prints all 8 words + **`TEST PASSED`** over **115200 USB-UART**, and writes `0x1` to **AXI GPIO (`0x41200000`)** to drive **`LD6` (`PASS`)**.
5. Inside `rtl/dma_axi32_bd_wrap.v`, hardware flip-flop latches capture microsecond AXI/interrupt events so every transfer stage stays visible on **`LD0`–`LD7`**.

### AXI Address Map (`design_1`)

| Peripheral | Base Address | Range | Role |
| :--- | :--- | :--- | :--- |
| **`axi_bram_ctrl_0` (`blk_mem_gen_0`)** | `0x4000_0000` | `8 KB` | Shared BRAM (`0x40000100` SRC, `0x40000200` DST) |
| **`axi_gpio_0`** | `0x4120_0000` | `64 KB` | 2-bit output `sw_pass_fail[1:0]` (`LD6` PASS, `LD7` FAIL) |
| **`dma_axi32_bd_wrap_0` (`S_APB`)** | `0x43C0_0000` | `64 KB` | Provartec PR200 APB3 configuration & status registers |

### ZedBoard Status LED Pinout (`constraints/timing.xdc`)

| LED | ZedBoard Pin | IOSTANDARD | Function (`dma_axi32_bd_wrap.v`) |
| :---: | :---: | :---: | :--- |
| **`LD0`** | `T22` | `LVCMOS33` | ~1.5 Hz Clock Heartbeat (`hb_cnt[25]`, proves 100 MHz PL clock alive) |
| **`LD1`** | `T21` | `LVCMOS33` | `dma_idle` (ON when DMA core0 is idle) |
| **`LD2`** | `U22` | `LVCMOS33` | `int_seen` (Latched DMA completion interrupt) |
| **`LD3`** | `U21` | `LVCMOS33` | `rd_seen` (Latched `m_axi_arvalid && m_axi_arready` handshake) |
| **`LD4`** | `V22` | `LVCMOS33` | `wr_seen` (Latched `m_axi_awvalid && m_axi_awready` handshake) |
| **`LD5`** | `W22` | `LVCMOS33` | `err_seen` (Latched non-OKAY `RRESP`/`BRESP != 2'b00` — stays OFF) |
| **`LD6`** | `U19` | `LVCMOS33` | `sw_pass_fail[0]` (**ON = `TEST PASSED`** from ARM C verification) |
| **`LD7`** | `U14` | `LVCMOS33` | `sw_pass_fail[1]` (**ON = `TEST FAILED`** from ARM C verification) |

---

## Step-by-Step Build & Verification Flow

### Stage 1: RTL Fix, Block RAM Inference & XSim Verification
- **Bug Fixed (`rtl/dma_axi32/dma_axi32_dual_core.v`):** Tied `M0_AWID`, `M0_WID`, and `M0_ARID` to `1'b0` so Vivado's AXI3 interconnect and BRAM slave never receive floating `Z` IDs (`BRESP=00`, `RRESP=00`).
- **BRAM Inference (`rtl/axi3_bram_slave.v`):** Implemented simple dual-port `(* ram_style = "block" *)` memory mapped cleanly to `RAMB36E1`.
- **XSim Result (`sim/tb_fpga_wrapper.v`):** Completed at `20,700 ns` with `mem[128..135] = cafe0000..cafe0007` and **`TEST PASSED`**.

![Vivado XSim APB Configuration Waveform](docs/images/vivado_xsim_apb_waveform.png)

---

### Stage 2: Vivado Block Design (`design_1`) & Schematics
1. Create a Vivado 2025.2 RTL project targeting **Avnet ZedBoard (`xc7z020clg484-1`)**.
2. Add all files in `rtl/dma_axi32/*.v`, `rtl/dma_axi32_bd_wrap.v`, and `constraints/timing.xdc`.
3. Create Block Design `design_1`, add `processing_system7_0` (apply ZedBoard preset), `proc_sys_reset_0`, `smartconnect_0` (2 SI, 3 MI), `axi_apb_bridge_0`, `axi_bram_ctrl_0`, `blk_mem_gen_0` (Single Port BRAM), `axi_gpio_0` (2-bit output), and RTL module reference `dma_axi32_bd_wrap_0`.
4. Assign addresses (`0x40000000`, `0x41200000`, `0x43C00000`), validate, create HDL wrapper `design_1_wrapper`, and set as Top.

| Block Design (`design_1.bd`) | Elaborated RTL Schematic (`design_1_wrapper`) |
| :---: | :---: |
| ![Vivado Block Design](docs/images/vivado_block_design.png) | ![Vivado Elaborated Schematic](docs/images/vivado_elaborated_schematic.png) |

| Implemented LED Output Buffer View (`leds[7:0]`) | Implemented PS7 I/O & Fixed IO Routing |
| :---: | :---: |
| ![Implemented LEDs Schematic](docs/images/vivado_impl_schematic_leds.png) | ![Implemented PS7 IO Schematic](docs/images/vivado_impl_schematic_ps7_io.png) |

---

### Stage 3: Synthesis, Implementation, Timing & Power Signoff
Run **Generate Bitstream** in Vivado, then **File → Export → Export Hardware... → Include bitstream** to generate `DMA_32_bit_design_1_wrapper.xsa`.

#### Measured FPGA Signoff Summary

| Target Device | Clock | WNS / WHS | Utilization | On-Chip Power | DRC |
| :--- | :---: | :---: | :--- | :---: | :---: |
| **ZedBoard SoC (`xc7z020clg484-1`)** | `100.00 MHz` | **`+1.131 ns`** / **`+0.014 ns`** | `7,660` LUTs (`14.40%`), `7,806` FFs (`7.34%`), `2` RAMB36E1 (`1.43%`), `1` PS7 | **`1.758 W`** (`1.611 W` dyn, `0.147 W` static, `45.3 °C`) | `0` errors |
| **Kintex-7 PL Baseline (`xc7k70tfbv676-1`)** | `100.00 MHz` | **`+3.298 ns`** / **`+0.082 ns`** | `1,786` Logic LUTs (`4.36%`), `1,244` FFs (`1.52%`), `1` RAMB36E1 (`0.74%`) | **`0.104 W`** (`0.022 W` dyn, `0.081 W` static, `25.2 °C`) | `0` errors |

| Synthesis OOC Reports | Place Design Reports |
| :---: | :---: |
| ![Synthesis Reports](docs/images/vivado_synth_reports.jpg) | ![Implementation Place Reports](docs/images/vivado_impl_reports_place.jpg) |

| Route & Bitstream Reports | ZedBoard Power Analysis (`1.758 W`) |
| :---: | :---: |
| ![Implementation Route Reports](docs/images/vivado_impl_reports_route.jpg) | ![ZedBoard Power Report](docs/images/vivado_zedboard_power_report.jpg) |

---

### Stage 4: Vitis Unified IDE 2025.2 Firmware Build
1. Open **Vitis Unified IDE 2025.2** and create a workspace.
2. **File → New Component → Platform**: select `vitis/DMA_32_bit_design_1_wrapper.xsa` (`standalone`, `ps7_cortexa9_0`, *Generate Boot artifacts* checked) and **Build** (`platformzedboard_dma_plat`).
3. **File → New Example → Hello World**: name the application `dma_test_app`, link it to your platform, replace `src/helloworld.c` with `vitis/src/helloworld.c`, and click **Build** (`29,605 B` text, `1,428 B` data, `22,996 B` bss = `54,029 B` total ELF, 0 errors).

![Vitis 2025.2 Application Build](docs/images/vitis_dma_app_build.jpg)

---

### Stage 5: Running on Physical ZedBoard & Expected Hardware Output

1. Set ZedBoard jumpers **JP7–JP11** to **JTAG** mode, connect **12V power** (`SW8` ON), and connect USB **`JTAG (J17)`** + USB **`UART (J14)`**.
2. Open **Vitis → Serial Monitor** (or PuTTY/Tera Term) on the ZedBoard COM port at **`115200` baud (8N1)**.
3. Select `dma_test_app` in Vitis **FLOW** and click **▶ Run** (programs `.bit` onto PL and executes `dma_test_app.elf` on ARM CPU0):
   - **Both LEDs + Terminal:** Connect `JTAG` + `UART` + open Serial Monitor → click **▶ Run**.
   - **Only LEDs:** Connect `JTAG` only → click **▶ Run** (watch `LD0`–`LD6`).
   - **Only Terminal:** Connect `JTAG` + `UART` + open Serial Monitor → click **▶ Run**.

#### Expected Serial Monitor Output (`115200` baud) & Interactive Simulator

> Open **[`expected_output.html`](expected_output.html)** in your browser to interactively step through **Simulate Vitis Run**, **Next Step**, and **Reset** and watch the blocks, LEDs, and terminal update!

```text
========================================
 ZEDBOARD 32-BIT AXI DMA HARDWARE TEST
========================================
BRAM Base : 0x40000000
DMA  Base : 0x43c00000
GPIO Base : 0x41200000
BRAM initialized: SRC=0x40000100 -> DST=0x40000200 (32 bytes)
DMA transfer started...
DMA status: IDLE=0x00000001 CH_ACTIVE=0x00000000 INT_RAWSTAT=0x00000001

--- DESTINATION BRAM CHECK ---
Word 0 (0x40000200): Actual=0xcafe0000 Expected=0xcafe0000
Word 1 (0x40000204): Actual=0xcafe0001 Expected=0xcafe0001
Word 2 (0x40000208): Actual=0xcafe0002 Expected=0xcafe0002
Word 3 (0x4000020c): Actual=0xcafe0003 Expected=0xcafe0003
Word 4 (0x40000210): Actual=0xcafe0004 Expected=0xcafe0004
Word 5 (0x40000214): Actual=0xcafe0005 Expected=0xcafe0005
Word 6 (0x40000218): Actual=0xcafe0006 Expected=0xcafe0006
Word 7 (0x4000021c): Actual=0xcafe0007 Expected=0xcafe0007
========================================
TEST PASSED
========================================
```

**Expected ZedBoard LEDs:** `LD0` blinking (~1.5 Hz), `LD1` ON (Idle), `LD2` ON (INT), `LD3` ON (AXI Read), `LD4` ON (AXI Write), `LD5` OFF (No Error), **`LD6` ON (`PASS`)**, `LD7` OFF (`FAIL`).
