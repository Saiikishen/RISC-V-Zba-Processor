# RISC-V Startup Code (Bare Metal)
# Initializes processor and calls main()

.section .text.init
.globl _start

_start:
    # Set up stack pointer
    la sp, __stack_top
    
    # Zero the BSS section (uninitialized data)
    la t0, __bss_start
    la t1, __bss_end
zero_bss:
    bge t0, t1, bss_done
    sd zero, 0(t0)
    addi t0, t0, 8
    j zero_bss
bss_done:

    # Call main function
    call main

    # If main returns, loop forever
_end:
    j _end
