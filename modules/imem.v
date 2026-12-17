// imem.v - Instruction Memory with Sum Program
module imem (
    input  [31:0] addr,
    output [31:0] instr
);

    reg [31:0] memory [0:255];

    initial begin
        // --- Program Start ---
        // Registers used:
        // t0 = loop counter
        // t1 = base address (0x0)
        // t2 = sum
        // t3 = temporary for loaded value
        // t4 = limit (5)

        // li t0, 0        ; loop counter = 0
        memory[0] = 32'h00000293; // addi t0, x0, 0

        // li t1, 0x0      ; base address
        memory[1] = 32'h00000313; // addi t1, x0, 0

        // li t2, 0        ; sum = 0
        memory[2] = 32'h00000393; // addi t2, x0, 0

        // li t4, 5        ; limit = 5
        memory[3] = 32'h00500413; // addi t4, x0, 5

        // loop: lw t3, 0(t1) ; load word from memory[t1]
        memory[4] = 32'h00032383; // lw t3, 0(t1)

        // add t2, t2, t3   ; sum += t3
        memory[5] = 32'h007383b3; // add t2, t2, t3

        // addi t1, t1, 4   ; increment base address
        memory[6] = 32'h00430313; // addi t1, t1, 4

        // addi t0, t0, 1   ; counter++
        memory[7] = 32'h00128293; // addi t0, t0, 1

        // blt t0, t4, loop ; if counter < 5, continue
        memory[8] = 32'hfe529ae3; // blt t0, t4, -24 (back to memory[4])

        // sw t2, 20(x0)    ; store sum at address 20 (i.e., memory[5])
        memory[9] = 32'h01402223; // sw t2, 20(x0)

        // done: j done     ; infinite loop
        memory[10] = 32'h0000006f; // jal x0, 0
    end

    assign instr = memory[addr[9:2]];

endmodule