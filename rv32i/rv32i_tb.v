`timescale 1ns/1ps
`default_nettype none
module rv32i_tb;
    reg clk = 0;
    reg rst = 1;
    integer errors = 0;

    rv32i_cpu dut(.clk(clk), .rst(rst));

    always #5 clk = ~clk;

    task check(input [4:0] r, input [31:0] expected);
        begin
            if (dut.u_regfile.regs[r] !== expected) begin
                $display("FAIL: x%0d = 0x%08h (%0d), expected 0x%08h", r, dut.u_regfile.regs[r], dut.u_regfile.regs[r], expected);
                errors = errors + 1;
            end else
                $display("PASS: x%0d = 0x%08h (%0d)", r, expected, expected);
        end
    endtask

    initial begin
        $dumpfile("wave.vcd");
        $dumpvars(0, rv32i_tb);
        #12 rst = 0;
        repeat (100) @(posedge clk);   
        #1;
        check(1,  32'd16);           
        check(10, 32'd55);          
        check(11, 32'd11);           
        check(12, 32'd11);
        check(13, 32'd256);
        check(14, 32'd55);           // lw
        check(15, 32'd55);           // lbu
        check(16, 32'd220);          // slli
        check(17, 32'hABCDE000);     // lui
        check(18, 32'h00000030);     // auipc
        if (dut.u_dmem.mem[64] !== 32'd55) begin   // 256 / 4 = word 64
            $display("FAIL: mem[64] = %0d", dut.u_dmem.mem[64]);
            errors = errors + 1;
        end else
            $display("PASS: mem[64] = 55");
        if (dut.pc !== 32'h34) begin
            $display("FAIL: pc = 0x%08h, expected halt at 0x34", dut.pc);
            errors = errors + 1;
        end else
            $display("PASS: halted at pc = 0x34");
        if (errors == 0) $display("ALL PASS - RV32I CPU WORKS!");
        else             $display("%0d FAILED", errors);
        $finish;
    end
endmodule