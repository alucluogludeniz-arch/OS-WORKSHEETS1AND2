; task 2 - welcome message
; asks for name and a number, if the number is between 51 and 99
; it prints the welcome message that many times, otherwise error

%include "asm_io.inc"

segment .data
name_msg db "What is your name? ", 0
num_msg db "How many times? ", 0
welcome db "Welcome, ", 0
err_msg db "Error: number has to be more than 50 and less than 100", 0

segment .bss
name resb 32
count resd 1

segment .text
global asm_main
asm_main:
    pusha

    mov eax, name_msg
    call print_string

    ; there is no read_string so read one char at a time until enter (10)
    mov ebx, name         ; where to put the next char
    mov edx, 0            ; how many chars so far
read_name:
    call read_char
    cmp al, 10
    je name_done
    cmp edx, 31           ; dont go past 31 chars (need 1 byte for the 0)
    jge read_name
    mov [ebx], al
    inc ebx
    inc edx
    jmp read_name
name_done:
    mov byte [ebx], 0     ; strings have to end with 0

    mov eax, num_msg
    call print_string
    call read_int
    mov [count], eax

    ; check 50 < count < 100
    cmp eax, 50
    jle error
    cmp eax, 100
    jge error

    mov ecx, 0
print_loop:
    cmp ecx, [count]
    jge end
    mov eax, welcome
    call print_string
    mov eax, name
    call print_string
    call print_nl
    inc ecx
    jmp print_loop

error:
    mov eax, err_msg
    call print_string
    call print_nl

end:
    popa
    mov eax, 0
    ret
