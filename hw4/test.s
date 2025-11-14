analyze_data:
    subi $sp $sp 24
    sw $ra 0($sp)
    sw $s0 4($sp)
    sw $s1 8($sp)
    sw $s2 12($sp)
    sw $s3 16($sp)
    sw $s4 20($sp)

    li $s0 0 #value_sum
    li $s1 0 #index_sum
    li $s2 0 #i
    move $s3 $a0 #data
    move $s4 $a1 #length

loop:
    bge $s2 $s4 endloop
    move $t0 $s2 #copy of i for indexing
    mul $t0 $t0 4 #multiply i by 4 to get the offset
    add $t1 $s3 $t0 #add i to data, now t1 is the address of the current element
    lw $t2 0($t1) #current_value
    move $a0 $t2
    #don't need to save t0, t1, t2, since they are rewritten at beginning of each loop
    jal get_category
    move $t3 $v0 #category
    bne $t3 1 endif
    add $s0 $s0 $t2
    

endif:
    bne $t3 2 endelif
    add $s1 $s1 $s2
    
endelif:
    addi $s2 $s2 1
    j loop

endloop:
    add $t0 $s0 $s1 #overwrite t0 since we're done with it
    move $v0 $t0
    lw $ra 0($sp)
    lw $s0 4($sp)
    lw $s1 8($sp)
    lw $s2 12($sp)
    lw $s3 16($sp)
    lw $s4 20($sp)
    addi $sp $sp 24
    jr $ra

get_category:
#already written
