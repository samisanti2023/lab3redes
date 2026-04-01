	.file	"broker_tcp.c"
	.text
	.section	.rodata.str1.1,"aMS",@progbits,1
.LC0:
	.string	"Uso: %s <puerto>\n"
.LC1:
	.string	"socket"
.LC2:
	.string	"setsockopt"
.LC3:
	.string	"bind"
.LC4:
	.string	"listen"
	.section	.rodata.str1.8,"aMS",@progbits,1
	.align 8
.LC5:
	.string	"TCP broker escuchando en el puerto %d\n"
	.section	.rodata.str1.1
.LC6:
	.string	"select"
.LC7:
	.string	"accept"
	.section	.rodata.str1.8
	.align 8
.LC8:
	.string	"TCP broker: nuevo cliente fd=%d ip=%s puerto=%d\n"
	.section	.rodata.str1.1
.LC9:
	.string	"ERR broker lleno\n"
	.section	.rodata.str1.8
	.align 8
.LC10:
	.string	"TCP broker: cliente desconectado fd=%d\n"
	.section	.rodata.str1.1
.LC11:
	.string	"ERR mensaje demasiado largo\n"
.LC12:
	.string	"SUB "
.LC13:
	.string	"ERR tema invalido\n"
	.section	.rodata.str1.8
	.align 8
.LC14:
	.string	"TCP broker: fd=%d suscrito a %s\n"
	.section	.rodata.str1.1
.LC15:
	.string	"OK SUB\n"
.LC16:
	.string	"MSG %s %s\n"
.LC17:
	.string	"PUB "
.LC18:
	.string	"ERR formato PUB\n"
	.section	.rodata.str1.8
	.align 8
.LC19:
	.string	"TCP broker: tema=%s mensaje=%s\n"
	.section	.rodata.str1.1
.LC20:
	.string	"ERR comando desconocido\n"
	.section	.text.startup,"ax",@progbits
	.p2align 4
	.globl	main
	.type	main, @function
main:
.LFB69:
	.cfi_startproc
	endbr64
	pushq	%r15
	.cfi_def_cfa_offset 16
	.cfi_offset 15, -16
	pushq	%r14
	.cfi_def_cfa_offset 24
	.cfi_offset 14, -24
	pushq	%r13
	.cfi_def_cfa_offset 32
	.cfi_offset 13, -32
	pushq	%r12
	.cfi_def_cfa_offset 40
	.cfi_offset 12, -40
	pushq	%rbp
	.cfi_def_cfa_offset 48
	.cfi_offset 6, -48
	pushq	%rbx
	.cfi_def_cfa_offset 56
	.cfi_offset 3, -56
	leaq	-208896(%rsp), %r11
	.cfi_def_cfa 11, 208952
.LPSRL0:
	subq	$4096, %rsp
	orq	$0, (%rsp)
	cmpq	%r11, %rsp
	jne	.LPSRL0
	.cfi_def_cfa_register 7
	subq	$792, %rsp
	.cfi_def_cfa_offset 209744
	movq	%fs:40, %rax
	movq	%rax, 209672(%rsp)
	xorl	%eax, %eax
	movq	%rsi, %rbp
	cmpl	$2, %edi
	je	.L2
	movq	(%rsi), %rcx
	movq	stderr(%rip), %rdi
	leaq	.LC0(%rip), %rdx
	movl	$1, %esi
	call	__fprintf_chk@PLT
	movl	$1, %eax
.L1:
	movq	209672(%rsp), %rdx
	subq	%fs:40, %rdx
	jne	.L135
	addq	$209688, %rsp
	.cfi_remember_state
	.cfi_def_cfa_offset 56
	popq	%rbx
	.cfi_def_cfa_offset 48
	popq	%rbp
	.cfi_def_cfa_offset 40
	popq	%r12
	.cfi_def_cfa_offset 32
	popq	%r13
	.cfi_def_cfa_offset 24
	popq	%r14
	.cfi_def_cfa_offset 16
	popq	%r15
	.cfi_def_cfa_offset 8
	ret
