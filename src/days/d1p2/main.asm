%include "memory.inc"
%include "io.inc"
%include "string.inc"


section .rodata
	path db "../data/d1/input.txt", 0x0


section .text
	global main

main:
	mov edi, 2048 ; a bit overkill but nice power of 2 (assuming max count <= 2^16)
	call map ; need guaranteed zero-init
	mov rbx, rax

	lea rdi, [path]
	call openRead

	mov edi, eax
	call mapFileRead

	mov edi, eax
	call close


	sub rsp, 8
	.readLoop:
	mov rdi, rsp
	call readWord
	test eax, eax
	jz .readCont

	mov rdi, rsp
	call strToNum

	inc word [rbx + rax*2]

	jmp .readLoop

	.readCont:


	; rsp 3 words - indexes (numbers)
	; r12 3 words - values
	mov edi, 6
	call alloc
	mov r12, rax

	; init (zero for ind, max for values)
	mov qword [rsp], 0
	mov dword [r12], 0xffff_ffff
	mov word [r12 + 4], 0xffff

	xor ecx, ecx ; cur index
	.findMinLoop:
	movzx edx, word [rbx + rcx*2] ; dx - cur val for comparison
	test edx, edx ; skip if never appeared
	jz .contMinLoop

	cmp word [r12], dx ; min1 <= dx: maybe 2nd min
	jbe .try2ndMin
	; min1 > dx; dx is new min1
	mov eax, dword [rsp]
	mov dword [rsp + 2], eax
	mov eax, dword [r12]
	mov dword [r12 + 2], eax ; shift min1;min2 -> min2;min3
	mov word [rsp], cx
	mov word [r12], dx ; save min1
	jmp .contMinLoop

	.try2ndMin:
	cmp word [r12 + 2], dx ; min2 <= dx: maybe 3rd min
	jbe .try3rdMin
	; min2 > dx; dx is new min2
	;* min2L min2H min3L min3H
	;* loaded as m3H m3L m2H m2L
	;* shift left by 16 bits => m2H m3L 0 0 => 0 0 m2L m2H aka shift min2 -> min3
	shl dword [rsp + 2], 16
	shl dword [r12 + 2], 16
	mov word [rsp + 2], cx
	mov word [r12 + 2], dx ; save min2
	jmp .contMinLoop

	.try3rdMin:
	cmp word [r12 + 4], dx ; min3 <= dx: skip
	jbe .contMinLoop
	; min3 > dx; dx is new min3
	mov word [rsp + 4], cx
	mov word [r12 + 4], dx ; save min3

	.contMinLoop:
	inc ecx
	cmp ecx, 1024
	jb .findMinLoop


	; rsp stores answers
	movzx eax, word [rsp]
	movzx edx, word [rsp + 2]
	mul edx
	; res in eax
	movzx rdx, word [rsp + 4]
	mul rdx

	sub rsp, 24
	mov rdi, rax
	mov rsi, rsp
	call numToStr

	mov rdi, rsp
	call putsOut


	mov edi, 6
	call free
	mov rdi, rbx
	call unmap
	mov rsp, rbp
	ret