// Q3 of task 5: a loop that stores to the RAM, then a loop that stores
// to a VGA palette entry. main prints one line and returns 0.

    .text
    .globl main
    .type main, @function
main:
    addi    sp, sp, -16
    sw      ra, 12(sp)
    li      t1, 0x00ff8000      // the value to store (a color 0xRRGGBB)

    la      t2, buf           // RAM: a word of our own in .data
    li      t0, 100
1:
    nop
    nop
    nop
    nop
    sw   t1, 0(t2)           // the store to the RAM
    nop
    nop
    nop
    nop
    addi    t0, t0, -1
    nop
    nop
    bnez    t0, 1b

    li      t2, 0x20000040           // VGA palette entry 0
    li      t0, 100
2:
    nop
    nop
    nop
    nop
    sw      t1, 0(t2)           // the store to the device
    nop
    nop
    nop
    nop
    addi    t0, t0, -1
    nop
    nop
    bnez    t0, 2b

    la      a0, msg
    call    puts
    li      a0, 0
    lw      ra, 12(sp)
    addi    sp, sp, 16
    ret
    .size main, . - main

    .data
buf: .word 0

    .section .rodata
msg: .string "storeloop: 100 + 100 stores"