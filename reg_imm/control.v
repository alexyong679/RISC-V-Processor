`timescale 1ns/1ps
`default_nettype none
module control (
    input wire      [6:0] opcode,     // instr[6:0]
    input wire      [2:0] funct3,     // instr[14:12]
    input wire            funct7_5,   // instr[30]
    output reg       reg_we,     // register write enable
    output reg       alu_src,    // 0 = rd2, 1 = imm
    output reg [3:0] alu_ctrl    // goes to the ALU
);

    always @(*) begin
        
        reg_we = 0;
        alu_ctrl = 4'b0;
        alu_src = 0;


        case(opcode)
            7'b0110011: begin
                reg_we = 1;
                alu_src = 0;
                alu_ctrl = {funct7_5, funct3};
            end
            7'b0010011: begin
                reg_we = 1;
                alu_src = 1;
                alu_ctrl = (funct3 == 3'b101) ? {funct7_5, funct3} : {1'b0, funct3};
            end
        endcase


    

    end

endmodule