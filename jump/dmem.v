`timescale 1ns/1ps
`default_nettype none
module dmem (
    input  wire        clk,
    input  wire        we,      // 1 = write this cycle (sw)
    input  wire [31:0] addr,    // byte address from the ALU
    input  wire [31:0] wd,      // data to write (rd2)
    output wire [31:0] rd       // data read out (for lw)
);
    reg [31:0] mem [0:255];
    
    always @(posedge clk) begin
        if(we) begin
            mem[addr[9:2]] <= wd;
        end

    end
    
    assign rd = mem[addr[9:2]];

endmodule