.L2:
	.cfi_restore_state
	movq	8(%rsi), %rdi
	movl	$10, %edx
	xorl	%esi, %esi
	call	strtol@PLT
	movq	%rax, %rbx
	movl	%eax, %r12d
	testl	%eax, %eax
	jle	.L136
	leaq	256(%rsp), %rax
	leaq	66816(%rsp), %rdx
	movq	%rax, 56(%rsp)
	movq	%rdx, 24(%rsp)
	.p2align 4,,10
	.p2align 3
.L5:
	movl	$0, (%rax)
	addq	$2080, %rax
	movl	$-1, -2076(%rax)
	movl	$0, -2072(%rax)
	movl	$0, -20(%rax)
	cmpq	%rax, %rdx
	jne	.L5
	leaq	206592(%rsp), %rdx
	movq	24(%rsp), %rax
	movq	%rdx, 48(%rsp)
	.p2align 4,,10
	.p2align 3
.L6:
	movl	$0, (%rax)
	addq	$1092, %rax
	cmpq	%rax, %rdx
	jne	.L6
	xorl	%edx, %edx
	movl	$1, %esi
	movl	$2, %edi
	movl	$1, 108(%rsp)
	call	socket@PLT
	movl	%eax, 44(%rsp)
	testl	%eax, %eax
	js	.L137
	leaq	108(%rsp), %rax
	movl	44(%rsp), %edi
	movl	$4, %r8d
	movl	$2, %edx
	movq	%rax, %rcx
	movl	$1, %esi
	movq	%rax, 88(%rsp)
	call	setsockopt@PLT
	testl	%eax, %eax
	js	.L138
	movl	44(%rsp), %edi
	rolw	$8, %bx
	pxor	%xmm0, %xmm0
	leaq	128(%rsp), %rsi
	movl	$16, %edx
	movaps	%xmm0, 128(%rsp)
	movq	%rsi, 64(%rsp)
	movw	$2, 128(%rsp)
	movw	%bx, 130(%rsp)
	call	bind@PLT
	testl	%eax, %eax
	js	.L139
	movl	44(%rsp), %edi
	movl	$32, %esi
	call	listen@PLT
	testl	%eax, %eax
	js	.L140
	movl	$1, %esi
	movl	$13, %edi
	call	__sysv_signal@PLT
	movl	$1, %edi
	movl	%r12d, %edx
	xorl	%eax, %eax
	leaq	.LC5(%rip), %rsi
	call	__printf_chk@PLT
	movl	44(%rsp), %edi
	movl	$1, %eax
	movl	%edi, %ecx
	salq	%cl, %rax
	movq	%rax, 72(%rsp)
	movslq	%edi, %rax
	movq	%rax, 80(%rsp)
.L15:
	movq	64(%rsp), %rdi
	xorl	%eax, %eax
	movl	$32, %ecx
	movl	$1, %ebx
	rep stosl
	movq	80(%rsp), %rdi
	call	__fdelt_chk@PLT
	movq	72(%rsp), %rcx
	movq	56(%rsp), %rbp
	orq	%rcx, 128(%rsp,%rax,8)
	movl	44(%rsp), %r13d
	movq	24(%rsp), %r14
	.p2align 4,,10
	.p2align 3
.L12:
	movl	0(%rbp), %r12d
	testl	%r12d, %r12d
	je	.L11
	movslq	4(%rbp), %rdi
	movq	%rdi, %r12
	call	__fdelt_chk@PLT
	movq	%rbx, %rdx
	movl	%r12d, %ecx
	salq	%cl, %rdx
	orq	%rdx, 128(%rsp,%rax,8)
	cmpl	%r12d, %r13d
	cmovl	%r12d, %r13d
.L11:
	addq	$2080, %rbp
	cmpq	%rbp, %r14
	jne	.L12
	movq	64(%rsp), %rsi
	xorl	%r8d, %r8d
	xorl	%ecx, %ecx
	xorl	%edx, %edx
	leal	1(%r13), %edi
	call	select@PLT
	testl	%eax, %eax
	jns	.L13
	call	__errno_location@PLT
	cmpl	$4, (%rax)
	je	.L15
	leaq	.LC6(%rip), %rdi
	call	perror@PLT
	movl	44(%rsp), %edi
	call	close@PLT
	xorl	%eax, %eax
	jmp	.L1
