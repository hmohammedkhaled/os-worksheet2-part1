global loader                   ; the entry symbol for ELF
extern sum_of_three             ; C functions defined in kmain.c
extern multiply
extern max_of_two

MAGIC_NUMBER equ 0x1BADB002     ; multiboot magic number
FLAGS        equ 0x0            ; multiboot flags
CHECKSUM     equ -MAGIC_NUMBER  ; checksum (magic + flags + checksum = 0)
KERNEL_STACK_SIZE equ 4096      ; 4 KB stack size in bytes

section .bss
align 4                         ; align stack on a 4-byte boundary
kernel_stack:                   ; label pointing to the bottom (lowest address) of the stack
    resb KERNEL_STACK_SIZE      ; reserve 4096 bytes of uninitialized memory

section .text
align 4                         ; Multiboot header must be 4-byte aligned
    dd MAGIC_NUMBER
    dd FLAGS
    dd CHECKSUM

loader:
    mov esp, kernel_stack + KERNEL_STACK_SIZE   ; point esp to the top of the stack

    ; 1. Test sum_of_three(1, 2, 3) -> 6 (0x00000006), save in EBX
    push dword 3
    push dword 2
    push dword 1
    call sum_of_three
    add esp, 12
    mov ebx, eax

    ; 2. Test multiply(4, 5) -> 20 (0x00000014), save in ECX
    push dword 5
    push dword 4
    call multiply
    add esp, 8
    mov ecx, eax

    ; 3. Test max_of_two(15, 42) -> 42 (0x0000002a), keep in EAX
    push dword 42
    push dword 15
    call max_of_two
    add esp, 8

.loop:
    jmp .loop                   ; loop forever