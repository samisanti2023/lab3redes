	.file	"subscriber_tcp.c"
	.text
	.section	.rodata.str1.8,"aMS",@progbits,1
	.align 8
.LC0:
	.string	"Uso: %s <ip_broker> <puerto> <tema1> [tema2] [tema3] ...\n"
	.section	.rodata.str1.1,"aMS",@progbits,1
.LC1:
	.string	"socket"
.LC2:
	.string	"inet_pton"
.LC3:
	.string	"connect"
	.section	.rodata.str1.8
	.align 8
.LC4:
	.string	"Subscriber TCP conectado al broker %s:%d\n"
	.section	.rodata.str1.1
.LC5:
	.string	"SUB %s\n"
	.section	.rodata.str1.8
	.align 8
.LC6:
	.string	"Conexion cerrada por el broker\n"
	.section	.rodata.str1.1
.LC7:
	.string	"%s"
.LC8:
	.string	"send"
.LC9:
	.string	"Suscrito a: %s\n"
	.section	.text.startup,"ax",@progbits
	.p2align 4
	.globl	main
	.type	main, @function
main:
.LFB58:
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
	movq	%rsi, %rbx
	subq	$1080, %rsp
	.cfi_def_cfa_offset 1136
	movq	%fs:40, %rax
	movq	%rax, 1064(%rsp)
	xorl	%eax, %eax
	cmpl	$3, %edi
	jle	.L22
	movl	%edi, %r14d
	movq	16(%rsi), %rdi
	movq	8(%rsi), %r13
	movl	$10, %edx
	xorl	%esi, %esi
	call	strtol@PLT
	movq	%rax, %rbp
	movl	%eax, %r15d
	testl	%eax, %eax
	jle	.L23
	xorl	%edx, %edx
	movl	$1, %esi
	movl	$2, %edi
	call	socket@PLT
	movl	%eax, %r12d
	testl	%eax, %eax
	js	.L24
	leaq	16(%rsp), %r8
	pxor	%xmm0, %xmm0
	rolw	$8, %bp
	movq	%r13, %rsi
	leaq	20(%rsp), %rdx
	movl	$2, %edi
	movaps	%xmm0, 16(%rsp)
	movq	%r8, 8(%rsp)
	movw	$2, 16(%rsp)
	movw	%bp, 18(%rsp)
	call	inet_pton@PLT
	movq	8(%rsp), %r8
	testl	%eax, %eax
	jle	.L25
	movl	$16, %edx
	movq	%r8, %rsi
	movl	%r12d, %edi
	call	connect@PLT
	testl	%eax, %eax
	js	.L26
	movl	$1, %esi
	movl	$13, %edi
	leaq	32(%rsp), %rbp
	call	__sysv_signal@PLT
	movq	%r13, %rdx
	movl	%r15d, %ecx
	movl	$1, %edi
	leaq	.LC4(%rip), %rsi
	xorl	%eax, %eax
	leaq	24(%rbx), %r13
	call	__printf_chk@PLT
	leal	-4(%r14), %eax
	leaq	.LC9(%rip), %r14
	leaq	32(%rbx,%rax,8), %rax
	movq	%rax, 8(%rsp)
	.p2align 4,,10
	.p2align 3
.L13:
	movq	0(%r13), %r9
	leaq	.LC5(%rip), %r8
	movq	%rbp, %rdi
	xorl	%eax, %eax
	movl	$1024, %ecx
	movl	$1, %edx
	movl	$1024, %esi
	call	__snprintf_chk@PLT
	movq	%rbp, %rdi
	call	strlen@PLT
	movq	%rax, %rbx
	testq	%rax, %rax
	je	.L8
	xorl	%r15d, %r15d
	jmp	.L10
	.p2align 4,,10
	.p2align 3
.L27:
	addq	%rax, %r15
	cmpq	%r15, %rbx
	jbe	.L8
.L10:
	movq	%rbx, %rdx
	xorl	%ecx, %ecx
	leaq	0(%rbp,%r15), %rsi
	movl	%r12d, %edi
	subq	%r15, %rdx
	call	send@PLT
	testq	%rax, %rax
	jg	.L27
	leaq	.LC8(%rip), %rdi
	call	perror@PLT
	movl	%r12d, %edi
	call	close@PLT
	movl	$1, %eax
	jmp	.L1
	.p2align 4,,10
	.p2align 3
.L8:
	movq	0(%r13), %rdx
	movq	%r14, %rsi
	movl	$1, %edi
	xorl	%eax, %eax
	addq	$8, %r13
	call	__printf_chk@PLT
	cmpq	8(%rsp), %r13
	jne	.L13
	leaq	.LC7(%rip), %rbx
	jmp	.L12
	.p2align 4,,10
	.p2align 3
.L11:
	movb	$0, 32(%rsp,%rax)
	movl	$1, %edi
	movq	%rbp, %rdx
	movq	%rbx, %rsi
	xorl	%eax, %eax
	call	__printf_chk@PLT
	movq	stdout(%rip), %rdi
	call	fflush@PLT
.L12:
	xorl	%ecx, %ecx
	movl	$1023, %edx
	movq	%rbp, %rsi
	movl	%r12d, %edi
	call	recv@PLT
	testq	%rax, %rax
	jg	.L11
	leaq	.LC6(%rip), %rsi
	movl	$1, %edi
	xorl	%eax, %eax
	call	__printf_chk@PLT
	movl	%r12d, %edi
	call	close@PLT
	xorl	%eax, %eax
	jmp	.L1
.L22:
	movq	(%rsi), %rcx
	movq	stderr(%rip), %rdi
	leaq	.LC0(%rip), %rdx
	movl	$1, %esi
	call	__fprintf_chk@PLT
	movl	$1, %eax
.L1:
	movq	1064(%rsp), %rdx
	subq	%fs:40, %rdx
	jne	.L28
	addq	$1080, %rsp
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
.L23:
	.cfi_restore_state
	movq	(%rbx), %rcx
	movq	stderr(%rip), %rdi
	leaq	.LC0(%rip), %rdx
	xorl	%eax, %eax
	movl	$1, %esi
	call	__fprintf_chk@PLT
	movl	$1, %eax
	jmp	.L1
.L25:
	leaq	.LC2(%rip), %rdi
	call	perror@PLT
	movl	%r12d, %edi
	call	close@PLT
	movl	$1, %eax
	jmp	.L1
.L24:
	leaq	.LC1(%rip), %rdi
	call	perror@PLT
	movl	$1, %eax
	jmp	.L1
.L26:
	leaq	.LC3(%rip), %rdi
	call	perror@PLT
	movl	%r12d, %edi
	call	close@PLT
	movl	$1, %eax
	jmp	.L1
.L28:
	call	__stack_chk_fail@PLT
	.cfi_endproc
.LFE58:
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