.L136:
	movq	0(%rbp), %rcx
	movq	stderr(%rip), %rdi
	leaq	.LC0(%rip), %rdx
	xorl	%eax, %eax
	movl	$1, %esi
	call	__fprintf_chk@PLT
	movl	$1, %eax
	jmp	.L1
.L13:
	movq	80(%rsp), %rdi
	call	__fdelt_chk@PLT
	movq	72(%rsp), %rcx
	andq	128(%rsp,%rax,8), %rcx
	jne	.L141
.L16:
	movq	56(%rsp), %rax
	movq	%rax, 8(%rsp)
	jmp	.L71
	.p2align 4,,10
	.p2align 3
.L23:
	addq	$2080, 8(%rsp)
	movq	8(%rsp), %rax
	cmpq	24(%rsp), %rax
	je	.L15
.L71:
	movq	8(%rsp), %rax
	movl	(%rax), %ebp
	testl	%ebp, %ebp
	je	.L23
	movslq	4(%rax), %rdi
	movq	%rdi, %r12
	call	__fdelt_chk@PLT
	movl	%r12d, %ecx
	movq	%rax, %r8
	movl	$1, %eax
	salq	%cl, %rax
	andq	128(%rsp,%r8,8), %rax
	je	.L23
	movq	48(%rsp), %rsi
	xorl	%ecx, %ecx
	movl	$1023, %edx
	movl	%r12d, %edi
	call	recv@PLT
	movq	%rax, %rbx
	testq	%rax, %rax
	jle	.L142
	movq	8(%rsp), %rax
	movslq	2060(%rax), %rax
	leaq	(%rax,%rbx), %rdx
	cmpq	$1023, %rdx
	jg	.L143
	movq	8(%rsp), %r14
	movq	48(%rsp), %rsi
	movq	%rbx, %rdx
	leaq	1036(%r14), %rcx
	leaq	(%rcx,%rax), %rdi
	movq	%rcx, 32(%rsp)
	call	memcpy@PLT
	addl	2060(%r14), %ebx
	movl	%ebx, 2060(%r14)
	movslq	%ebx, %rbx
	movb	$0, 1036(%r14,%rbx)
	.p2align 4,,10
	.p2align 3
.L70:
	movq	32(%rsp), %r14
	movl	$10, %esi
	movq	%r14, %rdi
	call	strchr@PLT
	testq	%rax, %rax
	je	.L23
	subq	%r14, %rax
	leaq	207616(%rsp), %rbp
	movl	$1024, %ecx
	movq	%r14, %rsi
	leal	1(%rax), %ebx
	movq	%rbp, %rdi
	movslq	%ebx, %r12
	movq	%r12, %rdx
	call	__memcpy_chk@PLT
	movq	8(%rsp), %r15
	movq	%r14, %rdi
	leaq	(%r14,%r12), %rsi
	movb	$0, 207616(%rsp,%r12)
	movl	2060(%r15), %eax
	movl	%eax, %edx
	movl	%eax, 16(%rsp)
	subl	%ebx, %edx
	movslq	%edx, %rdx
	call	memmove@PLT
	movl	2060(%r15), %eax
	movq	%rbp, %rdi
	movl	%eax, 16(%rsp)
	subl	%ebx, %eax
	movl	%eax, 2060(%r15)
	cltq
	movb	$0, 1036(%r15,%rax)
	call	strlen@PLT
	testq	%rax, %rax
	jne	.L30
	jmp	.L33
	.p2align 4,,10
	.p2align 3
.L34:
	movb	$0, 0(%rbp,%rax)
	testq	%rax, %rax
	je	.L33
.L30:
	subq	$1, %rax
	movzbl	0(%rbp,%rax), %edx
	cmpb	$10, %dl
	je	.L34
	cmpb	$13, %dl
	je	.L34
