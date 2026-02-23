# Makefile for RISC-V C Tests
# Compiles C code with startup and generates hex file

# Tools
PREFIX = riscv64-unknown-elf-
CC = $(PREFIX)gcc
AS = $(PREFIX)as
LD = $(PREFIX)ld
OBJCOPY = $(PREFIX)objcopy
OBJDUMP = $(PREFIX)objdump

# Flags
CFLAGS = -march=rv64i_zba -mabi=lp64 -nostdlib -ffreestanding -O2 -Wall
ASFLAGS = -march=rv64i_zba -mabi=lp64
LDFLAGS = -T riscv.ld -nostdlib

# Files
C_SRC = test.c
ASM_SRC = start.s
OBJS = build/start.o build/test.o
ELF = build/test.elf
HEX = build/test.hex
DUMP = build/test.dump

# Targets
.PHONY: all clean disasm install

all: $(HEX)

# Create build directory
build:
	mkdir -p build

# Assemble startup code
build/start.o: $(ASM_SRC) | build
	$(AS) $(ASFLAGS) -o $@ $<

# Compile C code
build/test.o: $(C_SRC) | build
	$(CC) $(CFLAGS) -c -o $@ $<

# Link
$(ELF): $(OBJS) riscv.ld
	$(LD) $(LDFLAGS) -o $@ $(OBJS)

# Generate hex file
$(HEX): $(ELF)
	$(OBJCOPY) -O verilog --verilog-data-width=4 $< $@
	@echo "Generated hex file: $(HEX)"

# Disassemble for verification
disasm: $(ELF)
	$(OBJDUMP) -D $< > $(DUMP)
	@echo "Disassembly saved to: $(DUMP)"

# Install hex to root hex directory
install: $(HEX)
	cp $(HEX) ../../hex/test.hex
	@echo "Installed to ../../hex/test.hex"

# Clean
clean:
	rm -rf build

# Help
help:
	@echo "RISC-V C Test Makefile"
	@echo "======================"
	@echo "Targets:"
	@echo "  make all      - Build hex file"
	@echo "  make disasm   - Generate disassembly"
	@echo "  make install  - Copy hex to ../../hex/"
	@echo "  make clean    - Remove build artifacts"
