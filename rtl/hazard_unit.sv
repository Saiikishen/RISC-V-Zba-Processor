// hazard_unit.sv - Hazard detection and forwarding unit
module hazard_unit (
    // Inputs from pipeline registers
    input  logic [4:0]  id_ex_rs1,
    input  logic [4:0]  id_ex_rs2,
    input  logic [4:0]  ex_mem_rd,
    input  logic [4:0]  mem_wb_rd,
    input  logic [4:0]  if_id_rs1,
    input  logic [4:0]  if_id_rs2,
    input  logic [4:0]  id_ex_rd,

    // Control signals
    input  logic        ex_mem_reg_write,
    input  logic        mem_wb_reg_write,
    input  logic        id_ex_mem_read,
    input  logic        branch_taken,

    // Forwarding outputs
    output logic [1:0]  forward_a,
    output logic [1:0]  forward_b,

    // Stall signals
    output logic        stall,
    output logic        flush
);

    // Forwarding logic
    always_comb begin
        // Default: no forwarding
        forward_a = 2'b00;
        forward_b = 2'b00;

        // Forward from EX/MEM (priority)
        if (ex_mem_reg_write && (ex_mem_rd != 5'b0) && (ex_mem_rd == id_ex_rs1)) begin
            forward_a = 2'b10;
        end
        // Forward from MEM/WB
        else if (mem_wb_reg_write && (mem_wb_rd != 5'b0) && (mem_wb_rd == id_ex_rs1)) begin
            forward_a = 2'b01;
        end

        // Forward from EX/MEM (priority)
        if (ex_mem_reg_write && (ex_mem_rd != 5'b0) && (ex_mem_rd == id_ex_rs2)) begin
            forward_b = 2'b10;
        end
        // Forward from MEM/WB
        else if (mem_wb_reg_write && (mem_wb_rd != 5'b0) && (mem_wb_rd == id_ex_rs2)) begin
            forward_b = 2'b01;
        end
    end

    // Load-use hazard detection
    always_comb begin
        stall = 1'b0;

        if (id_ex_mem_read && (id_ex_rd != 5'b0)) begin
            if ((id_ex_rd == if_id_rs1) || (id_ex_rd == if_id_rs2)) begin
                stall = 1'b1;
            end
        end
    end

    // Flush pipeline on branch
    assign flush = branch_taken;

endmodule
