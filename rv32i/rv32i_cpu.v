`timescale 1ns/1ps
`default_nettype none
module rv32i_cpu (
    input wire clk,
    input wire rst
);
    wire [31:0] pc, pc_next, instr;
    wire [31:0] rd1, rd2, imm, alu_b, alu_result;
    wire [31:0] mem_rdata, load_data;
    reg  [31:0] wb_data;
    wire [3:0]  alu_ctrl;
    wire [2:0]  wb_sel;
    wire        reg_we, alu_src, mem_we;
    wire        branch, jump, jalr, take_branch;
    wire [2:0]  funct3 = instr[14:12];

    wire [31:0] pc_plus4    = pc + 32'd4;
    wire [31:0] pc_target   = pc + imm;             
    wire [31:0] jalr_target = alu_result & ~32'd1;

    assign alu_b = alu_src ? imm : rd2;

    assign pc_next = jalr                 ? jalr_target :
                     (jump | take_branch) ? pc_target   :
                                            pc_plus4;

    always @(*) begin
        case (wb_sel)
            3'd0:    wb_data = alu_result;  // ALU
            3'd1:    wb_data = load_data;   // loads
            3'd2:    wb_data = pc_plus4;    // jal / jalr
            3'd3:    wb_data = imm;         // lui
            3'd4:    wb_data = pc_target;   // auipc
            default: wb_data = alu_result;
        endcase
    end

    pc u_pc(.clk(clk), .rst(rst), .pc_next(pc_next), .pc(pc));

    imem u_imem(.addr(pc), .instr(instr));

    control u_control(
        .opcode(instr[6:0]), .funct3(funct3), .funct7_5(instr[30]),
        .reg_we(reg_we), .alu_src(alu_src), .alu_ctrl(alu_ctrl),
        .mem_we(mem_we), .wb_sel(wb_sel),
        .branch(branch), .jump(jump), .jalr(jalr)
    );

    imm_gen u_imm_gen(.instr(instr), .imm(imm));

    regfile u_regfile(
        .clk(clk), .rst(rst), .we(reg_we),
        .rs1(instr[19:15]), .rs2(instr[24:20]), .rd(instr[11:7]),
        .wd(wb_data), .rd1(rd1), .rd2(rd2)
    );

    alu u_alu(.a(rd1), .b(alu_b), .alu_ctrl(alu_ctrl), .result(alu_result));

    branch_unit u_branch_unit(
        .rd1(rd1), .rd2(rd2), .funct3(funct3),
        .branch(branch), .take_branch(take_branch)
    );

    dmem u_dmem(
        .clk(clk), .we(mem_we), .funct3(funct3),
        .addr(alu_result), .wd(rd2), .rd(mem_rdata)
    );

    load_ext u_load_ext(
        .word(mem_rdata), .offset(alu_result[1:0]),
        .funct3(funct3), .data(load_data)
    );
endmodule