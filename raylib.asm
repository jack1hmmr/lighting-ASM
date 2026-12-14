global render_init
global render_frame
global render_shutdown

extern InitWindow
extern SetTargetFPS
extern BeginDrawing
extern EndDrawing
extern DrawRectangle
extern CloseWindow
extern WindowShouldClose

extern sky
extern gradient

section .rodata

title:
    db "LIGHTNING", 0

section .text

render_init:

    sub rsp, 8

    mov edi, 1000
    mov esi, 1000
    lea rdx, [rel title]
    call InitWindow

    ; 30 FPS
    mov edi, 30
    call SetTargetFPS

    add rsp, 8
    ret


render_frame:

    push r12
    push r13
    push r14
    push r15

    sub rsp, 8

    call BeginDrawing

    xor r12d, r12d
    xor r13d, r13d
    xor r14d, r14d

draw_frame_row:

    movzx eax, byte [rel sky + r14]

    imul eax, 3

    lea r10, [rel gradient]
    add r10, rax

    movzx eax, byte [r10]

    movzx ecx, byte [r10 + 1]
    shl ecx, 8
    or eax, ecx

    movzx ecx, byte [r10 + 2]
    shl ecx, 16
    or eax, ecx

    mov ecx, 255
    shl ecx, 24
    or eax, ecx

    mov r8d, eax

    mov edi, r12d
    mov esi, r13d
    mov edx, 10
    mov ecx, 10

    call DrawRectangle

    inc r14d
    add r12d, 10

    cmp r12d, 1000
    jne draw_frame_row

    xor r12d, r12d
    add r13d, 10

    cmp r13d, 1000
    jne draw_frame_row

    call EndDrawing

    add rsp, 8

    pop r15
    pop r14
    pop r13
    pop r12

    ret


render_shutdown:

    call CloseWindow
    ret


section .note.GNU-stack noalloc noexec nowrite progbits