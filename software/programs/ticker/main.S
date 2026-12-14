// Q3 of task 4: a loop that reads a counter with csrr in every iteration,
// and uses the value right away. main prints one line and returns 0.

    .text
    .globl main
    .type main, @function
main:
    addi    sp, sp, -16
    sw      ra, 12(sp)
    li      t0, 100             // loop count
1:
    nop
    nop
    nop
    nop
    csrr    a1, mhpmcounter7           // read your counter into a1 with csrr
    add     s0, a1, a1          // a younger instruction that reads it
    nop
    nop
    nop
    nop
    addi    t0, t0, -1
    nop
    nop
    bnez    t0, 1b
    la      a0, msg
    call    puts
    li      a0, 0
    lw      ra, 12(sp)
    addi    sp, sp, 16
    ret
    .size main, . - main

    .section .rodata
msg: .string "ticker: 100 loops"