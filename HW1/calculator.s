.data
input1: .asciiz "Please enter option (1: add, 2: sub, 3: mul): "
input2: .asciiz "Please enter the first number: "
input3: .asciiz "Please enter the second number: "
result: .asciiz "The calculation result is: "

.text
.globl main
main:

    li $v0, 4
    la $a0, input1
    syscall

    li $v0, 5
    syscall
    move $t0, $v0 
    li $v0, 4
    la $a0, input2
    syscall
    li $v0, 5
    syscall
    move $t1, $v0  
    
    
    li $v0, 4
    la $a0, input3
    syscall

    li $v0, 5
    syscall
    move $t2, $v0
    beq $t0, 1, addition
    beq $t0, 2, subtraction
    beq $t0, 3, multiplication

addition:
    add $t3, $t1, $t2
    j print_result

subtraction:
    sub $t3, $t1, $t2
    j print_result

multiplication:
    mult $t1, $t2
    mflo $t3
    j print_result

print_result:

    li $v0, 4
    la $a0, result
    syscall
    li $v0, 1
    move $a0, $t3
    syscall
    li $v0, 10
    syscall
