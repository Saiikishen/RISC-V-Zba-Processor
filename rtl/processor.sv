// processor.sv - Top-level 5-stage pipelined RISC-V processor
module processor (
    input  logic        clk,
    input  logic        rst
);

    // ===== IF Stage Signals =====
    logic [63:0] pc, pc_next, pc_plus4;
    logic [31:0] instruction;

    // ===== IF/ID Pipeline Register =====
    logic [63:0] if_id_pc, if_id_pc_plus4;
    logic [31:0] if_id_instruction;

    // ===== ID Stage Signals =====
    logic [6:0]  opcode;
    logic [4:0]  rd, rs1, rs2;
    logic [2:0]  funct3;
    logic [6:0]  funct7;
    logic [63:0] imm_ext;
    logic [63:0] rs1_data, rs2_data;

    // Control signals
    logic        reg_write, mem_read, mem_write, branch, jump, alu_src;
    logic [1:0]  result_src;
    logic [4:0]  alu_control;
    logic [2:0]  imm_src;

    // ===== ID/EX Pipeline Register =====
    logic [63:0] id_ex_pc, id_ex_rs1_data, id_ex_rs2_data, id_ex_imm;
    logic [4:0]  id_ex_rs1, id_ex_rs2, id_ex_rd;
    logic [2:0]  id_ex_funct3;
    logic        id_ex_reg_write, id_ex_mem_read, id_ex_mem_write;
    logic        id_ex_branch, id_ex_jump, id_ex_alu_src;
    logic [1:0]  id_ex_result_src;
    logic [4:0]  id_ex_alu_control;

    // ===== EX Stage Signals =====
    logic [63:0] alu_operand_a, alu_operand_b;
    logic [63:0] alu_result;
    logic        zero_flag;
    logic [63:0] branch_target;
    logic        branch_taken;

    // Forwarding signals
    logic [1:0]  forward_a, forward_b;
    logic [63:0] forward_data_a, forward_data_b;

    // ===== EX/MEM Pipeline Register =====
    logic [63:0] ex_mem_alu_result, ex_mem_rs2_data, ex_mem_pc;
    logic [4:0]  ex_mem_rd;
    logic [2:0]  ex_mem_funct3;
    logic        ex_mem_reg_write, ex_mem_mem_read, ex_mem_mem_write;
    logic [1:0]  ex_mem_result_src;

    // ===== MEM Stage Signals =====
    logic [63:0] mem_read_data;
    logic [63:0] mem_write_data_formatted;

    // ===== MEM/WB Pipeline Register =====
    logic [63:0] mem_wb_alu_result, mem_wb_mem_data, mem_wb_pc;
    logic [4:0]  mem_wb_rd;
    logic        mem_wb_reg_write;
    logic [1:0]  mem_wb_result_src;

    // ===== WB Stage Signals =====
    logic [63:0] write_back_data;

    // ===== Hazard Unit Signals =====
    logic        stall, flush;

    // ===== Memory Arrays =====
    logic [31:0] instruction_memory [0:4095];
    logic [7:0]  data_memory [0:8191];

    // ===== Instruction Decode =====
    assign opcode = if_id_instruction[6:0];
    assign rd     = if_id_instruction[11:7];
    assign funct3 = if_id_instruction[14:12];
    assign rs1    = if_id_instruction[19:15];
    assign rs2    = if_id_instruction[24:20];
    assign funct7 = if_id_instruction[31:25];

    // ===== Immediate Generation =====
    always_comb begin
        case (imm_src)
            3'b000: imm_ext = {{52{if_id_instruction[31]}}, if_id_instruction[31:20]}; // I-type
            3'b001: imm_ext = {{52{if_id_instruction[31]}}, if_id_instruction[31:25], if_id_instruction[11:7]}; // S-type
            3'b010: imm_ext = {{51{if_id_instruction[31]}}, if_id_instruction[31], if_id_instruction[7], if_id_instruction[30:25], if_id_instruction[11:8], 1'b0}; // B-type
            3'b011: imm_ext = {{43{if_id_instruction[31]}}, if_id_instruction[31], if_id_instruction[19:12], if_id_instruction[20], if_id_instruction[30:21], 1'b0}; // J-type
            3'b100: imm_ext = {if_id_instruction[31:12], 44'b0}; // U-type
            default: imm_ext = 64'b0;
        endcase
    end

    // ===== Control Unit =====
    control_unit ctrl (
        .opcode(opcode),
        .funct3(funct3),
        .funct7(funct7),
        .reg_write(reg_write),
        .mem_read(mem_read),
        .mem_write(mem_write),
        .branch(branch),
        .jump(jump),
        .alu_src(alu_src),
        .result_src(result_src),
        .alu_control(alu_control),
        .imm_src(imm_src)
    );

    // ===== Register File =====
    register_file regfile (
        .clk(clk),
        .rst(rst),
        .rs1_addr(rs1),
        .rs2_addr(rs2),
        .rd_addr(mem_wb_rd),
        .rd_data(write_back_data),
        .reg_write(mem_wb_reg_write),
        .rs1_data(rs1_data),
        .rs2_data(rs2_data)
    );

    // ===== Hazard Unit =====
    hazard_unit hazard (
        .id_ex_rs1(id_ex_rs1),
        .id_ex_rs2(id_ex_rs2),
        .ex_mem_rd(ex_mem_rd),
        .mem_wb_rd(mem_wb_rd),
        .if_id_rs1(rs1),
        .if_id_rs2(rs2),
        .id_ex_rd(id_ex_rd),
        .ex_mem_reg_write(ex_mem_reg_write),
        .mem_wb_reg_write(mem_wb_reg_write),
        .id_ex_mem_read(id_ex_mem_read),
        .branch_taken(branch_taken),
        .forward_a(forward_a),
        .forward_b(forward_b),
        .stall(stall),
        .flush(flush)
    );

    // ===== ALU =====
    alu main_alu (
        .operand_a(alu_operand_a),
        .operand_b(alu_operand_b),
        .alu_control(id_ex_alu_control),
        .alu_result(alu_result),
        .zero_flag(zero_flag)
    );

    // ===== Forwarding Muxes =====
    always_comb begin
        case (forward_a)
            2'b00: forward_data_a = id_ex_rs1_data;
            2'b01: forward_data_a = write_back_data;
            2'b10: forward_data_a = ex_mem_alu_result;
            default: forward_data_a = id_ex_rs1_data;
        endcase

        case (forward_b)
            2'b00: forward_data_b = id_ex_rs2_data;
            2'b01: forward_data_b = write_back_data;
            2'b10: forward_data_b = ex_mem_alu_result;
            default: forward_data_b = id_ex_rs2_data;
        endcase
    end

    // ALU operand selection
    assign alu_operand_a = (id_ex_alu_control == 5'b00000 && id_ex_result_src == 2'b00 && opcode == 7'b0010111) ? id_ex_pc : forward_data_a; // AUIPC uses PC
    assign alu_operand_b = id_ex_alu_src ? id_ex_imm : forward_data_b;

    // ===== Branch Logic =====
    assign branch_target = id_ex_pc + id_ex_imm;

    always_comb begin
        branch_taken = 1'b0;

        if (id_ex_branch) begin
            case (id_ex_funct3)
                3'b000: branch_taken = zero_flag;           // BEQ
                3'b001: branch_taken = ~zero_flag;          // BNE
                3'b100: branch_taken = alu_result[0];       // BLT
                3'b101: branch_taken = ~alu_result[0];      // BGE
                3'b110: branch_taken = alu_result[0];       // BLTU
                3'b111: branch_taken = ~alu_result[0];      // BGEU
                default: branch_taken = 1'b0;
            endcase
        end else if (id_ex_jump) begin
            branch_taken = 1'b1;
        end
    end

    // ===== PC Logic =====
    assign pc_plus4 = pc + 64'd4;

    always_comb begin
        if (branch_taken) begin
            pc_next = branch_target;
        end else begin
            pc_next = pc_plus4;
        end
    end

    // ===== IF Stage =====
    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            pc <= 64'b0;
        end else if (!stall) begin
            pc <= pc_next;
        end
    end

    // Instruction memory read
    assign instruction = instruction_memory[pc[13:2]];

    // ===== IF/ID Pipeline Register =====
    always_ff @(posedge clk or posedge rst) begin
        if (rst || flush) begin
            if_id_pc <= 64'b0;
            if_id_pc_plus4 <= 64'b0;
            if_id_instruction <= 32'b0;
        end else if (!stall) begin
            if_id_pc <= pc;
            if_id_pc_plus4 <= pc_plus4;
            if_id_instruction <= instruction;
        end
    end

    // ===== ID/EX Pipeline Register =====
    always_ff @(posedge clk or posedge rst) begin
        if (rst || flush || stall) begin
            id_ex_pc <= 64'b0;
            id_ex_rs1_data <= 64'b0;
            id_ex_rs2_data <= 64'b0;
            id_ex_imm <= 64'b0;
            id_ex_rs1 <= 5'b0;
            id_ex_rs2 <= 5'b0;
            id_ex_rd <= 5'b0;
            id_ex_funct3 <= 3'b0;
            id_ex_reg_write <= 1'b0;
            id_ex_mem_read <= 1'b0;
            id_ex_mem_write <= 1'b0;
            id_ex_branch <= 1'b0;
            id_ex_jump <= 1'b0;
            id_ex_alu_src <= 1'b0;
            id_ex_result_src <= 2'b0;
            id_ex_alu_control <= 5'b0;
        end else begin
            id_ex_pc <= if_id_pc;
            id_ex_rs1_data <= rs1_data;
            id_ex_rs2_data <= rs2_data;
            id_ex_imm <= imm_ext;
            id_ex_rs1 <= rs1;
            id_ex_rs2 <= rs2;
            id_ex_rd <= rd;
            id_ex_funct3 <= funct3;
            id_ex_reg_write <= reg_write;
            id_ex_mem_read <= mem_read;
            id_ex_mem_write <= mem_write;
            id_ex_branch <= branch;
            id_ex_jump <= jump;
            id_ex_alu_src <= alu_src;
            id_ex_result_src <= result_src;
            id_ex_alu_control <= alu_control;
        end
    end

    // ===== EX/MEM Pipeline Register =====
    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            ex_mem_alu_result <= 64'b0;
            ex_mem_rs2_data <= 64'b0;
            ex_mem_pc <= 64'b0;
            ex_mem_rd <= 5'b0;
            ex_mem_funct3 <= 3'b0;
            ex_mem_reg_write <= 1'b0;
            ex_mem_mem_read <= 1'b0;
            ex_mem_mem_write <= 1'b0;
            ex_mem_result_src <= 2'b0;
        end else begin
            ex_mem_alu_result <= alu_result;
            ex_mem_rs2_data <= forward_data_b;
            ex_mem_pc <= id_ex_pc + 64'd4;
            ex_mem_rd <= id_ex_rd;
            ex_mem_funct3 <= id_ex_funct3;
            ex_mem_reg_write <= id_ex_reg_write;
            ex_mem_mem_read <= id_ex_mem_read;
            ex_mem_mem_write <= id_ex_mem_write;
            ex_mem_result_src <= id_ex_result_src;
        end
    end

    // ===== MEM Stage - Data Memory =====
    always_comb begin
        // Format write data based on funct3
        case (ex_mem_funct3[1:0])
            2'b00: mem_write_data_formatted = {56'b0, ex_mem_rs2_data[7:0]};   // SB
            2'b01: mem_write_data_formatted = {48'b0, ex_mem_rs2_data[15:0]};  // SH
            2'b10: mem_write_data_formatted = {32'b0, ex_mem_rs2_data[31:0]};  // SW
            2'b11: mem_write_data_formatted = ex_mem_rs2_data;                  // SD
        endcase
    end

    // Data memory write
    always_ff @(posedge clk) begin
        if (ex_mem_mem_write) begin
            case (ex_mem_funct3[1:0])
                2'b00: data_memory[ex_mem_alu_result[12:0]] <= ex_mem_rs2_data[7:0];  // SB
                2'b01: begin  // SH
                    data_memory[ex_mem_alu_result[12:0]] <= ex_mem_rs2_data[7:0];
                    data_memory[ex_mem_alu_result[12:0] + 1] <= ex_mem_rs2_data[15:8];
                end
                2'b10: begin  // SW
                    data_memory[ex_mem_alu_result[12:0]] <= ex_mem_rs2_data[7:0];
                    data_memory[ex_mem_alu_result[12:0] + 1] <= ex_mem_rs2_data[15:8];
                    data_memory[ex_mem_alu_result[12:0] + 2] <= ex_mem_rs2_data[23:16];
                    data_memory[ex_mem_alu_result[12:0] + 3] <= ex_mem_rs2_data[31:24];
                end
                2'b11: begin  // SD
                    data_memory[ex_mem_alu_result[12:0]] <= ex_mem_rs2_data[7:0];
                    data_memory[ex_mem_alu_result[12:0] + 1] <= ex_mem_rs2_data[15:8];
                    data_memory[ex_mem_alu_result[12:0] + 2] <= ex_mem_rs2_data[23:16];
                    data_memory[ex_mem_alu_result[12:0] + 3] <= ex_mem_rs2_data[31:24];
                    data_memory[ex_mem_alu_result[12:0] + 4] <= ex_mem_rs2_data[39:32];
                    data_memory[ex_mem_alu_result[12:0] + 5] <= ex_mem_rs2_data[47:40];
                    data_memory[ex_mem_alu_result[12:0] + 6] <= ex_mem_rs2_data[55:48];
                    data_memory[ex_mem_alu_result[12:0] + 7] <= ex_mem_rs2_data[63:56];
                end
            endcase
        end
    end

    // Data memory read
    always_comb begin
        logic [63:0] raw_data;
        raw_data = {data_memory[ex_mem_alu_result[12:0] + 7],
                    data_memory[ex_mem_alu_result[12:0] + 6],
                    data_memory[ex_mem_alu_result[12:0] + 5],
                    data_memory[ex_mem_alu_result[12:0] + 4],
                    data_memory[ex_mem_alu_result[12:0] + 3],
                    data_memory[ex_mem_alu_result[12:0] + 2],
                    data_memory[ex_mem_alu_result[12:0] + 1],
                    data_memory[ex_mem_alu_result[12:0]]};

        case (ex_mem_funct3)
            3'b000: mem_read_data = {{56{raw_data[7]}}, raw_data[7:0]};    // LB
            3'b001: mem_read_data = {{48{raw_data[15]}}, raw_data[15:0]};  // LH
            3'b010: mem_read_data = {{32{raw_data[31]}}, raw_data[31:0]};  // LW
            3'b011: mem_read_data = raw_data;                               // LD
            3'b100: mem_read_data = {56'b0, raw_data[7:0]};                 // LBU
            3'b101: mem_read_data = {48'b0, raw_data[15:0]};                // LHU
            3'b110: mem_read_data = {32'b0, raw_data[31:0]};                // LWU
            default: mem_read_data = raw_data;
        endcase
    end

    // ===== MEM/WB Pipeline Register =====
    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            mem_wb_alu_result <= 64'b0;
            mem_wb_mem_data <= 64'b0;
            mem_wb_pc <= 64'b0;
            mem_wb_rd <= 5'b0;
            mem_wb_reg_write <= 1'b0;
            mem_wb_result_src <= 2'b0;
        end else begin
            mem_wb_alu_result <= ex_mem_alu_result;
            mem_wb_mem_data <= mem_read_data;
            mem_wb_pc <= ex_mem_pc;
            mem_wb_rd <= ex_mem_rd;
            mem_wb_reg_write <= ex_mem_reg_write;
            mem_wb_result_src <= ex_mem_result_src;
        end
    end

    // ===== WB Stage =====
    always_comb begin
        case (mem_wb_result_src)
            2'b00: write_back_data = mem_wb_alu_result;  // ALU result
            2'b01: write_back_data = mem_wb_mem_data;     // Memory data
            2'b10: write_back_data = mem_wb_pc;           // PC + 4
            2'b11: write_back_data = mem_wb_alu_result;   // Immediate (for LUI)
            default: write_back_data = mem_wb_alu_result;
        endcase
    end

endmodule
