module tb_imem;
    reg  [31:0] addr;
    wire [31:0] instruction;

    imem uut (
        .addr(addr),
        .instruction(instruction)
    );

    initial begin
        $display("Testing Instruction Memory:");
        addr = 0;    #5 $display("Instruction @0: %h", instruction);
        addr = 4;    #5 $display("Instruction @4: %h", instruction);
        addr = 8;    #5 $display("Instruction @8: %h", instruction);
        addr = 12;   #5 $display("Instruction @12: %h", instruction);
        addr = 16;   #5 $display("Instruction @16: %h", instruction);
        $finish;
    end
endmodule