`timescale 1ns/1ps
`default_nettype none
module r_type_tb;
    reg clk = 0;
    reg rst = 1;
    integer errors = 0;

    always #5 clk = ~clk;                  // 10ns clock

    rtype_top dut (.clk(clk), .rst(rst));

    
    task check(input [4:0] r, input [31:0] expected, input [8*8:1] name);
        if (dut.u_regfile.regs[r] === expected)
            $display("PASS %0s  x%0d = %0d", name, r, $signed(expected));
        else begin
            $display("FAIL %0s  x%0d = %0d, expected %0d", name, r,
                     $signed(dut.u_regfile.regs[r]), $signed(expected));
            errors = errors + 1;
        end
    endtask

    initial begin
        $dumpfile("wave.vcd");
        $dumpvars(0, r_type_tb);

        #12 rst = 0;                       
        dut.u_regfile.regs[1] = 32'd10;    
        dut.u_regfile.regs[2] = 32'd3;
        dut.u_regfile.regs[5] = -32'sd8;

        #150;                              

        check(3, 32'd13, "ADD"); //ADD
        check(4, 32'd7,  "SUB"); //SUB
        check(6, 32'd80, "SLL");  //SLL
        check(7, 32'd1, "SLT"); //SLT
        check(8, 32'd0, "SLTU"); //SLTU
        check(9, 32'd9, "XOR"); // XOR
        check (10, 32'd1, "SRL"); //SRL
        check(11, 32'hFFFFFFFF, "SRA"); //SRA
        check(12, 32'd11, "OR"); //OR
        check(13, 32'd2, "AND"); //AND
        check(0, 32'd0, "0"); //check x0 is 0
       

        if (errors == 0) $display("ALL TESTS PASSED");
        else             $display("%0d TEST(S) FAILED", errors);
        $finish;
    end
endmodule