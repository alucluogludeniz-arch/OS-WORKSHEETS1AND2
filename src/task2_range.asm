; task 2 - same array as before but the user picks a range to add up

%include "asm_io.inc"

segment .data
start_msg db "Start position (1-100): ", 0
end_msg db "End position (1-100): ", 0
sum_msg db "Sum of the range: ", 0
err_msg db "Error: invalid range", 0

segment .bss
array resd 100
start resd 1
finish resd 1

segment .text
global asm_main
asm_main:
    pusha

    ; fill array with 1..100 (same as task2_array)
    mov ecx, 0
fill:
    cmp ecx, 100
    jge fill_end
    mov eax, ecx
    inc eax
    mov [array + ecx*4], eax
    inc ecx
    jmp fill
fill_end:

    mov eax, start_msg
    call print_string
    call read_int
    mov [start], eax

    mov eax, end_msg
    call print_string
    call read_int
    mov [finish], eax

    ; checks: start >= 1, start <= end, end <= 100
    mov eax, [start]
    cmp eax, 1
    jl error
    cmp eax, [finish]
    jg error
    mov eax, [finish]
    cmp eax, 100
    jg error

    ; position 1 is index 0, so start from start-1
    mov ebx, 0
    mov ecx, [start]
    dec ecx
sum:
    cmp ecx, [finish]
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
    jmp end

error:
    mov eax, err_msg
    call print_string
    call print_nl

end:
    popa
    mov eax, 0
    ret
