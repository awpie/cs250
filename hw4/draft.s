.text
.globl main

#main function
main:
    #save callee-saved registers
    addi $sp, $sp, -24
    sw $ra, 20($sp)
    sw $s0, 16($sp) #addr of head pointer on stack
    sw $s1, 12($sp) #count
    sw $s2, 8($sp)  #temp buffer pointers
    sw $s3, 4($sp)
    
    # allocate space for head pointer and input buffers
    addi $sp, $sp, -196
    sw $zero, 192($sp) # Initialize head = NULL at known location
    addi $s0, $sp, 192 # $s0 = address of head pointer
    
    #init count = 1
    li $s1, 1
    
    #set up buffer pointers
    move $s2, $sp # name buffer at $sp
    addi $s3, $sp, 64  # school buffer at $sp+64
    # team buffer will be at $sp+128
    
main_loop:
    #read name (first line)
    move $a0, $s2 # name buffer
    jal read_string
    
    #check for DONE
    move $a0, $s2
    la $a1, DONE_STR
    jal strcmp
    beq $v0, $zero, main_done
    
    #read school (second line)
    move $a0, $s3 # school buffer
    jal read_string
    
    #read team (third line)
    addi $a0, $sp, 128 # team buffer
    jal read_string
    
    #create new node
    move $a0, $s1 # index
    move $a1, $s2 # name
    move $a2, $s3 # school
    addi $a3, $sp, 128 # team
    jal createNode
    
    #add node to list
    move $a0, $s0 # address of head pointer
    move $a1, $v0 # new node
    jal addNode
    
    #increment count
    addi $s1, $s1, 1
    
    #continue loop
    j main_loop
    
main_done:
    #load head pointer
    lw $s1, 0($s0)# $s1 = head (load from address in $s0)
    
    #sort the list
    move $a0, $s1
    jal insertionSortNodes
    sw $v0, 0($s0) #store sorted list back to head
    move $s1, $v0 # $s1 = head for printing
    
    #print the sorted list
    move $s2, $s1 # current = head
    
main_print_loop:
    beq $s2, $zero, main_print_done
    
    #print school
    addi $a0, $s2, 68 # school offset
    li $v0, 4
    syscall
    
    #print colon and space
    la $a0, OUTPUT_FMT
    li $v0, 4
    syscall
    
    #print name
    addi $a0, $s2, 4 # name offset
    li $v0, 4
    syscall
    
    #print comma and space
    la $a0, COMMA
    li $v0, 4
    syscall
    
    #print index
    lw $a0, 0($s2) # index offset
    li $v0, 1
    syscall
    
    #print comma and space
    la $a0, COMMA
    li $v0, 4
    syscall
    
    #print team
    addi $a0, $s2, 132 # team offset
    li $v0, 4
    syscall
    
    #print newline
    la $a0, NEWLINE
    li $v0, 4
    syscall
    
    #move to next node
    lw $s2, 196($s2)
    j main_print_loop
    
main_print_done:
    #free all nodes
    move $a0, $s1 # pass head pointer (actual list head)
    jal freeAllNodes
    
    #deallocate input buffers and head pointer storage
    addi $sp, $sp, 196
    
    #restore callee-saved registers
    lw $s3, 4($sp)
    lw $s2, 8($sp)
    lw $s1, 12($sp)
    lw $s0, 16($sp)
    lw $ra, 20($sp)
    addi $sp, $sp, 24
    
    #exit program
    move $v0 $zero
    jr $ra

# read_string: reads a string from stdin. arguments: $a0 = buffer address
read_string:
    #save callee-saved registers
    addi $sp, $sp, -4
    sw $s0, 0($sp)
    
    move $s0, $a0 # save buffer address
    
    #read string
    li $v0, 8
    syscall
    
    #remove trailing newline
    move $t0, $s0
remove_newline_loop:
    lb $t1, 0($t0)
    beq $t1, $zero, remove_newline_done
    li $t2, 10 # newline character
    beq $t1, $t2, found_newline
    addi $t0, $t0, 1
    j remove_newline_loop
    
found_newline:
    sb $zero, 0($t0) #replace newline with null
    
remove_newline_done:
    #restore callee-saved registers
    lw $s0, 0($sp)
    addi $sp, $sp, 4
    jr $ra

#strcmp: compares two strings $a0 and $a1
#returns $v0 = 0 if equal, <0 if $a0<$a1, >0 if $a0>$a1
#ex: strcmp("apple", "banana") = negative
strcmp:
    move $t0, $a0
    move $t1, $a1
    
strcmp_loop:
    lb $t2, 0($t0) # load curr chars
    lb $t3, 0($t1)
    
    #if chars differ, return difference
    sub $t4, $t2, $t3
    bne $t4, $zero, strcmp_return
    
    #if both are null, strings are equal (ex: "apple" and "apple")
    beq $t2, $zero, strcmp_equal
    
    #do next char
    addi $t0, $t0, 1
    addi $t1, $t1, 1
    j strcmp_loop
    
