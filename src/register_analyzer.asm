default rel

section .data
    ;Section 1A: General-Purpose Variable Declarations
    value_a         dq 100
    value_b         dq 250
    value_c         dq 500
    byte_data       db 0x3A
    word_data       dw 0x1234

    ;Section 2B: Array for Addressing Modes (5 x 64-bit = 40 bytes)
    numbers         dq 10, 20, 30, 40, 50

    ;Section 4: Bitwise Operation Operands
    bit_a           db 0x3C             ; 0011_1100b
    bit_b           db 0x0F             ; 0000_1111b

section .bss
    ;Storage for Section 2B Memory Access Results
    indirect_val    resq 1              ; Task 2: [RBX]
    elem_2_val      resq 1              ; Task 4: numbers[1] (20)
    elem_3_val      resq 1              ; Task 4: numbers[2] (30)
    elem_5_val      resq 1              ; Task 4: numbers[4] (50)

    ;Storage for Section 3 Flag Experiment Results
    zf_result       resq 1
    cf_result       resw 1
    of_result       resb 1

    ;Storage for Section 4 Bitwise Results
    and_result      resb 1              ; Expected: 0x0C
    or_result       resb 1              ; Expected: 0x3F
    xor_result      resb 1              ; Expected: 0x33
    not_result      resb 1              ; Expected: 0xC3

section .text
    global main

main:
    push rbp
    mov rbp, rsp
    ; 1) REGISTER OPERATIONS AND ORGANIZATION
    ;Part A, Task 1: Register Assignment
    mov rax, [value_a]                  ; RAX = 100
    mov rbx, [value_b]                  ; RBX = 250
    mov rcx, [value_c]                  ; RCX = 500
    xor rdx, rdx                        ; Clear RDX before partial loads
    mov al, [byte_data]                 ; AL  = 0x3A
    mov dx, [word_data]                 ; DX  = 0x1234
    nop                                 ; [Breakpoint 1: Task 1 values]

    ;Part A, Task 2: Register Relationships
    mov rax, 0x123456789ABCDEF0         ; Full 64-bit load
    nop                                 ; [Breakpoint 2: Inspect RAX/EAX/AX/AH/AL]

    mov al, 0x55                        ; Modify low byte; upper 56 bits preserved
    nop                                 ; [Breakpoint 3: After AL = 0x55]

    mov ax, 0x1122                      ; Modify low word; upper 48 bits preserved
    nop                                 ; [Breakpoint 4: After AX = 0x1122]

    mov eax, 0xAABBCCDD                 ; 32-bit write ZERO-EXTENDS upper 32 bits of RAX
    nop                                 ; [Breakpoint 5: RAX = 0x00000000AABBCCDD]


    ; 2) ADDRESSING MODES
    ;Part A: Register and Immediate Addressing
    mov rbx, 42                         ; Setup RBX for register-to-register demo
    mov rax, rbx                        ; Register addressing (src: RBX, dst: RAX)
    mov rcx, 100                        ; Immediate addressing (src: 100, dst: RCX)
    mov rdx, 0x1234                     ; Immediate addressing (src: 0x1234, dst: RDX)
    nop                                 ; [Breakpoint 6: Register & immediate]

    ;Part B, Task 1: Direct Memory Addressing
    mov rax, [numbers]                  ; RAX = numbers[0] = 10

    ;Part B, Task 2: Register Indirect Addressing
    lea rbx, [numbers]                  ; RBX = &numbers[0]
    mov rax, [rbx]                      ; Dereference RBX -> 10
    mov [indirect_val], rax             ; Store in memory

    ;Part B, Task 3: Based-Indexed Addressing (Base + Index * Scale)
    lea rbx, [numbers]                  ; Base address
    mov rcx, 2                          ; Index = 2 (3rd element, 8 bytes each)
    mov rax, [rbx + rcx*8]              ; RAX = numbers[2] = 30
    
    ;Part B, Task 4: Displacement & Indexed Addressing
    lea rbx, [numbers]                  ; Base = &numbers[0]
    
    mov rcx, 1                          ; Index = 1 -> numbers[1] = 20
    mov rax, [rbx + rcx*8 + 0]
    mov [elem_2_val], rax
    
    mov rcx, 2                          ; Index = 2 -> numbers[2] = 30
    mov rax, [rbx + rcx*8]
    mov [elem_3_val], rax
    
    mov rcx, 4                          ; Index = 4 -> numbers[4] = 50
    mov rax, [rbx + rcx*8]
    mov [elem_5_val], rax
    nop                                 ; [Breakpoint 7: Array results in BSS]
    
    ; 3) PROCESSOR FLAGS (Inspect RFLAGS immediately after each arithmetic op)
    ;Part A: Zero Flag (ZF = 1)
    mov rax, 25
    sub rax, 25                         ; Result = 0 -> ZF=1, CF=0, SF=0, OF=0
    mov [zf_result], rax                ; MOV does not alter flags, kept for inspection
    nop                                 ; [Breakpoint 8: Check ZF]
    
    ;Part B & C: Carry Flag (CF = 1) & Sign Flag (SF = 1)
    mov ax, 3
    sub ax, 5                           ; Result = 0xFFFE (-2) -> CF=1, SF=1, ZF=0, OF=0
    mov [cf_result], ax
    nop                                 ; [Breakpoint 9: Check CF and SF]
    
    ;Part D: Overflow Flag (OF = 1) 
    mov al, 127                         ; Max signed 8-bit int (0x7F)
    add al, 1                           ; Result = 0x80 (-128) -> OF=1, SF=1, ZF=0, CF=0
    mov [of_result], al
    nop                                 ; [Breakpoint 10: Check OF and SF]
    
    ; 4) BITWISE OPERATIONS (8-bit AL)
    ;Part A: AND
    mov al, [bit_a]                     ; 0x3C
    and al, [bit_b]                     ; 0x0F -> 0x0C (0000_1100)
    mov [and_result], al
    
    ;Part B: OR
    mov al, [bit_a]                     ; 0x3C
    or al, [bit_b]                      ; 0x0F -> 0x3F (0011_1111)
    mov [or_result], al
    
    ;Part C: XOR
    mov al, [bit_a]                     ; 0x3C
    xor al, [bit_b]                     ; 0x0F -> 0x33 (0011_0011)
    mov [xor_result], al
    
    ;Part D: NOT (does NOT affect RFLAGS)
    mov al, [bit_a]                     ; 0x3C
    not al                              ; 0x3C -> 0xC3 (1100_0011)
    mov [not_result], al
    nop                                 ; [Breakpoint 11: Bitwise results]
    
    xor eax, eax
    pop rbp
    ret