.L33:
	cmpb	$0, 207616(%rsp)
	je	.L35
	movl	$4, %edx
	leaq	.LC12(%rip), %rsi
	movq	%rbp, %rdi
	call	strncmp@PLT
	testl	%eax, %eax
	jne	.L36
	cmpb	$0, 207620(%rsp)
	je	.L144
	movq	8(%rsp), %rcx
	leaq	207620(%rsp), %r13
	movslq	8(%rcx), %rbp
	cmpl	$15, %ebp
	jg	.L39
	testl	%ebp, %ebp
	jle	.L40
	leal	-1(%rbp), %eax
	leaq	12(%rcx), %r12
	salq	$6, %rax
	leaq	76(%rcx,%rax), %rbx
	jmp	.L41
	.p2align 4,,10
	.p2align 3
.L145:
	addq	$64, %r12
	cmpq	%r12, %rbx
	je	.L40
.L41:
	movq	%r13, %rsi
	movq	%r12, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.L145
.L39:
	movq	8(%rsp), %rax
	movq	%r13, %rcx
	movl	$1, %edi
	xorl	%r12d, %r12d
	leaq	.LC14(%rip), %rsi
	leaq	.LC15(%rip), %rbp
	movl	$7, %ebx
	movl	4(%rax), %r14d
	xorl	%eax, %eax
	movl	%r14d, %edx
	call	__printf_chk@PLT
	.p2align 4,,10
	.p2align 3
.L43:
	movq	%rbx, %rdx
	xorl	%ecx, %ecx
	leaq	0(%rbp,%r12), %rsi
	movl	%r14d, %edi
	subq	%r12, %rdx
	call	send@PLT
	testq	%rax, %rax
	jle	.L42
	addq	%rax, %r12
	cmpq	$6, %r12
	jbe	.L43
	movq	24(%rsp), %rax
	leaq	205504(%rsp), %rbp
	leaq	208640(%rsp), %r12
	subq	$1088, %rax
	movq	%rax, 16(%rsp)
	.p2align 4,,10
	.p2align 3
.L49:
	movl	-4(%rbp), %ebx
	testl	%ebx, %ebx
	je	.L46
	movq	%r13, %rsi
	movq	%rbp, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.L46
	subq	$8, %rsp
	.cfi_def_cfa_offset 209752
	leaq	64(%rbp), %rax
	movq	%rbp, %r9
	movl	$1024, %ecx
	pushq	%rax
	.cfi_def_cfa_offset 209760
	leaq	.LC16(%rip), %r8
	movl	$1, %edx
	movq	%r12, %rdi
	movl	$1024, %esi
	xorl	%eax, %eax
	call	__snprintf_chk@PLT
	movq	%r12, %rdi
	call	strlen@PLT
	popq	%r10
	.cfi_def_cfa_offset 209752
	popq	%r11
	.cfi_def_cfa_offset 209744
	movq	%rax, %rbx
	testq	%rax, %rax
	je	.L46
	xorl	%r15d, %r15d
	jmp	.L48
	.p2align 4,,10
	.p2align 3
.L146:
	addq	%rax, %r15
	cmpq	%r15, %rbx
	jbe	.L46
.L48:
	movq	%rbx, %rdx
	xorl	%ecx, %ecx
	leaq	(%r12,%r15), %rsi
	movl	%r14d, %edi
	subq	%r15, %rdx
	call	send@PLT
	testq	%rax, %rax
	jg	.L146
	movq	8(%rsp), %rax
	cmpl	$0, (%rax)
	je	.L35
	movl	%r14d, %edx
	leaq	.LC10(%rip), %rsi
	movl	$1, %edi
	xorl	%eax, %eax
	call	__printf_chk@PLT
	movl	%r14d, %edi
	call	close@PLT
	movq	8(%rsp), %rax
	movl	$0, (%rax)
	movl	$-1, 4(%rax)
	movl	$0, 8(%rax)
	movl	$0, 2060(%rax)
	.p2align 4,,10
	.p2align 3
.L35:
	movq	8(%rsp), %rax
	movl	(%rax), %eax
	testl	%eax, %eax
	jne	.L70
	jmp	.L23
	.p2align 4,,10
	.p2align 3
.L46:
	subq	$1092, %rbp
	cmpq	%rbp, 16(%rsp)
	jne	.L49
	jmp	.L35
	.p2align 4,,10
	.p2align 3
