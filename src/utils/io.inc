%ifndef IO_INC
%define IO_INC


;* open syscall synapsis
; flags:
;   r  0x0
;   w  0x1
;   rw 0x2
;
;   create if doesn't exist   0x40
;   fail if exists            0x80
;   no controlling tty        0x100
;   truncate existing file    0x200
;   append writes             0x400
;   non-blocking i/o          0x800
;   sync data writes          0x1000
;   cache-bypassing i/o       0x4000
;   large files               0x8000
;   fail if not dir           0x10000
;   don't follow symlinks     0x20000
;   no access time update     0x40000
;   close on execve           0x80000
;   sync metadata writes      0x101000
;   fd only for path ops      0x200000
;
;   unnamed temp file         0x410000
; mode is octal unix style dac

extern openRead;(qw(char*) path) -> dw fd

; handles errors
extern close;(dw fd)


;* stateful file utilities

; struct file {
;  +0   qw seek;   8
;  +8   qw end;    8
;  +16  dw fd;     4
; };              20 [packed]

; get current file info
extern getCurFile;(qw(file*) hidPtr) -> qw hid ptr
; set current file info
extern setCurFile;(qw(file*) fileInfo)

; overwrites cur open file
extern mapFileRead;(dw fd) -> dw fd (for easy close)

; operates on cur open file
; doesn't check boundaries, verify input format beforehand
; null terminates
extern readWord;(qw(char*) buf) -> read size on read/0 on eof


; puts family writes newline and leaves rdi as used fd
extern puts;(qw(char*) str, dw fd)

extern putsOut;(qw(char*) str)
extern putsErr;(qw(char*) str)


%endif ; IO_INC