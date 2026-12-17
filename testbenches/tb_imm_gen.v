// testbenches/tb_imm_gen.v
`timescale 1ns/1ps

module tb_imm_gen;

reg [31:0] instr;
wire [31:0] imm_out;

imm_gen dut (
    .instr(instr),
    .imm_out(imm_out)
);

initial begin
    $display("Testing Immediate Generator:");

    // ADDI x1, x2, 5 => opcode: 0010011, imm: 000000000101
    instr = 32'b000000000101_00010_000_00001_0010011;
    #5 $display("ADDI Imm = %h (Expect 5)", imm_out);

    // LW x1, 8(x2) => opcode: 0000011, imm: 000000001000
    instr = 32'b000000001000_00010_010_00001_0000011;
    #5 $display("LW Imm = %h (Expect 8)", imm_out);

    // SW x1, 12(x2) => opcode: 0100011, imm: 000000_00001_00010_010_001100
    instr = 32'b0000000_00001_00010_010_001100_0100011;
    #5 $display("SW Imm = %h (Expect C)", imm_out);

    // BEQ x1, x2, offset 16 => imm = 000000_00010_00001_000_00010_1100011
    instr = 32'b0000000_00010_00001_000_00010_1100011;
    #5 $display("BEQ Imm = %h", imm_out);

    $finish;
end

endmodule