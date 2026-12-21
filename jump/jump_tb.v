`timescale 1ns/1ps
`default_nettype none
module jump_tb;
    reg clk = 0;
    reg rst = 1;
    integer errors = 0;

    jump_top dut(.clk(clk), .rst(rst));

    always #5 clk = ~clk;   

    task check(input [4:0] r, input [31:0] expected);
        begin
            if (dut.u_regfile.regs[r] !== expected) begin
                $display("FAIL: x%0d = %0d, expected %0d", r, dut.u_regfile.regs[r], expected);
                errors = errors + 1;
            end else
                $display("PASS: x%0d = %0d", r, expected);
        end
    endtask

    initial begin
        $dumpfile("wave.vcd");
        $dumpvars(0, jump_tb);
        #12 rst = 0;
        repeat (10) @(posedge clk);
        #1;
        check(1, 5);    
        check(2, 8);    
        check(3, 24);
        check(4, 20);   
        check(5, 7);    
        if (errors == 0) $display("ALL PASS");
        else             $display("%0d FAILED", errors);
        $finish;
    end
endmodule