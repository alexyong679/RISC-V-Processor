`timescale 1ns/1ps
module alu (
    input      [31:0] a,
    input      [31:0] b,
    input      [3:0]  alu_ctrl,
    output reg [31:0] result
);
    always @(*) begin
        case(alu_ctrl) 
            4'b0000: result = a + b; //add
            4'b1000: result = a-b; //sub
            4'b0001: result = a<<b[4:0]; // shift left logical
            4'b0010: begin  // set if less than (signed)
                if ($signed(a) < $signed(b)) begin
                    result = 32'd1;
                end
                else begin
                    result =32'd0;
                end
            end
            4'b0011: begin //set if less than unsigned
                if (a < b) begin
                    result = 32'd1;
                end
                else begin
                    result = 32'd0;
                end
            end
            4'b0100: result = a ^b; // xor
            4'b0101: result = a>>b[4:0]; //shift right  logical
            4'b1101: result = $signed(a)>>>b[4:0]; //shift right arithmetic 
            4'b0110: result = a|b; //or
            4'b0111: result = a&b; // and
            default: result = 0;
        endcase
    end

endmodule