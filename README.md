# UFCFWK-15-2 Operating Systems — Worksheet 2 (Part 1)

A minimal 32-bit x86 operating system kernel built from scratch in NASM assembly and freestanding C, booted using GRUB Legacy, and tested with QEMU on UWE's CSCTCloud environment.

---

## Project Structure

```text
os-worksheet2-part1/
├── drivers/                # Hardware and I/O drivers (upcoming tasks)
├── iso/
│   └── boot/
│       └── grub/
│           ├── menu.lst        # GRUB Legacy boot menu configuration
│           └── stage2_eltorito # GRUB El Torito bootloader binary
├── source/
│   ├── kmain.c             # Freestanding C kernel functions
│   ├── link.ld             # Linker script placing the kernel at 1 MB (0x00100000)
│   └── loader.asm          # Multiboot header, kernel stack setup, and entry point
├── .gitignore              # Excludes compiled objects, binaries, ISOs, and QEMU logs
├── Makefile                # Automates assembling, C compilation, linking, ISO creation, and QEMU runs
└── README.md               # Project documentation and progress log
```

---

## Progress Log

Environment
Set up an ‘ed25519’ SSH public key to enable remote access via VS Code Remote-SSH to ‘csctcloud.uwe.ac.uk’. Set up a Git working directory comprising ‘source/’, ‘drivers/’ and ‘iso/boot/grub/’. Set up a .gitignore file to ignore object files (`.o`, `.elf`, `*.iso`) and ‘logQ.txt’.

Task 1
Multiboot Header (`source/loader.asm`)
Defined a 4 byte aligned multiboot header (MAGIC_NUMBER = 0x1BADB002, FLAGS = 0x0, CHECKSUM = -MAGIC_NUMBER). Set the ‘loader’ entry point. Loaded a value of 0xCAFEBABE into register EAX and then caused the CPU to halt.
Linker Script (`source/link.ld`)
Defined an ELF linker script which set the ‘loader’ entry point to virtual address 0x00100000 (1MB). Section types (.text, .rodata, .data and .bss) were set to be 4KB (0x1000) aligned.
Bootloader (`iso/boot/grub/`)
Created a ‘stage2_eltorito’ and ‘menu.lst’ file (with settings default=0 and timeout=0) to boot ‘/boot/kernel.elf’.
Build (`Makefile`)
Defined make commands to: assemble (nasm -f elf), link (ld -melf_i386), create an ‘os.iso’ image (genisoimage), execute QEMU with CPU logging (logQ.txt) and delete generated build files.

Task 2
Invoking C within assembly
Kernel Stack (`source/loader.asm`)
Allocated a 4KB (4096 bytes) 4-byte aligned stack (kernel_stack) in the .bss section. Set the stack pointer register (esp) to the address of the end of the stack (kernel_stack + KERNEL_STACK_SIZE) in accordance with the descending nature of the x86 stack.
C and Assembly Integration (`source/kmain.c`, `source/loader.asm`)
Defined standalone C functions (sum_of_three, multiply and max_of_two). Arguments were passed to these functions in reverse order in accordance with the cdecl calling convention. Returned values (0x06, 0x14 and 0x2a respectively) were confirmed to be held in CPU registers.
Standalone C Build (`Makefile`)
C files were compiled using 32-bit standalone GCC compiler options (-m32 -nostdlib -nostdinc -fno-builtin -fno-stack-protector -nostartfiles -nodefaultlibs). The ‘source/kmain.o’ and ‘source/loader.o’ object files were subsequently linked together.

```nasm
mov esp, kernel_stack + KERNEL_STACK_SIZE   ; point esp to the top of the stack
push dword 42                               ; arg2 pushed right-to-left (cdecl)
push dword 15                               ; arg1
call max_of_two                             ; return value (0x2a) stored in eax
add esp, 8                                  ; clean up 8 bytes of arguments
```

![Task 2 QEMU Register Verification](images/task2.png)

Task 3 – 2D VGA Framebuffer Driver and Curses Mode
Port I/O (drivers/io.h and drivers/io.asm): Created outb and inb functions in NASM assembly to allow standalone C to interact with the VGA hardware cursor ports (0x3D4 and 0x3D5).
2D Framebuffer (drivers/framebuffer.h and drivers/framebuffer.c): Developed a memory mapped driver to access address 0x000B8000 (80 x 25 text cells of 2 bytes each). Functions include setting a 16-colour cell attribute (fb_set_color), 2D cursor control (fb_move), screen erasure (fb_clear), scrolling and print functionality (fb_print, fb_print_dec and fb_print_hex).
QEMU Curses Validation (Makefile): Set up make run command to run os.iso in QEMU’s -display curses mode and to provide a Telnet monitor allowing for a neat termination process.

```c
static void fb_update_hardware_cursor(void)
{
    unsigned short pos = cursor_y * FB_COLS + cursor_x;
    outb(FB_COMMAND_PORT, FB_HIGH_BYTE_CMD);
    outb(FB_DATA_PORT, (unsigned char)((pos >> 8) & 0x00FF));
    outb(FB_COMMAND_PORT, FB_LOW_BYTE_CMD);
    outb(FB_DATA_PORT, (unsigned char)(pos & 0x00FF));
}
```

![Task 3 Framebuffer Verification](images/task3.png)
## Build & Verification

1. **Build the ISO and boot in QEMU:**
   ```bash
   make clean && make run
   ```
   *(To exit QEMU in `-display curses` mode, open a second terminal tab, run `telnet localhost 45832`, and enter `quit` at the `(qemu)` prompt.)*

2. **Verify CPU register state (`EAX=00000006` from `sum_of_three(1, 2, 3)`):**
   ```bash
   grep -i "EAX=00000006" logQ.txt
   ```

3. **Clean build artifacts:**
   ```bash
   make clean
   ```

---
