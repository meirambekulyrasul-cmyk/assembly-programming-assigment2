A. Project Overview
Assignment Description
In this assigment i used the operations in assembly programming and, or, not, xor for the first time. Also, declayred an array. The project itself demonstrates how a modern 64 bit processor organizes registers.

Purpose of the Register and Memory Operations Analyzer
The Register and Memory Operations Analyzer is designed as an interactive debugging and verification tool. By stepping through breakpoints in SASM, it allows direct observation of how register writes propagate across sub registers, how effective memory addresses are computed for array traversal, how RFLAGS reacts to signed and unsigned arithmetic.

Summary of Implemented Functionality
Register Operations and Organization: declares 64-bit, 16-bit, and 8-bit variables, loads them into appropriate registers, and tests sub-register aliasing , including 32-bit zero-extension in x86-64.
Addressing Modes: implements register, immediate, direct memory, register-indirect , based-indexed.
Processor Flags Analysis: executes targeted arithmetic operations positioned for immediate breakpoint inspection of ZF, CF, SF, OF.
Bitwise Operations: performs 8-bit AND, OR, XOR, and NOT operations, saving each resulting byte to memory.

B. Register Organization
General-Purpose Registers
In x86-64, general-purpose registers hold integer operands, intermediate arithmetic results, memory pointers, and loop or index counters. In this program, RAX, RBX, and RCX hold the 64-bit values value_a (100), value_b (250), and value_c (500), while AL holds byte_data (0x3A) and DX holds word_data (0x1234).

Register Sizes and Relationships
Each primary general-purpose register can be accessed at multiple bit widths that overlap inside the same physical 64-bit register:
| 64-bit | 32-bit | 16-bit | 8-bit |
| RAX | EAX | AX | AH / AL |
| RBX | EBX | BX | BH / BL |
| RCX | ECX | CX | CH / CL |
| RDX | EDX | DX | DH / DL |

Special-Purpose and Segment Registers
| Register | Type | Purpose |
| RIP | Special-purpose | Instruction Pointer-holds the address of the next instruction to execute. As each instruction executes, RIP advances by that instructions encoded byte length.|
| RFLAGS | Special-purpose | Processor Flags-stores status and control flags updated by arithmetic and logical instructions.|
| RSP | Special-purpose | Stack Pointer-points to the top of the current stack, decrements on push and increments on pop.|
| RBP | Special-purpose | Base Pointer-anchors the current stack frame for structured access to local variables and saved context.|
| CS | Segment | Code Segment-identifies the segment used for fetching executable instructions.|
| DS | Segment | Data Segment-identifies the default segment for data references.|
| SS | Segment | Stack Segment-identifies the segment used for stack operations.|
| ES | Segment | Extra Segment-auxiliary data segment selector.|

C. Addressing Modes
Implemented Addressing Modes
1. Register Addressing mov rax, rbx: both operands are CPU registers RBX is the source, RAX is the destination. No memory access occurs.
2. Immediate Addressing mov rcx, 100, mov rdx, 0x1234: the source operand is a constant encoded directly inside the instruction, the destination is a register.
3. Direct Memory Addressing mov rax, [numbers]: uses the memory label directly to load the first element 10 into RAX.
4. Register Indirect Addressing lea rbx, [numbers] then mov rax, [rbx]: loads the starting address of numbers into RBX via LEA, dereferences [RBX], and stores the retrieved value in indirect_val.
5. Based-Indexed Addressing mov rax, [rbx + rcx*8]: combines a base register RBX, an index register RCX = 2, and a scale factor 8 to read numbers[2] .
6. Displacement and Indexed Addressing mov rax, [rbx + rcx*8 + 0]: uses base, index, scale, and displacement to retrieve numbers[1], numbers[2], and numbers[4], saving them to elem_2_val, elem_3_val, and elem_5_val.

Effective Address Calculation
x86-64 computes the effective memory address using the formula:

