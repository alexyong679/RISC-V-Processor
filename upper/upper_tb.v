`timescale 1ns/1ps
`default_nettype none
module upper_tb;
    reg clk = 0;
    reg rst = 1;
    integer errors = 0;

    upper_top dut(.clk(clk), .rst(rst));

    always #5 clk = ~clk;

    task check(input [4:0] r, input [31:0] expected);
        begin
            if (dut.u_regfile.regs[r] !== expected) begin
                $display("FAIL: x%0d = 0x%08h, expected 0x%08h", r, dut.u_regfile.regs[r], expected);
                errors = errors + 1;
            end else
                $display("PASS: x%0d = 0x%08h", r, expected);
        end
    endtask

    initial begin
        $dumpfile("wave.vcd");
        $dumpvars(0, upper_tb);
        #12 rst = 0;
        repeat (20) @(posedge clk);
        #1;
        //lui / auipc
        check(1,  32'h12345678);
        check(2,  32'h00001008);
        check(3,  32'hFFFFF000);
        check(4,  32'h00000010);
        //branches
        check(5,  32'hFFFFFFFF);  
        check(6,  32'h00000001);
        check(7,  32'h00000000); 
        check(8,  32'h00000001);  
        check(9,  32'h00000000);  
        check(10, 32'h00000001); 
        check(11, 32'h00000007);  
        if (errors == 0) $display("ALL PASS");
        else             $display("%0d FAILED", errors);
        $finish;
    end
endmodule