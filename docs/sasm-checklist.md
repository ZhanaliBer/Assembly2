# SASM debugger checklist

Use the same x64 NASM configuration as Assignment 1. Build and run first. Start debugging and stop **before the next instruction** after each experiment. The labels below are symbolic names; in SASM, place the breakpoint on the executable instruction immediately following the label, not the label/comment itself. Step one instruction at a time if needed.

| Stop at label | Inspect with GDB commands (or GUI register panel) | Screenshot |
|---|---|---|
| registers_loaded | info registers rax rbx rcx rip rsp eflags | registers-loaded.png |
| small_registers_loaded | info registers al dx | register-small.png |
| rax_initial | info registers rax eax ax ah al rbx ebx bx bh bl rcx ecx cx ch cl rdx edx dx dh dl | rax-initial.png |
| rax_after_al | p/x $rax | rax-al.png |
| rax_after_ax | p/x $rax | rax-ax.png |
| rax_after_eax | p/x $rax | rax-eax.png |
| register_immediate_done | info registers rax rbx rcx rdx | immediate.png |
| indirect_done | p/x $rbx ; x/5gd &numbers (run as separate commands) | array-address.png |
| addressing_done | x/5gd &direct_result | address-results.png |
| zero_check | info registers rax eflags rip rsp | zero-flag.png |
| carry_sign_check | info registers ax eflags | carry-sign.png |
| overflow_check | info registers al eflags | overflow.png |
| and_done | info registers al | and.png |
| or_done | info registers al | or.png |
| xor_done | info registers al | xor.png |
| not_before | info registers al eflags | not-before.png |
| not_done | info registers al eflags ; x/4xb &and_result (run separately) | not-after.png, bitwise-memory.png |

GDB syntax: use the command console inside SASM. If a symbol is not recognized, add it as a watch or use the register view. Take actual screenshots, then add Markdown image links such as ![Initial registers](docs/screenshots/registers-loaded.png) in the README.

Important: execute the arithmetic instruction before checking flags, but do not execute a subsequent arithmetic/logical instruction. MOV itself does not modify arithmetic flags. If using a breakpoint on the line containing SUB or ADD, press Step once first. NOT preserves flags.

The command-line verification used the bundled SASM NASM, MinGW64 GCC and GDB. The GUI screenshots were captured during a real SASM debug session on this computer. The student's personal reflection remains to be written.

