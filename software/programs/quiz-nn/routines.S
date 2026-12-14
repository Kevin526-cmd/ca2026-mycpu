// SPDX-License-Identifier: MIT
// quiz-nn: write the routines of Problem E of the quiz here, in RV32I assembly.
// The contracts are in quiz-nn.h; the checks in main.c say what each routine
// must compute, and `make -C <task> quiz` prints what it costs.
//
// Rules: base RV32I only (no M, no CSR, no ecall: scripts/quiz-check.py reads this
// object file); a0 and a1 carry the arguments and the results; s0 to s11 and sp
// must come back as they were; a routine may call another one of this file.
// quiz_states (the array of states) is defined by main.c: use
// lui/addi with %hi(quiz_states) and %lo(quiz_states). The tables of the network
// come in through the pointer in a1 of quiz_net.
// Every routine below returns zeros, so every check fails until you replace it.

    .text

    .globl quiz_rank
    .type quiz_rank, @function
quiz_rank:                      # a0 = p * 1197 + o, p = a0, o = a1
    slli    t0, a0, 10          # p × 1024
    slli    t1, a0, 7           # p × 128
    add     t0, t0, t1
    slli    t1, a0, 5           # p × 32
    add     t0, t0, t1
    slli    t1, a0, 3           # p × 8
    add     t0, t0, t1
    slli    t1, a0, 2           # p × 4
    add     t0, t0, t1
    add     t0, t0, a0          # + p × 1
    add     a0, t0, a1          # + o
    ret
    .size quiz_rank, .-quiz_rank

    .globl quiz_slot
    .type quiz_slot, @function
quiz_slot:                      # a0 = quiz_states + 130 * i, i = a0
    slli    t0, a0, 7           # i × 128
    slli    t1, a0, 1           # i × 2
    add     t0, t0, t1          # i × 130
    lui     t1, %hi(quiz_states)
    addi    t1, t1, %lo(quiz_states)
    add     a0, t0, t1
    ret
    .size quiz_slot, .-quiz_slot

    .globl quiz_state_copy
    .type quiz_state_copy, @function
quiz_state_copy:                # element dst = element src, dst = a0, src = a1 (even)
    beq     a0, a1, 1f          # copy to self: nothing to do
    lui     t2, %hi(quiz_states)
    addi    t2, t2, %lo(quiz_states)
    slli    t0, a0, 7           # dst address = base + dst × 130
    slli    t1, a0, 1
    add     t0, t0, t1
    add     t0, t0, t2
    slli    t1, a1, 7           # src address = base + src × 130
    slli    t3, a1, 1
    add     t1, t1, t3
    add     t1, t1, t2
    # copy 130 bytes from src to dst, 4 bytes at a time, then the last 2 bytes
    .irp    off, 0,8,16,24,32,40,48,56,64,72,80,88,96,104,112
    lw      t3, \off(t1)
    lw      t4, \off+4(t1)
    sw      t3, \off(t0)
    sw      t4, \off+4(t0)
    .endr
    # the last two words and the halfword
    lw      t3, 120(t1)
    lw      t4, 124(t1)
    lhu     t5, 128(t1)
    sw      t3, 120(t0)
    sw      t4, 124(t0)
    sh      t5, 128(t0)
1:  ret
    .size quiz_state_copy, .-quiz_state_copy

    .globl quiz_mul16
    .type quiz_mul16, @function
quiz_mul16:                     # a0 = a * b, a = a0, b = a1 from -4096 to 4096
    bgez    a1, 1f              # b ≥ 0 jump
    sub     a0, x0, a0          # a = −a
    sub     a1, x0, a1          # b = −b
1:  mv      t0, a0
    li      a0, 0
2:  beqz    a1, 3f
    andi    t1, a1, 1
    beqz    t1, 4f
    add     a0, a0, t0
4:  slli    t0, t0, 1
    srli    a1, a1, 1
    j       2b
3:  ret
    .size quiz_mul16, .-quiz_mul16

    .globl quiz_net
    .type quiz_net, @function
quiz_net:                       # a0 = the sine of u in Q4.12, u = a0, tables at a1
    addi    sp, sp, -16
    sw      ra, 12(sp)
    mv      a2, a0              # a2 = u
    mv      a3, a1
    addi    a6, a1, 50
    lh      a4, 48(a1)          # p[24]
    slli    a4, a4, 12          # acc = p[24] × 4096
    li      a5, 8
1:  lh      a0, 0(a3)           # p[j]
    mv      a1, a2              # u
    call    quiz_mul16
    srai    a0, a0, 12          # >> 12
    lh      t2, 16(a3)          # p[8+j]
    add     a0, a0, t2          # z
    # ---- act ----
    lui     t2, 4
    add     t2, a0, t2          # t = z + 16384
    bgez    t2, 2f
    li      t2, 0               # t < 0 → 0
2:  li      t3, 32767
    ble     t2, t3, 3f
    mv      t2, t3              # t > 32767 → 32767
3:  srai    t3, t2, 10          # i = t >> 10
    andi    a1, t2, 1023        # f = t & 1023
    slli    t3, t3, 1           # i × 2（halfword）
    add     t3, t3, a6          # &tab[i]
    lh      t4, 0(t3)           # tab[i]
    lh      t5, 2(t3)           # tab[i+1]
    sub     a0, t5, t4
    call    quiz_mul16          # sub × f
    srai    a0, a0, 10          # >> 10
    add     a1, a0, t4          # act = tab[i] + ...
    # ---- keep add ----
    lh      a0, 32(a3)          # p[16+j]
    call    quiz_mul16          # p[16+j] × act
    add     a4, a4, a0
    addi    a3, a3, 2
    addi    a5, a5, -1
    bnez    a5, 1b
    srai    a0, a4, 12          # acc >> 12
    lw      ra, 12(sp)
    addi    sp, sp, 16
    ret
    .size quiz_net, .-quiz_net

    .globl quiz_dfs
    .type quiz_dfs, @function
quiz_dfs:                       # a0 = sum over m = n..0 of (x ^ m), n = a0, x = a1
    addi    sp, sp, -16
    sw      ra, 12(sp)
    beqz    a0, 1f              # n == 0：base case
    sw      a0, 8(sp)
    sw      a1, 4(sp)
    addi    a0, a0, -1          # n − 1
    call    quiz_dfs            # a0 = dfs(n − 1, x)
    lw      t0, 8(sp)
    lw      a1, 4(sp)
    xor     t0, t0, a1
    add     a0, a0, t0
    j       2f
1:  mv      a0, a1              # base：x ^ 0 = x
2:  lw      ra, 12(sp)
    addi    sp, sp, 16
    ret
    .size quiz_dfs, .-quiz_dfs
