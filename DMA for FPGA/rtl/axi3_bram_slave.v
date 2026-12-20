`timescale 1ns/1ps

module axi3_bram_slave (
    input wire clk,
    input wire reset,

    // AXI3 Write Address Channel
    input wire [0:0] AWID,
    input wire [31:0] AWADDR,
    input wire [3:0] AWLEN,
    input wire [1:0] AWSIZE,
    input wire AWVALID,
    output wire AWREADY,

    // AXI3 Write Data Channel
    input wire [0:0] WID,
    input wire [31:0] WDATA,
    input wire [3:0] WSTRB,
    input wire WLAST,
    input wire WVALID,
    output wire WREADY,

    // AXI3 Write Response Channel
    output reg [0:0] BID,
    output reg [1:0] BRESP,
    output reg BVALID,
    input wire BREADY,

    // AXI3 Read Address Channel
    input wire [0:0] ARID,
    input wire [31:0] ARADDR,
    input wire [3:0] ARLEN,
    input wire [1:0] ARSIZE,
    input wire ARVALID,
    output wire ARREADY,

    // AXI3 Read Data Channel
    output reg [0:0] RID,
    output wire [31:0] RDATA,
    output reg [1:0] RRESP,
    output reg RLAST,
    output reg RVALID,
    input wire RREADY
);

    // 4 KB BRAM: 1024 words x 32 bits
    (* ram_style = "block" *) reg [31:0] mem [0:1023];

    // Write control registers
    reg wr_active;
    reg [31:0] wr_addr;
    reg [3:0] wr_remaining;
    reg [0:0] wr_id;
    reg wr_error;

    // Read control registers
    reg rd_active;
    reg [31:0] rd_addr;
    reg [3:0] rd_remaining;
    reg rd_error;
    reg rd_data_zero;
    reg [31:0] mem_rdata;

    // AXI handshake signals
    assign AWREADY = !wr_active && !BVALID;
    assign WREADY  = wr_active && !BVALID;
    assign ARREADY = !rd_active && !RVALID;

    // ==================================================
    // INFERRED BLOCK RAM (Simple Dual-Port + Byte Enable)
    // ==================================================
    wire wr_accept = !reset && WVALID && WREADY &&
                     (wr_addr[31:12] == 20'b0) &&
                     (wr_addr[1:0] == 2'b00) &&
                     (WID == wr_id);
    wire [3:0] mem_we    = wr_accept ? WSTRB : 4'b0000;
    wire [9:0] mem_waddr = wr_addr[11:2];

    wire rd_first_en = !reset && ARVALID && ARREADY;
    wire rd_next_en  = !reset && RVALID && RREADY && (rd_remaining != 4'b0);
    wire mem_re      = rd_first_en || rd_next_en;
    wire [9:0] mem_raddr = rd_first_en ? ARADDR[11:2] : (rd_addr[11:2] + 10'd1);

    always @(posedge clk) begin
        if (mem_we[0]) mem[mem_waddr][7:0]   <= WDATA[7:0];
        if (mem_we[1]) mem[mem_waddr][15:8]  <= WDATA[15:8];
        if (mem_we[2]) mem[mem_waddr][23:16] <= WDATA[23:16];
        if (mem_we[3]) mem[mem_waddr][31:24] <= WDATA[31:24];

        if (mem_re)
            mem_rdata <= mem[mem_raddr];
    end

    assign RDATA = rd_data_zero ? 32'b0 : mem_rdata;

    // ==================================================
    // AXI WRITE CHANNEL CONTROL
    // ==================================================
    always @(posedge clk) begin
        if (reset) begin
            wr_active    <= 1'b0;
            wr_addr      <= 32'b0;
            wr_remaining <= 4'b0;
            wr_id        <= 1'b0;
            wr_error     <= 1'b0;

            BID          <= 1'b0;
            BRESP        <= 2'b00;
            BVALID       <= 1'b0;
        end
        else begin
            // Accept write address
            if (AWVALID && AWREADY) begin
                wr_active    <= 1'b1;
                wr_addr      <= AWADDR;
                wr_remaining <= AWLEN;
                wr_id        <= AWID;

                wr_error <= (AWSIZE != 2'b10) ||
                            (AWADDR[31:12] != 0) ||
                            (AWADDR[1:0] != 0);
            end

            // Accept write data
            if (WVALID && WREADY) begin
                if ((wr_addr[31:12] != 0) ||
                    (wr_addr[1:0] != 0) ||
                    (WID != wr_id))
                    wr_error <= 1'b1;

                if (WLAST != (wr_remaining == 0))
                    wr_error <= 1'b1;

                // Finish burst
                if (WLAST || (wr_remaining == 0)) begin
                    wr_active <= 1'b0;
                    BID       <= wr_id;

                    BRESP <= (
                        wr_error ||
                        (wr_addr[31:12] != 0) ||
                        (wr_addr[1:0] != 0) ||
                        (WID != wr_id) ||
                        (WLAST != (wr_remaining == 0))
                    ) ? 2'b10 : 2'b00;

                    BVALID <= 1'b1;
                end
                else begin
                    wr_addr      <= wr_addr + 4;
                    wr_remaining <= wr_remaining - 1'b1;
                end
            end

            // Complete write response
            if (BVALID && BREADY) begin
                BVALID <= 1'b0;
            end
        end
    end

    // ==================================================
    // AXI READ CHANNEL CONTROL
    // ==================================================
    always @(posedge clk) begin
        if (reset) begin
            rd_active    <= 1'b0;
            rd_addr      <= 32'b0;
            rd_remaining <= 4'b0;
            rd_error     <= 1'b0;
            rd_data_zero <= 1'b1;

            RID          <= 1'b0;
            RRESP        <= 2'b00;
            RLAST        <= 1'b0;
            RVALID       <= 1'b0;
        end
        else begin
            // Accept read address
            if (ARVALID && ARREADY) begin
                rd_active    <= 1'b1;
                rd_addr      <= ARADDR;
                rd_remaining <= ARLEN;

                RID    <= ARID;
                RVALID <= 1'b1;

                rd_error <= (ARADDR[31:12] != 0) ||
                            (ARADDR[1:0] != 0) ||
                            (ARSIZE != 2'b10);

                if ((ARADDR[31:12] != 0) ||
                    (ARADDR[1:0] != 0) ||
                    (ARSIZE != 2'b10)) begin
                    rd_data_zero <= 1'b1;
                    RRESP        <= 2'b10;
                end
                else begin
                    rd_data_zero <= 1'b0;
                    RRESP        <= 2'b00;
                end

                RLAST <= (ARLEN == 0);
            end

            // Read data handshake
            if (RVALID && RREADY) begin
                if (rd_remaining == 0) begin
                    RVALID    <= 1'b0;
                    RLAST     <= 1'b0;
                    rd_active <= 1'b0;
                end
                else begin
                    rd_addr      <= rd_addr + 4;
                    rd_remaining <= rd_remaining - 1'b1;

                    if (((rd_addr + 4) >> 12) != 0) begin
                        rd_data_zero <= 1'b1;
                        RRESP        <= 2'b10;
                    end
                    else begin
                        rd_data_zero <= 1'b0;
                        RRESP        <= rd_error ? 2'b10 : 2'b00;
                    end

                    RLAST <= (rd_remaining == 1);
                end
            end
        end
    end

endmodule