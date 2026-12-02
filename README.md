# UFCFWK-15-2 Operating Systems. Worksheet 2 (Part 1)
A miniature x86 (32-bit) operating system kernel, built entirely from scratch using NASM assembly language and C in a freestanding C environment. The kernel boots via the GRUB Legacy bootloader. It has been tested using the QEMU emulator within the University of the West of England (UWE) CSCTCloud environment. ---
## Project Structure
```text
os-worksheet2-part1/
├── drivers/ # Hardware and I/O drivers (tasks)
├── iso/
│ └── boot/
│ └── grub/
│ ├── menu.lst # Settings for the GRUB Legacy boot menu
│ └── stage2_eltorito # Binary file for the GRUB El Torito bootloader
├── source/
│ ├── kmaine.c # Kernel functions written in C (standalone environment)
│ ├── link.ld # Linker script to locate the kernel at address 1 MB (0x00100000)
│ └── loader.asm # Multiboot header, kernel stack configuration, and entry point
├── .gitignore # Excludes assembly output files, binaries, ISO images, and QEMU logs
├── Makefile # Automates assembly, C compilation, linking, ISO creation, and QEMU execution
└── README.md # Project documentation and progress log
---
## Progress Log
### Environment and Project Repository Configuration
* Set up authentication using an SSH public key (ed25519) to connect VS Code (via Remote-SSH) to the csctcloud.uwe.ac.uk server.
* Create a Git repository structure, including the following directories: source/, drivers/, and iso/boot/grub/.
 Configure the .gitignore file to exclude build outputs such as .o files, .elf files, *.iso images, and LogQ.txt. ### Task 1: Booting a microkernel in assembly language
* **Multiboot entry point (in the source/loader.asm file):** Add a 4-byte aligned Multiboot header, setting MAGIC_NUMBER to 0x1BADB002, FLAGS to 0x0, and CHECKSUM to -MAGIC_NUMBER. The loader symbol is defined, the value 0xCAFEBABE is loaded into the EAX register, and an infinite loop (halt loop) is initiated.
* **Memory layout source/link.ld):** An ELF linker script is configured to place the kernel entry point at address 0x00100000 (1 MB). All sections text, rodata, data, bss) are aligned to a 4 KB boundary using the 0x1000 alignment operator.
* **Bootloader configuration iso/boot/grub/):** The files stage2_eltorito and menu.lst (with default=0 and timeout=0 set) have been added to load the kernel from the path /boot/kernel.elf.
* **Build automation Makefile):** Rules have been added to perform assembly using nasm -f elf, linking using ld -melf_i386, creating ISO files using genisoimage, and running the QEMU emulator with processor state logging enabled (outputting to the file logQ.txt), as well as cleaning up build artifacts. ### Task 2: Calling C functions from assembly language
* **Setting up the kernel stack source/loader.asm):** A 4 KB stack kernel_stack) has been created in the .bss section, aligned to 4 bytes. The esp register is set to point to the top of the stack kernel_stack + KERNEL_STACK_SIZE); in the x86 architecture, the stack grows downwards.
* **C compatibility source/kmain.c and source/loader.asm):** Three standalone functions have been written in C: sum_of_three, multiply, and max_of_two. Arguments were passed from right to left, following the cdecl calling convention. It was verified that the return values ​​from these three functions 0x06, 0x14, and 0x2a) were correctly stored in the EAX register.
* **Compiling standalone C functions Makefile):** C files were compiled using flags specific to the 32-bit architecture: -m32, -nostdlib, -nostdinc, -fno-builtin, -fno-stack-protector, -nostartfiles, and -nodefaultlibs. The kmain.o file was also linked with the loader.o file using a linker.
``nasm
mov esp, kernel_stack + KERNEL_STACK_SIZE ; Point the stack pointer (esp) to the top of the stack
push dword 42 ; Push the second argument (arg2) onto the stack - ordered from right to left (following the cdecl convention)
push dword 15 ; Adds the first argument (arg1) to the stack
call max_of_two ; Calls the function; The returned value (0x2a) is stored in the eax register.
add esp, 8; Cleans up the stack by removing 8 bytes (the size of the two arguments).
```
![Checking registers in QEMU - Task 2](images/task2.png)
### Task 3: Defining a VGA-mode framebuffer driver
* **Input/output interface via ports (drivers/io.h and drivers/io.asm):** The functions outb and inb are implemented in NASM assembly language, allowing the C code to access the VGA cursor ports at addresses 0x3D4 (for commands) and 0x3D5 (for data).
* **API for 2D display memory (drivers/framebuffer.h)