strcmp_equal:
    li $v0, 0
    jr $ra
    
strcmp_return:
    move $v0, $t4
    jr $ra

#strcpy copies string from mem addr $a1(src) to mem addr $a0(dest)
strcpy:
    move $t0, $a0
    move $t1, $a1
    
strcpy_loop:
    lb $t2, 0($t1) #load the curr char from src
    sb $t2, 0($t0) #store the curr char to dest
    beq $t2, $zero, strcpy_done #if the char is null, done copying
    addi $t0, $t0, 1 #increment the dest pointer
    addi $t1, $t1, 1 #increment the src pointer
    j strcpy_loop
    
strcpy_done:
    jr $ra

# createNode: Creates a new node. arguments: $a0 = index, $a1 = name, $a2 = school, $a3 = team
#returns $v0 = pointer to new node
createNode:
    #save callee-saved registers and $ra
    addi $sp, $sp, -24
    sw $ra, 20($sp)
    sw $s0, 16($sp) # new node pointer
    sw $s1, 12($sp) # index
    sw $s2, 8($sp) # name
    sw $s3, 4($sp) # school
    sw $s4, 0($sp) # team
    
    #save args
    move $s1, $a0
    move $s2, $a1
    move $s3, $a2
    move $s4, $a3
    
    #allocate memory
    li $v0, 9
    li $a0, 200
    syscall
    move $s0, $v0 # save pointer to new node
    
    #set index
    sw $s1, 0($s0)
    
    #copy name
    addi $a0, $s0, 4
    move $a1, $s2
    jal strcpy
    
    #copy school
    addi $a0, $s0, 68
    move $a1, $s3
    jal strcpy
    
    #copy team
    addi $a0, $s0, 132
    move $a1, $s4
    jal strcpy
    
    #set next = NULL
    sw $zero, 196($s0)
    
    #return new node pointer
    move $v0, $s0
    
    #restore callee-saved registers and $ra
    lw $s4, 0($sp)
    lw $s3, 4($sp)
    lw $s2, 8($sp)
    lw $s1, 12($sp)
    lw $s0, 16($sp)
    lw $ra, 20($sp)
    addi $sp, $sp, 24
    jr $ra

#addNode: Adds a node to the end of the list. arguments: $a0 = address of head pointer, $a1 = new node
addNode:
    #save callee-saved registers
    addi $sp, $sp, -12
    sw $s0, 8($sp) # address of head pointer
    sw $s1, 4($sp) # new node
    sw $s2, 0($sp) # current node
    
    move $s0, $a0
    move $s1, $a1
    
    #load head pointer
    lw $t0, 0($s0)
    
    #if head is NULL, set head = newPlayer
    bne $t0, $zero, addNode_traverse
    sw $s1, 0($s0)
    j addNode_done
    
addNode_traverse:
    move $s2, $t0 # curr = head
    
addNode_loop:
    lw $t0, 196($s2) # curr->next
    beq $t0, $zero, addNode_insert
    move $s2, $t0 # curr = curr->next
    j addNode_loop
    
addNode_insert:
    sw $s1, 196($s2) # curr->next = newPlayer
    
addNode_done:
    #restore callee-saved registers
    lw $s2, 0($sp)
    lw $s1, 4($sp)
    lw $s0, 8($sp)
    addi $sp, $sp, 12
    jr $ra

# freeAllNodes: Frees all nodes in the list. arguments: $a0 = head pointer
freeAllNodes:
    #save callee-saved registers
    addi $sp, $sp, -8
    sw $s0, 4($sp) # head
    sw $s1, 0($sp) # temp
    
    move $s0, $a0
    
freeAllNodes_loop:
    beq $s0, $zero, freeAllNodes_done
    move $s1, $s0  # temp = head
    lw $s0, 196($s0)  # head = head->next
    j freeAllNodes_loop
    
freeAllNodes_done:
    #restore callee-saved registers
    lw $s1, 0($sp)
    lw $s0, 4($sp)
    addi $sp, $sp, 8
    jr $ra

# greaterAlphabetical: Compares two nodes. arguments: $a0 = node a, $a1 = node b
#returns: $v0 = 1 if a should come before b, 0 otherwise
greaterAlphabetical:
    #save callee-saved registers and $ra
    addi $sp, $sp, -16
    sw $ra, 12($sp)
    sw $s0, 8($sp) # node a
    sw $s1, 4($sp) # node b
    sw $s2, 0($sp) # strcmp result
    
    move $s0, $a0
    move $s1, $a1
    
    #compare schools
    addi $a0, $s0, 68  # a->school
    addi $a1, $s1, 68  # b->school
    jal strcmp
    move $s2, $v0
    
    #if schools are equal, compare indices
    bne $s2, $zero, greaterAlphabetical_compare
    
    #schools are equal, compare indices
    lw $t0, 0($s0) # a->index
    lw $t1, 0($s1) # b->index
    sub $t2, $t0, $t1 # t2 = a->index - b->index
    bltz $t2, greaterAlphabetical_true
    li $v0, 0  # return false (a->index >= b->index)
    j greaterAlphabetical_done
    
