# 32-bit Five-Stage Pipelined RISC-V Processor

A Verilog implementation of a 32-bit, five-stage pipelined RISC-V processor with data-hazard handling and dynamic branch prediction.

## Project history

This repository began as my undergraduate RISC-V processor project. The surviving GitHub snapshot contained an earlier implementation, while portions of the later pipelined version were lost when files on my previous laptop became corrupted. The final five-stage architecture was subsequently reconstructed from the surviving RTL and original design intent, then re-verified with self-checking regressions in Icarus Verilog and Vivado XSim and synthesized in Vivado.

The original surviving undergraduate source is preserved under `legacy/`. The reconstructed and verified implementation is under `rtl/` and `verification/`.

## Architecture

Five pipeline stages:

`IF -> ID -> EX -> MEM -> WB`

Implemented mechanisms include:

- 32-bit pipelined datapath
- EX/MEM and MEM/WB data forwarding
- WB-to-ID register-file bypass
- Load-use hazard detection
- Pipeline stall and bubble insertion
- Conditional-branch flushing and PC recovery
- 64-entry, 2-bit saturating-counter dynamic branch predictor
- Branch-misprediction detection and recovery
- JAL and JALR control flow
- x0 hardwired to zero

## Verified instruction classes

Directed regressions exercise:

- Integer arithmetic: ADD/ADDI, SUB
- Shifts: SLL/SLLI, SRL/SRLI, SRA/SRAI
- Comparisons: SLT/SLTI, SLTU/SLTIU
- Logic: XOR/XORI, OR/ORI, AND/ANDI
- Upper-immediate operations: LUI, AUIPC
- Word memory operations: LW, SW
- Branches: BEQ, BNE, BLT, BGE, BLTU, BGEU
- Jumps: JAL, JALR

This repository does not claim exhaustive RV32I compliance testing. The verification scope is the instruction set and microarchitectural behavior exercised by the included directed regressions.

## Branch predictor

The predictor uses a 64-entry Branch History Table (BHT). Each entry is a 2-bit saturating counter:

| State | Prediction |
|---|---|
| `00` | Strongly Not Taken |
| `01` | Weakly Not Taken |
| `10` | Weakly Taken |
| `11` | Strongly Taken |

A repeated taken branch was observed training `01 -> 10 -> 11`; the final not-taken loop exit moved the counter back to `10`.

## Verification

### Basic pipeline regression

Tests arithmetic dependencies, forwarding, LW/SW, load-use recovery, branch flushing, predictor learning, JAL/JALR, LUI/AUIPC, x0 protection, and stall observation.

```bash
iverilog -g2012 -s tb_rv32i_pipeline -o cpu_test.vvp \
  verification/tb_rv32i_pipeline.v rtl/rv32i_pipeline_core.v rtl/branch_predictor_2bit.v
vvp cpu_test.vvp
```

Expected result:

```text
ALL TESTS PASSED
```

### Extended regression

Tests the implemented ALU/I-type operations, all six branch conditions, signed/unsigned comparisons, negative immediates, forwarding priority, backward branching, and predictor training.

```bash
iverilog -g2012 -s tb_rv32i_extended -o extended_test.vvp \
  verification/tb_rv32i_extended.v rtl/rv32i_pipeline_core.v rtl/branch_predictor_2bit.v
vvp extended_test.vvp
```

Expected result:

```text
EXTENDED RV32I REGRESSION PASSED
```

The same basic regression was cross-verified in Vivado XSim and reported `ALL TESTS PASSED`.

## Vivado synthesis

The reconstructed core was successfully synthesized in Vivado 2023.2 for an Artix-7 target used only as a synthesis reference.

Observed synthesis utilization for that target:

- 1,814 Slice LUTs
- 1,656 Slice Registers
- 276 F7 Muxes
- 135 F8 Muxes
- 1 BUFGCTRL
- Branch predictor: 579 LUTs and 128 registers

The selected FPGA package showed an I/O over-utilization because the standalone CPU core exposes wide instruction/data-memory interfaces as top-level pins. This project does **not** claim FPGA implementation or bitstream deployment; an FPGA deployment would normally wrap the core with on-chip memories/interconnect.

## Repository structure

```text
.
├── rtl/
│   ├── rv32i_pipeline_core.v
│   └── branch_predictor_2bit.v
├── verification/
│   ├── tb_rv32i_pipeline.v
│   └── tb_rv32i_extended.v
├── docs/
│   └── README.md
└── legacy/
    ├── modules/
    └── testbenches/
```

## Verification waveforms

Two useful Vivado waveform captures from the reconstruction are:

1. **Load-use hazard:** demonstrates PC/IF-ID hold and ID/EX bubble insertion while the older load continues through the pipeline.
2. **Dynamic branch predictor:** demonstrates 2-bit BHT training and misprediction recovery.

Place the corresponding screenshots in `docs/` as:

- `RISC-V_Load_Use_Hazard_Stall.png`
- `RISC-V_2bit_Dynamic_Branch_Predictor.png`

## Tools

- Verilog HDL
- Icarus Verilog
- Vivado XSim
- AMD/Xilinx Vivado 2023.2

## Note

The `legacy/` directory is retained for historical transparency. The files under `rtl/` and `verification/` are the reconstructed and re-verified final-stage implementation used for the current project documentation.
