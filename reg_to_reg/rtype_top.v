module rtype_top (
    input clk,
    input rst
);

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

    //Control
    control u_control (
        .opcode   (instr[6:0]),
        .funct3   (instr[14:12]),
        .funct7_5 (instr[30]),
        .reg_we   (reg_we),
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

    //ALU
    alu u_alu (
        // TODO: all 4 ports yourself
        .a(rd1),
        .b(rd2),
        .alu_ctrl(alu_result),
        .result(result)
    );

endmodule