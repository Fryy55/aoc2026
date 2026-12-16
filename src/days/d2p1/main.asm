%include "io.inc"
%include "memory.inc"
%include "string.inc"


section .rodata
	path db "../data/d2/input.txt", 0x0

	;* r 72  0111'0010
	;* o 6f  0110'1111
	;* y 79  0111'1001
	;* g 67  0110'0111
	;* b 62  0110'0010
	;* v 76  0111'0110
	; - 62:
	;* r 10  0001'0000 -> 1
	;* o 0d  0000'1101 -> 2
	;* y 17  0001'0111 -> 3
	;* g 05  0000'0101 -> 4
	;* b 00  0000'0000 -> 5
	;* v 14  0001'0100 -> 6
	chrTransLUT db 0x05, 0x00, 0x00, 0x00 ; 00-03
				db 0x00, 0x04, 0x00, 0x00 ; 04-07
				db 0x00, 0x00, 0x00, 0x00 ; 08-0b
				db 0x00, 0x02, 0x00, 0x00 ; 0c-0f
				db 0x01, 0x00, 0x00, 0x00 ; 10-13
				db 0x06, 0x00, 0x00, 0x03 ; 14-17


section .text
	global main

main:
	lea rdi, [path]
	call openRead

	mov edi, eax
	call mapFileRead

	mov edi, eax
	call close


	mov edi, 2048
	call alloc
	push rax ; buf

	mov rdi, rax
	call readWord

	pop rsi ; buf
	mov edi, 1 ; cur state
	xor eax, eax ; ans
	.parseLoop:
	movzx edx, byte [rsi] ; val
	test edx, edx
	jz .parseCont

	sub edx, 0x62
	movzx edx, byte [abs chrTransLUT + rdx] ; edx: next (1-6)
	mov ebx, edx ; save next

	;? roygbv
	;? 123456
	;?
	;? if cur state < next waypoint, ans += next - cur
	;? else ans += next + 6 - cur
	cmp edi, edx
	jnb .else
	sub edx, edi ; next -= cur
	add rax, rdx
	jmp .parseFin

	.else:
	sub rdx, rdi ; next -= cur
	lea rax, [rax + rdx + 6]

	.parseFin:
	mov edi, ebx ; new cur state
	inc rsi
	jmp .parseLoop

	.parseCont:

	sub rsp, 32
	mov rdi, rax
	mov rsi, rsp
	call numToStr

	mov rdi, rsp
	call putsOut

	mov edi, 2048
	call free
	mov rsp, rbp
	ret