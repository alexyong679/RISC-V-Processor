`timescale 1ns/1ps
`default_nettype none
module itype_tb;
    reg clk, rst;
    itype_top dut (.clk(clk), .rst(rst));

    always #5 clk = ~clk;   // 10 ns per cycle

    
    task check(input [31:0] got, input [31:0] exp, input [8*8-1:0] name);
        if (got !== exp) $display("FAIL %0s: got %h, expected %h", name, got, exp);
        else             $display("PASS %0s", name);
    endtask

    initial begin
        $dumpfile("wave.vcd");
        $dumpvars(0, itype_tb);
        clk = 0; rst = 1;
        #12 rst = 0;
        #50;                 

        
        check(dut.u_regfile.regs[0], 32'd0,        "x0");
        check(dut.u_regfile.regs[1], 32'd10,       "x1 addi");
        check(dut.u_regfile.regs[2], 32'hFFFFFFFB, "x2 addi");
        check(dut.u_regfile.regs[3], 32'd5,        "x3 add");
        check(dut.u_regfile.regs[4], 32'd2,        "x4 andi");
        check(dut.u_regfile.regs[5], 32'hFFFFFFFD, "x5 srai");
        $display("done");
        $finish;
    end
endmodule