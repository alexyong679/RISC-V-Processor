`timescale 1ns/1ps
`default_nettype none
module control (
    input  wire [6:0] opcode,
    input  wire [2:0] funct3,
    input  wire       funct7_5,
    output reg        reg_we,
    output reg        alu_src,
    output reg  [3:0] alu_ctrl,
    output reg        mem_we,
    output reg        mem_to_reg,
    output reg        branch,
    output reg        jump,     
    output reg        jalr,     
    output reg        lui,    
    output reg        auipc 
);
    always @(*) begin
        
        reg_we = 0; alu_src = 0; alu_ctrl = 4'b0000;
        mem_we = 0; mem_to_reg = 0; branch = 0;
        jump = 0; jalr = 0;
        lui = 0; auipc = 0;

        case (opcode)
           7'b0000011: begin
                reg_we=1;alu_src=1; mem_to_reg=1; alu_ctrl=4'b0000;
            end
            7'b0100011: begin
                alu_src=1; mem_we = 1; alu_ctrl=4'b0000;
            end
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
            7'b1100011: begin
                branch=1; 
                alu_ctrl = 4'b1000;
            end

            7'b1101111: begin   
                reg_we = 1;
                jump = 1;
            end
            7'b1100111: begin   
                reg_we = 1;
                alu_src = 1;
                alu_ctrl = 4'b0000;
                jalr = 1;
            end
            7'b0110111: begin   //lui
                reg_we =1;
                lui = 1;
            end
            7'b0010111: begin   //auipc
                reg_we = 1;
                auipc = 1;
            end
        endcase
    end
endmodule