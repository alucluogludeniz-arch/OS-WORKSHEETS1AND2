; practice for loops - counts 1 to 5 then 10 down to 1

%include "asm_io.inc"

segment .text
global asm_main
asm_main:
    pusha

    mov ecx, 1
up:
    cmp ecx, 5
    jg up_end
    mov eax, ecx
    call print_int
    call print_nl
    inc ecx
    jmp up
up_end:

    mov ecx, 10
down:
    cmp ecx, 1
    jl down_end
    mov eax, ecx
    call print_int
    call print_nl
    dec ecx
    jmp down
down_end:

    popa
    mov eax, 0
    ret
