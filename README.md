# RV32I Single-Cycle CPU in Verilog

A 32-bit RISC-V processor that implements the RV32I base integer instruction set.
It's a single-cycle design, so every instruction fetches, decodes, executes and
writes back in one clock cycle. It's built from scratch in Verilog and simulated
with Icarus Verilog and GTKWave.

I'm building it one instruction class at a time (R-type, loads, ALU-immediate,
stores, branches, JAL/JALR, LUI/AUIPC), and each class has its own testbench.

**Tools:** Verilog-2005, Icarus Verilog, GTKWave

**How To run Reg-To-Reg file**
From the reg_to_reg folder:
1. Compile:  iverilog -g2012 -Wall alu.v control.v imem.v pc.v regfile.v rtype_top.v r_type_tb.v
2. Run:      vvp a.out
   Prints PASS/FAIL per instruction and ends with ALL TESTS PASSED.
3. Waves:    gtkwave wave.vcd
   Expand r_type_tb > dut and drag in pc, instr, reg_we, alu_result.

Rerun steps 1 and 2 after any change to a .v file or program.hex.

**How To run Reg-Imm file**
From the reg_imm folder:
1. Compile:  iverilog -g2012 -Wall -o a.out itype_tb.v itype_top.v control.v imm_gen.v alu.v regfile.v pc.v imem.v
2. Run:      vvp a.out
   Prints PASS/FAIL for x0-x5 and ends with done.
   (The $readmemh "Not enough words" warning is expected: program.hex only fills 5 of 256 slots.)
3. Waves:    gtkwave wave.vcd
   Expand itype_tb > dut and drag in pc, instr, alu_src, imm, alu_b, alu_result.

Rerun steps 1 and 2 after any change to a .v file or program.hex.
