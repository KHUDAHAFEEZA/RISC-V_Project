`timescale 1ns/1ps
module tb_regfile;

    reg clk;
    reg we;
    reg [4:0] rs1, rs2, rd;
    reg [31:0] wd;
    wire [31:0] rd1, rd2;

    // Instantiate register file
    regfile uut (
        .clk(clk),
        .we(we),
        .rs1(rs1),
        .rs2(rs2),
        .rd(rd),
        .wd(wd),
        .rd1(rd1),
        .rd2(rd2)
    );

    // Clock generation
    always #5 clk = ~clk;

    initial begin
        $display("Testing Register File:");
        clk = 0; we = 0;

        // Write to x5
        rd = 5; wd = 32'hDEADBEEF; we = 1;
        #10;

        // Read from x5
        we = 0; rs1 = 5; rs2 = 0;
        #1;
        $display("Read from x5: %h (Expect DEADBEEF)", rd1);
        $display("Read from x0: %h (Expect 0)", rd2);

        // Try writing to x0
        rd = 0; wd = 32'h12345678; we = 1;
        #10;

        // Read from x0 again
        we = 0; rs1 = 0;
        #1;
        $display("Read from x0 after write attempt: %h (Expect 0)", rd1);

        $finish;
    end

endmodule