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
    output reg  [2:0] wb_sel,
    output reg        branch,
    output reg        jump,
    output reg        jalr
);
    localparam WB_ALU   = 3'd0;
    localparam WB_MEM   = 3'd1;
    localparam WB_PC4   = 3'd2;
    localparam WB_IMM   = 3'd3;
    localparam WB_PCIMM = 3'd4;

    always @(*) begin
        reg_we = 0; alu_src = 0; alu_ctrl = 4'b0000;
        mem_we = 0; wb_sel = WB_ALU;
        branch = 0; jump = 0; jalr = 0;

        case (opcode)
            7'b0110011: begin                 // R-type
                reg_we   = 1;
                alu_ctrl = {funct7_5, funct3};
            end
            7'b0010011: begin                 // I-type ALU
                reg_we   = 1;
                alu_src  = 1;
                alu_ctrl = (funct3 == 3'b101) ? {funct7_5, funct3} : {1'b0, funct3};
            end
            7'b0000011: begin                 // loads
                reg_we  = 1;
                alu_src = 1;
                wb_sel  = WB_MEM;
            end
            7'b0100011: begin                 // stores
                alu_src = 1;
                mem_we  = 1;
            end
            7'b1100011: begin                 // branches
                branch = 1;
            end
            7'b1101111: begin                 // jal
                reg_we = 1;
                jump   = 1;
                wb_sel = WB_PC4;
            end
            7'b1100111: begin                 // jalr
                reg_we  = 1;
                alu_src = 1;
                jalr    = 1;
                wb_sel  = WB_PC4;
            end
            7'b0110111: begin                 // lui
                reg_we = 1;
                wb_sel = WB_IMM;
            end
            7'b0010111: begin                 // auipc
                reg_we = 1;
                wb_sel = WB_PCIMM;
            end
            default: ;                        // fence/ecall/ebreak = NOP
        endcase
    end
endmodule