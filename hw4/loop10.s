.text
.align 2

.globl main
main:
    li $t0, 0 #holds the current value
    li $t2, 10 #holds the end value

_loop:
    bgt $t0, $t2, _endloop #if current value is greater than end value, end the loop

    mul $t1, $t0, $t0 #multiply the current value by itself and store in $t1

    move $a0, $t0
    li $v0, 1 #equivalent to putting %d in printf
    syscall

    la $a0, space
    li $v0, 4
    syscall

    move $a0, $t1
    li $v0, 1
    syscall

    la $a0, nln
    li $v0, 4
    syscall

    addi $t0, $t0, 1
    b _loop

_endloop:
    li $v0, 0
    jr $ra
.end main

.data
nln: .asciiz "\n"
space: .asciiz " "
.end data