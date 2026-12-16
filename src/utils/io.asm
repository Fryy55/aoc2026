%include "string.mac"
%include "ansi-colors.mac"

%include "string.inc"


section .bss align=8
	curFileSeek resq 1
	curFileEnd resq 1
	curFileFd resd 1


section .rodata
	string openReadErr1, RED_LB"Failed to open file '"
	string openReadErr2, "' for reading",RST, 0xa

	string fileStatErr, RED_LB"Failed to get stats for file descriptor "
	string mapFileErr, RED_LB"Failed to map file descriptor "
	string closeFileErr, YLW_LB"Failed to close file descriptor "
	string errCode, ", error code: "


section .text
	global openRead
	global close

	global getCurFile
	global setCurFile

	global mapFileRead
	global readWord

	global puts
	global putsOut
	global putsErr


openRead:;(qw(char*) path) -> dw fd
	xor esi, esi ; O_RDONLY; 0x0
	; mode (rdx) is ignored for reads
	mov eax, 2 ; open
	syscall

	test eax, eax
	js .openReadErr
	ret

	.openReadErr:
	mov r8, rdi ; saved rdi (path ptr)

	mov edi, 2
	lea rsi, [openReadErr1]
	mov edx, openReadErr1Len
	mov eax, 1 ; write
	syscall

	mov rdi, r8
	push r8
	call strLen
	pop rsi

	mov edi, 2
	; rsi set
	mov rdx, rax
	mov eax, 1 ; write
	syscall

	lea rsi, [openReadErr2]
	mov edx, openReadErr2Len
	mov eax, 1 ; write
	syscall

	mov edi, 1
	mov eax, 60 ; exit
	syscall

close:;(dw fd)
	mov eax, 3 ; close
	syscall

	test rax, rax
	jnz .fail
	ret

	.fail:
	; edi: failed fd
	; rax: code
	mov r8d, edi ; save fd
	push rbx
	mov rbx, rax ; save err code

	mov edi, 2
	lea rsi, [closeFileErr]
	mov edx, closeFileErrLen
	mov eax, 1 ; write
	syscall

	sub rsp, 32
	mov edi, r8d
	mov rsi, rsp
	call numToStr

	mov rdi, rsp
	call strLen

	mov edi, 2
	mov rsi, rsp
	mov edx, eax
	mov eax, 1 ; write
	syscall

	lea rsi, [errCode]
	mov edx, errCodeLen
	mov eax, 1 ; write
	syscall

	mov rdi, rbx
	mov rsi, rsp
	call numToStr

	mov rdi, rsp
	call putsErr

	lea rsi, [ansiReset]
	mov edx, ansiResetLen
	mov eax, 1 ; write
	syscall

	add rsp, 32
	pop rbx
	ret


getCurFile:;(qw(file*) hidPtr) -> qw hid ptr
	movdqa xmm0, [curFileSeek]
	movdqu [rdi], xmm0

	mov esi, dword [curFileFd]
	mov dword [rdi + 16], esi

	mov rax, rdi
	ret

setCurFile:;(qw(file*) fileInfo)
	movdqu xmm0, [rdi]
	movdqa [curFileSeek], xmm0

	mov esi, dword [rdi + 16]
	mov dword [curFileFd], esi

	ret


