`timescale 1ns/1ps
module control (
    input      [6:0] opcode,     // instr[6:0]
    input      [2:0] funct3,     // instr[14:12]
    input            funct7_5,   // instr[30]
    output reg       reg_we,     // register write enable
    output reg [3:0] alu_ctrl    // goes to the ALU
);

    always @(*) begin
        
        reg_we = 0;
        alu_ctrl = 4'b0;

        
        if (opcode == 7'b0110011) begin
            reg_we = 1;
            alu_ctrl = {funct7_5, funct3};
        end
    

    end

endmodule