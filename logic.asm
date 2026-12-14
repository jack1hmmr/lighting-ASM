global _start
global sky
global gradient

extern render_init
extern render_frame
extern render_shutdown
extern WindowShouldClose

%macro GET_RAND 1
    lea     r14, [rel random_buffer]
    mov     %1, byte [r14 + r15]
    inc     r15
    and     r15, 0x3FF
    and     %1, 0x07
%endmacro

section .bss
    sky           resb 10000
    random_buffer resb 1024

section .data
    gradient:
        db 30, 10, 30

        db 245, 242, 255
        db 240, 236, 254
        db 236, 230, 252
        db 232, 224, 251
        db 227, 218, 250
        db 220, 209, 244
        db 214, 200, 238
        db 207, 191, 232
        db 200, 182, 226
        db 189, 174, 216
        db 178, 165, 206

        db 168, 156, 196
        db 157, 148, 186
        db 145, 140, 174
        db 134, 132, 162
        db 122, 123, 150
        db 110, 115, 138
        db 101, 106, 130
        db 92,  98,  121
        db 83,  90,  112
        db 74,  81,  104
        db 67,  74,  96
        db 60,  68,  88
        db 54,  61,  79
        db 47,  54,  71

        db 46,  50,  67
        db 45,  46,  64
        db 44,  42,  60
        db 43,  38,  56
        db 37,  32,  48
        db 30,  26,  41
        db 24,  20,  33

section .text

_start:
    mov     rax, 318
    lea     rdi, [rel random_buffer]
    mov     rsi, 1024
    xor     rdx, rdx
    syscall

    xor     r15, r15
    lea     r13, [rel sky]

    call    render_init

    mov     r10, 4000
loop_row1:
    mov     byte [sky + r10], 32
    inc     r10
    cmp     r10, 4100
    jne     loop_row1

    xor     r12, r12

frame_loop:
    
    inc     r12
    test    r12, 0x03               ; Only refresh Row 39 bumps every 4th frame!
    jnz     loop_upwards
    
    mov     r10, 3900

loop_row2:
    GET_RAND al
    shl     al, 1
    add al, 18
    mov     byte [sky + r10], al
    inc     r10
    cmp     r10, 4000
    jne     loop_row2

loop_upwards:
    mov     rbx, 3899

dome_shape_loop:
    movzx   eax, byte [r13 + rbx + 100]
    add     eax, eax
    movzx   ecx, byte [r13 + rbx - 1]
    movzx   edx, byte [r13 + rbx + 1]

    add     eax, ecx
    add     eax, edx
    add     eax, 2
    shr     eax, 2
    
    GET_RAND dl                     
    cmp     dl, 1                   ; Sets Carry Flag ONLY if DL == 0 
    sbb     eax, 0                  ; Subtracts 1 only 12.5% of the time
    jns     ok
    xor     eax, eax
ok:
    mov     byte [r13 + rbx], al

    dec     rbx
    jnz     dome_shape_loop

    call    render_frame

    call    WindowShouldClose
    test    eax, eax
    jz      frame_loop

    call    render_shutdown
    mov     rax, 60
    xor     rdi, rdi
    syscall

section .note.GNU-stack noalloc noexec nowrite progbits
