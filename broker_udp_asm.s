	.file	"broker_udp.c"
	.text
	.p2align 4
	.type	send_reply, @function
send_reply:
.LFB64:
	.cfi_startproc
	pushq	%r12
	.cfi_def_cfa_offset 16
	.cfi_offset 12, -16
	movl	%edi, %r12d
	movq	%rdx, %rdi
	pushq	%rbp
	.cfi_def_cfa_offset 24
	.cfi_offset 6, -24
	movq	%rdx, %rbp
	pushq	%rbx
	.cfi_def_cfa_offset 32
	.cfi_offset 3, -32
	movq	%rsi, %rbx
	call	strlen@PLT
	movq	%rbx, %r8
	movq	%rbp, %rsi
	popq	%rbx
	.cfi_def_cfa_offset 24
	movl	%r12d, %edi
	popq	%rbp
	.cfi_def_cfa_offset 16
	movq	%rax, %rdx
	movl	$16, %r9d
	xorl	%ecx, %ecx
	popq	%r12
	.cfi_def_cfa_offset 8
	jmp	sendto@PLT
	.cfi_endproc
.LFE64:
	.size	send_reply, .-send_reply
	.section	.rodata.str1.1,"aMS",@progbits,1
.LC0:
	.string	"Uso: %s <puerto>\n"
.LC1:
	.string	"socket"
.LC2:
	.string	"bind"
	.section	.rodata.str1.8,"aMS",@progbits,1
	.align 8
.LC3:
	.string	"UDP broker escuchando en el puerto %d\n"
	.section	.rodata.str1.1
.LC4:
	.string	"recvfrom"
.LC5:
	.string	"SUB "
.LC6:
	.string	"ERR tema invalido"
	.section	.rodata.str1.8
	.align 8
.LC7:
	.string	"UDP broker: %s:%d suscrito a %s\n"
	.section	.rodata.str1.1
.LC8:
	.string	"PUB "
.LC9:
	.string	"ERR formato PUB"
	.section	.rodata.str1.8
	.align 8
.LC10:
	.string	"UDP broker: tema=%s mensaje=%s\n"
	.section	.rodata.str1.1
.LC11:
	.string	"MSG %s %s"
.LC12:
	.string	"ERR comando desconocido"
.LC13:
	.string	"ERR broker lleno"
	.section	.text.startup,"ax",@progbits
	.p2align 4
	.globl	main
	.type	main, @function
main:
.LFB65:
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
	leaq	-65536(%rsp), %r11
	.cfi_def_cfa 11, 65592
.LPSRL0:
	subq	$4096, %rsp
	orq	$0, (%rsp)
	cmpq	%r11, %rsp
	jne	.LPSRL0
	.cfi_def_cfa_register 7
	subq	$3720, %rsp
	.cfi_def_cfa_offset 69312
	movq	%fs:40, %rax
	movq	%rax, 69240(%rsp)
	xorl	%eax, %eax
	movq	%rsi, %rbx
	cmpl	$2, %edi
	je	.L5
	movq	(%rsi), %rcx
	movq	stderr(%rip), %rdi
	leaq	.LC0(%rip), %rdx
	movl	$1, %esi
	call	__fprintf_chk@PLT
