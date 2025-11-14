
.text
.globl main

main:

    addi $sp $sp -4
    sw $ra 0($sp)

    li $v0 5
    syscall

    move $a0 $v0 #n
    jal f
    move $a0 $v0
    
    li $v0 1
    syscall

    lw $ra 0($sp)
    addi $sp $sp 4
    move $v0 $zero
    jr $ra

f:
    addi $sp $sp -4
    sw $ra 0($sp)

    move $t0 $a0 #n
    move $a0 $t0 #copy of n
    beqz $t0 base

    addi $t0 $t0 1
    mul $t0 $t0 2

    addi $a0 $a0 -1
    addi $sp $sp -4
    sw $t0 0($sp)
    jal f
    lw $t0 0($sp)
    addi $sp $sp 4

    move $t1 $v0
    mul $t1 $t1 3
    add $v0 $t0 $t1
    addi $v0 $v0 9
    
    lw $ra 0($sp)
    addi $sp $sp 4
    jr $ra

base:
    li $v0 2
    lw $ra 0($sp)
    addi $sp $sp 4
    jr $ra

