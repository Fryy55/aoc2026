%include "io.inc"
%include "string.inc"


section .rodata
	path db "../data/d3/input.txt", 0x0


section .bss align=4
	ans resd 1


section .text
	global main


main:
	lea rdi, [path]
	call openRead

	mov edi, eax
	call mapFileRead

	mov edi, eax
	call close


	sub rsp, 0x16_000 ; 16 pages; 64 KiB
	; rsp: input buf ptr

	mov rdi, rsp
	call readWord

	mov rdi, rsp
	call strLen
	mov r12d, eax ; one side

	mov rbx, rsp ; cur buf ptr
	.readLoop:
	add rbx, r12 ; cur buf ptr += side

	mov rdi, rbx
	call readWord
	test eax, eax
	jnz .readLoop


	;* indexing: arr[i][j] = *(arr + i*N + j) = [rsp + offset + j]
	;* r13: offset
	;* r14: j (in [0;r12-1])
	;* r15: max offset
	xor r13d, r13d
	xor r14d, r14d
	mov r15d, r12d
	imul r15d, r12d

	.countLoop:
	lea rax, [rsp + r13]
	cmp byte [rax + r14], '#'
	jne .countFin

	mov edi, r13d
	mov esi, r14d
	mov rdx, rsp
	call testSquare

	.countFin:
	inc r14d
	lea eax, [r12d - 1]
	cmp r14d, eax
	jb .countLoop
	xor r14d, r14d
	add r13d, r12d ; inc offset
	cmp r13d, r15d
	jb .countLoop

	mov edi, dword [ans]
	mov rsi, rsp
	call numToStr

	mov rdi, rsp
	call putsOut

	mov rsp, rbp
	ret


; r12: side
; r15: max offset
testSquare:;(qw offset, qw j, qw bufPtr)
	; rdi: offset
	; rsi: j
	; rdx: buf
	push rbp

	; rbp: addition onto offset being tested
	; rcx: addition onto j being tested
	xor ebp, ebp
	mov ecx, 1
	.scanLoop:
	;* rsi
	;*  v
	;* .#...
	;* ....# 1.
	;* .....
	;* #.... 3.
	;* ...#. 2.
	;
	;* 1     rbp = 1*n; rcx = 3
	;* 1->2  rbp = 3*n; rcx = -1
	;* 2->3  rbp = -1*n; rcx = -3
	push rbp
	push rcx ; save current values for next iterations

	; 1 (checked already)
	lea r8d, [rdi + rbp] ; offset
	lea r9d, [rsi + rcx] ; j

	lea eax, [r8 + r9] ; full offset
	cmp byte [rdx + rax], '#'
	jne .scanFin

	; 2
	xchg ebp, ecx
	imul rbp, r12
	neg rcx

	; div rcx by n
	push rdx
	mov rax, rcx
	cqo
	idiv r12
	pop rdx
	mov rcx, rax

	add r8, rbp
	cmp r8d, r15d
	jae .scanFin
	add r9, rcx
	cmp r9d, r12d
	jae .scanFin

	lea eax, [r8 + r9]
	cmp byte [rdx + rax], '#'
	jne .scanFin
	add r11d, eax

	; 3
	xchg rbp, rcx
	imul rbp, r12
	neg rcx

	; div rcx by n
	push rdx
	mov rax, rcx
	cqo
	idiv r12
	pop rdx
	mov rcx, rax

	add r8, rbp
	cmp r8d, r15d
	jae .scanFin
	add r9, rcx
	cmp r9d, r12d
	jae .scanFin

	lea eax, [r8 + r9]
	cmp byte [rdx + rax], '#'
	jne .scanFin

	; everything passed
	inc dword [ans]

	.scanFin:
	pop rcx
	pop rbp ; restore untampered values

	inc ecx
	lea eax, [rsi + rcx]
	cmp eax, r12d
	jb .scanLoop
	mov ecx, 1
	add ebp, r12d
	lea eax, [rdi + rbp]
	cmp eax, r15d

	jb .scanLoop

	pop rbp
	ret