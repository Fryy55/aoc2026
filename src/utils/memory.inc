%ifndef MEMORY_INC
%define MEMORY_INC


; super lame leaking allocator
; basically just another stack   my brother just another me
; improve if needed
extern alloc;(qw size) -> qw ptr for writing

extern free;(qw size)


; ret ptr is probably 8 bytes aligned (0x...008)
extern map;(qw size) -> qw ptr

extern unmap;(qw ptr)


%endif ; MEMORY_INC