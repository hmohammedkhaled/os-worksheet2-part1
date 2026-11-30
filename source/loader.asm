global loader                   ; the entry symbol for ELF

MAGIC_NUMBER equ 0x1BADB002     ; define the magic number constant
FLAGS        equ 0x0            ; multiboot flags
CHECKSUM     equ -MAGIC_NUMBER  ; calculate checksum (magic + flags + checksum = 0)

section .text                   ; start of the text (code) section
align 4                         ; the code must be 4-byte aligned
    dd MAGIC_NUMBER             ; write the magic number to the machine code,
    dd FLAGS                    ; the flags,
    dd CHECKSUM                 ; and the checksum

loader:                         ; the loader label (entry point in linker script)
    mov eax, 0xCAFEBABE         ; place 0xCAFEBABE in the eax register
.loop:
    jmp .loop                   ; loop forever