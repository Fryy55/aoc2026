%include "string.mac"
%include "ansi-colors.mac"

%include "string.inc"
%include "io.inc"


section .init_array alloc noexec write align=8
	dq alloc_init


section .rodata
	string allocErr, RED_LB"Failed to allocate memory, error code: "
	string deallocErr, RED_LB"Failed to deallocate memory, error code: "


section .bss
	brk resq 1


section .text
	global alloc
	global free
	global map
	global unmap


alloc_init:
	xor edi, edi
	mov eax, 12 ; brk
	syscall

	mov qword [brk], rax

	ret


; rax - code; rdi - selector (0: alloc/non-0: dealloc)
memFail:
	mov r8, rax

	lea rsi, [allocErr]
	mov edx, allocErrLen
	lea rax, [deallocErr]
	mov ecx, deallocErrLen

	test rdi, rdi
	cmovnz rsi, rax
	cmovnz edx, ecx

	mov edi, 2
	mov eax, 1 ; write
	syscall

	sub rsp, 32
	mov rsi, rsp
	mov rdi, r8
	call numToStr

	mov rdi, rsp
	call putsErr

	lea rsi, [ansiReset]
	mov edx, ansiResetLen
	mov eax, 1 ; write
	syscall

	mov edi, 1
	mov eax, 60 ; exit
	syscall


alloc:;(qw size) -> qw ptr for writing
	mov rsi, rdi

	mov rdi, qword [brk]
	mov rdx, rdi ; save ptr for ret
	add rdi, rsi

	; rdi set
	mov eax, 12 ; brk
	syscall

	mov rcx, rax ; returned ptr

	xor edi, edi ; alloc fail
	mov rax, -14 ; bad addr
	cmp rcx, rdx ; if unchanged
	je memFail

	mov qword [brk], rcx
	mov rax, rdx

	ret

free:;(qw size)
	mov rsi, rdi

	mov rdi, qword [brk]
	mov rdx, rdi ; save ptr for cmp
	sub rdi, rsi

	; rdi set
	mov eax, 12 ; brk
	syscall

	mov rcx, rax ; returned ptr

	mov edi, 1 ; dealloc fail
	mov rax, -14 ; bad addr
	cmp rcx, rdx ; if unchanged
	je memFail

	mov qword [brk], rcx

	ret


map:;(qw size) -> qw ptr
	lea rsi, [rdi + 8] ; length
	xor edi, edi ; addr
	mov edx, 0x3 ; prot (PROT_READ | PROT_WRITE; 0b01 | 0b10)
	mov r10d, 0x22 ; flags (MAP_ANONYMOUS | MAP_PRIVATE; 0x20 | 0x02)
	mov r8, -1 ; fd
	xor r9d, r9d ; offset
	mov eax, 9 ; mmap
	syscall

	; edi already 0 for alloc fail
	test rax, rax
	js memFail

	mov qword [rax], rsi ; write size
	add rax, 8
	ret

unmap:;(qw ptr)
	sub rdi, 8 ; return to og ptr

	mov rsi, qword [rdi]
	mov eax, 11 ; munmap
	syscall

	mov edi, 1 ; dealloc fail
	test rax, rax
	js memFail

	ret