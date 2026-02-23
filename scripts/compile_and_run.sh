#!/bin/bash
# compile_and_run.sh - Full workflow for compiling and running processor tests
# Usage: ./scripts/compile_and_run.sh [c|asm]

set -e  # Exit on error

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Default to C tests
TEST_TYPE="${1:-c}"

echo -e "${GREEN}========================================${NC}"
echo -e "${GREEN}RISC-V Processor Test Workflow${NC}"
echo -e "${GREEN}========================================${NC}"

# Step 1: Compile software tests
if [ "$TEST_TYPE" = "c" ]; then
    echo -e "\n${YELLOW}[1/3] Compiling C tests...${NC}"
    cd sw/c
    make clean
    make install
    cd ../..
    echo -e "${GREEN}✓ C tests compiled and installed${NC}"
elif [ "$TEST_TYPE" = "asm" ]; then
    echo -e "\n${YELLOW}[1/3] Compiling assembly tests...${NC}"
    cd sw/asm
    make clean
    make install
    cd ../..
    echo -e "${GREEN}✓ Assembly tests compiled and installed${NC}"
else
    echo -e "${RED}Error: Unknown test type '$TEST_TYPE'${NC}"
    echo "Usage: $0 [c|asm]"
    exit 1
fi

# Step 2: Compile processor RTL
echo -e "\n${YELLOW}[2/3] Compiling processor RTL...${NC}"
make clean
make compile
echo -e "${GREEN}✓ Processor compiled${NC}"

# Step 3: Run simulation
echo -e "\n${YELLOW}[3/3] Running simulation...${NC}"
make run

echo -e "\n${GREEN}========================================${NC}"
echo -e "${GREEN}Workflow complete!${NC}"
echo -e "${GREEN}========================================${NC}"
echo -e "\nTo view waveforms: ${YELLOW}make wave${NC}"
