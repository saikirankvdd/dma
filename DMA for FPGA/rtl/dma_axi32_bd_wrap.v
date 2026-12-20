`timescale 1ns/1ps

module dma_axi32_bd_wrap (
    (* X_INTERFACE_INFO = "xilinx.com:signal:clock:1.0 clk CLK" *)
    (* X_INTERFACE_PARAMETER = "ASSOCIATED_BUSIF M_AXI:S_APB, ASSOCIATED_RESET aresetn, FREQ_HZ 100000000" *)
    input  wire        clk,

    (* X_INTERFACE_INFO = "xilinx.com:signal:reset:1.0 aresetn RST" *)
    (* X_INTERFACE_PARAMETER = "POLARITY ACTIVE_LOW" *)
    input  wire        aresetn,

    // APB3 Slave Interface (from AXI APB Bridge)
    (* X_INTERFACE_INFO = "xilinx.com:interface:apb:1.0 S_APB PADDR" *)
    input  wire [31:0] s_apb_paddr,
    (* X_INTERFACE_INFO = "xilinx.com:interface:apb:1.0 S_APB PSEL" *)
    input  wire        s_apb_psel,
    (* X_INTERFACE_INFO = "xilinx.com:interface:apb:1.0 S_APB PENABLE" *)
    input  wire        s_apb_penable,
    (* X_INTERFACE_INFO = "xilinx.com:interface:apb:1.0 S_APB PWRITE" *)
    input  wire        s_apb_pwrite,
    (* X_INTERFACE_INFO = "xilinx.com:interface:apb:1.0 S_APB PWDATA" *)
    input  wire [31:0] s_apb_pwdata,
    (* X_INTERFACE_INFO = "xilinx.com:interface:apb:1.0 S_APB PRDATA" *)
    output wire [31:0] s_apb_prdata,
    (* X_INTERFACE_INFO = "xilinx.com:interface:apb:1.0 S_APB PREADY" *)
    output wire        s_apb_pready,
    (* X_INTERFACE_INFO = "xilinx.com:interface:apb:1.0 S_APB PSLVERR" *)
    output wire        s_apb_pslverr,

    // AXI3 Master Interface (to AXI SmartConnect -> BRAM)
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI AWID" *)
    (* X_INTERFACE_PARAMETER = "PROTOCOL AXI3, DATA_WIDTH 32, ID_WIDTH 1, ADDR_WIDTH 32, HAS_BURST 1, HAS_LOCK 1, HAS_CACHE 1, HAS_PROT 1, HAS_QOS 1, HAS_WSTRB 1, HAS_BRESP 1, HAS_RRESP 1, SUPPORTS_NARROW_BURST 1, NUM_READ_OUTSTANDING 2, NUM_WRITE_OUTSTANDING 2, MAX_BURST_LENGTH 16" *)
    output wire [0:0]  m_axi_awid,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI AWADDR" *)
    output wire [31:0] m_axi_awaddr,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI AWLEN" *)
    output wire [3:0]  m_axi_awlen,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI AWSIZE" *)
    output wire [2:0]  m_axi_awsize,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI AWBURST" *)
    output wire [1:0]  m_axi_awburst,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI AWLOCK" *)
    output wire [1:0]  m_axi_awlock,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI AWCACHE" *)
    output wire [3:0]  m_axi_awcache,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI AWPROT" *)
    output wire [2:0]  m_axi_awprot,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI AWQOS" *)
    output wire [3:0]  m_axi_awqos,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI AWVALID" *)
    output wire        m_axi_awvalid,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI AWREADY" *)
    input  wire        m_axi_awready,

    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI WID" *)
    output wire [0:0]  m_axi_wid,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI WDATA" *)
    output wire [31:0] m_axi_wdata,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI WSTRB" *)
    output wire [3:0]  m_axi_wstrb,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI WLAST" *)
    output wire        m_axi_wlast,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI WVALID" *)
    output wire        m_axi_wvalid,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI WREADY" *)
    input  wire        m_axi_wready,

    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI BID" *)
    input  wire [0:0]  m_axi_bid,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI BRESP" *)
    input  wire [1:0]  m_axi_bresp,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI BVALID" *)
    input  wire        m_axi_bvalid,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI BREADY" *)
    output wire        m_axi_bready,

    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI ARID" *)
    output wire [0:0]  m_axi_arid,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI ARADDR" *)
    output wire [31:0] m_axi_araddr,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI ARLEN" *)
    output wire [3:0]  m_axi_arlen,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI ARSIZE" *)
    output wire [2:0]  m_axi_arsize,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI ARBURST" *)
    output wire [1:0]  m_axi_arburst,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI ARLOCK" *)
    output wire [1:0]  m_axi_arlock,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI ARCACHE" *)
    output wire [3:0]  m_axi_arcache,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI ARPROT" *)
    output wire [2:0]  m_axi_arprot,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI ARQOS" *)
    output wire [3:0]  m_axi_arqos,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI ARVALID" *)
    output wire        m_axi_arvalid,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI ARREADY" *)
    input  wire        m_axi_arready,

    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI RID" *)
    input  wire [0:0]  m_axi_rid,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI RDATA" *)
    input  wire [31:0] m_axi_rdata,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI RRESP" *)
    input  wire [1:0]  m_axi_rresp,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI RLAST" *)
    input  wire        m_axi_rlast,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI RVALID" *)
    input  wire        m_axi_rvalid,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI RREADY" *)
    output wire        m_axi_rready,

    // Interrupt & Board LED Status
    (* X_INTERFACE_INFO = "xilinx.com:signal:interrupt:1.0 irq_out INTERRUPT" *)
    (* X_INTERFACE_PARAMETER = "SENSITIVITY LEVEL_HIGH" *)
    output wire        irq_out,

    input  wire [1:0]  sw_pass_fail,
    output wire [7:0]  leds
);

    wire       reset_hi = ~aresetn;
    wire       dma_idle;
    wire       dma_int;
    wire [1:0] dma_awsize;
    wire [1:0] dma_arsize;

    assign m_axi_awsize  = {1'b0, dma_awsize};
    assign m_axi_awburst = 2'b01;
    assign m_axi_awlock  = 2'b00;
    assign m_axi_awcache = 4'b0000;
    assign m_axi_awprot  = 3'b000;
    assign m_axi_awqos   = 4'b0000;

    assign m_axi_arsize  = {1'b0, dma_arsize};
    assign m_axi_arburst = 2'b01;
    assign m_axi_arlock  = 2'b00;
    assign m_axi_arcache = 4'b0000;
    assign m_axi_arprot  = 3'b000;
    assign m_axi_arqos   = 4'b0000;

    assign irq_out = dma_int;

    dma_axi32 u_dma (
        .clk           (clk),
        .reset         (reset_hi),
        .scan_en       (1'b0),

        .pclken        (1'b1),
        .psel          (s_apb_psel),
        .penable       (s_apb_penable),
        .paddr         (s_apb_paddr[12:0]),
        .pwrite        (s_apb_pwrite),
        .pwdata        (s_apb_pwdata),
        .prdata        (s_apb_prdata),
        .pslverr       (s_apb_pslverr),
        .pready        (s_apb_pready),

        .periph_tx_req (31'b0),
        .periph_rx_req (31'b0),

        .INT           (dma_int),
        .idle          (dma_idle),

        .AWID0         (m_axi_awid),
        .AWADDR0       (m_axi_awaddr),
        .AWLEN0        (m_axi_awlen),
        .AWSIZE0       (dma_awsize),
        .AWVALID0      (m_axi_awvalid),
        .AWREADY0      (m_axi_awready),

        .WID0          (m_axi_wid),
        .WDATA0        (m_axi_wdata),
        .WSTRB0        (m_axi_wstrb),
        .WLAST0        (m_axi_wlast),
        .WVALID0       (m_axi_wvalid),
        .WREADY0       (m_axi_wready),

        .BID0          (m_axi_bid),
        .BRESP0        (m_axi_bresp),
        .BVALID0       (m_axi_bvalid),
        .BREADY0       (m_axi_bready),

        .ARID0         (m_axi_arid),
        .ARADDR0       (m_axi_araddr),
        .ARLEN0        (m_axi_arlen),
        .ARSIZE0       (dma_arsize),
        .ARVALID0      (m_axi_arvalid),
        .ARREADY0      (m_axi_arready),

        .RID0          (m_axi_rid),
        .RDATA0        (m_axi_rdata),
        .RRESP0        (m_axi_rresp),
        .RLAST0        (m_axi_rlast),
        .RVALID0       (m_axi_rvalid),
        .RREADY0       (m_axi_rready)
    );

    // Latched board LED indicators so fast DMA pulses stay visible
    reg [25:0] hb_cnt;
    reg        int_seen;
    reg        rd_seen;
    reg        wr_seen;
    reg        err_seen;

    always @(posedge clk) begin
        if (reset_hi) begin
            hb_cnt   <= 26'd0;
            int_seen <= 1'b0;
            rd_seen  <= 1'b0;
            wr_seen  <= 1'b0;
            err_seen <= 1'b0;
        end
        else begin
            hb_cnt <= hb_cnt + 26'd1;

            if (dma_int)
                int_seen <= 1'b1;

            if (m_axi_arvalid && m_axi_arready)
                rd_seen <= 1'b1;

            if (m_axi_awvalid && m_axi_awready)
                wr_seen <= 1'b1;

            if ((m_axi_rvalid && m_axi_rready && (m_axi_rresp != 2'b00)) ||
                (m_axi_bvalid && m_axi_bready && (m_axi_bresp != 2'b00)))
                err_seen <= 1'b1;
        end
    end

    assign leds[0] = hb_cnt[25];      // LD0: ~1.5 Hz clock heartbeat
    assign leds[1] = dma_idle;        // LD1: DMA idle
    assign leds[2] = int_seen;        // LD2: DMA interrupt latched
    assign leds[3] = rd_seen;         // LD3: AXI Read seen
    assign leds[4] = wr_seen;         // LD4: AXI Write seen
    assign leds[5] = err_seen;        // LD5: AXI Error (should stay OFF)
    assign leds[6] = sw_pass_fail[0]; // LD6: PASS from ARM C test
    assign leds[7] = sw_pass_fail[1]; // LD7: FAIL from ARM C test

endmodule