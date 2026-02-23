# Hex File Directory

This directory contains hex files that can be loaded into the processor's instruction memory for simulation.

## Current Test

**Active Test:** Assembly test (from `sw/asm/test.s`)  
**Build Date:** Not yet built  
**Source:** `sw/asm/test.s` or `sw/c/test.c`

## How to Generate

### From Assembly
```bash
cd sw/asm
make
make install    # Copies to hex/test.hex
```

### From C
```bash
cd sw/c
make
make install    # Copies to hex/test.hex
```

## Expected Results (Assembly Test)

After simulation with the assembly test, registers should contain:
- `x1` = 5
- `x2` = 10
- `x3` = 15 (test ADD with forwarding)
- `x4` = 30 (test ADD with forwarding)
- `x10` = 20 (SH1ADD test)
- `x11` = 50 (SH2ADD test)
- `x12` = 170 (SH3ADD test)
- `x14` = 1 (branch not taken test)
- `x18` = 20 (branch taken test)

## Hex File Format

The hex files use Verilog hex format compatible with `$readmemh()`:
- One 32-bit instruction per line
- Hexadecimal representation
- Address can be specified with `@` prefix (optional)

## Loading into Testbench

**Option 1:** Modify testbench to load dynamically:
```systemverilog
$readmemh("hex/test.hex", dut.instruction_memory);
```

**Option 2:** Keep hardcoded tests (current implementation)
- Use hex files for reference/validation only
