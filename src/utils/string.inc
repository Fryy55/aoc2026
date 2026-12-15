%ifndef STRING_INC
%define STRING_INC


extern strLen;(qw(char*) zStr) -> qw length w/o null

; null terminates
; buf bounds aren't checked
; possibly handles edge cases poorly (with large neg numbers)
extern numToStr;(qw x, qw(char*) buf) -> qw written size (w/o null term)

; parses until the first non-ascii-num char
; returns 0 if can't parse at all probably idk
; no idea what happens if number is too long (aka ub)
extern strToNum;(qw(char*) str) -> qw num


%endif ; STRING_INC