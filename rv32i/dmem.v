`timescale 1ns/1ps
`default_nettype none
module dmem (
    input  wire        clk,
    input  wire        we,
    input  wire [2:0]  funct3,
    input  wire [31:0] addr,
    input  wire [31:0] wd,
    output wire [31:0] rd
);
    reg [31:0] mem [0:255];

    assign rd = mem[addr[9:2]];   

    always @(posedge clk) begin
        if (we) begin
            case (funct3)
                3'b000: mem[addr[9:2]][addr[1:0]*8 +: 8]  <= wd[7:0];   //sb
                3'b001: mem[addr[9:2]][addr[1]*16  +: 16] <= wd[15:0];  //sh
                3'b010: mem[addr[9:2]]                    <= wd;        //sw
                default: ;
            endcase
        end
    end
endmodule