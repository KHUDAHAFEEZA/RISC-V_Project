`timescale 1ns/1ps

module tb_riscv_soc;

    reg clk;
    reg rst;

    // Instantiate the RISC-V SoC
    riscv_soc uut (
        .clk(clk),
        .rst(rst)
    );

    // Generate clock signal (10ns period)
    always #5 clk = ~clk;

    initial begin
        $display("------ RISC-V SoC Simulation Start ------");
        $dumpfile("riscv_soc.vcd");  // For GTKWave
        $dumpvars(0, tb_riscv_soc);

        clk = 0;
        rst = 1;
        #10;

        rst = 0;

        // Let the processor run for a few instructions
        #100;

        $display("------ RISC-V SoC Simulation End ------");
        $finish;
    end

endmodule