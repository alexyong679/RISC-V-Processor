`timescale 1ns/1ps
`default_nettype none
module imm_gen (
    input  wire [31:0] instr,
    output wire [31:0] imm
);
    assign imm = {{20{instr[31]}}, instr[31:20]};

endmodule 