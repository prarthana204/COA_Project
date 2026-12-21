# Design and Simulation of a 32-bit Single-Cycle RISC-V Processor in VHDL

![VHDL](https://img.shields.io/badge/Language-VHDL--2008-blue?style=flat-square)
![ISA](https://img.shields.io/badge/ISA-RISC--V%20RV32I%20Subset-orange?style=flat-square)
![Simulator](https://img.shields.io/badge/Simulator-GHDL%206.0.0-success?style=flat-square)
![Waveform](https://img.shields.io/badge/Waveform-GTKWave%203.3.100-purple?style=flat-square)
![Course](https://img.shields.io/badge/Subject-Computer%20Architecture%20Lab-lightgrey?style=flat-square)

A VHDL-based implementation and simulation of a basic 32-bit single-cycle RISC-V processor, demonstrating instruction execution, processor components, and hardware simulation using **GHDL** and **GTKWave**.

> **Scope Note:** This is an academic Computer Architecture Lab project implementing a **limited RV32I instruction subset** (`ADD`, `LW`, `SW`, and `BEQ`). It is **not** a complete RV32I implementation.

---

## Table of Contents

- [Project Introduction](#project-introduction)
- [Project Information](#project-information)
- [Abstract](#abstract)
- [Objectives](#objectives)
- [Processor Architecture](#processor-architecture)
- [Supported Instructions](#supported-instructions)
- [Tools and Technologies](#tools-and-technologies)
- [Inputs and Outputs](#inputs-and-outputs)
- [Project Folder Structure](#project-folder-structure)
- [How to Run the Project](#how-to-run-the-project)
- [Simulation and Test Results](#simulation-and-test-results)
- [Waveform Analysis – GTKWave](#waveform-analysis--gtkwave)
- [Working Principle](#working-principle)
- [Execution Flowchart](#execution-flowchart)
- [Conclusion and Future Scope](#conclusion-and-future-scope)
- [References](#references)
- [Author](#author)

---

## Project Introduction

This project presents the design, modular VHDL implementation, and functional verification of a **32-bit single-cycle RISC-V processor** targeting a core subset of the RV32I instruction set architecture.

RISC-V is an open, clean, and well-structured instruction set that makes it ideal for learning processor organization. By adopting a **single-cycle architecture**—where every supported instruction is fetched, decoded, executed, and retired within a single clock cycle—the datapath and control flow remain transparent and easy to trace in simulation.

Describing each functional block in **VHDL** mirrors real digital hardware design, while simulating with **GHDL** and inspecting signals in **GTKWave** verifies cycle-by-cycle correctness across arithmetic, memory access, and conditional branching operations.

---

## Project Information

| Field | Details |
| :--- | :--- |
| **Project Name** | Design and Simulation of a 32-bit Single-Cycle RISC-V Processor in VHDL |
| **Project Type** | Computer Architecture Lab Project |
| **Student Name** | Prarthana Mukherjee |
| **Department** | Computer Science and Engineering (CSE) |
| **Section** | 2C |
| **Group** | Y |
| **Class Roll No.** | 159 |
| **Paper Name** | Computer Architecture Lab |
| **Paper Code** | CS391 |
| **Year** | 2nd Year |
| **Semester** | 3rd Semester |
| **Batch** | 2025–2029 |
| **Academic Session** | 2026–2027 |

> **Privacy Note:** Sensitive academic identifiers (University Roll No., Student ID, and Registration No.) are intentionally excluded from this public README pending explicit confirmation from the author.

---

## Abstract

A simplified 32-bit single-cycle RISC-V processor is designed and simulated in VHDL-2008. The processor integrates a Program Counter, word-addressed Instruction Memory, a 32×32-bit Register File (with `x0` hardwired to zero), a Control Unit, a sign-extending Immediate Generator (I-, S-, and B-type formats), a 32-bit Arithmetic Logic Unit (supporting `ADD`, `SUB`, `AND`, `OR`, and `EQ`), a word-addressed Data Memory, and the datapath multiplexers required for ALU operand selection, memory/ALU write-back, and branch target selection. Four RV32I instructions—`ADD`, `LW`, `SW`, and `BEQ`—are decoded and verified using self-checking VHDL testbenches compiled and executed with GHDL. Simulation waveforms generated in VCD format are analyzed in GTKWave to confirm instruction sequencing, arithmetic execution, memory reads/writes, conditional branching, and `x0` protection.

---

## Objectives

- Understand the fundamentals of the **RISC-V (RV32I)** instruction set architecture.
- Design a modular, single-cycle 32-bit processor using **VHDL-2008**.
- Implement instruction fetching, decoding, and immediate sign extension.
- Realize arithmetic, load/store memory, and conditional branch operations.
- Implement a 32-register file enforcing the hardwired-zero `x0` invariant.
- Verify individual and integrated behavior using self-checking testbenches in **GHDL**.
- Analyze internal processor timing and control signals through **GTKWave** waveforms.

---

## Processor Architecture

The top-level entity [`riscv_processor.vhdl`](VHDL/riscv_processor.vhdl) structurally connects all functional units into a classic single-cycle datapath:

1. **Program Counter (`program_counter.vhdl`):** 32-bit register that holds the current instruction address, resets synchronously to `0x00000000` when `rst = '1'`, and latches `pc_next` on each rising clock edge.
2. **Instruction Memory (`instruction_memory.vhdl`):** 32-word combinational ROM addressed by `addr(6 downto 2)`, preloaded with a 13-instruction verification program exercising `LW`, `ADD`, `SW`, `BEQ` (both not-taken and taken), and `x0` protection.
3. **Control Unit (`control_unit.vhdl`):** Combinational decoder that inspects `opcode`, `funct3`, and `funct7` and drives `reg_write`, `alu_src`, `mem_read`, `mem_write`, `mem_to_reg`, `branch`, and `alu_ctrl`.
4. **Register File (`register_file.vhdl`):** 32 registers of 32 bits each with two combinational read ports (`rs1`, `rs2`) and one synchronous write port (`rd`, active on rising clock edge when `reg_write = '1'`). Reads from `x0` always return `0`, and writes to `x0` are ignored.
5. **Immediate Generator (`immediate_generator.vhdl`):** Extracts and sign-extends 32-bit immediates for **I-type** (`LW`), **S-type** (`SW`), and **B-type** (`BEQ`) instructions. Returns `0` for other opcodes (including R-type `ADD`).
6. **Arithmetic Logic Unit (`alu.vhdl`):** 32-bit combinational ALU supporting:
   - `"000"` — `ADD` (`a + b`)
   - `"001"` — `SUB` (`a - b`, used by `BEQ` with `zero`)
   - `"010"` — `AND` (`a and b`)
   - `"011"` — `OR` (`a or b`)
   - `"100"` — `EQ` (`1` if `a = b`, else `0`)
   - Outputs `zero = '1'` whenever `result = 0x00000000`.
7. **Data Memory (`data_memory.vhdl`):** 32-word RAM addressed by `addr(6 downto 2)`. Supports combinational reads (`mem_read = '1'`) and synchronous writes (`mem_write = '1'` on rising edge). Preloaded at `0x00 = 10`, `0x04 = 20`, and `0x08 = 30`.
8. **Multiplexers:**
   - **ALU Operand B Mux:** Selects `imm_ext` when `alu_src = '1'`, else `read_data2`.
   - **Write-Back Mux:** Selects `mem_read_data` when `mem_to_reg = '1'`, else `alu_result`.
   - **Next-PC Mux:** Selects `pc_branch = pc_current + imm_ext` when `branch_taken = (branch and alu_zero) = '1'`, else `pc_plus4 = pc_current + 4`.

```mermaid
flowchart LR
    PC["Program Counter\n(program_counter.vhdl)"] --> IMEM["Instruction Memory\n(instruction_memory.vhdl)"]
    PC --> ADD4["PC + 4 Adder"]
    PC --> ADDB["PC + Imm Adder"]

    IMEM -->|"opcode, funct3, funct7"| CTRL["Control Unit\n(control_unit.vhdl)"]
    IMEM -->|"rs1, rs2, rd"| RF["Register File\n(register_file.vhdl)"]
    IMEM -->|"instruction[31:0]"| IMM["Immediate Generator\n(immediate_generator.vhdl)"]

    IMM -->|"imm_ext"| ADDB
    IMM -->|"imm_ext"| ALUMUX{"ALU Src Mux"}
    RF -->|"read_data1"| ALU["ALU\n(alu.vhdl)"]
    RF -->|"read_data2"| ALUMUX
    RF -->|"read_data2"| DMEM["Data Memory\n(data_memory.vhdl)"]
    ALUMUX -->|"alu_operand_b"| ALU

    ALU -->|"alu_result"| DMEM
    ALU -->|"alu_result"| WBMUX{"MemToReg Mux"}
    ALU -->|"zero"| ANDG["branch AND zero"]
    CTRL -->|"branch"| ANDG

    DMEM -->|"mem_read_data"| WBMUX
    WBMUX -->|"write_back"| RF

    ADD4 -->|"pc_plus4"| PCMUX{"Branch Mux"}
    ADDB -->|"pc_branch"| PCMUX
    ANDG -->|"branch_taken"| PCMUX
    PCMUX -->|"pc_next"| PC
```

---

## Supported Instructions

| Instruction | Type | Opcode | `funct3` | `funct7` | Function |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `ADD` | R-Type | `0110011` | `000` | `0000000` | Adds two register values (`rd = rs1 + rs2`) |
| `LW` | I-Type | `0000011` | `010` | — | Loads a 32-bit word from memory (`rd = Mem[rs1 + sext(imm)]`) |
| `SW` | S-Type | `0100011` | `010` | — | Stores a 32-bit word into memory (`Mem[rs1 + sext(imm)] = rs2`) |
| `BEQ` | B-Type | `1100011` | `000` | — | Branches if `rs1 == rs2` (`PC = PC + sext(imm)`) |

- **`ADD` (R-Type):** Reads `rs1` and `rs2`, computes `rs1 + rs2` in the ALU, and writes the result to `rd`.
- **`LW` (I-Type):** Adds sign-extended 12-bit offset to `rs1`, reads the 32-bit word from Data Memory, and writes it to `rd`.
- **`SW` (S-Type):** Adds sign-extended 12-bit split offset to `rs1` and stores `rs2` into Data Memory on the rising clock edge.
- **`BEQ` (B-Type):** Subtracts `rs2` from `rs1` in the ALU. If `zero = '1'` (`rs1 == rs2`), updates `PC` to `PC + sign_ext(imm)`; otherwise advances to `PC + 4`.

---

## Tools and Technologies

| Tool | Purpose |
| :--- | :--- |
| **VHDL (IEEE 1076-2008)** | Hardware description language used for RTL modules and testbenches |
| **GHDL (v6.0.0)** | VHDL analysis, elaboration, simulation, and VCD generation |
| **GTKWave (v3.3.100)** | Waveform visualization and signal inspection |
| **Visual Studio Code** | Code editing and integrated terminal |
| **Windows 11** | Development and simulation environment |

---

## Inputs and Outputs

### Top-Level Entity: `riscv_processor`

| Port | Direction | Width | Description |
| :--- | :--- | :--- | :--- |
| `clk` | `in` | 1 | System clock (rising-edge triggered state updates) |
| `rst` | `in` | 1 | Synchronous active-high reset |
| `pc_dbg` | `out` | 32 | Current Program Counter value (`pc_current`) |
| `instr_dbg` | `out` | 32 | Fetched 32-bit instruction word |
| `rs1_data_dbg` | `out` | 32 | Value read from source register `rs1` |
| `rs2_data_dbg` | `out` | 32 | Value read from source register `rs2` |
| `imm_dbg` | `out` | 32 | Sign-extended immediate output |
| `alu_result_dbg` | `out` | 32 | 32-bit ALU computation / memory address |
| `mem_data_dbg` | `out` | 32 | Word read from Data Memory |
| `wb_data_dbg` | `out` | 32 | Value selected for Register File write-back |
| `reg_write_dbg` | `out` | 1 | Register write enable control signal |
| `mem_read_dbg` | `out` | 1 | Data memory read enable control signal |
| `mem_write_dbg` | `out` | 1 | Data memory write enable control signal |
| `branch_dbg` | `out` | 1 | Branch instruction control signal |
| `branch_taken_dbg` | `out` | 1 | Asserted when `branch = '1'` and `alu_zero = '1'` |

*(The ALU also takes 32-bit operands `a`, `b` and 3-bit `alu_ctrl`, producing 32-bit `result` and 1-bit `zero`.)*

---

## Project Folder Structure

```text
RISC_V_Processor/
│
├── VHDL/
│   ├── program_counter.vhdl        # 32-bit Program Counter with synchronous reset
│   ├── instruction_memory.vhdl     # Word-addressed ROM with 13-instruction test program
│   ├── register_file.vhdl          # 32 x 32-bit Register File (x0 hardwired to 0)
│   ├── immediate_generator.vhdl    # I/S/B-type sign-extending Immediate Generator
│   ├── alu.vhdl                    # 32-bit ALU (ADD, SUB, AND, OR, EQ)
│   ├── control_unit.vhdl           # Instruction decoder and control signal generator
│   ├── data_memory.vhdl            # Word-addressed RAM (preloaded at 0x00, 0x04, 0x08)
│   └── riscv_processor.vhdl        # Top-level single-cycle processor datapath
│
├── TESTBENCH/
│   ├── alu_testbench.vhdl                # Self-checking ALU testbench (10 tests)
│   └── riscv_processor_testbench.vhdl    # Self-checking processor testbench (37 checks)
│
├── REPORT/
│   └── output_screenshots/
│       ├── alu.vcd                      # Generated ALU waveform (2.9 KB)
│       ├── riscv_processor.vcd          # Generated processor waveform (24 KB)
│       └── Processor_waveform.png.jpeg  # Captured GTKWave waveform screenshot
│
├── run_simulation.bat             # Automated Windows build & simulation script
├── .gitignore                     # Git ignore rules for GHDL build artifacts
└── README.md                      # Project documentation
```

---

## How to Run the Project

### 1. Clone the Repository

```bash
git clone https://github.com/prarthana204/COA_Project.git
cd COA_Project
```

*(If running inside the subfolder, navigate to `RISC_V_Processor`.)*

### 2. Open in Visual Studio Code

```bash
code .
```

### 3. Verify Tool Installations

Open a terminal in VS Code (or PowerShell / Command Prompt) and verify:

```powershell
ghdl --version
gtkwave --version
```

### 4. Run the Automated Simulation Script

From the `RISC_V_Processor` directory:

```cmd
run_simulation.bat
```

You can also double-click `run_simulation.bat` in Windows Explorer. It performs the following steps in dependency order:

```cmd
ghdl -a --std=08 VHDL\program_counter.vhdl
ghdl -a --std=08 VHDL\instruction_memory.vhdl
ghdl -a --std=08 VHDL\register_file.vhdl
ghdl -a --std=08 VHDL\immediate_generator.vhdl
ghdl -a --std=08 VHDL\alu.vhdl
ghdl -a --std=08 VHDL\control_unit.vhdl
ghdl -a --std=08 VHDL\data_memory.vhdl
ghdl -a --std=08 VHDL\riscv_processor.vhdl
ghdl -a --std=08 TESTBENCH\alu_testbench.vhdl
ghdl -a --std=08 TESTBENCH\riscv_processor_testbench.vhdl

ghdl -e --std=08 alu_testbench
ghdl -r --std=08 alu_testbench --vcd=REPORT\output_screenshots\alu.vcd

ghdl -e --std=08 riscv_processor_testbench
ghdl -r --std=08 riscv_processor_testbench --vcd=REPORT\output_screenshots\riscv_processor.vcd
```

### 5. Open the Generated Waveforms in GTKWave

```cmd
gtkwave REPORT\output_screenshots\riscv_processor.vcd
gtkwave REPORT\output_screenshots\alu.vcd
```

---

## Simulation and Test Results

Both testbenches are finite, self-checking, and terminate cleanly without infinite loops.

| Testbench | Checks Passed | Checks Failed | Stop Time | Waveform Output | Status |
| :--- | :---: | :---: | :---: | :--- | :---: |
| `alu_testbench` | **10** | **0** | `100 ns` | `REPORT/output_screenshots/alu.vcd` | PASS |
| `riscv_processor_testbench` | **37** | **0** | `140 ns` | `REPORT/output_screenshots/riscv_processor.vcd` | PASS |

### Preloaded Test Program Trace (`instruction_memory.vhdl`)

Initial Data Memory: `Mem[0x00] = 10`, `Mem[0x04] = 20`, `Mem[0x08] = 30`.

| Cycle | PC | Instruction | Verified Behavior |
| :---: | :---: | :--- | :--- |
| 0 | `0x00` | `LW  x1, 0(x0)` | Loads `0x0A` (`10`) into `x1`; `reg_write = '1'`, `mem_read = '1'` |
| 1 | `0x04` | `LW  x2, 4(x0)` | Loads `0x14` (`20`) into `x2` |
| 2 | `0x08` | `ADD x3, x1, x2` | Computes `10 + 20 = 30` (`0x1E`), writes to `x3` |
| 3 | `0x0C` | `SW  x3, 12(x0)` | Drives `mem_write = '1'`, addr `0x0C`, data `0x1E` (`30`) |
| 4 | `0x10` | `LW  x4, 8(x0)` | Loads `0x1E` (`30`) into `x4` |
| 5 | `0x14` | `BEQ x1, x2, +8` | `10 != 20` → `branch = '1'`, `branch_taken = '0'` (falls through) |
| 6 | `0x18` | `ADD x5, x1, x1` | Computes `10 + 10 = 20` (`0x14`), writes to `x5` |
| 7 | `0x1C` | `BEQ x3, x4, +8` | `30 == 30` → `branch = '1'`, `branch_taken = '1'`, `imm = 0x08` |
| — | `0x20` | `ADD x6, x3, x4` | **Skipped** due to taken branch at `0x1C` |
| 8 | `0x24` | `ADD x7, x3, x1` | Branch target reached; computes `30 + 10 = 40` (`0x28`) |
| 9 | `0x28` | `SW  x7, 16(x0)` | Drives `mem_write = '1'`, addr `0x10`, data `0x28` (`40`) |
| 10 | `0x2C` | `ADD x0, x1, x2` | ALU produces `0x1E`; write to `x0` is ignored |
| 11 | `0x30` | `BEQ x0, x0, 0` | Confirms `rs1 = 0`, `rs2 = 0`; halt branch taken |
| 12 | `0x30` | `BEQ x0, x0, 0` | Confirms PC holds steady at `0x30` |

> **Note:** GHDL prints three harmless `@0ms` `NUMERIC_STD.TO_INTEGER` metavalue warnings during delta-cycle initialization before reset settles; all post-reset assertions pass with zero errors.

---

## Waveform Analysis – GTKWave

GTKWave is used to inspect the processor's clock, reset, Program Counter, fetched instruction, register operand reads, sign-extended immediates, ALU results, memory control signals, write-back data, and branch decisions.

### Processor Waveform

![Processor Waveform](REPORT/output_screenshots/Processor_waveform.png.jpeg)

*(Raw VCD waveforms are available at `REPORT/output_screenshots/riscv_processor.vcd` and `REPORT/output_screenshots/alu.vcd`.)*

---

## Working Principle

Each instruction executes completely within one clock cycle across the following logical stages:

1. **Instruction Fetch:** The Program Counter addresses Instruction Memory to output the 32-bit instruction word.
2. **Instruction Decode:** The instruction is sliced into `opcode`, `rd`, `funct3`, `rs1`, `rs2`, and `funct7`.
3. **Register Read:** The Register File outputs `read_data1` (`rs1`) and `read_data2` (`rs2`) combinationally.
4. **Control Signal Generation:** The Control Unit decodes the instruction fields and asserts the required control lines.
5. **Immediate Generation:** The Immediate Generator extracts and sign-extends I-, S-, or B-type immediates when applicable.
6. **Execution:** The ALU computes sums (`ADD`, address calculation for `LW`/`SW`) or subtractions (`BEQ` equality via `zero`).
7. **Memory Access:** Data Memory performs a combinational read (`LW`) or synchronous write (`SW`).
8. **Write Back & PC Update:** On the rising clock edge, the Register File writes `wb_data` to `rd` (if `reg_write = '1'` and `rd ≠ 0`), and the PC latches either `PC + 4` or `PC + imm`.

---

## Execution Flowchart

```mermaid
flowchart TD
    Start([Start Simulation]) --> Reset["Apply Reset (PC = 0x00000000)"]
    Reset --> Fetch["Fetch Instruction from IMEM[PC]"]
    Fetch --> Decode["Decode Fields & Generate Control Signals"]
    Decode --> ReadReg["Read rs1, rs2 & Generate Immediate"]
    ReadReg --> Op{"Instruction Type"}

    Op -->|"ADD (R-type)"| ExecADD["ALU: rs1 + rs2"]
    ExecADD --> WBADD["Write ALU Result to rd (if rd != 0)"]
    WBADD --> PCNext["PC = PC + 4"]

    Op -->|"LW (I-type)"| ExecLW["ALU: rs1 + sext(imm)"]
    ExecLW --> MemR["Read Data Memory[addr]"]
    MemR --> WBLW["Write Memory Data to rd (if rd != 0)"]
    WBLW --> PCNext

    Op -->|"SW (S-type)"| ExecSW["ALU: rs1 + sext(imm)"]
    ExecSW --> MemW["Write rs2 to Data Memory[addr] on rising clk"]
    MemW --> PCNext

    Op -->|"BEQ (B-type)"| ExecBEQ["ALU: rs1 - rs2"]
    ExecBEQ --> Eq{"zero == '1'?"}
    Eq -->|"Yes"| PCBranch["PC = PC + sext(imm)"]
    Eq -->|"No"| PCNext

    PCNext --> Done{"End of Test Sequence?"}
    PCBranch --> Done
    Done -->|"No"| Fetch
    Done -->|"Yes"| End([Stop Simulation & Save VCD])
```

---

## Conclusion and Future Scope

This project successfully demonstrates the modular design, VHDL-2008 implementation, automated GHDL simulation, and GTKWave waveform verification of a **32-bit single-cycle RISC-V processor** supporting `ADD`, `LW`, `SW`, and `BEQ`. All 10 ALU test cases and 37 processor checks pass cleanly, confirming correct datapath integration, control decoding, memory access, conditional branching, and hardwired-zero `x0` protection.

### Future Scope

- Extend the ISA subset with additional RV32I instructions (`SUB`, `ADDI`, `AND`, `OR`, `SLT`, `JAL`, `BNE`).
- Implement byte/halfword memory accesses (`LB`, `LH`, `SB`, `SH`).
- Transition from a single-cycle design to a **5-stage pipelined processor** with hazard detection and forwarding.
- Synthesize and deploy the design onto an FPGA development board.

---

## References

1. [The RISC-V Instruction Set Manual — Volume I: Unprivileged ISA](https://riscv.org/technical/specifications/)
2. [GHDL Documentation](https://ghdl.github.io/ghdl/)
3. [GTKWave Documentation](https://gtkwave.github.io/gtkwave/)
4. [IEEE Standard 1076-2008 — IEEE Standard VHDL Language Reference Manual](https://standards.ieee.org/ieee/1076/4003/)
5. D. A. Patterson and J. L. Hennessy, *Computer Organization and Design RISC-V Edition: The Hardware/Software Interface*, Morgan Kaufmann.

---

## Author

- **Developed by:** Prarthana Mukherjee
- **Department:** Computer Science and Engineering (CSE)
- **Project:** Computer Architecture Lab (CS391)
