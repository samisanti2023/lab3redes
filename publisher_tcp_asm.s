	.file	"publisher_tcp.c"
	.text
	.section	.rodata.str1.8,"aMS",@progbits,1
	.align 8
.LC0:
	.string	"Uso: %s <ip_broker> <puerto> <tema> <nombre_publicador> [cantidad] [delay_ms]\n"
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
	.string	"Publisher TCP conectado al broker %s:%d\n"
	.section	.rodata.str1.1
.LC5:
	.string	"PUB %s %s: evento %d\n"
.LC6:
	.string	"send"
.LC7:
	.string	"Enviado: %s"
	.section	.text.startup,"ax",@progbits
	.p2align 4
	.globl	main
	.type	main, @function
main:
.LFB59:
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
	movq	%rsi, %rbp
	pushq	%rbx
	.cfi_def_cfa_offset 56
	.cfi_offset 3, -56
	subq	$1112, %rsp
	.cfi_def_cfa_offset 1168
	movq	%fs:40, %rax
	movq	%rax, 1096(%rsp)
	xorl	%eax, %eax
	leal	-5(%rdi), %eax
	cmpl	$2, %eax
	ja	.L15
	movl	%edi, %ebx
	movq	16(%rsi), %rdi
	movq	8(%rsi), %r13
	movl	$10, %edx
	xorl	%esi, %esi
	call	strtol@PLT
	movl	$10, 4(%rsp)
	movq	24(%rbp), %r14
	movl	%eax, 16(%rsp)
	movq	%rax, %r15
	movq	32(%rbp), %rax
	movq	%rax, 8(%rsp)
	cmpl	$5, %ebx
	jne	.L27
.L4:
	testl	%r15d, %r15d
	jle	.L15
	cmpl	$0, 4(%rsp)
	jle	.L15
	movl	$1000, %ebx
.L5:
	xorl	%edx, %edx
	movl	$1, %esi
	movl	$2, %edi
	call	socket@PLT
	movl	%eax, %r12d
	testl	%eax, %eax
	js	.L28
	movl	%r15d, %ecx
	pxor	%xmm0, %xmm0
	leaq	52(%rsp), %rdx
	movq	%r13, %rsi
	rolw	$8, %cx
	movl	$2, %edi
	movaps	%xmm0, 48(%rsp)
	leaq	48(%rsp), %rbp
	movw	$2, 48(%rsp)
	movw	%cx, 50(%rsp)
	call	inet_pton@PLT
	testl	%eax, %eax
	jle	.L29
	movl	$16, %edx
	movq	%rbp, %rsi
	movl	%r12d, %edi
	call	connect@PLT
	testl	%eax, %eax
	js	.L30
	movl	$1, %esi
	movl	$13, %edi
	leaq	64(%rsp), %rbp
	call	__sysv_signal@PLT
	movl	16(%rsp), %ecx
	movq	%r13, %rdx
	xorl	%eax, %eax
	leaq	.LC4(%rip), %rsi
	movl	$1, %edi
	movl	$1, %r13d
	call	__printf_chk@PLT
	movl	%ebx, %eax
	movl	$1000, %ecx
	cltd
	idivl	%ecx
	cltq
	movslq	%edx, %rdx
	movq	%rax, 16(%rsp)
	imulq	$1000000, %rdx, %rax
	movq	%rax, 24(%rsp)
	.p2align 4,,10
	.p2align 3
.L13:
	pushq	%r13
	.cfi_def_cfa_offset 1176
	movl	$1, %edx
	movq	%r14, %r9
	movl	$1024, %ecx
	pushq	16(%rsp)
	.cfi_def_cfa_offset 1184
	leaq	.LC5(%rip), %r8
	movq	%rbp, %rdi
	xorl	%eax, %eax
	movl	$1024, %esi
	call	__snprintf_chk@PLT
	movq	%rbp, %rdi
	call	strlen@PLT
	movq	%rax, %rbx
	popq	%rax
	.cfi_def_cfa_offset 1176
	popq	%rdx
	.cfi_def_cfa_offset 1168
	testq	%rbx, %rbx
	je	.L10
	xorl	%r15d, %r15d
	jmp	.L12
	.p2align 4,,10
	.p2align 3
.L31:
	addq	%rax, %r15
	cmpq	%r15, %rbx
	jbe	.L10
.L12:
	movq	%rbx, %rdx
	xorl	%ecx, %ecx
	leaq	0(%rbp,%r15), %rsi
	movl	%r12d, %edi
	subq	%r15, %rdx
	call	send@PLT
	testq	%rax, %rax
	jg	.L31
	leaq	.LC6(%rip), %rdi
	call	perror@PLT
	movl	%r12d, %edi
	call	close@PLT
	movl	$1, %eax
	jmp	.L1
.L27:
	movq	40(%rbp), %rdi
	movl	$10, %edx
	xorl	%esi, %esi
	call	strtol@PLT
	movl	%eax, 4(%rsp)
	movq	%rax, %r12
	cmpl	$7, %ebx
	jne	.L4
	movq	48(%rbp), %rdi
	xorl	%esi, %esi
	movl	$10, %edx
	call	strtol@PLT
	testl	%r12d, %r12d
	setle	%dl
	testl	%r15d, %r15d
	movl	%eax, %ebx
	setle	%sil
	orb	%sil, %dl
	jne	.L15
	testl	%eax, %eax
	jns	.L5
	.p2align 4,,10
	.p2align 3
.L15:
	movq	0(%rbp), %rcx
	movq	stderr(%rip), %rdi
	leaq	.LC0(%rip), %rdx
	xorl	%eax, %eax
	movl	$1, %esi
	call	__fprintf_chk@PLT
	movl	$1, %eax
.L1:
	movq	1096(%rsp), %rdx
	subq	%fs:40, %rdx
	jne	.L32
	addq	$1112, %rsp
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
	.p2align 4,,10
	.p2align 3
.L10:
	.cfi_restore_state
	movq	%rbp, %rdx
	leaq	.LC7(%rip), %rsi
	xorl	%eax, %eax
	addl	$1, %r13d
	movl	$1, %edi
	call	__printf_chk@PLT
	movq	16(%rsp), %rax
	leaq	32(%rsp), %rdi
	xorl	%esi, %esi
	movq	%rax, 32(%rsp)
	movq	24(%rsp), %rax
	movq	%rax, 40(%rsp)
	call	nanosleep@PLT
	cmpl	4(%rsp), %r13d
	jle	.L13
	movl	%r12d, %edi
	call	close@PLT
	xorl	%eax, %eax
	jmp	.L1
.L29:
	leaq	.LC2(%rip), %rdi
	call	perror@PLT
	movl	%r12d, %edi
	call	close@PLT
	movl	$1, %eax
	jmp	.L1
.L28:
	leaq	.LC1(%rip), %rdi
	call	perror@PLT
	movl	$1, %eax
	jmp	.L1
.L30:
	leaq	.LC3(%rip), %rdi
	call	perror@PLT
	movl	%r12d, %edi
	call	close@PLT
	movl	$1, %eax
	jmp	.L1
.L32:
	call	__stack_chk_fail@PLT
	.cfi_endproc
.LFE59:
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
