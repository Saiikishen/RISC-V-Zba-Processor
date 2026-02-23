# RISC-V RV64I Assembly Test Program
# Mirrors the hardcoded testbench test cases for validation
# Tests: Basic instructions, Zba extension, hazards, branches

.section .text
.globl _start

_start:
    # === Test 1: Basic arithmetic with data hazards ===
    # Demonstrates EX-stage forwarding
    
    addi x1, x0, 5          # x1 = 5
    addi x2, x0, 10         # x2 = 10
    add  x3, x1, x2         # x3 = 15 (EX hazard, needs forwarding from x1, x2)
    add  x4, x3, x3         # x4 = 30 (EX hazard, needs forwarding from x3)

    # === Test 2: Load-use hazard (will cause stall) ===
    # Data memory contains: 0xDDCCBBAA at address 0
    
    lw   x5, 0(x0)          # x5 = load from mem[0] = 0xFFFFFFFFDDCCBBAA (sign-extended)
    addi x6, x5, 5          # x6 = x5 + 5 (STALL: load-use hazard)

    # === Test 3: Independent instructions (no hazards) ===
    
    addi x7, x0, 20         # x7 = 20
    addi x8, x0, 30         # x8 = 30

    # === Test 4: Store instruction ===
    
    sw   x1, 0(x0)          # Store x1 (=5) to mem[0]

    # === Test 5: Zba Extension - SH1ADD ===
    # SH1ADD rd, rs1, rs2: rd = rs2 + (rs1 << 1)
    
    sh1add x10, x1, x2      # x10 = 10 + (5 << 1) = 10 + 10 = 20

    # === Test 6: Zba Extension - SH2ADD ===
    # SH2ADD rd, rs1, rs2: rd = rs2 + (rs1 << 2)
    
    sh2add x11, x2, x2      # x11 = 10 + (10 << 2) = 10 + 40 = 50

    # === Test 7: Zba Extension - SH3ADD ===
    # SH3ADD rd, rs1, rs2: rd = rs2 + (rs1 << 3)
    
    sh3add x12, x7, x2      # x12 = 10 + (20 << 3) = 10 + 160 = 170

    # === Test 8: Word operation - ADDIW (sign extension) ===
    
    addiw x13, x0, 255      # x13 = 0x00000000000000FF

    # === Test 9: Branch test - BEQ (will NOT take) ===
    # x1=5, x2=10, not equal so branch not taken
    
    beq  x1, x2, skip1      # Skip if x1 == x2 (no)
    addi x14, x0, 1         # x14 = 1 (should execute)
skip1:

    # === Test 10: Branch test - BEQ (WILL take, causes flush) ===
    
    addi x15, x0, 0         # x15 = 0
    beq  x15, x0, skip2     # Branch taken (x15 == 0), causes pipeline flush
    addi x16, x0, 1         # x16 = 1 (should be FLUSHED, not executed)
    addi x17, x0, 2         # x17 = 2 (should be FLUSHED, not executed)
    nop
skip2:
    addi x18, x0, 20        # x18 = 20 (branch target, should execute)

    # End of test - infinite loop
end:
    j end

# Expected final register values:
# x1  = 0x0000000000000005 (5)
# x2  = 0x000000000000000A (10)
# x3  = 0x000000000000000F (15)
# x4  = 0x000000000000001E (30)
# x5  = 0xFFFFFFFFDDCCBBAA (sign-extended load)
# x6  = 0xFFFFFFFFDDCCBBAF (x5 + 5)
# x7  = 0x0000000000000014 (20)
# x8  = 0x000000000000001E (30)
# x10 = 0x0000000000000014 (20)  - SH1ADD
# x11 = 0x0000000000000032 (50)  - SH2ADD
# x12 = 0x00000000000000AA (170) - SH3ADD
# x13 = 0x00000000000000FF (255)
# x14 = 0x0000000000000001 (1)   - BEQ not taken
# x15 = 0x0000000000000000 (0)
# x16 = 0x0000000000000000 (0)   - Flushed, not executed
# x17 = 0x0000000000000000 (0)   - Flushed, not executed
# x18 = 0x0000000000000014 (20)  - BEQ taken target
