; task 2 - array of 100 numbers (1 to 100) and the sum of them

%include "asm_io.inc"

segment .data
sum_msg db "Sum of the array: ", 0

segment .bss
array resd 100            ; 100 ints, 4 bytes each

segment .text
global asm_main
asm_main:
    pusha

    ; fill the array, array[i] = i+1
    mov ecx, 0
fill:
    cmp ecx, 100
    jge fill_end
    mov eax, ecx
    inc eax
    mov [array + ecx*4], eax   ; *4 because each int is 4 bytes
    inc ecx
    jmp fill
fill_end:

    ; add them up, total is in ebx (eax is needed for printing)
    mov ebx, 0
    mov ecx, 0
sum:
    cmp ecx, 100
    jge sum_end
    add ebx, [array + ecx*4]
    inc ecx
    jmp sum
sum_end:

    mov eax, sum_msg
    call print_string
    mov eax, ebx
    call print_int
    call print_nl

    popa
    mov eax, 0
    ret
