// tb_processor.sv - Testbench for pipelined RISC-V processor
`timescale 1ns/1ps

module tb_processor;

    // Clock and reset
    logic clk;
    logic rst;

    // Instantiate processor
    processor dut (
        .clk(clk),
        .rst(rst)
    );

    // Clock generation - 10ns period (100MHz)
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    // Test sequence
    initial begin
        $display("========================================");
        $display("RISC-V RV64I Pipelined Processor Test");
        $display("========================================\n");

        // Initialize
        rst = 1;
        #20;
        rst = 0;
        #10;

        $display("Time=%0t: Reset released, processor starting", $time);

        // Run for enough cycles to see pipeline behavior
        #5000;

        $display("\n========================================");
        $display("Test completed at time=%0t", $time);
        $display("========================================");

        // Display final register values
        $display("\nFinal Register File State:");
        for (int i = 0; i < 32; i = i + 4) begin
            $display("x%0d=0x%016h  x%0d=0x%016h  x%0d=0x%016h  x%0d=0x%016h",
                    i, dut.regfile.registers[i],
                    i+1, dut.regfile.registers[i+1],
                    i+2, dut.regfile.registers[i+2],
                    i+3, dut.regfile.registers[i+3]);
        end
        // ===== C Test Verification =====
        // test.c writes results to data memory at 0x2000 (data_memory[0..15])
        // Each result is a 32-bit int stored little-endian in 4 bytes
        $display("\n===== C Test Verification =====");
        begin
            int pass_count, fail_count;
            int val_sum, val_total, val_shifted, val_result;
            pass_count = 0;
            fail_count = 0;

            // Read 32-bit little-endian values from data_memory
            val_sum     = {dut.data_memory[3],  dut.data_memory[2],  dut.data_memory[1],  dut.data_memory[0]};
            val_total   = {dut.data_memory[7],  dut.data_memory[6],  dut.data_memory[5],  dut.data_memory[4]};
            val_shifted = {dut.data_memory[11], dut.data_memory[10], dut.data_memory[9],  dut.data_memory[8]};
            val_result  = {dut.data_memory[15], dut.data_memory[14], dut.data_memory[13], dut.data_memory[12]};

            // Check: sum = 30
            if (val_sum == 30) begin
                $display("  CHECK sum     = %0d ... PASS", val_sum);
                pass_count++;
            end else begin
                $display("  CHECK sum     = %0d (expected 30) ... FAIL", val_sum);
                fail_count++;
            end

            // Check: total = 50
            if (val_total == 50) begin
                $display("  CHECK total   = %0d ... PASS", val_total);
                pass_count++;
            end else begin
                $display("  CHECK total   = %0d (expected 50) ... FAIL", val_total);
                fail_count++;
            end

            // Check: shifted = 32
            if (val_shifted == 32) begin
                $display("  CHECK shifted = %0d ... PASS", val_shifted);
                pass_count++;
            end else begin
                $display("  CHECK shifted = %0d (expected 32) ... FAIL", val_shifted);
                fail_count++;
            end

            // Check: result = 1
            if (val_result == 1) begin
                $display("  CHECK result  = %0d ... PASS", val_result);
                pass_count++;
            end else begin
                $display("  CHECK result  = %0d (expected 1) ... FAIL", val_result);
                fail_count++;
            end

            $display("  ----------------------------");
            $display("  C Tests: %0d PASSED, %0d FAILED out of 4", pass_count, fail_count);
            if (fail_count == 0)
                $display("  *** ALL C TESTS PASSED ***");
            else
                $display("  *** SOME C TESTS FAILED ***");
        end

        $finish;
    end

    // Monitor pipeline stages
    always @(posedge clk) begin
        if (!rst) begin
            $display("\n--- Cycle %0d (Time=%0t) ---", ($time-30)/10, $time);

            // IF Stage
            $display("IF:  PC=0x%h, Instr=0x%h", 
                    dut.pc, dut.instruction);

            // ID Stage
            if (dut.if_id_instruction != 0) begin
                $display("ID:  PC=0x%h, Instr=0x%h, rs1=%0d, rs2=%0d, rd=%0d", 
                        dut.if_id_pc, dut.if_id_instruction,
                        dut.rs1, dut.rs2, dut.rd);
            end

            // EX Stage
            if (dut.id_ex_rd != 0 || dut.id_ex_reg_write) begin
                $display("EX:  ALU_A=0x%h, ALU_B=0x%h, ALU_Result=0x%h, rd=%0d",
                        dut.alu_operand_a, dut.alu_operand_b, 
                        dut.alu_result, dut.id_ex_rd);
                if (dut.forward_a != 2'b00)
                    $display("     Forwarding A: forward_a=%0d", dut.forward_a);
                if (dut.forward_b != 2'b00)
                    $display("     Forwarding B: forward_b=%0d", dut.forward_b);
            end

            // MEM Stage
            if (dut.ex_mem_reg_write) begin
                $display("MEM: ALU_Result=0x%h, rd=%0d, MemRead=%b, MemWrite=%b",
                        dut.ex_mem_alu_result, dut.ex_mem_rd,
                        dut.ex_mem_mem_read, dut.ex_mem_mem_write);
            end

            // WB Stage
            if (dut.mem_wb_reg_write) begin
                $display("WB:  Writing x%0d = 0x%h",
                        dut.mem_wb_rd, dut.write_back_data);
            end

            // Hazards
            if (dut.stall)
                $display("*** STALL detected (Load-Use Hazard) ***");
            if (dut.flush)
                $display("*** FLUSH detected (Branch Taken) ***");
        end
    end

    // Load test program into instruction memory
    initial begin
        // Initialize instruction memory with NOPs
        for (int i = 0; i < 4096; i++) begin
            dut.instruction_memory[i] = 32'h00000013;
        end

        // Load compiled C test program
        $readmemh("hex/test.hex", dut.instruction_memory);

        // Initialize data memory
        dut.data_memory[0] = 8'hAA;
        dut.data_memory[1] = 8'hBB;
        dut.data_memory[2] = 8'hCC;
        dut.data_memory[3] = 8'hDD;

        $display("Test program loaded from hex/test.hex");
        $display("Data memory initialized\n");
    end

    // Assertions for verification (Compatible with Icarus Verilog)
    always @(posedge clk) begin
        if (!rst) begin
            if (dut.regfile.registers[0] != 64'b0) begin
                $error("ASSERTION FAILED: x0 is not zero!");
            end
        end
    end

    // Check for proper forwarding
    logic [63:0] prev_alu_result;
    always_ff @(posedge clk) begin
        prev_alu_result <= dut.alu_result;
    end

    // Generate waveform dump
    initial begin
        $dumpfile("processor_wave.vcd");
        $dumpvars(0, tb_processor);
    end

endmodule
