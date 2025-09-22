.data
option: .asciiz "Please enter option (1: triangle, 2: inverted triangle): "
size: .asciiz "Please input a triangle size: "
star: .asciiz "*"
spac:.asciiz " "
newline: .asciiz "\n"
test:.asciiz "here"
.text
.globl main
main:
    li $v0, 4
    la $a0, option
    syscall
    li $v0, 5
    syscall
    move $t0, $v0
    li $v0, 4
    la $a0, size
    syscall
    li $v0, 5
    syscall
    move $t1, $v0 
    li $t2, 0 

print_loop:
    bge $t2, $t1, exit_program 
	#$t1=n,$t2=i
    beq $t0, 1, print_triangle  
    
    sub $t3, $t1, $t2    
    subi $t3,$t3,1         #n - i - 1=l
    move $t6, $t3
    j print_layer

print_triangle:
    move $t6, $t2 

print_layer:

    li $t4,1
    sub $t5,$t1,$t6

spaces_loop:

#$a0=l #$t4=j #$t5=n-l
    beq $t4 $t5 spaces_loop_end
    
    li $v0, 4
    la $a0, spac
    syscall
    addi $t4, $t4, 1
    
    blt $t4, $t5, spaces_loop
    
spaces_loop_end:
#$t4=n-l=j $t5=n+l
    sub $t4,$t1,$t6
    add $t5,$t1,$t6

stars_loop:
    li $v0, 4
    la $a0, star
    syscall
    addi $t4, $t4, 1
    blt $t5, $t4, stars_loop_end
    j stars_loop
    
stars_loop_end:
    li $v0, 4
    la $a0, newline
    syscall

    addi $t2, $t2, 1
    j print_loop

exit:
