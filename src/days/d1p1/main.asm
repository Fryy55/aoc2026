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

	; zero init
	mov qword [rsp], 0
	mov dword [r12], 0
	mov word [r12 + 4], 0

	xor ecx, ecx ; cur index
	.findMaxLoop:
	movzx edx, word [rbx + rcx*2] ; dx - cur val for comparison
	cmp word [r12], dx ; max1 >= dx: maybe 2nd max
	jae .try2ndMax
	; max1 < dx; dx is new max1
	mov eax, dword [rsp]
	mov dword [rsp + 2], eax
	mov eax, dword [r12]
	mov dword [r12 + 2], eax ; shift max1;max2 -> max2;max3
	mov word [rsp], cx
	mov word [r12], dx ; save max1
	jmp .contMaxLoop

	.try2ndMax:
	cmp word [r12 + 2], dx ; max2 >= dx: maybe 3rd max
	jae .try3rdMax
	; max2 < dx; dx is new max2
	;* max2L max2H max3L max3H
	;* loaded as m3H m3L m2H m2L
	;* shift left by 16 bits => m2H m3L 0 0 => 0 0 m2L m2H aka shift max2 -> max3
	shl dword [rsp + 2], 16
	shl dword [r12 + 2], 16
	mov word [rsp + 2], cx
	mov word [r12 + 2], dx ; save max2
	jmp .contMaxLoop

	.try3rdMax:
	cmp word [r12 + 4], dx ; max3 >= dx: skip
	jae .contMaxLoop
	; max3 < dx; dx is new max3
	mov word [rsp + 4], cx
	mov word [r12 + 4], dx ; save max3

	.contMaxLoop:
	inc ecx
	cmp ecx, 1024
	jb .findMaxLoop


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