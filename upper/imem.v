`timescale 1ns/1ps
`default_nettype none
module imem (
    input  [31:0] addr,
    output [31:0] instr
);
    
    reg [31:0] mem [0:255];          // 256 slots, each holds one 32-bit instruction
    initial $readmemh("program.hex", mem);   // fill the slots from a file
    assign instr = mem[addr[9:2]];   // use the slot number to look inside

endmodule