// SPDX-License-Identifier: MIT
// quiz-arith: write the routines of Problem C of the quiz here, in RV32I
// assembly. The contracts are in quiz-arith.h; the checks in main.c say what each
// routine must compute, and `make -C <task> quiz` prints what it costs.
//
// Rules: base RV32I only (no M, no CSR, no ecall: scripts/quiz-check.py reads this
// object file); a0 and a1 carry the arguments and the results; s0 to s11 and sp
// must come back as they were; a routine may call another one of this file.
// Every routine below returns zeros, so every check fails until you replace it.

    .text

    .globl quiz_mulu
    .type quiz_mulu, @function
quiz_mulu:                      # a0 = a * b modulo 2^32, a = a0, b = a1
    mv      t0, a0              # t0 = a
    li      a0, 0               # a0 = 0 (result)
    beqz    a1, 2f              # if b == 0, done
1:  andi    t1, a1, 1
    beqz    t1, 3f
    add     a0, a0, t0          # a0 += t0
3:  slli    t0, t0, 1           # t0 <<= 1
    srli    a1, a1, 1           # a1 >>= 1
    bnez    a1, 1b
2:  ret

    .size quiz_mulu, .-quiz_mulu

    .globl quiz_qmul15
    .type quiz_qmul15, @function
quiz_qmul15:                    # a0 = a * b in Q15, rounded, a tie away from zero
    bgez    a1, 1f              # b >= 0: keep a and b
    sub     a0, x0, a0          # b < 0: negate a and b, the product stays the same
    sub     a1, x0, a1
1:  addi    sp, sp, -16
    sw      ra, 12(sp)          # save ra
    call    quiz_mulu           # a0 = a * b
    lw      ra, 12(sp)          # return ra
    addi    sp, sp, 16
    lui     t1, 0x4
    bgez    a0, 2f              # p ≥ 0 jump to 2
    sub     a0, x0, a0          # negative turn to positive
    add     a0, a0, t1
    srli    a0, a0, 15
    sub     a0, x0, a0
    ret
2:  add     a0, a0, t1
    srli    a0, a0, 15
    ret
    .size quiz_qmul15, .-quiz_qmul15

    .globl quiz_udivmod
    .type quiz_udivmod, @function
quiz_udivmod:                   # a0 = n, a1 = d（d != 0）
    # ---- s = clz(d) result put in t4 ）----
    mv      t5, a1
    li      t4, 0
    srli    t1, t5, 16
    bnez    t1, 1f
    addi    t4, t4, 16
    slli    t5, t5, 16
1:  srli    t1, t5, 24
    bnez    t1, 2f
    addi    t4, t4, 8
    slli    t5, t5, 8
2:  srli    t1, t5, 28
    bnez    t1, 3f
    addi    t4, t4, 4
    slli    t5, t5, 4
3:  srli    t1, t5, 30
    bnez    t1, 4f
    addi    t4, t4, 2
    slli    t5, t5, 2
4:  srli    t1, t5, 31
    bnez    t1, 5f
    addi    t4, t4, 1
    # ---- skip 31 - s rounds ----
5:  srl     t0, a0, t4          # t0 = n >> s
    srli    t0, t0, 1           # t0 = n >> (s+1)
    li      t1, 31
    sub     t1, t1, t4          # t1 = 31 − s
    sll     a0, a0, t1          # a0 = n << (31 − s)
    addi    t2, t4, 1           # only run  t2 = s + 1 rounds
    # ---- loop: don't need check 33 bits----
6:  slli    t0, t0, 1           # remainder left shift
    srli    t1, a0, 31          # devider next bit
    or      t0, t0, t1          # t0 = shifted
    slli    a0, a0, 1           # quotient left shift
    bltu    t0, a1, 7f          # not enough to subtract
    sub     t0, t0, a1          # enough to subtract
    ori     a0, a0, 1           # add 1 to quotient
7:  addi    t2, t2, -1
    bnez    t2, 6b
    mv      a1, t0
    ret
    .size quiz_udivmod, .-quiz_udivmod

    .globl quiz_isqrt
    .type quiz_isqrt, @function
quiz_isqrt:                     # a0 = floor(sqrt(x)), a1 = x - a0 * a0
    li      t0, 0
    lui     t1, 0x40000
1:  bleu    t1, a0, 2f          # bit ≤ x start
    srli    t1, t1, 2           # bit ÷ 4
    j       1b
2:  beqz    t1, 4f              # bit finished
    add     t2, t0, t1          # t2 = res + bit
    srli    t0, t0, 1           # res ÷ 2
    bltu    a0, t2, 3f
    sub     a0, a0, t2          # x −= res + bit
    add     t0, t0, t1          # res += bit
3:  srli    t1, t1, 2
    j       2b
4:  mv      a1, a0
    mv      a0, t0
    ret
    .size quiz_isqrt, .-quiz_isqrt

    .globl quiz_smin
    .type quiz_smin, @function
quiz_smin:                      # a0 = the smaller of a0 and a1 (signed)
    blt     a0, a1, 1f
    mv      a0, a1
1:  ret
    .size quiz_smin, .-quiz_smin

    .globl quiz_clz5
    .type quiz_clz5, @function
quiz_clz5:                      # a0 = the leading zeros of a0 (a0 != 0)
    li      t0, 0
    srli    t1, a0, 16
    bnez    t1, 1f
    addi    t0, t0, 16
    slli    a0, a0, 16
1:  srli    t1, a0, 24
    bnez    t1, 2f
    addi    t0, t0, 8
    slli    a0, a0, 8
2:  srli    t1, a0, 28
    bnez    t1, 3f
    addi    t0, t0, 4
    slli    a0, a0, 4
3:  srli    t1, a0, 30
    bnez    t1, 4f
    addi    t0, t0, 2
    slli    a0, a0, 2
4:  srli    t1, a0, 31
    bnez    t1, 5f
    addi    t0, t0, 1
5:  mv      a0, t0
    ret
    .size quiz_clz5, .-quiz_clz5
