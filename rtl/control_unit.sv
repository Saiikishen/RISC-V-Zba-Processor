// control_unit.sv - Main control unit for instruction decode
module control_unit (
    input  logic [6:0]  opcode,
    input  logic [2:0]  funct3,
    input  logic [6:0]  funct7,
    output logic        reg_write,
    output logic        mem_read,
    output logic        mem_write,
    output logic        branch,
    output logic        jump,
    output logic        alu_src,
    output logic [1:0]  result_src,
    output logic [4:0]  alu_control,
    output logic [2:0]  imm_src
);

    // Opcodes
    localparam [6:0] OP_RTYPE   = 7'b0110011;
    localparam [6:0] OP_ITYPE   = 7'b0010011;
    localparam [6:0] OP_LOAD    = 7'b0000011;
    localparam [6:0] OP_STORE   = 7'b0100011;
    localparam [6:0] OP_BRANCH  = 7'b1100011;
    localparam [6:0] OP_JAL     = 7'b1101111;
    localparam [6:0] OP_JALR    = 7'b1100111;
    localparam [6:0] OP_LUI     = 7'b0110111;
    localparam [6:0] OP_AUIPC   = 7'b0010111;
    localparam [6:0] OP_RTYPE_W = 7'b0111011;
    localparam [6:0] OP_ITYPE_W = 7'b0011011;

    always_comb begin
        // Default values
        reg_write = 1'b0;
        mem_read = 1'b0;
        mem_write = 1'b0;
        branch = 1'b0;
        jump = 1'b0;
        alu_src = 1'b0;
        result_src = 2'b00;
        alu_control = 5'b00000;
        imm_src = 3'b000;

        case (opcode)
            OP_RTYPE: begin
                reg_write = 1'b1;
                alu_src = 1'b0;
                result_src = 2'b00;
                imm_src = 3'b000;

                // Check for Zba instructions
                if (funct7 == 7'b0010000) begin
                    case (funct3)
                        3'b010: alu_control = 5'b01111; // SH1ADD
                        3'b100: alu_control = 5'b10000; // SH2ADD
                        3'b110: alu_control = 5'b10001; // SH3ADD
                        3'b000: alu_control = 5'b10010; // ADD.UW
                        default: alu_control = 5'b00000;
                    endcase
                end else begin
                    case (funct3)
                        3'b000: alu_control = (funct7[5]) ? 5'b00001 : 5'b00000; // SUB : ADD
                        3'b001: alu_control = 5'b00101; // SLL
                        3'b010: alu_control = 5'b01000; // SLT
                        3'b011: alu_control = 5'b01001; // SLTU
                        3'b100: alu_control = 5'b00100; // XOR
                        3'b101: alu_control = (funct7[5]) ? 5'b00111 : 5'b00110; // SRA : SRL
                        3'b110: alu_control = 5'b00011; // OR
                        3'b111: alu_control = 5'b00010; // AND
                    endcase
                end
            end

            OP_ITYPE: begin
                reg_write = 1'b1;
                alu_src = 1'b1;
                result_src = 2'b00;
                imm_src = 3'b000; // I-type immediate

                case (funct3)
                    3'b000: alu_control = 5'b00000; // ADDI
                    3'b001: alu_control = 5'b00101; // SLLI
                    3'b010: alu_control = 5'b01000; // SLTI
                    3'b011: alu_control = 5'b01001; // SLTIU
                    3'b100: alu_control = 5'b00100; // XORI
                    3'b101: alu_control = (funct7[5]) ? 5'b00111 : 5'b00110; // SRAI : SRLI
                    3'b110: alu_control = 5'b00011; // ORI
                    3'b111: alu_control = 5'b00010; // ANDI
                endcase
            end

            OP_RTYPE_W: begin
                reg_write = 1'b1;
                alu_src = 1'b0;
                result_src = 2'b00;
                imm_src = 3'b000;

                case (funct3)
                    3'b000: alu_control = (funct7[5]) ? 5'b01011 : 5'b01010; // SUBW : ADDW
                    3'b001: alu_control = 5'b01100; // SLLW
                    3'b101: alu_control = (funct7[5]) ? 5'b01110 : 5'b01101; // SRAW : SRLW
                    default: alu_control = 5'b01010;
                endcase
            end

            OP_ITYPE_W: begin
                reg_write = 1'b1;
                alu_src = 1'b1;
                result_src = 2'b00;
                imm_src = 3'b000;

                case (funct3)
                    3'b000: alu_control = 5'b01010; // ADDIW
                    3'b001: alu_control = 5'b01100; // SLLIW
                    3'b101: alu_control = (funct7[5]) ? 5'b01110 : 5'b01101; // SRAIW : SRLIW
                    default: alu_control = 5'b01010;
                endcase
            end

            OP_LOAD: begin
                reg_write = 1'b1;
                mem_read = 1'b1;
                alu_src = 1'b1;
                result_src = 2'b01;
                alu_control = 5'b00000; // ADD for address calculation
                imm_src = 3'b000; // I-type immediate
            end

            OP_STORE: begin
                mem_write = 1'b1;
                alu_src = 1'b1;
                alu_control = 5'b00000; // ADD for address calculation
                imm_src = 3'b001; // S-type immediate
            end

            OP_BRANCH: begin
                branch = 1'b1;
                alu_src = 1'b0;
                imm_src = 3'b010; // B-type immediate

                case (funct3)
                    3'b000: alu_control = 5'b00001; // BEQ (SUB)
                    3'b001: alu_control = 5'b00001; // BNE (SUB)
                    3'b100: alu_control = 5'b01000; // BLT (SLT)
                    3'b101: alu_control = 5'b01000; // BGE (SLT)
                    3'b110: alu_control = 5'b01001; // BLTU (SLTU)
                    3'b111: alu_control = 5'b01001; // BGEU (SLTU)
                    default: alu_control = 5'b00001;
                endcase
            end

            OP_JAL: begin
                reg_write = 1'b1;
                jump = 1'b1;
                result_src = 2'b10; // PC + 4
                imm_src = 3'b011; // J-type immediate
            end

            OP_JALR: begin
                reg_write = 1'b1;
                jump = 1'b1;
                alu_src = 1'b1;
                result_src = 2'b10; // PC + 4
                alu_control = 5'b00000; // ADD for target calculation
                imm_src = 3'b000; // I-type immediate
            end

            OP_LUI: begin
                reg_write = 1'b1;
                result_src = 2'b11; // Immediate
                imm_src = 3'b100; // U-type immediate
            end

            OP_AUIPC: begin
                reg_write = 1'b1;
                alu_src = 1'b1;
                result_src = 2'b00; // ALU result
                alu_control = 5'b00000; // ADD
                imm_src = 3'b100; // U-type immediate
            end

            default: begin
                // Keep default values
            end
        endcase
    end

endmodule
