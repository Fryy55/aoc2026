%ifndef MEMORY_INC
%define MEMORY_INC


; super lame leaking allocator
; basically just another stack   my brother just another me
; improve if needed
extern alloc;(qw size) -> qw ptr

extern free;(qw size) -> qw ptr to new brk


; ret ptr is probably 8 bytes aligned (0x...008)
extern map;(qw size) -> qw ptr/negative err code

extern unmap;(qw ptr) -> 0/negative err code


%endif ; MEMORY_INC