.data
input: .asciiz "Please input a number: "
isprime: .asciiz "It's a prime\n"
notprime: .asciiz "It's not a prime\n"

.text
.globl main
main:
    li $v0, 4
    la $a0, input
    syscall

    li $v0, 5
    syscall
    move $a0, $v0
    jal prime
exit_program:

    li $v0, 10
    syscall

prime:
    slti $t1,$a0,2 
    bne $t1,0,not_prime
    li $v0, 2 

loop:
    move $t0, $v0 
    mul $t1, $t0, $t0
    
    bgt $t1, $a0, return_prime
    div $a0, $t0
    mfhi $t2

    beq $t2,$zero, not_prime 
    addi $v0, $v0, 1
    
    j loop

return_prime:
    li $v0, 4
    la $a0, isprime
    syscall
    j exit_program

not_prime:
    li $v0, 4
    la $a0, notprime
    syscall
    j exit_program
