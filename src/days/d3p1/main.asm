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
	cmp r13d, r15d
	jae .countCont

	lea rax, [rsp + r13]
	cmp byte [rax + r14], '#'
	jne .countFin

	mov edi, r13d
	mov esi, r14d
	mov rdx, rsp
	call testSquare

	.countFin:
	inc r14d
	cmp r14d, r12d
	jb .countLoop
	xor r14d, r14d
	add r13d, r12d ; inc offset
	jmp .countLoop

	.countCont:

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

	mov r8d, esi ; save j to check against
	.linScanLoop:
	inc esi
	cmp esi, r12d
	jae .ret

	lea rax, [rdx + rdi]
	cmp byte [rax + rsi], '#'
	jne .linScanLoop

	; rcx: size of needed deviation from og indexes (rdi, r8)
	mov ecx, esi
	sub ecx, r8d

	imul ecx, r12d ; rcx: offset deviation
	add ecx, edi ; rcx: new offset
	cmp ecx, r15d
	jae .linScanLoop

	; new indexes: rcx (bottom row) and rsi (right col)
	;*  r8   rsi
	;*  #     # rdi
	;
	;
	;*  #     # rcx
	;? [rdi,r8] and [rdi, rsi] (first row) already confirmed

	lea rax, [rdx + rcx] ; bottom row ptr
	
	cmp byte [rax + r8], '#'
	jne .linScanLoop

	cmp byte [rax + rsi], '#'
	jne .linScanLoop

	; everything passed
	inc dword [ans]

	jmp .linScanLoop

	.ret:
	ret