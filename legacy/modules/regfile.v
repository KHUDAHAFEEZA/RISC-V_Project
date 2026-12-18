module regfile (
    input clk,
    input we,
    input [4:0] rs1, rs2, rd,
    input [31:0] wd,
    output [31:0] rd1, rd2
);

    reg [31:0] regs[0:31];
   
    initial begin
        regs[0] = 32'd0;         // x0 = 0
        regs[1] = 32'd10;        // x1 = 10
        regs[2] = 32'd5;         // x2 = 5
        regs[3] = 32'd20;        // x3 = 20
        regs[4] = 32'd4;         // x4 = 4
    end

    // Read ports (asynchronous)
    assign rd1 = (rs1 == 5'd0) ? 32'd0 : regs[rs1];
    assign rd2 = (rs2 == 5'd0) ? 32'd0 : regs[rs2];

    // Write port (synchronous)
    always @(posedge clk) begin
        if (we && rd != 5'd0) begin
            regs[rd] <= wd;
        end
    end

endmodule