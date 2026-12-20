
`timescale 1ns/1ps

module fpga_wrapper (
    input wire clk,
    input wire reset,

    // APB control interface
    input wire psel,
    input wire penable,
    input wire [12:0] paddr,
    input wire pwrite,
    input wire [31:0] pwdata,
    output wire [31:0] prdata,
    output wire pslverr,
    output wire pready,

    // DMA status
    output wire idle,
    output wire INT
);

    // Peripheral request inputs
    wire [31:1] periph_tx_req;
    wire [31:1] periph_rx_req;

    // No external peripherals connected
    assign periph_tx_req = 31'b0;
    assign periph_rx_req = 31'b0;

    // AXI3 write address channel
    wire [0:0] AWID;
    wire [31:0] AWADDR;
    wire [3:0] AWLEN;
    wire [1:0] AWSIZE;
    wire AWVALID;
    wire AWREADY;

    // AXI3 write data channel
    wire [0:0] WID;
    wire [31:0] WDATA;
    wire [3:0] WSTRB;
    wire WLAST;
    wire WVALID;
    wire WREADY;

    // AXI3 write response channel
    wire [0:0] BID;
    wire [1:0] BRESP;
    wire BVALID;
    wire BREADY;

    // AXI3 read address channel
    wire [0:0] ARID;
    wire [31:0] ARADDR;
    wire [3:0] ARLEN;
    wire [1:0] ARSIZE;
    wire ARVALID;
    wire ARREADY;

    // AXI3 read data channel
    wire [0:0] RID;
    wire [31:0] RDATA;
    wire [1:0] RRESP;
    wire RLAST;
    wire RVALID;
    wire RREADY;

    // DMA controller
    dma_axi32 u_dma (
        .clk(clk),
        .reset(reset),
        .scan_en(1'b0),

        // APB interface
        .pclken(1'b1),
        .psel(psel),
        .penable(penable),
        .paddr(paddr),
        .pwrite(pwrite),
        .pwdata(pwdata),
        .prdata(prdata),
        .pslverr(pslverr),
        .pready(pready),

        // Peripheral requests
        .periph_tx_req(periph_tx_req),
        .periph_rx_req(periph_rx_req),

        // DMA status
        .INT(INT),
        .idle(idle),

        // AXI3 write address
        .AWID0(AWID),
        .AWADDR0(AWADDR),
        .AWLEN0(AWLEN),
        .AWSIZE0(AWSIZE),
        .AWVALID0(AWVALID),
        .AWREADY0(AWREADY),

        // AXI3 write data
        .WID0(WID),
        .WDATA0(WDATA),
        .WSTRB0(WSTRB),
        .WLAST0(WLAST),
        .WVALID0(WVALID),
        .WREADY0(WREADY),

        // AXI3 write response
        .BID0(BID),
        .BRESP0(BRESP),
        .BVALID0(BVALID),
        .BREADY0(BREADY),

        // AXI3 read address
        .ARID0(ARID),
        .ARADDR0(ARADDR),
        .ARLEN0(ARLEN),
        .ARSIZE0(ARSIZE),
        .ARVALID0(ARVALID),
        .ARREADY0(ARREADY),

        // AXI3 read data
        .RID0(RID),
        .RDATA0(RDATA),
        .RRESP0(RRESP),
        .RLAST0(RLAST),
        .RVALID0(RVALID),
        .RREADY0(RREADY)
    );

    // BRAM-backed AXI3 slave
    axi3_bram_slave u_bram (
        .clk(clk),
        .reset(reset),

        // AXI3 write address
        .AWID(AWID),
        .AWADDR(AWADDR),
        .AWLEN(AWLEN),
        .AWSIZE(AWSIZE),
        .AWVALID(AWVALID),
        .AWREADY(AWREADY),

        // AXI3 write data
        .WID(WID),
        .WDATA(WDATA),
        .WSTRB(WSTRB),
        .WLAST(WLAST),
        .WVALID(WVALID),
        .WREADY(WREADY),

        // AXI3 write response
        .BID(BID),
        .BRESP(BRESP),
        .BVALID(BVALID),
        .BREADY(BREADY),

        // AXI3 read address
        .ARID(ARID),
        .ARADDR(ARADDR),
        .ARLEN(ARLEN),
        .ARSIZE(ARSIZE),
        .ARVALID(ARVALID),
        .ARREADY(ARREADY),

        // AXI3 read data
        .RID(RID),
        .RDATA(RDATA),
        .RRESP(RRESP),
        .RLAST(RLAST),
        .RVALID(RVALID),
        .RREADY(RREADY)
    );

endmodule
