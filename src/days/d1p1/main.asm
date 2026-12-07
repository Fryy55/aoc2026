%include "string.mac"


section .rodata
	string msg, "hi world", 0xa


section .text
	global _start

_start:
	mov edi, 1
	lea rsi, [msg]
	mov edx, msgLen
	mov eax, 1 ; write
	syscall

	xor edi, edi
	mov eax, 60 ; exit
	syscall