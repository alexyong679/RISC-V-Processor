`timescale 1ns/1ps
`default_nettype none
module imm_gen (
    input  wire [31:0] instr,
    output reg  [31:0] imm
);
    always @(*) begin
        case (instr[6:0])
            7'b0010011: imm = {{20{instr[31]}}, instr[31:20]};
            7'b0000011: imm = {{20{instr[31]}}, instr[31:20]};
            7'b0100011: imm = {{20{instr[31]}}, instr[31:25], instr[11:7]};
            default: imm = 32'b0;
        endcase
    end
endmodule