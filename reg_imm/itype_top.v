`timescale 1ns/1ps
`default_nettype none
module itype_top (
    input wire clk,
    input wire rst
);
    
    wire        alu_src;      
    wire [31:0] imm;          
    wire [31:0] alu_b;        
    wire [31:0] pc, pc_next, instr;
    wire [31:0] rd1, rd2, alu_result;
    wire        reg_we;
    wire [3:0]  alu_ctrl;

    //Next PC
    assign pc_next = pc + 32'd4;

    //PC register
    pc u_pc (
        .clk     (clk),
        .rst     (rst),
        .pc_next (pc_next),
        .pc      (pc)
    );

    //Instruction Memory
    imem u_imem (
        .addr  (pc),
        .instr (instr)
    );

    control u_control (
        .opcode   (instr[6:0]),
        .funct3   (instr[14:12]),
        .funct7_5 (instr[30]),
        .reg_we   (reg_we),
        .alu_src  (alu_src),
        .alu_ctrl (alu_ctrl)
    );

    //Register File
    regfile u_regfile (
        .clk (clk),
        .rst (rst),
        .we  (reg_we),
        .rs1 (instr[19:15]),
        .rs2 (instr[24:20]),
        .rd  (instr[11:7]),
        .wd  (alu_result),
        .rd1 (rd1),
        .rd2 (rd2)
    );

    imm_gen u_imm_gen (
        .instr (instr),
        .imm   (imm)
    );

    
    assign alu_b = alu_src?imm: rd2;

    alu u_alu (
        .a        (rd1),
        .b        (alu_b),
        .alu_ctrl (alu_ctrl),
        .result   (alu_result)
    );
endmodule