`timescale 1ns/1ps
`default_nettype none
module upper_top (
    input wire clk,
    input wire rst
);
    wire [31:0] pc, pc_next, instr;
    wire [31:0] rd1, rd2, imm, alu_b, alu_result;
    wire [31:0] mem_rdata, wb_data;
    wire        reg_we, alu_src, mem_we, mem_to_reg;
    wire [3:0]  alu_ctrl;
    wire        branch, jump, jalr, lui, auipc;
    wire [2:0]  funct3 = instr[14:12];

    wire [31:0] pc_plus4    = pc + 32'd4;
    wire [31:0] pc_target   = pc + imm;
    wire [31:0] jalr_target = alu_result & ~32'd1;

    reg cond;
    always @(*) begin
        case (funct3)
            3'b000: cond = (rd1 == rd2);                     // beq
            3'b001: cond = (rd1 != rd2);                     // bne
            3'b100: cond = ($signed(rd1) <  $signed(rd2));   // blt
            3'b101: cond = ($signed(rd1) >= $signed(rd2));   // bge
            3'b110: cond = (rd1 <  rd2);                     // bltu
            3'b111: cond = (rd1 >= rd2);                     // bgeu
            default: cond = 1'b0;
        endcase
    end
    wire take_branch = branch & cond;

    assign alu_b = alu_src ? imm : rd2;

    assign pc_next = jalr                 ? jalr_target :
                     (jump | take_branch) ? pc_target   :
                                            pc_plus4;

    assign wb_data = (jump | jalr) ? pc_plus4  :
                     lui           ? imm       :
                     auipc         ? pc_target :
                     mem_to_reg    ? mem_rdata :
                                     alu_result;

    pc u_pc(
        .clk(clk),
        .rst(rst),
        .pc_next(pc_next),
        .pc(pc)
    );

    imem u_imem(
        .addr(pc),
        .instr(instr)
    );

    control u_control(
        .opcode(instr[6:0]),
        .funct3(instr[14:12]),
        .funct7_5(instr[30]),
        .reg_we(reg_we),
        .alu_src(alu_src),
        .alu_ctrl(alu_ctrl),
        .mem_we(mem_we),
        .mem_to_reg(mem_to_reg),
        .branch(branch),
        .jump(jump),
        .jalr(jalr),
        .lui(lui),
        .auipc(auipc)
    );

    imm_gen u_imm_gen(
        .instr(instr),
        .imm(imm)
    );

    regfile u_regfile(
        .clk(clk),
        .rst(rst),
        .we(reg_we),
        .rs1(instr[19:15]),
        .rs2(instr[24:20]),
        .rd(instr[11:7]),
        .wd(wb_data),
        .rd1(rd1),
        .rd2(rd2)
    );

    alu u_alu(
        .a(rd1),
        .b(alu_b),
        .alu_ctrl(alu_ctrl),
        .result(alu_result)
    );

    dmem u_dmem(
        .clk(clk),
        .we(mem_we),
        .addr(alu_result),
        .wd(rd2),
        .rd(mem_rdata)
    );
endmodule