.L36:
	movl	$4, %edx
	leaq	.LC17(%rip), %rsi
	movq	%rbp, %rdi
	call	strncmp@PLT
	testl	%eax, %eax
	jne	.L50
	leaq	207620(%rsp), %r13
	movl	$32, %esi
	movq	%r13, %rdi
	call	strchr@PLT
	testq	%rax, %rax
	je	.L147
	movb	$0, (%rax)
	cmpb	$0, 207620(%rsp)
	je	.L53
	cmpb	$0, 1(%rax)
	jne	.L54
.L53:
	movq	8(%rsp), %rax
	xorl	%r13d, %r13d
	movl	$16, %ebp
	leaq	.LC18(%rip), %rbx
	movl	4(%rax), %r12d
	.p2align 4,,10
	.p2align 3
.L55:
	movq	%rbp, %rdx
	xorl	%ecx, %ecx
	leaq	(%rbx,%r13), %rsi
	movl	%r12d, %edi
	subq	%r13, %rdx
	call	send@PLT
	testq	%rax, %rax
	jle	.L35
	addq	%rax, %r13
	cmpq	$15, %r13
	jbe	.L55
	jmp	.L35
.L144:
	movq	8(%rsp), %rax
	xorl	%r13d, %r13d
	movl	$18, %ebx
	leaq	.LC13(%rip), %rbp
	movl	4(%rax), %r12d
	.p2align 4,,10
	.p2align 3
.L38:
	movq	%rbx, %rdx
	xorl	%ecx, %ecx
	leaq	0(%rbp,%r13), %rsi
	movl	%r12d, %edi
	subq	%r13, %rdx
	call	send@PLT
	testq	%rax, %rax
	jle	.L35
	addq	%rax, %r13
	cmpq	$17, %r13
	jbe	.L38
	jmp	.L35
.L50:
	movq	8(%rsp), %rax
	xorl	%r13d, %r13d
	movl	$24, %ebx
	leaq	.LC20(%rip), %rbp
	movl	4(%rax), %r12d
	.p2align 4,,10
	.p2align 3
.L69:
	movq	%rbx, %rdx
	xorl	%ecx, %ecx
	leaq	0(%rbp,%r13), %rsi
	movl	%r12d, %edi
	subq	%r13, %rdx
	call	send@PLT
	testq	%rax, %rax
	jle	.L35
	addq	%rax, %r13
	cmpq	$23, %r13
	jbe	.L69
	jmp	.L35
.L42:
	movq	8(%rsp), %rax
	cmpl	$0, (%rax)
	je	.L23
	movl	$1, %edi
	movl	%r14d, %edx
	leaq	.LC10(%rip), %rsi
	xorl	%eax, %eax
	call	__printf_chk@PLT
	movl	%r14d, %edi
.L133:
	call	close@PLT
	movq	8(%rsp), %rax
	movl	$0, (%rax)
	movl	$-1, 4(%rax)
	movl	$0, 8(%rax)
	movl	$0, 2060(%rax)
	jmp	.L23
.L40:
	movq	8(%rsp), %rbx
	salq	$6, %rbp
	movl	$63, %edx
	movq	%r13, %rsi
	leaq	12(%rbx,%rbp), %rdi
	call	strncpy@PLT
	movslq	8(%rbx), %rdx
	movq	%rdx, %rax
	salq	$6, %rdx
	addl	$1, %eax
	movb	$0, 75(%rbx,%rdx)
	movl	%eax, 8(%rbx)
	jmp	.L39
.L143:
	movq	8(%rsp), %rax
	xorl	%r13d, %r13d
	movl	$28, %ebx
	leaq	.LC11(%rip), %rbp
	movl	$0, 2060(%rax)
	.p2align 4,,10
	.p2align 3
.L28:
	movq	%rbx, %rdx
	xorl	%ecx, %ecx
	leaq	0(%rbp,%r13), %rsi
	movl	%r12d, %edi
	subq	%r13, %rdx
	call	send@PLT
	testq	%rax, %rax
	jle	.L23
	addq	%rax, %r13
	cmpq	$27, %r13
	jbe	.L28
	jmp	.L23
