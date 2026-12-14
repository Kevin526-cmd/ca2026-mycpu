// Q2 of task 4: a load whose result is the address of the next load,
// in a loop of 100 iterations. main prints one line and returns 0.

    .text
    .globl main
    .type main, @function
main:
    addi    sp, sp, -16
    sw      ra, 12(sp)
    la      t2, cell
    sw      t2, 8(t2)           // the word at cell+8 holds the address of cell
    li      t0, 100             // loop count
1:
    nop
    nop
    nop
    nop
    lw a1, 8(t2)                         // producer: writes a1
    lw s0, 0(a1)                         // consumer: uses a1 as its address
    nop
    nop
    nop
    nop
    addi    t0, t0, -1
    nop                         // two nops keep the loop branch away
    nop                         // from the addi it reads
    bnez    t0, 1b
    la      a0, msg
    call    puts
    li      a0, 0
    lw      ra, 12(sp)
    addi    sp, sp, 16
    ret
    .size main, . - main

    .section .rodata
msg: .string "chase: 100 loops"

    .data
    .balign 4
cell: .word 9, 0, 0