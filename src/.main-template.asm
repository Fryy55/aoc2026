extern __init_array_start
extern __init_array_end


section .text
	global _start

_start:
	lea rbx, [__init_array_start]
	lea r12, [__init_array_end]

	.initArrayCalls:
	cmp rbx, r12
	jae .main

	call [rbx]
	add rbx, 8

	jmp .initArrayCalls


	.main:
	

	xor edi, edi
	mov eax, 60 ; exit
	syscall