text{Effective Address} = \text{Base} + (\text{Index} \times \text{Scale}) + \text{Displacement}

Base: starting memory address
Index: zero-based element offset
Scale: element size multiplier 
Displacement: constant byte offset added to the final address 

D. Processor Flags
Processor flags reside in the RFLAGS register and summarize the outcome of arithmetic and logical operations.

ZF (Zero Flag): set to 1 when the result of an operation is exactly 0.
CF (Carry Flag): set to 1 when an unsigned operation generates a carry out of, or a borrow into, the most significant bit.
SF (Sign Flag): copies the most significant bit (MSB) of the result, 1 indicates a negative value in twos complement representation.
OF (Overflow Flag): set to 1 when a signed arithmetic operation produces a result outside the representable signed range for that register width.

| Operation | Result | ZF | CF | SF | OF |
| 25 - 25 (64-bit) | 0 | 1 | 0 | 0 | 0 |
| 3 - 5 (16-bit) | 0xFFFE | 0 | 1 | 1 | 0 |
| 127 + 1 (8-bit) | 0x80 | 0 | 0 | 1 | 1 |

Analysis of Signed Overflow and Unsigned Carry
25 - 25: produces 0, so ZF = 1. There is no borrow, negative result, or signed overflow.
3 - 5 (16-bit): interpreted as unsigned, subtracting 5 from 3 requires a borrow (CF = 1). The resulting bit pattern 0xFFFE has bit 15 equal to 1, so SF = 1.
127 + 1 (8-bit): adding 1 to the maximum signed 8-bit integer (0x7F, +127) produces 0x80 (-128 in signed twos complement). Because two positive signed numbers produced a negative signed result, OF = 1 and SF = 1. Meanwhile, CF = 0 because as an unsigned operation, 127 + 1 = 128 fits within 0..255 without needing a carry out.

E. Bitwise Operations
Bitwise instructions manipulate operands bit by bit in parallel. Using 8-bit AL keeps the single byte behavior especially for NOT-clear and exact.

AND: outputs 1 when both bits are 1. Here bits 2 and 3 remain set.
OR: outputs 1 when at least one bit is 1 . Here bits 0-5 are set.
XOR: outputs 1 when the two bits differ. Here bits 0-1 and 4-5 are set.
NOT: inverts every bit 0 -> 1, 1 -> 0 to form the ones complement. In x86-64, NOT does not modify any processor flags because it is defined as a simple bit inversion rather than a comparison or arithmetic test.

Bitwise Operations Table (Hex and 8-bit Binary)

| Operation | Operand A | Operand B | Result (Hex) | Result (Binary) |
| AND | 0x3C (0011 1100) | 0x0F (0000 1111) | 0x0C | 0000 1100 |
| OR | 0x3C (0011 1100) | 0x0F (0000 1111) | 0x3F | 0011 1111 |
| XOR | 0x3C (0011 1100) | 0x0F (0000 1111) | 0x33 | 0011 0011 |
| NOT | 0x3C (0011 1100) | - | 0xC3 | 1100 0011 |

F. Instructions to Compile and Run

Required Environment Configuration
IDE: SASM (SimpleASM)
Assembler: NASM
Architecture: x86-64 (64-bit mode)
Source File: src/register_analyzer.asm

Steps to Open, Assemble, and Execute in SASM
1. Launch SASM and open Settings -> Build:
Select NASM as the assembler.
Select x64 mode.
2. Open src/register_analyzer.asm  File -> Open.
3. Click Build to assemble and verify there are no syntax or linker errors.
4. Place breakpoints on the nop lines labeled [Breakpoint 1] through [Breakpoint 11].
5. Click Debug and step through breakpoints with Continue.

G. Reflection
Working through this assignment gave me a some understanding of how x86-64 registers are structured and why register width matters. Inspecting RFLAGS right after each arithmetic instruction highlighted why processor flags are essential for control flow and correctness: the same bit pattern can mean different things depending on whether you interpret it as signed (OF, SF) or unsigned (CF).
