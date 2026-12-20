
`timescale 1ns/1ps

module tb_fpga_wrapper;

    reg clk;
    reg reset;

    // APB signals
    reg         psel;
    reg         penable;
    reg [12:0]  paddr;
    reg         pwrite;
    reg [31:0]  pwdata;

    wire [31:0] prdata;
    wire        pslverr;
    wire        pready;

    integer i;
    integer errors;
    integer timeout;

    // DUT
    fpga_wrapper dut (
        .clk     (clk),
        .reset   (reset),
        .psel    (psel),
        .penable (penable),
        .paddr   (paddr),
        .pwrite  (pwrite),
        .pwdata  (pwdata),
        .prdata  (prdata),
        .pslverr (pslverr),
        .pready  (pready)
    );

    // 100 MHz clock
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    // APB write
    task apb_write;
        input [12:0] addr;
        input [31:0] data;
        integer count;
        begin
            @(negedge clk);
            psel    = 1;
            penable = 0;
            pwrite  = 1;
            paddr   = addr;
            pwdata  = data;

            @(negedge clk);
            penable = 1;

            count = 0;
            while (pready !== 1'b1 && count < 100) begin
                @(negedge clk);
                count = count + 1;
            end

            if (pready !== 1'b1) begin
                $display("APB TIMEOUT: address=%h", addr);
                errors = errors + 1;
            end
            else if (pslverr === 1'b1) begin
                $display("APB ERROR: address=%h", addr);
                errors = errors + 1;
            end
            else begin
                $display("APB WRITE: %h = %h", addr, data);
            end

            @(negedge clk);
            psel    = 0;
            penable = 0;
            pwrite  = 0;
            paddr   = 0;
            pwdata  = 0;
        end
    endtask

    // Main test
    initial begin

        // Initial values
        reset   = 1;
        psel    = 0;
        penable = 0;
        paddr   = 0;
        pwrite  = 0;
        pwdata  = 0;
        errors  = 0;

        $display("================================");
        $display(" DMA FPGA WRAPPER TEST");
        $display("================================");

        // Reset
        repeat (10) @(negedge clk);
        reset = 0;
        repeat (10) @(negedge clk);

        // Initialize BRAM
        for (i = 0; i < 8; i = i + 1) begin
            dut.u_bram.mem[64+i]  = 32'hCAFE0000 + i;
            dut.u_bram.mem[128+i] = 32'h00000000;
        end

        $display("BRAM INITIALIZED");

        // DMA configuration
        apb_write(13'h010, 32'h82010010);
        apb_write(13'h014, 32'h82010010);
        apb_write(13'h018, 32'h00010000);

        // Source address = 0x100
        apb_write(13'h000, 32'h00000100);

        // Destination address = 0x200
        apb_write(13'h004, 32'h00000200);

        // Transfer size = 32 bytes
        apb_write(13'h008, 32'h00000020);

        // Last / interrupt settings
        apb_write(13'h00C, 32'h00000003);

        // Enable channel
        apb_write(13'h040, 32'h00000001);

        // Start channel
        apb_write(13'h044, 32'h00000001);

        // Start core
        apb_write(13'h1048, 32'h00000001);

        $display("DMA TRANSFER STARTED");

        // Wait for transfer
        repeat (2000) @(negedge clk);

        // Check destination
        $display("================================");
        $display(" DESTINATION MEMORY CHECK");
        $display("================================");

        for (i = 0; i < 8; i = i + 1) begin

            $display(
                "Address index %0d : Actual=%h Expected=%h",
                128+i,
                dut.u_bram.mem[128+i],
                32'hCAFE0000+i
            );

            if (dut.u_bram.mem[128+i] !== (32'hCAFE0000+i)) begin
                errors = errors + 1;
            end
        end

        $display("================================");

        if (errors == 0)
            $display("TEST PASSED");
        else
            $display("TEST FAILED: %0d errors", errors);

        $display("================================");

        #100;
        $finish;
    end

endmodule
