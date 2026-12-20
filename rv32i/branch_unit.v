`timescale 1ns/1ps
`default_nettype none
module branch_unit (
    input  wire [31:0] rd1,
    input  wire [31:0] rd2,
    input  wire [2:0]  funct3,
    input  wire        branch,
    output wire        take_branch
);
    reg cond;
    always @(*) begin
        case (funct3)
            3'b000: cond = (rd1 == rd2);                     //beq
            3'b001: cond = (rd1 != rd2);                     //bne
            3'b100: cond = ($signed(rd1) <  $signed(rd2));   //blt
            3'b101: cond = ($signed(rd1) >= $signed(rd2));   //bge
            3'b110: cond = (rd1 <  rd2);                     //bltu
            3'b111: cond = (rd1 >= rd2);                     //bgeu
            default: cond = 1'b0;
        endcase
    end

    assign take_branch = branch & cond;
endmodule