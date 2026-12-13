// SPDX-License-Identifier: MIT
// quiz-enc: write the instruction builders of Problem A of the quiz here, in RV32I
// assembly. The contracts are in quiz-enc.h; the checks in main.c say what each
// routine must return, and `make -C <task> quiz` prints what it costs.
//
// Rules: base RV32I only (no M, no CSR, no ecall: scripts/quiz-check.py reads this
// object file); the arguments are in a0, a1, ... and the word comes back in a0; s0 to
// s11 and sp must come back as they were; a routine may call another one of this file.
// Every routine below returns zero, so every check fails until you replace it.

    .text

    .globl quiz_mk_i
    .type quiz_mk_i, @function
quiz_mk_i:                      # a0 = opcode, a1 = funct3, a2 = rd, a3 = rs1, a4 = imm (12 bits)
    slli   t0, a2, 7
    slli   t1, a3, 15
    slli   t2, a4, 20
    or     t0, t0, a0
    slli   t3, a1, 12
    or     t0, t0, t3
    or     t0, t0, t1
    or     t0, t0, t2
    mv     a0, t0
    ret
    .size quiz_mk_i, .-quiz_mk_i

    .globl quiz_mk_s
    .type quiz_mk_s, @function
quiz_mk_s:                      # a0 = funct3, a1 = rs1, a2 = rs2, a3 = imm (-2048 to 2047)
    andi    t0, a3, -32
    slli    t0, t0, 20
    andi    t1, a3, 31          # imm[4:0]
    slli    t1, t1, 7           # mv bit 7
    slli    t2, a2, 20          # rs2 → bit 20
    slli    t3, a1, 15          # rs1 → bit 15
    slli    a0, a0, 12          # funct3 → bit 12
    or      a0, a0, t0
    or      a0, a0, t1
    or      a0, a0, t2
    or      a0, a0, t3
    ori     a0, a0, 0x23          # opcode = 0x23
    ret
    .size quiz_mk_s, .-quiz_mk_s

    .globl quiz_mk_b
    .type quiz_mk_b, @function
quiz_mk_b:                      # a0 = funct3, a1 = rs1, a2 = rs2, a3 = off (even, -4096 to 4094)
    srli    t0, a3, 12          # off[12] mv bit 0
    slli    t0, t0, 31
    andi    t1, a3, 0x7e0       # off[10:5] mask
    slli    t1, t1, 20          # bit 5 → 25
    andi    t2, a3, 0x1e        # off[4:1] mask
    slli    t2, t2, 7           # bit 1 → 8
    srli    t3, a3, 11          # off[11] mv to bit 0
    andi    t3, t3, 1
    slli    t3, t3, 7
    slli    t4, a2, 20          # rs2
    slli    t5, a1, 15          # rs1
    slli    a0, a0, 12          # funct3
    or      a0, a0, t0
    or      a0, a0, t1
    or      a0, a0, t2
    or      a0, a0, t3
    or      a0, a0, t4
    or      a0, a0, t5
    ori     a0, a0, 0x63        # opcode of branch
    ret
    .size quiz_mk_b, .-quiz_mk_b

    .globl quiz_mk_j
    .type quiz_mk_j, @function
quiz_mk_j:                      # a0 = rd, a1 = off (even, -1048576 to 1048574)
    srli    t0, a1, 20          # off[20] → bit 0
    slli    t0, t0, 31          # → bit 31
    andi    t1, a1, 0x7fe       # off[10:1] mask
    slli    t1, t1, 20          # bit 1 → 20
    srli    t2, a1, 11          # off[11] → bit 0
    andi    t2, t2, 1
    slli    t2, t2, 20          # → bit 20
    lui     t3, 0xff
    and     t3, a1, t3
    slli    a0, a0, 7           # rd → bit 7
    or      a0, a0, t0
    or      a0, a0, t1
    or      a0, a0, t2
    or      a0, a0, t3
    ori     a0, a0, 0x6f         # opcode of jal
    ret
    .size quiz_mk_j, .-quiz_mk_j

    .globl quiz_mk_u
    .type quiz_mk_u, @function
quiz_mk_u:                      # a0 = opcode (lui 0x37, auipc 0x17), a1 = rd, a2 = imm20
    slli    t0, a2, 12          # imm20 → bit 12
    slli    t1, a1, 7           # rd → bit 7
    or      a0, a0, t0
    or      a0, a0, t1
    ret
    .size quiz_mk_u, .-quiz_mk_u
