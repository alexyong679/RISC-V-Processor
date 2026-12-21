`timescale 1ns/1ps
`default_nettype none
module branch_tb;
    reg clk, rst;

    branch_top dut (
        .clk(clk),
        .rst(rst)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    initial begin
        $dumpfile("wave.vcd");
        $dumpvars(0, branch_tb);

       
        rst = 1;
        #20;
        rst = 0;

        
        repeat (15) @(posedge clk);
        #1;

        if (dut.u_regfile.regs[1] == 32'd3) $display("PASS x1 = 3");
        else $display("FAIL x1 = %0d (expected 3)", dut.u_regfile.regs[1]);

        if (dut.u_regfile.regs[2] == 32'd3) $display("PASS x2 = 3");
        else $display("FAIL x2 = %0d (expected 3)", dut.u_regfile.regs[2]);

        if (dut.u_regfile.regs[3] == 32'd7) $display("PASS x3 = 7");
        else $display("FAIL x3 = %0d (expected 7)", dut.u_regfile.regs[3]);

        $finish;
    end
endmodule