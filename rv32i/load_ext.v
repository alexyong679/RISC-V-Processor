`timescale 1ns/1ps
`default_nettype none
module load_ext (
    input  wire [31:0] word,   
    input  wire [1:0]  offset,  
    input  wire [2:0]  funct3,
    output reg  [31:0] data
);
   
    wire [7:0]  b = word[offset*8 +: 8];
    wire [15:0] h = word[offset[1]*16 +: 16];   //halves sit at offset 0 or 2

    always @(*) begin
        case (funct3)
            3'b000: data = { {24{b[7]}},  b };   //lb
            3'b001: data = { {16{h[15]}}, h };   //lh
            3'b010: data = word;                 //lw
            3'b100: data = { 24'b0, b };         //lbu
            3'b101: data = { 16'b0, h };         //lhu
            default: data = word;
        endcase
    end
endmodule