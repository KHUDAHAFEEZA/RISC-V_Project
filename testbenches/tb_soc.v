`timescale 1ns/1ps

module tb_soc;
    reg clk;
    reg reset;

    // Instantiate DUT (Device Under Test)
    soc_top dut (
        .clk(clk),
        .reset(reset)
    );

    // Clock generation (10ns period -> 100MHz)
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    // Reset sequence
    initial begin
        reset = 1;
        #20 reset = 0;  // release reset after 20ns
    end

    // VCD dump for waveform analysis
    initial begin
        $dumpfile("soc_wave.vcd");

        // Dump entire testbench hierarchy
        $dumpvars(0, tb_soc);

        // Core debug signals
        $dumpvars(1, tb_soc.dut.PC);          // Program Counter
        $dumpvars(1, tb_soc.dut.instr);       // Current instruction

        // Register file monitoring
        $dumpvars(1, tb_soc.dut.dp.rf.regs[0]);   // x0 (always zero)
        $dumpvars(1, tb_soc.dut.dp.rf.regs[1]);   // x1 (ra)
        $dumpvars(1, tb_soc.dut.dp.rf.regs[2]);   // x2 (sp)
        $dumpvars(1, tb_soc.dut.dp.rf.regs[3]);   // x3 (gp)
        $dumpvars(1, tb_soc.dut.dp.rf.regs[4]);   // x4 (tp)
        $dumpvars(1, tb_soc.dut.dp.rf.regs[5]);   // x5 (t0)
        $dumpvars(1, tb_soc.dut.dp.rf.regs[6]);   // x6 (t1)
        $dumpvars(1, tb_soc.dut.dp.rf.regs[7]);   // x7 (t2)

        // Argument registers (commonly used for return values and function args)
        $dumpvars(1, tb_soc.dut.dp.rf.regs[10]);  // a0
        $dumpvars(1, tb_soc.dut.dp.rf.regs[11]);  // a1
        $dumpvars(1, tb_soc.dut.dp.rf.regs[12]);  // a2
        $dumpvars(1, tb_soc.dut.dp.rf.regs[13]);  // a3
        $dumpvars(1, tb_soc.dut.dp.rf.regs[14]);  // a4
        $dumpvars(1, tb_soc.dut.dp.rf.regs[15]);  // a5
        $dumpvars(1, tb_soc.dut.dp.rf.regs[16]);  // a6
        $dumpvars(1, tb_soc.dut.dp.rf.regs[17]);  // a7

        // Data memory monitoring
        $dumpvars(1, tb_soc.dut.dp.dmem.addr);
        $dumpvars(1, tb_soc.dut.dp.dmem.wdata);
        $dumpvars(1, tb_soc.dut.dp.dmem.rdata);

        // Watch first few DMEM locations directly
        $dumpvars(1, tb_soc.dut.dp.dmem.mem[0]);
        $dumpvars(1, tb_soc.dut.dp.dmem.mem[1]);
        $dumpvars(1, tb_soc.dut.dp.dmem.mem[2]);
        $dumpvars(1, tb_soc.dut.dp.dmem.mem[3]);
        $dumpvars(1, tb_soc.dut.dp.dmem.mem[4]);
        $dumpvars(1, tb_soc.dut.dp.dmem.mem[5]);
        $dumpvars(1, tb_soc.dut.dp.dmem.mem[6]);
        $dumpvars(1, tb_soc.dut.dp.dmem.mem[7]);
    end

    // Simulation runtime control
    initial begin
        #1000; // Run for 1000ns (adjust as needed)
        $display("Simulation completed at time %t", $time);
        $finish;
    end
endmodule