greaterAlphabetical_true:
    li $v0, 1  # return true (a->index < b->index)
    j greaterAlphabetical_done
    
greaterAlphabetical_compare:
    # Return strcmp(a->school, b->school) < 0
    bltz $s2, greaterAlphabetical_less
    li $v0, 0 # return false (school1 >= school2)
    j greaterAlphabetical_done
    
greaterAlphabetical_less:
    li $v0, 1  # return true (school1 < school2)
    
greaterAlphabetical_done:
    #restore callee-saved registers and $ra
    lw $s2, 0($sp)
    lw $s1, 4($sp)
    lw $s0, 8($sp)
    lw $ra, 12($sp)
    addi $sp, $sp, 16
    jr $ra

# sortedInsertNode: Inserts a node into a sorted list. arguments: $a0 = sorted list head, $a1 = new node
#returns: $v0 = new head of sorted list
sortedInsertNode:
    #save callee-saved registers and $ra
    addi $sp, $sp, -20
    sw $ra, 16($sp)
    sw $s0, 12($sp) # sorted
    sw $s1, 8($sp)# newPlayer
    sw $s2, 4($sp) # curr
    sw $s3, 0($sp) # temp
    
    move $s0, $a0
    move $s1, $a1
    
    #if sorted is NULL or newPlayer should come first
    bne $s0, $zero, sortedInsertNode_check
    
sortedInsertNode_insert_head:
    sw $s0, 196($s1) # newPlayer->next = sorted
    move $v0, $s1 # return newPlayer
    j sortedInsertNode_done
    
sortedInsertNode_check:
    #check if newPlayer should come before sorted
    move $a0, $s1 # newPlayer
    move $a1, $s0  # sorted
    jal greaterAlphabetical
    bne $v0, $zero, sortedInsertNode_insert_head
    
    #find insertion point
    move $s2, $s0 # curr = sorted
    
sortedInsertNode_loop:
    lw $s3, 196($s2) # curr->next
    beq $s3, $zero, sortedInsertNode_insert_here
    
    #check if newPlayer should come before curr->next
    move $a0, $s3 # curr->next
    move $a1, $s1 # newPlayer
    jal greaterAlphabetical
    beq $v0, $zero, sortedInsertNode_insert_here
    
    move $s2, $s3 # curr = curr->next
    j sortedInsertNode_loop
    
sortedInsertNode_insert_here:
    lw $t0, 196($s2) # curr->next
    sw $t0, 196($s1) # newPlayer->next = curr->next
    sw $s1, 196($s2) # curr->next = newPlayer
    move $v0, $s0 # return sorted
    
sortedInsertNode_done:
    #restore callee-saved registers and $ra
    lw $s3, 0($sp)
    lw $s2, 4($sp)
    lw $s1, 8($sp)
    lw $s0, 12($sp)
    lw $ra, 16($sp)
    addi $sp, $sp, 20
    jr $ra

# insertionSortNodes: Sorts a linked list using insertion sort. arguments: $a0 = head of unsorted list
#returns: $v0 = head of sorted list
insertionSortNodes:
    #save callee-saved registers and $ra
    addi $sp, $sp, -20
    sw $ra, 16($sp)
    sw $s0, 12($sp) # sorted
    sw $s1, 8($sp) # current
    sw $s2, 4($sp)# next
    sw $s3, 0($sp)
    
    li $s0, 0 # sorted = NULL
    move $s1, $a0 # current = head
    
insertionSortNodes_loop:
    beq $s1, $zero, insertionSortNodes_done
    
    lw $s2, 196($s1) # next = current->next
    
    #insert current into sorted list
    move $a0, $s0 # sorted
    move $a1, $s1 # current
    jal sortedInsertNode
    move $s0, $v0 # sorted = result
    
    move $s1, $s2 # current = next
    j insertionSortNodes_loop
    
insertionSortNodes_done:
    move $v0, $s0 # return sorted
    
    #restore callee-saved registers and $ra
    lw $s3, 0($sp)
    lw $s2, 4($sp)
    lw $s1, 8($sp)
    lw $s0, 12($sp)
    lw $ra, 16($sp)
    addi $sp, $sp, 20
    jr $ra

.data
    #Node structure offsets
    #index: 0 (4 bytes)
    #name: 4 (64 bytes)
    #school: 68 (64 bytes)
    #team: 132 (64 bytes)
    #next: 196 (4 bytes)
    #total: 200 bytes
    
    DONE_STR: .asciiz "DONE"
    NEWLINE: .asciiz "\n"
    OUTPUT_FMT: .asciiz ": "
    COMMA: .asciiz ", "
    