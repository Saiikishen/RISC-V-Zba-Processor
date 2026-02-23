#!/bin/bash
# view_asm.sh - Quick disassembly viewer for RISC-V binaries
# Usage: ./scripts/view_asm.sh <elf-file>

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Check if file argument provided
if [ $# -eq 0 ]; then
    echo -e "${RED}Error: No ELF file specified${NC}"
    echo "Usage: $0 <elf-file>"
    echo ""
    echo "Examples:"
    echo "  $0 sw/c/build/test.elf"
    echo "  $0 sw/asm/build/test.elf"
    exit 1
fi

ELF_FILE="$1"

# Check if file exists
if [ ! -f "$ELF_FILE" ]; then
    echo -e "${RED}Error: File '$ELF_FILE' not found${NC}"
    exit 1
fi

# Check if objdump is available
if ! command -v riscv64-unknown-elf-objdump &> /dev/null; then
    echo -e "${RED}Error: riscv64-unknown-elf-objdump not found${NC}"
    echo "Please install the RISC-V toolchain"
    exit 1
fi

echo -e "${GREEN}========================================${NC}"
echo -e "${GREEN}RISC-V Disassembly Viewer${NC}"
echo -e "${GREEN}========================================${NC}"
echo -e "File: ${BLUE}$ELF_FILE${NC}\n"

# Generate disassembly
riscv64-unknown-elf-objdump -D "$ELF_FILE" | less -R

echo -e "\n${GREEN}Disassembly viewing complete${NC}"
