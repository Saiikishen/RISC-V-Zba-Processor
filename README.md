# RISC-V Zba Optimized Core
![RISC-V](https://img.shields.io/badge/ISA-RV64I%20%2B%20Zba-blue)
![Status](https://img.shields.io/badge/Status-Verified-green)

A high-performance, 5-stage pipelined RISC-V 64-bit processor implementation designed for efficient address generation and pointer arithmetic via the **Zba extension**.

##  Key Features

- **Core ISA:** RV64I Base Integer Instruction Set (64-bit).
- **Zba Extension:** Hardware acceleration for address calculation (SH1ADD, SH2ADD, SH3ADD, ADD.UW).
- **5-Stage Pipeline:** Classic IF → ID → EX → MEM → WB architecture.
- **Robust Hazard Mitigation:**
  - **Data Forwarding:** Eliminates stalls for RAW hazards (EX/MEM, MEM/WB).
  - **Load-Use Stalling:** Intelligent interlock for memory-to-ALU dependencies.
  - **Control Flow Flushing:** Zero-latency pipeline flushing on branch mispredictions/jumps.
- **SystemVerilog RTL:** Synthesizable and modular design.

---

## 🏗 Architecture Overview

The core implements a decoupled data path and control unit designed for frequency scaling and low-latency execution.

![ZBA-Enabled ALU Architecture](/ZBA-Enabled%20ALU%20Execution-2026-02-23-045912.png)

---

## ⚡ Zba Extension Support

The Bitmanip Zba extension is integrated directly into the ALU to optimize pointer arithmetic, commonly used in array indexing and OS address translation.

| Instruction | Hardware Logic | Use Case |
|-------------|----------------|----------|
| **SH1ADD** | `rs2 + (rs1 << 1)` | Indexing `int16_t` arrays |
| **SH2ADD** | `rs2 + (rs1 << 2)` | Indexing `int32_t` arrays |
| **SH3ADD** | `rs2 + (rs1 << 3)` | Indexing `int64_t` / Pointer arrays |
| **ADD.UW**  | `rs2 + (rs1[31:0])` | Zero-extended 32-bit addition (64-bit env) |

---

## 🛠 Getting Started

### Prerequisites
- **RISC-V Toolchain:** `riscv64-unknown-elf-gcc`
- **HDL Simulator:** Icarus Verilog (`iverilog`) or Verilator
- **Waveform Viewer:** GTKWave

### Simulation Workflow
```bash
# Compile and run the integrated testbench
make run

# Run specific test type (C or Assembly)
./scripts/compile_and_run.sh c
./scripts/compile_and_run.sh asm

# Inspect timing and pipeline state
make wave
```

---

##  Project Structure

- `rtl/`: Core logic (Processor, ALU, Hazard Unit, Control Unit).
- `sw/`: Bare-metal test programs in C and Assembly.
- `tb/`: SystemVerilog testbench for cycle-accurate verification.
- `docs/`: Technical specifications and verification walkthroughs.
- `scripts/`: Automation for compilation and simulation.

---

##  Verification Status

| Feature Cluster | Status | Verification Method |
|-----------------|--------|---------------------|
| RV64I Base ISA | ✅ Pass | Assembly regressions |
| Zba Extension | ✅ Pass | Targeted SHxADD test suite |
| Pipeline Hazards| ✅ Pass | Load-use & Branch flush tests |
| C Compatibility | ✅ Pass | GCC-compiled bare-metal tests |

For a detailed analysis of the Zba verification fixes, see [docs/walkthrough.md](docs/walkthrough.md).

---

## Documentation & References
- [Zba Extension Specification](https://github.com/riscv/riscv-bitmanip)
- [Project To-Do List](TODO.md)
- [Data Flow Analysis](docs/data_flow.md)
