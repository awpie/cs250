
.text
.globl main

main:

    li $v0 5
    syscall
    move $s0 $v0
    move $t0 $s0

    mul $s0 $s0 $s0
    mul $s0 $s0 $t0
    addi $s0 $s0 -3

    li $v0 1
    move $a0 $s0
    syscall

    move $v0 $zero
    jr $ra