mapFileRead:;(dw fd) -> dw fd
	push rbp
	mov rbp, rsp

	;struct stat {
	; +0   __kernel_ulong_t   st_dev;         8  Device.
	; +8   __kernel_ulong_t   st_ino;         8  File serial number.
	; +16  __kernel_ulong_t   st_nlink;       8  Link count.

	; +24  unsigned int       st_mode;        4  File mode.
	; +28  unsigned int       st_uid;         4  User ID of the file's owner.
	; +32  unsigned int       st_gid;         4  Group ID of the file's group.
	; +36  unsigned int       __pad0;         4
	; +40  __kernel_ulong_t   st_rdev;        8  Device number, if device.
	; +48  __kernel_long_t    st_size;        8  Size of file, in bytes.
	; +56  __kernel_long_t    st_blksize;     8  Optimal block size for I/O.
	; +64  __kernel_long_t    st_blocks;      8  Number 512-byte blocks allocated.

	; +72  __kernel_ulong_t   st_atime;       8  Time of last access.
	; +80  __kernel_ulong_t   st_atime_nsec;  8
	; +88  __kernel_ulong_t   st_mtime;       8  Time of last modification.
	; +96  __kernel_ulong_t   st_mtime_nsec;  8
	; +104 __kernel_ulong_t   st_ctime;       8  Time of last status change.
	; +112 __kernel_ulong_t   st_ctime_nsec;  8
	; +120 __kernel_long_t    __unused[3];    24
	;};                                      144
	and rsp, -8
	sub rsp, 144

	; fd set already
	mov rsi, rsp
	mov eax, 5 ; fstat
	syscall

	test rax, rax
	js .fstatFail

	mov r8d, edi ; fd
	xor edi, edi ; addr
	mov rsi, qword [rsp + 48] ; length
	mov edx, 0x1 ; prot (PROT_READ; 0x1)
	mov r10d, 0x2 ; flags (MAP_PRIVATE; 0x2)
	xor r9d, r9d ; offset
	mov eax, 9 ; mmap
	syscall

	test rax, rax
	js .mapFail

	; populate file info
	mov qword [curFileSeek], rax
	add rax, rsi ; len
	mov qword [curFileEnd], rax
	mov dword [curFileFd], r8d

	mov eax, r8d ; fd ret
	mov rsp, rbp
	pop rbp
	ret

	.fstatFail:
	; edi: failed fd
	; rax: code
	mov rbx, rax ; save err code
	mov r8d, edi ; save fd

	mov edi, 2
	lea rsi, [fileStatErr]
	mov edx, fileStatErrLen
	mov eax, 1 ; write
	syscall

	jmp .commonFail

	.mapFail:
	; r8d: failed fd
	; rax: code
	mov rbx, rax ; save err code

	mov edi, 2
	lea rsi, [mapFileErr]
	mov edx, mapFileErrLen
	mov eax, 1 ; write
	syscall

	.commonFail:
	sub rsp, 32
	mov edi, r8d
	mov rsi, rsp
	call numToStr

	mov rdi, rsp
	call strLen

	mov edi, 2
	mov rsi, rsp
	mov edx, eax
	mov eax, 1 ; write
	syscall

	lea rsi, [errCode]
	mov edx, errCodeLen
	mov eax, 1 ; write
	syscall

	mov rdi, rbx
	mov rsi, rsp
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


readWord:;(qw(char*) buf) -> read size on read/0 on eof
	xor eax, eax ; char count
	mov rsi, [curFileSeek]
	mov rcx, [curFileEnd]

	.readLoop:
	cmp rcx, rsi ; end <= seek
	jbe .ret

	movzx edx, byte [rsi]
	inc rsi
	sub edx, 0x21 ; [0x21;0x7e] -> [0x00;0x5d] => dl <= 5d for acceptable

	cmp dl, 0x5d
	ja .nonPrint
	add edx, 0x21

	mov byte [rdi], dl
	inc rdi
	inc rax
	jmp .readLoop

	.nonPrint:
	test rax, rax
	jz .readLoop ; keep reading if leading slop

	.ret:
	; count already in rax
	mov qword [curFileSeek], rsi
	mov byte [rdi], 0x0

	ret


puts:;(qw(char*) str, dw fd)
	push rdi ; addr
	push rsi ; fd
	call strLen

	pop rdi ; fd
	pop rsi ; addr
	mov rdx, rax ; len
	mov eax, 1 ; write
	syscall

	lea rsi, [openReadErr2 + openReadErr2Len - 1] ; newline
	mov edx, 1
	mov eax, 1 ; write
	syscall

	ret

putsOut:;(qw(char*) str)
	mov esi, 1
	jmp puts

putsErr:;(qw(char*) str)
	mov esi, 2
	jmp puts