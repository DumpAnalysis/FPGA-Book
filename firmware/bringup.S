    .option norvc
    .option norelax
    .section .text
    .globl _start
_start:
    lui  x5, 0x10000
    addi x6, x0, 0
    addi x7, x0, 1
    addi x8, x0, 6
loop:
    add  x6, x6, x7
    addi x7, x7, 1
    bne  x7, x8, loop
    sw   x6, 256(x0)
    lw   x9, 256(x0)
    sw   x9, 0(x5)
    addi x10, x0, 79
    sw   x10, 4(x5)
    addi x10, x0, 75
    sw   x10, 4(x5)
    addi x10, x0, 10
    sw   x10, 4(x5)
done:
    jal  x0, done
