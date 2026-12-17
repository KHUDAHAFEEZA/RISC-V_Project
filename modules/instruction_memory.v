// instruction_memory.v
module instruction_memory (
    input [31:0] addr,              // PC address
    output [31:0] instruction       // Output instruction
);

    reg [31:0] memory [0:255];      // 256 x 32-bit instruction memory

    initial begin
        // Initialize some instructions manually for now
        // You can later load from file using $readmemh if needed

        // ADD x5 = x1 + x2
        memory[0] = 32'b0000000_00010_00001_000_00101_0110011;

        // SUB x6 = x3 - x4
        memory[1] = 32'b0100000_00100_00011_000_00110_0110011;

        // BEQ x1 == x2 → branch if true
        memory[2] = 32'b0000000_00010_00001_000_00000_1100011;

        // ADDI x7 = x0 + 5
        memory[3] = 32'b000000000101_00000_000_00111_0010011;

        // Default NOPs
        memory[4] = 32'h00000013;
        memory[5] = 32'h00000013;
    end

    assign instruction = memory[addr[9:2]]; // Word-aligned address

endmodule