.L54:
	leaq	1(%rax), %rbx
	movq	%r13, %rdx
	movl	$1, %edi
	xorl	%eax, %eax
	movq	%rbx, %rcx
	leaq	.LC19(%rip), %rsi
	call	__printf_chk@PLT
	movq	24(%rsp), %rbp
	movq	48(%rsp), %r12
	jmp	.L58
	.p2align 4,,10
	.p2align 3
.L56:
	addq	$1092, %rbp
	cmpq	%rbp, %r12
	je	.L148
.L58:
	movl	0(%rbp), %r9d
	testl	%r9d, %r9d
	je	.L56
	leaq	4(%rbp), %rdi
	movq	%r13, %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.L56
.L132:
	leaq	68(%rbp), %rdi
	movl	$1023, %edx
	movq	%rbx, %rsi
	call	strncpy@PLT
	movb	$0, 1091(%rbp)
.L57:
	movl	$1024, %esi
	movq	%r13, %r9
	movl	$1, %edx
	xorl	%eax, %eax
	leaq	208640(%rsp), %r14
	pushq	%rcx
	.cfi_def_cfa_offset 209752
	leaq	.LC16(%rip), %r8
	movl	$1024, %ecx
	pushq	%rbx
	.cfi_def_cfa_offset 209760
	movq	%r14, %rdi
	call	__snprintf_chk@PLT
	popq	%rsi
	.cfi_def_cfa_offset 209752
	popq	%rdi
	.cfi_def_cfa_offset 209744
	movq	56(%rsp), %rbp
	.p2align 4,,10
	.p2align 3
.L68:
	movl	0(%rbp), %edx
	testl	%edx, %edx
	je	.L62
	movl	8(%rbp), %eax
	testl	%eax, %eax
	jle	.L62
	subl	$1, %eax
	leaq	12(%rbp), %rbx
	salq	$6, %rax
	leaq	76(%rbp,%rax), %r15
	jmp	.L65
	.p2align 4,,10
	.p2align 3
.L149:
	addq	$64, %rbx
	cmpq	%r15, %rbx
	je	.L62
.L65:
	movq	%r13, %rsi
	movq	%rbx, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.L149
	movq	%r14, %rdi
	movl	4(%rbp), %r15d
	xorl	%r12d, %r12d
	call	strlen@PLT
	movq	%rax, %rbx
	testq	%rax, %rax
	jne	.L67
	jmp	.L62
	.p2align 4,,10
	.p2align 3
.L150:
	addq	%rax, %r12
	cmpq	%r12, %rbx
	jbe	.L62
.L67:
	movq	%rbx, %rdx
	xorl	%ecx, %ecx
	leaq	(%r14,%r12), %rsi
	movl	%r15d, %edi
	subq	%r12, %rdx
	call	send@PLT
	testq	%rax, %rax
	jg	.L150
	movl	%r15d, %edx
	leaq	.LC10(%rip), %rsi
	movl	$1, %edi
	xorl	%eax, %eax
	call	__printf_chk@PLT
	movl	%r15d, %edi
	call	close@PLT
	movl	$0, 0(%rbp)
	movl	$-1, 4(%rbp)
	movl	$0, 8(%rbp)
	movl	$0, 2060(%rbp)
	.p2align 4,,10
	.p2align 3
.L62:
	addq	$2080, %rbp
	cmpq	%rbp, 24(%rsp)
	jne	.L68
	jmp	.L35
.L147:
	movq	8(%rsp), %rax
	xorl	%r13d, %r13d
	movl	$16, %ebp
	leaq	.LC18(%rip), %rbx
	movl	4(%rax), %r12d
	.p2align 4,,10
	.p2align 3
.L52:
	movq	%rbp, %rdx
	xorl	%ecx, %ecx
	leaq	(%rbx,%r13), %rsi
	movl	%r12d, %edi
	subq	%r13, %rdx
	call	send@PLT
	testq	%rax, %rax
	jle	.L35
	addq	%rax, %r13
	cmpq	$15, %r13
	jbe	.L52
	jmp	.L35
