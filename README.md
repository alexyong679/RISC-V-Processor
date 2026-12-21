# RV32I Single-Cycle CPU in Verilog

A 32-bit RISC-V processor implementing the full **RV32I base integer instruction set**,
built from scratch in Verilog. Every instruction completes in one clock cycle.
The design was built incrementally, one instruction class per chapter, and each
chapter has its own self-checking testbench.

**Tools:** Verilog, Icarus Verilog (`iverilog -g2012`), GTKWave

## Final CPU (`rv32i/`)

Top module `rv32i_cpu` is wiring only. The datapath is split into 9 modules:

| Module | Job |
|---|---|
| `pc` | program counter register (async reset) |
| `imem` | instruction memory, loaded from `program.hex` |
| `control` | decodes opcode → control signals (`wb_sel`, `alu_src`, ...) |
| `imm_gen` | builds I / S / B / U / J immediates |
| `regfile` | 32 × 32-bit registers, x0 hard-wired to 0 |
| `alu` | add, sub, shifts, compares, logic |
| `branch_unit` | beq / bne / blt / bge / bltu / bgeu decision |
| `dmem` | data memory with byte / half / word writes |
| `load_ext` | picks + sign/zero-extends bytes and halves on loads |

**Supported instructions (37):**
- R-type: add sub sll slt sltu xor srl sra or and
- I-type: addi slti sltiu xori ori andi slli srli srai
- Loads: lb lh lw lbu lhu · Stores: sb sh sw
- Branches: beq bne blt bge bltu bgeu
- Jumps: jal jalr · Upper: lui auipc
- fence / ecall / ebreak are treated as NOPs

**Test program:** sums 1..10 = 55 with a loop (`blt`) and a function call
(`jal` / `jalr`), stores the result with `sw`, reads it back with `lw` / `lbu`,
then halts with `jal x0, 0`.

From the `rv32i` folder:
```
iverilog -g2012 -Wall -o a.out rv32i_tb.v rv32i_cpu.v pc.v imem.v control.v imm_gen.v regfile.v alu.v branch_unit.v dmem.v load_ext.v
```
```
vvp a.out
```
```
gtkwave wave.vcd
```
Expected: 12 PASS lines + `ALL PASS - RV32I CPU WORKS!`

## Build history (one folder per chapter)

Each chapter folder is self-contained. Run the commands from inside that folder,
and rerun compile + run after any change to a `.v` file or `program.hex`.

### Ch 1: R-type (`reg_to_reg/`)
```
iverilog -g2012 -Wall -o a.out r_type_tb.v rtype_top.v alu.v control.v imem.v pc.v regfile.v
```
```
vvp a.out
```
Expected: PASS per instruction, ending with ALL TESTS PASSED.

### Ch 2: I-type ALU (`reg_imm/`)
```
iverilog -g2012 -Wall -o a.out itype_tb.v itype_top.v control.v imm_gen.v alu.v regfile.v pc.v imem.v
```
```
vvp a.out
```
Expected: PASS for x0-x5. (The `$readmemh` "Not enough words" warning is expected.)

### Ch 3: Loads / stores, lw sw (`ld_st/`)
```
iverilog -g2012 -Wall -o a.out ld_st_tb.v ldst_top.v pc.v imem.v control.v imm_gen.v regfile.v alu.v dmem.v
```
```
vvp a.out
```
Expected: x2=16, x5=42, x3=42, MEM[24]=42 (5 PASS).

### Ch 4: Branches, beq bne (`branch/`)
```
iverilog -g2012 -Wall -o a.out branch_tb.v branch_top.v alu.v regfile.v control.v imm_gen.v pc.v imem.v dmem.v
```
```
vvp a.out
```
Expected: loop runs, x1=3, x2=3, x3=7, ALL PASS.

### Ch 5: Jumps, jal jalr (`jump/`)
```
iverilog -g2012 -Wall -o a.out jump_tb.v jump_top.v pc.v imem.v control.v imm_gen.v regfile.v alu.v dmem.v
```
```
vvp a.out
```
Expected: x1=5, x2=8, x3=24, x4=20, x5=7. jal and jalr skip instructions and save PC+4.

### Ch 6: lui auipc + blt bge bltu bgeu (`upper/`)
```
iverilog -g2012 -Wall -o a.out upper_tb.v upper_top.v pc.v imem.v control.v imm_gen.v regfile.v alu.v dmem.v
```
```
vvp a.out
```
Expected: 11 PASS. lui+addi builds 0x12345678. Signed and unsigned branches give opposite results on -1 vs 1.

### Ch 7: Byte / half memory, lb lh lbu lhu sb sh (`bytes/`)
```
iverilog -g2012 -Wall -o a.out bytes_tb.v bytes_top.v pc.v imem.v control.v imm_gen.v regfile.v alu.v dmem.v load_ext.v
```
```
vvp a.out
```
Expected: 7 PASS. Sign vs zero extension works, and sb/sh change only their bytes.

### Ch 8: Full CPU (`rv32i/`)
See **Final CPU** above.

## Viewing waveforms
`gtkwave wave.vcd` in any folder → expand `<tb> > dut` → drag in `pc`, `instr`
and the signals you care about. In `rv32i`, watch `pc` and register x10 climb to 55.