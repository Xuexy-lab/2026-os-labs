
obj/__user_schedbench.out:     file format elf64-littleriscv


Disassembly of section .text:

0000000000800020 <_start>:
    # move down the esp register
    # since it may cause page fault in backtrace
    # subl $0x20, %esp

    # call user-program function
    call umain
  800020:	14c000ef          	jal	ra,80016c <umain>
1:  j 1b
  800024:	a001                	j	800024 <_start+0x4>

0000000000800026 <__panic>:
#include <stdio.h>
#include <ulib.h>
#include <error.h>

void
__panic(const char *file, int line, const char *fmt, ...) {
  800026:	715d                	addi	sp,sp,-80
  800028:	8e2e                	mv	t3,a1
  80002a:	e822                	sd	s0,16(sp)
    // print the 'message'
    va_list ap;
    va_start(ap, fmt);
    cprintf("user panic at %s:%d:\n    ", file, line);
  80002c:	85aa                	mv	a1,a0
__panic(const char *file, int line, const char *fmt, ...) {
  80002e:	8432                	mv	s0,a2
  800030:	fc3e                	sd	a5,56(sp)
    cprintf("user panic at %s:%d:\n    ", file, line);
  800032:	8672                	mv	a2,t3
    va_start(ap, fmt);
  800034:	103c                	addi	a5,sp,40
    cprintf("user panic at %s:%d:\n    ", file, line);
  800036:	00000517          	auipc	a0,0x0
  80003a:	76250513          	addi	a0,a0,1890 # 800798 <main+0x216>
__panic(const char *file, int line, const char *fmt, ...) {
  80003e:	ec06                	sd	ra,24(sp)
  800040:	f436                	sd	a3,40(sp)
  800042:	f83a                	sd	a4,48(sp)
  800044:	e0c2                	sd	a6,64(sp)
  800046:	e4c6                	sd	a7,72(sp)
    va_start(ap, fmt);
  800048:	e43e                	sd	a5,8(sp)
    cprintf("user panic at %s:%d:\n    ", file, line);
  80004a:	058000ef          	jal	ra,8000a2 <cprintf>
    vcprintf(fmt, ap);
  80004e:	65a2                	ld	a1,8(sp)
  800050:	8522                	mv	a0,s0
  800052:	030000ef          	jal	ra,800082 <vcprintf>
    cprintf("\n");
  800056:	00001517          	auipc	a0,0x1
  80005a:	bea50513          	addi	a0,a0,-1046 # 800c40 <error_string+0x220>
  80005e:	044000ef          	jal	ra,8000a2 <cprintf>
    va_end(ap);
    exit(-E_PANIC);
  800062:	5559                	li	a0,-10
  800064:	0e4000ef          	jal	ra,800148 <exit>

0000000000800068 <cputch>:
/* *
 * cputch - writes a single character @c to stdout, and it will
 * increace the value of counter pointed by @cnt.
 * */
static void
cputch(int c, int *cnt) {
  800068:	1141                	addi	sp,sp,-16
  80006a:	e022                	sd	s0,0(sp)
  80006c:	e406                	sd	ra,8(sp)
  80006e:	842e                	mv	s0,a1
    sys_putc(c);
  800070:	0b2000ef          	jal	ra,800122 <sys_putc>
    (*cnt) ++;
  800074:	401c                	lw	a5,0(s0)
}
  800076:	60a2                	ld	ra,8(sp)
    (*cnt) ++;
  800078:	2785                	addiw	a5,a5,1
  80007a:	c01c                	sw	a5,0(s0)
}
  80007c:	6402                	ld	s0,0(sp)
  80007e:	0141                	addi	sp,sp,16
  800080:	8082                	ret

0000000000800082 <vcprintf>:
 *
 * Call this function if you are already dealing with a va_list.
 * Or you probably want cprintf() instead.
 * */
int
vcprintf(const char *fmt, va_list ap) {
  800082:	1101                	addi	sp,sp,-32
  800084:	862a                	mv	a2,a0
  800086:	86ae                	mv	a3,a1
    int cnt = 0;
    vprintfmt((void*)cputch, &cnt, fmt, ap);
  800088:	00000517          	auipc	a0,0x0
  80008c:	fe050513          	addi	a0,a0,-32 # 800068 <cputch>
  800090:	006c                	addi	a1,sp,12
vcprintf(const char *fmt, va_list ap) {
  800092:	ec06                	sd	ra,24(sp)
    int cnt = 0;
  800094:	c602                	sw	zero,12(sp)
    vprintfmt((void*)cputch, &cnt, fmt, ap);
  800096:	14e000ef          	jal	ra,8001e4 <vprintfmt>
    return cnt;
}
  80009a:	60e2                	ld	ra,24(sp)
  80009c:	4532                	lw	a0,12(sp)
  80009e:	6105                	addi	sp,sp,32
  8000a0:	8082                	ret

00000000008000a2 <cprintf>:
 *
 * The return value is the number of characters which would be
 * written to stdout.
 * */
int
cprintf(const char *fmt, ...) {
  8000a2:	711d                	addi	sp,sp,-96
    va_list ap;

    va_start(ap, fmt);
  8000a4:	02810313          	addi	t1,sp,40
cprintf(const char *fmt, ...) {
  8000a8:	8e2a                	mv	t3,a0
  8000aa:	f42e                	sd	a1,40(sp)
  8000ac:	f832                	sd	a2,48(sp)
  8000ae:	fc36                	sd	a3,56(sp)
    vprintfmt((void*)cputch, &cnt, fmt, ap);
  8000b0:	00000517          	auipc	a0,0x0
  8000b4:	fb850513          	addi	a0,a0,-72 # 800068 <cputch>
  8000b8:	004c                	addi	a1,sp,4
  8000ba:	869a                	mv	a3,t1
  8000bc:	8672                	mv	a2,t3
cprintf(const char *fmt, ...) {
  8000be:	ec06                	sd	ra,24(sp)
  8000c0:	e0ba                	sd	a4,64(sp)
  8000c2:	e4be                	sd	a5,72(sp)
  8000c4:	e8c2                	sd	a6,80(sp)
  8000c6:	ecc6                	sd	a7,88(sp)
    va_start(ap, fmt);
  8000c8:	e41a                	sd	t1,8(sp)
    int cnt = 0;
  8000ca:	c202                	sw	zero,4(sp)
    vprintfmt((void*)cputch, &cnt, fmt, ap);
  8000cc:	118000ef          	jal	ra,8001e4 <vprintfmt>
    int cnt = vcprintf(fmt, ap);
    va_end(ap);

    return cnt;
}
  8000d0:	60e2                	ld	ra,24(sp)
  8000d2:	4512                	lw	a0,4(sp)
  8000d4:	6125                	addi	sp,sp,96
  8000d6:	8082                	ret

00000000008000d8 <syscall>:
#include <syscall.h>

#define MAX_ARGS            5

static inline int
syscall(int64_t num, ...) {
  8000d8:	7175                	addi	sp,sp,-144
  8000da:	f8ba                	sd	a4,112(sp)
    va_list ap;
    va_start(ap, num);
    uint64_t a[MAX_ARGS];
    int i, ret;
    for (i = 0; i < MAX_ARGS; i ++) {
        a[i] = va_arg(ap, uint64_t);
  8000dc:	e0ba                	sd	a4,64(sp)
  8000de:	0118                	addi	a4,sp,128
syscall(int64_t num, ...) {
  8000e0:	e42a                	sd	a0,8(sp)
  8000e2:	ecae                	sd	a1,88(sp)
  8000e4:	f0b2                	sd	a2,96(sp)
  8000e6:	f4b6                	sd	a3,104(sp)
  8000e8:	fcbe                	sd	a5,120(sp)
  8000ea:	e142                	sd	a6,128(sp)
  8000ec:	e546                	sd	a7,136(sp)
        a[i] = va_arg(ap, uint64_t);
  8000ee:	f42e                	sd	a1,40(sp)
  8000f0:	f832                	sd	a2,48(sp)
  8000f2:	fc36                	sd	a3,56(sp)
  8000f4:	f03a                	sd	a4,32(sp)
  8000f6:	e4be                	sd	a5,72(sp)
    }
    va_end(ap);
    asm volatile (
  8000f8:	4522                	lw	a0,8(sp)
  8000fa:	55a2                	lw	a1,40(sp)
  8000fc:	5642                	lw	a2,48(sp)
  8000fe:	56e2                	lw	a3,56(sp)
  800100:	4706                	lw	a4,64(sp)
  800102:	47a6                	lw	a5,72(sp)
  800104:	00000073          	ecall
  800108:	ce2a                	sw	a0,28(sp)
          "m" (a[3]),
          "m" (a[4])
        : "memory"
      );
    return ret;
}
  80010a:	4572                	lw	a0,28(sp)
  80010c:	6149                	addi	sp,sp,144
  80010e:	8082                	ret

0000000000800110 <sys_exit>:

int
sys_exit(int64_t error_code) {
  800110:	85aa                	mv	a1,a0
    return syscall(SYS_exit, error_code);
  800112:	4505                	li	a0,1
  800114:	b7d1                	j	8000d8 <syscall>

0000000000800116 <sys_fork>:
}

int
sys_fork(void) {
    return syscall(SYS_fork);
  800116:	4509                	li	a0,2
  800118:	b7c1                	j	8000d8 <syscall>

000000000080011a <sys_wait>:
}

int
sys_wait(int64_t pid, int *store) {
  80011a:	862e                	mv	a2,a1
    return syscall(SYS_wait, pid, store);
  80011c:	85aa                	mv	a1,a0
  80011e:	450d                	li	a0,3
  800120:	bf65                	j	8000d8 <syscall>

0000000000800122 <sys_putc>:
sys_getpid(void) {
    return syscall(SYS_getpid);
}

int
sys_putc(int64_t c) {
  800122:	85aa                	mv	a1,a0
    return syscall(SYS_putc, c);
  800124:	4579                	li	a0,30
  800126:	bf4d                	j	8000d8 <syscall>

0000000000800128 <sys_gettime>:
    return syscall(SYS_pgdir);
}

int
sys_gettime(void) {
    return syscall(SYS_gettime);
  800128:	4545                	li	a0,17
  80012a:	b77d                	j	8000d8 <syscall>

000000000080012c <sys_lab6_set_priority>:
}

void
sys_lab6_set_priority(uint64_t priority)
{
  80012c:	85aa                	mv	a1,a0
    syscall(SYS_lab6_set_priority, priority);
  80012e:	0ff00513          	li	a0,255
  800132:	b75d                	j	8000d8 <syscall>

0000000000800134 <sys_lab6_set_estimated_burst>:
}

void
sys_lab6_set_estimated_burst(uint32_t burst)
{
    syscall(SYS_lab6_set_estimated_burst, (uint64_t)burst,
  800134:	02051593          	slli	a1,a0,0x20
  800138:	4781                	li	a5,0
  80013a:	4701                	li	a4,0
  80013c:	4681                	li	a3,0
  80013e:	4601                	li	a2,0
  800140:	9181                	srli	a1,a1,0x20
  800142:	0fe00513          	li	a0,254
  800146:	bf49                	j	8000d8 <syscall>

0000000000800148 <exit>:
#include <syscall.h>
#include <stdio.h>
#include <ulib.h>

void
exit(int error_code) {
  800148:	1141                	addi	sp,sp,-16
  80014a:	e406                	sd	ra,8(sp)
    sys_exit(error_code);
  80014c:	fc5ff0ef          	jal	ra,800110 <sys_exit>
    cprintf("BUG: exit failed.\n");
  800150:	00000517          	auipc	a0,0x0
  800154:	66850513          	addi	a0,a0,1640 # 8007b8 <main+0x236>
  800158:	f4bff0ef          	jal	ra,8000a2 <cprintf>
    while (1);
  80015c:	a001                	j	80015c <exit+0x14>

000000000080015e <fork>:
}

int
fork(void) {
    return sys_fork();
  80015e:	bf65                	j	800116 <sys_fork>

0000000000800160 <waitpid>:
    return sys_wait(0, NULL);
}

int
waitpid(int pid, int *store) {
    return sys_wait(pid, store);
  800160:	bf6d                	j	80011a <sys_wait>

0000000000800162 <gettime_msec>:
    sys_pgdir();
}

unsigned int
gettime_msec(void) {
    return (unsigned int)sys_gettime();
  800162:	b7d9                	j	800128 <sys_gettime>

0000000000800164 <lab6_setpriority>:
}

void
lab6_setpriority(uint32_t priority)
{
    sys_lab6_set_priority(priority);
  800164:	1502                	slli	a0,a0,0x20
  800166:	9101                	srli	a0,a0,0x20
  800168:	b7d1                	j	80012c <sys_lab6_set_priority>

000000000080016a <lab6_set_estimated_burst>:
}

void
lab6_set_estimated_burst(uint32_t burst)
{
    sys_lab6_set_estimated_burst(burst);
  80016a:	b7e9                	j	800134 <sys_lab6_set_estimated_burst>

000000000080016c <umain>:
#include <ulib.h>

int main(void);

void
umain(void) {
  80016c:	1141                	addi	sp,sp,-16
  80016e:	e406                	sd	ra,8(sp)
    int ret = main();
  800170:	412000ef          	jal	ra,800582 <main>
    exit(ret);
  800174:	fd5ff0ef          	jal	ra,800148 <exit>

0000000000800178 <printnum>:
 * */
static void
printnum(void (*putch)(int, void*), void *putdat,
        unsigned long long num, unsigned base, int width, int padc) {
    unsigned long long result = num;
    unsigned mod = do_div(result, base);
  800178:	02069813          	slli	a6,a3,0x20
        unsigned long long num, unsigned base, int width, int padc) {
  80017c:	7179                	addi	sp,sp,-48
    unsigned mod = do_div(result, base);
  80017e:	02085813          	srli	a6,a6,0x20
        unsigned long long num, unsigned base, int width, int padc) {
  800182:	e052                	sd	s4,0(sp)
    unsigned mod = do_div(result, base);
  800184:	03067a33          	remu	s4,a2,a6
        unsigned long long num, unsigned base, int width, int padc) {
  800188:	f022                	sd	s0,32(sp)
  80018a:	ec26                	sd	s1,24(sp)
  80018c:	e84a                	sd	s2,16(sp)
  80018e:	f406                	sd	ra,40(sp)
  800190:	e44e                	sd	s3,8(sp)
  800192:	84aa                	mv	s1,a0
  800194:	892e                	mv	s2,a1
    // first recursively print all preceding (more significant) digits
    if (num >= base) {
        printnum(putch, putdat, result, base, width - 1, padc);
    } else {
        // print any needed pad characters before first digit
        while (-- width > 0)
  800196:	fff7041b          	addiw	s0,a4,-1
    unsigned mod = do_div(result, base);
  80019a:	2a01                	sext.w	s4,s4
    if (num >= base) {
  80019c:	03067e63          	bgeu	a2,a6,8001d8 <printnum+0x60>
  8001a0:	89be                	mv	s3,a5
        while (-- width > 0)
  8001a2:	00805763          	blez	s0,8001b0 <printnum+0x38>
  8001a6:	347d                	addiw	s0,s0,-1
            putch(padc, putdat);
  8001a8:	85ca                	mv	a1,s2
  8001aa:	854e                	mv	a0,s3
  8001ac:	9482                	jalr	s1
        while (-- width > 0)
  8001ae:	fc65                	bnez	s0,8001a6 <printnum+0x2e>
    }
    // then print this (the least significant) digit
    putch("0123456789abcdef"[mod], putdat);
  8001b0:	1a02                	slli	s4,s4,0x20
  8001b2:	00000797          	auipc	a5,0x0
  8001b6:	61e78793          	addi	a5,a5,1566 # 8007d0 <main+0x24e>
  8001ba:	020a5a13          	srli	s4,s4,0x20
  8001be:	9a3e                	add	s4,s4,a5
    // Crashes if num >= base. No idea what going on here
    // Here is a quick fix
    // update: Stack grows downward and destory the SBI
    // sbi_console_putchar("0123456789abcdef"[mod]);
    // (*(int *)putdat)++;
}
  8001c0:	7402                	ld	s0,32(sp)
    putch("0123456789abcdef"[mod], putdat);
  8001c2:	000a4503          	lbu	a0,0(s4)
}
  8001c6:	70a2                	ld	ra,40(sp)
  8001c8:	69a2                	ld	s3,8(sp)
  8001ca:	6a02                	ld	s4,0(sp)
    putch("0123456789abcdef"[mod], putdat);
  8001cc:	85ca                	mv	a1,s2
  8001ce:	87a6                	mv	a5,s1
}
  8001d0:	6942                	ld	s2,16(sp)
  8001d2:	64e2                	ld	s1,24(sp)
  8001d4:	6145                	addi	sp,sp,48
    putch("0123456789abcdef"[mod], putdat);
  8001d6:	8782                	jr	a5
        printnum(putch, putdat, result, base, width - 1, padc);
  8001d8:	03065633          	divu	a2,a2,a6
  8001dc:	8722                	mv	a4,s0
  8001de:	f9bff0ef          	jal	ra,800178 <printnum>
  8001e2:	b7f9                	j	8001b0 <printnum+0x38>

00000000008001e4 <vprintfmt>:
 *
 * Call this function if you are already dealing with a va_list.
 * Or you probably want printfmt() instead.
 * */
void
vprintfmt(void (*putch)(int, void*), void *putdat, const char *fmt, va_list ap) {
  8001e4:	7119                	addi	sp,sp,-128
  8001e6:	f4a6                	sd	s1,104(sp)
  8001e8:	f0ca                	sd	s2,96(sp)
  8001ea:	ecce                	sd	s3,88(sp)
  8001ec:	e8d2                	sd	s4,80(sp)
  8001ee:	e4d6                	sd	s5,72(sp)
  8001f0:	e0da                	sd	s6,64(sp)
  8001f2:	fc5e                	sd	s7,56(sp)
  8001f4:	f06a                	sd	s10,32(sp)
  8001f6:	fc86                	sd	ra,120(sp)
  8001f8:	f8a2                	sd	s0,112(sp)
  8001fa:	f862                	sd	s8,48(sp)
  8001fc:	f466                	sd	s9,40(sp)
  8001fe:	ec6e                	sd	s11,24(sp)
  800200:	892a                	mv	s2,a0
  800202:	84ae                	mv	s1,a1
  800204:	8d32                	mv	s10,a2
  800206:	8a36                	mv	s4,a3
    register int ch, err;
    unsigned long long num;
    int base, width, precision, lflag, altflag;

    while (1) {
        while ((ch = *(unsigned char *)fmt ++) != '%') {
  800208:	02500993          	li	s3,37
            putch(ch, putdat);
        }

        // Process a %-escape sequence
        char padc = ' ';
        width = precision = -1;
  80020c:	5b7d                	li	s6,-1
  80020e:	00000a97          	auipc	s5,0x0
  800212:	5f6a8a93          	addi	s5,s5,1526 # 800804 <main+0x282>
        case 'e':
            err = va_arg(ap, int);
            if (err < 0) {
                err = -err;
            }
            if (err > MAXERROR || (p = error_string[err]) == NULL) {
  800216:	00001b97          	auipc	s7,0x1
  80021a:	80ab8b93          	addi	s7,s7,-2038 # 800a20 <error_string>
        while ((ch = *(unsigned char *)fmt ++) != '%') {
  80021e:	000d4503          	lbu	a0,0(s10)
  800222:	001d0413          	addi	s0,s10,1
  800226:	01350a63          	beq	a0,s3,80023a <vprintfmt+0x56>
            if (ch == '\0') {
  80022a:	c121                	beqz	a0,80026a <vprintfmt+0x86>
            putch(ch, putdat);
  80022c:	85a6                	mv	a1,s1
        while ((ch = *(unsigned char *)fmt ++) != '%') {
  80022e:	0405                	addi	s0,s0,1
            putch(ch, putdat);
  800230:	9902                	jalr	s2
        while ((ch = *(unsigned char *)fmt ++) != '%') {
  800232:	fff44503          	lbu	a0,-1(s0)
  800236:	ff351ae3          	bne	a0,s3,80022a <vprintfmt+0x46>
        switch (ch = *(unsigned char *)fmt ++) {
  80023a:	00044603          	lbu	a2,0(s0)
        char padc = ' ';
  80023e:	02000793          	li	a5,32
        lflag = altflag = 0;
  800242:	4c81                	li	s9,0
  800244:	4881                	li	a7,0
        width = precision = -1;
  800246:	5c7d                	li	s8,-1
  800248:	5dfd                	li	s11,-1
  80024a:	05500513          	li	a0,85
                if (ch < '0' || ch > '9') {
  80024e:	4825                	li	a6,9
        switch (ch = *(unsigned char *)fmt ++) {
  800250:	fdd6059b          	addiw	a1,a2,-35
  800254:	0ff5f593          	zext.b	a1,a1
  800258:	00140d13          	addi	s10,s0,1
  80025c:	04b56263          	bltu	a0,a1,8002a0 <vprintfmt+0xbc>
  800260:	058a                	slli	a1,a1,0x2
  800262:	95d6                	add	a1,a1,s5
  800264:	4194                	lw	a3,0(a1)
  800266:	96d6                	add	a3,a3,s5
  800268:	8682                	jr	a3
            for (fmt --; fmt[-1] != '%'; fmt --)
                /* do nothing */;
            break;
        }
    }
}
  80026a:	70e6                	ld	ra,120(sp)
  80026c:	7446                	ld	s0,112(sp)
  80026e:	74a6                	ld	s1,104(sp)
  800270:	7906                	ld	s2,96(sp)
  800272:	69e6                	ld	s3,88(sp)
  800274:	6a46                	ld	s4,80(sp)
  800276:	6aa6                	ld	s5,72(sp)
  800278:	6b06                	ld	s6,64(sp)
  80027a:	7be2                	ld	s7,56(sp)
  80027c:	7c42                	ld	s8,48(sp)
  80027e:	7ca2                	ld	s9,40(sp)
  800280:	7d02                	ld	s10,32(sp)
  800282:	6de2                	ld	s11,24(sp)
  800284:	6109                	addi	sp,sp,128
  800286:	8082                	ret
            padc = '0';
  800288:	87b2                	mv	a5,a2
            goto reswitch;
  80028a:	00144603          	lbu	a2,1(s0)
        switch (ch = *(unsigned char *)fmt ++) {
  80028e:	846a                	mv	s0,s10
  800290:	00140d13          	addi	s10,s0,1
  800294:	fdd6059b          	addiw	a1,a2,-35
  800298:	0ff5f593          	zext.b	a1,a1
  80029c:	fcb572e3          	bgeu	a0,a1,800260 <vprintfmt+0x7c>
            putch('%', putdat);
  8002a0:	85a6                	mv	a1,s1
  8002a2:	02500513          	li	a0,37
  8002a6:	9902                	jalr	s2
            for (fmt --; fmt[-1] != '%'; fmt --)
  8002a8:	fff44783          	lbu	a5,-1(s0)
  8002ac:	8d22                	mv	s10,s0
  8002ae:	f73788e3          	beq	a5,s3,80021e <vprintfmt+0x3a>
  8002b2:	ffed4783          	lbu	a5,-2(s10)
  8002b6:	1d7d                	addi	s10,s10,-1
  8002b8:	ff379de3          	bne	a5,s3,8002b2 <vprintfmt+0xce>
  8002bc:	b78d                	j	80021e <vprintfmt+0x3a>
                precision = precision * 10 + ch - '0';
  8002be:	fd060c1b          	addiw	s8,a2,-48
                ch = *fmt;
  8002c2:	00144603          	lbu	a2,1(s0)
        switch (ch = *(unsigned char *)fmt ++) {
  8002c6:	846a                	mv	s0,s10
                if (ch < '0' || ch > '9') {
  8002c8:	fd06069b          	addiw	a3,a2,-48
                ch = *fmt;
  8002cc:	0006059b          	sext.w	a1,a2
                if (ch < '0' || ch > '9') {
  8002d0:	02d86463          	bltu	a6,a3,8002f8 <vprintfmt+0x114>
                ch = *fmt;
  8002d4:	00144603          	lbu	a2,1(s0)
                precision = precision * 10 + ch - '0';
  8002d8:	002c169b          	slliw	a3,s8,0x2
  8002dc:	0186873b          	addw	a4,a3,s8
  8002e0:	0017171b          	slliw	a4,a4,0x1
  8002e4:	9f2d                	addw	a4,a4,a1
                if (ch < '0' || ch > '9') {
  8002e6:	fd06069b          	addiw	a3,a2,-48
            for (precision = 0; ; ++ fmt) {
  8002ea:	0405                	addi	s0,s0,1
                precision = precision * 10 + ch - '0';
  8002ec:	fd070c1b          	addiw	s8,a4,-48
                ch = *fmt;
  8002f0:	0006059b          	sext.w	a1,a2
                if (ch < '0' || ch > '9') {
  8002f4:	fed870e3          	bgeu	a6,a3,8002d4 <vprintfmt+0xf0>
            if (width < 0)
  8002f8:	f40ddce3          	bgez	s11,800250 <vprintfmt+0x6c>
                width = precision, precision = -1;
  8002fc:	8de2                	mv	s11,s8
  8002fe:	5c7d                	li	s8,-1
  800300:	bf81                	j	800250 <vprintfmt+0x6c>
            if (width < 0)
  800302:	fffdc693          	not	a3,s11
  800306:	96fd                	srai	a3,a3,0x3f
  800308:	00ddfdb3          	and	s11,s11,a3
        switch (ch = *(unsigned char *)fmt ++) {
  80030c:	00144603          	lbu	a2,1(s0)
  800310:	2d81                	sext.w	s11,s11
  800312:	846a                	mv	s0,s10
            goto reswitch;
  800314:	bf35                	j	800250 <vprintfmt+0x6c>
            precision = va_arg(ap, int);
  800316:	000a2c03          	lw	s8,0(s4)
        switch (ch = *(unsigned char *)fmt ++) {
  80031a:	00144603          	lbu	a2,1(s0)
            precision = va_arg(ap, int);
  80031e:	0a21                	addi	s4,s4,8
        switch (ch = *(unsigned char *)fmt ++) {
  800320:	846a                	mv	s0,s10
            goto process_precision;
  800322:	bfd9                	j	8002f8 <vprintfmt+0x114>
    if (lflag >= 2) {
  800324:	4705                	li	a4,1
            precision = va_arg(ap, int);
  800326:	008a0593          	addi	a1,s4,8
    if (lflag >= 2) {
  80032a:	01174463          	blt	a4,a7,800332 <vprintfmt+0x14e>
    else if (lflag) {
  80032e:	1a088e63          	beqz	a7,8004ea <vprintfmt+0x306>
        return va_arg(*ap, unsigned long);
  800332:	000a3603          	ld	a2,0(s4)
  800336:	46c1                	li	a3,16
  800338:	8a2e                	mv	s4,a1
            printnum(putch, putdat, num, base, width, padc);
  80033a:	2781                	sext.w	a5,a5
  80033c:	876e                	mv	a4,s11
  80033e:	85a6                	mv	a1,s1
  800340:	854a                	mv	a0,s2
  800342:	e37ff0ef          	jal	ra,800178 <printnum>
            break;
  800346:	bde1                	j	80021e <vprintfmt+0x3a>
            putch(va_arg(ap, int), putdat);
  800348:	000a2503          	lw	a0,0(s4)
  80034c:	85a6                	mv	a1,s1
  80034e:	0a21                	addi	s4,s4,8
  800350:	9902                	jalr	s2
            break;
  800352:	b5f1                	j	80021e <vprintfmt+0x3a>
    if (lflag >= 2) {
  800354:	4705                	li	a4,1
            precision = va_arg(ap, int);
  800356:	008a0593          	addi	a1,s4,8
    if (lflag >= 2) {
  80035a:	01174463          	blt	a4,a7,800362 <vprintfmt+0x17e>
    else if (lflag) {
  80035e:	18088163          	beqz	a7,8004e0 <vprintfmt+0x2fc>
        return va_arg(*ap, unsigned long);
  800362:	000a3603          	ld	a2,0(s4)
  800366:	46a9                	li	a3,10
  800368:	8a2e                	mv	s4,a1
  80036a:	bfc1                	j	80033a <vprintfmt+0x156>
        switch (ch = *(unsigned char *)fmt ++) {
  80036c:	00144603          	lbu	a2,1(s0)
            altflag = 1;
  800370:	4c85                	li	s9,1
        switch (ch = *(unsigned char *)fmt ++) {
  800372:	846a                	mv	s0,s10
            goto reswitch;
  800374:	bdf1                	j	800250 <vprintfmt+0x6c>
            putch(ch, putdat);
  800376:	85a6                	mv	a1,s1
  800378:	02500513          	li	a0,37
  80037c:	9902                	jalr	s2
            break;
  80037e:	b545                	j	80021e <vprintfmt+0x3a>
        switch (ch = *(unsigned char *)fmt ++) {
  800380:	00144603          	lbu	a2,1(s0)
            lflag ++;
  800384:	2885                	addiw	a7,a7,1
        switch (ch = *(unsigned char *)fmt ++) {
  800386:	846a                	mv	s0,s10
            goto reswitch;
  800388:	b5e1                	j	800250 <vprintfmt+0x6c>
    if (lflag >= 2) {
  80038a:	4705                	li	a4,1
            precision = va_arg(ap, int);
  80038c:	008a0593          	addi	a1,s4,8
    if (lflag >= 2) {
  800390:	01174463          	blt	a4,a7,800398 <vprintfmt+0x1b4>
    else if (lflag) {
  800394:	14088163          	beqz	a7,8004d6 <vprintfmt+0x2f2>
        return va_arg(*ap, unsigned long);
  800398:	000a3603          	ld	a2,0(s4)
  80039c:	46a1                	li	a3,8
  80039e:	8a2e                	mv	s4,a1
  8003a0:	bf69                	j	80033a <vprintfmt+0x156>
            putch('0', putdat);
  8003a2:	03000513          	li	a0,48
  8003a6:	85a6                	mv	a1,s1
  8003a8:	e03e                	sd	a5,0(sp)
  8003aa:	9902                	jalr	s2
            putch('x', putdat);
  8003ac:	85a6                	mv	a1,s1
  8003ae:	07800513          	li	a0,120
  8003b2:	9902                	jalr	s2
            num = (unsigned long long)(uintptr_t)va_arg(ap, void *);
  8003b4:	0a21                	addi	s4,s4,8
            goto number;
  8003b6:	6782                	ld	a5,0(sp)
  8003b8:	46c1                	li	a3,16
            num = (unsigned long long)(uintptr_t)va_arg(ap, void *);
  8003ba:	ff8a3603          	ld	a2,-8(s4)
            goto number;
  8003be:	bfb5                	j	80033a <vprintfmt+0x156>
            if ((p = va_arg(ap, char *)) == NULL) {
  8003c0:	000a3403          	ld	s0,0(s4)
  8003c4:	008a0713          	addi	a4,s4,8
  8003c8:	e03a                	sd	a4,0(sp)
  8003ca:	14040263          	beqz	s0,80050e <vprintfmt+0x32a>
            if (width > 0 && padc != '-') {
  8003ce:	0fb05763          	blez	s11,8004bc <vprintfmt+0x2d8>
  8003d2:	02d00693          	li	a3,45
  8003d6:	0cd79163          	bne	a5,a3,800498 <vprintfmt+0x2b4>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  8003da:	00044783          	lbu	a5,0(s0)
  8003de:	0007851b          	sext.w	a0,a5
  8003e2:	cf85                	beqz	a5,80041a <vprintfmt+0x236>
  8003e4:	00140a13          	addi	s4,s0,1
                if (altflag && (ch < ' ' || ch > '~')) {
  8003e8:	05e00413          	li	s0,94
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  8003ec:	000c4563          	bltz	s8,8003f6 <vprintfmt+0x212>
  8003f0:	3c7d                	addiw	s8,s8,-1
  8003f2:	036c0263          	beq	s8,s6,800416 <vprintfmt+0x232>
                    putch('?', putdat);
  8003f6:	85a6                	mv	a1,s1
                if (altflag && (ch < ' ' || ch > '~')) {
  8003f8:	0e0c8e63          	beqz	s9,8004f4 <vprintfmt+0x310>
  8003fc:	3781                	addiw	a5,a5,-32
  8003fe:	0ef47b63          	bgeu	s0,a5,8004f4 <vprintfmt+0x310>
                    putch('?', putdat);
  800402:	03f00513          	li	a0,63
  800406:	9902                	jalr	s2
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  800408:	000a4783          	lbu	a5,0(s4)
  80040c:	3dfd                	addiw	s11,s11,-1
  80040e:	0a05                	addi	s4,s4,1
  800410:	0007851b          	sext.w	a0,a5
  800414:	ffe1                	bnez	a5,8003ec <vprintfmt+0x208>
            for (; width > 0; width --) {
  800416:	01b05963          	blez	s11,800428 <vprintfmt+0x244>
  80041a:	3dfd                	addiw	s11,s11,-1
                putch(' ', putdat);
  80041c:	85a6                	mv	a1,s1
  80041e:	02000513          	li	a0,32
  800422:	9902                	jalr	s2
            for (; width > 0; width --) {
  800424:	fe0d9be3          	bnez	s11,80041a <vprintfmt+0x236>
            if ((p = va_arg(ap, char *)) == NULL) {
  800428:	6a02                	ld	s4,0(sp)
  80042a:	bbd5                	j	80021e <vprintfmt+0x3a>
    if (lflag >= 2) {
  80042c:	4705                	li	a4,1
            precision = va_arg(ap, int);
  80042e:	008a0c93          	addi	s9,s4,8
    if (lflag >= 2) {
  800432:	01174463          	blt	a4,a7,80043a <vprintfmt+0x256>
    else if (lflag) {
  800436:	08088d63          	beqz	a7,8004d0 <vprintfmt+0x2ec>
        return va_arg(*ap, long);
  80043a:	000a3403          	ld	s0,0(s4)
            if ((long long)num < 0) {
  80043e:	0a044d63          	bltz	s0,8004f8 <vprintfmt+0x314>
            num = getint(&ap, lflag);
  800442:	8622                	mv	a2,s0
  800444:	8a66                	mv	s4,s9
  800446:	46a9                	li	a3,10
  800448:	bdcd                	j	80033a <vprintfmt+0x156>
            err = va_arg(ap, int);
  80044a:	000a2783          	lw	a5,0(s4)
            if (err > MAXERROR || (p = error_string[err]) == NULL) {
  80044e:	4761                	li	a4,24
            err = va_arg(ap, int);
  800450:	0a21                	addi	s4,s4,8
            if (err < 0) {
  800452:	41f7d69b          	sraiw	a3,a5,0x1f
  800456:	8fb5                	xor	a5,a5,a3
  800458:	40d786bb          	subw	a3,a5,a3
            if (err > MAXERROR || (p = error_string[err]) == NULL) {
  80045c:	02d74163          	blt	a4,a3,80047e <vprintfmt+0x29a>
  800460:	00369793          	slli	a5,a3,0x3
  800464:	97de                	add	a5,a5,s7
  800466:	639c                	ld	a5,0(a5)
  800468:	cb99                	beqz	a5,80047e <vprintfmt+0x29a>
                printfmt(putch, putdat, "%s", p);
  80046a:	86be                	mv	a3,a5
  80046c:	00000617          	auipc	a2,0x0
  800470:	39460613          	addi	a2,a2,916 # 800800 <main+0x27e>
  800474:	85a6                	mv	a1,s1
  800476:	854a                	mv	a0,s2
  800478:	0ce000ef          	jal	ra,800546 <printfmt>
  80047c:	b34d                	j	80021e <vprintfmt+0x3a>
                printfmt(putch, putdat, "error %d", err);
  80047e:	00000617          	auipc	a2,0x0
  800482:	37260613          	addi	a2,a2,882 # 8007f0 <main+0x26e>
  800486:	85a6                	mv	a1,s1
  800488:	854a                	mv	a0,s2
  80048a:	0bc000ef          	jal	ra,800546 <printfmt>
  80048e:	bb41                	j	80021e <vprintfmt+0x3a>
                p = "(null)";
  800490:	00000417          	auipc	s0,0x0
  800494:	35840413          	addi	s0,s0,856 # 8007e8 <main+0x266>
                for (width -= strnlen(p, precision); width > 0; width --) {
  800498:	85e2                	mv	a1,s8
  80049a:	8522                	mv	a0,s0
  80049c:	e43e                	sd	a5,8(sp)
  80049e:	0c8000ef          	jal	ra,800566 <strnlen>
  8004a2:	40ad8dbb          	subw	s11,s11,a0
  8004a6:	01b05b63          	blez	s11,8004bc <vprintfmt+0x2d8>
                    putch(padc, putdat);
  8004aa:	67a2                	ld	a5,8(sp)
  8004ac:	00078a1b          	sext.w	s4,a5
                for (width -= strnlen(p, precision); width > 0; width --) {
  8004b0:	3dfd                	addiw	s11,s11,-1
                    putch(padc, putdat);
  8004b2:	85a6                	mv	a1,s1
  8004b4:	8552                	mv	a0,s4
  8004b6:	9902                	jalr	s2
                for (width -= strnlen(p, precision); width > 0; width --) {
  8004b8:	fe0d9ce3          	bnez	s11,8004b0 <vprintfmt+0x2cc>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  8004bc:	00044783          	lbu	a5,0(s0)
  8004c0:	00140a13          	addi	s4,s0,1
  8004c4:	0007851b          	sext.w	a0,a5
  8004c8:	d3a5                	beqz	a5,800428 <vprintfmt+0x244>
                if (altflag && (ch < ' ' || ch > '~')) {
  8004ca:	05e00413          	li	s0,94
  8004ce:	bf39                	j	8003ec <vprintfmt+0x208>
        return va_arg(*ap, int);
  8004d0:	000a2403          	lw	s0,0(s4)
  8004d4:	b7ad                	j	80043e <vprintfmt+0x25a>
        return va_arg(*ap, unsigned int);
  8004d6:	000a6603          	lwu	a2,0(s4)
  8004da:	46a1                	li	a3,8
  8004dc:	8a2e                	mv	s4,a1
  8004de:	bdb1                	j	80033a <vprintfmt+0x156>
  8004e0:	000a6603          	lwu	a2,0(s4)
  8004e4:	46a9                	li	a3,10
  8004e6:	8a2e                	mv	s4,a1
  8004e8:	bd89                	j	80033a <vprintfmt+0x156>
  8004ea:	000a6603          	lwu	a2,0(s4)
  8004ee:	46c1                	li	a3,16
  8004f0:	8a2e                	mv	s4,a1
  8004f2:	b5a1                	j	80033a <vprintfmt+0x156>
                    putch(ch, putdat);
  8004f4:	9902                	jalr	s2
  8004f6:	bf09                	j	800408 <vprintfmt+0x224>
                putch('-', putdat);
  8004f8:	85a6                	mv	a1,s1
  8004fa:	02d00513          	li	a0,45
  8004fe:	e03e                	sd	a5,0(sp)
  800500:	9902                	jalr	s2
                num = -(long long)num;
  800502:	6782                	ld	a5,0(sp)
  800504:	8a66                	mv	s4,s9
  800506:	40800633          	neg	a2,s0
  80050a:	46a9                	li	a3,10
  80050c:	b53d                	j	80033a <vprintfmt+0x156>
            if (width > 0 && padc != '-') {
  80050e:	03b05163          	blez	s11,800530 <vprintfmt+0x34c>
  800512:	02d00693          	li	a3,45
  800516:	f6d79de3          	bne	a5,a3,800490 <vprintfmt+0x2ac>
                p = "(null)";
  80051a:	00000417          	auipc	s0,0x0
  80051e:	2ce40413          	addi	s0,s0,718 # 8007e8 <main+0x266>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  800522:	02800793          	li	a5,40
  800526:	02800513          	li	a0,40
  80052a:	00140a13          	addi	s4,s0,1
  80052e:	bd6d                	j	8003e8 <vprintfmt+0x204>
  800530:	00000a17          	auipc	s4,0x0
  800534:	2b9a0a13          	addi	s4,s4,697 # 8007e9 <main+0x267>
  800538:	02800513          	li	a0,40
  80053c:	02800793          	li	a5,40
                if (altflag && (ch < ' ' || ch > '~')) {
  800540:	05e00413          	li	s0,94
  800544:	b565                	j	8003ec <vprintfmt+0x208>

0000000000800546 <printfmt>:
printfmt(void (*putch)(int, void*), void *putdat, const char *fmt, ...) {
  800546:	715d                	addi	sp,sp,-80
    va_start(ap, fmt);
  800548:	02810313          	addi	t1,sp,40
printfmt(void (*putch)(int, void*), void *putdat, const char *fmt, ...) {
  80054c:	f436                	sd	a3,40(sp)
    vprintfmt(putch, putdat, fmt, ap);
  80054e:	869a                	mv	a3,t1
printfmt(void (*putch)(int, void*), void *putdat, const char *fmt, ...) {
  800550:	ec06                	sd	ra,24(sp)
  800552:	f83a                	sd	a4,48(sp)
  800554:	fc3e                	sd	a5,56(sp)
  800556:	e0c2                	sd	a6,64(sp)
  800558:	e4c6                	sd	a7,72(sp)
    va_start(ap, fmt);
  80055a:	e41a                	sd	t1,8(sp)
    vprintfmt(putch, putdat, fmt, ap);
  80055c:	c89ff0ef          	jal	ra,8001e4 <vprintfmt>
}
  800560:	60e2                	ld	ra,24(sp)
  800562:	6161                	addi	sp,sp,80
  800564:	8082                	ret

0000000000800566 <strnlen>:
 * @len if there is no '\0' character among the first @len characters
 * pointed by @s.
 * */
size_t
strnlen(const char *s, size_t len) {
    size_t cnt = 0;
  800566:	4781                	li	a5,0
    while (cnt < len && *s ++ != '\0') {
  800568:	e589                	bnez	a1,800572 <strnlen+0xc>
  80056a:	a811                	j	80057e <strnlen+0x18>
        cnt ++;
  80056c:	0785                	addi	a5,a5,1
    while (cnt < len && *s ++ != '\0') {
  80056e:	00f58863          	beq	a1,a5,80057e <strnlen+0x18>
  800572:	00f50733          	add	a4,a0,a5
  800576:	00074703          	lbu	a4,0(a4)
  80057a:	fb6d                	bnez	a4,80056c <strnlen+0x6>
  80057c:	85be                	mv	a1,a5
    }
    return cnt;
}
  80057e:	852e                	mv	a0,a1
  800580:	8082                	ret

0000000000800582 <main>:
    }
}

int main(void)
{
    const uint32_t bursts[N] = {20, 3, 5, 2, 10};
  800582:	4785                	li	a5,1
  800584:	468d                	li	a3,3
  800586:	1786                	slli	a5,a5,0x21
{
  800588:	7171                	addi	sp,sp,-176
    const uint32_t bursts[N] = {20, 3, 5, 2, 10};
  80058a:	00578613          	addi	a2,a5,5
    const uint32_t priorities[N] = {1, 2, 4, 3, 5};
  80058e:	02069713          	slli	a4,a3,0x20
  800592:	0785                	addi	a5,a5,1
  800594:	0711                	addi	a4,a4,4
    const uint32_t bursts[N] = {20, 3, 5, 2, 10};
  800596:	c636                	sw	a3,12(sp)
    const uint32_t priorities[N] = {1, 2, 4, 3, 5};
  800598:	f03e                	sd	a5,32(sp)
    const uint32_t bursts[N] = {20, 3, 5, 2, 10};
  80059a:	46a9                	li	a3,10
    const uint32_t priorities[N] = {1, 2, 4, 3, 5};
  80059c:	4795                	li	a5,5
{
  80059e:	f122                	sd	s0,160(sp)
  8005a0:	ed26                	sd	s1,152(sp)
  8005a2:	e94a                	sd	s2,144(sp)
  8005a4:	e54e                	sd	s3,136(sp)
  8005a6:	e152                	sd	s4,128(sp)
  8005a8:	fcd6                	sd	s5,120(sp)
  8005aa:	f8da                	sd	s6,112(sp)
  8005ac:	f0e2                	sd	s8,96(sp)
  8005ae:	f506                	sd	ra,168(sp)
  8005b0:	f4de                	sd	s7,104(sp)
  8005b2:	ece6                	sd	s9,88(sp)
    const uint32_t bursts[N] = {20, 3, 5, 2, 10};
  8005b4:	e832                	sd	a2,16(sp)
  8005b6:	cc36                	sw	a3,24(sp)
    const uint32_t priorities[N] = {1, 2, 4, 3, 5};
  8005b8:	f43a                	sd	a4,40(sp)
  8005ba:	d83e                	sw	a5,48(sp)

    unsigned int arrival;
    unsigned int start;
    unsigned int finish;

    unsigned int begin = gettime_msec();
  8005bc:	1820                	addi	s0,sp,56
  8005be:	ba5ff0ef          	jal	ra,800162 <gettime_msec>
  8005c2:	00050a9b          	sext.w	s5,a0

    unsigned int total_turnaround = 0;
    unsigned int total_response = 0;

    for (int i = 0; i < N; i++)
  8005c6:	02010913          	addi	s2,sp,32
  8005ca:	00c10a13          	addi	s4,sp,12
    unsigned int begin = gettime_msec();
  8005ce:	84a2                	mv	s1,s0
  8005d0:	4b51                	li	s6,20
    for (int i = 0; i < N; i++)
  8005d2:	4981                	li	s3,0
  8005d4:	4c15                	li	s8,5
    {
        lab6_set_estimated_burst(bursts[i]);
  8005d6:	855a                	mv	a0,s6
  8005d8:	b93ff0ef          	jal	ra,80016a <lab6_set_estimated_burst>
        lab6_setpriority(priorities[i]);
  8005dc:	00092b83          	lw	s7,0(s2)
  8005e0:	855e                	mv	a0,s7
  8005e2:	b83ff0ef          	jal	ra,800164 <lab6_setpriority>

        arrival = gettime_msec();
  8005e6:	b7dff0ef          	jal	ra,800162 <gettime_msec>
  8005ea:	00050c9b          	sext.w	s9,a0

        pids[i] = fork();
  8005ee:	b71ff0ef          	jal	ra,80015e <fork>
  8005f2:	c088                	sw	a0,0(s1)
        assert(pids[i] >= 0);
  8005f4:	14054f63          	bltz	a0,800752 <main+0x1d0>

        if (pids[i] == 0)
  8005f8:	c95d                	beqz	a0,8006ae <main+0x12c>
    for (int i = 0; i < N; i++)
  8005fa:	2985                	addiw	s3,s3,1
  8005fc:	0911                	addi	s2,s2,4
  8005fe:	0491                	addi	s1,s1,4
  800600:	01898663          	beq	s3,s8,80060c <main+0x8a>
        lab6_set_estimated_burst(bursts[i]);
  800604:	000a2b03          	lw	s6,0(s4)
  800608:	0a11                	addi	s4,s4,4
  80060a:	b7f1                	j	8005d6 <main+0x54>

            exit((int)((turnaround << 16) | response));
        }
    }

    lab6_setpriority(1);
  80060c:	4505                	li	a0,1
        assert(waitpid(pids[i], &status) == 0);

        unsigned int result = (unsigned int)status;

        total_turnaround += result >> 16;
        total_response += result & 0xFFFF;
  80060e:	69c1                	lui	s3,0x10
    lab6_setpriority(1);
  800610:	b55ff0ef          	jal	ra,800164 <lab6_setpriority>
    for (int i = 0; i < N; i++)
  800614:	01440a13          	addi	s4,s0,20
    unsigned int total_response = 0;
  800618:	4481                	li	s1,0
    unsigned int total_turnaround = 0;
  80061a:	4901                	li	s2,0
        total_response += result & 0xFFFF;
  80061c:	19fd                	addi	s3,s3,-1
        assert(waitpid(pids[i], &status) == 0);
  80061e:	4008                	lw	a0,0(s0)
  800620:	004c                	addi	a1,sp,4
  800622:	b3fff0ef          	jal	ra,800160 <waitpid>
  800626:	10051663          	bnez	a0,800732 <main+0x1b0>
        unsigned int result = (unsigned int)status;
  80062a:	4792                	lw	a5,4(sp)
    for (int i = 0; i < N; i++)
  80062c:	0411                	addi	s0,s0,4
        total_turnaround += result >> 16;
  80062e:	0107d71b          	srliw	a4,a5,0x10
        total_response += result & 0xFFFF;
  800632:	0137f7b3          	and	a5,a5,s3
        total_turnaround += result >> 16;
  800636:	0127093b          	addw	s2,a4,s2
        total_response += result & 0xFFFF;
  80063a:	9cbd                	addw	s1,s1,a5
    for (int i = 0; i < N; i++)
  80063c:	ff4411e3          	bne	s0,s4,80061e <main+0x9c>
    }

    unsigned int elapsed = gettime_msec() - begin;
  800640:	b23ff0ef          	jal	ra,800162 <gettime_msec>
  800644:	87aa                	mv	a5,a0

    cprintf("\n========== Result ==========\n");
  800646:	00000517          	auipc	a0,0x0
  80064a:	56a50513          	addi	a0,a0,1386 # 800bb0 <error_string+0x190>
    unsigned int elapsed = gettime_msec() - begin;
  80064e:	41578abb          	subw	s5,a5,s5
    cprintf("Average turnaround: %d ms\n",
  800652:	4415                	li	s0,5
    cprintf("\n========== Result ==========\n");
  800654:	a4fff0ef          	jal	ra,8000a2 <cprintf>
    cprintf("Average turnaround: %d ms\n",
  800658:	028955bb          	divuw	a1,s2,s0
  80065c:	00000517          	auipc	a0,0x0
  800660:	57450513          	addi	a0,a0,1396 # 800bd0 <error_string+0x1b0>
  800664:	a3fff0ef          	jal	ra,8000a2 <cprintf>
            total_turnaround / N);
    cprintf("Average response:   %d ms\n",
  800668:	0284d5bb          	divuw	a1,s1,s0
  80066c:	00000517          	auipc	a0,0x0
  800670:	58450513          	addi	a0,a0,1412 # 800bf0 <error_string+0x1d0>
  800674:	a2fff0ef          	jal	ra,8000a2 <cprintf>
            total_response / N);
    cprintf("Total elapsed:      %d ms\n", elapsed);
  800678:	85d6                	mv	a1,s5
  80067a:	00000517          	auipc	a0,0x0
  80067e:	59650513          	addi	a0,a0,1430 # 800c10 <error_string+0x1f0>
  800682:	a21ff0ef          	jal	ra,8000a2 <cprintf>
    cprintf("schedbench: PASS\n");
  800686:	00000517          	auipc	a0,0x0
  80068a:	5aa50513          	addi	a0,a0,1450 # 800c30 <error_string+0x210>
  80068e:	a15ff0ef          	jal	ra,8000a2 <cprintf>

    return 0;
  800692:	70aa                	ld	ra,168(sp)
  800694:	740a                	ld	s0,160(sp)
  800696:	64ea                	ld	s1,152(sp)
  800698:	694a                	ld	s2,144(sp)
  80069a:	69aa                	ld	s3,136(sp)
  80069c:	6a0a                	ld	s4,128(sp)
  80069e:	7ae6                	ld	s5,120(sp)
  8006a0:	7b46                	ld	s6,112(sp)
  8006a2:	7ba6                	ld	s7,104(sp)
  8006a4:	7c06                	ld	s8,96(sp)
  8006a6:	6ce6                	ld	s9,88(sp)
  8006a8:	4501                	li	a0,0
  8006aa:	614d                	addi	sp,sp,176
  8006ac:	8082                	ret
            start = gettime_msec();
  8006ae:	ab5ff0ef          	jal	ra,800162 <gettime_msec>
    for (uint32_t i = 0; i < burst * WORK_UNIT; i++)
  8006b2:	000f46b7          	lui	a3,0xf4
  8006b6:	2406869b          	addiw	a3,a3,576
  8006ba:	036686bb          	mulw	a3,a3,s6
    volatile uint32_t sum = 0;
  8006be:	c202                	sw	zero,4(sp)
            start = gettime_msec();
  8006c0:	0005049b          	sext.w	s1,a0
    for (uint32_t i = 0; i < burst * WORK_UNIT; i++)
  8006c4:	4781                	li	a5,0
  8006c6:	c699                	beqz	a3,8006d4 <main+0x152>
        sum += i;
  8006c8:	4712                	lw	a4,4(sp)
  8006ca:	9f3d                	addw	a4,a4,a5
  8006cc:	c23a                	sw	a4,4(sp)
    for (uint32_t i = 0; i < burst * WORK_UNIT; i++)
  8006ce:	2785                	addiw	a5,a5,1
  8006d0:	fef69ce3          	bne	a3,a5,8006c8 <main+0x146>
            finish = gettime_msec();
  8006d4:	a8fff0ef          	jal	ra,800162 <gettime_msec>
            unsigned int turnaround = finish - arrival;
  8006d8:	4195093b          	subw	s2,a0,s9
            unsigned int response = start - arrival;
  8006dc:	41948cbb          	subw	s9,s1,s9
  8006e0:	000c849b          	sext.w	s1,s9
            cprintf(
  8006e4:	86de                	mv	a3,s7
  8006e6:	87a6                	mv	a5,s1
  8006e8:	874a                	mv	a4,s2
  8006ea:	865a                	mv	a2,s6
  8006ec:	85ce                	mv	a1,s3
  8006ee:	00000517          	auipc	a0,0x0
  8006f2:	43a50513          	addi	a0,a0,1082 # 800b28 <error_string+0x108>
  8006f6:	9adff0ef          	jal	ra,8000a2 <cprintf>
            assert(turnaround <= 65535);
  8006fa:	66c1                	lui	a3,0x10
  8006fc:	06d97b63          	bgeu	s2,a3,800772 <main+0x1f0>
            assert(response <= 65535);
  800700:	02d4e263          	bltu	s1,a3,800724 <main+0x1a2>
  800704:	00000697          	auipc	a3,0x0
  800708:	47468693          	addi	a3,a3,1140 # 800b78 <error_string+0x158>
  80070c:	00000617          	auipc	a2,0x0
  800710:	3ec60613          	addi	a2,a2,1004 # 800af8 <error_string+0xd8>
  800714:	04100593          	li	a1,65
  800718:	00000517          	auipc	a0,0x0
  80071c:	3f850513          	addi	a0,a0,1016 # 800b10 <error_string+0xf0>
  800720:	907ff0ef          	jal	ra,800026 <__panic>
            exit((int)((turnaround << 16) | response));
  800724:	0109151b          	slliw	a0,s2,0x10
  800728:	01956533          	or	a0,a0,s9
  80072c:	2501                	sext.w	a0,a0
  80072e:	a1bff0ef          	jal	ra,800148 <exit>
        assert(waitpid(pids[i], &status) == 0);
  800732:	00000697          	auipc	a3,0x0
  800736:	45e68693          	addi	a3,a3,1118 # 800b90 <error_string+0x170>
  80073a:	00000617          	auipc	a2,0x0
  80073e:	3be60613          	addi	a2,a2,958 # 800af8 <error_string+0xd8>
  800742:	04c00593          	li	a1,76
  800746:	00000517          	auipc	a0,0x0
  80074a:	3ca50513          	addi	a0,a0,970 # 800b10 <error_string+0xf0>
  80074e:	8d9ff0ef          	jal	ra,800026 <__panic>
        assert(pids[i] >= 0);
  800752:	00000697          	auipc	a3,0x0
  800756:	39668693          	addi	a3,a3,918 # 800ae8 <error_string+0xc8>
  80075a:	00000617          	auipc	a2,0x0
  80075e:	39e60613          	addi	a2,a2,926 # 800af8 <error_string+0xd8>
  800762:	02b00593          	li	a1,43
  800766:	00000517          	auipc	a0,0x0
  80076a:	3aa50513          	addi	a0,a0,938 # 800b10 <error_string+0xf0>
  80076e:	8b9ff0ef          	jal	ra,800026 <__panic>
            assert(turnaround <= 65535);
  800772:	00000697          	auipc	a3,0x0
  800776:	3ee68693          	addi	a3,a3,1006 # 800b60 <error_string+0x140>
  80077a:	00000617          	auipc	a2,0x0
  80077e:	37e60613          	addi	a2,a2,894 # 800af8 <error_string+0xd8>
  800782:	04000593          	li	a1,64
  800786:	00000517          	auipc	a0,0x0
  80078a:	38a50513          	addi	a0,a0,906 # 800b10 <error_string+0xf0>
  80078e:	899ff0ef          	jal	ra,800026 <__panic>
