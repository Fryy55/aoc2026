extern __init_array_start
extern __init_array_end


section .text
	global _start

	extern main

_start:
	lea rbx, [__init_array_start]
	lea r12, [__init_array_end]

	.initArrayCalls:
	cmp rbx, r12
	jae .skipInitArr

	call [rbx]
	add rbx, 8

	jmp .initArrayCalls

	.skipInitArr:
	lea rbp, [rsp - 8] ; preload main rbp (+retaddr push; rbp points to retaddr)
	call main

	xor edi, edi
	mov eax, 60 ; exit
	syscall