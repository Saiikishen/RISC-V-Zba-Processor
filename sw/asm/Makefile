# Makefile for RISC-V Assembly Tests
# Assembles test.s and generates hex file for processor simulation

# Tools
PREFIX = riscv64-unknown-elf-
AS = $(PREFIX)as
LD = $(PREFIX)ld
OBJCOPY = $(PREFIX)objcopy
OBJDUMP = $(PREFIX)objdump

# Flags
ASFLAGS = -march=rv64i_zba -mabi=lp64
LDFLAGS = -Ttext=0x0 -nostdlib

# Files
SRC = test.s
OBJ = build/test.o
ELF = build/test.elf
HEX = build/test.hex
DUMP = build/test.dump

# Targets
.PHONY: all clean disasm install

all: $(HEX)

# Create build directory
build:
	mkdir -p build

# Assemble
$(OBJ): $(SRC) | build
	$(AS) $(ASFLAGS) -o $@ $<

# Link
$(ELF): $(OBJ)
	$(LD) $(LDFLAGS) -o $@ $<

# Generate hex file
$(HEX): $(ELF)
	$(OBJCOPY) -O verilog $< $@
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
	@echo "RISC-V Assembly Test Makefile"
	@echo "=============================="
	@echo "Targets:"
	@echo "  make all      - Build hex file"
	@echo "  make disasm   - Generate disassembly"
	@echo "  make install  - Copy hex to ../../hex/"
	@echo "  make clean    - Remove build artifacts"
