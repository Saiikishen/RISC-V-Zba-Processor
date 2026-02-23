# Makefile for RISC-V Pipelined Processor

# Simulator selection (iverilog or verilator)
SIM ?= iverilog

# Source files
SOURCES = rtl/processor.sv \
          rtl/alu.sv \
          rtl/register_file.sv \
          rtl/control_unit.sv \
          rtl/hazard_unit.sv \
          tb/tb_processor.sv

# Output files
OUT = processor_sim
VCD = processor_wave.vcd

# iverilog specific
IVERILOG = iverilog
VVP = vvp
IVERILOG_FLAGS = -g2012 -Wall

# Verilator specific
VERILATOR = verilator
VERILATOR_FLAGS = --cc --exe --build --trace -Wall

.PHONY: all clean run wave help

all: compile

# Compile with iverilog (default)
compile:
ifeq ($(SIM),iverilog)
	@echo "Compiling with iverilog..."
	$(IVERILOG) $(IVERILOG_FLAGS) -o $(OUT) $(SOURCES)
	@echo "Compilation successful!"
else ifeq ($(SIM),verilator)
	@echo "Compiling with Verilator..."
	$(VERILATOR) $(VERILATOR_FLAGS) --top-module tb_processor $(SOURCES)
	@echo "Compilation successful!"
else
	@echo "Unknown simulator: $(SIM)"
	@echo "Use: make SIM=iverilog or make SIM=verilator"
endif

# Run simulation
run: compile
ifeq ($(SIM),iverilog)
	@echo "\nRunning simulation with iverilog..."
	@echo "===================================="
	$(VVP) $(OUT)
	@echo "\nSimulation complete! Waveform saved to $(VCD)"
else ifeq ($(SIM),verilator)
	@echo "\nRunning simulation with Verilator..."
	./obj_dir/Vtb_processor
endif

# View waveform with GTKWave
wave:
	@if [ -f $(VCD) ]; then \
		echo "Opening waveform viewer..."; \
		gtkwave $(VCD) &\
	else \
		echo "Error: $(VCD) not found. Run 'make run' first."; \
	fi

# Clean generated files
clean:
	@echo "Cleaning up..."
	rm -f $(OUT) $(VCD)
	rm -rf obj_dir/
	rm -f *.vcd *.log
	@echo "Clean complete!"

# Help message
help:
	@echo "RISC-V Pipelined Processor Makefile"
	@echo "===================================="
	@echo "Targets:"
	@echo "  make compile    - Compile the design"
	@echo "  make run        - Compile and run simulation"
	@echo "  make wave       - Open waveform in GTKWave"
	@echo "  make clean      - Remove generated files"
	@echo "  make help       - Show this help message"
	@echo ""
	@echo "Options:"
	@echo "  SIM=iverilog    - Use Icarus Verilog (default)"
	@echo "  SIM=verilator   - Use Verilator"
	@echo ""
	@echo "Examples:"
	@echo "  make run                  # Compile and run with iverilog"
	@echo "  make run SIM=verilator    # Compile and run with Verilator"
	@echo "  make wave                 # View waveform"
