%include "string.mac"
%include "ansi.mac"


section .rodata
	string ansiReset, ansi("0")

	global ansiReset
	global ansiResetLen