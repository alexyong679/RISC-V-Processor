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
            7'b1100011: begin
                imm = {{19{instr[31]}}, instr[31], instr[7], instr[30:25], instr[11:8], 1'b0};
            end
            7'b1101111: imm = {{11{instr[31]}}, instr[31], instr[19:12], instr[20], instr[30:21], 1'b0};
            7'b1100111: imm = {{20{instr[31]}}, instr[31:20]};
            7'b0110111, 7'b0010111: imm = {instr[31:12], 12'b0};
            default: imm = 32'b0;
        endcase
    end
endmodule