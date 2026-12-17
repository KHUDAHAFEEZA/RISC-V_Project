module tb_control_unit;

reg [6:0] opcode;
wire Branch, MemRead, MemtoReg, MemWrite, ALUSrc, RegWrite;
wire [1:0] ALUOp;

control_unit uut (
    .opcode(opcode),
    .Branch(Branch),
    .MemRead(MemRead),
    .MemtoReg(MemtoReg),
    .ALUOp(ALUOp),
    .MemWrite(MemWrite),
    .ALUSrc(ALUSrc),
    .RegWrite(RegWrite)
);

initial begin
    $display("Testing Control Unit:\n");

    opcode = 7'b0110011; #10; // R-type
    $display("R-type: RegWrite=%b ALUOp=%b", RegWrite, ALUOp);

    opcode = 7'b0000011; #10; // Load
    $display("LW: MemRead=%b MemtoReg=%b RegWrite=%b", MemRead, MemtoReg, RegWrite);

    opcode = 7'b0100011; #10; // Store
    $display("SW: MemWrite=%b ALUSrc=%b", MemWrite, ALUSrc);

    opcode = 7'b1100011; #10; // BEQ
    $display("BEQ: Branch=%b ALUOp=%b", Branch, ALUOp);

    opcode = 7'b0010011; #10; // ADDI
    $display("ADDI: ALUSrc=%b RegWrite=%b", ALUSrc, RegWrite);

    $finish;
end

endmodule