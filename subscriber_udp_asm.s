	.file	"subscriber_udp.c"
	.text
	.section	.rodata.str1.8,"aMS",@progbits,1
	.align 8
.LC0:
	.string	"Uso: %s <ip_broker> <puerto> <tema1> [tema2] [tema3] ...\n"
	.section	.rodata.str1.1,"aMS",@progbits,1
.LC1:
	.string	"socket"
.LC2:
	.string	"bind"
.LC3:
	.string	"inet_pton"
	.section	.rodata.str1.8
	.align 8
.LC4:
	.string	"Subscriber UDP listo y escuchando respuestas del broker %s:%d\n"
	.section	.rodata.str1.1
.LC5:
	.string	"SUB %s"
.LC6:
	.string	"sendto"
.LC7:
	.string	"Suscrito a: %s\n"
.LC8:
	.string	"recvfrom"
.LC9:
	.string	"%s\n"
	.section	.text.startup,"ax",@progbits
	.p2align 4
	.globl	main
	.type	main, @function
main:
.LFB56:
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
	subq	$1080, %rsp
	.cfi_def_cfa_offset 1136
	movq	%fs:40, %rax
	movq	%rax, 1064(%rsp)
	xorl	%eax, %eax
	cmpl	$3, %edi
	jle	.L16
	movl	%edi, %r13d
	movq	16(%rsi), %rdi
	movq	8(%rsi), %r14
	movl	$10, %edx
	xorl	%esi, %esi
	call	strtol@PLT
	movq	%rax, %rbx
	movl	%eax, %r15d
	testl	%eax, %eax
	jle	.L17
	xorl	%edx, %edx
	movl	$2, %esi
	movl	$2, %edi
	call	socket@PLT
	movl	%eax, %r12d
	testl	%eax, %eax
	js	.L18
	pxor	%xmm0, %xmm0
	movq	%rsp, %rsi
	movl	$16, %edx
	movl	%eax, %edi
	movaps	%xmm0, (%rsp)
	movw	$2, (%rsp)
	call	bind@PLT
	pxor	%xmm0, %xmm0
	testl	%eax, %eax
	js	.L19
	rolw	$8, %bx
	leaq	20(%rsp), %rdx
	movq	%r14, %rsi
	movl	$2, %edi
	movaps	%xmm0, 16(%rsp)
	movw	$2, 16(%rsp)
	movw	%bx, 18(%rsp)
	call	inet_pton@PLT
	testl	%eax, %eax
	jle	.L20
	movl	%r15d, %ecx
	movq	%r14, %rdx
	leaq	.LC4(%rip), %rsi
	xorl	%eax, %eax
	movl	$1, %edi
	leaq	24(%rbp), %rbx
	leaq	.LC7(%rip), %r14
	call	__printf_chk@PLT
	leal	-4(%r13), %eax
	leaq	16(%rsp), %r13
	leaq	32(%rbp,%rax,8), %r15
	leaq	32(%rsp), %rbp
	.p2align 4,,10
	.p2align 3
.L9:
	movq	(%rbx), %r9
	leaq	.LC5(%rip), %r8
	movq	%rbp, %rdi
	xorl	%eax, %eax
	movl	$1024, %ecx
	movl	$1, %edx
	movl	$1024, %esi
	call	__snprintf_chk@PLT
	movq	%rbp, %rdi
	call	strlen@PLT
	xorl	%ecx, %ecx
	movl	$16, %r9d
	movq	%r13, %r8
	movq	%rax, %rdx
	movq	%rbp, %rsi
	movl	%r12d, %edi
	call	sendto@PLT
	testq	%rax, %rax
	js	.L21
	movq	(%rbx), %rdx
	movq	%r14, %rsi
	movl	$1, %edi
	xorl	%eax, %eax
	addq	$8, %rbx
	call	__printf_chk@PLT
	cmpq	%r15, %rbx
	jne	.L9
	leaq	.LC9(%rip), %rbx
	jmp	.L11
	.p2align 4,,10
	.p2align 3
.L10:
	movb	$0, 32(%rsp,%rax)
	movl	$1, %edi
	movq	%rbp, %rdx
	movq	%rbx, %rsi
	xorl	%eax, %eax
	call	__printf_chk@PLT
	movq	stdout(%rip), %rdi
	call	fflush@PLT
.L11:
	xorl	%r9d, %r9d
	xorl	%r8d, %r8d
	xorl	%ecx, %ecx
	movl	$1023, %edx
	movq	%rbp, %rsi
	movl	%r12d, %edi
	call	recvfrom@PLT
	testq	%rax, %rax
	jns	.L10
	leaq	.LC8(%rip), %rdi
	call	perror@PLT
	movl	%r12d, %edi
	call	close@PLT
	xorl	%eax, %eax
	jmp	.L1
.L16:
	movq	(%rsi), %rcx
	movq	stderr(%rip), %rdi
	leaq	.LC0(%rip), %rdx
	movl	$1, %esi
	call	__fprintf_chk@PLT
	movl	$1, %eax
.L1:
	movq	1064(%rsp), %rdx
	subq	%fs:40, %rdx
	jne	.L22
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
.L17:
	.cfi_restore_state
	movq	0(%rbp), %rcx
	movq	stderr(%rip), %rdi
	leaq	.LC0(%rip), %rdx
	xorl	%eax, %eax
	movl	$1, %esi
	call	__fprintf_chk@PLT
	movl	$1, %eax
	jmp	.L1
.L20:
	leaq	.LC3(%rip), %rdi
	call	perror@PLT
	movl	%r12d, %edi
	call	close@PLT
	movl	$1, %eax
	jmp	.L1
.L18:
	leaq	.LC1(%rip), %rdi
	call	perror@PLT
	movl	$1, %eax
	jmp	.L1
.L19:
	leaq	.LC2(%rip), %rdi
	call	perror@PLT
	movl	%r12d, %edi
	call	close@PLT
	movl	$1, %eax
	jmp	.L1
.L21:
	leaq	.LC6(%rip), %rdi
	call	perror@PLT
	movl	%r12d, %edi
	call	close@PLT
	movl	$1, %eax
	jmp	.L1
.L22:
	call	__stack_chk_fail@PLT
	.cfi_endproc
.LFE56:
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