.L148:
	movq	24(%rsp), %rbp
	movq	48(%rsp), %rax
	jmp	.L60
	.p2align 4,,10
	.p2align 3
.L59:
	addq	$1092, %rbp
	cmpq	%rbp, %rax
	je	.L57
.L60:
	movl	0(%rbp), %r8d
	testl	%r8d, %r8d
	jne	.L59
	movl	$1, 0(%rbp)
	leaq	4(%rbp), %rdi
	movl	$63, %edx
	movq	%r13, %rsi
	call	strncpy@PLT
	movb	$0, 67(%rbp)
	jmp	.L132
.L142:
	movl	$1, %edi
	movl	%r12d, %edx
	leaq	.LC10(%rip), %rsi
	xorl	%eax, %eax
	call	__printf_chk@PLT
	movl	%r12d, %edi
	jmp	.L133
.L141:
	movq	88(%rsp), %rdx
	movl	44(%rsp), %edi
	leaq	112(%rsp), %rsi
	movl	$16, 108(%rsp)
	call	accept@PLT
	movl	%eax, %r12d
	movq	56(%rsp), %rax
	testl	%r12d, %r12d
	js	.L151
	movq	24(%rsp), %rdx
	jmp	.L17
.L19:
	addq	$2080, %rax
	cmpq	%rax, %rdx
	je	.L152
.L17:
	cmpl	$0, (%rax)
	jne	.L19
	movdqa	112(%rsp), %xmm1
	movl	%r12d, 4(%rax)
	movl	$1, (%rax)
	movzwl	114(%rsp), %ebx
	movl	$0, 8(%rax)
	movl	116(%rsp), %edi
	movl	$0, 2060(%rax)
	rolw	$8, %bx
	movb	$0, 1036(%rax)
	movaps	%xmm1, 2064(%rax)
	call	inet_ntoa@PLT
	movzwl	%bx, %r8d
	movl	%r12d, %edx
	leaq	.LC8(%rip), %rsi
	movq	%rax, %rcx
	movl	$1, %edi
	xorl	%eax, %eax
	call	__printf_chk@PLT
	jmp	.L16
.L151:
	leaq	.LC7(%rip), %rdi
	call	perror@PLT
	jmp	.L16
.L152:
	xorl	%ebp, %ebp
	leaq	.LC9(%rip), %r13
	movl	$17, %ebx
.L21:
	movq	%rbx, %rdx
	xorl	%ecx, %ecx
	leaq	0(%r13,%rbp), %rsi
	movl	%r12d, %edi
	subq	%rbp, %rdx
	call	send@PLT
	testq	%rax, %rax
	jle	.L20
	addq	%rax, %rbp
	cmpq	$16, %rbp
	jbe	.L21
.L20:
	movl	%r12d, %edi
	call	close@PLT
	jmp	.L16
.L135:
	call	__stack_chk_fail@PLT
.L137:
	leaq	.LC1(%rip), %rdi
	call	perror@PLT
	movl	$1, %eax
	jmp	.L1
.L138:
	leaq	.LC2(%rip), %rdi
	call	perror@PLT
	movl	44(%rsp), %edi
	call	close@PLT
	movl	$1, %eax
	jmp	.L1
.L139:
	leaq	.LC3(%rip), %rdi
	call	perror@PLT
	movl	44(%rsp), %edi
	call	close@PLT
	movl	$1, %eax
	jmp	.L1
.L140:
	leaq	.LC4(%rip), %rdi
	call	perror@PLT
	movl	44(%rsp), %edi
	call	close@PLT
	movl	$1, %eax
	jmp	.L1
	.cfi_endproc
.LFE69:
	.size	main, .-main
	.ident	"GCC: (Ubuntu 11.4.0-1ubuntu1~22.04.3) 11.4.0"
	.section	.note.GNU-stack,"",@progbits
	.section	.note.gnu.property,"a"
	.align 8
	.long	1f - 0f
	.long	4f - 1f
	.long	5
0:
	.string	"GNU"
1:
	.align 8
	.long	0xc0000002
	.long	3f - 2f
2:
	.long	0x3
3:
	.align 8
4:
