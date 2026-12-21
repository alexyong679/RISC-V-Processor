`timescale 1ns/1ps
`default_nettype none
module bytes_tb;
    reg clk = 0;
    reg rst = 1;
    integer errors = 0;

    bytes_top dut(.clk(clk), .rst(rst));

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
        $dumpvars(0, bytes_tb);
        #12 rst = 0;
        repeat (16) @(posedge clk);
        #1;
        check(5,  32'hDDCCBBAA);
        check(6,  32'hFFFFFFBB);  //lb  sign-extends
        check(7,  32'h000000BB);  //lbu zero-extends
        check(8,  32'hFFFFDDCC);  //lh  sign-extends
        check(9,  32'h0000DDCC);  //lhu zero-extends
        check(11, 32'h77CC0077);  //after sb + sh, read back with lw
        if (dut.u_dmem.mem[16] !== 32'h77CC0077) begin   //64/4 = word 16
            $display("FAIL: mem[16] = 0x%08h", dut.u_dmem.mem[16]);
            errors = errors + 1;
        end else
            $display("PASS: mem[16] = 0x77cc0077");
        if (errors == 0) $display("ALL PASS");
        else             $display("%0d FAILED", errors);
        $finish;
    end
endmodule