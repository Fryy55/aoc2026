section .init_array alloc noexec write align=8
	dq alloc_init


section .bss
	brk resq 1


section .text
	global alloc


alloc_init:
	xor edi, edi
	mov eax, 12 ; brk
	syscall

	mov qword [brk], rax

	ret


alloc:;(qw size) -> qw ptr
	mov rsi, rdi

	mov rdi, qword [brk]
	add rdi, rsi

	; rdi set
	mov eax, 12 ; brk
	syscall

	mov qword [brk], rax

	ret

free:;(qw size)
mov rsi, rdi

	mov rdi, qword [brk]
	sub rdi, rsi

	; rdi set
	mov eax, 12 ; brk
	syscall

	mov qword [brk], rax

	ret


map:;(qw size) -> qw ptr
	mov rsi, rdi ; length
	xor edi, edi ; addr
	mov edx, 0x3 ; prot (PROT_READ | PROT_WRITE; 0b01 | 0b10)
	mov r10d, 0x22 ; flags (MAP_ANONYMOUS | MAP_PRIVATE; 0x20 | 0x02)
	mov r8, -1 ; fd
	xor r9d, r9d ; offset
	mov eax, 9 ; mmap
	syscall

	test rax, rax
	jns .validPtr
	ret

	.validPtr:
	mov qword [rax], rsi ; write size
	add rax, 8
	ret

unmap:;(qw ptr)
	sub rdi, 8 ; return to og ptr

	mov rsi, qword [rdi]
	mov eax, 11 ; munmap
	syscall

	ret