.L6:
	movq	69240(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L63
	addq	$69256, %rsp
	.cfi_remember_state
	.cfi_def_cfa_offset 56
	movl	$1, %eax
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
.L5:
	.cfi_restore_state
	movq	8(%rsi), %rdi
	movl	$10, %edx
	xorl	%esi, %esi
	call	strtol@PLT
	movq	%rax, %r13
	movl	%eax, %r12d
	testl	%eax, %eax
	jle	.L64
	leaq	112(%rsp), %rax
	leaq	67184(%rsp), %rbp
	movq	%rax, 24(%rsp)
	.p2align 4,,10
	.p2align 3
.L8:
	movl	$0, (%rax)
	addq	$1048, %rax
	movl	$0, -1028(%rax)
	cmpq	%rbp, %rax
	jne	.L8
	xorl	%edx, %edx
	movl	$2, %esi
	movl	$2, %edi
	call	socket@PLT
	movl	%eax, %r15d
	testl	%eax, %eax
	js	.L65
	rolw	$8, %r13w
	pxor	%xmm0, %xmm0
	leaq	80(%rsp), %rsi
	movl	%eax, %edi
	movl	$16, %edx
	movaps	%xmm0, 80(%rsp)
	movw	$2, 80(%rsp)
	movw	%r13w, 82(%rsp)
	call	bind@PLT
	testl	%eax, %eax
	js	.L66
	movl	%r12d, %edx
	leaq	.LC3(%rip), %rsi
	movl	$1, %edi
	xorl	%eax, %eax
	call	__printf_chk@PLT
	leaq	76(%rsp), %rax
	leaq	67188(%rsp), %rbx
	movq	%rax, 8(%rsp)
	leaq	96(%rsp), %rax
	movq	%rax, (%rsp)
	movq	24(%rsp), %rax
	addq	$88, %rax
	movq	%rax, 48(%rsp)
	leaq	68208(%rsp), %rax
	movq	%rax, 56(%rsp)
	.p2align 4,,10
	.p2align 3
.L11:
	movq	8(%rsp), %r9
	movq	(%rsp), %r8
	xorl	%ecx, %ecx
	movl	$1023, %edx
	movq	%rbp, %rsi
	movl	%r15d, %edi
	movl	$16, 76(%rsp)
	call	recvfrom@PLT
	testq	%rax, %rax
	jns	.L12
	leaq	.LC4(%rip), %rdi
	call	perror@PLT
	jmp	.L11
.L66:
	leaq	.LC2(%rip), %rdi
	call	perror@PLT
	movl	%r15d, %edi
	call	close@PLT
	jmp	.L6
.L64:
	movq	(%rbx), %rcx
	movq	stderr(%rip), %rdi
	leaq	.LC0(%rip), %rdx
	xorl	%eax, %eax
	movl	$1, %esi
	call	__fprintf_chk@PLT
	jmp	.L6
	.p2align 4,,10
	.p2align 3
.L12:
	movq	%rbp, %rdi
	movb	$0, 67184(%rsp,%rax)
	call	strlen@PLT
	testq	%rax, %rax
	jne	.L14
	jmp	.L17
	.p2align 4,,10
	.p2align 3
.L18:
	movb	$0, 0(%rbp,%rax)
	testq	%rax, %rax
	je	.L17
.L14:
	subq	$1, %rax
	movzbl	0(%rbp,%rax), %edx
	cmpb	$10, %dl
	je	.L18
	cmpb	$13, %dl
	je	.L18
.L17:
	movl	$4, %edx
	leaq	.LC5(%rip), %rsi
	movq	%rbp, %rdi
	call	strncmp@PLT
	testl	%eax, %eax
	jne	.L67
	movzwl	98(%rsp), %r14d
	movl	100(%rsp), %esi
	xorl	%ecx, %ecx
	movq	24(%rsp), %rdx
	jmp	.L21
	.p2align 4,,10
	.p2align 3
.L19:
	addl	$1, %ecx
	addq	$1048, %rdx
	cmpl	$64, %ecx
	je	.L68
.L21:
	movl	(%rdx), %r8d
	testl	%r8d, %r8d
	je	.L19
	cmpw	%r14w, 6(%rdx)
	jne	.L19
	cmpl	%esi, 8(%rdx)
	jne	.L19
	cmpb	$0, 67188(%rsp)
	je	.L40
.L24:
	movslq	%ecx, %rax
	movq	%rax, 32(%rsp)
	imulq	$1048, %rax, %rax
	movl	132(%rsp,%rax), %ecx
	movl	%ecx, 20(%rsp)
	cmpl	$15, %ecx
	jg	.L27
	testl	%ecx, %ecx
	jle	.L69
	movq	24(%rsp), %r12
	leaq	24(%rax), %rcx
	addq	48(%rsp), %rax
	movq	%rcx, 40(%rsp)
	addq	%rcx, %r12
	movl	20(%rsp), %ecx
	leal	-1(%rcx), %r13d
	salq	$6, %r13
	addq	%rax, %r13
	jmp	.L28
	.p2align 4,,10
	.p2align 3
.L70:
	addq	$64, %r12
	cmpq	%r12, %r13
	je	.L29
.L28:
	movq	%rbx, %rsi
	movq	%r12, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.L70
.L27:
	movl	100(%rsp), %edi
	rolw	$8, %r14w
	call	inet_ntoa@PLT
	movzwl	%r14w, %ecx
	movq	%rbx, %r8
	leaq	.LC7(%rip), %rsi
	movq	%rax, %rdx
	movl	$1, %edi
	xorl	%eax, %eax
	call	__printf_chk@PLT
	jmp	.L11
	.p2align 4,,10
	.p2align 3
.L67:
	movl	$4, %edx
	leaq	.LC8(%rip), %rsi
	movq	%rbp, %rdi
	call	strncmp@PLT
	testl	%eax, %eax
	jne	.L30
	movl	$32, %esi
	movq	%rbx, %rdi
	call	strchr@PLT
	testq	%rax, %rax
	je	.L71
	movb	$0, (%rax)
	cmpb	$0, 67188(%rsp)
	je	.L32
	cmpb	$0, 1(%rax)
	jne	.L33
.L32:
	movq	(%rsp), %r8
	movl	$16, %r9d
	xorl	%ecx, %ecx
	movl	%r15d, %edi
	movl	$15, %edx
	leaq	.LC9(%rip), %rsi
	call	sendto@PLT
	jmp	.L11
.L30:
	movq	(%rsp), %rsi
	leaq	.LC12(%rip), %rdx
	movl	%r15d, %edi
	call	send_reply
	jmp	.L11
.L68:
	cmpb	$0, 67188(%rsp)
	je	.L40
	movq	24(%rsp), %rdx
	jmp	.L25
	.p2align 4,,10
	.p2align 3
.L23:
	addl	$1, %eax
	addq	$1048, %rdx
	cmpl	$64, %eax
	je	.L72
.L25:
	movl	(%rdx), %edi
	testl	%edi, %edi
	jne	.L23
	movdqa	96(%rsp), %xmm1
	movl	$1, (%rdx)
	movl	%eax, %ecx
	movl	$0, 20(%rdx)
	movups	%xmm1, 4(%rdx)
	jmp	.L24
.L72:
	movq	(%rsp), %rsi
	leaq	.LC13(%rip), %rdx
	movl	%r15d, %edi
	call	send_reply
	jmp	.L11
.L40:
	movq	(%rsp), %rsi
	leaq	.LC6(%rip), %rdx
	movl	%r15d, %edi
	call	send_reply
	jmp	.L11
.L33:
	leaq	1(%rax), %r12
	movq	%rbx, %rdx
	movl	$1, %edi
	xorl	%eax, %eax
	movq	%r12, %rcx
	leaq	.LC10(%rip), %rsi
	call	__printf_chk@PLT
	movl	$1024, %ecx
	movq	%rbx, %r9
	xorl	%eax, %eax
	pushq	%rdx
	.cfi_def_cfa_offset 69320
	movl	$1024, %esi
	leaq	.LC11(%rip), %r8
	movl	$1, %edx
	pushq	%r12
	.cfi_def_cfa_offset 69328
	movq	72(%rsp), %r14
	movq	%r14, %rdi
	call	__snprintf_chk@PLT
	popq	%rcx
	.cfi_def_cfa_offset 69320
	popq	%rsi
	.cfi_def_cfa_offset 69312
	movl	%r15d, 20(%rsp)
	movq	24(%rsp), %r12
	.p2align 4,,10
	.p2align 3
.L37:
	movl	(%r12), %eax
	testl	%eax, %eax
	je	.L34
	movl	20(%r12), %eax
	testl	%eax, %eax
	jle	.L34
	subl	$1, %eax
	leaq	24(%r12), %r15
	salq	$6, %rax
	leaq	88(%r12,%rax), %r13
	jmp	.L36
	.p2align 4,,10
	.p2align 3
.L73:
	addq	$64, %r15
	cmpq	%r13, %r15
	je	.L34
.L36:
	movq	%rbx, %rsi
	movq	%r15, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.L73
	movq	%r14, %rdi
	call	strlen@PLT
	movl	20(%rsp), %edi
	leaq	4(%r12), %r8
	xorl	%ecx, %ecx
	movq	%rax, %rdx
	movl	$16, %r9d
	movq	%r14, %rsi
	call	sendto@PLT
.L34:
	addq	$1048, %r12
	cmpq	%rbp, %r12
	jne	.L37
	movl	20(%rsp), %r15d
	jmp	.L11
.L69:
	addq	$24, %rax
	movq	%rax, 40(%rsp)
.L29:
	movslq	20(%rsp), %rdi
	movl	$63, %edx
	movq	%rbx, %rsi
	salq	$6, %rdi
	addq	40(%rsp), %rdi
	addq	24(%rsp), %rdi
	call	strncpy@PLT
	imulq	$1048, 32(%rsp), %r12
	movslq	132(%rsp,%r12), %rax
	movq	%rax, %rdx
	salq	$6, %rax
	addq	%r12, %rax
	addl	$1, %edx
	movb	$0, 199(%rsp,%rax)
	movl	%edx, 132(%rsp,%r12)
	jmp	.L27
.L71:
	movq	(%rsp), %rsi
	leaq	.LC9(%rip), %rdx
	movl	%r15d, %edi
	call	send_reply
	jmp	.L11
.L65:
	leaq	.LC1(%rip), %rdi
	call	perror@PLT
	jmp	.L6
.L63:
	call	__stack_chk_fail@PLT
	.cfi_endproc
.LFE65:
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
