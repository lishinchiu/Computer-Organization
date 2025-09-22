.data
input: .asciiz "Please input a number: "
result: .asciiz "The result of fibonacci(n) is "
newline: .asciiz "\n"
test: .asciiz "test"
.text
.globl main
main:
    li $v0, 4
    la $a0, input
    syscall

    li $v0, 5
    syscall
    
    move $a0, $v0 
    
    subi $a0,$a0,1
    beq $a0,$zero exception
    li $v0, 0
    jal fib
    j exit

fib:
    addi $sp, $sp, -8
    sw $ra, 0($sp)
    sw $a0, 4($sp)

    slti $t0, $a0, 3 
    beq $t0, $zero, L1 
    add $v0, $v0, $a0 
    addi $sp, $sp, 8 
    jr $ra 

L1:
    addi $a0, $a0, -1
    jal fib
    addi $a0, $a0, -1 
    jal fib
    lw $a0, 4($sp)
    lw $ra, 0($sp)
    addi, $sp, $sp, 8
    jr $ra
exception:
	li $v0,1
exit:
    move $t1, $v0 
    li $v0, 4
    la $a0, result
    syscall
    move $a0, $t1 
    li $v0, 1
    syscall