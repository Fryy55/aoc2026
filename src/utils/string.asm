section .rodata
	div10Imm dq 0x199999999999999a ; ceil(2^64/10)


section .text
	global strLen

	global numToStr
	global strToNum


strLen:;(qw(char*) zStr) -> qw length w/o null
	mov rcx, -1
	xor eax, eax
	; rdi: str, al: 0x00
	; rflags: al - byte [str]; ZF = 1 when null term

	; a  b  c  d  e  \0
	; -1 -2 -3 -4 -5 -6
	; ~rcx = -rcx - 1
	repnz scasb
	not rcx

	; rcx is decremented before ZF is checked, so final value includes null term
	lea rax, [rcx - 1]
	ret


numToStr:;(qw x, qw(char*) buf) -> qw written size (w/o null term)
	test rdi, rdi
	jns .skipSign
	mov byte [rsi], '-'
	inc rsi
	neg rdi

	.skipSign:
	mov rdx, rdi
	xor ecx, ecx
	mov rdi, rsp

	; ecx: digit count
	; rdx: cur val (always signed => less than 2^64)
	; rax: scratch
	; r8: old val (temp)
	; rdi: red zone stack buf ptr
	.loopConv:
	; rdx | q = rdx / 10 = rdx * M >> 64 (rdx)
	;? rdx < 2^64
	;? k = 64; M = ceil(2^64/10)
	mov rax, rdx
	mov r8, rdx
	mul qword [div10Imm]

	; r8 | r + 0x30 = r8 - 10 * rdx + 0x30
	lea rax, [rdx + rdx*4 - 0x18]
	shl rax, 1
	sub r8, rax

	; rdx: val
	; r8: dig
	inc ecx
	dec rdi
	mov eax, r8d
	mov byte [rdi], al
	test rdx, rdx
	jnz .loopConv

	;* 14
	;* stack
	;      4    v
	; ->   1
	;* dest
	;    0x00
	;    ['4']
	; -> ['1']  ^

	mov byte [rsi + rcx], 0x00

	; rdi: red zone, points to head
	; rsi: out buf, points to free
	xchg rsi, rdi

	; rcx already has the count
	mov rax, rcx ; save for ret
	rep movsb

	ret


strToNum:;(qw(char*) str) -> qw num
	mov r8d, 1 ; sign reg

	cmp byte [rdi], '-'
	jne .skipSign
	mov r8, -1
	inc rdi

	.skipSign:
	xor ecx, ecx ; digit counter

	.convLoop:
	movzx edx, byte [rdi]
	sub edx, 0x30 ; [0x30;0x39] -> [0x00;0x09] => dl <= 9 for acceptable

	cmp dl, 9
	ja .contConv

	dec rsp
	mov byte [rsp], dl

	inc ecx
	inc rdi
	jmp .convLoop

	.contConv:

	xor r9d, r9d ; ret val
	mov esi, 1 ; cur factor
	.multLoop:
	test ecx, ecx
	jz .contMult

	movzx eax, byte [rsp]
	mul rsi
	add r9, rax

	; increase factor
	lea rsi, [rsi + rsi*4]
	shl rsi, 1

	inc rsp
	dec ecx
	jmp .multLoop

	.contMult:

	imul r9, r8 ; apply sign
	mov rax, r9
	ret