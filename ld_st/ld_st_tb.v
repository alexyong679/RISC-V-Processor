`timescale 1ns/1ps
`default_nettype none
module ld_st_tb;
    reg clk = 0, rst = 1;
    always #5 clk = ~clk;          // 10 ns clock

    ldst_top dut(.clk(clk), .rst(rst));

    task check(input [31:0] got, input [31:0] exp, input [8*8-1:0] name);
        if (got !== exp) $display("FAIL %0s: got %h, expected %h", name, got, exp);
        else             $display("PASS %0s", name);
    endtask

    initial begin
        $dumpfile("wave.vcd");
        $dumpvars(0, ld_st_tb);
        #12 rst = 0;
        #40;
        check(dut.u_regfile.regs[0], 32'd0,  "x0");
        check(dut.u_regfile.regs[2], 32'd16, "x2");
        check(dut.u_regfile.regs[3], 32'd42, "x3");
        check(dut.u_regfile.regs[5], 32'd42, "x5");
        check(dut.u_dmem.mem[6],     32'd42, "mem24");
        $finish;
    end
endmodule