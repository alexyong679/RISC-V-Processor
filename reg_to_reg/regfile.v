`timescale 1ns/1ps
module regfile (
    input               clk,
    input               rst,
    input               we,
    input       [4:0]   rs1,
    input       [4:0]   rs2,
    input       [4:0]   rd,
    input       [31:0]  wd,
    output      [31:0]  rd1,
    output      [31:0]  rd2
);

    reg [31:0] regs[0:31];

    integer i;
    
    always @ (posedge clk or posedge rst) begin
        if (rst) begin
            for (i=0; i<32; i=i+1) begin
                regs[i] <= 32'b0;
            end
        end
        else begin
            if (we && rd!=0) begin
                regs[rd] <= wd;
                    
            end
        end
    end

    assign rd1 = (rs1==5'd0)? 32'b0: regs[rs1];
    assign rd2 = (rs2==5'd0)? 32'b0: regs[rs2];

endmodule