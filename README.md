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

### Environment & Repository Setup
* Configured `ed25519` SSH public-key authentication to connect VS Code Remote-SSH to `csctcloud.uwe.ac.uk`.
* Initialized the Git repository structure (`source/`, `drivers/`, `iso/boot/grub/`) and configured `.gitignore` to exclude build artifacts (`*.o`, `*.elf`, `*.iso`, `logQ.txt`).

### Task 1: Booting a Minimal Assembly Kernel
* **Multiboot Entry Point (`source/loader.asm`):** Implemented a 4-byte aligned Multiboot header (`MAGIC_NUMBER = 0x1BADB002`, `FLAGS = 0x0`, `CHECKSUM = -MAGIC_NUMBER`) and the `loader` entry symbol, loading `0xCAFEBABE` into `EAX` before entering a halt loop.
* **Memory Layout (`source/link.ld`):** Configured the ELF linker script with entry point `loader` at `0x00100000` (1 MB) with 4 KB (`0x1000`) alignment for `.text`, `.rodata`, `.data`, and `.bss`.
* **Bootloader Configuration (`iso/boot/grub/`):** Added `stage2_eltorito` and `menu.lst` (`default=0`, `timeout=0`) to boot `/boot/kernel.elf`.
* **Build Automation (`Makefile`):** Added targets to assemble with `nasm -f elf`, link with `ld -melf_i386`, package `os.iso` with `genisoimage`, run QEMU with CPU logging (`logQ.txt`), and clean build outputs.

### Task 2: Calling C Functions from Assembly
* **Kernel Stack Setup (`source/loader.asm`):** Reserved a 4 KB (`4096` bytes) 4-byte aligned stack (`kernel_stack`) in the `.bss` section and initialized `esp` to `kernel_stack + KERNEL_STACK_SIZE` (the top of the downward-growing x86 stack).
* **C Interoperability (`source/kmain.c` & `source/loader.asm`):** Implemented `sum_of_three`, `multiply`, and `max_of_two` in freestanding C, pushed arguments right-to-left following the `cdecl` calling convention, and verified all three return values (`0x06`, `0x14`, `0x2a`) in CPU registers.
* **Freestanding C Compilation (`Makefile`):** Compiled C source files using 32-bit freestanding GCC flags (`-m32 -nostdlib -nostdinc -fno-builtin -fno-stack-protector -nostartfiles -nodefaultlibs`) and linked `source/kmain.o` alongside `source/loader.o`.

```nasm
mov esp, kernel_stack + KERNEL_STACK_SIZE   ; point esp to the top of the stack
push dword 42                               ; arg2 pushed right-to-left (cdecl)
push dword 15                               ; arg1
call max_of_two                             ; return value (0x2a) stored in eax
add esp, 8                                  ; clean up 8 bytes of arguments
```

![Task 2 QEMU Register Verification](images/task2.png)
## Build & Verification

1. **Build the ISO and boot in QEMU:**
   ```bash
   make clean && make run
   ```
   *(To exit QEMU in `-nographic` mode, press **Ctrl + A** followed by **X**, or run `pkill qemu-system-i386` from a second terminal tab.)*

2. **Verify CPU register state (`EAX=00000006` from `sum_of_three(1, 2, 3)`):**
   ```bash
   grep -i "EAX=00000006" logQ.txt
   ```

3. **Clean build artifacts:**
   ```bash
   make clean
   ```

---

## Next Steps
* **Task 3:** Implement memory-mapped I/O framebuffer and serial port drivers in `drivers/` to display text output from the kernel.