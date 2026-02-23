// alu.sv - 64-bit ALU with Zba extension support
module alu (
    input  logic [63:0] operand_a,
    input  logic [63:0] operand_b,
    input  logic [4:0]  alu_control,
    output logic [63:0] alu_result,
    output logic        zero_flag
);

    // ALU operation codes
    typedef enum logic [4:0] {
        ALU_ADD    = 5'b00000,
        ALU_SUB    = 5'b00001,
        ALU_AND    = 5'b00010,
        ALU_OR     = 5'b00011,
        ALU_XOR    = 5'b00100,
        ALU_SLL    = 5'b00101,
        ALU_SRL    = 5'b00110,
        ALU_SRA    = 5'b00111,
        ALU_SLT    = 5'b01000,
        ALU_SLTU   = 5'b01001,
        ALU_ADDW   = 5'b01010,
        ALU_SUBW   = 5'b01011,
        ALU_SLLW   = 5'b01100,
        ALU_SRLW   = 5'b01101,
        ALU_SRAW   = 5'b01110,
        ALU_SH1ADD = 5'b01111,
        ALU_SH2ADD = 5'b10000,
        ALU_SH3ADD = 5'b10001,
        ALU_ADDUW  = 5'b10010
    } alu_op_t;

    logic [63:0] result;
    logic [31:0] word_result;
    logic signed [63:0] signed_a, signed_b;

    assign signed_a = signed'(operand_a);
    assign signed_b = signed'(operand_b);

    always_comb begin
        result = 64'b0;

        case (alu_control)
            ALU_ADD: begin
                result = operand_a + operand_b;
            end

            ALU_SUB: begin
                result = operand_a - operand_b;
            end

            ALU_AND: begin
                result = operand_a & operand_b;
            end

            ALU_OR: begin
                result = operand_a | operand_b;
            end

            ALU_XOR: begin
                result = operand_a ^ operand_b;
            end

            ALU_SLL: begin
                result = operand_a << operand_b[5:0];
            end

            ALU_SRL: begin
                result = operand_a >> operand_b[5:0];
            end

            ALU_SRA: begin
                result = signed_a >>> operand_b[5:0];
            end

            ALU_SLT: begin
                result = (signed_a < signed_b) ? 64'b1 : 64'b0;
            end

            ALU_SLTU: begin
                result = (operand_a < operand_b) ? 64'b1 : 64'b0;
            end

            ALU_ADDW: begin
                word_result = operand_a[31:0] + operand_b[31:0];
                result = {{32{word_result[31]}}, word_result};
            end

            ALU_SUBW: begin
                word_result = operand_a[31:0] - operand_b[31:0];
                result = {{32{word_result[31]}}, word_result};
            end

            ALU_SLLW: begin
                word_result = operand_a[31:0] << operand_b[4:0];
                result = {{32{word_result[31]}}, word_result};
            end

            ALU_SRLW: begin
                word_result = operand_a[31:0] >> operand_b[4:0];
                result = {{32{word_result[31]}}, word_result};
            end

            ALU_SRAW: begin
                word_result = $signed(operand_a[31:0]) >>> operand_b[4:0];
                result = {{32{word_result[31]}}, word_result};
            end

            // Zba Extension Instructions
            ALU_SH1ADD: begin
                result = operand_b + (operand_a << 1);
            end

            ALU_SH2ADD: begin
                result = operand_b + (operand_a << 2);
            end

            ALU_SH3ADD: begin
                result = operand_b + (operand_a << 3);
            end

            ALU_ADDUW: begin
                result = operand_b + {32'b0, operand_a[31:0]};
            end

            default: result = 64'b0;
        endcase
    end

    assign alu_result = result;
    assign zero_flag = (result == 64'b0);

endmodule
