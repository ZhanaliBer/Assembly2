bits 64
default rel
global main

section .data
    value_a     dq 100
    value_b     dq 250
    value_c     dq 500
    byte_data   db 0x3A
    word_data   dw 0x1234
    numbers     dq 10, 20, 30, 40, 50
    bit_a       db 0x3C
    bit_b       db 0x0F

section .bss
    direct_result       resq 1
    indirect_result     resq 1
    indexed_result      resq 1
    displacement_result resq 1
    fifth_result        resq 1
    and_result          resb 1
    or_result           resb 1
    xor_result          resb 1
    not_result          resb 1

section .text
main:
    push rbx                 ; RBX must be preserved when main returns.

    ; 1. Registers
    mov rax, [value_a]
    mov rbx, [value_b]
    mov rcx, [value_c]
    xor edx, edx
registers_loaded:
    mov al, [byte_data]
    mov dx, [word_data]
small_registers_loaded:
    mov rax, 0x123456789ABCDEF0
rax_initial:
    mov al, 0x55
rax_after_al:
    mov ax, 0x1122
rax_after_ax:
    mov eax, 0xAABBCCDD      ; A 32-bit write zeros RAX's upper half.
rax_after_eax:

    ; 2. Register, immediate and memory addressing
    mov rax, rbx
    mov rcx, 100
    mov rdx, 0x1234
register_immediate_done:
    mov rax, [numbers]       ; Direct, first element.
    mov [direct_result], rax
direct_done:
    lea rbx, [numbers]       ; Address, not the value at the address.
    mov rax, [rbx]
    mov [indirect_result], rax
indirect_done:
    mov rcx, 2
    mov rax, [rbx + rcx*8]  ; Third element, index 2.
    mov [indexed_result], rax
indexed_done:
    mov rax, [rbx + 8]      ; Second element, 8-byte displacement.
    mov [displacement_result], rax
displacement_done:
    mov rcx, 3
    mov rax, [rbx + rcx*8 + 8] ; Fifth element: (3*8)+8.
    mov [fifth_result], rax
addressing_done:

    ; 3. Flags: stop on the label directly after each operation.
    mov rax, 25
    sub rax, 25
zero_check:
    mov ax, 3
    sub ax, 5
carry_sign_check:
    mov al, 127
    add al, 1
overflow_check:

    ; 4. Bitwise operations on one byte.
    mov al, [bit_a]
    and al, [bit_b]
    mov [and_result], al
and_done:
    mov al, [bit_a]
    or al, [bit_b]
    mov [or_result], al
or_done:
    mov al, [bit_a]
    xor al, [bit_b]
    mov [xor_result], al
xor_done:
    mov al, [bit_a]
not_before:
    not al                   ; NOT inverts bits and leaves flags unchanged.
    mov [not_result], al
not_done:
    pop rbx
    xor eax, eax
    ret
