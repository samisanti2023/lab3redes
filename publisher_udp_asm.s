	.file	"publisher_udp.c"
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
	.section	.rodata.str1.8
	.align 8
.LC3:
	.string	"Publisher UDP enviando a %s:%d\n"
	.section	.rodata.str1.1
.LC4:
	.string	"PUB %s %s: evento %d"
.LC5:
	.string	"sendto"
.LC6:
	.string	"Enviado: %s\n"
	.section	.text.startup,"ax",@progbits
	.p2align 4
	.globl	main
	.type	main, @function
main:
.LFB57:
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
	movq	%rsi, %r12
	pushq	%rbp
	.cfi_def_cfa_offset 48
	.cfi_offset 6, -48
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
	ja	.L11
	movl	%edi, %ebx
	movq	16(%rsi), %rdi
	movq	8(%rsi), %r15
	movl	$10, %edx
	xorl	%esi, %esi
	movl	$10, %r13d
	call	strtol@PLT
	movq	24(%r12), %r14
	movl	%eax, 16(%rsp)
	movq	%rax, %rbp
	movq	32(%r12), %rax
	movq	%rax, 8(%rsp)
	cmpl	$5, %ebx
	jne	.L18
.L4:
	testl	%ebp, %ebp
	jle	.L11
	testl	%r13d, %r13d
	jle	.L11
	movl	$1000, %ebx
.L5:
	xorl	%edx, %edx
	movl	$2, %esi
	movl	$2, %edi
	call	socket@PLT
	movl	%eax, %r12d
	testl	%eax, %eax
	js	.L19
	movl	%ebp, %ecx
	pxor	%xmm0, %xmm0
	leaq	52(%rsp), %rdx
	movq	%r15, %rsi
	rolw	$8, %cx
	movl	$2, %edi
	movaps	%xmm0, 48(%rsp)
	movw	$2, 48(%rsp)
	movw	%cx, 50(%rsp)
	call	inet_pton@PLT
	testl	%eax, %eax
	jle	.L20
	movl	16(%rsp), %ecx
	movq	%r15, %rdx
	leaq	.LC3(%rip), %rsi
	xorl	%eax, %eax
	movl	$1, %edi
	movl	$1, %ebp
	leaq	48(%rsp), %r15
	call	__printf_chk@PLT
	movl	%ebx, %eax
	movl	$1000, %ecx
	leaq	64(%rsp), %rbx
	cltd
	idivl	%ecx
	cltq
	movslq	%edx, %rdx
	movq	%rax, 16(%rsp)
	imulq	$1000000, %rdx, %rax
	movq	%rax, 24(%rsp)
	.p2align 4,,10
	.p2align 3
.L10:
	pushq	%rbp
	.cfi_def_cfa_offset 1176
	movq	%r14, %r9
	leaq	.LC4(%rip), %r8
	movl	$1024, %ecx
	pushq	16(%rsp)
	.cfi_def_cfa_offset 1184
	movl	$1, %edx
	movl	$1024, %esi
	xorl	%eax, %eax
	movq	%rbx, %rdi
	call	__snprintf_chk@PLT
	movq	%rbx, %rdi
	call	strlen@PLT
	xorl	%ecx, %ecx
	movl	$16, %r9d
	movq	%r15, %r8
	movq	%rax, %rdx
	movq	%rbx, %rsi
	movl	%r12d, %edi
	call	sendto@PLT
	popq	%rdx
	.cfi_def_cfa_offset 1176
	popq	%rcx
	.cfi_def_cfa_offset 1168
	testq	%rax, %rax
	js	.L21
	movq	%rbx, %rdx
	leaq	.LC6(%rip), %rsi
	xorl	%eax, %eax
	addl	$1, %ebp
	movl	$1, %edi
	call	__printf_chk@PLT
	movq	16(%rsp), %rax
	leaq	32(%rsp), %rdi
	xorl	%esi, %esi
	movq	%rax, 32(%rsp)
	movq	24(%rsp), %rax
	movq	%rax, 40(%rsp)
	call	nanosleep@PLT
	cmpl	%r13d, %ebp
	jle	.L10
	movl	%r12d, %edi
	call	close@PLT
	xorl	%eax, %eax
	jmp	.L1
.L18:
	movq	40(%r12), %rdi
	movl	$10, %edx
	xorl	%esi, %esi
	call	strtol@PLT
	movq	%rax, 24(%rsp)
	movl	%eax, %r13d
	cmpl	$7, %ebx
	jne	.L4
	movq	48(%r12), %rdi
	xorl	%esi, %esi
	movl	$10, %edx
	call	strtol@PLT
	movq	24(%rsp), %r8
	movl	%eax, %ebx
	testl	%r8d, %r8d
	setle	%dl
	testl	%ebp, %ebp
	setle	%sil
	orb	%sil, %dl
	jne	.L11
	testl	%eax, %eax
	jns	.L5
	.p2align 4,,10
	.p2align 3
.L11:
	movq	(%r12), %rcx
	movq	stderr(%rip), %rdi
	leaq	.LC0(%rip), %rdx
	xorl	%eax, %eax
	movl	$1, %esi
	call	__fprintf_chk@PLT
	movl	$1, %eax
.L1:
	movq	1096(%rsp), %rdx
	subq	%fs:40, %rdx
	jne	.L22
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
.L20:
	.cfi_restore_state
	leaq	.LC2(%rip), %rdi
	call	perror@PLT
	movl	%r12d, %edi
	call	close@PLT
	movl	$1, %eax
	jmp	.L1
.L19:
	leaq	.LC1(%rip), %rdi
	call	perror@PLT
	movl	$1, %eax
	jmp	.L1
.L21:
	leaq	.LC5(%rip), %rdi
	call	perror@PLT
	movl	%r12d, %edi
	call	close@PLT
	movl	$1, %eax
	jmp	.L1
.L22:
	call	__stack_chk_fail@PLT
	.cfi_endproc
.LFE57:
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
