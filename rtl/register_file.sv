// register_file.sv - 64-bit register file with 32 registers
module register_file (
    input  logic        clk,
    input  logic        rst,
    input  logic [4:0]  rs1_addr,
    input  logic [4:0]  rs2_addr,
    input  logic [4:0]  rd_addr,
    input  logic [63:0] rd_data,
    input  logic        reg_write,
    output logic [63:0] rs1_data,
    output logic [63:0] rs2_data
);

    logic [63:0] registers [31:0];

    // Read operations (combinational)
    assign rs1_data = (rs1_addr == 5'b0) ? 64'b0 : registers[rs1_addr];
    assign rs2_data = (rs2_addr == 5'b0) ? 64'b0 : registers[rs2_addr];

    // Write operation (sequential)
    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            for (int i = 0; i < 32; i++) begin
                registers[i] <= 64'b0;
            end
        end else if (reg_write && (rd_addr != 5'b0)) begin
            registers[rd_addr] <= rd_data;
        end
    end

endmodule
