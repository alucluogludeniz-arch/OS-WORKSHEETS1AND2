; task 1 - adds 2 numbers from memory and prints it
; (from lecture slide 18)

%include "asm_io.inc"

segment .data
integer1 dd 15
integer2 dd 6

segment .bss
result resd 1

segment .text
global asm_main
asm_main:
    pusha

    mov eax, [integer1]   ; eax = 15
    add eax, [integer2]   ; eax = 15 + 6
    mov [result], eax
    call print_int        ; prints eax
    call print_nl

    popa
    mov eax, 0
    ret
