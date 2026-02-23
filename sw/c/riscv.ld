/* RISC-V Linker Script for Bare-Metal C Programs */

OUTPUT_ARCH("riscv")
ENTRY(_start)

MEMORY
{
    /* Match processor memory organization */
    IMEM : ORIGIN = 0x00000000, LENGTH = 16K    /* Instruction memory */
    DMEM : ORIGIN = 0x00002000, LENGTH = 8K     /* Data memory */
}

SECTIONS
{
    /* Code and read-only data in instruction memory */
    .text : {
        *(.text.init)       /* Startup code first */
        *(.text*)           /* Program code */
        *(.rodata*)         /* Read-only data */
    } > IMEM

    /* Initialized data in data memory */
    .data : {
        __data_start = .;
        *(.data*)
        __data_end = .;
    } > DMEM

    /* Uninitialized data (zeroed by startup code) */
    .bss : {
        __bss_start = .;
        *(.bss*)
        *(COMMON)
        __bss_end = .;
    } > DMEM

    /* Stack grows downward from end of data memory */
    __stack_top = ORIGIN(DMEM) + LENGTH(DMEM);
}
