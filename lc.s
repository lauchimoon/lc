.data
fail_usage: .asciz "lc: count the number of lines in a file\nusage: lc <file>"
fail_no_such_file: .asciz "lc: file '%s' does not exist\n"
filemode: .asciz "rb"
fmt: .asciz "%s: %d lines\n"

.text
.global main
main:
    pushq %rbp
    movq %rsp, %rbp
    subq $32, %rsp

    cmpl $2, %edi
    jl fail_usg

    # get filename
    movq $1, %rbx
    movq (%rsi,%rbx,8), %rcx
    movq %rcx, -8(%rbp)

    # open file
    movq -8(%rbp), %rdi
    leaq filemode, %rsi
    call fopen
    testq %rax, %rax      # check for null
    jz fail_file
    movq %rax, -16(%rbp)

    movq -16(%rbp), %rdi
    call count_newlines

    # show info
    leaq fmt, %rdi
    movq -8(%rbp), %rsi
    movl %eax, %edx
    xorl %eax, %eax
    call printf

    # close file
    movq -16(%rbp), %rdi
    call fclose

    # finish
    jmp epilogue

count_newlines:
    pushq %rbp
    movq %rsp, %rbp
    subq $16, %rsp
    movq %rdi, -8(%rbp)
    movq $0, -16(%rbp)

newline_loop:
    movq -8(%rbp), %rdi
    call fgetc
    cmpl $0xa, %eax       # check for '\n'
    je increment_counter
next_loop:
    cmpl $-1, %eax        # check for EOF
    je exit_loop
    jmp newline_loop

increment_counter:
    incq -16(%rbp)
    jmp next_loop

exit_loop:
    movq -16(%rbp), %rax
    addq $16, %rsp
    leave
    ret

fail_usg:
    leaq fail_usage, %rdi
    call puts
    jmp epilogue

fail_file:
    leaq fail_no_such_file, %rdi
    movq -8(%rbp), %rsi
    xorl %eax, %eax
    call printf
    jmp epilogue

epilogue:
    addq $32, %rsp
    leave
    ret
