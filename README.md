# Assignment 2 - Register and Memory Operations Analyzer

## A. What the program does

The program works with different register sizes, reads numbers from an array, checks processor flags and performs bitwise operations. It uses NASM in SASM with x64 mode and Intel syntax. The screenshots below show real results from the SASM debugger.

## B. Registers

RAX, RBX, RCX and RDX are general-purpose registers. Each can be accessed using smaller parts.

| 64 bits | 32 bits | 16 bits | High byte | Low byte |
|---|---|---|---|---|
| RAX | EAX | AX | AH | AL |
| RBX | EBX | BX | BH | BL |
| RCX | ECX | CX | CH | CL |
| RDX | EDX | DX | DH | DL |

The program first loads 100 into RAX, 250 into RBX and 500 into RCX. It then loads 0x3A into AL and 0x1234 into DX.

![Starting registers](docs/screenshots/registers-loaded.png)

![AL and DX](docs/screenshots/register-small.png)

The next experiment starts with RAX = 0x123456789ABCDEF0. AL changes only the last byte. AX changes the last two bytes. Writing into EAX clears the upper 32 bits of RAX.

| Step | RAX after the instruction |
|---|---|
| Initial value | 0x123456789ABCDEF0 |
| AL = 0x55 | 0x123456789ABCDE55 |
| AX = 0x1122 | 0x123456789ABC1122 |
| EAX = 0xAABBCCDD | 0x00000000AABBCCDD |

![Initial RAX](docs/screenshots/rax-initial.png)

![After changing AL](docs/screenshots/rax-al.png)

![After changing AX](docs/screenshots/rax-ax.png)

![After changing EAX](docs/screenshots/rax-eax.png)

### Other registers

- RIP points to the next instruction. It changes as the processor executes instructions.
- RFLAGS contains the processor flags. It is shown as eflags in GDB.
- RSP points to the top of the stack.
- RBP can be used as a base pointer for a function's stack frame.
- CS is the code segment, DS is the data segment, SS is the stack segment and ES is an extra segment. They are not modified by this program. In 64-bit mode, their bases are normally treated as zero.

RIP and RSP are visible in the starting registers and zero flag screenshots.

## C. Addressing modes

### Registers and immediate values

The instruction mov rax, rbx copies a number from RBX to RAX. In mov rcx, 100 and mov rdx, 0x1234, the source is a constant instead of another register. In each case the first operand is the destination.

![Register and immediate addressing](docs/screenshots/immediate.png)

### Memory addressing

The array contains five numbers: 10, 20, 30, 40 and 50. Every number uses 8 bytes because it is declared with dq.

- [numbers] reads the first number directly.
- LEA loads the address of the array into RBX. [rbx] then reads the value at that address.
- [rbx + rcx*8] with RCX = 2 reads the third number.
- [rbx + 8] reads the second number.
- [rbx + rcx*8 + 8] with RCX = 3 reads the fifth number.

The address is calculated as base + index * scale + displacement. The index starts at zero.

![Array address and values](docs/screenshots/array-address.png)

The program stores each result in a separate variable. The command x/5gd &direct_result shows all five values.

| Variable | Expected | Actual |
|---|---:|---:|
| direct_result | 10 | 10 |
| indirect_result | 10 | 10 |
| indexed_result | 30 | 30 |
| displacement_result | 20 | 20 |
| fifth_result | 50 | 50 |

![Stored addressing results](docs/screenshots/address-results.png)

## D. Processor flags

The flags were checked directly after each arithmetic instruction, before running the next one.

- ZF becomes 1 when the answer is zero. 25 - 25 gives 0.
- CF becomes 1 when unsigned subtraction needs a borrow. 3 - 5 gives 0xFFFE in AX.
- SF shows the highest bit of the result. The highest bit of 0xFFFE is 1.
- OF shows signed overflow. In 8 bits, the largest positive signed number is 127. Adding 1 produces 0x80, which represents -128 as a signed number. OF is set but CF is not, because 128 still fits as an unsigned number.

| Operation | Actual result | ZF | CF | SF | OF |
|---|---|---:|---:|---:|---:|
| 25 - 25 | 0 | 1 | 0 | 0 | 0 |
| 3 - 5 (16-bit) | 0xFFFE | 0 | 1 | 1 | 0 |
| 127 + 1 (8-bit) | 0x80 | 0 | 0 | 1 | 1 |

![Zero flag](docs/screenshots/zero-flag.png)

![Carry and sign flags](docs/screenshots/carry-sign.png)

![Overflow flag](docs/screenshots/overflow.png)

## E. Bitwise operations

The two starting values are 0x3C = 00111100 and 0x0F = 00001111. AL is used so each result stays one byte long.

| Operation | A | B | Actual result | Binary result |
|---|---|---|---|---|
| AND | 0x3C | 0x0F | 0x0C | 00001100 |
| OR | 0x3C | 0x0F | 0x3F | 00111111 |
| XOR | 0x3C | 0x0F | 0x33 | 00110011 |
| NOT | 0x3C | - | 0xC3 | 11000011 |

AND keeps bits that are 1 in both numbers. OR keeps bits that are 1 in either number. XOR keeps bits that are different. NOT flips every bit.

![AND](docs/screenshots/and.png)

![OR](docs/screenshots/or.png)

![XOR](docs/screenshots/xor.png)

![Before NOT](docs/screenshots/not-before.png)

![After NOT](docs/screenshots/not-after.png)

The flags stay at 0x206 before and after NOT, because NOT changes bits without changing the flags. All four bytes can be checked using x/4xb &and_result.

![Four results in memory](docs/screenshots/bitwise-memory.png)

## F. How to run it

1. Open SASM and select NASM and x64 mode.
2. Open [src/register_analyzer.asm](src/register_analyzer.asm).
3. Build and run. Nothing is printed because the answers are stored in memory.
4. Start debugging and use the breakpoints from [the SASM checklist](docs/sasm-checklist.md).
5. Check the registers, flags and memory using the debugger.

## G. Reflection

The register experiment shows that writing to a smaller register does not always change the whole register. AL and AX changed only part of RAX, but changing EAX cleared the top 32 bits. The array was also easier to understand when the index was multiplied by 8, because each number uses 8 bytes in memory.

The flags needed more attention in the debugger because they can change after the next instruction. The subtraction 3 - 5 set CF, while 127 + 1 set OF. This shows the difference between an unsigned borrow and signed overflow. Bitwise operations can also be useful when only certain bits in a value need to be checked or changed.
