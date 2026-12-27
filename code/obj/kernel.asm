
bin/kernel:     file format elf64-littleriscv


Disassembly of section .text:

ffffffffc0200000 <kern_entry>:
    .globl kern_entry
kern_entry:
    # a0: hartid
    # a1: dtb physical address
    # save hartid and dtb address
    la t0, boot_hartid
ffffffffc0200000:	0000c297          	auipc	t0,0xc
ffffffffc0200004:	00028293          	mv	t0,t0
    sd a0, 0(t0)
ffffffffc0200008:	00a2b023          	sd	a0,0(t0) # ffffffffc020c000 <boot_hartid>
    la t0, boot_dtb
ffffffffc020000c:	0000c297          	auipc	t0,0xc
ffffffffc0200010:	ffc28293          	addi	t0,t0,-4 # ffffffffc020c008 <boot_dtb>
    sd a1, 0(t0)
ffffffffc0200014:	00b2b023          	sd	a1,0(t0)

    # t0 := 三级页表的虚拟地址
    lui     t0, %hi(boot_page_table_sv39)
ffffffffc0200018:	c020b2b7          	lui	t0,0xc020b
    # t1 := 0xffffffff40000000 即虚实映射偏移量
    li      t1, 0xffffffffc0000000 - 0x80000000
ffffffffc020001c:	ffd0031b          	addiw	t1,zero,-3
ffffffffc0200020:	037a                	slli	t1,t1,0x1e
    # t0 减去虚实映射偏移量 0xffffffff40000000，变为三级页表的物理地址
    sub     t0, t0, t1
ffffffffc0200022:	406282b3          	sub	t0,t0,t1
    # t0 >>= 12，变为三级页表的物理页号
    srli    t0, t0, 12
ffffffffc0200026:	00c2d293          	srli	t0,t0,0xc

    # t1 := 8 << 60，设置 satp 的 MODE 字段为 Sv39
    li      t1, 8 << 60
ffffffffc020002a:	fff0031b          	addiw	t1,zero,-1
ffffffffc020002e:	137e                	slli	t1,t1,0x3f
    # 将刚才计算出的预设三级页表物理页号附加到 satp 中
    or      t0, t0, t1
ffffffffc0200030:	0062e2b3          	or	t0,t0,t1
    # 将算出的 t0(即新的MODE|页表基址物理页号) 覆盖到 satp 中
    csrw    satp, t0
ffffffffc0200034:	18029073          	csrw	satp,t0
    # 使用 sfence.vma 指令刷新 TLB
    sfence.vma
ffffffffc0200038:	12000073          	sfence.vma
    # 从此，我们给内核搭建出了一个完美的虚拟内存空间！
    #nop # 可能映射的位置有些bug。。插入一个nop
    
    # 我们在虚拟内存空间中：随意将 sp 设置为虚拟地址！
    lui sp, %hi(bootstacktop)
ffffffffc020003c:	c020b137          	lui	sp,0xc020b

    # 我们在虚拟内存空间中：随意跳转到虚拟地址！
    # 跳转到 kern_init
    lui t0, %hi(kern_init)
ffffffffc0200040:	c02002b7          	lui	t0,0xc0200
    addi t0, t0, %lo(kern_init)
ffffffffc0200044:	04a28293          	addi	t0,t0,74 # ffffffffc020004a <kern_init>
    jr t0
ffffffffc0200048:	8282                	jr	t0

ffffffffc020004a <kern_init>:
void grade_backtrace(void);

int kern_init(void)
{
    extern char edata[], end[];
    memset(edata, 0, end - edata);
ffffffffc020004a:	000dc517          	auipc	a0,0xdc
ffffffffc020004e:	d4650513          	addi	a0,a0,-698 # ffffffffc02dbd90 <buf>
ffffffffc0200052:	000e0617          	auipc	a2,0xe0
ffffffffc0200056:	22e60613          	addi	a2,a2,558 # ffffffffc02e0280 <end>
{
ffffffffc020005a:	1141                	addi	sp,sp,-16
    memset(edata, 0, end - edata);
ffffffffc020005c:	8e09                	sub	a2,a2,a0
ffffffffc020005e:	4581                	li	a1,0
{
ffffffffc0200060:	e406                	sd	ra,8(sp)
    memset(edata, 0, end - edata);
ffffffffc0200062:	5df050ef          	jal	ra,ffffffffc0205e40 <memset>
    cons_init(); // init the console
ffffffffc0200066:	4e2000ef          	jal	ra,ffffffffc0200548 <cons_init>

    const char *message = "(THU.CST) os is loading ...";
    cprintf("%s\n\n", message);
ffffffffc020006a:	00006597          	auipc	a1,0x6
ffffffffc020006e:	e0658593          	addi	a1,a1,-506 # ffffffffc0205e70 <etext+0x6>
ffffffffc0200072:	00006517          	auipc	a0,0x6
ffffffffc0200076:	e1e50513          	addi	a0,a0,-482 # ffffffffc0205e90 <etext+0x26>
ffffffffc020007a:	11e000ef          	jal	ra,ffffffffc0200198 <cprintf>

    print_kerninfo();
ffffffffc020007e:	164000ef          	jal	ra,ffffffffc02001e2 <print_kerninfo>

    // grade_backtrace();

    dtb_init(); // init dtb
ffffffffc0200082:	538000ef          	jal	ra,ffffffffc02005ba <dtb_init>

    pmm_init(); // init physical memory management
ffffffffc0200086:	5e2020ef          	jal	ra,ffffffffc0202668 <pmm_init>

    pic_init(); // init interrupt controller
ffffffffc020008a:	0ed000ef          	jal	ra,ffffffffc0200976 <pic_init>
    idt_init(); // init interrupt descriptor table
ffffffffc020008e:	0eb000ef          	jal	ra,ffffffffc0200978 <idt_init>

    vmm_init(); // init virtual memory management
ffffffffc0200092:	201030ef          	jal	ra,ffffffffc0203a92 <vmm_init>
    sched_init();
ffffffffc0200096:	51a050ef          	jal	ra,ffffffffc02055b0 <sched_init>
    proc_init(); // init process table
ffffffffc020009a:	281040ef          	jal	ra,ffffffffc0204b1a <proc_init>

    clock_init();  // init clock interrupt
ffffffffc020009e:	462000ef          	jal	ra,ffffffffc0200500 <clock_init>
    intr_enable(); // enable irq interrupt
ffffffffc02000a2:	0c9000ef          	jal	ra,ffffffffc020096a <intr_enable>

    cpu_idle(); // run idle process
ffffffffc02000a6:	3ef040ef          	jal	ra,ffffffffc0204c94 <cpu_idle>

ffffffffc02000aa <readline>:
 * The readline() function returns the text of the line read. If some errors
 * are happened, NULL is returned. The return value is a global variable,
 * thus it should be copied before it is used.
 * */
char *
readline(const char *prompt) {
ffffffffc02000aa:	715d                	addi	sp,sp,-80
ffffffffc02000ac:	e486                	sd	ra,72(sp)
ffffffffc02000ae:	e0a6                	sd	s1,64(sp)
ffffffffc02000b0:	fc4a                	sd	s2,56(sp)
ffffffffc02000b2:	f84e                	sd	s3,48(sp)
ffffffffc02000b4:	f452                	sd	s4,40(sp)
ffffffffc02000b6:	f056                	sd	s5,32(sp)
ffffffffc02000b8:	ec5a                	sd	s6,24(sp)
ffffffffc02000ba:	e85e                	sd	s7,16(sp)
    if (prompt != NULL) {
ffffffffc02000bc:	c901                	beqz	a0,ffffffffc02000cc <readline+0x22>
ffffffffc02000be:	85aa                	mv	a1,a0
        cprintf("%s", prompt);
ffffffffc02000c0:	00006517          	auipc	a0,0x6
ffffffffc02000c4:	dd850513          	addi	a0,a0,-552 # ffffffffc0205e98 <etext+0x2e>
ffffffffc02000c8:	0d0000ef          	jal	ra,ffffffffc0200198 <cprintf>
readline(const char *prompt) {
ffffffffc02000cc:	4481                	li	s1,0
    while (1) {
        c = getchar();
        if (c < 0) {
            return NULL;
        }
        else if (c >= ' ' && i < BUFSIZE - 1) {
ffffffffc02000ce:	497d                	li	s2,31
            cputchar(c);
            buf[i ++] = c;
        }
        else if (c == '\b' && i > 0) {
ffffffffc02000d0:	49a1                	li	s3,8
            cputchar(c);
            i --;
        }
        else if (c == '\n' || c == '\r') {
ffffffffc02000d2:	4aa9                	li	s5,10
ffffffffc02000d4:	4b35                	li	s6,13
            buf[i ++] = c;
ffffffffc02000d6:	000dcb97          	auipc	s7,0xdc
ffffffffc02000da:	cbab8b93          	addi	s7,s7,-838 # ffffffffc02dbd90 <buf>
        else if (c >= ' ' && i < BUFSIZE - 1) {
ffffffffc02000de:	3fe00a13          	li	s4,1022
        c = getchar();
ffffffffc02000e2:	0ee000ef          	jal	ra,ffffffffc02001d0 <getchar>
        if (c < 0) {
ffffffffc02000e6:	00054a63          	bltz	a0,ffffffffc02000fa <readline+0x50>
        else if (c >= ' ' && i < BUFSIZE - 1) {
ffffffffc02000ea:	00a95a63          	bge	s2,a0,ffffffffc02000fe <readline+0x54>
ffffffffc02000ee:	029a5263          	bge	s4,s1,ffffffffc0200112 <readline+0x68>
        c = getchar();
ffffffffc02000f2:	0de000ef          	jal	ra,ffffffffc02001d0 <getchar>
        if (c < 0) {
ffffffffc02000f6:	fe055ae3          	bgez	a0,ffffffffc02000ea <readline+0x40>
            return NULL;
ffffffffc02000fa:	4501                	li	a0,0
ffffffffc02000fc:	a091                	j	ffffffffc0200140 <readline+0x96>
        else if (c == '\b' && i > 0) {
ffffffffc02000fe:	03351463          	bne	a0,s3,ffffffffc0200126 <readline+0x7c>
ffffffffc0200102:	e8a9                	bnez	s1,ffffffffc0200154 <readline+0xaa>
        c = getchar();
ffffffffc0200104:	0cc000ef          	jal	ra,ffffffffc02001d0 <getchar>
        if (c < 0) {
ffffffffc0200108:	fe0549e3          	bltz	a0,ffffffffc02000fa <readline+0x50>
        else if (c >= ' ' && i < BUFSIZE - 1) {
ffffffffc020010c:	fea959e3          	bge	s2,a0,ffffffffc02000fe <readline+0x54>
ffffffffc0200110:	4481                	li	s1,0
            cputchar(c);
ffffffffc0200112:	e42a                	sd	a0,8(sp)
ffffffffc0200114:	0ba000ef          	jal	ra,ffffffffc02001ce <cputchar>
            buf[i ++] = c;
ffffffffc0200118:	6522                	ld	a0,8(sp)
ffffffffc020011a:	009b87b3          	add	a5,s7,s1
ffffffffc020011e:	2485                	addiw	s1,s1,1
ffffffffc0200120:	00a78023          	sb	a0,0(a5)
ffffffffc0200124:	bf7d                	j	ffffffffc02000e2 <readline+0x38>
        else if (c == '\n' || c == '\r') {
ffffffffc0200126:	01550463          	beq	a0,s5,ffffffffc020012e <readline+0x84>
ffffffffc020012a:	fb651ce3          	bne	a0,s6,ffffffffc02000e2 <readline+0x38>
            cputchar(c);
ffffffffc020012e:	0a0000ef          	jal	ra,ffffffffc02001ce <cputchar>
            buf[i] = '\0';
ffffffffc0200132:	000dc517          	auipc	a0,0xdc
ffffffffc0200136:	c5e50513          	addi	a0,a0,-930 # ffffffffc02dbd90 <buf>
ffffffffc020013a:	94aa                	add	s1,s1,a0
ffffffffc020013c:	00048023          	sb	zero,0(s1)
            return buf;
        }
    }
}
ffffffffc0200140:	60a6                	ld	ra,72(sp)
ffffffffc0200142:	6486                	ld	s1,64(sp)
ffffffffc0200144:	7962                	ld	s2,56(sp)
ffffffffc0200146:	79c2                	ld	s3,48(sp)
ffffffffc0200148:	7a22                	ld	s4,40(sp)
ffffffffc020014a:	7a82                	ld	s5,32(sp)
ffffffffc020014c:	6b62                	ld	s6,24(sp)
ffffffffc020014e:	6bc2                	ld	s7,16(sp)
ffffffffc0200150:	6161                	addi	sp,sp,80
ffffffffc0200152:	8082                	ret
            cputchar(c);
ffffffffc0200154:	4521                	li	a0,8
ffffffffc0200156:	078000ef          	jal	ra,ffffffffc02001ce <cputchar>
            i --;
ffffffffc020015a:	34fd                	addiw	s1,s1,-1
ffffffffc020015c:	b759                	j	ffffffffc02000e2 <readline+0x38>

ffffffffc020015e <cputch>:
 * cputch - writes a single character @c to stdout, and it will
 * increace the value of counter pointed by @cnt.
 * */
static void
cputch(int c, int *cnt)
{
ffffffffc020015e:	1141                	addi	sp,sp,-16
ffffffffc0200160:	e022                	sd	s0,0(sp)
ffffffffc0200162:	e406                	sd	ra,8(sp)
ffffffffc0200164:	842e                	mv	s0,a1
    cons_putc(c);
ffffffffc0200166:	3e4000ef          	jal	ra,ffffffffc020054a <cons_putc>
    (*cnt)++;
ffffffffc020016a:	401c                	lw	a5,0(s0)
}
ffffffffc020016c:	60a2                	ld	ra,8(sp)
    (*cnt)++;
ffffffffc020016e:	2785                	addiw	a5,a5,1
ffffffffc0200170:	c01c                	sw	a5,0(s0)
}
ffffffffc0200172:	6402                	ld	s0,0(sp)
ffffffffc0200174:	0141                	addi	sp,sp,16
ffffffffc0200176:	8082                	ret

ffffffffc0200178 <vcprintf>:
 *
 * Call this function if you are already dealing with a va_list.
 * Or you probably want cprintf() instead.
 * */
int vcprintf(const char *fmt, va_list ap)
{
ffffffffc0200178:	1101                	addi	sp,sp,-32
ffffffffc020017a:	862a                	mv	a2,a0
ffffffffc020017c:	86ae                	mv	a3,a1
    int cnt = 0;
    vprintfmt((void *)cputch, &cnt, fmt, ap);
ffffffffc020017e:	00000517          	auipc	a0,0x0
ffffffffc0200182:	fe050513          	addi	a0,a0,-32 # ffffffffc020015e <cputch>
ffffffffc0200186:	006c                	addi	a1,sp,12
{
ffffffffc0200188:	ec06                	sd	ra,24(sp)
    int cnt = 0;
ffffffffc020018a:	c602                	sw	zero,12(sp)
    vprintfmt((void *)cputch, &cnt, fmt, ap);
ffffffffc020018c:	091050ef          	jal	ra,ffffffffc0205a1c <vprintfmt>
    return cnt;
}
ffffffffc0200190:	60e2                	ld	ra,24(sp)
ffffffffc0200192:	4532                	lw	a0,12(sp)
ffffffffc0200194:	6105                	addi	sp,sp,32
ffffffffc0200196:	8082                	ret

ffffffffc0200198 <cprintf>:
 *
 * The return value is the number of characters which would be
 * written to stdout.
 * */
int cprintf(const char *fmt, ...)
{
ffffffffc0200198:	711d                	addi	sp,sp,-96
    va_list ap;
    int cnt;
    va_start(ap, fmt);
ffffffffc020019a:	02810313          	addi	t1,sp,40 # ffffffffc020b028 <boot_page_table_sv39+0x28>
{
ffffffffc020019e:	8e2a                	mv	t3,a0
ffffffffc02001a0:	f42e                	sd	a1,40(sp)
ffffffffc02001a2:	f832                	sd	a2,48(sp)
ffffffffc02001a4:	fc36                	sd	a3,56(sp)
    vprintfmt((void *)cputch, &cnt, fmt, ap);
ffffffffc02001a6:	00000517          	auipc	a0,0x0
ffffffffc02001aa:	fb850513          	addi	a0,a0,-72 # ffffffffc020015e <cputch>
ffffffffc02001ae:	004c                	addi	a1,sp,4
ffffffffc02001b0:	869a                	mv	a3,t1
ffffffffc02001b2:	8672                	mv	a2,t3
{
ffffffffc02001b4:	ec06                	sd	ra,24(sp)
ffffffffc02001b6:	e0ba                	sd	a4,64(sp)
ffffffffc02001b8:	e4be                	sd	a5,72(sp)
ffffffffc02001ba:	e8c2                	sd	a6,80(sp)
ffffffffc02001bc:	ecc6                	sd	a7,88(sp)
    va_start(ap, fmt);
ffffffffc02001be:	e41a                	sd	t1,8(sp)
    int cnt = 0;
ffffffffc02001c0:	c202                	sw	zero,4(sp)
    vprintfmt((void *)cputch, &cnt, fmt, ap);
ffffffffc02001c2:	05b050ef          	jal	ra,ffffffffc0205a1c <vprintfmt>
    cnt = vcprintf(fmt, ap);
    va_end(ap);
    return cnt;
}
ffffffffc02001c6:	60e2                	ld	ra,24(sp)
ffffffffc02001c8:	4512                	lw	a0,4(sp)
ffffffffc02001ca:	6125                	addi	sp,sp,96
ffffffffc02001cc:	8082                	ret

ffffffffc02001ce <cputchar>:

/* cputchar - writes a single character to stdout */
void cputchar(int c)
{
    cons_putc(c);
ffffffffc02001ce:	aeb5                	j	ffffffffc020054a <cons_putc>

ffffffffc02001d0 <getchar>:
    return cnt;
}

/* getchar - reads a single non-zero character from stdin */
int getchar(void)
{
ffffffffc02001d0:	1141                	addi	sp,sp,-16
ffffffffc02001d2:	e406                	sd	ra,8(sp)
    int c;
    while ((c = cons_getc()) <= 0)
ffffffffc02001d4:	3aa000ef          	jal	ra,ffffffffc020057e <cons_getc>
ffffffffc02001d8:	fea05ee3          	blez	a0,ffffffffc02001d4 <getchar+0x4>
        /* do nothing */;
    return c;
}
ffffffffc02001dc:	60a2                	ld	ra,8(sp)
ffffffffc02001de:	0141                	addi	sp,sp,16
ffffffffc02001e0:	8082                	ret

ffffffffc02001e2 <print_kerninfo>:
/* *
 * print_kerninfo - print the information about kernel, including the location
 * of kernel entry, the start addresses of data and text segements, the start
 * address of free memory and how many memory that kernel has used.
 * */
void print_kerninfo(void) {
ffffffffc02001e2:	1141                	addi	sp,sp,-16
    extern char etext[], edata[], end[], kern_init[];
    cprintf("Special kernel symbols:\n");
ffffffffc02001e4:	00006517          	auipc	a0,0x6
ffffffffc02001e8:	cbc50513          	addi	a0,a0,-836 # ffffffffc0205ea0 <etext+0x36>
void print_kerninfo(void) {
ffffffffc02001ec:	e406                	sd	ra,8(sp)
    cprintf("Special kernel symbols:\n");
ffffffffc02001ee:	fabff0ef          	jal	ra,ffffffffc0200198 <cprintf>
    cprintf("  entry  0x%08x (virtual)\n", kern_init);
ffffffffc02001f2:	00000597          	auipc	a1,0x0
ffffffffc02001f6:	e5858593          	addi	a1,a1,-424 # ffffffffc020004a <kern_init>
ffffffffc02001fa:	00006517          	auipc	a0,0x6
ffffffffc02001fe:	cc650513          	addi	a0,a0,-826 # ffffffffc0205ec0 <etext+0x56>
ffffffffc0200202:	f97ff0ef          	jal	ra,ffffffffc0200198 <cprintf>
    cprintf("  etext  0x%08x (virtual)\n", etext);
ffffffffc0200206:	00006597          	auipc	a1,0x6
ffffffffc020020a:	c6458593          	addi	a1,a1,-924 # ffffffffc0205e6a <etext>
ffffffffc020020e:	00006517          	auipc	a0,0x6
ffffffffc0200212:	cd250513          	addi	a0,a0,-814 # ffffffffc0205ee0 <etext+0x76>
ffffffffc0200216:	f83ff0ef          	jal	ra,ffffffffc0200198 <cprintf>
    cprintf("  edata  0x%08x (virtual)\n", edata);
ffffffffc020021a:	000dc597          	auipc	a1,0xdc
ffffffffc020021e:	b7658593          	addi	a1,a1,-1162 # ffffffffc02dbd90 <buf>
ffffffffc0200222:	00006517          	auipc	a0,0x6
ffffffffc0200226:	cde50513          	addi	a0,a0,-802 # ffffffffc0205f00 <etext+0x96>
ffffffffc020022a:	f6fff0ef          	jal	ra,ffffffffc0200198 <cprintf>
    cprintf("  end    0x%08x (virtual)\n", end);
ffffffffc020022e:	000e0597          	auipc	a1,0xe0
ffffffffc0200232:	05258593          	addi	a1,a1,82 # ffffffffc02e0280 <end>
ffffffffc0200236:	00006517          	auipc	a0,0x6
ffffffffc020023a:	cea50513          	addi	a0,a0,-790 # ffffffffc0205f20 <etext+0xb6>
ffffffffc020023e:	f5bff0ef          	jal	ra,ffffffffc0200198 <cprintf>
    cprintf("Kernel executable memory footprint: %dKB\n",
            (end - kern_init + 1023) / 1024);
ffffffffc0200242:	000e0597          	auipc	a1,0xe0
ffffffffc0200246:	43d58593          	addi	a1,a1,1085 # ffffffffc02e067f <end+0x3ff>
ffffffffc020024a:	00000797          	auipc	a5,0x0
ffffffffc020024e:	e0078793          	addi	a5,a5,-512 # ffffffffc020004a <kern_init>
ffffffffc0200252:	40f587b3          	sub	a5,a1,a5
    cprintf("Kernel executable memory footprint: %dKB\n",
ffffffffc0200256:	43f7d593          	srai	a1,a5,0x3f
}
ffffffffc020025a:	60a2                	ld	ra,8(sp)
    cprintf("Kernel executable memory footprint: %dKB\n",
ffffffffc020025c:	3ff5f593          	andi	a1,a1,1023
ffffffffc0200260:	95be                	add	a1,a1,a5
ffffffffc0200262:	85a9                	srai	a1,a1,0xa
ffffffffc0200264:	00006517          	auipc	a0,0x6
ffffffffc0200268:	cdc50513          	addi	a0,a0,-804 # ffffffffc0205f40 <etext+0xd6>
}
ffffffffc020026c:	0141                	addi	sp,sp,16
    cprintf("Kernel executable memory footprint: %dKB\n",
ffffffffc020026e:	b72d                	j	ffffffffc0200198 <cprintf>

ffffffffc0200270 <print_stackframe>:
 * Note that, the length of ebp-chain is limited. In boot/bootasm.S, before
 * jumping
 * to the kernel entry, the value of ebp has been set to zero, that's the
 * boundary.
 * */
void print_stackframe(void) {
ffffffffc0200270:	1141                	addi	sp,sp,-16
    panic("Not Implemented!");
ffffffffc0200272:	00006617          	auipc	a2,0x6
ffffffffc0200276:	cfe60613          	addi	a2,a2,-770 # ffffffffc0205f70 <etext+0x106>
ffffffffc020027a:	04d00593          	li	a1,77
ffffffffc020027e:	00006517          	auipc	a0,0x6
ffffffffc0200282:	d0a50513          	addi	a0,a0,-758 # ffffffffc0205f88 <etext+0x11e>
void print_stackframe(void) {
ffffffffc0200286:	e406                	sd	ra,8(sp)
    panic("Not Implemented!");
ffffffffc0200288:	1cc000ef          	jal	ra,ffffffffc0200454 <__panic>

ffffffffc020028c <mon_help>:
    }
}

/* mon_help - print the information about mon_* functions */
int
mon_help(int argc, char **argv, struct trapframe *tf) {
ffffffffc020028c:	1141                	addi	sp,sp,-16
    int i;
    for (i = 0; i < NCOMMANDS; i ++) {
        cprintf("%s - %s\n", commands[i].name, commands[i].desc);
ffffffffc020028e:	00006617          	auipc	a2,0x6
ffffffffc0200292:	d1260613          	addi	a2,a2,-750 # ffffffffc0205fa0 <etext+0x136>
ffffffffc0200296:	00006597          	auipc	a1,0x6
ffffffffc020029a:	d2a58593          	addi	a1,a1,-726 # ffffffffc0205fc0 <etext+0x156>
ffffffffc020029e:	00006517          	auipc	a0,0x6
ffffffffc02002a2:	d2a50513          	addi	a0,a0,-726 # ffffffffc0205fc8 <etext+0x15e>
mon_help(int argc, char **argv, struct trapframe *tf) {
ffffffffc02002a6:	e406                	sd	ra,8(sp)
        cprintf("%s - %s\n", commands[i].name, commands[i].desc);
ffffffffc02002a8:	ef1ff0ef          	jal	ra,ffffffffc0200198 <cprintf>
ffffffffc02002ac:	00006617          	auipc	a2,0x6
ffffffffc02002b0:	d2c60613          	addi	a2,a2,-724 # ffffffffc0205fd8 <etext+0x16e>
ffffffffc02002b4:	00006597          	auipc	a1,0x6
ffffffffc02002b8:	d4c58593          	addi	a1,a1,-692 # ffffffffc0206000 <etext+0x196>
ffffffffc02002bc:	00006517          	auipc	a0,0x6
ffffffffc02002c0:	d0c50513          	addi	a0,a0,-756 # ffffffffc0205fc8 <etext+0x15e>
ffffffffc02002c4:	ed5ff0ef          	jal	ra,ffffffffc0200198 <cprintf>
ffffffffc02002c8:	00006617          	auipc	a2,0x6
ffffffffc02002cc:	d4860613          	addi	a2,a2,-696 # ffffffffc0206010 <etext+0x1a6>
ffffffffc02002d0:	00006597          	auipc	a1,0x6
ffffffffc02002d4:	d6058593          	addi	a1,a1,-672 # ffffffffc0206030 <etext+0x1c6>
ffffffffc02002d8:	00006517          	auipc	a0,0x6
ffffffffc02002dc:	cf050513          	addi	a0,a0,-784 # ffffffffc0205fc8 <etext+0x15e>
ffffffffc02002e0:	eb9ff0ef          	jal	ra,ffffffffc0200198 <cprintf>
    }
    return 0;
}
ffffffffc02002e4:	60a2                	ld	ra,8(sp)
ffffffffc02002e6:	4501                	li	a0,0
ffffffffc02002e8:	0141                	addi	sp,sp,16
ffffffffc02002ea:	8082                	ret

ffffffffc02002ec <mon_kerninfo>:
/* *
 * mon_kerninfo - call print_kerninfo in kern/debug/kdebug.c to
 * print the memory occupancy in kernel.
 * */
int
mon_kerninfo(int argc, char **argv, struct trapframe *tf) {
ffffffffc02002ec:	1141                	addi	sp,sp,-16
ffffffffc02002ee:	e406                	sd	ra,8(sp)
    print_kerninfo();
ffffffffc02002f0:	ef3ff0ef          	jal	ra,ffffffffc02001e2 <print_kerninfo>
    return 0;
}
ffffffffc02002f4:	60a2                	ld	ra,8(sp)
ffffffffc02002f6:	4501                	li	a0,0
ffffffffc02002f8:	0141                	addi	sp,sp,16
ffffffffc02002fa:	8082                	ret

ffffffffc02002fc <mon_backtrace>:
/* *
 * mon_backtrace - call print_stackframe in kern/debug/kdebug.c to
 * print a backtrace of the stack.
 * */
int
mon_backtrace(int argc, char **argv, struct trapframe *tf) {
ffffffffc02002fc:	1141                	addi	sp,sp,-16
ffffffffc02002fe:	e406                	sd	ra,8(sp)
    print_stackframe();
ffffffffc0200300:	f71ff0ef          	jal	ra,ffffffffc0200270 <print_stackframe>
    return 0;
}
ffffffffc0200304:	60a2                	ld	ra,8(sp)
ffffffffc0200306:	4501                	li	a0,0
ffffffffc0200308:	0141                	addi	sp,sp,16
ffffffffc020030a:	8082                	ret

ffffffffc020030c <kmonitor>:
kmonitor(struct trapframe *tf) {
ffffffffc020030c:	7115                	addi	sp,sp,-224
ffffffffc020030e:	ed5e                	sd	s7,152(sp)
ffffffffc0200310:	8baa                	mv	s7,a0
    cprintf("Welcome to the kernel debug monitor!!\n");
ffffffffc0200312:	00006517          	auipc	a0,0x6
ffffffffc0200316:	d2e50513          	addi	a0,a0,-722 # ffffffffc0206040 <etext+0x1d6>
kmonitor(struct trapframe *tf) {
ffffffffc020031a:	ed86                	sd	ra,216(sp)
ffffffffc020031c:	e9a2                	sd	s0,208(sp)
ffffffffc020031e:	e5a6                	sd	s1,200(sp)
ffffffffc0200320:	e1ca                	sd	s2,192(sp)
ffffffffc0200322:	fd4e                	sd	s3,184(sp)
ffffffffc0200324:	f952                	sd	s4,176(sp)
ffffffffc0200326:	f556                	sd	s5,168(sp)
ffffffffc0200328:	f15a                	sd	s6,160(sp)
ffffffffc020032a:	e962                	sd	s8,144(sp)
ffffffffc020032c:	e566                	sd	s9,136(sp)
ffffffffc020032e:	e16a                	sd	s10,128(sp)
    cprintf("Welcome to the kernel debug monitor!!\n");
ffffffffc0200330:	e69ff0ef          	jal	ra,ffffffffc0200198 <cprintf>
    cprintf("Type 'help' for a list of commands.\n");
ffffffffc0200334:	00006517          	auipc	a0,0x6
ffffffffc0200338:	d3450513          	addi	a0,a0,-716 # ffffffffc0206068 <etext+0x1fe>
ffffffffc020033c:	e5dff0ef          	jal	ra,ffffffffc0200198 <cprintf>
    if (tf != NULL) {
ffffffffc0200340:	000b8563          	beqz	s7,ffffffffc020034a <kmonitor+0x3e>
        print_trapframe(tf);
ffffffffc0200344:	855e                	mv	a0,s7
ffffffffc0200346:	025000ef          	jal	ra,ffffffffc0200b6a <print_trapframe>
ffffffffc020034a:	00006c17          	auipc	s8,0x6
ffffffffc020034e:	d8ec0c13          	addi	s8,s8,-626 # ffffffffc02060d8 <commands>
        if ((buf = readline("K> ")) != NULL) {
ffffffffc0200352:	00006917          	auipc	s2,0x6
ffffffffc0200356:	d3e90913          	addi	s2,s2,-706 # ffffffffc0206090 <etext+0x226>
        while (*buf != '\0' && strchr(WHITESPACE, *buf) != NULL) {
ffffffffc020035a:	00006497          	auipc	s1,0x6
ffffffffc020035e:	d3e48493          	addi	s1,s1,-706 # ffffffffc0206098 <etext+0x22e>
        if (argc == MAXARGS - 1) {
ffffffffc0200362:	49bd                	li	s3,15
            cprintf("Too many arguments (max %d).\n", MAXARGS);
ffffffffc0200364:	00006b17          	auipc	s6,0x6
ffffffffc0200368:	d3cb0b13          	addi	s6,s6,-708 # ffffffffc02060a0 <etext+0x236>
        argv[argc ++] = buf;
ffffffffc020036c:	00006a17          	auipc	s4,0x6
ffffffffc0200370:	c54a0a13          	addi	s4,s4,-940 # ffffffffc0205fc0 <etext+0x156>
    for (i = 0; i < NCOMMANDS; i ++) {
ffffffffc0200374:	4a8d                	li	s5,3
        if ((buf = readline("K> ")) != NULL) {
ffffffffc0200376:	854a                	mv	a0,s2
ffffffffc0200378:	d33ff0ef          	jal	ra,ffffffffc02000aa <readline>
ffffffffc020037c:	842a                	mv	s0,a0
ffffffffc020037e:	dd65                	beqz	a0,ffffffffc0200376 <kmonitor+0x6a>
        while (*buf != '\0' && strchr(WHITESPACE, *buf) != NULL) {
ffffffffc0200380:	00054583          	lbu	a1,0(a0)
    int argc = 0;
ffffffffc0200384:	4c81                	li	s9,0
        while (*buf != '\0' && strchr(WHITESPACE, *buf) != NULL) {
ffffffffc0200386:	e1bd                	bnez	a1,ffffffffc02003ec <kmonitor+0xe0>
    if (argc == 0) {
ffffffffc0200388:	fe0c87e3          	beqz	s9,ffffffffc0200376 <kmonitor+0x6a>
        if (strcmp(commands[i].name, argv[0]) == 0) {
ffffffffc020038c:	6582                	ld	a1,0(sp)
ffffffffc020038e:	00006d17          	auipc	s10,0x6
ffffffffc0200392:	d4ad0d13          	addi	s10,s10,-694 # ffffffffc02060d8 <commands>
        argv[argc ++] = buf;
ffffffffc0200396:	8552                	mv	a0,s4
    for (i = 0; i < NCOMMANDS; i ++) {
ffffffffc0200398:	4401                	li	s0,0
ffffffffc020039a:	0d61                	addi	s10,s10,24
        if (strcmp(commands[i].name, argv[0]) == 0) {
ffffffffc020039c:	24b050ef          	jal	ra,ffffffffc0205de6 <strcmp>
ffffffffc02003a0:	c919                	beqz	a0,ffffffffc02003b6 <kmonitor+0xaa>
    for (i = 0; i < NCOMMANDS; i ++) {
ffffffffc02003a2:	2405                	addiw	s0,s0,1
ffffffffc02003a4:	0b540063          	beq	s0,s5,ffffffffc0200444 <kmonitor+0x138>
        if (strcmp(commands[i].name, argv[0]) == 0) {
ffffffffc02003a8:	000d3503          	ld	a0,0(s10)
ffffffffc02003ac:	6582                	ld	a1,0(sp)
    for (i = 0; i < NCOMMANDS; i ++) {
ffffffffc02003ae:	0d61                	addi	s10,s10,24
        if (strcmp(commands[i].name, argv[0]) == 0) {
ffffffffc02003b0:	237050ef          	jal	ra,ffffffffc0205de6 <strcmp>
ffffffffc02003b4:	f57d                	bnez	a0,ffffffffc02003a2 <kmonitor+0x96>
            return commands[i].func(argc - 1, argv + 1, tf);
ffffffffc02003b6:	00141793          	slli	a5,s0,0x1
ffffffffc02003ba:	97a2                	add	a5,a5,s0
ffffffffc02003bc:	078e                	slli	a5,a5,0x3
ffffffffc02003be:	97e2                	add	a5,a5,s8
ffffffffc02003c0:	6b9c                	ld	a5,16(a5)
ffffffffc02003c2:	865e                	mv	a2,s7
ffffffffc02003c4:	002c                	addi	a1,sp,8
ffffffffc02003c6:	fffc851b          	addiw	a0,s9,-1
ffffffffc02003ca:	9782                	jalr	a5
            if (runcmd(buf, tf) < 0) {
ffffffffc02003cc:	fa0555e3          	bgez	a0,ffffffffc0200376 <kmonitor+0x6a>
}
ffffffffc02003d0:	60ee                	ld	ra,216(sp)
ffffffffc02003d2:	644e                	ld	s0,208(sp)
ffffffffc02003d4:	64ae                	ld	s1,200(sp)
ffffffffc02003d6:	690e                	ld	s2,192(sp)
ffffffffc02003d8:	79ea                	ld	s3,184(sp)
ffffffffc02003da:	7a4a                	ld	s4,176(sp)
ffffffffc02003dc:	7aaa                	ld	s5,168(sp)
ffffffffc02003de:	7b0a                	ld	s6,160(sp)
ffffffffc02003e0:	6bea                	ld	s7,152(sp)
ffffffffc02003e2:	6c4a                	ld	s8,144(sp)
ffffffffc02003e4:	6caa                	ld	s9,136(sp)
ffffffffc02003e6:	6d0a                	ld	s10,128(sp)
ffffffffc02003e8:	612d                	addi	sp,sp,224
ffffffffc02003ea:	8082                	ret
        while (*buf != '\0' && strchr(WHITESPACE, *buf) != NULL) {
ffffffffc02003ec:	8526                	mv	a0,s1
ffffffffc02003ee:	23d050ef          	jal	ra,ffffffffc0205e2a <strchr>
ffffffffc02003f2:	c901                	beqz	a0,ffffffffc0200402 <kmonitor+0xf6>
ffffffffc02003f4:	00144583          	lbu	a1,1(s0)
            *buf ++ = '\0';
ffffffffc02003f8:	00040023          	sb	zero,0(s0)
ffffffffc02003fc:	0405                	addi	s0,s0,1
        while (*buf != '\0' && strchr(WHITESPACE, *buf) != NULL) {
ffffffffc02003fe:	d5c9                	beqz	a1,ffffffffc0200388 <kmonitor+0x7c>
ffffffffc0200400:	b7f5                	j	ffffffffc02003ec <kmonitor+0xe0>
        if (*buf == '\0') {
ffffffffc0200402:	00044783          	lbu	a5,0(s0)
ffffffffc0200406:	d3c9                	beqz	a5,ffffffffc0200388 <kmonitor+0x7c>
        if (argc == MAXARGS - 1) {
ffffffffc0200408:	033c8963          	beq	s9,s3,ffffffffc020043a <kmonitor+0x12e>
        argv[argc ++] = buf;
ffffffffc020040c:	003c9793          	slli	a5,s9,0x3
ffffffffc0200410:	0118                	addi	a4,sp,128
ffffffffc0200412:	97ba                	add	a5,a5,a4
ffffffffc0200414:	f887b023          	sd	s0,-128(a5)
        while (*buf != '\0' && strchr(WHITESPACE, *buf) == NULL) {
ffffffffc0200418:	00044583          	lbu	a1,0(s0)
        argv[argc ++] = buf;
ffffffffc020041c:	2c85                	addiw	s9,s9,1
        while (*buf != '\0' && strchr(WHITESPACE, *buf) == NULL) {
ffffffffc020041e:	e591                	bnez	a1,ffffffffc020042a <kmonitor+0x11e>
ffffffffc0200420:	b7b5                	j	ffffffffc020038c <kmonitor+0x80>
ffffffffc0200422:	00144583          	lbu	a1,1(s0)
            buf ++;
ffffffffc0200426:	0405                	addi	s0,s0,1
        while (*buf != '\0' && strchr(WHITESPACE, *buf) == NULL) {
ffffffffc0200428:	d1a5                	beqz	a1,ffffffffc0200388 <kmonitor+0x7c>
ffffffffc020042a:	8526                	mv	a0,s1
ffffffffc020042c:	1ff050ef          	jal	ra,ffffffffc0205e2a <strchr>
ffffffffc0200430:	d96d                	beqz	a0,ffffffffc0200422 <kmonitor+0x116>
        while (*buf != '\0' && strchr(WHITESPACE, *buf) != NULL) {
ffffffffc0200432:	00044583          	lbu	a1,0(s0)
ffffffffc0200436:	d9a9                	beqz	a1,ffffffffc0200388 <kmonitor+0x7c>
ffffffffc0200438:	bf55                	j	ffffffffc02003ec <kmonitor+0xe0>
            cprintf("Too many arguments (max %d).\n", MAXARGS);
ffffffffc020043a:	45c1                	li	a1,16
ffffffffc020043c:	855a                	mv	a0,s6
ffffffffc020043e:	d5bff0ef          	jal	ra,ffffffffc0200198 <cprintf>
ffffffffc0200442:	b7e9                	j	ffffffffc020040c <kmonitor+0x100>
    cprintf("Unknown command '%s'\n", argv[0]);
ffffffffc0200444:	6582                	ld	a1,0(sp)
ffffffffc0200446:	00006517          	auipc	a0,0x6
ffffffffc020044a:	c7a50513          	addi	a0,a0,-902 # ffffffffc02060c0 <etext+0x256>
ffffffffc020044e:	d4bff0ef          	jal	ra,ffffffffc0200198 <cprintf>
    return 0;
ffffffffc0200452:	b715                	j	ffffffffc0200376 <kmonitor+0x6a>

ffffffffc0200454 <__panic>:
 * __panic - __panic is called on unresolvable fatal errors. it prints
 * "panic: 'message'", and then enters the kernel monitor.
 * */
void
__panic(const char *file, int line, const char *fmt, ...) {
    if (is_panic) {
ffffffffc0200454:	000e0317          	auipc	t1,0xe0
ffffffffc0200458:	da430313          	addi	t1,t1,-604 # ffffffffc02e01f8 <is_panic>
ffffffffc020045c:	00033e03          	ld	t3,0(t1)
__panic(const char *file, int line, const char *fmt, ...) {
ffffffffc0200460:	715d                	addi	sp,sp,-80
ffffffffc0200462:	ec06                	sd	ra,24(sp)
ffffffffc0200464:	e822                	sd	s0,16(sp)
ffffffffc0200466:	f436                	sd	a3,40(sp)
ffffffffc0200468:	f83a                	sd	a4,48(sp)
ffffffffc020046a:	fc3e                	sd	a5,56(sp)
ffffffffc020046c:	e0c2                	sd	a6,64(sp)
ffffffffc020046e:	e4c6                	sd	a7,72(sp)
    if (is_panic) {
ffffffffc0200470:	020e1a63          	bnez	t3,ffffffffc02004a4 <__panic+0x50>
        goto panic_dead;
    }
    is_panic = 1;
ffffffffc0200474:	4785                	li	a5,1
ffffffffc0200476:	00f33023          	sd	a5,0(t1)

    // print the 'message'
    va_list ap;
    va_start(ap, fmt);
ffffffffc020047a:	8432                	mv	s0,a2
ffffffffc020047c:	103c                	addi	a5,sp,40
    cprintf("kernel panic at %s:%d:\n    ", file, line);
ffffffffc020047e:	862e                	mv	a2,a1
ffffffffc0200480:	85aa                	mv	a1,a0
ffffffffc0200482:	00006517          	auipc	a0,0x6
ffffffffc0200486:	c9e50513          	addi	a0,a0,-866 # ffffffffc0206120 <commands+0x48>
    va_start(ap, fmt);
ffffffffc020048a:	e43e                	sd	a5,8(sp)
    cprintf("kernel panic at %s:%d:\n    ", file, line);
ffffffffc020048c:	d0dff0ef          	jal	ra,ffffffffc0200198 <cprintf>
    vcprintf(fmt, ap);
ffffffffc0200490:	65a2                	ld	a1,8(sp)
ffffffffc0200492:	8522                	mv	a0,s0
ffffffffc0200494:	ce5ff0ef          	jal	ra,ffffffffc0200178 <vcprintf>
    cprintf("\n");
ffffffffc0200498:	00007517          	auipc	a0,0x7
ffffffffc020049c:	cd050513          	addi	a0,a0,-816 # ffffffffc0207168 <default_pmm_manager+0x6f0>
ffffffffc02004a0:	cf9ff0ef          	jal	ra,ffffffffc0200198 <cprintf>
#endif
}

static inline void sbi_shutdown(void)
{
	SBI_CALL_0(SBI_SHUTDOWN);
ffffffffc02004a4:	4501                	li	a0,0
ffffffffc02004a6:	4581                	li	a1,0
ffffffffc02004a8:	4601                	li	a2,0
ffffffffc02004aa:	48a1                	li	a7,8
ffffffffc02004ac:	00000073          	ecall
    va_end(ap);

panic_dead:
    // No debug monitor here
    sbi_shutdown();
    intr_disable();
ffffffffc02004b0:	4c0000ef          	jal	ra,ffffffffc0200970 <intr_disable>
    while (1) {
        kmonitor(NULL);
ffffffffc02004b4:	4501                	li	a0,0
ffffffffc02004b6:	e57ff0ef          	jal	ra,ffffffffc020030c <kmonitor>
    while (1) {
ffffffffc02004ba:	bfed                	j	ffffffffc02004b4 <__panic+0x60>

ffffffffc02004bc <__warn>:
    }
}

/* __warn - like panic, but don't */
void
__warn(const char *file, int line, const char *fmt, ...) {
ffffffffc02004bc:	715d                	addi	sp,sp,-80
ffffffffc02004be:	832e                	mv	t1,a1
ffffffffc02004c0:	e822                	sd	s0,16(sp)
    va_list ap;
    va_start(ap, fmt);
    cprintf("kernel warning at %s:%d:\n    ", file, line);
ffffffffc02004c2:	85aa                	mv	a1,a0
__warn(const char *file, int line, const char *fmt, ...) {
ffffffffc02004c4:	8432                	mv	s0,a2
ffffffffc02004c6:	fc3e                	sd	a5,56(sp)
    cprintf("kernel warning at %s:%d:\n    ", file, line);
ffffffffc02004c8:	861a                	mv	a2,t1
    va_start(ap, fmt);
ffffffffc02004ca:	103c                	addi	a5,sp,40
    cprintf("kernel warning at %s:%d:\n    ", file, line);
ffffffffc02004cc:	00006517          	auipc	a0,0x6
ffffffffc02004d0:	c7450513          	addi	a0,a0,-908 # ffffffffc0206140 <commands+0x68>
__warn(const char *file, int line, const char *fmt, ...) {
ffffffffc02004d4:	ec06                	sd	ra,24(sp)
ffffffffc02004d6:	f436                	sd	a3,40(sp)
ffffffffc02004d8:	f83a                	sd	a4,48(sp)
ffffffffc02004da:	e0c2                	sd	a6,64(sp)
ffffffffc02004dc:	e4c6                	sd	a7,72(sp)
    va_start(ap, fmt);
ffffffffc02004de:	e43e                	sd	a5,8(sp)
    cprintf("kernel warning at %s:%d:\n    ", file, line);
ffffffffc02004e0:	cb9ff0ef          	jal	ra,ffffffffc0200198 <cprintf>
    vcprintf(fmt, ap);
ffffffffc02004e4:	65a2                	ld	a1,8(sp)
ffffffffc02004e6:	8522                	mv	a0,s0
ffffffffc02004e8:	c91ff0ef          	jal	ra,ffffffffc0200178 <vcprintf>
    cprintf("\n");
ffffffffc02004ec:	00007517          	auipc	a0,0x7
ffffffffc02004f0:	c7c50513          	addi	a0,a0,-900 # ffffffffc0207168 <default_pmm_manager+0x6f0>
ffffffffc02004f4:	ca5ff0ef          	jal	ra,ffffffffc0200198 <cprintf>
    va_end(ap);
}
ffffffffc02004f8:	60e2                	ld	ra,24(sp)
ffffffffc02004fa:	6442                	ld	s0,16(sp)
ffffffffc02004fc:	6161                	addi	sp,sp,80
ffffffffc02004fe:	8082                	ret

ffffffffc0200500 <clock_init>:
 * clock_init - initialize 8253 clock to interrupt 100 times per second,
 * and then enable IRQ_TIMER.
 * */
void clock_init(void)
{
    set_csr(sie, MIP_STIP);
ffffffffc0200500:	02000793          	li	a5,32
ffffffffc0200504:	1047a7f3          	csrrs	a5,sie,a5
    __asm__ __volatile__("rdtime %0" : "=r"(n));
ffffffffc0200508:	c0102573          	rdtime	a0
    ticks = 0;

    cprintf("++ setup timer interrupts\n");
}

void clock_set_next_event(void) { sbi_set_timer(get_cycles() + timebase); }
ffffffffc020050c:	67e1                	lui	a5,0x18
ffffffffc020050e:	6a078793          	addi	a5,a5,1696 # 186a0 <_binary_obj___user_matrix_out_size+0xbda8>
ffffffffc0200512:	953e                	add	a0,a0,a5
	SBI_CALL_1(SBI_SET_TIMER, stime_value);
ffffffffc0200514:	4581                	li	a1,0
ffffffffc0200516:	4601                	li	a2,0
ffffffffc0200518:	4881                	li	a7,0
ffffffffc020051a:	00000073          	ecall
    cprintf("++ setup timer interrupts\n");
ffffffffc020051e:	00006517          	auipc	a0,0x6
ffffffffc0200522:	c4250513          	addi	a0,a0,-958 # ffffffffc0206160 <commands+0x88>
    ticks = 0;
ffffffffc0200526:	000e0797          	auipc	a5,0xe0
ffffffffc020052a:	cc07bd23          	sd	zero,-806(a5) # ffffffffc02e0200 <ticks>
    cprintf("++ setup timer interrupts\n");
ffffffffc020052e:	b1ad                	j	ffffffffc0200198 <cprintf>

ffffffffc0200530 <clock_set_next_event>:
    __asm__ __volatile__("rdtime %0" : "=r"(n));
ffffffffc0200530:	c0102573          	rdtime	a0
void clock_set_next_event(void) { sbi_set_timer(get_cycles() + timebase); }
ffffffffc0200534:	67e1                	lui	a5,0x18
ffffffffc0200536:	6a078793          	addi	a5,a5,1696 # 186a0 <_binary_obj___user_matrix_out_size+0xbda8>
ffffffffc020053a:	953e                	add	a0,a0,a5
ffffffffc020053c:	4581                	li	a1,0
ffffffffc020053e:	4601                	li	a2,0
ffffffffc0200540:	4881                	li	a7,0
ffffffffc0200542:	00000073          	ecall
ffffffffc0200546:	8082                	ret

ffffffffc0200548 <cons_init>:

/* serial_intr - try to feed input characters from serial port */
void serial_intr(void) {}

/* cons_init - initializes the console devices */
void cons_init(void) {}
ffffffffc0200548:	8082                	ret

ffffffffc020054a <cons_putc>:
#include <assert.h>
#include <atomic.h>

static inline bool __intr_save(void)
{
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc020054a:	100027f3          	csrr	a5,sstatus
ffffffffc020054e:	8b89                	andi	a5,a5,2
	SBI_CALL_1(SBI_CONSOLE_PUTCHAR, ch);
ffffffffc0200550:	0ff57513          	zext.b	a0,a0
ffffffffc0200554:	e799                	bnez	a5,ffffffffc0200562 <cons_putc+0x18>
ffffffffc0200556:	4581                	li	a1,0
ffffffffc0200558:	4601                	li	a2,0
ffffffffc020055a:	4885                	li	a7,1
ffffffffc020055c:	00000073          	ecall
    return 0;
}

static inline void __intr_restore(bool flag)
{
    if (flag)
ffffffffc0200560:	8082                	ret

/* cons_putc - print a single character @c to console devices */
void cons_putc(int c) {
ffffffffc0200562:	1101                	addi	sp,sp,-32
ffffffffc0200564:	ec06                	sd	ra,24(sp)
ffffffffc0200566:	e42a                	sd	a0,8(sp)
        intr_disable();
ffffffffc0200568:	408000ef          	jal	ra,ffffffffc0200970 <intr_disable>
ffffffffc020056c:	6522                	ld	a0,8(sp)
ffffffffc020056e:	4581                	li	a1,0
ffffffffc0200570:	4601                	li	a2,0
ffffffffc0200572:	4885                	li	a7,1
ffffffffc0200574:	00000073          	ecall
    local_intr_save(intr_flag);
    {
        sbi_console_putchar((unsigned char)c);
    }
    local_intr_restore(intr_flag);
}
ffffffffc0200578:	60e2                	ld	ra,24(sp)
ffffffffc020057a:	6105                	addi	sp,sp,32
    {
        intr_enable();
ffffffffc020057c:	a6fd                	j	ffffffffc020096a <intr_enable>

ffffffffc020057e <cons_getc>:
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc020057e:	100027f3          	csrr	a5,sstatus
ffffffffc0200582:	8b89                	andi	a5,a5,2
ffffffffc0200584:	eb89                	bnez	a5,ffffffffc0200596 <cons_getc+0x18>
	return SBI_CALL_0(SBI_CONSOLE_GETCHAR);
ffffffffc0200586:	4501                	li	a0,0
ffffffffc0200588:	4581                	li	a1,0
ffffffffc020058a:	4601                	li	a2,0
ffffffffc020058c:	4889                	li	a7,2
ffffffffc020058e:	00000073          	ecall
ffffffffc0200592:	2501                	sext.w	a0,a0
    {
        c = sbi_console_getchar();
    }
    local_intr_restore(intr_flag);
    return c;
}
ffffffffc0200594:	8082                	ret
int cons_getc(void) {
ffffffffc0200596:	1101                	addi	sp,sp,-32
ffffffffc0200598:	ec06                	sd	ra,24(sp)
        intr_disable();
ffffffffc020059a:	3d6000ef          	jal	ra,ffffffffc0200970 <intr_disable>
ffffffffc020059e:	4501                	li	a0,0
ffffffffc02005a0:	4581                	li	a1,0
ffffffffc02005a2:	4601                	li	a2,0
ffffffffc02005a4:	4889                	li	a7,2
ffffffffc02005a6:	00000073          	ecall
ffffffffc02005aa:	2501                	sext.w	a0,a0
ffffffffc02005ac:	e42a                	sd	a0,8(sp)
        intr_enable();
ffffffffc02005ae:	3bc000ef          	jal	ra,ffffffffc020096a <intr_enable>
}
ffffffffc02005b2:	60e2                	ld	ra,24(sp)
ffffffffc02005b4:	6522                	ld	a0,8(sp)
ffffffffc02005b6:	6105                	addi	sp,sp,32
ffffffffc02005b8:	8082                	ret

ffffffffc02005ba <dtb_init>:

// 保存解析出的系统物理内存信息
static uint64_t memory_base = 0;
static uint64_t memory_size = 0;

void dtb_init(void) {
ffffffffc02005ba:	7119                	addi	sp,sp,-128
    cprintf("DTB Init\n");
ffffffffc02005bc:	00006517          	auipc	a0,0x6
ffffffffc02005c0:	bc450513          	addi	a0,a0,-1084 # ffffffffc0206180 <commands+0xa8>
void dtb_init(void) {
ffffffffc02005c4:	fc86                	sd	ra,120(sp)
ffffffffc02005c6:	f8a2                	sd	s0,112(sp)
ffffffffc02005c8:	e8d2                	sd	s4,80(sp)
ffffffffc02005ca:	f4a6                	sd	s1,104(sp)
ffffffffc02005cc:	f0ca                	sd	s2,96(sp)
ffffffffc02005ce:	ecce                	sd	s3,88(sp)
ffffffffc02005d0:	e4d6                	sd	s5,72(sp)
ffffffffc02005d2:	e0da                	sd	s6,64(sp)
ffffffffc02005d4:	fc5e                	sd	s7,56(sp)
ffffffffc02005d6:	f862                	sd	s8,48(sp)
ffffffffc02005d8:	f466                	sd	s9,40(sp)
ffffffffc02005da:	f06a                	sd	s10,32(sp)
ffffffffc02005dc:	ec6e                	sd	s11,24(sp)
    cprintf("DTB Init\n");
ffffffffc02005de:	bbbff0ef          	jal	ra,ffffffffc0200198 <cprintf>
    cprintf("HartID: %ld\n", boot_hartid);
ffffffffc02005e2:	0000c597          	auipc	a1,0xc
ffffffffc02005e6:	a1e5b583          	ld	a1,-1506(a1) # ffffffffc020c000 <boot_hartid>
ffffffffc02005ea:	00006517          	auipc	a0,0x6
ffffffffc02005ee:	ba650513          	addi	a0,a0,-1114 # ffffffffc0206190 <commands+0xb8>
ffffffffc02005f2:	ba7ff0ef          	jal	ra,ffffffffc0200198 <cprintf>
    cprintf("DTB Address: 0x%lx\n", boot_dtb);
ffffffffc02005f6:	0000c417          	auipc	s0,0xc
ffffffffc02005fa:	a1240413          	addi	s0,s0,-1518 # ffffffffc020c008 <boot_dtb>
ffffffffc02005fe:	600c                	ld	a1,0(s0)
ffffffffc0200600:	00006517          	auipc	a0,0x6
ffffffffc0200604:	ba050513          	addi	a0,a0,-1120 # ffffffffc02061a0 <commands+0xc8>
ffffffffc0200608:	b91ff0ef          	jal	ra,ffffffffc0200198 <cprintf>
    
    if (boot_dtb == 0) {
ffffffffc020060c:	00043a03          	ld	s4,0(s0)
        cprintf("Error: DTB address is null\n");
ffffffffc0200610:	00006517          	auipc	a0,0x6
ffffffffc0200614:	ba850513          	addi	a0,a0,-1112 # ffffffffc02061b8 <commands+0xe0>
    if (boot_dtb == 0) {
ffffffffc0200618:	120a0463          	beqz	s4,ffffffffc0200740 <dtb_init+0x186>
        return;
    }
    
    // 转换为虚拟地址
    uintptr_t dtb_vaddr = boot_dtb + PHYSICAL_MEMORY_OFFSET;
ffffffffc020061c:	57f5                	li	a5,-3
ffffffffc020061e:	07fa                	slli	a5,a5,0x1e
ffffffffc0200620:	00fa0733          	add	a4,s4,a5
    const struct fdt_header *header = (const struct fdt_header *)dtb_vaddr;
    
    // 验证DTB
    uint32_t magic = fdt32_to_cpu(header->magic);
ffffffffc0200624:	431c                	lw	a5,0(a4)
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc0200626:	00ff0637          	lui	a2,0xff0
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc020062a:	6b41                	lui	s6,0x10
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc020062c:	0087d59b          	srliw	a1,a5,0x8
ffffffffc0200630:	0187969b          	slliw	a3,a5,0x18
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc0200634:	0187d51b          	srliw	a0,a5,0x18
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc0200638:	0105959b          	slliw	a1,a1,0x10
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc020063c:	0107d79b          	srliw	a5,a5,0x10
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc0200640:	8df1                	and	a1,a1,a2
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc0200642:	8ec9                	or	a3,a3,a0
ffffffffc0200644:	0087979b          	slliw	a5,a5,0x8
ffffffffc0200648:	1b7d                	addi	s6,s6,-1
ffffffffc020064a:	0167f7b3          	and	a5,a5,s6
ffffffffc020064e:	8dd5                	or	a1,a1,a3
ffffffffc0200650:	8ddd                	or	a1,a1,a5
    if (magic != 0xd00dfeed) {
ffffffffc0200652:	d00e07b7          	lui	a5,0xd00e0
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc0200656:	2581                	sext.w	a1,a1
    if (magic != 0xd00dfeed) {
ffffffffc0200658:	eed78793          	addi	a5,a5,-275 # ffffffffd00dfeed <end+0xfdffc6d>
ffffffffc020065c:	10f59163          	bne	a1,a5,ffffffffc020075e <dtb_init+0x1a4>
        return;
    }
    
    // 提取内存信息
    uint64_t mem_base, mem_size;
    if (extract_memory_info(dtb_vaddr, header, &mem_base, &mem_size) == 0) {
ffffffffc0200660:	471c                	lw	a5,8(a4)
ffffffffc0200662:	4754                	lw	a3,12(a4)
    int in_memory_node = 0;
ffffffffc0200664:	4c81                	li	s9,0
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc0200666:	0087d59b          	srliw	a1,a5,0x8
ffffffffc020066a:	0086d51b          	srliw	a0,a3,0x8
ffffffffc020066e:	0186941b          	slliw	s0,a3,0x18
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc0200672:	0186d89b          	srliw	a7,a3,0x18
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc0200676:	01879a1b          	slliw	s4,a5,0x18
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc020067a:	0187d81b          	srliw	a6,a5,0x18
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc020067e:	0105151b          	slliw	a0,a0,0x10
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc0200682:	0106d69b          	srliw	a3,a3,0x10
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc0200686:	0105959b          	slliw	a1,a1,0x10
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc020068a:	0107d79b          	srliw	a5,a5,0x10
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc020068e:	8d71                	and	a0,a0,a2
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc0200690:	01146433          	or	s0,s0,a7
ffffffffc0200694:	0086969b          	slliw	a3,a3,0x8
ffffffffc0200698:	010a6a33          	or	s4,s4,a6
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc020069c:	8e6d                	and	a2,a2,a1
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc020069e:	0087979b          	slliw	a5,a5,0x8
ffffffffc02006a2:	8c49                	or	s0,s0,a0
ffffffffc02006a4:	0166f6b3          	and	a3,a3,s6
ffffffffc02006a8:	00ca6a33          	or	s4,s4,a2
ffffffffc02006ac:	0167f7b3          	and	a5,a5,s6
ffffffffc02006b0:	8c55                	or	s0,s0,a3
ffffffffc02006b2:	00fa6a33          	or	s4,s4,a5
    const char *strings_base = (const char *)(dtb_vaddr + strings_offset);
ffffffffc02006b6:	1402                	slli	s0,s0,0x20
    const uint32_t *struct_ptr = (const uint32_t *)(dtb_vaddr + struct_offset);
ffffffffc02006b8:	1a02                	slli	s4,s4,0x20
    const char *strings_base = (const char *)(dtb_vaddr + strings_offset);
ffffffffc02006ba:	9001                	srli	s0,s0,0x20
    const uint32_t *struct_ptr = (const uint32_t *)(dtb_vaddr + struct_offset);
ffffffffc02006bc:	020a5a13          	srli	s4,s4,0x20
    const char *strings_base = (const char *)(dtb_vaddr + strings_offset);
ffffffffc02006c0:	943a                	add	s0,s0,a4
    const uint32_t *struct_ptr = (const uint32_t *)(dtb_vaddr + struct_offset);
ffffffffc02006c2:	9a3a                	add	s4,s4,a4
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc02006c4:	00ff0c37          	lui	s8,0xff0
        switch (token) {
ffffffffc02006c8:	4b8d                	li	s7,3
                if (in_memory_node && strcmp(prop_name, "reg") == 0 && prop_len >= 16) {
ffffffffc02006ca:	00006917          	auipc	s2,0x6
ffffffffc02006ce:	b3e90913          	addi	s2,s2,-1218 # ffffffffc0206208 <commands+0x130>
ffffffffc02006d2:	49bd                	li	s3,15
        switch (token) {
ffffffffc02006d4:	4d91                	li	s11,4
ffffffffc02006d6:	4d05                	li	s10,1
                if (strncmp(name, "memory", 6) == 0) {
ffffffffc02006d8:	00006497          	auipc	s1,0x6
ffffffffc02006dc:	b2848493          	addi	s1,s1,-1240 # ffffffffc0206200 <commands+0x128>
        uint32_t token = fdt32_to_cpu(*struct_ptr++);
ffffffffc02006e0:	000a2703          	lw	a4,0(s4)
ffffffffc02006e4:	004a0a93          	addi	s5,s4,4
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc02006e8:	0087569b          	srliw	a3,a4,0x8
ffffffffc02006ec:	0187179b          	slliw	a5,a4,0x18
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc02006f0:	0187561b          	srliw	a2,a4,0x18
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc02006f4:	0106969b          	slliw	a3,a3,0x10
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc02006f8:	0107571b          	srliw	a4,a4,0x10
ffffffffc02006fc:	8fd1                	or	a5,a5,a2
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc02006fe:	0186f6b3          	and	a3,a3,s8
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc0200702:	0087171b          	slliw	a4,a4,0x8
ffffffffc0200706:	8fd5                	or	a5,a5,a3
ffffffffc0200708:	00eb7733          	and	a4,s6,a4
ffffffffc020070c:	8fd9                	or	a5,a5,a4
ffffffffc020070e:	2781                	sext.w	a5,a5
        switch (token) {
ffffffffc0200710:	09778c63          	beq	a5,s7,ffffffffc02007a8 <dtb_init+0x1ee>
ffffffffc0200714:	00fbea63          	bltu	s7,a5,ffffffffc0200728 <dtb_init+0x16e>
ffffffffc0200718:	07a78663          	beq	a5,s10,ffffffffc0200784 <dtb_init+0x1ca>
ffffffffc020071c:	4709                	li	a4,2
ffffffffc020071e:	00e79763          	bne	a5,a4,ffffffffc020072c <dtb_init+0x172>
ffffffffc0200722:	4c81                	li	s9,0
ffffffffc0200724:	8a56                	mv	s4,s5
ffffffffc0200726:	bf6d                	j	ffffffffc02006e0 <dtb_init+0x126>
ffffffffc0200728:	ffb78ee3          	beq	a5,s11,ffffffffc0200724 <dtb_init+0x16a>
        cprintf("  End:  0x%016lx\n", mem_base + mem_size - 1);
        // 保存到全局变量，供 PMM 查询
        memory_base = mem_base;
        memory_size = mem_size;
    } else {
        cprintf("Warning: Could not extract memory info from DTB\n");
ffffffffc020072c:	00006517          	auipc	a0,0x6
ffffffffc0200730:	b5450513          	addi	a0,a0,-1196 # ffffffffc0206280 <commands+0x1a8>
ffffffffc0200734:	a65ff0ef          	jal	ra,ffffffffc0200198 <cprintf>
    }
    cprintf("DTB init completed\n");
ffffffffc0200738:	00006517          	auipc	a0,0x6
ffffffffc020073c:	b8050513          	addi	a0,a0,-1152 # ffffffffc02062b8 <commands+0x1e0>
}
ffffffffc0200740:	7446                	ld	s0,112(sp)
ffffffffc0200742:	70e6                	ld	ra,120(sp)
ffffffffc0200744:	74a6                	ld	s1,104(sp)
ffffffffc0200746:	7906                	ld	s2,96(sp)
ffffffffc0200748:	69e6                	ld	s3,88(sp)
ffffffffc020074a:	6a46                	ld	s4,80(sp)
ffffffffc020074c:	6aa6                	ld	s5,72(sp)
ffffffffc020074e:	6b06                	ld	s6,64(sp)
ffffffffc0200750:	7be2                	ld	s7,56(sp)
ffffffffc0200752:	7c42                	ld	s8,48(sp)
ffffffffc0200754:	7ca2                	ld	s9,40(sp)
ffffffffc0200756:	7d02                	ld	s10,32(sp)
ffffffffc0200758:	6de2                	ld	s11,24(sp)
ffffffffc020075a:	6109                	addi	sp,sp,128
    cprintf("DTB init completed\n");
ffffffffc020075c:	bc35                	j	ffffffffc0200198 <cprintf>
}
ffffffffc020075e:	7446                	ld	s0,112(sp)
ffffffffc0200760:	70e6                	ld	ra,120(sp)
ffffffffc0200762:	74a6                	ld	s1,104(sp)
ffffffffc0200764:	7906                	ld	s2,96(sp)
ffffffffc0200766:	69e6                	ld	s3,88(sp)
ffffffffc0200768:	6a46                	ld	s4,80(sp)
ffffffffc020076a:	6aa6                	ld	s5,72(sp)
ffffffffc020076c:	6b06                	ld	s6,64(sp)
ffffffffc020076e:	7be2                	ld	s7,56(sp)
ffffffffc0200770:	7c42                	ld	s8,48(sp)
ffffffffc0200772:	7ca2                	ld	s9,40(sp)
ffffffffc0200774:	7d02                	ld	s10,32(sp)
ffffffffc0200776:	6de2                	ld	s11,24(sp)
        cprintf("Error: Invalid DTB magic number: 0x%x\n", magic);
ffffffffc0200778:	00006517          	auipc	a0,0x6
ffffffffc020077c:	a6050513          	addi	a0,a0,-1440 # ffffffffc02061d8 <commands+0x100>
}
ffffffffc0200780:	6109                	addi	sp,sp,128
        cprintf("Error: Invalid DTB magic number: 0x%x\n", magic);
ffffffffc0200782:	bc19                	j	ffffffffc0200198 <cprintf>
                int name_len = strlen(name);
ffffffffc0200784:	8556                	mv	a0,s5
ffffffffc0200786:	618050ef          	jal	ra,ffffffffc0205d9e <strlen>
ffffffffc020078a:	8a2a                	mv	s4,a0
                if (strncmp(name, "memory", 6) == 0) {
ffffffffc020078c:	4619                	li	a2,6
ffffffffc020078e:	85a6                	mv	a1,s1
ffffffffc0200790:	8556                	mv	a0,s5
                int name_len = strlen(name);
ffffffffc0200792:	2a01                	sext.w	s4,s4
                if (strncmp(name, "memory", 6) == 0) {
ffffffffc0200794:	670050ef          	jal	ra,ffffffffc0205e04 <strncmp>
ffffffffc0200798:	e111                	bnez	a0,ffffffffc020079c <dtb_init+0x1e2>
                    in_memory_node = 1;
ffffffffc020079a:	4c85                	li	s9,1
                struct_ptr = (const uint32_t *)(((uintptr_t)struct_ptr + name_len + 4) & ~3);
ffffffffc020079c:	0a91                	addi	s5,s5,4
ffffffffc020079e:	9ad2                	add	s5,s5,s4
ffffffffc02007a0:	ffcafa93          	andi	s5,s5,-4
        switch (token) {
ffffffffc02007a4:	8a56                	mv	s4,s5
ffffffffc02007a6:	bf2d                	j	ffffffffc02006e0 <dtb_init+0x126>
                uint32_t prop_len = fdt32_to_cpu(*struct_ptr++);
ffffffffc02007a8:	004a2783          	lw	a5,4(s4)
                uint32_t prop_nameoff = fdt32_to_cpu(*struct_ptr++);
ffffffffc02007ac:	00ca0693          	addi	a3,s4,12
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc02007b0:	0087d71b          	srliw	a4,a5,0x8
ffffffffc02007b4:	01879a9b          	slliw	s5,a5,0x18
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc02007b8:	0187d61b          	srliw	a2,a5,0x18
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc02007bc:	0107171b          	slliw	a4,a4,0x10
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc02007c0:	0107d79b          	srliw	a5,a5,0x10
ffffffffc02007c4:	00caeab3          	or	s5,s5,a2
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc02007c8:	01877733          	and	a4,a4,s8
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc02007cc:	0087979b          	slliw	a5,a5,0x8
ffffffffc02007d0:	00eaeab3          	or	s5,s5,a4
ffffffffc02007d4:	00fb77b3          	and	a5,s6,a5
ffffffffc02007d8:	00faeab3          	or	s5,s5,a5
ffffffffc02007dc:	2a81                	sext.w	s5,s5
                if (in_memory_node && strcmp(prop_name, "reg") == 0 && prop_len >= 16) {
ffffffffc02007de:	000c9c63          	bnez	s9,ffffffffc02007f6 <dtb_init+0x23c>
                struct_ptr = (const uint32_t *)(((uintptr_t)struct_ptr + prop_len + 3) & ~3);
ffffffffc02007e2:	1a82                	slli	s5,s5,0x20
ffffffffc02007e4:	00368793          	addi	a5,a3,3
ffffffffc02007e8:	020ada93          	srli	s5,s5,0x20
ffffffffc02007ec:	9abe                	add	s5,s5,a5
ffffffffc02007ee:	ffcafa93          	andi	s5,s5,-4
        switch (token) {
ffffffffc02007f2:	8a56                	mv	s4,s5
ffffffffc02007f4:	b5f5                	j	ffffffffc02006e0 <dtb_init+0x126>
                uint32_t prop_nameoff = fdt32_to_cpu(*struct_ptr++);
ffffffffc02007f6:	008a2783          	lw	a5,8(s4)
                if (in_memory_node && strcmp(prop_name, "reg") == 0 && prop_len >= 16) {
ffffffffc02007fa:	85ca                	mv	a1,s2
ffffffffc02007fc:	e436                	sd	a3,8(sp)
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc02007fe:	0087d51b          	srliw	a0,a5,0x8
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc0200802:	0187d61b          	srliw	a2,a5,0x18
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc0200806:	0187971b          	slliw	a4,a5,0x18
ffffffffc020080a:	0105151b          	slliw	a0,a0,0x10
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc020080e:	0107d79b          	srliw	a5,a5,0x10
ffffffffc0200812:	8f51                	or	a4,a4,a2
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc0200814:	01857533          	and	a0,a0,s8
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc0200818:	0087979b          	slliw	a5,a5,0x8
ffffffffc020081c:	8d59                	or	a0,a0,a4
ffffffffc020081e:	00fb77b3          	and	a5,s6,a5
ffffffffc0200822:	8d5d                	or	a0,a0,a5
                const char *prop_name = strings_base + prop_nameoff;
ffffffffc0200824:	1502                	slli	a0,a0,0x20
ffffffffc0200826:	9101                	srli	a0,a0,0x20
                if (in_memory_node && strcmp(prop_name, "reg") == 0 && prop_len >= 16) {
ffffffffc0200828:	9522                	add	a0,a0,s0
ffffffffc020082a:	5bc050ef          	jal	ra,ffffffffc0205de6 <strcmp>
ffffffffc020082e:	66a2                	ld	a3,8(sp)
ffffffffc0200830:	f94d                	bnez	a0,ffffffffc02007e2 <dtb_init+0x228>
ffffffffc0200832:	fb59f8e3          	bgeu	s3,s5,ffffffffc02007e2 <dtb_init+0x228>
                    *mem_base = fdt64_to_cpu(reg_data[0]);
ffffffffc0200836:	00ca3783          	ld	a5,12(s4)
                    *mem_size = fdt64_to_cpu(reg_data[1]);
ffffffffc020083a:	014a3703          	ld	a4,20(s4)
        cprintf("Physical Memory from DTB:\n");
ffffffffc020083e:	00006517          	auipc	a0,0x6
ffffffffc0200842:	9d250513          	addi	a0,a0,-1582 # ffffffffc0206210 <commands+0x138>
           fdt32_to_cpu(x >> 32);
ffffffffc0200846:	4207d613          	srai	a2,a5,0x20
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc020084a:	0087d31b          	srliw	t1,a5,0x8
           fdt32_to_cpu(x >> 32);
ffffffffc020084e:	42075593          	srai	a1,a4,0x20
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc0200852:	0187de1b          	srliw	t3,a5,0x18
ffffffffc0200856:	0186581b          	srliw	a6,a2,0x18
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc020085a:	0187941b          	slliw	s0,a5,0x18
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc020085e:	0107d89b          	srliw	a7,a5,0x10
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc0200862:	0187d693          	srli	a3,a5,0x18
ffffffffc0200866:	01861f1b          	slliw	t5,a2,0x18
ffffffffc020086a:	0087579b          	srliw	a5,a4,0x8
ffffffffc020086e:	0103131b          	slliw	t1,t1,0x10
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc0200872:	0106561b          	srliw	a2,a2,0x10
ffffffffc0200876:	010f6f33          	or	t5,t5,a6
ffffffffc020087a:	0187529b          	srliw	t0,a4,0x18
ffffffffc020087e:	0185df9b          	srliw	t6,a1,0x18
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc0200882:	01837333          	and	t1,t1,s8
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc0200886:	01c46433          	or	s0,s0,t3
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc020088a:	0186f6b3          	and	a3,a3,s8
ffffffffc020088e:	01859e1b          	slliw	t3,a1,0x18
ffffffffc0200892:	01871e9b          	slliw	t4,a4,0x18
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc0200896:	0107581b          	srliw	a6,a4,0x10
ffffffffc020089a:	0086161b          	slliw	a2,a2,0x8
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc020089e:	8361                	srli	a4,a4,0x18
ffffffffc02008a0:	0107979b          	slliw	a5,a5,0x10
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc02008a4:	0105d59b          	srliw	a1,a1,0x10
ffffffffc02008a8:	01e6e6b3          	or	a3,a3,t5
ffffffffc02008ac:	00cb7633          	and	a2,s6,a2
ffffffffc02008b0:	0088181b          	slliw	a6,a6,0x8
ffffffffc02008b4:	0085959b          	slliw	a1,a1,0x8
ffffffffc02008b8:	00646433          	or	s0,s0,t1
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc02008bc:	0187f7b3          	and	a5,a5,s8
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc02008c0:	01fe6333          	or	t1,t3,t6
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc02008c4:	01877c33          	and	s8,a4,s8
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc02008c8:	0088989b          	slliw	a7,a7,0x8
ffffffffc02008cc:	011b78b3          	and	a7,s6,a7
ffffffffc02008d0:	005eeeb3          	or	t4,t4,t0
ffffffffc02008d4:	00c6e733          	or	a4,a3,a2
ffffffffc02008d8:	006c6c33          	or	s8,s8,t1
ffffffffc02008dc:	010b76b3          	and	a3,s6,a6
ffffffffc02008e0:	00bb7b33          	and	s6,s6,a1
ffffffffc02008e4:	01d7e7b3          	or	a5,a5,t4
ffffffffc02008e8:	016c6b33          	or	s6,s8,s6
ffffffffc02008ec:	01146433          	or	s0,s0,a7
ffffffffc02008f0:	8fd5                	or	a5,a5,a3
           fdt32_to_cpu(x >> 32);
ffffffffc02008f2:	1702                	slli	a4,a4,0x20
ffffffffc02008f4:	1b02                	slli	s6,s6,0x20
    return ((uint64_t)fdt32_to_cpu(x & 0xffffffff) << 32) | 
ffffffffc02008f6:	1782                	slli	a5,a5,0x20
           fdt32_to_cpu(x >> 32);
ffffffffc02008f8:	9301                	srli	a4,a4,0x20
    return ((uint64_t)fdt32_to_cpu(x & 0xffffffff) << 32) | 
ffffffffc02008fa:	1402                	slli	s0,s0,0x20
           fdt32_to_cpu(x >> 32);
ffffffffc02008fc:	020b5b13          	srli	s6,s6,0x20
    return ((uint64_t)fdt32_to_cpu(x & 0xffffffff) << 32) | 
ffffffffc0200900:	0167eb33          	or	s6,a5,s6
ffffffffc0200904:	8c59                	or	s0,s0,a4
        cprintf("Physical Memory from DTB:\n");
ffffffffc0200906:	893ff0ef          	jal	ra,ffffffffc0200198 <cprintf>
        cprintf("  Base: 0x%016lx\n", mem_base);
ffffffffc020090a:	85a2                	mv	a1,s0
ffffffffc020090c:	00006517          	auipc	a0,0x6
ffffffffc0200910:	92450513          	addi	a0,a0,-1756 # ffffffffc0206230 <commands+0x158>
ffffffffc0200914:	885ff0ef          	jal	ra,ffffffffc0200198 <cprintf>
        cprintf("  Size: 0x%016lx (%ld MB)\n", mem_size, mem_size / (1024 * 1024));
ffffffffc0200918:	014b5613          	srli	a2,s6,0x14
ffffffffc020091c:	85da                	mv	a1,s6
ffffffffc020091e:	00006517          	auipc	a0,0x6
ffffffffc0200922:	92a50513          	addi	a0,a0,-1750 # ffffffffc0206248 <commands+0x170>
ffffffffc0200926:	873ff0ef          	jal	ra,ffffffffc0200198 <cprintf>
        cprintf("  End:  0x%016lx\n", mem_base + mem_size - 1);
ffffffffc020092a:	008b05b3          	add	a1,s6,s0
ffffffffc020092e:	15fd                	addi	a1,a1,-1
ffffffffc0200930:	00006517          	auipc	a0,0x6
ffffffffc0200934:	93850513          	addi	a0,a0,-1736 # ffffffffc0206268 <commands+0x190>
ffffffffc0200938:	861ff0ef          	jal	ra,ffffffffc0200198 <cprintf>
    cprintf("DTB init completed\n");
ffffffffc020093c:	00006517          	auipc	a0,0x6
ffffffffc0200940:	97c50513          	addi	a0,a0,-1668 # ffffffffc02062b8 <commands+0x1e0>
        memory_base = mem_base;
ffffffffc0200944:	000e0797          	auipc	a5,0xe0
ffffffffc0200948:	8c87b223          	sd	s0,-1852(a5) # ffffffffc02e0208 <memory_base>
        memory_size = mem_size;
ffffffffc020094c:	000e0797          	auipc	a5,0xe0
ffffffffc0200950:	8d67b223          	sd	s6,-1852(a5) # ffffffffc02e0210 <memory_size>
    cprintf("DTB init completed\n");
ffffffffc0200954:	b3f5                	j	ffffffffc0200740 <dtb_init+0x186>

ffffffffc0200956 <get_memory_base>:

uint64_t get_memory_base(void) {
    return memory_base;
}
ffffffffc0200956:	000e0517          	auipc	a0,0xe0
ffffffffc020095a:	8b253503          	ld	a0,-1870(a0) # ffffffffc02e0208 <memory_base>
ffffffffc020095e:	8082                	ret

ffffffffc0200960 <get_memory_size>:

uint64_t get_memory_size(void) {
    return memory_size;
}
ffffffffc0200960:	000e0517          	auipc	a0,0xe0
ffffffffc0200964:	8b053503          	ld	a0,-1872(a0) # ffffffffc02e0210 <memory_size>
ffffffffc0200968:	8082                	ret

ffffffffc020096a <intr_enable>:
#include <intr.h>
#include <riscv.h>

/* intr_enable - enable irq interrupt */
void intr_enable(void) { set_csr(sstatus, SSTATUS_SIE); }
ffffffffc020096a:	100167f3          	csrrsi	a5,sstatus,2
ffffffffc020096e:	8082                	ret

ffffffffc0200970 <intr_disable>:

/* intr_disable - disable irq interrupt */
void intr_disable(void) { clear_csr(sstatus, SSTATUS_SIE); }
ffffffffc0200970:	100177f3          	csrrci	a5,sstatus,2
ffffffffc0200974:	8082                	ret

ffffffffc0200976 <pic_init>:
#include <picirq.h>

void pic_enable(unsigned int irq) {}

/* pic_init - initialize the 8259A interrupt controllers */
void pic_init(void) {}
ffffffffc0200976:	8082                	ret

ffffffffc0200978 <idt_init>:
void idt_init(void)
{
    extern void __alltraps(void);
    /* Set sscratch register to 0, indicating to exception vector that we are
     * presently executing in the kernel */
    write_csr(sscratch, 0);
ffffffffc0200978:	14005073          	csrwi	sscratch,0
    /* Set the exception vector address */
    write_csr(stvec, &__alltraps);
ffffffffc020097c:	00000797          	auipc	a5,0x0
ffffffffc0200980:	40078793          	addi	a5,a5,1024 # ffffffffc0200d7c <__alltraps>
ffffffffc0200984:	10579073          	csrw	stvec,a5
    /* Allow kernel to access user memory */
    set_csr(sstatus, SSTATUS_SUM);
ffffffffc0200988:	000407b7          	lui	a5,0x40
ffffffffc020098c:	1007a7f3          	csrrs	a5,sstatus,a5
}
ffffffffc0200990:	8082                	ret

ffffffffc0200992 <trap_in_kernel>:

/* trap_in_kernel - test if trap happened in kernel */
bool trap_in_kernel(struct trapframe *tf)
{
    return (tf->status & SSTATUS_SPP) != 0;
ffffffffc0200992:	10053503          	ld	a0,256(a0)
ffffffffc0200996:	8121                	srli	a0,a0,0x8
}
ffffffffc0200998:	8905                	andi	a0,a0,1
ffffffffc020099a:	8082                	ret

ffffffffc020099c <print_regs>:
    cprintf("  cause    0x%08x\n", tf->cause);
}

void print_regs(struct pushregs *gpr)
{
    cprintf("  zero     0x%08x\n", gpr->zero);
ffffffffc020099c:	610c                	ld	a1,0(a0)
{
ffffffffc020099e:	1141                	addi	sp,sp,-16
ffffffffc02009a0:	e022                	sd	s0,0(sp)
ffffffffc02009a2:	842a                	mv	s0,a0
    cprintf("  zero     0x%08x\n", gpr->zero);
ffffffffc02009a4:	00006517          	auipc	a0,0x6
ffffffffc02009a8:	92c50513          	addi	a0,a0,-1748 # ffffffffc02062d0 <commands+0x1f8>
{
ffffffffc02009ac:	e406                	sd	ra,8(sp)
    cprintf("  zero     0x%08x\n", gpr->zero);
ffffffffc02009ae:	feaff0ef          	jal	ra,ffffffffc0200198 <cprintf>
    cprintf("  ra       0x%08x\n", gpr->ra);
ffffffffc02009b2:	640c                	ld	a1,8(s0)
ffffffffc02009b4:	00006517          	auipc	a0,0x6
ffffffffc02009b8:	93450513          	addi	a0,a0,-1740 # ffffffffc02062e8 <commands+0x210>
ffffffffc02009bc:	fdcff0ef          	jal	ra,ffffffffc0200198 <cprintf>
    cprintf("  sp       0x%08x\n", gpr->sp);
ffffffffc02009c0:	680c                	ld	a1,16(s0)
ffffffffc02009c2:	00006517          	auipc	a0,0x6
ffffffffc02009c6:	93e50513          	addi	a0,a0,-1730 # ffffffffc0206300 <commands+0x228>
ffffffffc02009ca:	fceff0ef          	jal	ra,ffffffffc0200198 <cprintf>
    cprintf("  gp       0x%08x\n", gpr->gp);
ffffffffc02009ce:	6c0c                	ld	a1,24(s0)
ffffffffc02009d0:	00006517          	auipc	a0,0x6
ffffffffc02009d4:	94850513          	addi	a0,a0,-1720 # ffffffffc0206318 <commands+0x240>
ffffffffc02009d8:	fc0ff0ef          	jal	ra,ffffffffc0200198 <cprintf>
    cprintf("  tp       0x%08x\n", gpr->tp);
ffffffffc02009dc:	700c                	ld	a1,32(s0)
ffffffffc02009de:	00006517          	auipc	a0,0x6
ffffffffc02009e2:	95250513          	addi	a0,a0,-1710 # ffffffffc0206330 <commands+0x258>
ffffffffc02009e6:	fb2ff0ef          	jal	ra,ffffffffc0200198 <cprintf>
    cprintf("  t0       0x%08x\n", gpr->t0);
ffffffffc02009ea:	740c                	ld	a1,40(s0)
ffffffffc02009ec:	00006517          	auipc	a0,0x6
ffffffffc02009f0:	95c50513          	addi	a0,a0,-1700 # ffffffffc0206348 <commands+0x270>
ffffffffc02009f4:	fa4ff0ef          	jal	ra,ffffffffc0200198 <cprintf>
    cprintf("  t1       0x%08x\n", gpr->t1);
ffffffffc02009f8:	780c                	ld	a1,48(s0)
ffffffffc02009fa:	00006517          	auipc	a0,0x6
ffffffffc02009fe:	96650513          	addi	a0,a0,-1690 # ffffffffc0206360 <commands+0x288>
ffffffffc0200a02:	f96ff0ef          	jal	ra,ffffffffc0200198 <cprintf>
    cprintf("  t2       0x%08x\n", gpr->t2);
ffffffffc0200a06:	7c0c                	ld	a1,56(s0)
ffffffffc0200a08:	00006517          	auipc	a0,0x6
ffffffffc0200a0c:	97050513          	addi	a0,a0,-1680 # ffffffffc0206378 <commands+0x2a0>
ffffffffc0200a10:	f88ff0ef          	jal	ra,ffffffffc0200198 <cprintf>
    cprintf("  s0       0x%08x\n", gpr->s0);
ffffffffc0200a14:	602c                	ld	a1,64(s0)
ffffffffc0200a16:	00006517          	auipc	a0,0x6
ffffffffc0200a1a:	97a50513          	addi	a0,a0,-1670 # ffffffffc0206390 <commands+0x2b8>
ffffffffc0200a1e:	f7aff0ef          	jal	ra,ffffffffc0200198 <cprintf>
    cprintf("  s1       0x%08x\n", gpr->s1);
ffffffffc0200a22:	642c                	ld	a1,72(s0)
ffffffffc0200a24:	00006517          	auipc	a0,0x6
ffffffffc0200a28:	98450513          	addi	a0,a0,-1660 # ffffffffc02063a8 <commands+0x2d0>
ffffffffc0200a2c:	f6cff0ef          	jal	ra,ffffffffc0200198 <cprintf>
    cprintf("  a0       0x%08x\n", gpr->a0);
ffffffffc0200a30:	682c                	ld	a1,80(s0)
ffffffffc0200a32:	00006517          	auipc	a0,0x6
ffffffffc0200a36:	98e50513          	addi	a0,a0,-1650 # ffffffffc02063c0 <commands+0x2e8>
ffffffffc0200a3a:	f5eff0ef          	jal	ra,ffffffffc0200198 <cprintf>
    cprintf("  a1       0x%08x\n", gpr->a1);
ffffffffc0200a3e:	6c2c                	ld	a1,88(s0)
ffffffffc0200a40:	00006517          	auipc	a0,0x6
ffffffffc0200a44:	99850513          	addi	a0,a0,-1640 # ffffffffc02063d8 <commands+0x300>
ffffffffc0200a48:	f50ff0ef          	jal	ra,ffffffffc0200198 <cprintf>
    cprintf("  a2       0x%08x\n", gpr->a2);
ffffffffc0200a4c:	702c                	ld	a1,96(s0)
ffffffffc0200a4e:	00006517          	auipc	a0,0x6
ffffffffc0200a52:	9a250513          	addi	a0,a0,-1630 # ffffffffc02063f0 <commands+0x318>
ffffffffc0200a56:	f42ff0ef          	jal	ra,ffffffffc0200198 <cprintf>
    cprintf("  a3       0x%08x\n", gpr->a3);
ffffffffc0200a5a:	742c                	ld	a1,104(s0)
ffffffffc0200a5c:	00006517          	auipc	a0,0x6
ffffffffc0200a60:	9ac50513          	addi	a0,a0,-1620 # ffffffffc0206408 <commands+0x330>
ffffffffc0200a64:	f34ff0ef          	jal	ra,ffffffffc0200198 <cprintf>
    cprintf("  a4       0x%08x\n", gpr->a4);
ffffffffc0200a68:	782c                	ld	a1,112(s0)
ffffffffc0200a6a:	00006517          	auipc	a0,0x6
ffffffffc0200a6e:	9b650513          	addi	a0,a0,-1610 # ffffffffc0206420 <commands+0x348>
ffffffffc0200a72:	f26ff0ef          	jal	ra,ffffffffc0200198 <cprintf>
    cprintf("  a5       0x%08x\n", gpr->a5);
ffffffffc0200a76:	7c2c                	ld	a1,120(s0)
ffffffffc0200a78:	00006517          	auipc	a0,0x6
ffffffffc0200a7c:	9c050513          	addi	a0,a0,-1600 # ffffffffc0206438 <commands+0x360>
ffffffffc0200a80:	f18ff0ef          	jal	ra,ffffffffc0200198 <cprintf>
    cprintf("  a6       0x%08x\n", gpr->a6);
ffffffffc0200a84:	604c                	ld	a1,128(s0)
ffffffffc0200a86:	00006517          	auipc	a0,0x6
ffffffffc0200a8a:	9ca50513          	addi	a0,a0,-1590 # ffffffffc0206450 <commands+0x378>
ffffffffc0200a8e:	f0aff0ef          	jal	ra,ffffffffc0200198 <cprintf>
    cprintf("  a7       0x%08x\n", gpr->a7);
ffffffffc0200a92:	644c                	ld	a1,136(s0)
ffffffffc0200a94:	00006517          	auipc	a0,0x6
ffffffffc0200a98:	9d450513          	addi	a0,a0,-1580 # ffffffffc0206468 <commands+0x390>
ffffffffc0200a9c:	efcff0ef          	jal	ra,ffffffffc0200198 <cprintf>
    cprintf("  s2       0x%08x\n", gpr->s2);
ffffffffc0200aa0:	684c                	ld	a1,144(s0)
ffffffffc0200aa2:	00006517          	auipc	a0,0x6
ffffffffc0200aa6:	9de50513          	addi	a0,a0,-1570 # ffffffffc0206480 <commands+0x3a8>
ffffffffc0200aaa:	eeeff0ef          	jal	ra,ffffffffc0200198 <cprintf>
    cprintf("  s3       0x%08x\n", gpr->s3);
ffffffffc0200aae:	6c4c                	ld	a1,152(s0)
ffffffffc0200ab0:	00006517          	auipc	a0,0x6
ffffffffc0200ab4:	9e850513          	addi	a0,a0,-1560 # ffffffffc0206498 <commands+0x3c0>
ffffffffc0200ab8:	ee0ff0ef          	jal	ra,ffffffffc0200198 <cprintf>
    cprintf("  s4       0x%08x\n", gpr->s4);
ffffffffc0200abc:	704c                	ld	a1,160(s0)
ffffffffc0200abe:	00006517          	auipc	a0,0x6
ffffffffc0200ac2:	9f250513          	addi	a0,a0,-1550 # ffffffffc02064b0 <commands+0x3d8>
ffffffffc0200ac6:	ed2ff0ef          	jal	ra,ffffffffc0200198 <cprintf>
    cprintf("  s5       0x%08x\n", gpr->s5);
ffffffffc0200aca:	744c                	ld	a1,168(s0)
ffffffffc0200acc:	00006517          	auipc	a0,0x6
ffffffffc0200ad0:	9fc50513          	addi	a0,a0,-1540 # ffffffffc02064c8 <commands+0x3f0>
ffffffffc0200ad4:	ec4ff0ef          	jal	ra,ffffffffc0200198 <cprintf>
    cprintf("  s6       0x%08x\n", gpr->s6);
ffffffffc0200ad8:	784c                	ld	a1,176(s0)
ffffffffc0200ada:	00006517          	auipc	a0,0x6
ffffffffc0200ade:	a0650513          	addi	a0,a0,-1530 # ffffffffc02064e0 <commands+0x408>
ffffffffc0200ae2:	eb6ff0ef          	jal	ra,ffffffffc0200198 <cprintf>
    cprintf("  s7       0x%08x\n", gpr->s7);
ffffffffc0200ae6:	7c4c                	ld	a1,184(s0)
ffffffffc0200ae8:	00006517          	auipc	a0,0x6
ffffffffc0200aec:	a1050513          	addi	a0,a0,-1520 # ffffffffc02064f8 <commands+0x420>
ffffffffc0200af0:	ea8ff0ef          	jal	ra,ffffffffc0200198 <cprintf>
    cprintf("  s8       0x%08x\n", gpr->s8);
ffffffffc0200af4:	606c                	ld	a1,192(s0)
ffffffffc0200af6:	00006517          	auipc	a0,0x6
ffffffffc0200afa:	a1a50513          	addi	a0,a0,-1510 # ffffffffc0206510 <commands+0x438>
ffffffffc0200afe:	e9aff0ef          	jal	ra,ffffffffc0200198 <cprintf>
    cprintf("  s9       0x%08x\n", gpr->s9);
ffffffffc0200b02:	646c                	ld	a1,200(s0)
ffffffffc0200b04:	00006517          	auipc	a0,0x6
ffffffffc0200b08:	a2450513          	addi	a0,a0,-1500 # ffffffffc0206528 <commands+0x450>
ffffffffc0200b0c:	e8cff0ef          	jal	ra,ffffffffc0200198 <cprintf>
    cprintf("  s10      0x%08x\n", gpr->s10);
ffffffffc0200b10:	686c                	ld	a1,208(s0)
ffffffffc0200b12:	00006517          	auipc	a0,0x6
ffffffffc0200b16:	a2e50513          	addi	a0,a0,-1490 # ffffffffc0206540 <commands+0x468>
ffffffffc0200b1a:	e7eff0ef          	jal	ra,ffffffffc0200198 <cprintf>
    cprintf("  s11      0x%08x\n", gpr->s11);
ffffffffc0200b1e:	6c6c                	ld	a1,216(s0)
ffffffffc0200b20:	00006517          	auipc	a0,0x6
ffffffffc0200b24:	a3850513          	addi	a0,a0,-1480 # ffffffffc0206558 <commands+0x480>
ffffffffc0200b28:	e70ff0ef          	jal	ra,ffffffffc0200198 <cprintf>
    cprintf("  t3       0x%08x\n", gpr->t3);
ffffffffc0200b2c:	706c                	ld	a1,224(s0)
ffffffffc0200b2e:	00006517          	auipc	a0,0x6
ffffffffc0200b32:	a4250513          	addi	a0,a0,-1470 # ffffffffc0206570 <commands+0x498>
ffffffffc0200b36:	e62ff0ef          	jal	ra,ffffffffc0200198 <cprintf>
    cprintf("  t4       0x%08x\n", gpr->t4);
ffffffffc0200b3a:	746c                	ld	a1,232(s0)
ffffffffc0200b3c:	00006517          	auipc	a0,0x6
ffffffffc0200b40:	a4c50513          	addi	a0,a0,-1460 # ffffffffc0206588 <commands+0x4b0>
ffffffffc0200b44:	e54ff0ef          	jal	ra,ffffffffc0200198 <cprintf>
    cprintf("  t5       0x%08x\n", gpr->t5);
ffffffffc0200b48:	786c                	ld	a1,240(s0)
ffffffffc0200b4a:	00006517          	auipc	a0,0x6
ffffffffc0200b4e:	a5650513          	addi	a0,a0,-1450 # ffffffffc02065a0 <commands+0x4c8>
ffffffffc0200b52:	e46ff0ef          	jal	ra,ffffffffc0200198 <cprintf>
    cprintf("  t6       0x%08x\n", gpr->t6);
ffffffffc0200b56:	7c6c                	ld	a1,248(s0)
}
ffffffffc0200b58:	6402                	ld	s0,0(sp)
ffffffffc0200b5a:	60a2                	ld	ra,8(sp)
    cprintf("  t6       0x%08x\n", gpr->t6);
ffffffffc0200b5c:	00006517          	auipc	a0,0x6
ffffffffc0200b60:	a5c50513          	addi	a0,a0,-1444 # ffffffffc02065b8 <commands+0x4e0>
}
ffffffffc0200b64:	0141                	addi	sp,sp,16
    cprintf("  t6       0x%08x\n", gpr->t6);
ffffffffc0200b66:	e32ff06f          	j	ffffffffc0200198 <cprintf>

ffffffffc0200b6a <print_trapframe>:
{
ffffffffc0200b6a:	1141                	addi	sp,sp,-16
ffffffffc0200b6c:	e022                	sd	s0,0(sp)
    cprintf("trapframe at %p\n", tf);
ffffffffc0200b6e:	85aa                	mv	a1,a0
{
ffffffffc0200b70:	842a                	mv	s0,a0
    cprintf("trapframe at %p\n", tf);
ffffffffc0200b72:	00006517          	auipc	a0,0x6
ffffffffc0200b76:	a5e50513          	addi	a0,a0,-1442 # ffffffffc02065d0 <commands+0x4f8>
{
ffffffffc0200b7a:	e406                	sd	ra,8(sp)
    cprintf("trapframe at %p\n", tf);
ffffffffc0200b7c:	e1cff0ef          	jal	ra,ffffffffc0200198 <cprintf>
    print_regs(&tf->gpr);
ffffffffc0200b80:	8522                	mv	a0,s0
ffffffffc0200b82:	e1bff0ef          	jal	ra,ffffffffc020099c <print_regs>
    cprintf("  status   0x%08x\n", tf->status);
ffffffffc0200b86:	10043583          	ld	a1,256(s0)
ffffffffc0200b8a:	00006517          	auipc	a0,0x6
ffffffffc0200b8e:	a5e50513          	addi	a0,a0,-1442 # ffffffffc02065e8 <commands+0x510>
ffffffffc0200b92:	e06ff0ef          	jal	ra,ffffffffc0200198 <cprintf>
    cprintf("  epc      0x%08x\n", tf->epc);
ffffffffc0200b96:	10843583          	ld	a1,264(s0)
ffffffffc0200b9a:	00006517          	auipc	a0,0x6
ffffffffc0200b9e:	a6650513          	addi	a0,a0,-1434 # ffffffffc0206600 <commands+0x528>
ffffffffc0200ba2:	df6ff0ef          	jal	ra,ffffffffc0200198 <cprintf>
    cprintf("  tval 0x%08x\n", tf->tval);
ffffffffc0200ba6:	11043583          	ld	a1,272(s0)
ffffffffc0200baa:	00006517          	auipc	a0,0x6
ffffffffc0200bae:	a6e50513          	addi	a0,a0,-1426 # ffffffffc0206618 <commands+0x540>
ffffffffc0200bb2:	de6ff0ef          	jal	ra,ffffffffc0200198 <cprintf>
    cprintf("  cause    0x%08x\n", tf->cause);
ffffffffc0200bb6:	11843583          	ld	a1,280(s0)
}
ffffffffc0200bba:	6402                	ld	s0,0(sp)
ffffffffc0200bbc:	60a2                	ld	ra,8(sp)
    cprintf("  cause    0x%08x\n", tf->cause);
ffffffffc0200bbe:	00006517          	auipc	a0,0x6
ffffffffc0200bc2:	a6a50513          	addi	a0,a0,-1430 # ffffffffc0206628 <commands+0x550>
}
ffffffffc0200bc6:	0141                	addi	sp,sp,16
    cprintf("  cause    0x%08x\n", tf->cause);
ffffffffc0200bc8:	dd0ff06f          	j	ffffffffc0200198 <cprintf>

ffffffffc0200bcc <interrupt_handler>:

//lab6 function1-2 YOUR CODE update interrupt_handler
// 2513447
void interrupt_handler(struct trapframe *tf)
{
    uintptr_t cause = tf->cause & ~((uintptr_t)1 << (sizeof(tf->cause) * 8 - 1));
ffffffffc0200bcc:	11853683          	ld	a3,280(a0)
    switch (cause)
ffffffffc0200bd0:	4785                	li	a5,1
    uintptr_t cause = tf->cause & ~((uintptr_t)1 << (sizeof(tf->cause) * 8 - 1));
ffffffffc0200bd2:	0686                	slli	a3,a3,0x1
ffffffffc0200bd4:	8285                	srli	a3,a3,0x1
    switch (cause)
ffffffffc0200bd6:	02f68c63          	beq	a3,a5,ffffffffc0200c0e <interrupt_handler+0x42>
{
ffffffffc0200bda:	1101                	addi	sp,sp,-32
ffffffffc0200bdc:	ec06                	sd	ra,24(sp)
    switch (cause)
ffffffffc0200bde:	4795                	li	a5,5
ffffffffc0200be0:	02f69a63          	bne	a3,a5,ffffffffc0200c14 <interrupt_handler+0x48>
    {
    case IRQ_S_TIMER:
        clock_set_next_event();
ffffffffc0200be4:	94dff0ef          	jal	ra,ffffffffc0200530 <clock_set_next_event>
        ticks++;
ffffffffc0200be8:	000df717          	auipc	a4,0xdf
ffffffffc0200bec:	61870713          	addi	a4,a4,1560 # ffffffffc02e0200 <ticks>
ffffffffc0200bf0:	631c                	ld	a5,0(a4)
        if (current != NULL)
ffffffffc0200bf2:	000df517          	auipc	a0,0xdf
ffffffffc0200bf6:	65e53503          	ld	a0,1630(a0) # ffffffffc02e0250 <current>
        ticks++;
ffffffffc0200bfa:	0785                	addi	a5,a5,1
ffffffffc0200bfc:	e31c                	sd	a5,0(a4)
        if (current != NULL)
ffffffffc0200bfe:	c509                	beqz	a0,ffffffffc0200c08 <interrupt_handler+0x3c>
        break;
    default:
        print_trapframe(tf);
        panic("unhandled interrupt: %lu", (unsigned long)cause);
    }
}
ffffffffc0200c00:	60e2                	ld	ra,24(sp)
ffffffffc0200c02:	6105                	addi	sp,sp,32
            sched_class_proc_tick(current);
ffffffffc0200c04:	1850406f          	j	ffffffffc0205588 <sched_class_proc_tick>
}
ffffffffc0200c08:	60e2                	ld	ra,24(sp)
ffffffffc0200c0a:	6105                	addi	sp,sp,32
ffffffffc0200c0c:	8082                	ret
        clear_csr(sip, MIP_SSIP);
ffffffffc0200c0e:	144177f3          	csrrci	a5,sip,2
        break;
ffffffffc0200c12:	8082                	ret
ffffffffc0200c14:	e436                	sd	a3,8(sp)
        print_trapframe(tf);
ffffffffc0200c16:	f55ff0ef          	jal	ra,ffffffffc0200b6a <print_trapframe>
        panic("unhandled interrupt: %lu", (unsigned long)cause);
ffffffffc0200c1a:	66a2                	ld	a3,8(sp)
ffffffffc0200c1c:	00006617          	auipc	a2,0x6
ffffffffc0200c20:	a2460613          	addi	a2,a2,-1500 # ffffffffc0206640 <commands+0x568>
ffffffffc0200c24:	07600593          	li	a1,118
ffffffffc0200c28:	00006517          	auipc	a0,0x6
ffffffffc0200c2c:	a3850513          	addi	a0,a0,-1480 # ffffffffc0206660 <commands+0x588>
ffffffffc0200c30:	825ff0ef          	jal	ra,ffffffffc0200454 <__panic>

ffffffffc0200c34 <exception_handler>:
//lab5 请补充你在lab5中的代码
extern char kernel_execve_trap[] __attribute__((weak));

void exception_handler(struct trapframe *tf)
{
    switch (tf->cause)
ffffffffc0200c34:	11853783          	ld	a5,280(a0)
{
ffffffffc0200c38:	1141                	addi	sp,sp,-16
ffffffffc0200c3a:	e022                	sd	s0,0(sp)
ffffffffc0200c3c:	e406                	sd	ra,8(sp)
    switch (tf->cause)
ffffffffc0200c3e:	470d                	li	a4,3
{
ffffffffc0200c40:	842a                	mv	s0,a0
    switch (tf->cause)
ffffffffc0200c42:	02e78963          	beq	a5,a4,ffffffffc0200c74 <exception_handler+0x40>
ffffffffc0200c46:	4721                	li	a4,8
ffffffffc0200c48:	02e79b63          	bne	a5,a4,ffffffffc0200c7e <exception_handler+0x4a>
    return (tf->status & SSTATUS_SPP) != 0;
ffffffffc0200c4c:	10053783          	ld	a5,256(a0)
ffffffffc0200c50:	1007f793          	andi	a5,a5,256
    {
    case CAUSE_USER_ECALL:
        if (!trap_in_kernel(tf) && current != NULL)
ffffffffc0200c54:	e78d                	bnez	a5,ffffffffc0200c7e <exception_handler+0x4a>
ffffffffc0200c56:	000df797          	auipc	a5,0xdf
ffffffffc0200c5a:	5fa7b783          	ld	a5,1530(a5) # ffffffffc02e0250 <current>
ffffffffc0200c5e:	c385                	beqz	a5,ffffffffc0200c7e <exception_handler+0x4a>
        {
            tf->epc += 4;
ffffffffc0200c60:	10853783          	ld	a5,264(a0)
ffffffffc0200c64:	0791                	addi	a5,a5,4
        // Only an explicitly exported Lab5 kernel exec breakpoint is valid.
        if (trap_in_kernel(tf) && current != NULL && current->mm == NULL &&
            kernel_execve_trap != NULL &&
            tf->epc == (uintptr_t)kernel_execve_trap && tf->gpr.a0 == SYS_exec)
        {
            tf->epc += 4;
ffffffffc0200c66:	10f43423          	sd	a5,264(s0)
        return;
    }
    panic("unrecoverable kernel exception: cause=%lu epc=0x%lx tval=0x%lx",
          (unsigned long)tf->cause, (unsigned long)tf->epc,
          (unsigned long)tf->tval);
}
ffffffffc0200c6a:	6402                	ld	s0,0(sp)
ffffffffc0200c6c:	60a2                	ld	ra,8(sp)
ffffffffc0200c6e:	0141                	addi	sp,sp,16
            syscall();
ffffffffc0200c70:	4d90406f          	j	ffffffffc0205948 <syscall>
    return (tf->status & SSTATUS_SPP) != 0;
ffffffffc0200c74:	10053783          	ld	a5,256(a0)
ffffffffc0200c78:	1007f793          	andi	a5,a5,256
        if (trap_in_kernel(tf) && current != NULL && current->mm == NULL &&
ffffffffc0200c7c:	e785                	bnez	a5,ffffffffc0200ca4 <exception_handler+0x70>
    print_trapframe(tf);
ffffffffc0200c7e:	8522                	mv	a0,s0
ffffffffc0200c80:	eebff0ef          	jal	ra,ffffffffc0200b6a <print_trapframe>
    return (tf->status & SSTATUS_SPP) != 0;
ffffffffc0200c84:	10043783          	ld	a5,256(s0)
ffffffffc0200c88:	1007f793          	andi	a5,a5,256
    if (!trap_in_kernel(tf) && current != NULL)
ffffffffc0200c8c:	e3a9                	bnez	a5,ffffffffc0200cce <exception_handler+0x9a>
ffffffffc0200c8e:	000df797          	auipc	a5,0xdf
ffffffffc0200c92:	5c27b783          	ld	a5,1474(a5) # ffffffffc02e0250 <current>
ffffffffc0200c96:	cf85                	beqz	a5,ffffffffc0200cce <exception_handler+0x9a>
}
ffffffffc0200c98:	6402                	ld	s0,0(sp)
ffffffffc0200c9a:	60a2                	ld	ra,8(sp)
        do_exit(-E_KILLED);
ffffffffc0200c9c:	555d                	li	a0,-9
}
ffffffffc0200c9e:	0141                	addi	sp,sp,16
        do_exit(-E_KILLED);
ffffffffc0200ca0:	7f20306f          	j	ffffffffc0204492 <do_exit>
        if (trap_in_kernel(tf) && current != NULL && current->mm == NULL &&
ffffffffc0200ca4:	000df797          	auipc	a5,0xdf
ffffffffc0200ca8:	5ac7b783          	ld	a5,1452(a5) # ffffffffc02e0250 <current>
ffffffffc0200cac:	dbe9                	beqz	a5,ffffffffc0200c7e <exception_handler+0x4a>
ffffffffc0200cae:	779c                	ld	a5,40(a5)
ffffffffc0200cb0:	f7f9                	bnez	a5,ffffffffc0200c7e <exception_handler+0x4a>
ffffffffc0200cb2:	00000793          	li	a5,0
ffffffffc0200cb6:	d7e1                	beqz	a5,ffffffffc0200c7e <exception_handler+0x4a>
            tf->epc == (uintptr_t)kernel_execve_trap && tf->gpr.a0 == SYS_exec)
ffffffffc0200cb8:	10853703          	ld	a4,264(a0)
            kernel_execve_trap != NULL &&
ffffffffc0200cbc:	fcf711e3          	bne	a4,a5,ffffffffc0200c7e <exception_handler+0x4a>
            tf->epc == (uintptr_t)kernel_execve_trap && tf->gpr.a0 == SYS_exec)
ffffffffc0200cc0:	6938                	ld	a4,80(a0)
ffffffffc0200cc2:	4791                	li	a5,4
ffffffffc0200cc4:	faf71de3          	bne	a4,a5,ffffffffc0200c7e <exception_handler+0x4a>
            tf->epc += 4;
ffffffffc0200cc8:	00400793          	li	a5,4
ffffffffc0200ccc:	bf69                	j	ffffffffc0200c66 <exception_handler+0x32>
    panic("unrecoverable kernel exception: cause=%lu epc=0x%lx tval=0x%lx",
ffffffffc0200cce:	11043783          	ld	a5,272(s0)
ffffffffc0200cd2:	10843703          	ld	a4,264(s0)
ffffffffc0200cd6:	11843683          	ld	a3,280(s0)
ffffffffc0200cda:	00006617          	auipc	a2,0x6
ffffffffc0200cde:	99e60613          	addi	a2,a2,-1634 # ffffffffc0206678 <commands+0x5a0>
ffffffffc0200ce2:	0a200593          	li	a1,162
ffffffffc0200ce6:	00006517          	auipc	a0,0x6
ffffffffc0200cea:	97a50513          	addi	a0,a0,-1670 # ffffffffc0206660 <commands+0x588>
ffffffffc0200cee:	f66ff0ef          	jal	ra,ffffffffc0200454 <__panic>

ffffffffc0200cf2 <trap>:
 * trap - handles or dispatches an exception/interrupt. if and when trap() returns,
 * the code in kern/trap/trapentry.S restores the old CPU state saved in the
 * trapframe and then uses the iret instruction to return from the exception.
 * */
void trap(struct trapframe *tf)
{
ffffffffc0200cf2:	1101                	addi	sp,sp,-32
ffffffffc0200cf4:	e822                	sd	s0,16(sp)
    // dispatch based on what type of trap occurred
    //    cputs("some trap");
    if (current == NULL)
ffffffffc0200cf6:	000df417          	auipc	s0,0xdf
ffffffffc0200cfa:	55a40413          	addi	s0,s0,1370 # ffffffffc02e0250 <current>
ffffffffc0200cfe:	6018                	ld	a4,0(s0)
{
ffffffffc0200d00:	ec06                	sd	ra,24(sp)
ffffffffc0200d02:	e426                	sd	s1,8(sp)
ffffffffc0200d04:	e04a                	sd	s2,0(sp)
    if ((intptr_t)tf->cause < 0)
ffffffffc0200d06:	11853683          	ld	a3,280(a0)
    if (current == NULL)
ffffffffc0200d0a:	cf1d                	beqz	a4,ffffffffc0200d48 <trap+0x56>
    return (tf->status & SSTATUS_SPP) != 0;
ffffffffc0200d0c:	10053483          	ld	s1,256(a0)
    {
        trap_dispatch(tf);
    }
    else
    {
        struct trapframe *otf = current->tf;
ffffffffc0200d10:	0a073903          	ld	s2,160(a4)
        current->tf = tf;
ffffffffc0200d14:	f348                	sd	a0,160(a4)
    return (tf->status & SSTATUS_SPP) != 0;
ffffffffc0200d16:	1004f493          	andi	s1,s1,256
    if ((intptr_t)tf->cause < 0)
ffffffffc0200d1a:	0206c463          	bltz	a3,ffffffffc0200d42 <trap+0x50>
        exception_handler(tf);
ffffffffc0200d1e:	f17ff0ef          	jal	ra,ffffffffc0200c34 <exception_handler>

        bool in_kernel = trap_in_kernel(tf);

        trap_dispatch(tf);

        current->tf = otf;
ffffffffc0200d22:	601c                	ld	a5,0(s0)
ffffffffc0200d24:	0b27b023          	sd	s2,160(a5)
        if (!in_kernel)
ffffffffc0200d28:	e499                	bnez	s1,ffffffffc0200d36 <trap+0x44>
        {
            if (current->flags & PF_EXITING)
ffffffffc0200d2a:	0b07a703          	lw	a4,176(a5)
ffffffffc0200d2e:	8b05                	andi	a4,a4,1
ffffffffc0200d30:	e329                	bnez	a4,ffffffffc0200d72 <trap+0x80>
            {
                do_exit(-E_KILLED);
            }
            if (current->need_resched)
ffffffffc0200d32:	6f9c                	ld	a5,24(a5)
ffffffffc0200d34:	eb85                	bnez	a5,ffffffffc0200d64 <trap+0x72>
            {
                schedule();
            }
        }
    }
}
ffffffffc0200d36:	60e2                	ld	ra,24(sp)
ffffffffc0200d38:	6442                	ld	s0,16(sp)
ffffffffc0200d3a:	64a2                	ld	s1,8(sp)
ffffffffc0200d3c:	6902                	ld	s2,0(sp)
ffffffffc0200d3e:	6105                	addi	sp,sp,32
ffffffffc0200d40:	8082                	ret
        interrupt_handler(tf);
ffffffffc0200d42:	e8bff0ef          	jal	ra,ffffffffc0200bcc <interrupt_handler>
ffffffffc0200d46:	bff1                	j	ffffffffc0200d22 <trap+0x30>
    if ((intptr_t)tf->cause < 0)
ffffffffc0200d48:	0006c863          	bltz	a3,ffffffffc0200d58 <trap+0x66>
}
ffffffffc0200d4c:	6442                	ld	s0,16(sp)
ffffffffc0200d4e:	60e2                	ld	ra,24(sp)
ffffffffc0200d50:	64a2                	ld	s1,8(sp)
ffffffffc0200d52:	6902                	ld	s2,0(sp)
ffffffffc0200d54:	6105                	addi	sp,sp,32
        exception_handler(tf);
ffffffffc0200d56:	bdf9                	j	ffffffffc0200c34 <exception_handler>
}
ffffffffc0200d58:	6442                	ld	s0,16(sp)
ffffffffc0200d5a:	60e2                	ld	ra,24(sp)
ffffffffc0200d5c:	64a2                	ld	s1,8(sp)
ffffffffc0200d5e:	6902                	ld	s2,0(sp)
ffffffffc0200d60:	6105                	addi	sp,sp,32
        interrupt_handler(tf);
ffffffffc0200d62:	b5ad                	j	ffffffffc0200bcc <interrupt_handler>
}
ffffffffc0200d64:	6442                	ld	s0,16(sp)
ffffffffc0200d66:	60e2                	ld	ra,24(sp)
ffffffffc0200d68:	64a2                	ld	s1,8(sp)
ffffffffc0200d6a:	6902                	ld	s2,0(sp)
ffffffffc0200d6c:	6105                	addi	sp,sp,32
                schedule();
ffffffffc0200d6e:	1470406f          	j	ffffffffc02056b4 <schedule>
                do_exit(-E_KILLED);
ffffffffc0200d72:	555d                	li	a0,-9
ffffffffc0200d74:	71e030ef          	jal	ra,ffffffffc0204492 <do_exit>
            if (current->need_resched)
ffffffffc0200d78:	601c                	ld	a5,0(s0)
ffffffffc0200d7a:	bf65                	j	ffffffffc0200d32 <trap+0x40>

ffffffffc0200d7c <__alltraps>:
    LOAD x2, 2*REGBYTES(sp)
    .endm

    .globl __alltraps
__alltraps:
    SAVE_ALL
ffffffffc0200d7c:	14011173          	csrrw	sp,sscratch,sp
ffffffffc0200d80:	00011463          	bnez	sp,ffffffffc0200d88 <__alltraps+0xc>
ffffffffc0200d84:	14002173          	csrr	sp,sscratch
ffffffffc0200d88:	712d                	addi	sp,sp,-288
ffffffffc0200d8a:	e002                	sd	zero,0(sp)
ffffffffc0200d8c:	e406                	sd	ra,8(sp)
ffffffffc0200d8e:	ec0e                	sd	gp,24(sp)
ffffffffc0200d90:	f012                	sd	tp,32(sp)
ffffffffc0200d92:	f416                	sd	t0,40(sp)
ffffffffc0200d94:	f81a                	sd	t1,48(sp)
ffffffffc0200d96:	fc1e                	sd	t2,56(sp)
ffffffffc0200d98:	e0a2                	sd	s0,64(sp)
ffffffffc0200d9a:	e4a6                	sd	s1,72(sp)
ffffffffc0200d9c:	e8aa                	sd	a0,80(sp)
ffffffffc0200d9e:	ecae                	sd	a1,88(sp)
ffffffffc0200da0:	f0b2                	sd	a2,96(sp)
ffffffffc0200da2:	f4b6                	sd	a3,104(sp)
ffffffffc0200da4:	f8ba                	sd	a4,112(sp)
ffffffffc0200da6:	fcbe                	sd	a5,120(sp)
ffffffffc0200da8:	e142                	sd	a6,128(sp)
ffffffffc0200daa:	e546                	sd	a7,136(sp)
ffffffffc0200dac:	e94a                	sd	s2,144(sp)
ffffffffc0200dae:	ed4e                	sd	s3,152(sp)
ffffffffc0200db0:	f152                	sd	s4,160(sp)
ffffffffc0200db2:	f556                	sd	s5,168(sp)
ffffffffc0200db4:	f95a                	sd	s6,176(sp)
ffffffffc0200db6:	fd5e                	sd	s7,184(sp)
ffffffffc0200db8:	e1e2                	sd	s8,192(sp)
ffffffffc0200dba:	e5e6                	sd	s9,200(sp)
ffffffffc0200dbc:	e9ea                	sd	s10,208(sp)
ffffffffc0200dbe:	edee                	sd	s11,216(sp)
ffffffffc0200dc0:	f1f2                	sd	t3,224(sp)
ffffffffc0200dc2:	f5f6                	sd	t4,232(sp)
ffffffffc0200dc4:	f9fa                	sd	t5,240(sp)
ffffffffc0200dc6:	fdfe                	sd	t6,248(sp)
ffffffffc0200dc8:	14001473          	csrrw	s0,sscratch,zero
ffffffffc0200dcc:	100024f3          	csrr	s1,sstatus
ffffffffc0200dd0:	14102973          	csrr	s2,sepc
ffffffffc0200dd4:	143029f3          	csrr	s3,stval
ffffffffc0200dd8:	14202a73          	csrr	s4,scause
ffffffffc0200ddc:	e822                	sd	s0,16(sp)
ffffffffc0200dde:	e226                	sd	s1,256(sp)
ffffffffc0200de0:	e64a                	sd	s2,264(sp)
ffffffffc0200de2:	ea4e                	sd	s3,272(sp)
ffffffffc0200de4:	ee52                	sd	s4,280(sp)

    #lab3:填写你在lab3中完成的代码
    move a0, sp
ffffffffc0200de6:	850a                	mv	a0,sp
    jal trap
ffffffffc0200de8:	f0bff0ef          	jal	ra,ffffffffc0200cf2 <trap>

ffffffffc0200dec <__trapret>:
    # sp should be the same as before "jal trap"

    .globl __trapret
__trapret:
    RESTORE_ALL
ffffffffc0200dec:	6492                	ld	s1,256(sp)
ffffffffc0200dee:	6932                	ld	s2,264(sp)
ffffffffc0200df0:	10049073          	csrw	sstatus,s1
ffffffffc0200df4:	14191073          	csrw	sepc,s2
ffffffffc0200df8:	14001073          	csrw	sscratch,zero
ffffffffc0200dfc:	1004f413          	andi	s0,s1,256
ffffffffc0200e00:	e401                	bnez	s0,ffffffffc0200e08 <__trapret+0x1c>
ffffffffc0200e02:	1200                	addi	s0,sp,288
ffffffffc0200e04:	14041073          	csrw	sscratch,s0
ffffffffc0200e08:	60a2                	ld	ra,8(sp)
ffffffffc0200e0a:	61e2                	ld	gp,24(sp)
ffffffffc0200e0c:	7202                	ld	tp,32(sp)
ffffffffc0200e0e:	72a2                	ld	t0,40(sp)
ffffffffc0200e10:	7342                	ld	t1,48(sp)
ffffffffc0200e12:	73e2                	ld	t2,56(sp)
ffffffffc0200e14:	6406                	ld	s0,64(sp)
ffffffffc0200e16:	64a6                	ld	s1,72(sp)
ffffffffc0200e18:	6546                	ld	a0,80(sp)
ffffffffc0200e1a:	65e6                	ld	a1,88(sp)
ffffffffc0200e1c:	7606                	ld	a2,96(sp)
ffffffffc0200e1e:	76a6                	ld	a3,104(sp)
ffffffffc0200e20:	7746                	ld	a4,112(sp)
ffffffffc0200e22:	77e6                	ld	a5,120(sp)
ffffffffc0200e24:	680a                	ld	a6,128(sp)
ffffffffc0200e26:	68aa                	ld	a7,136(sp)
ffffffffc0200e28:	694a                	ld	s2,144(sp)
ffffffffc0200e2a:	69ea                	ld	s3,152(sp)
ffffffffc0200e2c:	7a0a                	ld	s4,160(sp)
ffffffffc0200e2e:	7aaa                	ld	s5,168(sp)
ffffffffc0200e30:	7b4a                	ld	s6,176(sp)
ffffffffc0200e32:	7bea                	ld	s7,184(sp)
ffffffffc0200e34:	6c0e                	ld	s8,192(sp)
ffffffffc0200e36:	6cae                	ld	s9,200(sp)
ffffffffc0200e38:	6d4e                	ld	s10,208(sp)
ffffffffc0200e3a:	6dee                	ld	s11,216(sp)
ffffffffc0200e3c:	7e0e                	ld	t3,224(sp)
ffffffffc0200e3e:	7eae                	ld	t4,232(sp)
ffffffffc0200e40:	7f4e                	ld	t5,240(sp)
ffffffffc0200e42:	7fee                	ld	t6,248(sp)
ffffffffc0200e44:	6142                	ld	sp,16(sp)
    # return from supervisor call
    sret
ffffffffc0200e46:	10200073          	sret

ffffffffc0200e4a <forkrets>:
 
    .globl forkrets
forkrets:
    # set stack to this new process's trapframe
    move sp, a0
ffffffffc0200e4a:	812a                	mv	sp,a0
    j __trapret
ffffffffc0200e4c:	b745                	j	ffffffffc0200dec <__trapret>

ffffffffc0200e4e <default_init>:
 * list_init - initialize a new entry
 * @elm:        new entry to be initialized
 * */
static inline void
list_init(list_entry_t *elm) {
    elm->prev = elm->next = elm;
ffffffffc0200e4e:	000db797          	auipc	a5,0xdb
ffffffffc0200e52:	34278793          	addi	a5,a5,834 # ffffffffc02dc190 <free_area>
ffffffffc0200e56:	e79c                	sd	a5,8(a5)
ffffffffc0200e58:	e39c                	sd	a5,0(a5)

//刚开机，没有进行任何分配：空闲链表清空，空闲页数归零
static void
default_init(void) {
    list_init(&free_list);
    nr_free = 0;
ffffffffc0200e5a:	0007a823          	sw	zero,16(a5)
}
ffffffffc0200e5e:	8082                	ret

ffffffffc0200e60 <default_nr_free_pages>:

//返回全局变量nr_free（number of free pages
static size_t
default_nr_free_pages(void) {
    return nr_free;
}
ffffffffc0200e60:	000db517          	auipc	a0,0xdb
ffffffffc0200e64:	34056503          	lwu	a0,832(a0) # ffffffffc02dc1a0 <free_area+0x10>
ffffffffc0200e68:	8082                	ret

ffffffffc0200e6a <default_check>:

// LAB2: below code is used to check the first fit allocation algorithm (your EXERCISE 1)
// NOTICE: You SHOULD NOT CHANGE basic_check, default_check functions!
static void
default_check(void)
{
ffffffffc0200e6a:	715d                	addi	sp,sp,-80
ffffffffc0200e6c:	e0a2                	sd	s0,64(sp)
 * list_next - get the next entry
 * @listelm:    the list head
 **/
static inline list_entry_t *
list_next(list_entry_t *listelm) {
    return listelm->next;
ffffffffc0200e6e:	000db417          	auipc	s0,0xdb
ffffffffc0200e72:	32240413          	addi	s0,s0,802 # ffffffffc02dc190 <free_area>
ffffffffc0200e76:	641c                	ld	a5,8(s0)
ffffffffc0200e78:	e486                	sd	ra,72(sp)
ffffffffc0200e7a:	fc26                	sd	s1,56(sp)
ffffffffc0200e7c:	f84a                	sd	s2,48(sp)
ffffffffc0200e7e:	f44e                	sd	s3,40(sp)
ffffffffc0200e80:	f052                	sd	s4,32(sp)
ffffffffc0200e82:	ec56                	sd	s5,24(sp)
ffffffffc0200e84:	e85a                	sd	s6,16(sp)
ffffffffc0200e86:	e45e                	sd	s7,8(sp)
ffffffffc0200e88:	e062                	sd	s8,0(sp)
    int count = 0, total = 0;
    list_entry_t *le = &free_list;
    while ((le = list_next(le)) != &free_list)
ffffffffc0200e8a:	2a878d63          	beq	a5,s0,ffffffffc0201144 <default_check+0x2da>
    int count = 0, total = 0;
ffffffffc0200e8e:	4481                	li	s1,0
ffffffffc0200e90:	4901                	li	s2,0
 * test_bit - Determine whether a bit is set
 * @nr:     the bit to test
 * @addr:   the address to count from
 * */
static inline bool test_bit(int nr, volatile void *addr) {
    return (((*(volatile unsigned long *)addr) >> nr) & 1);
ffffffffc0200e92:	ff07b703          	ld	a4,-16(a5)
    {
        struct Page *p = le2page(le, page_link);
        assert(PageProperty(p));
ffffffffc0200e96:	8b09                	andi	a4,a4,2
ffffffffc0200e98:	2a070a63          	beqz	a4,ffffffffc020114c <default_check+0x2e2>
        count++, total += p->property;
ffffffffc0200e9c:	ff87a703          	lw	a4,-8(a5)
ffffffffc0200ea0:	679c                	ld	a5,8(a5)
ffffffffc0200ea2:	2905                	addiw	s2,s2,1
ffffffffc0200ea4:	9cb9                	addw	s1,s1,a4
    while ((le = list_next(le)) != &free_list)
ffffffffc0200ea6:	fe8796e3          	bne	a5,s0,ffffffffc0200e92 <default_check+0x28>
    }
    assert(total == nr_free_pages());
ffffffffc0200eaa:	89a6                	mv	s3,s1
ffffffffc0200eac:	7ad000ef          	jal	ra,ffffffffc0201e58 <nr_free_pages>
ffffffffc0200eb0:	6f351e63          	bne	a0,s3,ffffffffc02015ac <default_check+0x742>
    assert((p0 = alloc_page()) != NULL);
ffffffffc0200eb4:	4505                	li	a0,1
ffffffffc0200eb6:	725000ef          	jal	ra,ffffffffc0201dda <alloc_pages>
ffffffffc0200eba:	8aaa                	mv	s5,a0
ffffffffc0200ebc:	42050863          	beqz	a0,ffffffffc02012ec <default_check+0x482>
    assert((p1 = alloc_page()) != NULL);
ffffffffc0200ec0:	4505                	li	a0,1
ffffffffc0200ec2:	719000ef          	jal	ra,ffffffffc0201dda <alloc_pages>
ffffffffc0200ec6:	89aa                	mv	s3,a0
ffffffffc0200ec8:	70050263          	beqz	a0,ffffffffc02015cc <default_check+0x762>
    assert((p2 = alloc_page()) != NULL);
ffffffffc0200ecc:	4505                	li	a0,1
ffffffffc0200ece:	70d000ef          	jal	ra,ffffffffc0201dda <alloc_pages>
ffffffffc0200ed2:	8a2a                	mv	s4,a0
ffffffffc0200ed4:	48050c63          	beqz	a0,ffffffffc020136c <default_check+0x502>
    assert(p0 != p1 && p0 != p2 && p1 != p2);
ffffffffc0200ed8:	293a8a63          	beq	s5,s3,ffffffffc020116c <default_check+0x302>
ffffffffc0200edc:	28aa8863          	beq	s5,a0,ffffffffc020116c <default_check+0x302>
ffffffffc0200ee0:	28a98663          	beq	s3,a0,ffffffffc020116c <default_check+0x302>
    assert(page_ref(p0) == 0 && page_ref(p1) == 0 && page_ref(p2) == 0);
ffffffffc0200ee4:	000aa783          	lw	a5,0(s5)
ffffffffc0200ee8:	2a079263          	bnez	a5,ffffffffc020118c <default_check+0x322>
ffffffffc0200eec:	0009a783          	lw	a5,0(s3)
ffffffffc0200ef0:	28079e63          	bnez	a5,ffffffffc020118c <default_check+0x322>
ffffffffc0200ef4:	411c                	lw	a5,0(a0)
ffffffffc0200ef6:	28079b63          	bnez	a5,ffffffffc020118c <default_check+0x322>
extern uint_t va_pa_offset;

static inline ppn_t
page2ppn(struct Page *page)
{
    return page - pages + nbase;
ffffffffc0200efa:	000df797          	auipc	a5,0xdf
ffffffffc0200efe:	33e7b783          	ld	a5,830(a5) # ffffffffc02e0238 <pages>
ffffffffc0200f02:	40fa8733          	sub	a4,s5,a5
ffffffffc0200f06:	00007617          	auipc	a2,0x7
ffffffffc0200f0a:	7e263603          	ld	a2,2018(a2) # ffffffffc02086e8 <nbase>
ffffffffc0200f0e:	8719                	srai	a4,a4,0x6
ffffffffc0200f10:	9732                	add	a4,a4,a2
    assert(page2pa(p0) < npage * PGSIZE);
ffffffffc0200f12:	000df697          	auipc	a3,0xdf
ffffffffc0200f16:	31e6b683          	ld	a3,798(a3) # ffffffffc02e0230 <npage>
ffffffffc0200f1a:	06b2                	slli	a3,a3,0xc
}

static inline uintptr_t
page2pa(struct Page *page)
{
    return page2ppn(page) << PGSHIFT;
ffffffffc0200f1c:	0732                	slli	a4,a4,0xc
ffffffffc0200f1e:	28d77763          	bgeu	a4,a3,ffffffffc02011ac <default_check+0x342>
    return page - pages + nbase;
ffffffffc0200f22:	40f98733          	sub	a4,s3,a5
ffffffffc0200f26:	8719                	srai	a4,a4,0x6
ffffffffc0200f28:	9732                	add	a4,a4,a2
    return page2ppn(page) << PGSHIFT;
ffffffffc0200f2a:	0732                	slli	a4,a4,0xc
    assert(page2pa(p1) < npage * PGSIZE);
ffffffffc0200f2c:	4cd77063          	bgeu	a4,a3,ffffffffc02013ec <default_check+0x582>
    return page - pages + nbase;
ffffffffc0200f30:	40f507b3          	sub	a5,a0,a5
ffffffffc0200f34:	8799                	srai	a5,a5,0x6
ffffffffc0200f36:	97b2                	add	a5,a5,a2
    return page2ppn(page) << PGSHIFT;
ffffffffc0200f38:	07b2                	slli	a5,a5,0xc
    assert(page2pa(p2) < npage * PGSIZE);
ffffffffc0200f3a:	30d7f963          	bgeu	a5,a3,ffffffffc020124c <default_check+0x3e2>
    assert(alloc_page() == NULL);
ffffffffc0200f3e:	4505                	li	a0,1
    list_entry_t free_list_store = free_list;
ffffffffc0200f40:	00043c03          	ld	s8,0(s0)
ffffffffc0200f44:	00843b83          	ld	s7,8(s0)
    unsigned int nr_free_store = nr_free;
ffffffffc0200f48:	01042b03          	lw	s6,16(s0)
    elm->prev = elm->next = elm;
ffffffffc0200f4c:	e400                	sd	s0,8(s0)
ffffffffc0200f4e:	e000                	sd	s0,0(s0)
    nr_free = 0;
ffffffffc0200f50:	000db797          	auipc	a5,0xdb
ffffffffc0200f54:	2407a823          	sw	zero,592(a5) # ffffffffc02dc1a0 <free_area+0x10>
    assert(alloc_page() == NULL);
ffffffffc0200f58:	683000ef          	jal	ra,ffffffffc0201dda <alloc_pages>
ffffffffc0200f5c:	2c051863          	bnez	a0,ffffffffc020122c <default_check+0x3c2>
    free_page(p0);
ffffffffc0200f60:	4585                	li	a1,1
ffffffffc0200f62:	8556                	mv	a0,s5
ffffffffc0200f64:	6b5000ef          	jal	ra,ffffffffc0201e18 <free_pages>
    free_page(p1);
ffffffffc0200f68:	4585                	li	a1,1
ffffffffc0200f6a:	854e                	mv	a0,s3
ffffffffc0200f6c:	6ad000ef          	jal	ra,ffffffffc0201e18 <free_pages>
    free_page(p2);
ffffffffc0200f70:	4585                	li	a1,1
ffffffffc0200f72:	8552                	mv	a0,s4
ffffffffc0200f74:	6a5000ef          	jal	ra,ffffffffc0201e18 <free_pages>
    assert(nr_free == 3);
ffffffffc0200f78:	4818                	lw	a4,16(s0)
ffffffffc0200f7a:	478d                	li	a5,3
ffffffffc0200f7c:	28f71863          	bne	a4,a5,ffffffffc020120c <default_check+0x3a2>
    assert((p0 = alloc_page()) != NULL);
ffffffffc0200f80:	4505                	li	a0,1
ffffffffc0200f82:	659000ef          	jal	ra,ffffffffc0201dda <alloc_pages>
ffffffffc0200f86:	89aa                	mv	s3,a0
ffffffffc0200f88:	26050263          	beqz	a0,ffffffffc02011ec <default_check+0x382>
    assert((p1 = alloc_page()) != NULL);
ffffffffc0200f8c:	4505                	li	a0,1
ffffffffc0200f8e:	64d000ef          	jal	ra,ffffffffc0201dda <alloc_pages>
ffffffffc0200f92:	8aaa                	mv	s5,a0
ffffffffc0200f94:	3a050c63          	beqz	a0,ffffffffc020134c <default_check+0x4e2>
    assert((p2 = alloc_page()) != NULL);
ffffffffc0200f98:	4505                	li	a0,1
ffffffffc0200f9a:	641000ef          	jal	ra,ffffffffc0201dda <alloc_pages>
ffffffffc0200f9e:	8a2a                	mv	s4,a0
ffffffffc0200fa0:	38050663          	beqz	a0,ffffffffc020132c <default_check+0x4c2>
    assert(alloc_page() == NULL);
ffffffffc0200fa4:	4505                	li	a0,1
ffffffffc0200fa6:	635000ef          	jal	ra,ffffffffc0201dda <alloc_pages>
ffffffffc0200faa:	36051163          	bnez	a0,ffffffffc020130c <default_check+0x4a2>
    free_page(p0);
ffffffffc0200fae:	4585                	li	a1,1
ffffffffc0200fb0:	854e                	mv	a0,s3
ffffffffc0200fb2:	667000ef          	jal	ra,ffffffffc0201e18 <free_pages>
    assert(!list_empty(&free_list));
ffffffffc0200fb6:	641c                	ld	a5,8(s0)
ffffffffc0200fb8:	20878a63          	beq	a5,s0,ffffffffc02011cc <default_check+0x362>
    assert((p = alloc_page()) == p0);
ffffffffc0200fbc:	4505                	li	a0,1
ffffffffc0200fbe:	61d000ef          	jal	ra,ffffffffc0201dda <alloc_pages>
ffffffffc0200fc2:	30a99563          	bne	s3,a0,ffffffffc02012cc <default_check+0x462>
    assert(alloc_page() == NULL);
ffffffffc0200fc6:	4505                	li	a0,1
ffffffffc0200fc8:	613000ef          	jal	ra,ffffffffc0201dda <alloc_pages>
ffffffffc0200fcc:	2e051063          	bnez	a0,ffffffffc02012ac <default_check+0x442>
    assert(nr_free == 0);
ffffffffc0200fd0:	481c                	lw	a5,16(s0)
ffffffffc0200fd2:	2a079d63          	bnez	a5,ffffffffc020128c <default_check+0x422>
    free_page(p);
ffffffffc0200fd6:	854e                	mv	a0,s3
ffffffffc0200fd8:	4585                	li	a1,1
    free_list = free_list_store;
ffffffffc0200fda:	01843023          	sd	s8,0(s0)
ffffffffc0200fde:	01743423          	sd	s7,8(s0)
    nr_free = nr_free_store;
ffffffffc0200fe2:	01642823          	sw	s6,16(s0)
    free_page(p);
ffffffffc0200fe6:	633000ef          	jal	ra,ffffffffc0201e18 <free_pages>
    free_page(p1);
ffffffffc0200fea:	4585                	li	a1,1
ffffffffc0200fec:	8556                	mv	a0,s5
ffffffffc0200fee:	62b000ef          	jal	ra,ffffffffc0201e18 <free_pages>
    free_page(p2);
ffffffffc0200ff2:	4585                	li	a1,1
ffffffffc0200ff4:	8552                	mv	a0,s4
ffffffffc0200ff6:	623000ef          	jal	ra,ffffffffc0201e18 <free_pages>

    basic_check();

    struct Page *p0 = alloc_pages(5), *p1, *p2;
ffffffffc0200ffa:	4515                	li	a0,5
ffffffffc0200ffc:	5df000ef          	jal	ra,ffffffffc0201dda <alloc_pages>
ffffffffc0201000:	89aa                	mv	s3,a0
    assert(p0 != NULL);
ffffffffc0201002:	26050563          	beqz	a0,ffffffffc020126c <default_check+0x402>
ffffffffc0201006:	651c                	ld	a5,8(a0)
ffffffffc0201008:	8385                	srli	a5,a5,0x1
ffffffffc020100a:	8b85                	andi	a5,a5,1
    assert(!PageProperty(p0));
ffffffffc020100c:	54079063          	bnez	a5,ffffffffc020154c <default_check+0x6e2>

    list_entry_t free_list_store = free_list;
    list_init(&free_list);
    assert(list_empty(&free_list));
    assert(alloc_page() == NULL);
ffffffffc0201010:	4505                	li	a0,1
    list_entry_t free_list_store = free_list;
ffffffffc0201012:	00043b03          	ld	s6,0(s0)
ffffffffc0201016:	00843a83          	ld	s5,8(s0)
ffffffffc020101a:	e000                	sd	s0,0(s0)
ffffffffc020101c:	e400                	sd	s0,8(s0)
    assert(alloc_page() == NULL);
ffffffffc020101e:	5bd000ef          	jal	ra,ffffffffc0201dda <alloc_pages>
ffffffffc0201022:	50051563          	bnez	a0,ffffffffc020152c <default_check+0x6c2>

    unsigned int nr_free_store = nr_free;
    nr_free = 0;

    free_pages(p0 + 2, 3);
ffffffffc0201026:	08098a13          	addi	s4,s3,128
ffffffffc020102a:	8552                	mv	a0,s4
ffffffffc020102c:	458d                	li	a1,3
    unsigned int nr_free_store = nr_free;
ffffffffc020102e:	01042b83          	lw	s7,16(s0)
    nr_free = 0;
ffffffffc0201032:	000db797          	auipc	a5,0xdb
ffffffffc0201036:	1607a723          	sw	zero,366(a5) # ffffffffc02dc1a0 <free_area+0x10>
    free_pages(p0 + 2, 3);
ffffffffc020103a:	5df000ef          	jal	ra,ffffffffc0201e18 <free_pages>
    assert(alloc_pages(4) == NULL);
ffffffffc020103e:	4511                	li	a0,4
ffffffffc0201040:	59b000ef          	jal	ra,ffffffffc0201dda <alloc_pages>
ffffffffc0201044:	4c051463          	bnez	a0,ffffffffc020150c <default_check+0x6a2>
ffffffffc0201048:	0889b783          	ld	a5,136(s3)
ffffffffc020104c:	8385                	srli	a5,a5,0x1
ffffffffc020104e:	8b85                	andi	a5,a5,1
    assert(PageProperty(p0 + 2) && p0[2].property == 3);
ffffffffc0201050:	48078e63          	beqz	a5,ffffffffc02014ec <default_check+0x682>
ffffffffc0201054:	0909a703          	lw	a4,144(s3)
ffffffffc0201058:	478d                	li	a5,3
ffffffffc020105a:	48f71963          	bne	a4,a5,ffffffffc02014ec <default_check+0x682>
    assert((p1 = alloc_pages(3)) != NULL);
ffffffffc020105e:	450d                	li	a0,3
ffffffffc0201060:	57b000ef          	jal	ra,ffffffffc0201dda <alloc_pages>
ffffffffc0201064:	8c2a                	mv	s8,a0
ffffffffc0201066:	46050363          	beqz	a0,ffffffffc02014cc <default_check+0x662>
    assert(alloc_page() == NULL);
ffffffffc020106a:	4505                	li	a0,1
ffffffffc020106c:	56f000ef          	jal	ra,ffffffffc0201dda <alloc_pages>
ffffffffc0201070:	42051e63          	bnez	a0,ffffffffc02014ac <default_check+0x642>
    assert(p0 + 2 == p1);
ffffffffc0201074:	418a1c63          	bne	s4,s8,ffffffffc020148c <default_check+0x622>

    p2 = p0 + 1;
    free_page(p0);
ffffffffc0201078:	4585                	li	a1,1
ffffffffc020107a:	854e                	mv	a0,s3
ffffffffc020107c:	59d000ef          	jal	ra,ffffffffc0201e18 <free_pages>
    free_pages(p1, 3);
ffffffffc0201080:	458d                	li	a1,3
ffffffffc0201082:	8552                	mv	a0,s4
ffffffffc0201084:	595000ef          	jal	ra,ffffffffc0201e18 <free_pages>
ffffffffc0201088:	0089b783          	ld	a5,8(s3)
    p2 = p0 + 1;
ffffffffc020108c:	04098c13          	addi	s8,s3,64
ffffffffc0201090:	8385                	srli	a5,a5,0x1
ffffffffc0201092:	8b85                	andi	a5,a5,1
    assert(PageProperty(p0) && p0->property == 1);
ffffffffc0201094:	3c078c63          	beqz	a5,ffffffffc020146c <default_check+0x602>
ffffffffc0201098:	0109a703          	lw	a4,16(s3)
ffffffffc020109c:	4785                	li	a5,1
ffffffffc020109e:	3cf71763          	bne	a4,a5,ffffffffc020146c <default_check+0x602>
ffffffffc02010a2:	008a3783          	ld	a5,8(s4)
ffffffffc02010a6:	8385                	srli	a5,a5,0x1
ffffffffc02010a8:	8b85                	andi	a5,a5,1
    assert(PageProperty(p1) && p1->property == 3);
ffffffffc02010aa:	3a078163          	beqz	a5,ffffffffc020144c <default_check+0x5e2>
ffffffffc02010ae:	010a2703          	lw	a4,16(s4)
ffffffffc02010b2:	478d                	li	a5,3
ffffffffc02010b4:	38f71c63          	bne	a4,a5,ffffffffc020144c <default_check+0x5e2>

    assert((p0 = alloc_page()) == p2 - 1);
ffffffffc02010b8:	4505                	li	a0,1
ffffffffc02010ba:	521000ef          	jal	ra,ffffffffc0201dda <alloc_pages>
ffffffffc02010be:	36a99763          	bne	s3,a0,ffffffffc020142c <default_check+0x5c2>
    free_page(p0);
ffffffffc02010c2:	4585                	li	a1,1
ffffffffc02010c4:	555000ef          	jal	ra,ffffffffc0201e18 <free_pages>
    assert((p0 = alloc_pages(2)) == p2 + 1);
ffffffffc02010c8:	4509                	li	a0,2
ffffffffc02010ca:	511000ef          	jal	ra,ffffffffc0201dda <alloc_pages>
ffffffffc02010ce:	32aa1f63          	bne	s4,a0,ffffffffc020140c <default_check+0x5a2>

    free_pages(p0, 2);
ffffffffc02010d2:	4589                	li	a1,2
ffffffffc02010d4:	545000ef          	jal	ra,ffffffffc0201e18 <free_pages>
    free_page(p2);
ffffffffc02010d8:	4585                	li	a1,1
ffffffffc02010da:	8562                	mv	a0,s8
ffffffffc02010dc:	53d000ef          	jal	ra,ffffffffc0201e18 <free_pages>

    assert((p0 = alloc_pages(5)) != NULL);
ffffffffc02010e0:	4515                	li	a0,5
ffffffffc02010e2:	4f9000ef          	jal	ra,ffffffffc0201dda <alloc_pages>
ffffffffc02010e6:	89aa                	mv	s3,a0
ffffffffc02010e8:	48050263          	beqz	a0,ffffffffc020156c <default_check+0x702>
    assert(alloc_page() == NULL);
ffffffffc02010ec:	4505                	li	a0,1
ffffffffc02010ee:	4ed000ef          	jal	ra,ffffffffc0201dda <alloc_pages>
ffffffffc02010f2:	2c051d63          	bnez	a0,ffffffffc02013cc <default_check+0x562>

    assert(nr_free == 0);
ffffffffc02010f6:	481c                	lw	a5,16(s0)
ffffffffc02010f8:	2a079a63          	bnez	a5,ffffffffc02013ac <default_check+0x542>
    nr_free = nr_free_store;

    free_list = free_list_store;
    free_pages(p0, 5);
ffffffffc02010fc:	4595                	li	a1,5
ffffffffc02010fe:	854e                	mv	a0,s3
    nr_free = nr_free_store;
ffffffffc0201100:	01742823          	sw	s7,16(s0)
    free_list = free_list_store;
ffffffffc0201104:	01643023          	sd	s6,0(s0)
ffffffffc0201108:	01543423          	sd	s5,8(s0)
    free_pages(p0, 5);
ffffffffc020110c:	50d000ef          	jal	ra,ffffffffc0201e18 <free_pages>
    return listelm->next;
ffffffffc0201110:	641c                	ld	a5,8(s0)

    le = &free_list;
    while ((le = list_next(le)) != &free_list)
ffffffffc0201112:	00878963          	beq	a5,s0,ffffffffc0201124 <default_check+0x2ba>
    {
        struct Page *p = le2page(le, page_link);
        count--, total -= p->property;
ffffffffc0201116:	ff87a703          	lw	a4,-8(a5)
ffffffffc020111a:	679c                	ld	a5,8(a5)
ffffffffc020111c:	397d                	addiw	s2,s2,-1
ffffffffc020111e:	9c99                	subw	s1,s1,a4
    while ((le = list_next(le)) != &free_list)
ffffffffc0201120:	fe879be3          	bne	a5,s0,ffffffffc0201116 <default_check+0x2ac>
    }
    assert(count == 0);
ffffffffc0201124:	26091463          	bnez	s2,ffffffffc020138c <default_check+0x522>
    assert(total == 0);
ffffffffc0201128:	46049263          	bnez	s1,ffffffffc020158c <default_check+0x722>
}
ffffffffc020112c:	60a6                	ld	ra,72(sp)
ffffffffc020112e:	6406                	ld	s0,64(sp)
ffffffffc0201130:	74e2                	ld	s1,56(sp)
ffffffffc0201132:	7942                	ld	s2,48(sp)
ffffffffc0201134:	79a2                	ld	s3,40(sp)
ffffffffc0201136:	7a02                	ld	s4,32(sp)
ffffffffc0201138:	6ae2                	ld	s5,24(sp)
ffffffffc020113a:	6b42                	ld	s6,16(sp)
ffffffffc020113c:	6ba2                	ld	s7,8(sp)
ffffffffc020113e:	6c02                	ld	s8,0(sp)
ffffffffc0201140:	6161                	addi	sp,sp,80
ffffffffc0201142:	8082                	ret
    while ((le = list_next(le)) != &free_list)
ffffffffc0201144:	4981                	li	s3,0
    int count = 0, total = 0;
ffffffffc0201146:	4481                	li	s1,0
ffffffffc0201148:	4901                	li	s2,0
ffffffffc020114a:	b38d                	j	ffffffffc0200eac <default_check+0x42>
        assert(PageProperty(p));
ffffffffc020114c:	00005697          	auipc	a3,0x5
ffffffffc0201150:	56c68693          	addi	a3,a3,1388 # ffffffffc02066b8 <commands+0x5e0>
ffffffffc0201154:	00005617          	auipc	a2,0x5
ffffffffc0201158:	57460613          	addi	a2,a2,1396 # ffffffffc02066c8 <commands+0x5f0>
ffffffffc020115c:	0ef00593          	li	a1,239
ffffffffc0201160:	00005517          	auipc	a0,0x5
ffffffffc0201164:	58050513          	addi	a0,a0,1408 # ffffffffc02066e0 <commands+0x608>
ffffffffc0201168:	aecff0ef          	jal	ra,ffffffffc0200454 <__panic>
    assert(p0 != p1 && p0 != p2 && p1 != p2);
ffffffffc020116c:	00005697          	auipc	a3,0x5
ffffffffc0201170:	60c68693          	addi	a3,a3,1548 # ffffffffc0206778 <commands+0x6a0>
ffffffffc0201174:	00005617          	auipc	a2,0x5
ffffffffc0201178:	55460613          	addi	a2,a2,1364 # ffffffffc02066c8 <commands+0x5f0>
ffffffffc020117c:	0ba00593          	li	a1,186
ffffffffc0201180:	00005517          	auipc	a0,0x5
ffffffffc0201184:	56050513          	addi	a0,a0,1376 # ffffffffc02066e0 <commands+0x608>
ffffffffc0201188:	accff0ef          	jal	ra,ffffffffc0200454 <__panic>
    assert(page_ref(p0) == 0 && page_ref(p1) == 0 && page_ref(p2) == 0);
ffffffffc020118c:	00005697          	auipc	a3,0x5
ffffffffc0201190:	61468693          	addi	a3,a3,1556 # ffffffffc02067a0 <commands+0x6c8>
ffffffffc0201194:	00005617          	auipc	a2,0x5
ffffffffc0201198:	53460613          	addi	a2,a2,1332 # ffffffffc02066c8 <commands+0x5f0>
ffffffffc020119c:	0bb00593          	li	a1,187
ffffffffc02011a0:	00005517          	auipc	a0,0x5
ffffffffc02011a4:	54050513          	addi	a0,a0,1344 # ffffffffc02066e0 <commands+0x608>
ffffffffc02011a8:	aacff0ef          	jal	ra,ffffffffc0200454 <__panic>
    assert(page2pa(p0) < npage * PGSIZE);
ffffffffc02011ac:	00005697          	auipc	a3,0x5
ffffffffc02011b0:	63468693          	addi	a3,a3,1588 # ffffffffc02067e0 <commands+0x708>
ffffffffc02011b4:	00005617          	auipc	a2,0x5
ffffffffc02011b8:	51460613          	addi	a2,a2,1300 # ffffffffc02066c8 <commands+0x5f0>
ffffffffc02011bc:	0bd00593          	li	a1,189
ffffffffc02011c0:	00005517          	auipc	a0,0x5
ffffffffc02011c4:	52050513          	addi	a0,a0,1312 # ffffffffc02066e0 <commands+0x608>
ffffffffc02011c8:	a8cff0ef          	jal	ra,ffffffffc0200454 <__panic>
    assert(!list_empty(&free_list));
ffffffffc02011cc:	00005697          	auipc	a3,0x5
ffffffffc02011d0:	69c68693          	addi	a3,a3,1692 # ffffffffc0206868 <commands+0x790>
ffffffffc02011d4:	00005617          	auipc	a2,0x5
ffffffffc02011d8:	4f460613          	addi	a2,a2,1268 # ffffffffc02066c8 <commands+0x5f0>
ffffffffc02011dc:	0d600593          	li	a1,214
ffffffffc02011e0:	00005517          	auipc	a0,0x5
ffffffffc02011e4:	50050513          	addi	a0,a0,1280 # ffffffffc02066e0 <commands+0x608>
ffffffffc02011e8:	a6cff0ef          	jal	ra,ffffffffc0200454 <__panic>
    assert((p0 = alloc_page()) != NULL);
ffffffffc02011ec:	00005697          	auipc	a3,0x5
ffffffffc02011f0:	52c68693          	addi	a3,a3,1324 # ffffffffc0206718 <commands+0x640>
ffffffffc02011f4:	00005617          	auipc	a2,0x5
ffffffffc02011f8:	4d460613          	addi	a2,a2,1236 # ffffffffc02066c8 <commands+0x5f0>
ffffffffc02011fc:	0cf00593          	li	a1,207
ffffffffc0201200:	00005517          	auipc	a0,0x5
ffffffffc0201204:	4e050513          	addi	a0,a0,1248 # ffffffffc02066e0 <commands+0x608>
ffffffffc0201208:	a4cff0ef          	jal	ra,ffffffffc0200454 <__panic>
    assert(nr_free == 3);
ffffffffc020120c:	00005697          	auipc	a3,0x5
ffffffffc0201210:	64c68693          	addi	a3,a3,1612 # ffffffffc0206858 <commands+0x780>
ffffffffc0201214:	00005617          	auipc	a2,0x5
ffffffffc0201218:	4b460613          	addi	a2,a2,1204 # ffffffffc02066c8 <commands+0x5f0>
ffffffffc020121c:	0cd00593          	li	a1,205
ffffffffc0201220:	00005517          	auipc	a0,0x5
ffffffffc0201224:	4c050513          	addi	a0,a0,1216 # ffffffffc02066e0 <commands+0x608>
ffffffffc0201228:	a2cff0ef          	jal	ra,ffffffffc0200454 <__panic>
    assert(alloc_page() == NULL);
ffffffffc020122c:	00005697          	auipc	a3,0x5
ffffffffc0201230:	61468693          	addi	a3,a3,1556 # ffffffffc0206840 <commands+0x768>
ffffffffc0201234:	00005617          	auipc	a2,0x5
ffffffffc0201238:	49460613          	addi	a2,a2,1172 # ffffffffc02066c8 <commands+0x5f0>
ffffffffc020123c:	0c800593          	li	a1,200
ffffffffc0201240:	00005517          	auipc	a0,0x5
ffffffffc0201244:	4a050513          	addi	a0,a0,1184 # ffffffffc02066e0 <commands+0x608>
ffffffffc0201248:	a0cff0ef          	jal	ra,ffffffffc0200454 <__panic>
    assert(page2pa(p2) < npage * PGSIZE);
ffffffffc020124c:	00005697          	auipc	a3,0x5
ffffffffc0201250:	5d468693          	addi	a3,a3,1492 # ffffffffc0206820 <commands+0x748>
ffffffffc0201254:	00005617          	auipc	a2,0x5
ffffffffc0201258:	47460613          	addi	a2,a2,1140 # ffffffffc02066c8 <commands+0x5f0>
ffffffffc020125c:	0bf00593          	li	a1,191
ffffffffc0201260:	00005517          	auipc	a0,0x5
ffffffffc0201264:	48050513          	addi	a0,a0,1152 # ffffffffc02066e0 <commands+0x608>
ffffffffc0201268:	9ecff0ef          	jal	ra,ffffffffc0200454 <__panic>
    assert(p0 != NULL);
ffffffffc020126c:	00005697          	auipc	a3,0x5
ffffffffc0201270:	64468693          	addi	a3,a3,1604 # ffffffffc02068b0 <commands+0x7d8>
ffffffffc0201274:	00005617          	auipc	a2,0x5
ffffffffc0201278:	45460613          	addi	a2,a2,1108 # ffffffffc02066c8 <commands+0x5f0>
ffffffffc020127c:	0f700593          	li	a1,247
ffffffffc0201280:	00005517          	auipc	a0,0x5
ffffffffc0201284:	46050513          	addi	a0,a0,1120 # ffffffffc02066e0 <commands+0x608>
ffffffffc0201288:	9ccff0ef          	jal	ra,ffffffffc0200454 <__panic>
    assert(nr_free == 0);
ffffffffc020128c:	00005697          	auipc	a3,0x5
ffffffffc0201290:	61468693          	addi	a3,a3,1556 # ffffffffc02068a0 <commands+0x7c8>
ffffffffc0201294:	00005617          	auipc	a2,0x5
ffffffffc0201298:	43460613          	addi	a2,a2,1076 # ffffffffc02066c8 <commands+0x5f0>
ffffffffc020129c:	0dc00593          	li	a1,220
ffffffffc02012a0:	00005517          	auipc	a0,0x5
ffffffffc02012a4:	44050513          	addi	a0,a0,1088 # ffffffffc02066e0 <commands+0x608>
ffffffffc02012a8:	9acff0ef          	jal	ra,ffffffffc0200454 <__panic>
    assert(alloc_page() == NULL);
ffffffffc02012ac:	00005697          	auipc	a3,0x5
ffffffffc02012b0:	59468693          	addi	a3,a3,1428 # ffffffffc0206840 <commands+0x768>
ffffffffc02012b4:	00005617          	auipc	a2,0x5
ffffffffc02012b8:	41460613          	addi	a2,a2,1044 # ffffffffc02066c8 <commands+0x5f0>
ffffffffc02012bc:	0da00593          	li	a1,218
ffffffffc02012c0:	00005517          	auipc	a0,0x5
ffffffffc02012c4:	42050513          	addi	a0,a0,1056 # ffffffffc02066e0 <commands+0x608>
ffffffffc02012c8:	98cff0ef          	jal	ra,ffffffffc0200454 <__panic>
    assert((p = alloc_page()) == p0);
ffffffffc02012cc:	00005697          	auipc	a3,0x5
ffffffffc02012d0:	5b468693          	addi	a3,a3,1460 # ffffffffc0206880 <commands+0x7a8>
ffffffffc02012d4:	00005617          	auipc	a2,0x5
ffffffffc02012d8:	3f460613          	addi	a2,a2,1012 # ffffffffc02066c8 <commands+0x5f0>
ffffffffc02012dc:	0d900593          	li	a1,217
ffffffffc02012e0:	00005517          	auipc	a0,0x5
ffffffffc02012e4:	40050513          	addi	a0,a0,1024 # ffffffffc02066e0 <commands+0x608>
ffffffffc02012e8:	96cff0ef          	jal	ra,ffffffffc0200454 <__panic>
    assert((p0 = alloc_page()) != NULL);
ffffffffc02012ec:	00005697          	auipc	a3,0x5
ffffffffc02012f0:	42c68693          	addi	a3,a3,1068 # ffffffffc0206718 <commands+0x640>
ffffffffc02012f4:	00005617          	auipc	a2,0x5
ffffffffc02012f8:	3d460613          	addi	a2,a2,980 # ffffffffc02066c8 <commands+0x5f0>
ffffffffc02012fc:	0b600593          	li	a1,182
ffffffffc0201300:	00005517          	auipc	a0,0x5
ffffffffc0201304:	3e050513          	addi	a0,a0,992 # ffffffffc02066e0 <commands+0x608>
ffffffffc0201308:	94cff0ef          	jal	ra,ffffffffc0200454 <__panic>
    assert(alloc_page() == NULL);
ffffffffc020130c:	00005697          	auipc	a3,0x5
ffffffffc0201310:	53468693          	addi	a3,a3,1332 # ffffffffc0206840 <commands+0x768>
ffffffffc0201314:	00005617          	auipc	a2,0x5
ffffffffc0201318:	3b460613          	addi	a2,a2,948 # ffffffffc02066c8 <commands+0x5f0>
ffffffffc020131c:	0d300593          	li	a1,211
ffffffffc0201320:	00005517          	auipc	a0,0x5
ffffffffc0201324:	3c050513          	addi	a0,a0,960 # ffffffffc02066e0 <commands+0x608>
ffffffffc0201328:	92cff0ef          	jal	ra,ffffffffc0200454 <__panic>
    assert((p2 = alloc_page()) != NULL);
ffffffffc020132c:	00005697          	auipc	a3,0x5
ffffffffc0201330:	42c68693          	addi	a3,a3,1068 # ffffffffc0206758 <commands+0x680>
ffffffffc0201334:	00005617          	auipc	a2,0x5
ffffffffc0201338:	39460613          	addi	a2,a2,916 # ffffffffc02066c8 <commands+0x5f0>
ffffffffc020133c:	0d100593          	li	a1,209
ffffffffc0201340:	00005517          	auipc	a0,0x5
ffffffffc0201344:	3a050513          	addi	a0,a0,928 # ffffffffc02066e0 <commands+0x608>
ffffffffc0201348:	90cff0ef          	jal	ra,ffffffffc0200454 <__panic>
    assert((p1 = alloc_page()) != NULL);
ffffffffc020134c:	00005697          	auipc	a3,0x5
ffffffffc0201350:	3ec68693          	addi	a3,a3,1004 # ffffffffc0206738 <commands+0x660>
ffffffffc0201354:	00005617          	auipc	a2,0x5
ffffffffc0201358:	37460613          	addi	a2,a2,884 # ffffffffc02066c8 <commands+0x5f0>
ffffffffc020135c:	0d000593          	li	a1,208
ffffffffc0201360:	00005517          	auipc	a0,0x5
ffffffffc0201364:	38050513          	addi	a0,a0,896 # ffffffffc02066e0 <commands+0x608>
ffffffffc0201368:	8ecff0ef          	jal	ra,ffffffffc0200454 <__panic>
    assert((p2 = alloc_page()) != NULL);
ffffffffc020136c:	00005697          	auipc	a3,0x5
ffffffffc0201370:	3ec68693          	addi	a3,a3,1004 # ffffffffc0206758 <commands+0x680>
ffffffffc0201374:	00005617          	auipc	a2,0x5
ffffffffc0201378:	35460613          	addi	a2,a2,852 # ffffffffc02066c8 <commands+0x5f0>
ffffffffc020137c:	0b800593          	li	a1,184
ffffffffc0201380:	00005517          	auipc	a0,0x5
ffffffffc0201384:	36050513          	addi	a0,a0,864 # ffffffffc02066e0 <commands+0x608>
ffffffffc0201388:	8ccff0ef          	jal	ra,ffffffffc0200454 <__panic>
    assert(count == 0);
ffffffffc020138c:	00005697          	auipc	a3,0x5
ffffffffc0201390:	67468693          	addi	a3,a3,1652 # ffffffffc0206a00 <commands+0x928>
ffffffffc0201394:	00005617          	auipc	a2,0x5
ffffffffc0201398:	33460613          	addi	a2,a2,820 # ffffffffc02066c8 <commands+0x5f0>
ffffffffc020139c:	12500593          	li	a1,293
ffffffffc02013a0:	00005517          	auipc	a0,0x5
ffffffffc02013a4:	34050513          	addi	a0,a0,832 # ffffffffc02066e0 <commands+0x608>
ffffffffc02013a8:	8acff0ef          	jal	ra,ffffffffc0200454 <__panic>
    assert(nr_free == 0);
ffffffffc02013ac:	00005697          	auipc	a3,0x5
ffffffffc02013b0:	4f468693          	addi	a3,a3,1268 # ffffffffc02068a0 <commands+0x7c8>
ffffffffc02013b4:	00005617          	auipc	a2,0x5
ffffffffc02013b8:	31460613          	addi	a2,a2,788 # ffffffffc02066c8 <commands+0x5f0>
ffffffffc02013bc:	11900593          	li	a1,281
ffffffffc02013c0:	00005517          	auipc	a0,0x5
ffffffffc02013c4:	32050513          	addi	a0,a0,800 # ffffffffc02066e0 <commands+0x608>
ffffffffc02013c8:	88cff0ef          	jal	ra,ffffffffc0200454 <__panic>
    assert(alloc_page() == NULL);
ffffffffc02013cc:	00005697          	auipc	a3,0x5
ffffffffc02013d0:	47468693          	addi	a3,a3,1140 # ffffffffc0206840 <commands+0x768>
ffffffffc02013d4:	00005617          	auipc	a2,0x5
ffffffffc02013d8:	2f460613          	addi	a2,a2,756 # ffffffffc02066c8 <commands+0x5f0>
ffffffffc02013dc:	11700593          	li	a1,279
ffffffffc02013e0:	00005517          	auipc	a0,0x5
ffffffffc02013e4:	30050513          	addi	a0,a0,768 # ffffffffc02066e0 <commands+0x608>
ffffffffc02013e8:	86cff0ef          	jal	ra,ffffffffc0200454 <__panic>
    assert(page2pa(p1) < npage * PGSIZE);
ffffffffc02013ec:	00005697          	auipc	a3,0x5
ffffffffc02013f0:	41468693          	addi	a3,a3,1044 # ffffffffc0206800 <commands+0x728>
ffffffffc02013f4:	00005617          	auipc	a2,0x5
ffffffffc02013f8:	2d460613          	addi	a2,a2,724 # ffffffffc02066c8 <commands+0x5f0>
ffffffffc02013fc:	0be00593          	li	a1,190
ffffffffc0201400:	00005517          	auipc	a0,0x5
ffffffffc0201404:	2e050513          	addi	a0,a0,736 # ffffffffc02066e0 <commands+0x608>
ffffffffc0201408:	84cff0ef          	jal	ra,ffffffffc0200454 <__panic>
    assert((p0 = alloc_pages(2)) == p2 + 1);
ffffffffc020140c:	00005697          	auipc	a3,0x5
ffffffffc0201410:	5b468693          	addi	a3,a3,1460 # ffffffffc02069c0 <commands+0x8e8>
ffffffffc0201414:	00005617          	auipc	a2,0x5
ffffffffc0201418:	2b460613          	addi	a2,a2,692 # ffffffffc02066c8 <commands+0x5f0>
ffffffffc020141c:	11100593          	li	a1,273
ffffffffc0201420:	00005517          	auipc	a0,0x5
ffffffffc0201424:	2c050513          	addi	a0,a0,704 # ffffffffc02066e0 <commands+0x608>
ffffffffc0201428:	82cff0ef          	jal	ra,ffffffffc0200454 <__panic>
    assert((p0 = alloc_page()) == p2 - 1);
ffffffffc020142c:	00005697          	auipc	a3,0x5
ffffffffc0201430:	57468693          	addi	a3,a3,1396 # ffffffffc02069a0 <commands+0x8c8>
ffffffffc0201434:	00005617          	auipc	a2,0x5
ffffffffc0201438:	29460613          	addi	a2,a2,660 # ffffffffc02066c8 <commands+0x5f0>
ffffffffc020143c:	10f00593          	li	a1,271
ffffffffc0201440:	00005517          	auipc	a0,0x5
ffffffffc0201444:	2a050513          	addi	a0,a0,672 # ffffffffc02066e0 <commands+0x608>
ffffffffc0201448:	80cff0ef          	jal	ra,ffffffffc0200454 <__panic>
    assert(PageProperty(p1) && p1->property == 3);
ffffffffc020144c:	00005697          	auipc	a3,0x5
ffffffffc0201450:	52c68693          	addi	a3,a3,1324 # ffffffffc0206978 <commands+0x8a0>
ffffffffc0201454:	00005617          	auipc	a2,0x5
ffffffffc0201458:	27460613          	addi	a2,a2,628 # ffffffffc02066c8 <commands+0x5f0>
ffffffffc020145c:	10d00593          	li	a1,269
ffffffffc0201460:	00005517          	auipc	a0,0x5
ffffffffc0201464:	28050513          	addi	a0,a0,640 # ffffffffc02066e0 <commands+0x608>
ffffffffc0201468:	fedfe0ef          	jal	ra,ffffffffc0200454 <__panic>
    assert(PageProperty(p0) && p0->property == 1);
ffffffffc020146c:	00005697          	auipc	a3,0x5
ffffffffc0201470:	4e468693          	addi	a3,a3,1252 # ffffffffc0206950 <commands+0x878>
ffffffffc0201474:	00005617          	auipc	a2,0x5
ffffffffc0201478:	25460613          	addi	a2,a2,596 # ffffffffc02066c8 <commands+0x5f0>
ffffffffc020147c:	10c00593          	li	a1,268
ffffffffc0201480:	00005517          	auipc	a0,0x5
ffffffffc0201484:	26050513          	addi	a0,a0,608 # ffffffffc02066e0 <commands+0x608>
ffffffffc0201488:	fcdfe0ef          	jal	ra,ffffffffc0200454 <__panic>
    assert(p0 + 2 == p1);
ffffffffc020148c:	00005697          	auipc	a3,0x5
ffffffffc0201490:	4b468693          	addi	a3,a3,1204 # ffffffffc0206940 <commands+0x868>
ffffffffc0201494:	00005617          	auipc	a2,0x5
ffffffffc0201498:	23460613          	addi	a2,a2,564 # ffffffffc02066c8 <commands+0x5f0>
ffffffffc020149c:	10700593          	li	a1,263
ffffffffc02014a0:	00005517          	auipc	a0,0x5
ffffffffc02014a4:	24050513          	addi	a0,a0,576 # ffffffffc02066e0 <commands+0x608>
ffffffffc02014a8:	fadfe0ef          	jal	ra,ffffffffc0200454 <__panic>
    assert(alloc_page() == NULL);
ffffffffc02014ac:	00005697          	auipc	a3,0x5
ffffffffc02014b0:	39468693          	addi	a3,a3,916 # ffffffffc0206840 <commands+0x768>
ffffffffc02014b4:	00005617          	auipc	a2,0x5
ffffffffc02014b8:	21460613          	addi	a2,a2,532 # ffffffffc02066c8 <commands+0x5f0>
ffffffffc02014bc:	10600593          	li	a1,262
ffffffffc02014c0:	00005517          	auipc	a0,0x5
ffffffffc02014c4:	22050513          	addi	a0,a0,544 # ffffffffc02066e0 <commands+0x608>
ffffffffc02014c8:	f8dfe0ef          	jal	ra,ffffffffc0200454 <__panic>
    assert((p1 = alloc_pages(3)) != NULL);
ffffffffc02014cc:	00005697          	auipc	a3,0x5
ffffffffc02014d0:	45468693          	addi	a3,a3,1108 # ffffffffc0206920 <commands+0x848>
ffffffffc02014d4:	00005617          	auipc	a2,0x5
ffffffffc02014d8:	1f460613          	addi	a2,a2,500 # ffffffffc02066c8 <commands+0x5f0>
ffffffffc02014dc:	10500593          	li	a1,261
ffffffffc02014e0:	00005517          	auipc	a0,0x5
ffffffffc02014e4:	20050513          	addi	a0,a0,512 # ffffffffc02066e0 <commands+0x608>
ffffffffc02014e8:	f6dfe0ef          	jal	ra,ffffffffc0200454 <__panic>
    assert(PageProperty(p0 + 2) && p0[2].property == 3);
ffffffffc02014ec:	00005697          	auipc	a3,0x5
ffffffffc02014f0:	40468693          	addi	a3,a3,1028 # ffffffffc02068f0 <commands+0x818>
ffffffffc02014f4:	00005617          	auipc	a2,0x5
ffffffffc02014f8:	1d460613          	addi	a2,a2,468 # ffffffffc02066c8 <commands+0x5f0>
ffffffffc02014fc:	10400593          	li	a1,260
ffffffffc0201500:	00005517          	auipc	a0,0x5
ffffffffc0201504:	1e050513          	addi	a0,a0,480 # ffffffffc02066e0 <commands+0x608>
ffffffffc0201508:	f4dfe0ef          	jal	ra,ffffffffc0200454 <__panic>
    assert(alloc_pages(4) == NULL);
ffffffffc020150c:	00005697          	auipc	a3,0x5
ffffffffc0201510:	3cc68693          	addi	a3,a3,972 # ffffffffc02068d8 <commands+0x800>
ffffffffc0201514:	00005617          	auipc	a2,0x5
ffffffffc0201518:	1b460613          	addi	a2,a2,436 # ffffffffc02066c8 <commands+0x5f0>
ffffffffc020151c:	10300593          	li	a1,259
ffffffffc0201520:	00005517          	auipc	a0,0x5
ffffffffc0201524:	1c050513          	addi	a0,a0,448 # ffffffffc02066e0 <commands+0x608>
ffffffffc0201528:	f2dfe0ef          	jal	ra,ffffffffc0200454 <__panic>
    assert(alloc_page() == NULL);
ffffffffc020152c:	00005697          	auipc	a3,0x5
ffffffffc0201530:	31468693          	addi	a3,a3,788 # ffffffffc0206840 <commands+0x768>
ffffffffc0201534:	00005617          	auipc	a2,0x5
ffffffffc0201538:	19460613          	addi	a2,a2,404 # ffffffffc02066c8 <commands+0x5f0>
ffffffffc020153c:	0fd00593          	li	a1,253
ffffffffc0201540:	00005517          	auipc	a0,0x5
ffffffffc0201544:	1a050513          	addi	a0,a0,416 # ffffffffc02066e0 <commands+0x608>
ffffffffc0201548:	f0dfe0ef          	jal	ra,ffffffffc0200454 <__panic>
    assert(!PageProperty(p0));
ffffffffc020154c:	00005697          	auipc	a3,0x5
ffffffffc0201550:	37468693          	addi	a3,a3,884 # ffffffffc02068c0 <commands+0x7e8>
ffffffffc0201554:	00005617          	auipc	a2,0x5
ffffffffc0201558:	17460613          	addi	a2,a2,372 # ffffffffc02066c8 <commands+0x5f0>
ffffffffc020155c:	0f800593          	li	a1,248
ffffffffc0201560:	00005517          	auipc	a0,0x5
ffffffffc0201564:	18050513          	addi	a0,a0,384 # ffffffffc02066e0 <commands+0x608>
ffffffffc0201568:	eedfe0ef          	jal	ra,ffffffffc0200454 <__panic>
    assert((p0 = alloc_pages(5)) != NULL);
ffffffffc020156c:	00005697          	auipc	a3,0x5
ffffffffc0201570:	47468693          	addi	a3,a3,1140 # ffffffffc02069e0 <commands+0x908>
ffffffffc0201574:	00005617          	auipc	a2,0x5
ffffffffc0201578:	15460613          	addi	a2,a2,340 # ffffffffc02066c8 <commands+0x5f0>
ffffffffc020157c:	11600593          	li	a1,278
ffffffffc0201580:	00005517          	auipc	a0,0x5
ffffffffc0201584:	16050513          	addi	a0,a0,352 # ffffffffc02066e0 <commands+0x608>
ffffffffc0201588:	ecdfe0ef          	jal	ra,ffffffffc0200454 <__panic>
    assert(total == 0);
ffffffffc020158c:	00005697          	auipc	a3,0x5
ffffffffc0201590:	48468693          	addi	a3,a3,1156 # ffffffffc0206a10 <commands+0x938>
ffffffffc0201594:	00005617          	auipc	a2,0x5
ffffffffc0201598:	13460613          	addi	a2,a2,308 # ffffffffc02066c8 <commands+0x5f0>
ffffffffc020159c:	12600593          	li	a1,294
ffffffffc02015a0:	00005517          	auipc	a0,0x5
ffffffffc02015a4:	14050513          	addi	a0,a0,320 # ffffffffc02066e0 <commands+0x608>
ffffffffc02015a8:	eadfe0ef          	jal	ra,ffffffffc0200454 <__panic>
    assert(total == nr_free_pages());
ffffffffc02015ac:	00005697          	auipc	a3,0x5
ffffffffc02015b0:	14c68693          	addi	a3,a3,332 # ffffffffc02066f8 <commands+0x620>
ffffffffc02015b4:	00005617          	auipc	a2,0x5
ffffffffc02015b8:	11460613          	addi	a2,a2,276 # ffffffffc02066c8 <commands+0x5f0>
ffffffffc02015bc:	0f200593          	li	a1,242
ffffffffc02015c0:	00005517          	auipc	a0,0x5
ffffffffc02015c4:	12050513          	addi	a0,a0,288 # ffffffffc02066e0 <commands+0x608>
ffffffffc02015c8:	e8dfe0ef          	jal	ra,ffffffffc0200454 <__panic>
    assert((p1 = alloc_page()) != NULL);
ffffffffc02015cc:	00005697          	auipc	a3,0x5
ffffffffc02015d0:	16c68693          	addi	a3,a3,364 # ffffffffc0206738 <commands+0x660>
ffffffffc02015d4:	00005617          	auipc	a2,0x5
ffffffffc02015d8:	0f460613          	addi	a2,a2,244 # ffffffffc02066c8 <commands+0x5f0>
ffffffffc02015dc:	0b700593          	li	a1,183
ffffffffc02015e0:	00005517          	auipc	a0,0x5
ffffffffc02015e4:	10050513          	addi	a0,a0,256 # ffffffffc02066e0 <commands+0x608>
ffffffffc02015e8:	e6dfe0ef          	jal	ra,ffffffffc0200454 <__panic>

ffffffffc02015ec <default_free_pages>:
default_free_pages(struct Page *base, size_t n) {
ffffffffc02015ec:	1141                	addi	sp,sp,-16
ffffffffc02015ee:	e406                	sd	ra,8(sp)
    assert(n > 0);
ffffffffc02015f0:	14058163          	beqz	a1,ffffffffc0201732 <default_free_pages+0x146>
    for (; p != base + n; p ++) {
ffffffffc02015f4:	00659693          	slli	a3,a1,0x6
ffffffffc02015f8:	96aa                	add	a3,a3,a0
ffffffffc02015fa:	87aa                	mv	a5,a0
ffffffffc02015fc:	02d50263          	beq	a0,a3,ffffffffc0201620 <default_free_pages+0x34>
ffffffffc0201600:	6798                	ld	a4,8(a5)
ffffffffc0201602:	8b05                	andi	a4,a4,1
        assert(!PageReserved(p) && !PageProperty(p));
ffffffffc0201604:	10071763          	bnez	a4,ffffffffc0201712 <default_free_pages+0x126>
ffffffffc0201608:	6798                	ld	a4,8(a5)
ffffffffc020160a:	8b09                	andi	a4,a4,2
ffffffffc020160c:	10071363          	bnez	a4,ffffffffc0201712 <default_free_pages+0x126>
        p->flags = 0;
ffffffffc0201610:	0007b423          	sd	zero,8(a5)
}

static inline void
set_page_ref(struct Page *page, int val)
{
    page->ref = val;
ffffffffc0201614:	0007a023          	sw	zero,0(a5)
    for (; p != base + n; p ++) {
ffffffffc0201618:	04078793          	addi	a5,a5,64
ffffffffc020161c:	fed792e3          	bne	a5,a3,ffffffffc0201600 <default_free_pages+0x14>
    base->property = n;
ffffffffc0201620:	2581                	sext.w	a1,a1
ffffffffc0201622:	c90c                	sw	a1,16(a0)
    SetPageProperty(base);
ffffffffc0201624:	00850813          	addi	a6,a0,8
    __op_bit(or, __NOP, nr, ((volatile unsigned long *)addr));
ffffffffc0201628:	4789                	li	a5,2
ffffffffc020162a:	40f8302f          	amoor.d	zero,a5,(a6)
    nr_free += n;
ffffffffc020162e:	000db617          	auipc	a2,0xdb
ffffffffc0201632:	b6260613          	addi	a2,a2,-1182 # ffffffffc02dc190 <free_area>
ffffffffc0201636:	4a18                	lw	a4,16(a2)
    return list->next == list;
ffffffffc0201638:	661c                	ld	a5,8(a2)
ffffffffc020163a:	9db9                	addw	a1,a1,a4
ffffffffc020163c:	ca0c                	sw	a1,16(a2)
    if (list_empty(&free_list)) {
ffffffffc020163e:	00c79763          	bne	a5,a2,ffffffffc020164c <default_free_pages+0x60>
ffffffffc0201642:	a8b1                	j	ffffffffc020169e <default_free_pages+0xb2>
    return listelm->next;
ffffffffc0201644:	6794                	ld	a3,8(a5)
            } else if (list_next(le) == &free_list) {
ffffffffc0201646:	06c68563          	beq	a3,a2,ffffffffc02016b0 <default_free_pages+0xc4>
ffffffffc020164a:	87b6                	mv	a5,a3
            struct Page* page = le2page(le, page_link);
ffffffffc020164c:	fe878713          	addi	a4,a5,-24
ffffffffc0201650:	86ba                	mv	a3,a4
            if (base < page) {
ffffffffc0201652:	fee579e3          	bgeu	a0,a4,ffffffffc0201644 <default_free_pages+0x58>
    __list_add(elm, listelm->prev, listelm);
ffffffffc0201656:	638c                	ld	a1,0(a5)
                list_add_before(le, &(base->page_link));
ffffffffc0201658:	01850713          	addi	a4,a0,24
 * This is only for internal list manipulation where we know
 * the prev/next entries already!
 * */
static inline void
__list_add(list_entry_t *elm, list_entry_t *prev, list_entry_t *next) {
    prev->next = next->prev = elm;
ffffffffc020165c:	e398                	sd	a4,0(a5)
ffffffffc020165e:	e598                	sd	a4,8(a1)
    elm->next = next;
ffffffffc0201660:	f11c                	sd	a5,32(a0)
    elm->prev = prev;
ffffffffc0201662:	ed0c                	sd	a1,24(a0)
    if (le != &free_list) {//free list是哨兵节点
ffffffffc0201664:	02c58263          	beq	a1,a2,ffffffffc0201688 <default_free_pages+0x9c>
        if (p + p->property == base) {
ffffffffc0201668:	ff85a683          	lw	a3,-8(a1)
        p = le2page(le, page_link);
ffffffffc020166c:	fe858713          	addi	a4,a1,-24
        if (p + p->property == base) {
ffffffffc0201670:	02069893          	slli	a7,a3,0x20
ffffffffc0201674:	01a8d793          	srli	a5,a7,0x1a
ffffffffc0201678:	97ba                	add	a5,a5,a4
ffffffffc020167a:	04f50b63          	beq	a0,a5,ffffffffc02016d0 <default_free_pages+0xe4>
    return listelm->next;
ffffffffc020167e:	711c                	ld	a5,32(a0)
    if (le != &free_list) {//同理判断，因为使用循环链表，因为不用额外判断空和边界，使得代码更简洁
ffffffffc0201680:	fe878693          	addi	a3,a5,-24
ffffffffc0201684:	00c78a63          	beq	a5,a2,ffffffffc0201698 <default_free_pages+0xac>
        if (base + base->property == p) {
ffffffffc0201688:	4910                	lw	a2,16(a0)
ffffffffc020168a:	02061593          	slli	a1,a2,0x20
ffffffffc020168e:	01a5d713          	srli	a4,a1,0x1a
ffffffffc0201692:	972a                	add	a4,a4,a0
ffffffffc0201694:	04e68f63          	beq	a3,a4,ffffffffc02016f2 <default_free_pages+0x106>
}
ffffffffc0201698:	60a2                	ld	ra,8(sp)
ffffffffc020169a:	0141                	addi	sp,sp,16
ffffffffc020169c:	8082                	ret
ffffffffc020169e:	60a2                	ld	ra,8(sp)
        list_add(&free_list, &(base->page_link));
ffffffffc02016a0:	01850713          	addi	a4,a0,24
    prev->next = next->prev = elm;
ffffffffc02016a4:	e398                	sd	a4,0(a5)
ffffffffc02016a6:	e798                	sd	a4,8(a5)
    elm->next = next;
ffffffffc02016a8:	f11c                	sd	a5,32(a0)
    elm->prev = prev;
ffffffffc02016aa:	ed1c                	sd	a5,24(a0)
}
ffffffffc02016ac:	0141                	addi	sp,sp,16
ffffffffc02016ae:	8082                	ret
                list_add(le, &(base->page_link));
ffffffffc02016b0:	01850693          	addi	a3,a0,24
ffffffffc02016b4:	85be                	mv	a1,a5
    prev->next = next->prev = elm;
ffffffffc02016b6:	e794                	sd	a3,8(a5)
ffffffffc02016b8:	e214                	sd	a3,0(a2)
        if (p + p->property == base) {
ffffffffc02016ba:	ff85a683          	lw	a3,-8(a1)
    elm->prev = prev;
ffffffffc02016be:	ed1c                	sd	a5,24(a0)
    elm->next = next;
ffffffffc02016c0:	f110                	sd	a2,32(a0)
ffffffffc02016c2:	02069893          	slli	a7,a3,0x20
ffffffffc02016c6:	01a8d793          	srli	a5,a7,0x1a
ffffffffc02016ca:	97ba                	add	a5,a5,a4
ffffffffc02016cc:	faf519e3          	bne	a0,a5,ffffffffc020167e <default_free_pages+0x92>
            p->property += base->property;
ffffffffc02016d0:	491c                	lw	a5,16(a0)
ffffffffc02016d2:	9ebd                	addw	a3,a3,a5
ffffffffc02016d4:	fed5ac23          	sw	a3,-8(a1)
    __op_bit(and, __NOT, nr, ((volatile unsigned long *)addr));
ffffffffc02016d8:	57f5                	li	a5,-3
ffffffffc02016da:	60f8302f          	amoand.d	zero,a5,(a6)
    __list_del(listelm->prev, listelm->next);
ffffffffc02016de:	01853803          	ld	a6,24(a0)
ffffffffc02016e2:	7114                	ld	a3,32(a0)
            base = p;
ffffffffc02016e4:	853a                	mv	a0,a4
 * This is only for internal list manipulation where we know
 * the prev/next entries already!
 * */
static inline void
__list_del(list_entry_t *prev, list_entry_t *next) {
    prev->next = next;
ffffffffc02016e6:	00d83423          	sd	a3,8(a6)
    return listelm->next;
ffffffffc02016ea:	659c                	ld	a5,8(a1)
    next->prev = prev;
ffffffffc02016ec:	0106b023          	sd	a6,0(a3)
ffffffffc02016f0:	bf41                	j	ffffffffc0201680 <default_free_pages+0x94>
            base->property += p->property;
ffffffffc02016f2:	ff87a703          	lw	a4,-8(a5)
ffffffffc02016f6:	ff078693          	addi	a3,a5,-16
ffffffffc02016fa:	9e39                	addw	a2,a2,a4
ffffffffc02016fc:	c910                	sw	a2,16(a0)
ffffffffc02016fe:	5775                	li	a4,-3
ffffffffc0201700:	60e6b02f          	amoand.d	zero,a4,(a3)
    __list_del(listelm->prev, listelm->next);
ffffffffc0201704:	6398                	ld	a4,0(a5)
ffffffffc0201706:	679c                	ld	a5,8(a5)
}
ffffffffc0201708:	60a2                	ld	ra,8(sp)
    prev->next = next;
ffffffffc020170a:	e71c                	sd	a5,8(a4)
    next->prev = prev;
ffffffffc020170c:	e398                	sd	a4,0(a5)
ffffffffc020170e:	0141                	addi	sp,sp,16
ffffffffc0201710:	8082                	ret
        assert(!PageReserved(p) && !PageProperty(p));
ffffffffc0201712:	00005697          	auipc	a3,0x5
ffffffffc0201716:	31668693          	addi	a3,a3,790 # ffffffffc0206a28 <commands+0x950>
ffffffffc020171a:	00005617          	auipc	a2,0x5
ffffffffc020171e:	fae60613          	addi	a2,a2,-82 # ffffffffc02066c8 <commands+0x5f0>
ffffffffc0201722:	06f00593          	li	a1,111
ffffffffc0201726:	00005517          	auipc	a0,0x5
ffffffffc020172a:	fba50513          	addi	a0,a0,-70 # ffffffffc02066e0 <commands+0x608>
ffffffffc020172e:	d27fe0ef          	jal	ra,ffffffffc0200454 <__panic>
    assert(n > 0);
ffffffffc0201732:	00005697          	auipc	a3,0x5
ffffffffc0201736:	2ee68693          	addi	a3,a3,750 # ffffffffc0206a20 <commands+0x948>
ffffffffc020173a:	00005617          	auipc	a2,0x5
ffffffffc020173e:	f8e60613          	addi	a2,a2,-114 # ffffffffc02066c8 <commands+0x5f0>
ffffffffc0201742:	06c00593          	li	a1,108
ffffffffc0201746:	00005517          	auipc	a0,0x5
ffffffffc020174a:	f9a50513          	addi	a0,a0,-102 # ffffffffc02066e0 <commands+0x608>
ffffffffc020174e:	d07fe0ef          	jal	ra,ffffffffc0200454 <__panic>

ffffffffc0201752 <default_alloc_pages>:
    assert(n > 0);
ffffffffc0201752:	c941                	beqz	a0,ffffffffc02017e2 <default_alloc_pages+0x90>
    if (n > nr_free) {
ffffffffc0201754:	000db597          	auipc	a1,0xdb
ffffffffc0201758:	a3c58593          	addi	a1,a1,-1476 # ffffffffc02dc190 <free_area>
ffffffffc020175c:	0105a803          	lw	a6,16(a1)
ffffffffc0201760:	872a                	mv	a4,a0
ffffffffc0201762:	02081793          	slli	a5,a6,0x20
ffffffffc0201766:	9381                	srli	a5,a5,0x20
ffffffffc0201768:	00a7ee63          	bltu	a5,a0,ffffffffc0201784 <default_alloc_pages+0x32>
    list_entry_t *le = &free_list;//使用le遍历所有free list
ffffffffc020176c:	87ae                	mv	a5,a1
ffffffffc020176e:	a801                	j	ffffffffc020177e <default_alloc_pages+0x2c>
        if (p->property >= n) {
ffffffffc0201770:	ff87a683          	lw	a3,-8(a5)
ffffffffc0201774:	02069613          	slli	a2,a3,0x20
ffffffffc0201778:	9201                	srli	a2,a2,0x20
ffffffffc020177a:	00e67763          	bgeu	a2,a4,ffffffffc0201788 <default_alloc_pages+0x36>
    return listelm->next;
ffffffffc020177e:	679c                	ld	a5,8(a5)
    while ((le = list_next(le)) != &free_list) {
ffffffffc0201780:	feb798e3          	bne	a5,a1,ffffffffc0201770 <default_alloc_pages+0x1e>
        return NULL;
ffffffffc0201784:	4501                	li	a0,0
}
ffffffffc0201786:	8082                	ret
    return listelm->prev;
ffffffffc0201788:	0007b883          	ld	a7,0(a5)
    __list_del(listelm->prev, listelm->next);
ffffffffc020178c:	0087b303          	ld	t1,8(a5)
        struct Page *p = le2page(le, page_link);//把头页的结点转成页指针
ffffffffc0201790:	fe878513          	addi	a0,a5,-24
            p->property = page->property - n;
ffffffffc0201794:	00070e1b          	sext.w	t3,a4
    prev->next = next;
ffffffffc0201798:	0068b423          	sd	t1,8(a7)
    next->prev = prev;
ffffffffc020179c:	01133023          	sd	a7,0(t1)
        if (page->property > n) {
ffffffffc02017a0:	02c77863          	bgeu	a4,a2,ffffffffc02017d0 <default_alloc_pages+0x7e>
            struct Page *p = page + n;
ffffffffc02017a4:	071a                	slli	a4,a4,0x6
ffffffffc02017a6:	972a                	add	a4,a4,a0
            p->property = page->property - n;
ffffffffc02017a8:	41c686bb          	subw	a3,a3,t3
ffffffffc02017ac:	cb14                	sw	a3,16(a4)
    __op_bit(or, __NOP, nr, ((volatile unsigned long *)addr));
ffffffffc02017ae:	00870613          	addi	a2,a4,8
ffffffffc02017b2:	4689                	li	a3,2
ffffffffc02017b4:	40d6302f          	amoor.d	zero,a3,(a2)
    __list_add(elm, listelm, listelm->next);
ffffffffc02017b8:	0088b683          	ld	a3,8(a7)
            list_add(prev, &(p->page_link));
ffffffffc02017bc:	01870613          	addi	a2,a4,24
        nr_free -= n;
ffffffffc02017c0:	0105a803          	lw	a6,16(a1)
    prev->next = next->prev = elm;
ffffffffc02017c4:	e290                	sd	a2,0(a3)
ffffffffc02017c6:	00c8b423          	sd	a2,8(a7)
    elm->next = next;
ffffffffc02017ca:	f314                	sd	a3,32(a4)
    elm->prev = prev;
ffffffffc02017cc:	01173c23          	sd	a7,24(a4)
ffffffffc02017d0:	41c8083b          	subw	a6,a6,t3
ffffffffc02017d4:	0105a823          	sw	a6,16(a1)
    __op_bit(and, __NOT, nr, ((volatile unsigned long *)addr));
ffffffffc02017d8:	5775                	li	a4,-3
ffffffffc02017da:	17c1                	addi	a5,a5,-16
ffffffffc02017dc:	60e7b02f          	amoand.d	zero,a4,(a5)
}
ffffffffc02017e0:	8082                	ret
default_alloc_pages(size_t n) {
ffffffffc02017e2:	1141                	addi	sp,sp,-16
    assert(n > 0);
ffffffffc02017e4:	00005697          	auipc	a3,0x5
ffffffffc02017e8:	23c68693          	addi	a3,a3,572 # ffffffffc0206a20 <commands+0x948>
ffffffffc02017ec:	00005617          	auipc	a2,0x5
ffffffffc02017f0:	edc60613          	addi	a2,a2,-292 # ffffffffc02066c8 <commands+0x5f0>
ffffffffc02017f4:	04800593          	li	a1,72
ffffffffc02017f8:	00005517          	auipc	a0,0x5
ffffffffc02017fc:	ee850513          	addi	a0,a0,-280 # ffffffffc02066e0 <commands+0x608>
default_alloc_pages(size_t n) {
ffffffffc0201800:	e406                	sd	ra,8(sp)
    assert(n > 0);
ffffffffc0201802:	c53fe0ef          	jal	ra,ffffffffc0200454 <__panic>

ffffffffc0201806 <default_init_memmap>:
default_init_memmap(struct Page *base, size_t n) {
ffffffffc0201806:	1141                	addi	sp,sp,-16
ffffffffc0201808:	e406                	sd	ra,8(sp)
    assert(n > 0);
ffffffffc020180a:	c9d5                	beqz	a1,ffffffffc02018be <default_init_memmap+0xb8>
    for (; p != base + n; p ++) {
ffffffffc020180c:	00659693          	slli	a3,a1,0x6
ffffffffc0201810:	96aa                	add	a3,a3,a0
ffffffffc0201812:	87aa                	mv	a5,a0
ffffffffc0201814:	00d50f63          	beq	a0,a3,ffffffffc0201832 <default_init_memmap+0x2c>
    return (((*(volatile unsigned long *)addr) >> nr) & 1);
ffffffffc0201818:	6798                	ld	a4,8(a5)
ffffffffc020181a:	8b05                	andi	a4,a4,1
        assert(PageReserved(p)); //断言是保留页（特殊的权限，保护不被随意修改），防止已经被伙伴系统接管
ffffffffc020181c:	c349                	beqz	a4,ffffffffc020189e <default_init_memmap+0x98>
        p->flags = p->property = 0;//清零页的标志位集合，首页状态
ffffffffc020181e:	0007a823          	sw	zero,16(a5)
ffffffffc0201822:	0007b423          	sd	zero,8(a5)
ffffffffc0201826:	0007a023          	sw	zero,0(a5)
    for (; p != base + n; p ++) {
ffffffffc020182a:	04078793          	addi	a5,a5,64
ffffffffc020182e:	fed795e3          	bne	a5,a3,ffffffffc0201818 <default_init_memmap+0x12>
    base->property = n;
ffffffffc0201832:	2581                	sext.w	a1,a1
ffffffffc0201834:	c90c                	sw	a1,16(a0)
    __op_bit(or, __NOP, nr, ((volatile unsigned long *)addr));
ffffffffc0201836:	4789                	li	a5,2
ffffffffc0201838:	00850713          	addi	a4,a0,8
ffffffffc020183c:	40f7302f          	amoor.d	zero,a5,(a4)
    nr_free += n;
ffffffffc0201840:	000db697          	auipc	a3,0xdb
ffffffffc0201844:	95068693          	addi	a3,a3,-1712 # ffffffffc02dc190 <free_area>
ffffffffc0201848:	4a98                	lw	a4,16(a3)
    return list->next == list;
ffffffffc020184a:	669c                	ld	a5,8(a3)
ffffffffc020184c:	9db9                	addw	a1,a1,a4
ffffffffc020184e:	ca8c                	sw	a1,16(a3)
    if (list_empty(&free_list)) {
ffffffffc0201850:	00d79763          	bne	a5,a3,ffffffffc020185e <default_init_memmap+0x58>
ffffffffc0201854:	a01d                	j	ffffffffc020187a <default_init_memmap+0x74>
    return listelm->next;
ffffffffc0201856:	6798                	ld	a4,8(a5)
            } else if (list_next(le) == &free_list) { //如果都没有比base大的，就放在最后
ffffffffc0201858:	02d70a63          	beq	a4,a3,ffffffffc020188c <default_init_memmap+0x86>
ffffffffc020185c:	87ba                	mv	a5,a4
            struct Page* page = le2page(le, page_link);
ffffffffc020185e:	fe878713          	addi	a4,a5,-24
            if (base < page) {
ffffffffc0201862:	fee57ae3          	bgeu	a0,a4,ffffffffc0201856 <default_init_memmap+0x50>
    __list_add(elm, listelm->prev, listelm);
ffffffffc0201866:	6398                	ld	a4,0(a5)
                list_add_before(le, &(base->page_link));
ffffffffc0201868:	01850693          	addi	a3,a0,24
    prev->next = next->prev = elm;
ffffffffc020186c:	e394                	sd	a3,0(a5)
}
ffffffffc020186e:	60a2                	ld	ra,8(sp)
ffffffffc0201870:	e714                	sd	a3,8(a4)
    elm->next = next;
ffffffffc0201872:	f11c                	sd	a5,32(a0)
    elm->prev = prev;
ffffffffc0201874:	ed18                	sd	a4,24(a0)
ffffffffc0201876:	0141                	addi	sp,sp,16
ffffffffc0201878:	8082                	ret
ffffffffc020187a:	60a2                	ld	ra,8(sp)
        list_add(&free_list, &(base->page_link));
ffffffffc020187c:	01850713          	addi	a4,a0,24
    prev->next = next->prev = elm;
ffffffffc0201880:	e398                	sd	a4,0(a5)
ffffffffc0201882:	e798                	sd	a4,8(a5)
    elm->next = next;
ffffffffc0201884:	f11c                	sd	a5,32(a0)
    elm->prev = prev;
ffffffffc0201886:	ed1c                	sd	a5,24(a0)
}
ffffffffc0201888:	0141                	addi	sp,sp,16
ffffffffc020188a:	8082                	ret
ffffffffc020188c:	60a2                	ld	ra,8(sp)
                list_add(le, &(base->page_link));
ffffffffc020188e:	01850713          	addi	a4,a0,24
    prev->next = next->prev = elm;
ffffffffc0201892:	e798                	sd	a4,8(a5)
ffffffffc0201894:	e298                	sd	a4,0(a3)
    elm->next = next;
ffffffffc0201896:	f114                	sd	a3,32(a0)
    elm->prev = prev;
ffffffffc0201898:	ed1c                	sd	a5,24(a0)
}
ffffffffc020189a:	0141                	addi	sp,sp,16
ffffffffc020189c:	8082                	ret
        assert(PageReserved(p)); //断言是保留页（特殊的权限，保护不被随意修改），防止已经被伙伴系统接管
ffffffffc020189e:	00005697          	auipc	a3,0x5
ffffffffc02018a2:	1b268693          	addi	a3,a3,434 # ffffffffc0206a50 <commands+0x978>
ffffffffc02018a6:	00005617          	auipc	a2,0x5
ffffffffc02018aa:	e2260613          	addi	a2,a2,-478 # ffffffffc02066c8 <commands+0x5f0>
ffffffffc02018ae:	02a00593          	li	a1,42
ffffffffc02018b2:	00005517          	auipc	a0,0x5
ffffffffc02018b6:	e2e50513          	addi	a0,a0,-466 # ffffffffc02066e0 <commands+0x608>
ffffffffc02018ba:	b9bfe0ef          	jal	ra,ffffffffc0200454 <__panic>
    assert(n > 0);
ffffffffc02018be:	00005697          	auipc	a3,0x5
ffffffffc02018c2:	16268693          	addi	a3,a3,354 # ffffffffc0206a20 <commands+0x948>
ffffffffc02018c6:	00005617          	auipc	a2,0x5
ffffffffc02018ca:	e0260613          	addi	a2,a2,-510 # ffffffffc02066c8 <commands+0x5f0>
ffffffffc02018ce:	02600593          	li	a1,38
ffffffffc02018d2:	00005517          	auipc	a0,0x5
ffffffffc02018d6:	e0e50513          	addi	a0,a0,-498 # ffffffffc02066e0 <commands+0x608>
ffffffffc02018da:	b7bfe0ef          	jal	ra,ffffffffc0200454 <__panic>

ffffffffc02018de <slob_free>:
static void slob_free(void *block, int size)
{
	slob_t *cur, *b = (slob_t *)block;
	unsigned long flags;

	if (!block)
ffffffffc02018de:	c94d                	beqz	a0,ffffffffc0201990 <slob_free+0xb2>
{
ffffffffc02018e0:	1141                	addi	sp,sp,-16
ffffffffc02018e2:	e022                	sd	s0,0(sp)
ffffffffc02018e4:	e406                	sd	ra,8(sp)
ffffffffc02018e6:	842a                	mv	s0,a0
		return;

	if (size)
ffffffffc02018e8:	e9c1                	bnez	a1,ffffffffc0201978 <slob_free+0x9a>
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc02018ea:	100027f3          	csrr	a5,sstatus
ffffffffc02018ee:	8b89                	andi	a5,a5,2
    return 0;
ffffffffc02018f0:	4501                	li	a0,0
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc02018f2:	ebd9                	bnez	a5,ffffffffc0201988 <slob_free+0xaa>
		b->units = SLOB_UNITS(size);

	/* Find reinsertion point */
	spin_lock_irqsave(&slob_lock, flags);
	for (cur = slobfree; !(b > cur && b < cur->next); cur = cur->next)
ffffffffc02018f4:	000da617          	auipc	a2,0xda
ffffffffc02018f8:	48c60613          	addi	a2,a2,1164 # ffffffffc02dbd80 <slobfree>
ffffffffc02018fc:	621c                	ld	a5,0(a2)
		if (cur >= cur->next && (b > cur || b < cur->next))
ffffffffc02018fe:	873e                	mv	a4,a5
	for (cur = slobfree; !(b > cur && b < cur->next); cur = cur->next)
ffffffffc0201900:	679c                	ld	a5,8(a5)
ffffffffc0201902:	02877a63          	bgeu	a4,s0,ffffffffc0201936 <slob_free+0x58>
ffffffffc0201906:	00f46463          	bltu	s0,a5,ffffffffc020190e <slob_free+0x30>
		if (cur >= cur->next && (b > cur || b < cur->next))
ffffffffc020190a:	fef76ae3          	bltu	a4,a5,ffffffffc02018fe <slob_free+0x20>
			break;

	if (b + b->units == cur->next)
ffffffffc020190e:	400c                	lw	a1,0(s0)
ffffffffc0201910:	00459693          	slli	a3,a1,0x4
ffffffffc0201914:	96a2                	add	a3,a3,s0
ffffffffc0201916:	02d78a63          	beq	a5,a3,ffffffffc020194a <slob_free+0x6c>
		b->next = cur->next->next;
	}
	else
		b->next = cur->next;

	if (cur + cur->units == b)
ffffffffc020191a:	4314                	lw	a3,0(a4)
		b->next = cur->next;
ffffffffc020191c:	e41c                	sd	a5,8(s0)
	if (cur + cur->units == b)
ffffffffc020191e:	00469793          	slli	a5,a3,0x4
ffffffffc0201922:	97ba                	add	a5,a5,a4
ffffffffc0201924:	02f40e63          	beq	s0,a5,ffffffffc0201960 <slob_free+0x82>
	{
		cur->units += b->units;
		cur->next = b->next;
	}
	else
		cur->next = b;
ffffffffc0201928:	e700                	sd	s0,8(a4)

	slobfree = cur;
ffffffffc020192a:	e218                	sd	a4,0(a2)
    if (flag)
ffffffffc020192c:	e129                	bnez	a0,ffffffffc020196e <slob_free+0x90>

	spin_unlock_irqrestore(&slob_lock, flags);
}
ffffffffc020192e:	60a2                	ld	ra,8(sp)
ffffffffc0201930:	6402                	ld	s0,0(sp)
ffffffffc0201932:	0141                	addi	sp,sp,16
ffffffffc0201934:	8082                	ret
		if (cur >= cur->next && (b > cur || b < cur->next))
ffffffffc0201936:	fcf764e3          	bltu	a4,a5,ffffffffc02018fe <slob_free+0x20>
ffffffffc020193a:	fcf472e3          	bgeu	s0,a5,ffffffffc02018fe <slob_free+0x20>
	if (b + b->units == cur->next)
ffffffffc020193e:	400c                	lw	a1,0(s0)
ffffffffc0201940:	00459693          	slli	a3,a1,0x4
ffffffffc0201944:	96a2                	add	a3,a3,s0
ffffffffc0201946:	fcd79ae3          	bne	a5,a3,ffffffffc020191a <slob_free+0x3c>
		b->units += cur->next->units;
ffffffffc020194a:	4394                	lw	a3,0(a5)
		b->next = cur->next->next;
ffffffffc020194c:	679c                	ld	a5,8(a5)
		b->units += cur->next->units;
ffffffffc020194e:	9db5                	addw	a1,a1,a3
ffffffffc0201950:	c00c                	sw	a1,0(s0)
	if (cur + cur->units == b)
ffffffffc0201952:	4314                	lw	a3,0(a4)
		b->next = cur->next->next;
ffffffffc0201954:	e41c                	sd	a5,8(s0)
	if (cur + cur->units == b)
ffffffffc0201956:	00469793          	slli	a5,a3,0x4
ffffffffc020195a:	97ba                	add	a5,a5,a4
ffffffffc020195c:	fcf416e3          	bne	s0,a5,ffffffffc0201928 <slob_free+0x4a>
		cur->units += b->units;
ffffffffc0201960:	401c                	lw	a5,0(s0)
		cur->next = b->next;
ffffffffc0201962:	640c                	ld	a1,8(s0)
	slobfree = cur;
ffffffffc0201964:	e218                	sd	a4,0(a2)
		cur->units += b->units;
ffffffffc0201966:	9ebd                	addw	a3,a3,a5
ffffffffc0201968:	c314                	sw	a3,0(a4)
		cur->next = b->next;
ffffffffc020196a:	e70c                	sd	a1,8(a4)
ffffffffc020196c:	d169                	beqz	a0,ffffffffc020192e <slob_free+0x50>
}
ffffffffc020196e:	6402                	ld	s0,0(sp)
ffffffffc0201970:	60a2                	ld	ra,8(sp)
ffffffffc0201972:	0141                	addi	sp,sp,16
        intr_enable();
ffffffffc0201974:	ff7fe06f          	j	ffffffffc020096a <intr_enable>
		b->units = SLOB_UNITS(size);
ffffffffc0201978:	25bd                	addiw	a1,a1,15
ffffffffc020197a:	8191                	srli	a1,a1,0x4
ffffffffc020197c:	c10c                	sw	a1,0(a0)
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc020197e:	100027f3          	csrr	a5,sstatus
ffffffffc0201982:	8b89                	andi	a5,a5,2
    return 0;
ffffffffc0201984:	4501                	li	a0,0
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0201986:	d7bd                	beqz	a5,ffffffffc02018f4 <slob_free+0x16>
        intr_disable();
ffffffffc0201988:	fe9fe0ef          	jal	ra,ffffffffc0200970 <intr_disable>
        return 1;
ffffffffc020198c:	4505                	li	a0,1
ffffffffc020198e:	b79d                	j	ffffffffc02018f4 <slob_free+0x16>
ffffffffc0201990:	8082                	ret

ffffffffc0201992 <__slob_get_free_pages.constprop.0>:
	struct Page *page = alloc_pages(1 << order);
ffffffffc0201992:	4785                	li	a5,1
static void *__slob_get_free_pages(gfp_t gfp, int order)
ffffffffc0201994:	1141                	addi	sp,sp,-16
	struct Page *page = alloc_pages(1 << order);
ffffffffc0201996:	00a7953b          	sllw	a0,a5,a0
static void *__slob_get_free_pages(gfp_t gfp, int order)
ffffffffc020199a:	e406                	sd	ra,8(sp)
	struct Page *page = alloc_pages(1 << order);
ffffffffc020199c:	43e000ef          	jal	ra,ffffffffc0201dda <alloc_pages>
	if (!page)
ffffffffc02019a0:	c91d                	beqz	a0,ffffffffc02019d6 <__slob_get_free_pages.constprop.0+0x44>
    return page - pages + nbase;
ffffffffc02019a2:	000df697          	auipc	a3,0xdf
ffffffffc02019a6:	8966b683          	ld	a3,-1898(a3) # ffffffffc02e0238 <pages>
ffffffffc02019aa:	8d15                	sub	a0,a0,a3
ffffffffc02019ac:	8519                	srai	a0,a0,0x6
ffffffffc02019ae:	00007697          	auipc	a3,0x7
ffffffffc02019b2:	d3a6b683          	ld	a3,-710(a3) # ffffffffc02086e8 <nbase>
ffffffffc02019b6:	9536                	add	a0,a0,a3
    return KADDR(page2pa(page));
ffffffffc02019b8:	00c51793          	slli	a5,a0,0xc
ffffffffc02019bc:	83b1                	srli	a5,a5,0xc
ffffffffc02019be:	000df717          	auipc	a4,0xdf
ffffffffc02019c2:	87273703          	ld	a4,-1934(a4) # ffffffffc02e0230 <npage>
    return page2ppn(page) << PGSHIFT;
ffffffffc02019c6:	0532                	slli	a0,a0,0xc
    return KADDR(page2pa(page));
ffffffffc02019c8:	00e7fa63          	bgeu	a5,a4,ffffffffc02019dc <__slob_get_free_pages.constprop.0+0x4a>
ffffffffc02019cc:	000df697          	auipc	a3,0xdf
ffffffffc02019d0:	87c6b683          	ld	a3,-1924(a3) # ffffffffc02e0248 <va_pa_offset>
ffffffffc02019d4:	9536                	add	a0,a0,a3
}
ffffffffc02019d6:	60a2                	ld	ra,8(sp)
ffffffffc02019d8:	0141                	addi	sp,sp,16
ffffffffc02019da:	8082                	ret
ffffffffc02019dc:	86aa                	mv	a3,a0
ffffffffc02019de:	00005617          	auipc	a2,0x5
ffffffffc02019e2:	0d260613          	addi	a2,a2,210 # ffffffffc0206ab0 <default_pmm_manager+0x38>
ffffffffc02019e6:	07100593          	li	a1,113
ffffffffc02019ea:	00005517          	auipc	a0,0x5
ffffffffc02019ee:	0ee50513          	addi	a0,a0,238 # ffffffffc0206ad8 <default_pmm_manager+0x60>
ffffffffc02019f2:	a63fe0ef          	jal	ra,ffffffffc0200454 <__panic>

ffffffffc02019f6 <slob_alloc.constprop.0>:
static void *slob_alloc(size_t size, gfp_t gfp, int align)
ffffffffc02019f6:	1101                	addi	sp,sp,-32
ffffffffc02019f8:	ec06                	sd	ra,24(sp)
ffffffffc02019fa:	e822                	sd	s0,16(sp)
ffffffffc02019fc:	e426                	sd	s1,8(sp)
ffffffffc02019fe:	e04a                	sd	s2,0(sp)
	assert((size + SLOB_UNIT) < PAGE_SIZE);
ffffffffc0201a00:	01050713          	addi	a4,a0,16
ffffffffc0201a04:	6785                	lui	a5,0x1
ffffffffc0201a06:	0cf77363          	bgeu	a4,a5,ffffffffc0201acc <slob_alloc.constprop.0+0xd6>
	int delta = 0, units = SLOB_UNITS(size);
ffffffffc0201a0a:	00f50493          	addi	s1,a0,15
ffffffffc0201a0e:	8091                	srli	s1,s1,0x4
ffffffffc0201a10:	2481                	sext.w	s1,s1
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0201a12:	10002673          	csrr	a2,sstatus
ffffffffc0201a16:	8a09                	andi	a2,a2,2
ffffffffc0201a18:	e25d                	bnez	a2,ffffffffc0201abe <slob_alloc.constprop.0+0xc8>
	prev = slobfree;
ffffffffc0201a1a:	000da917          	auipc	s2,0xda
ffffffffc0201a1e:	36690913          	addi	s2,s2,870 # ffffffffc02dbd80 <slobfree>
ffffffffc0201a22:	00093683          	ld	a3,0(s2)
	for (cur = prev->next;; prev = cur, cur = cur->next)
ffffffffc0201a26:	669c                	ld	a5,8(a3)
		if (cur->units >= units + delta)
ffffffffc0201a28:	4398                	lw	a4,0(a5)
ffffffffc0201a2a:	08975e63          	bge	a4,s1,ffffffffc0201ac6 <slob_alloc.constprop.0+0xd0>
		if (cur == slobfree)
ffffffffc0201a2e:	00f68b63          	beq	a3,a5,ffffffffc0201a44 <slob_alloc.constprop.0+0x4e>
	for (cur = prev->next;; prev = cur, cur = cur->next)
ffffffffc0201a32:	6780                	ld	s0,8(a5)
		if (cur->units >= units + delta)
ffffffffc0201a34:	4018                	lw	a4,0(s0)
ffffffffc0201a36:	02975a63          	bge	a4,s1,ffffffffc0201a6a <slob_alloc.constprop.0+0x74>
		if (cur == slobfree)
ffffffffc0201a3a:	00093683          	ld	a3,0(s2)
ffffffffc0201a3e:	87a2                	mv	a5,s0
ffffffffc0201a40:	fef699e3          	bne	a3,a5,ffffffffc0201a32 <slob_alloc.constprop.0+0x3c>
    if (flag)
ffffffffc0201a44:	ee31                	bnez	a2,ffffffffc0201aa0 <slob_alloc.constprop.0+0xaa>
			cur = (slob_t *)__slob_get_free_page(gfp);
ffffffffc0201a46:	4501                	li	a0,0
ffffffffc0201a48:	f4bff0ef          	jal	ra,ffffffffc0201992 <__slob_get_free_pages.constprop.0>
ffffffffc0201a4c:	842a                	mv	s0,a0
			if (!cur)
ffffffffc0201a4e:	cd05                	beqz	a0,ffffffffc0201a86 <slob_alloc.constprop.0+0x90>
			slob_free(cur, PAGE_SIZE);
ffffffffc0201a50:	6585                	lui	a1,0x1
ffffffffc0201a52:	e8dff0ef          	jal	ra,ffffffffc02018de <slob_free>
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0201a56:	10002673          	csrr	a2,sstatus
ffffffffc0201a5a:	8a09                	andi	a2,a2,2
ffffffffc0201a5c:	ee05                	bnez	a2,ffffffffc0201a94 <slob_alloc.constprop.0+0x9e>
			cur = slobfree;
ffffffffc0201a5e:	00093783          	ld	a5,0(s2)
	for (cur = prev->next;; prev = cur, cur = cur->next)
ffffffffc0201a62:	6780                	ld	s0,8(a5)
		if (cur->units >= units + delta)
ffffffffc0201a64:	4018                	lw	a4,0(s0)
ffffffffc0201a66:	fc974ae3          	blt	a4,s1,ffffffffc0201a3a <slob_alloc.constprop.0+0x44>
			if (cur->units == units)	/* exact fit? */
ffffffffc0201a6a:	04e48763          	beq	s1,a4,ffffffffc0201ab8 <slob_alloc.constprop.0+0xc2>
				prev->next = cur + units;
ffffffffc0201a6e:	00449693          	slli	a3,s1,0x4
ffffffffc0201a72:	96a2                	add	a3,a3,s0
ffffffffc0201a74:	e794                	sd	a3,8(a5)
				prev->next->next = cur->next;
ffffffffc0201a76:	640c                	ld	a1,8(s0)
				prev->next->units = cur->units - units;
ffffffffc0201a78:	9f05                	subw	a4,a4,s1
ffffffffc0201a7a:	c298                	sw	a4,0(a3)
				prev->next->next = cur->next;
ffffffffc0201a7c:	e68c                	sd	a1,8(a3)
				cur->units = units;
ffffffffc0201a7e:	c004                	sw	s1,0(s0)
			slobfree = prev;
ffffffffc0201a80:	00f93023          	sd	a5,0(s2)
    if (flag)
ffffffffc0201a84:	e20d                	bnez	a2,ffffffffc0201aa6 <slob_alloc.constprop.0+0xb0>
}
ffffffffc0201a86:	60e2                	ld	ra,24(sp)
ffffffffc0201a88:	8522                	mv	a0,s0
ffffffffc0201a8a:	6442                	ld	s0,16(sp)
ffffffffc0201a8c:	64a2                	ld	s1,8(sp)
ffffffffc0201a8e:	6902                	ld	s2,0(sp)
ffffffffc0201a90:	6105                	addi	sp,sp,32
ffffffffc0201a92:	8082                	ret
        intr_disable();
ffffffffc0201a94:	eddfe0ef          	jal	ra,ffffffffc0200970 <intr_disable>
			cur = slobfree;
ffffffffc0201a98:	00093783          	ld	a5,0(s2)
        return 1;
ffffffffc0201a9c:	4605                	li	a2,1
ffffffffc0201a9e:	b7d1                	j	ffffffffc0201a62 <slob_alloc.constprop.0+0x6c>
        intr_enable();
ffffffffc0201aa0:	ecbfe0ef          	jal	ra,ffffffffc020096a <intr_enable>
ffffffffc0201aa4:	b74d                	j	ffffffffc0201a46 <slob_alloc.constprop.0+0x50>
ffffffffc0201aa6:	ec5fe0ef          	jal	ra,ffffffffc020096a <intr_enable>
}
ffffffffc0201aaa:	60e2                	ld	ra,24(sp)
ffffffffc0201aac:	8522                	mv	a0,s0
ffffffffc0201aae:	6442                	ld	s0,16(sp)
ffffffffc0201ab0:	64a2                	ld	s1,8(sp)
ffffffffc0201ab2:	6902                	ld	s2,0(sp)
ffffffffc0201ab4:	6105                	addi	sp,sp,32
ffffffffc0201ab6:	8082                	ret
				prev->next = cur->next; /* unlink */
ffffffffc0201ab8:	6418                	ld	a4,8(s0)
ffffffffc0201aba:	e798                	sd	a4,8(a5)
ffffffffc0201abc:	b7d1                	j	ffffffffc0201a80 <slob_alloc.constprop.0+0x8a>
        intr_disable();
ffffffffc0201abe:	eb3fe0ef          	jal	ra,ffffffffc0200970 <intr_disable>
        return 1;
ffffffffc0201ac2:	4605                	li	a2,1
ffffffffc0201ac4:	bf99                	j	ffffffffc0201a1a <slob_alloc.constprop.0+0x24>
		if (cur->units >= units + delta)
ffffffffc0201ac6:	843e                	mv	s0,a5
ffffffffc0201ac8:	87b6                	mv	a5,a3
ffffffffc0201aca:	b745                	j	ffffffffc0201a6a <slob_alloc.constprop.0+0x74>
	assert((size + SLOB_UNIT) < PAGE_SIZE);
ffffffffc0201acc:	00005697          	auipc	a3,0x5
ffffffffc0201ad0:	01c68693          	addi	a3,a3,28 # ffffffffc0206ae8 <default_pmm_manager+0x70>
ffffffffc0201ad4:	00005617          	auipc	a2,0x5
ffffffffc0201ad8:	bf460613          	addi	a2,a2,-1036 # ffffffffc02066c8 <commands+0x5f0>
ffffffffc0201adc:	06300593          	li	a1,99
ffffffffc0201ae0:	00005517          	auipc	a0,0x5
ffffffffc0201ae4:	02850513          	addi	a0,a0,40 # ffffffffc0206b08 <default_pmm_manager+0x90>
ffffffffc0201ae8:	96dfe0ef          	jal	ra,ffffffffc0200454 <__panic>

ffffffffc0201aec <kmalloc_init>:
	cprintf("use SLOB allocator\n");
}

inline void
kmalloc_init(void)
{
ffffffffc0201aec:	1141                	addi	sp,sp,-16
	cprintf("use SLOB allocator\n");
ffffffffc0201aee:	00005517          	auipc	a0,0x5
ffffffffc0201af2:	03250513          	addi	a0,a0,50 # ffffffffc0206b20 <default_pmm_manager+0xa8>
{
ffffffffc0201af6:	e406                	sd	ra,8(sp)
	cprintf("use SLOB allocator\n");
ffffffffc0201af8:	ea0fe0ef          	jal	ra,ffffffffc0200198 <cprintf>
	slob_init();
	cprintf("kmalloc_init() succeeded!\n");
}
ffffffffc0201afc:	60a2                	ld	ra,8(sp)
	cprintf("kmalloc_init() succeeded!\n");
ffffffffc0201afe:	00005517          	auipc	a0,0x5
ffffffffc0201b02:	03a50513          	addi	a0,a0,58 # ffffffffc0206b38 <default_pmm_manager+0xc0>
}
ffffffffc0201b06:	0141                	addi	sp,sp,16
	cprintf("kmalloc_init() succeeded!\n");
ffffffffc0201b08:	e90fe06f          	j	ffffffffc0200198 <cprintf>

ffffffffc0201b0c <kmalloc>:
	return 0;
}

void *
kmalloc(size_t size)
{
ffffffffc0201b0c:	1101                	addi	sp,sp,-32
ffffffffc0201b0e:	e04a                	sd	s2,0(sp)
	if (size < PAGE_SIZE - SLOB_UNIT)
ffffffffc0201b10:	6905                	lui	s2,0x1
{
ffffffffc0201b12:	e822                	sd	s0,16(sp)
ffffffffc0201b14:	ec06                	sd	ra,24(sp)
ffffffffc0201b16:	e426                	sd	s1,8(sp)
	if (size < PAGE_SIZE - SLOB_UNIT)
ffffffffc0201b18:	fef90793          	addi	a5,s2,-17 # fef <_binary_obj___user_faultread_out_size-0x9141>
{
ffffffffc0201b1c:	842a                	mv	s0,a0
	if (size < PAGE_SIZE - SLOB_UNIT)
ffffffffc0201b1e:	04a7f963          	bgeu	a5,a0,ffffffffc0201b70 <kmalloc+0x64>
	bb = slob_alloc(sizeof(bigblock_t), gfp, 0);
ffffffffc0201b22:	4561                	li	a0,24
ffffffffc0201b24:	ed3ff0ef          	jal	ra,ffffffffc02019f6 <slob_alloc.constprop.0>
ffffffffc0201b28:	84aa                	mv	s1,a0
	if (!bb)
ffffffffc0201b2a:	c929                	beqz	a0,ffffffffc0201b7c <kmalloc+0x70>
	bb->order = find_order(size);
ffffffffc0201b2c:	0004079b          	sext.w	a5,s0
	int order = 0;
ffffffffc0201b30:	4501                	li	a0,0
	for (; size > 4096; size >>= 1)
ffffffffc0201b32:	00f95763          	bge	s2,a5,ffffffffc0201b40 <kmalloc+0x34>
ffffffffc0201b36:	6705                	lui	a4,0x1
ffffffffc0201b38:	8785                	srai	a5,a5,0x1
		order++;
ffffffffc0201b3a:	2505                	addiw	a0,a0,1
	for (; size > 4096; size >>= 1)
ffffffffc0201b3c:	fef74ee3          	blt	a4,a5,ffffffffc0201b38 <kmalloc+0x2c>
	bb->order = find_order(size);
ffffffffc0201b40:	c088                	sw	a0,0(s1)
	bb->pages = (void *)__slob_get_free_pages(gfp, bb->order);
ffffffffc0201b42:	e51ff0ef          	jal	ra,ffffffffc0201992 <__slob_get_free_pages.constprop.0>
ffffffffc0201b46:	e488                	sd	a0,8(s1)
ffffffffc0201b48:	842a                	mv	s0,a0
	if (bb->pages)
ffffffffc0201b4a:	c525                	beqz	a0,ffffffffc0201bb2 <kmalloc+0xa6>
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0201b4c:	100027f3          	csrr	a5,sstatus
ffffffffc0201b50:	8b89                	andi	a5,a5,2
ffffffffc0201b52:	ef8d                	bnez	a5,ffffffffc0201b8c <kmalloc+0x80>
		bb->next = bigblocks;
ffffffffc0201b54:	000de797          	auipc	a5,0xde
ffffffffc0201b58:	6c478793          	addi	a5,a5,1732 # ffffffffc02e0218 <bigblocks>
ffffffffc0201b5c:	6398                	ld	a4,0(a5)
		bigblocks = bb;
ffffffffc0201b5e:	e384                	sd	s1,0(a5)
		bb->next = bigblocks;
ffffffffc0201b60:	e898                	sd	a4,16(s1)
	return __kmalloc(size, 0);
}
ffffffffc0201b62:	60e2                	ld	ra,24(sp)
ffffffffc0201b64:	8522                	mv	a0,s0
ffffffffc0201b66:	6442                	ld	s0,16(sp)
ffffffffc0201b68:	64a2                	ld	s1,8(sp)
ffffffffc0201b6a:	6902                	ld	s2,0(sp)
ffffffffc0201b6c:	6105                	addi	sp,sp,32
ffffffffc0201b6e:	8082                	ret
		m = slob_alloc(size + SLOB_UNIT, gfp, 0);
ffffffffc0201b70:	0541                	addi	a0,a0,16
ffffffffc0201b72:	e85ff0ef          	jal	ra,ffffffffc02019f6 <slob_alloc.constprop.0>
		return m ? (void *)(m + 1) : 0;
ffffffffc0201b76:	01050413          	addi	s0,a0,16
ffffffffc0201b7a:	f565                	bnez	a0,ffffffffc0201b62 <kmalloc+0x56>
ffffffffc0201b7c:	4401                	li	s0,0
}
ffffffffc0201b7e:	60e2                	ld	ra,24(sp)
ffffffffc0201b80:	8522                	mv	a0,s0
ffffffffc0201b82:	6442                	ld	s0,16(sp)
ffffffffc0201b84:	64a2                	ld	s1,8(sp)
ffffffffc0201b86:	6902                	ld	s2,0(sp)
ffffffffc0201b88:	6105                	addi	sp,sp,32
ffffffffc0201b8a:	8082                	ret
        intr_disable();
ffffffffc0201b8c:	de5fe0ef          	jal	ra,ffffffffc0200970 <intr_disable>
		bb->next = bigblocks;
ffffffffc0201b90:	000de797          	auipc	a5,0xde
ffffffffc0201b94:	68878793          	addi	a5,a5,1672 # ffffffffc02e0218 <bigblocks>
ffffffffc0201b98:	6398                	ld	a4,0(a5)
		bigblocks = bb;
ffffffffc0201b9a:	e384                	sd	s1,0(a5)
		bb->next = bigblocks;
ffffffffc0201b9c:	e898                	sd	a4,16(s1)
        intr_enable();
ffffffffc0201b9e:	dcdfe0ef          	jal	ra,ffffffffc020096a <intr_enable>
		return bb->pages;
ffffffffc0201ba2:	6480                	ld	s0,8(s1)
}
ffffffffc0201ba4:	60e2                	ld	ra,24(sp)
ffffffffc0201ba6:	64a2                	ld	s1,8(sp)
ffffffffc0201ba8:	8522                	mv	a0,s0
ffffffffc0201baa:	6442                	ld	s0,16(sp)
ffffffffc0201bac:	6902                	ld	s2,0(sp)
ffffffffc0201bae:	6105                	addi	sp,sp,32
ffffffffc0201bb0:	8082                	ret
	slob_free(bb, sizeof(bigblock_t));
ffffffffc0201bb2:	45e1                	li	a1,24
ffffffffc0201bb4:	8526                	mv	a0,s1
ffffffffc0201bb6:	d29ff0ef          	jal	ra,ffffffffc02018de <slob_free>
	return __kmalloc(size, 0);
ffffffffc0201bba:	b765                	j	ffffffffc0201b62 <kmalloc+0x56>

ffffffffc0201bbc <kfree>:
void kfree(void *block)
{
	bigblock_t *bb, **last = &bigblocks;
	unsigned long flags;

	if (!block)
ffffffffc0201bbc:	c169                	beqz	a0,ffffffffc0201c7e <kfree+0xc2>
{
ffffffffc0201bbe:	1101                	addi	sp,sp,-32
ffffffffc0201bc0:	e822                	sd	s0,16(sp)
ffffffffc0201bc2:	ec06                	sd	ra,24(sp)
ffffffffc0201bc4:	e426                	sd	s1,8(sp)
		return;

	if (!((unsigned long)block & (PAGE_SIZE - 1)))
ffffffffc0201bc6:	03451793          	slli	a5,a0,0x34
ffffffffc0201bca:	842a                	mv	s0,a0
ffffffffc0201bcc:	e3d9                	bnez	a5,ffffffffc0201c52 <kfree+0x96>
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0201bce:	100027f3          	csrr	a5,sstatus
ffffffffc0201bd2:	8b89                	andi	a5,a5,2
ffffffffc0201bd4:	e7d9                	bnez	a5,ffffffffc0201c62 <kfree+0xa6>
	{
		/* might be on the big block list */
		spin_lock_irqsave(&block_lock, flags);
		for (bb = bigblocks; bb; last = &bb->next, bb = bb->next)
ffffffffc0201bd6:	000de797          	auipc	a5,0xde
ffffffffc0201bda:	6427b783          	ld	a5,1602(a5) # ffffffffc02e0218 <bigblocks>
    return 0;
ffffffffc0201bde:	4601                	li	a2,0
ffffffffc0201be0:	cbad                	beqz	a5,ffffffffc0201c52 <kfree+0x96>
	bigblock_t *bb, **last = &bigblocks;
ffffffffc0201be2:	000de697          	auipc	a3,0xde
ffffffffc0201be6:	63668693          	addi	a3,a3,1590 # ffffffffc02e0218 <bigblocks>
ffffffffc0201bea:	a021                	j	ffffffffc0201bf2 <kfree+0x36>
		for (bb = bigblocks; bb; last = &bb->next, bb = bb->next)
ffffffffc0201bec:	01048693          	addi	a3,s1,16
ffffffffc0201bf0:	c3a5                	beqz	a5,ffffffffc0201c50 <kfree+0x94>
		{
			if (bb->pages == block)
ffffffffc0201bf2:	6798                	ld	a4,8(a5)
ffffffffc0201bf4:	84be                	mv	s1,a5
			{
				*last = bb->next;
ffffffffc0201bf6:	6b9c                	ld	a5,16(a5)
			if (bb->pages == block)
ffffffffc0201bf8:	fe871ae3          	bne	a4,s0,ffffffffc0201bec <kfree+0x30>
				*last = bb->next;
ffffffffc0201bfc:	e29c                	sd	a5,0(a3)
    if (flag)
ffffffffc0201bfe:	ee2d                	bnez	a2,ffffffffc0201c78 <kfree+0xbc>
    return pa2page(PADDR(kva));
ffffffffc0201c00:	c02007b7          	lui	a5,0xc0200
				spin_unlock_irqrestore(&block_lock, flags);
				__slob_free_pages((unsigned long)block, bb->order);
ffffffffc0201c04:	4098                	lw	a4,0(s1)
ffffffffc0201c06:	08f46963          	bltu	s0,a5,ffffffffc0201c98 <kfree+0xdc>
ffffffffc0201c0a:	000de697          	auipc	a3,0xde
ffffffffc0201c0e:	63e6b683          	ld	a3,1598(a3) # ffffffffc02e0248 <va_pa_offset>
ffffffffc0201c12:	8c15                	sub	s0,s0,a3
    if (PPN(pa) >= npage)
ffffffffc0201c14:	8031                	srli	s0,s0,0xc
ffffffffc0201c16:	000de797          	auipc	a5,0xde
ffffffffc0201c1a:	61a7b783          	ld	a5,1562(a5) # ffffffffc02e0230 <npage>
ffffffffc0201c1e:	06f47163          	bgeu	s0,a5,ffffffffc0201c80 <kfree+0xc4>
    return &pages[PPN(pa) - nbase];
ffffffffc0201c22:	00007517          	auipc	a0,0x7
ffffffffc0201c26:	ac653503          	ld	a0,-1338(a0) # ffffffffc02086e8 <nbase>
ffffffffc0201c2a:	8c09                	sub	s0,s0,a0
ffffffffc0201c2c:	041a                	slli	s0,s0,0x6
	free_pages(kva2page(kva), 1 << order);
ffffffffc0201c2e:	000de517          	auipc	a0,0xde
ffffffffc0201c32:	60a53503          	ld	a0,1546(a0) # ffffffffc02e0238 <pages>
ffffffffc0201c36:	4585                	li	a1,1
ffffffffc0201c38:	9522                	add	a0,a0,s0
ffffffffc0201c3a:	00e595bb          	sllw	a1,a1,a4
ffffffffc0201c3e:	1da000ef          	jal	ra,ffffffffc0201e18 <free_pages>
		spin_unlock_irqrestore(&block_lock, flags);
	}

	slob_free((slob_t *)block - 1, 0);
	return;
}
ffffffffc0201c42:	6442                	ld	s0,16(sp)
ffffffffc0201c44:	60e2                	ld	ra,24(sp)
				slob_free(bb, sizeof(bigblock_t));
ffffffffc0201c46:	8526                	mv	a0,s1
}
ffffffffc0201c48:	64a2                	ld	s1,8(sp)
				slob_free(bb, sizeof(bigblock_t));
ffffffffc0201c4a:	45e1                	li	a1,24
}
ffffffffc0201c4c:	6105                	addi	sp,sp,32
	slob_free((slob_t *)block - 1, 0);
ffffffffc0201c4e:	b941                	j	ffffffffc02018de <slob_free>
ffffffffc0201c50:	e20d                	bnez	a2,ffffffffc0201c72 <kfree+0xb6>
ffffffffc0201c52:	ff040513          	addi	a0,s0,-16
}
ffffffffc0201c56:	6442                	ld	s0,16(sp)
ffffffffc0201c58:	60e2                	ld	ra,24(sp)
ffffffffc0201c5a:	64a2                	ld	s1,8(sp)
	slob_free((slob_t *)block - 1, 0);
ffffffffc0201c5c:	4581                	li	a1,0
}
ffffffffc0201c5e:	6105                	addi	sp,sp,32
	slob_free((slob_t *)block - 1, 0);
ffffffffc0201c60:	b9bd                	j	ffffffffc02018de <slob_free>
        intr_disable();
ffffffffc0201c62:	d0ffe0ef          	jal	ra,ffffffffc0200970 <intr_disable>
		for (bb = bigblocks; bb; last = &bb->next, bb = bb->next)
ffffffffc0201c66:	000de797          	auipc	a5,0xde
ffffffffc0201c6a:	5b27b783          	ld	a5,1458(a5) # ffffffffc02e0218 <bigblocks>
        return 1;
ffffffffc0201c6e:	4605                	li	a2,1
ffffffffc0201c70:	fbad                	bnez	a5,ffffffffc0201be2 <kfree+0x26>
        intr_enable();
ffffffffc0201c72:	cf9fe0ef          	jal	ra,ffffffffc020096a <intr_enable>
ffffffffc0201c76:	bff1                	j	ffffffffc0201c52 <kfree+0x96>
ffffffffc0201c78:	cf3fe0ef          	jal	ra,ffffffffc020096a <intr_enable>
ffffffffc0201c7c:	b751                	j	ffffffffc0201c00 <kfree+0x44>
ffffffffc0201c7e:	8082                	ret
        panic("pa2page called with invalid pa");
ffffffffc0201c80:	00005617          	auipc	a2,0x5
ffffffffc0201c84:	f0060613          	addi	a2,a2,-256 # ffffffffc0206b80 <default_pmm_manager+0x108>
ffffffffc0201c88:	06900593          	li	a1,105
ffffffffc0201c8c:	00005517          	auipc	a0,0x5
ffffffffc0201c90:	e4c50513          	addi	a0,a0,-436 # ffffffffc0206ad8 <default_pmm_manager+0x60>
ffffffffc0201c94:	fc0fe0ef          	jal	ra,ffffffffc0200454 <__panic>
    return pa2page(PADDR(kva));
ffffffffc0201c98:	86a2                	mv	a3,s0
ffffffffc0201c9a:	00005617          	auipc	a2,0x5
ffffffffc0201c9e:	ebe60613          	addi	a2,a2,-322 # ffffffffc0206b58 <default_pmm_manager+0xe0>
ffffffffc0201ca2:	07700593          	li	a1,119
ffffffffc0201ca6:	00005517          	auipc	a0,0x5
ffffffffc0201caa:	e3250513          	addi	a0,a0,-462 # ffffffffc0206ad8 <default_pmm_manager+0x60>
ffffffffc0201cae:	fa6fe0ef          	jal	ra,ffffffffc0200454 <__panic>

ffffffffc0201cb2 <print_pgtable>:
    }
    return 0;
}

static void print_pgtable(pte_t *table, int level, uintptr_t base)
{
ffffffffc0201cb2:	711d                	addi	sp,sp,-96
    for (size_t i = 0; i < NPTEENTRY; i++)
    {
        pte_t pte = table[i];
        if (!(pte & PTE_V)) continue;
        uintptr_t la = base | (i << (PGSHIFT + 9 * level));
ffffffffc0201cb4:	0035979b          	slliw	a5,a1,0x3
{
ffffffffc0201cb8:	e0ca                	sd	s2,64(sp)
ffffffffc0201cba:	f852                	sd	s4,48(sp)
        uintptr_t la = base | (i << (PGSHIFT + 9 * level));
ffffffffc0201cbc:	9fad                	addw	a5,a5,a1
        if (la & (1UL << 38)) la |= ~((1UL << 39) - 1);
ffffffffc0201cbe:	4905                	li	s2,1
ffffffffc0201cc0:	5a7d                	li	s4,-1
{
ffffffffc0201cc2:	e8a2                	sd	s0,80(sp)
ffffffffc0201cc4:	e4a6                	sd	s1,72(sp)
ffffffffc0201cc6:	fc4e                	sd	s3,56(sp)
ffffffffc0201cc8:	f456                	sd	s5,40(sp)
ffffffffc0201cca:	f05a                	sd	s6,32(sp)
ffffffffc0201ccc:	ec5e                	sd	s7,24(sp)
ffffffffc0201cce:	e862                	sd	s8,16(sp)
ffffffffc0201cd0:	e466                	sd	s9,8(sp)
ffffffffc0201cd2:	ec86                	sd	ra,88(sp)
ffffffffc0201cd4:	842e                	mv	s0,a1
ffffffffc0201cd6:	89b2                	mv	s3,a2
ffffffffc0201cd8:	00c7849b          	addiw	s1,a5,12
ffffffffc0201cdc:	8caa                	mv	s9,a0
    for (size_t i = 0; i < NPTEENTRY; i++)
ffffffffc0201cde:	4c01                	li	s8,0
        if (la & (1UL << 38)) la |= ~((1UL << 39) - 1);
ffffffffc0201ce0:	191a                	slli	s2,s2,0x26
        if (pte & (PTE_R | PTE_W | PTE_X))
            cprintf("L%d va=%016lx pa=%016lx flags=%03lx\n", level,
                    (unsigned long)la, (unsigned long)PTE_ADDR(pte),
                    (unsigned long)(pte & 0x3ff));
        else if (level > 0)
            print_pgtable(KADDR(PTE_ADDR(pte)), level - 1, la);
ffffffffc0201ce2:	000deb97          	auipc	s7,0xde
ffffffffc0201ce6:	54eb8b93          	addi	s7,s7,1358 # ffffffffc02e0230 <npage>
ffffffffc0201cea:	fff58b1b          	addiw	s6,a1,-1
ffffffffc0201cee:	000dea97          	auipc	s5,0xde
ffffffffc0201cf2:	55aa8a93          	addi	s5,s5,1370 # ffffffffc02e0248 <va_pa_offset>
        if (la & (1UL << 38)) la |= ~((1UL << 39) - 1);
ffffffffc0201cf6:	1a1e                	slli	s4,s4,0x27
ffffffffc0201cf8:	a03d                	j	ffffffffc0201d26 <print_pgtable+0x74>
        else if (level > 0)
ffffffffc0201cfa:	c005                	beqz	s0,ffffffffc0201d1a <print_pgtable+0x68>
            print_pgtable(KADDR(PTE_ADDR(pte)), level - 1, la);
ffffffffc0201cfc:	070a                	slli	a4,a4,0x2
ffffffffc0201cfe:	757d                	lui	a0,0xfffff
ffffffffc0201d00:	000bb683          	ld	a3,0(s7)
ffffffffc0201d04:	8f69                	and	a4,a4,a0
ffffffffc0201d06:	00c75793          	srli	a5,a4,0xc
ffffffffc0201d0a:	06d7ff63          	bgeu	a5,a3,ffffffffc0201d88 <print_pgtable+0xd6>
ffffffffc0201d0e:	000ab503          	ld	a0,0(s5)
ffffffffc0201d12:	85da                	mv	a1,s6
ffffffffc0201d14:	953a                	add	a0,a0,a4
ffffffffc0201d16:	f9dff0ef          	jal	ra,ffffffffc0201cb2 <print_pgtable>
    for (size_t i = 0; i < NPTEENTRY; i++)
ffffffffc0201d1a:	0c05                	addi	s8,s8,1
ffffffffc0201d1c:	20000793          	li	a5,512
ffffffffc0201d20:	0ca1                	addi	s9,s9,8
ffffffffc0201d22:	04fc0663          	beq	s8,a5,ffffffffc0201d6e <print_pgtable+0xbc>
        pte_t pte = table[i];
ffffffffc0201d26:	000cb703          	ld	a4,0(s9)
        if (!(pte & PTE_V)) continue;
ffffffffc0201d2a:	00177793          	andi	a5,a4,1
ffffffffc0201d2e:	d7f5                	beqz	a5,ffffffffc0201d1a <print_pgtable+0x68>
        uintptr_t la = base | (i << (PGSHIFT + 9 * level));
ffffffffc0201d30:	009c1633          	sll	a2,s8,s1
ffffffffc0201d34:	01366633          	or	a2,a2,s3
        if (la & (1UL << 38)) la |= ~((1UL << 39) - 1);
ffffffffc0201d38:	012677b3          	and	a5,a2,s2
ffffffffc0201d3c:	c399                	beqz	a5,ffffffffc0201d42 <print_pgtable+0x90>
ffffffffc0201d3e:	01466633          	or	a2,a2,s4
        if (pte & (PTE_R | PTE_W | PTE_X))
ffffffffc0201d42:	00e77793          	andi	a5,a4,14
ffffffffc0201d46:	dbd5                	beqz	a5,ffffffffc0201cfa <print_pgtable+0x48>
            cprintf("L%d va=%016lx pa=%016lx flags=%03lx\n", level,
ffffffffc0201d48:	77fd                	lui	a5,0xfffff
                    (unsigned long)la, (unsigned long)PTE_ADDR(pte),
ffffffffc0201d4a:	00271693          	slli	a3,a4,0x2
            cprintf("L%d va=%016lx pa=%016lx flags=%03lx\n", level,
ffffffffc0201d4e:	8efd                	and	a3,a3,a5
ffffffffc0201d50:	3ff77713          	andi	a4,a4,1023
ffffffffc0201d54:	85a2                	mv	a1,s0
ffffffffc0201d56:	00005517          	auipc	a0,0x5
ffffffffc0201d5a:	e4a50513          	addi	a0,a0,-438 # ffffffffc0206ba0 <default_pmm_manager+0x128>
ffffffffc0201d5e:	c3afe0ef          	jal	ra,ffffffffc0200198 <cprintf>
    for (size_t i = 0; i < NPTEENTRY; i++)
ffffffffc0201d62:	0c05                	addi	s8,s8,1
ffffffffc0201d64:	20000793          	li	a5,512
ffffffffc0201d68:	0ca1                	addi	s9,s9,8
ffffffffc0201d6a:	fafc1ee3          	bne	s8,a5,ffffffffc0201d26 <print_pgtable+0x74>
    }
}
ffffffffc0201d6e:	60e6                	ld	ra,88(sp)
ffffffffc0201d70:	6446                	ld	s0,80(sp)
ffffffffc0201d72:	64a6                	ld	s1,72(sp)
ffffffffc0201d74:	6906                	ld	s2,64(sp)
ffffffffc0201d76:	79e2                	ld	s3,56(sp)
ffffffffc0201d78:	7a42                	ld	s4,48(sp)
ffffffffc0201d7a:	7aa2                	ld	s5,40(sp)
ffffffffc0201d7c:	7b02                	ld	s6,32(sp)
ffffffffc0201d7e:	6be2                	ld	s7,24(sp)
ffffffffc0201d80:	6c42                	ld	s8,16(sp)
ffffffffc0201d82:	6ca2                	ld	s9,8(sp)
ffffffffc0201d84:	6125                	addi	sp,sp,96
ffffffffc0201d86:	8082                	ret
            print_pgtable(KADDR(PTE_ADDR(pte)), level - 1, la);
ffffffffc0201d88:	86ba                	mv	a3,a4
ffffffffc0201d8a:	00005617          	auipc	a2,0x5
ffffffffc0201d8e:	d2660613          	addi	a2,a2,-730 # ffffffffc0206ab0 <default_pmm_manager+0x38>
ffffffffc0201d92:	20000593          	li	a1,512
ffffffffc0201d96:	00005517          	auipc	a0,0x5
ffffffffc0201d9a:	e3250513          	addi	a0,a0,-462 # ffffffffc0206bc8 <default_pmm_manager+0x150>
ffffffffc0201d9e:	eb6fe0ef          	jal	ra,ffffffffc0200454 <__panic>

ffffffffc0201da2 <pa2page.part.0>:
pa2page(uintptr_t pa)
ffffffffc0201da2:	1141                	addi	sp,sp,-16
        panic("pa2page called with invalid pa");
ffffffffc0201da4:	00005617          	auipc	a2,0x5
ffffffffc0201da8:	ddc60613          	addi	a2,a2,-548 # ffffffffc0206b80 <default_pmm_manager+0x108>
ffffffffc0201dac:	06900593          	li	a1,105
ffffffffc0201db0:	00005517          	auipc	a0,0x5
ffffffffc0201db4:	d2850513          	addi	a0,a0,-728 # ffffffffc0206ad8 <default_pmm_manager+0x60>
pa2page(uintptr_t pa)
ffffffffc0201db8:	e406                	sd	ra,8(sp)
        panic("pa2page called with invalid pa");
ffffffffc0201dba:	e9afe0ef          	jal	ra,ffffffffc0200454 <__panic>

ffffffffc0201dbe <pte2page.part.0>:
pte2page(pte_t pte)
ffffffffc0201dbe:	1141                	addi	sp,sp,-16
        panic("pte2page called with invalid pte");
ffffffffc0201dc0:	00005617          	auipc	a2,0x5
ffffffffc0201dc4:	e1860613          	addi	a2,a2,-488 # ffffffffc0206bd8 <default_pmm_manager+0x160>
ffffffffc0201dc8:	07f00593          	li	a1,127
ffffffffc0201dcc:	00005517          	auipc	a0,0x5
ffffffffc0201dd0:	d0c50513          	addi	a0,a0,-756 # ffffffffc0206ad8 <default_pmm_manager+0x60>
pte2page(pte_t pte)
ffffffffc0201dd4:	e406                	sd	ra,8(sp)
        panic("pte2page called with invalid pte");
ffffffffc0201dd6:	e7efe0ef          	jal	ra,ffffffffc0200454 <__panic>

ffffffffc0201dda <alloc_pages>:
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0201dda:	100027f3          	csrr	a5,sstatus
ffffffffc0201dde:	8b89                	andi	a5,a5,2
ffffffffc0201de0:	e799                	bnez	a5,ffffffffc0201dee <alloc_pages+0x14>
        page = pmm_manager->alloc_pages(n);
ffffffffc0201de2:	000de797          	auipc	a5,0xde
ffffffffc0201de6:	45e7b783          	ld	a5,1118(a5) # ffffffffc02e0240 <pmm_manager>
ffffffffc0201dea:	6f9c                	ld	a5,24(a5)
ffffffffc0201dec:	8782                	jr	a5
{
ffffffffc0201dee:	1141                	addi	sp,sp,-16
ffffffffc0201df0:	e406                	sd	ra,8(sp)
ffffffffc0201df2:	e022                	sd	s0,0(sp)
ffffffffc0201df4:	842a                	mv	s0,a0
        intr_disable();
ffffffffc0201df6:	b7bfe0ef          	jal	ra,ffffffffc0200970 <intr_disable>
        page = pmm_manager->alloc_pages(n);
ffffffffc0201dfa:	000de797          	auipc	a5,0xde
ffffffffc0201dfe:	4467b783          	ld	a5,1094(a5) # ffffffffc02e0240 <pmm_manager>
ffffffffc0201e02:	6f9c                	ld	a5,24(a5)
ffffffffc0201e04:	8522                	mv	a0,s0
ffffffffc0201e06:	9782                	jalr	a5
ffffffffc0201e08:	842a                	mv	s0,a0
        intr_enable();
ffffffffc0201e0a:	b61fe0ef          	jal	ra,ffffffffc020096a <intr_enable>
}
ffffffffc0201e0e:	60a2                	ld	ra,8(sp)
ffffffffc0201e10:	8522                	mv	a0,s0
ffffffffc0201e12:	6402                	ld	s0,0(sp)
ffffffffc0201e14:	0141                	addi	sp,sp,16
ffffffffc0201e16:	8082                	ret

ffffffffc0201e18 <free_pages>:
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0201e18:	100027f3          	csrr	a5,sstatus
ffffffffc0201e1c:	8b89                	andi	a5,a5,2
ffffffffc0201e1e:	e799                	bnez	a5,ffffffffc0201e2c <free_pages+0x14>
        pmm_manager->free_pages(base, n);
ffffffffc0201e20:	000de797          	auipc	a5,0xde
ffffffffc0201e24:	4207b783          	ld	a5,1056(a5) # ffffffffc02e0240 <pmm_manager>
ffffffffc0201e28:	739c                	ld	a5,32(a5)
ffffffffc0201e2a:	8782                	jr	a5
{
ffffffffc0201e2c:	1101                	addi	sp,sp,-32
ffffffffc0201e2e:	ec06                	sd	ra,24(sp)
ffffffffc0201e30:	e822                	sd	s0,16(sp)
ffffffffc0201e32:	e426                	sd	s1,8(sp)
ffffffffc0201e34:	842a                	mv	s0,a0
ffffffffc0201e36:	84ae                	mv	s1,a1
        intr_disable();
ffffffffc0201e38:	b39fe0ef          	jal	ra,ffffffffc0200970 <intr_disable>
        pmm_manager->free_pages(base, n);
ffffffffc0201e3c:	000de797          	auipc	a5,0xde
ffffffffc0201e40:	4047b783          	ld	a5,1028(a5) # ffffffffc02e0240 <pmm_manager>
ffffffffc0201e44:	739c                	ld	a5,32(a5)
ffffffffc0201e46:	85a6                	mv	a1,s1
ffffffffc0201e48:	8522                	mv	a0,s0
ffffffffc0201e4a:	9782                	jalr	a5
}
ffffffffc0201e4c:	6442                	ld	s0,16(sp)
ffffffffc0201e4e:	60e2                	ld	ra,24(sp)
ffffffffc0201e50:	64a2                	ld	s1,8(sp)
ffffffffc0201e52:	6105                	addi	sp,sp,32
        intr_enable();
ffffffffc0201e54:	b17fe06f          	j	ffffffffc020096a <intr_enable>

ffffffffc0201e58 <nr_free_pages>:
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0201e58:	100027f3          	csrr	a5,sstatus
ffffffffc0201e5c:	8b89                	andi	a5,a5,2
ffffffffc0201e5e:	e799                	bnez	a5,ffffffffc0201e6c <nr_free_pages+0x14>
        ret = pmm_manager->nr_free_pages();
ffffffffc0201e60:	000de797          	auipc	a5,0xde
ffffffffc0201e64:	3e07b783          	ld	a5,992(a5) # ffffffffc02e0240 <pmm_manager>
ffffffffc0201e68:	779c                	ld	a5,40(a5)
ffffffffc0201e6a:	8782                	jr	a5
{
ffffffffc0201e6c:	1141                	addi	sp,sp,-16
ffffffffc0201e6e:	e406                	sd	ra,8(sp)
ffffffffc0201e70:	e022                	sd	s0,0(sp)
        intr_disable();
ffffffffc0201e72:	afffe0ef          	jal	ra,ffffffffc0200970 <intr_disable>
        ret = pmm_manager->nr_free_pages();
ffffffffc0201e76:	000de797          	auipc	a5,0xde
ffffffffc0201e7a:	3ca7b783          	ld	a5,970(a5) # ffffffffc02e0240 <pmm_manager>
ffffffffc0201e7e:	779c                	ld	a5,40(a5)
ffffffffc0201e80:	9782                	jalr	a5
ffffffffc0201e82:	842a                	mv	s0,a0
        intr_enable();
ffffffffc0201e84:	ae7fe0ef          	jal	ra,ffffffffc020096a <intr_enable>
}
ffffffffc0201e88:	60a2                	ld	ra,8(sp)
ffffffffc0201e8a:	8522                	mv	a0,s0
ffffffffc0201e8c:	6402                	ld	s0,0(sp)
ffffffffc0201e8e:	0141                	addi	sp,sp,16
ffffffffc0201e90:	8082                	ret

ffffffffc0201e92 <get_pte>:
    pde_t *pdep1 = &pgdir[PDX1(la)];
ffffffffc0201e92:	01e5d793          	srli	a5,a1,0x1e
ffffffffc0201e96:	1ff7f793          	andi	a5,a5,511
{
ffffffffc0201e9a:	7139                	addi	sp,sp,-64
    pde_t *pdep1 = &pgdir[PDX1(la)];
ffffffffc0201e9c:	078e                	slli	a5,a5,0x3
{
ffffffffc0201e9e:	f426                	sd	s1,40(sp)
    pde_t *pdep1 = &pgdir[PDX1(la)];
ffffffffc0201ea0:	00f504b3          	add	s1,a0,a5
    if (!(*pdep1 & PTE_V))
ffffffffc0201ea4:	6094                	ld	a3,0(s1)
{
ffffffffc0201ea6:	f04a                	sd	s2,32(sp)
ffffffffc0201ea8:	ec4e                	sd	s3,24(sp)
ffffffffc0201eaa:	e852                	sd	s4,16(sp)
ffffffffc0201eac:	fc06                	sd	ra,56(sp)
ffffffffc0201eae:	f822                	sd	s0,48(sp)
ffffffffc0201eb0:	e456                	sd	s5,8(sp)
ffffffffc0201eb2:	e05a                	sd	s6,0(sp)
    if (!(*pdep1 & PTE_V))
ffffffffc0201eb4:	0016f793          	andi	a5,a3,1
{
ffffffffc0201eb8:	892e                	mv	s2,a1
ffffffffc0201eba:	8a32                	mv	s4,a2
ffffffffc0201ebc:	000de997          	auipc	s3,0xde
ffffffffc0201ec0:	37498993          	addi	s3,s3,884 # ffffffffc02e0230 <npage>
    if (!(*pdep1 & PTE_V))
ffffffffc0201ec4:	efbd                	bnez	a5,ffffffffc0201f42 <get_pte+0xb0>
        if (!create || (page = alloc_page()) == NULL)
ffffffffc0201ec6:	14060c63          	beqz	a2,ffffffffc020201e <get_pte+0x18c>
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0201eca:	100027f3          	csrr	a5,sstatus
ffffffffc0201ece:	8b89                	andi	a5,a5,2
ffffffffc0201ed0:	14079963          	bnez	a5,ffffffffc0202022 <get_pte+0x190>
        page = pmm_manager->alloc_pages(n);
ffffffffc0201ed4:	000de797          	auipc	a5,0xde
ffffffffc0201ed8:	36c7b783          	ld	a5,876(a5) # ffffffffc02e0240 <pmm_manager>
ffffffffc0201edc:	6f9c                	ld	a5,24(a5)
ffffffffc0201ede:	4505                	li	a0,1
ffffffffc0201ee0:	9782                	jalr	a5
ffffffffc0201ee2:	842a                	mv	s0,a0
        if (!create || (page = alloc_page()) == NULL)
ffffffffc0201ee4:	12040d63          	beqz	s0,ffffffffc020201e <get_pte+0x18c>
    return page - pages + nbase;
ffffffffc0201ee8:	000deb17          	auipc	s6,0xde
ffffffffc0201eec:	350b0b13          	addi	s6,s6,848 # ffffffffc02e0238 <pages>
ffffffffc0201ef0:	000b3503          	ld	a0,0(s6)
ffffffffc0201ef4:	00080ab7          	lui	s5,0x80
        memset(KADDR(pa), 0, PGSIZE);
ffffffffc0201ef8:	000de997          	auipc	s3,0xde
ffffffffc0201efc:	33898993          	addi	s3,s3,824 # ffffffffc02e0230 <npage>
ffffffffc0201f00:	40a40533          	sub	a0,s0,a0
ffffffffc0201f04:	8519                	srai	a0,a0,0x6
ffffffffc0201f06:	9556                	add	a0,a0,s5
ffffffffc0201f08:	0009b703          	ld	a4,0(s3)
ffffffffc0201f0c:	00c51793          	slli	a5,a0,0xc
    page->ref = val;
ffffffffc0201f10:	4685                	li	a3,1
ffffffffc0201f12:	c014                	sw	a3,0(s0)
ffffffffc0201f14:	83b1                	srli	a5,a5,0xc
    return page2ppn(page) << PGSHIFT;
ffffffffc0201f16:	0532                	slli	a0,a0,0xc
ffffffffc0201f18:	16e7f763          	bgeu	a5,a4,ffffffffc0202086 <get_pte+0x1f4>
ffffffffc0201f1c:	000de797          	auipc	a5,0xde
ffffffffc0201f20:	32c7b783          	ld	a5,812(a5) # ffffffffc02e0248 <va_pa_offset>
ffffffffc0201f24:	6605                	lui	a2,0x1
ffffffffc0201f26:	4581                	li	a1,0
ffffffffc0201f28:	953e                	add	a0,a0,a5
ffffffffc0201f2a:	717030ef          	jal	ra,ffffffffc0205e40 <memset>
    return page - pages + nbase;
ffffffffc0201f2e:	000b3683          	ld	a3,0(s6)
ffffffffc0201f32:	40d406b3          	sub	a3,s0,a3
ffffffffc0201f36:	8699                	srai	a3,a3,0x6
ffffffffc0201f38:	96d6                	add	a3,a3,s5
}

// construct PTE from a page and permission bits
static inline pte_t pte_create(uintptr_t ppn, int type)
{
    return (ppn << PTE_PPN_SHIFT) | PTE_V | type;
ffffffffc0201f3a:	06aa                	slli	a3,a3,0xa
ffffffffc0201f3c:	0116e693          	ori	a3,a3,17
        *pdep1 = pte_create(page2ppn(page), PTE_U | PTE_V);
ffffffffc0201f40:	e094                	sd	a3,0(s1)
    pde_t *pdep0 = &((pde_t *)KADDR(PDE_ADDR(*pdep1)))[PDX0(la)];
ffffffffc0201f42:	77fd                	lui	a5,0xfffff
ffffffffc0201f44:	068a                	slli	a3,a3,0x2
ffffffffc0201f46:	0009b703          	ld	a4,0(s3)
ffffffffc0201f4a:	8efd                	and	a3,a3,a5
ffffffffc0201f4c:	00c6d793          	srli	a5,a3,0xc
ffffffffc0201f50:	10e7ff63          	bgeu	a5,a4,ffffffffc020206e <get_pte+0x1dc>
ffffffffc0201f54:	000dea97          	auipc	s5,0xde
ffffffffc0201f58:	2f4a8a93          	addi	s5,s5,756 # ffffffffc02e0248 <va_pa_offset>
ffffffffc0201f5c:	000ab403          	ld	s0,0(s5)
ffffffffc0201f60:	01595793          	srli	a5,s2,0x15
ffffffffc0201f64:	1ff7f793          	andi	a5,a5,511
ffffffffc0201f68:	96a2                	add	a3,a3,s0
ffffffffc0201f6a:	00379413          	slli	s0,a5,0x3
ffffffffc0201f6e:	9436                	add	s0,s0,a3
    if (!(*pdep0 & PTE_V))
ffffffffc0201f70:	6014                	ld	a3,0(s0)
ffffffffc0201f72:	0016f793          	andi	a5,a3,1
ffffffffc0201f76:	ebad                	bnez	a5,ffffffffc0201fe8 <get_pte+0x156>
        if (!create || (page = alloc_page()) == NULL)
ffffffffc0201f78:	0a0a0363          	beqz	s4,ffffffffc020201e <get_pte+0x18c>
ffffffffc0201f7c:	100027f3          	csrr	a5,sstatus
ffffffffc0201f80:	8b89                	andi	a5,a5,2
ffffffffc0201f82:	efcd                	bnez	a5,ffffffffc020203c <get_pte+0x1aa>
        page = pmm_manager->alloc_pages(n);
ffffffffc0201f84:	000de797          	auipc	a5,0xde
ffffffffc0201f88:	2bc7b783          	ld	a5,700(a5) # ffffffffc02e0240 <pmm_manager>
ffffffffc0201f8c:	6f9c                	ld	a5,24(a5)
ffffffffc0201f8e:	4505                	li	a0,1
ffffffffc0201f90:	9782                	jalr	a5
ffffffffc0201f92:	84aa                	mv	s1,a0
        if (!create || (page = alloc_page()) == NULL)
ffffffffc0201f94:	c4c9                	beqz	s1,ffffffffc020201e <get_pte+0x18c>
    return page - pages + nbase;
ffffffffc0201f96:	000deb17          	auipc	s6,0xde
ffffffffc0201f9a:	2a2b0b13          	addi	s6,s6,674 # ffffffffc02e0238 <pages>
ffffffffc0201f9e:	000b3503          	ld	a0,0(s6)
ffffffffc0201fa2:	00080a37          	lui	s4,0x80
        memset(KADDR(pa), 0, PGSIZE);
ffffffffc0201fa6:	0009b703          	ld	a4,0(s3)
ffffffffc0201faa:	40a48533          	sub	a0,s1,a0
ffffffffc0201fae:	8519                	srai	a0,a0,0x6
ffffffffc0201fb0:	9552                	add	a0,a0,s4
ffffffffc0201fb2:	00c51793          	slli	a5,a0,0xc
    page->ref = val;
ffffffffc0201fb6:	4685                	li	a3,1
ffffffffc0201fb8:	c094                	sw	a3,0(s1)
ffffffffc0201fba:	83b1                	srli	a5,a5,0xc
    return page2ppn(page) << PGSHIFT;
ffffffffc0201fbc:	0532                	slli	a0,a0,0xc
ffffffffc0201fbe:	0ee7f163          	bgeu	a5,a4,ffffffffc02020a0 <get_pte+0x20e>
ffffffffc0201fc2:	000ab783          	ld	a5,0(s5)
ffffffffc0201fc6:	6605                	lui	a2,0x1
ffffffffc0201fc8:	4581                	li	a1,0
ffffffffc0201fca:	953e                	add	a0,a0,a5
ffffffffc0201fcc:	675030ef          	jal	ra,ffffffffc0205e40 <memset>
    return page - pages + nbase;
ffffffffc0201fd0:	000b3683          	ld	a3,0(s6)
ffffffffc0201fd4:	40d486b3          	sub	a3,s1,a3
ffffffffc0201fd8:	8699                	srai	a3,a3,0x6
ffffffffc0201fda:	96d2                	add	a3,a3,s4
    return (ppn << PTE_PPN_SHIFT) | PTE_V | type;
ffffffffc0201fdc:	06aa                	slli	a3,a3,0xa
ffffffffc0201fde:	0116e693          	ori	a3,a3,17
        *pdep0 = pte_create(page2ppn(page), PTE_U | PTE_V);
ffffffffc0201fe2:	e014                	sd	a3,0(s0)
    return &((pte_t *)KADDR(PDE_ADDR(*pdep0)))[PTX(la)];
ffffffffc0201fe4:	0009b703          	ld	a4,0(s3)
ffffffffc0201fe8:	068a                	slli	a3,a3,0x2
ffffffffc0201fea:	757d                	lui	a0,0xfffff
ffffffffc0201fec:	8ee9                	and	a3,a3,a0
ffffffffc0201fee:	00c6d793          	srli	a5,a3,0xc
ffffffffc0201ff2:	06e7f263          	bgeu	a5,a4,ffffffffc0202056 <get_pte+0x1c4>
ffffffffc0201ff6:	000ab503          	ld	a0,0(s5)
ffffffffc0201ffa:	00c95913          	srli	s2,s2,0xc
ffffffffc0201ffe:	1ff97913          	andi	s2,s2,511
ffffffffc0202002:	96aa                	add	a3,a3,a0
ffffffffc0202004:	00391513          	slli	a0,s2,0x3
ffffffffc0202008:	9536                	add	a0,a0,a3
}
ffffffffc020200a:	70e2                	ld	ra,56(sp)
ffffffffc020200c:	7442                	ld	s0,48(sp)
ffffffffc020200e:	74a2                	ld	s1,40(sp)
ffffffffc0202010:	7902                	ld	s2,32(sp)
ffffffffc0202012:	69e2                	ld	s3,24(sp)
ffffffffc0202014:	6a42                	ld	s4,16(sp)
ffffffffc0202016:	6aa2                	ld	s5,8(sp)
ffffffffc0202018:	6b02                	ld	s6,0(sp)
ffffffffc020201a:	6121                	addi	sp,sp,64
ffffffffc020201c:	8082                	ret
            return NULL;
ffffffffc020201e:	4501                	li	a0,0
ffffffffc0202020:	b7ed                	j	ffffffffc020200a <get_pte+0x178>
        intr_disable();
ffffffffc0202022:	94ffe0ef          	jal	ra,ffffffffc0200970 <intr_disable>
        page = pmm_manager->alloc_pages(n);
ffffffffc0202026:	000de797          	auipc	a5,0xde
ffffffffc020202a:	21a7b783          	ld	a5,538(a5) # ffffffffc02e0240 <pmm_manager>
ffffffffc020202e:	6f9c                	ld	a5,24(a5)
ffffffffc0202030:	4505                	li	a0,1
ffffffffc0202032:	9782                	jalr	a5
ffffffffc0202034:	842a                	mv	s0,a0
        intr_enable();
ffffffffc0202036:	935fe0ef          	jal	ra,ffffffffc020096a <intr_enable>
ffffffffc020203a:	b56d                	j	ffffffffc0201ee4 <get_pte+0x52>
        intr_disable();
ffffffffc020203c:	935fe0ef          	jal	ra,ffffffffc0200970 <intr_disable>
ffffffffc0202040:	000de797          	auipc	a5,0xde
ffffffffc0202044:	2007b783          	ld	a5,512(a5) # ffffffffc02e0240 <pmm_manager>
ffffffffc0202048:	6f9c                	ld	a5,24(a5)
ffffffffc020204a:	4505                	li	a0,1
ffffffffc020204c:	9782                	jalr	a5
ffffffffc020204e:	84aa                	mv	s1,a0
        intr_enable();
ffffffffc0202050:	91bfe0ef          	jal	ra,ffffffffc020096a <intr_enable>
ffffffffc0202054:	b781                	j	ffffffffc0201f94 <get_pte+0x102>
    return &((pte_t *)KADDR(PDE_ADDR(*pdep0)))[PTX(la)];
ffffffffc0202056:	00005617          	auipc	a2,0x5
ffffffffc020205a:	a5a60613          	addi	a2,a2,-1446 # ffffffffc0206ab0 <default_pmm_manager+0x38>
ffffffffc020205e:	11d00593          	li	a1,285
ffffffffc0202062:	00005517          	auipc	a0,0x5
ffffffffc0202066:	b6650513          	addi	a0,a0,-1178 # ffffffffc0206bc8 <default_pmm_manager+0x150>
ffffffffc020206a:	beafe0ef          	jal	ra,ffffffffc0200454 <__panic>
    pde_t *pdep0 = &((pde_t *)KADDR(PDE_ADDR(*pdep1)))[PDX0(la)];
ffffffffc020206e:	00005617          	auipc	a2,0x5
ffffffffc0202072:	a4260613          	addi	a2,a2,-1470 # ffffffffc0206ab0 <default_pmm_manager+0x38>
ffffffffc0202076:	11000593          	li	a1,272
ffffffffc020207a:	00005517          	auipc	a0,0x5
ffffffffc020207e:	b4e50513          	addi	a0,a0,-1202 # ffffffffc0206bc8 <default_pmm_manager+0x150>
ffffffffc0202082:	bd2fe0ef          	jal	ra,ffffffffc0200454 <__panic>
        memset(KADDR(pa), 0, PGSIZE);
ffffffffc0202086:	86aa                	mv	a3,a0
ffffffffc0202088:	00005617          	auipc	a2,0x5
ffffffffc020208c:	a2860613          	addi	a2,a2,-1496 # ffffffffc0206ab0 <default_pmm_manager+0x38>
ffffffffc0202090:	10c00593          	li	a1,268
ffffffffc0202094:	00005517          	auipc	a0,0x5
ffffffffc0202098:	b3450513          	addi	a0,a0,-1228 # ffffffffc0206bc8 <default_pmm_manager+0x150>
ffffffffc020209c:	bb8fe0ef          	jal	ra,ffffffffc0200454 <__panic>
        memset(KADDR(pa), 0, PGSIZE);
ffffffffc02020a0:	86aa                	mv	a3,a0
ffffffffc02020a2:	00005617          	auipc	a2,0x5
ffffffffc02020a6:	a0e60613          	addi	a2,a2,-1522 # ffffffffc0206ab0 <default_pmm_manager+0x38>
ffffffffc02020aa:	11a00593          	li	a1,282
ffffffffc02020ae:	00005517          	auipc	a0,0x5
ffffffffc02020b2:	b1a50513          	addi	a0,a0,-1254 # ffffffffc0206bc8 <default_pmm_manager+0x150>
ffffffffc02020b6:	b9efe0ef          	jal	ra,ffffffffc0200454 <__panic>

ffffffffc02020ba <get_page>:
{
ffffffffc02020ba:	1141                	addi	sp,sp,-16
ffffffffc02020bc:	e022                	sd	s0,0(sp)
ffffffffc02020be:	8432                	mv	s0,a2
    pte_t *ptep = get_pte(pgdir, la, 0);
ffffffffc02020c0:	4601                	li	a2,0
{
ffffffffc02020c2:	e406                	sd	ra,8(sp)
    pte_t *ptep = get_pte(pgdir, la, 0);
ffffffffc02020c4:	dcfff0ef          	jal	ra,ffffffffc0201e92 <get_pte>
    if (ptep_store != NULL)
ffffffffc02020c8:	c011                	beqz	s0,ffffffffc02020cc <get_page+0x12>
        *ptep_store = ptep;
ffffffffc02020ca:	e008                	sd	a0,0(s0)
    if (ptep != NULL && *ptep & PTE_V)
ffffffffc02020cc:	c511                	beqz	a0,ffffffffc02020d8 <get_page+0x1e>
ffffffffc02020ce:	611c                	ld	a5,0(a0)
    return NULL;
ffffffffc02020d0:	4501                	li	a0,0
    if (ptep != NULL && *ptep & PTE_V)
ffffffffc02020d2:	0017f713          	andi	a4,a5,1
ffffffffc02020d6:	e709                	bnez	a4,ffffffffc02020e0 <get_page+0x26>
}
ffffffffc02020d8:	60a2                	ld	ra,8(sp)
ffffffffc02020da:	6402                	ld	s0,0(sp)
ffffffffc02020dc:	0141                	addi	sp,sp,16
ffffffffc02020de:	8082                	ret
    return pa2page(PTE_ADDR(pte));
ffffffffc02020e0:	078a                	slli	a5,a5,0x2
ffffffffc02020e2:	83b1                	srli	a5,a5,0xc
    if (PPN(pa) >= npage)
ffffffffc02020e4:	000de717          	auipc	a4,0xde
ffffffffc02020e8:	14c73703          	ld	a4,332(a4) # ffffffffc02e0230 <npage>
ffffffffc02020ec:	00e7ff63          	bgeu	a5,a4,ffffffffc020210a <get_page+0x50>
ffffffffc02020f0:	60a2                	ld	ra,8(sp)
ffffffffc02020f2:	6402                	ld	s0,0(sp)
    return &pages[PPN(pa) - nbase];
ffffffffc02020f4:	fff80537          	lui	a0,0xfff80
ffffffffc02020f8:	97aa                	add	a5,a5,a0
ffffffffc02020fa:	079a                	slli	a5,a5,0x6
ffffffffc02020fc:	000de517          	auipc	a0,0xde
ffffffffc0202100:	13c53503          	ld	a0,316(a0) # ffffffffc02e0238 <pages>
ffffffffc0202104:	953e                	add	a0,a0,a5
ffffffffc0202106:	0141                	addi	sp,sp,16
ffffffffc0202108:	8082                	ret
ffffffffc020210a:	c99ff0ef          	jal	ra,ffffffffc0201da2 <pa2page.part.0>

ffffffffc020210e <unmap_range>:
{
ffffffffc020210e:	7159                	addi	sp,sp,-112
    assert(start % PGSIZE == 0 && end % PGSIZE == 0);
ffffffffc0202110:	00c5e7b3          	or	a5,a1,a2
{
ffffffffc0202114:	f486                	sd	ra,104(sp)
ffffffffc0202116:	f0a2                	sd	s0,96(sp)
ffffffffc0202118:	eca6                	sd	s1,88(sp)
ffffffffc020211a:	e8ca                	sd	s2,80(sp)
ffffffffc020211c:	e4ce                	sd	s3,72(sp)
ffffffffc020211e:	e0d2                	sd	s4,64(sp)
ffffffffc0202120:	fc56                	sd	s5,56(sp)
ffffffffc0202122:	f85a                	sd	s6,48(sp)
ffffffffc0202124:	f45e                	sd	s7,40(sp)
ffffffffc0202126:	f062                	sd	s8,32(sp)
ffffffffc0202128:	ec66                	sd	s9,24(sp)
ffffffffc020212a:	e86a                	sd	s10,16(sp)
    assert(start % PGSIZE == 0 && end % PGSIZE == 0);
ffffffffc020212c:	17d2                	slli	a5,a5,0x34
ffffffffc020212e:	e3ed                	bnez	a5,ffffffffc0202210 <unmap_range+0x102>
    assert(USER_ACCESS(start, end));
ffffffffc0202130:	002007b7          	lui	a5,0x200
ffffffffc0202134:	842e                	mv	s0,a1
ffffffffc0202136:	0ef5ed63          	bltu	a1,a5,ffffffffc0202230 <unmap_range+0x122>
ffffffffc020213a:	8932                	mv	s2,a2
ffffffffc020213c:	0ec5fa63          	bgeu	a1,a2,ffffffffc0202230 <unmap_range+0x122>
ffffffffc0202140:	4785                	li	a5,1
ffffffffc0202142:	07fe                	slli	a5,a5,0x1f
ffffffffc0202144:	0ec7e663          	bltu	a5,a2,ffffffffc0202230 <unmap_range+0x122>
ffffffffc0202148:	89aa                	mv	s3,a0
        start += PGSIZE;
ffffffffc020214a:	6a05                	lui	s4,0x1
    if (PPN(pa) >= npage)
ffffffffc020214c:	000dec97          	auipc	s9,0xde
ffffffffc0202150:	0e4c8c93          	addi	s9,s9,228 # ffffffffc02e0230 <npage>
    return &pages[PPN(pa) - nbase];
ffffffffc0202154:	000dec17          	auipc	s8,0xde
ffffffffc0202158:	0e4c0c13          	addi	s8,s8,228 # ffffffffc02e0238 <pages>
ffffffffc020215c:	fff80bb7          	lui	s7,0xfff80
        pmm_manager->free_pages(base, n);
ffffffffc0202160:	000ded17          	auipc	s10,0xde
ffffffffc0202164:	0e0d0d13          	addi	s10,s10,224 # ffffffffc02e0240 <pmm_manager>
            start = ROUNDDOWN(start + PTSIZE, PTSIZE);
ffffffffc0202168:	00200b37          	lui	s6,0x200
ffffffffc020216c:	ffe00ab7          	lui	s5,0xffe00
        pte_t *ptep = get_pte(pgdir, start, 0);
ffffffffc0202170:	4601                	li	a2,0
ffffffffc0202172:	85a2                	mv	a1,s0
ffffffffc0202174:	854e                	mv	a0,s3
ffffffffc0202176:	d1dff0ef          	jal	ra,ffffffffc0201e92 <get_pte>
ffffffffc020217a:	84aa                	mv	s1,a0
        if (ptep == NULL)
ffffffffc020217c:	cd29                	beqz	a0,ffffffffc02021d6 <unmap_range+0xc8>
        if (*ptep != 0)
ffffffffc020217e:	611c                	ld	a5,0(a0)
ffffffffc0202180:	e395                	bnez	a5,ffffffffc02021a4 <unmap_range+0x96>
        start += PGSIZE;
ffffffffc0202182:	9452                	add	s0,s0,s4
    } while (start != 0 && start < end);
ffffffffc0202184:	ff2466e3          	bltu	s0,s2,ffffffffc0202170 <unmap_range+0x62>
}
ffffffffc0202188:	70a6                	ld	ra,104(sp)
ffffffffc020218a:	7406                	ld	s0,96(sp)
ffffffffc020218c:	64e6                	ld	s1,88(sp)
ffffffffc020218e:	6946                	ld	s2,80(sp)
ffffffffc0202190:	69a6                	ld	s3,72(sp)
ffffffffc0202192:	6a06                	ld	s4,64(sp)
ffffffffc0202194:	7ae2                	ld	s5,56(sp)
ffffffffc0202196:	7b42                	ld	s6,48(sp)
ffffffffc0202198:	7ba2                	ld	s7,40(sp)
ffffffffc020219a:	7c02                	ld	s8,32(sp)
ffffffffc020219c:	6ce2                	ld	s9,24(sp)
ffffffffc020219e:	6d42                	ld	s10,16(sp)
ffffffffc02021a0:	6165                	addi	sp,sp,112
ffffffffc02021a2:	8082                	ret
    if (*ptep & PTE_V)
ffffffffc02021a4:	0017f713          	andi	a4,a5,1
ffffffffc02021a8:	df69                	beqz	a4,ffffffffc0202182 <unmap_range+0x74>
    if (PPN(pa) >= npage)
ffffffffc02021aa:	000cb703          	ld	a4,0(s9)
    return pa2page(PTE_ADDR(pte));
ffffffffc02021ae:	078a                	slli	a5,a5,0x2
ffffffffc02021b0:	83b1                	srli	a5,a5,0xc
    if (PPN(pa) >= npage)
ffffffffc02021b2:	08e7ff63          	bgeu	a5,a4,ffffffffc0202250 <unmap_range+0x142>
    return &pages[PPN(pa) - nbase];
ffffffffc02021b6:	000c3503          	ld	a0,0(s8)
ffffffffc02021ba:	97de                	add	a5,a5,s7
ffffffffc02021bc:	079a                	slli	a5,a5,0x6
ffffffffc02021be:	953e                	add	a0,a0,a5
    page->ref -= 1;
ffffffffc02021c0:	411c                	lw	a5,0(a0)
ffffffffc02021c2:	fff7871b          	addiw	a4,a5,-1
ffffffffc02021c6:	c118                	sw	a4,0(a0)
        if (page_ref(page) ==
ffffffffc02021c8:	cf11                	beqz	a4,ffffffffc02021e4 <unmap_range+0xd6>
        *ptep = 0;                 //(5) clear second page table entry
ffffffffc02021ca:	0004b023          	sd	zero,0(s1)

// invalidate a TLB entry, but only if the page tables being
// edited are the ones currently in use by the processor.
void tlb_invalidate(pde_t *pgdir, uintptr_t la)
{
    asm volatile("sfence.vma %0" : : "r"(la));
ffffffffc02021ce:	12040073          	sfence.vma	s0
        start += PGSIZE;
ffffffffc02021d2:	9452                	add	s0,s0,s4
    } while (start != 0 && start < end);
ffffffffc02021d4:	bf45                	j	ffffffffc0202184 <unmap_range+0x76>
            start = ROUNDDOWN(start + PTSIZE, PTSIZE);
ffffffffc02021d6:	945a                	add	s0,s0,s6
ffffffffc02021d8:	01547433          	and	s0,s0,s5
    } while (start != 0 && start < end);
ffffffffc02021dc:	d455                	beqz	s0,ffffffffc0202188 <unmap_range+0x7a>
ffffffffc02021de:	f92469e3          	bltu	s0,s2,ffffffffc0202170 <unmap_range+0x62>
ffffffffc02021e2:	b75d                	j	ffffffffc0202188 <unmap_range+0x7a>
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc02021e4:	100027f3          	csrr	a5,sstatus
ffffffffc02021e8:	8b89                	andi	a5,a5,2
ffffffffc02021ea:	e799                	bnez	a5,ffffffffc02021f8 <unmap_range+0xea>
        pmm_manager->free_pages(base, n);
ffffffffc02021ec:	000d3783          	ld	a5,0(s10)
ffffffffc02021f0:	4585                	li	a1,1
ffffffffc02021f2:	739c                	ld	a5,32(a5)
ffffffffc02021f4:	9782                	jalr	a5
    if (flag)
ffffffffc02021f6:	bfd1                	j	ffffffffc02021ca <unmap_range+0xbc>
ffffffffc02021f8:	e42a                	sd	a0,8(sp)
        intr_disable();
ffffffffc02021fa:	f76fe0ef          	jal	ra,ffffffffc0200970 <intr_disable>
ffffffffc02021fe:	000d3783          	ld	a5,0(s10)
ffffffffc0202202:	6522                	ld	a0,8(sp)
ffffffffc0202204:	4585                	li	a1,1
ffffffffc0202206:	739c                	ld	a5,32(a5)
ffffffffc0202208:	9782                	jalr	a5
        intr_enable();
ffffffffc020220a:	f60fe0ef          	jal	ra,ffffffffc020096a <intr_enable>
ffffffffc020220e:	bf75                	j	ffffffffc02021ca <unmap_range+0xbc>
    assert(start % PGSIZE == 0 && end % PGSIZE == 0);
ffffffffc0202210:	00005697          	auipc	a3,0x5
ffffffffc0202214:	9f068693          	addi	a3,a3,-1552 # ffffffffc0206c00 <default_pmm_manager+0x188>
ffffffffc0202218:	00004617          	auipc	a2,0x4
ffffffffc020221c:	4b060613          	addi	a2,a2,1200 # ffffffffc02066c8 <commands+0x5f0>
ffffffffc0202220:	14500593          	li	a1,325
ffffffffc0202224:	00005517          	auipc	a0,0x5
ffffffffc0202228:	9a450513          	addi	a0,a0,-1628 # ffffffffc0206bc8 <default_pmm_manager+0x150>
ffffffffc020222c:	a28fe0ef          	jal	ra,ffffffffc0200454 <__panic>
    assert(USER_ACCESS(start, end));
ffffffffc0202230:	00005697          	auipc	a3,0x5
ffffffffc0202234:	a0068693          	addi	a3,a3,-1536 # ffffffffc0206c30 <default_pmm_manager+0x1b8>
ffffffffc0202238:	00004617          	auipc	a2,0x4
ffffffffc020223c:	49060613          	addi	a2,a2,1168 # ffffffffc02066c8 <commands+0x5f0>
ffffffffc0202240:	14600593          	li	a1,326
ffffffffc0202244:	00005517          	auipc	a0,0x5
ffffffffc0202248:	98450513          	addi	a0,a0,-1660 # ffffffffc0206bc8 <default_pmm_manager+0x150>
ffffffffc020224c:	a08fe0ef          	jal	ra,ffffffffc0200454 <__panic>
ffffffffc0202250:	b53ff0ef          	jal	ra,ffffffffc0201da2 <pa2page.part.0>

ffffffffc0202254 <exit_range>:
{
ffffffffc0202254:	7119                	addi	sp,sp,-128
    assert(start % PGSIZE == 0 && end % PGSIZE == 0);
ffffffffc0202256:	00c5e7b3          	or	a5,a1,a2
{
ffffffffc020225a:	fc86                	sd	ra,120(sp)
ffffffffc020225c:	f8a2                	sd	s0,112(sp)
ffffffffc020225e:	f4a6                	sd	s1,104(sp)
ffffffffc0202260:	f0ca                	sd	s2,96(sp)
ffffffffc0202262:	ecce                	sd	s3,88(sp)
ffffffffc0202264:	e8d2                	sd	s4,80(sp)
ffffffffc0202266:	e4d6                	sd	s5,72(sp)
ffffffffc0202268:	e0da                	sd	s6,64(sp)
ffffffffc020226a:	fc5e                	sd	s7,56(sp)
ffffffffc020226c:	f862                	sd	s8,48(sp)
ffffffffc020226e:	f466                	sd	s9,40(sp)
ffffffffc0202270:	f06a                	sd	s10,32(sp)
ffffffffc0202272:	ec6e                	sd	s11,24(sp)
    assert(start % PGSIZE == 0 && end % PGSIZE == 0);
ffffffffc0202274:	17d2                	slli	a5,a5,0x34
ffffffffc0202276:	20079a63          	bnez	a5,ffffffffc020248a <exit_range+0x236>
    assert(USER_ACCESS(start, end));
ffffffffc020227a:	002007b7          	lui	a5,0x200
ffffffffc020227e:	24f5e463          	bltu	a1,a5,ffffffffc02024c6 <exit_range+0x272>
ffffffffc0202282:	8ab2                	mv	s5,a2
ffffffffc0202284:	24c5f163          	bgeu	a1,a2,ffffffffc02024c6 <exit_range+0x272>
ffffffffc0202288:	4785                	li	a5,1
ffffffffc020228a:	07fe                	slli	a5,a5,0x1f
ffffffffc020228c:	22c7ed63          	bltu	a5,a2,ffffffffc02024c6 <exit_range+0x272>
    d1start = ROUNDDOWN(start, PDSIZE);
ffffffffc0202290:	c00009b7          	lui	s3,0xc0000
ffffffffc0202294:	0135f9b3          	and	s3,a1,s3
    d0start = ROUNDDOWN(start, PTSIZE);
ffffffffc0202298:	ffe00937          	lui	s2,0xffe00
ffffffffc020229c:	400007b7          	lui	a5,0x40000
    return KADDR(page2pa(page));
ffffffffc02022a0:	5cfd                	li	s9,-1
ffffffffc02022a2:	8c2a                	mv	s8,a0
ffffffffc02022a4:	0125f933          	and	s2,a1,s2
ffffffffc02022a8:	99be                	add	s3,s3,a5
    if (PPN(pa) >= npage)
ffffffffc02022aa:	000ded17          	auipc	s10,0xde
ffffffffc02022ae:	f86d0d13          	addi	s10,s10,-122 # ffffffffc02e0230 <npage>
    return KADDR(page2pa(page));
ffffffffc02022b2:	00ccdc93          	srli	s9,s9,0xc
    return &pages[PPN(pa) - nbase];
ffffffffc02022b6:	000de717          	auipc	a4,0xde
ffffffffc02022ba:	f8270713          	addi	a4,a4,-126 # ffffffffc02e0238 <pages>
        pmm_manager->free_pages(base, n);
ffffffffc02022be:	000ded97          	auipc	s11,0xde
ffffffffc02022c2:	f82d8d93          	addi	s11,s11,-126 # ffffffffc02e0240 <pmm_manager>
        pde1 = pgdir[PDX1(d1start)];
ffffffffc02022c6:	c0000437          	lui	s0,0xc0000
ffffffffc02022ca:	944e                	add	s0,s0,s3
ffffffffc02022cc:	8079                	srli	s0,s0,0x1e
ffffffffc02022ce:	1ff47413          	andi	s0,s0,511
ffffffffc02022d2:	040e                	slli	s0,s0,0x3
ffffffffc02022d4:	9462                	add	s0,s0,s8
ffffffffc02022d6:	00043a03          	ld	s4,0(s0) # ffffffffc0000000 <_binary_obj___user_matrix_out_size+0xffffffffbfff3708>
        if (pde1 & PTE_V)
ffffffffc02022da:	001a7793          	andi	a5,s4,1
ffffffffc02022de:	eb99                	bnez	a5,ffffffffc02022f4 <exit_range+0xa0>
    } while (d1start != 0 && d1start < end);
ffffffffc02022e0:	12098463          	beqz	s3,ffffffffc0202408 <exit_range+0x1b4>
ffffffffc02022e4:	400007b7          	lui	a5,0x40000
ffffffffc02022e8:	97ce                	add	a5,a5,s3
ffffffffc02022ea:	894e                	mv	s2,s3
ffffffffc02022ec:	1159fe63          	bgeu	s3,s5,ffffffffc0202408 <exit_range+0x1b4>
ffffffffc02022f0:	89be                	mv	s3,a5
ffffffffc02022f2:	bfd1                	j	ffffffffc02022c6 <exit_range+0x72>
    if (PPN(pa) >= npage)
ffffffffc02022f4:	000d3783          	ld	a5,0(s10)
    return pa2page(PDE_ADDR(pde));
ffffffffc02022f8:	0a0a                	slli	s4,s4,0x2
ffffffffc02022fa:	00ca5a13          	srli	s4,s4,0xc
    if (PPN(pa) >= npage)
ffffffffc02022fe:	1cfa7263          	bgeu	s4,a5,ffffffffc02024c2 <exit_range+0x26e>
    return &pages[PPN(pa) - nbase];
ffffffffc0202302:	fff80637          	lui	a2,0xfff80
ffffffffc0202306:	9652                	add	a2,a2,s4
    return page - pages + nbase;
ffffffffc0202308:	000806b7          	lui	a3,0x80
ffffffffc020230c:	96b2                	add	a3,a3,a2
    return KADDR(page2pa(page));
ffffffffc020230e:	0196f5b3          	and	a1,a3,s9
    return &pages[PPN(pa) - nbase];
ffffffffc0202312:	061a                	slli	a2,a2,0x6
    return page2ppn(page) << PGSHIFT;
ffffffffc0202314:	06b2                	slli	a3,a3,0xc
    return KADDR(page2pa(page));
ffffffffc0202316:	18f5fa63          	bgeu	a1,a5,ffffffffc02024aa <exit_range+0x256>
ffffffffc020231a:	000de817          	auipc	a6,0xde
ffffffffc020231e:	f2e80813          	addi	a6,a6,-210 # ffffffffc02e0248 <va_pa_offset>
ffffffffc0202322:	00083b03          	ld	s6,0(a6)
            free_pd0 = 1;
ffffffffc0202326:	4b85                	li	s7,1
    return &pages[PPN(pa) - nbase];
ffffffffc0202328:	fff80e37          	lui	t3,0xfff80
    return KADDR(page2pa(page));
ffffffffc020232c:	9b36                	add	s6,s6,a3
    return page - pages + nbase;
ffffffffc020232e:	00080337          	lui	t1,0x80
ffffffffc0202332:	6885                	lui	a7,0x1
ffffffffc0202334:	a819                	j	ffffffffc020234a <exit_range+0xf6>
                    free_pd0 = 0;
ffffffffc0202336:	4b81                	li	s7,0
                d0start += PTSIZE;
ffffffffc0202338:	002007b7          	lui	a5,0x200
ffffffffc020233c:	993e                	add	s2,s2,a5
            } while (d0start != 0 && d0start < d1start + PDSIZE && d0start < end);
ffffffffc020233e:	08090c63          	beqz	s2,ffffffffc02023d6 <exit_range+0x182>
ffffffffc0202342:	09397a63          	bgeu	s2,s3,ffffffffc02023d6 <exit_range+0x182>
ffffffffc0202346:	0f597063          	bgeu	s2,s5,ffffffffc0202426 <exit_range+0x1d2>
                pde0 = pd0[PDX0(d0start)];
ffffffffc020234a:	01595493          	srli	s1,s2,0x15
ffffffffc020234e:	1ff4f493          	andi	s1,s1,511
ffffffffc0202352:	048e                	slli	s1,s1,0x3
ffffffffc0202354:	94da                	add	s1,s1,s6
ffffffffc0202356:	609c                	ld	a5,0(s1)
                if (pde0 & PTE_V)
ffffffffc0202358:	0017f693          	andi	a3,a5,1
ffffffffc020235c:	dee9                	beqz	a3,ffffffffc0202336 <exit_range+0xe2>
    if (PPN(pa) >= npage)
ffffffffc020235e:	000d3583          	ld	a1,0(s10)
    return pa2page(PDE_ADDR(pde));
ffffffffc0202362:	078a                	slli	a5,a5,0x2
ffffffffc0202364:	83b1                	srli	a5,a5,0xc
    if (PPN(pa) >= npage)
ffffffffc0202366:	14b7fe63          	bgeu	a5,a1,ffffffffc02024c2 <exit_range+0x26e>
    return &pages[PPN(pa) - nbase];
ffffffffc020236a:	97f2                	add	a5,a5,t3
    return page - pages + nbase;
ffffffffc020236c:	006786b3          	add	a3,a5,t1
    return KADDR(page2pa(page));
ffffffffc0202370:	0196feb3          	and	t4,a3,s9
    return &pages[PPN(pa) - nbase];
ffffffffc0202374:	00679513          	slli	a0,a5,0x6
    return page2ppn(page) << PGSHIFT;
ffffffffc0202378:	06b2                	slli	a3,a3,0xc
    return KADDR(page2pa(page));
ffffffffc020237a:	12bef863          	bgeu	t4,a1,ffffffffc02024aa <exit_range+0x256>
ffffffffc020237e:	00083783          	ld	a5,0(a6)
ffffffffc0202382:	96be                	add	a3,a3,a5
                    for (int i = 0; i < NPTEENTRY; i++)
ffffffffc0202384:	011685b3          	add	a1,a3,a7
                        if (pt[i] & PTE_V)
ffffffffc0202388:	629c                	ld	a5,0(a3)
ffffffffc020238a:	8b85                	andi	a5,a5,1
ffffffffc020238c:	f7d5                	bnez	a5,ffffffffc0202338 <exit_range+0xe4>
                    for (int i = 0; i < NPTEENTRY; i++)
ffffffffc020238e:	06a1                	addi	a3,a3,8
ffffffffc0202390:	fed59ce3          	bne	a1,a3,ffffffffc0202388 <exit_range+0x134>
    return &pages[PPN(pa) - nbase];
ffffffffc0202394:	631c                	ld	a5,0(a4)
ffffffffc0202396:	953e                	add	a0,a0,a5
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0202398:	100027f3          	csrr	a5,sstatus
ffffffffc020239c:	8b89                	andi	a5,a5,2
ffffffffc020239e:	e7d9                	bnez	a5,ffffffffc020242c <exit_range+0x1d8>
        pmm_manager->free_pages(base, n);
ffffffffc02023a0:	000db783          	ld	a5,0(s11)
ffffffffc02023a4:	4585                	li	a1,1
ffffffffc02023a6:	e032                	sd	a2,0(sp)
ffffffffc02023a8:	739c                	ld	a5,32(a5)
ffffffffc02023aa:	9782                	jalr	a5
    if (flag)
ffffffffc02023ac:	6602                	ld	a2,0(sp)
ffffffffc02023ae:	000de817          	auipc	a6,0xde
ffffffffc02023b2:	e9a80813          	addi	a6,a6,-358 # ffffffffc02e0248 <va_pa_offset>
ffffffffc02023b6:	fff80e37          	lui	t3,0xfff80
ffffffffc02023ba:	00080337          	lui	t1,0x80
ffffffffc02023be:	6885                	lui	a7,0x1
ffffffffc02023c0:	000de717          	auipc	a4,0xde
ffffffffc02023c4:	e7870713          	addi	a4,a4,-392 # ffffffffc02e0238 <pages>
                        pd0[PDX0(d0start)] = 0;
ffffffffc02023c8:	0004b023          	sd	zero,0(s1)
                d0start += PTSIZE;
ffffffffc02023cc:	002007b7          	lui	a5,0x200
ffffffffc02023d0:	993e                	add	s2,s2,a5
            } while (d0start != 0 && d0start < d1start + PDSIZE && d0start < end);
ffffffffc02023d2:	f60918e3          	bnez	s2,ffffffffc0202342 <exit_range+0xee>
            if (free_pd0)
ffffffffc02023d6:	f00b85e3          	beqz	s7,ffffffffc02022e0 <exit_range+0x8c>
    if (PPN(pa) >= npage)
ffffffffc02023da:	000d3783          	ld	a5,0(s10)
ffffffffc02023de:	0efa7263          	bgeu	s4,a5,ffffffffc02024c2 <exit_range+0x26e>
    return &pages[PPN(pa) - nbase];
ffffffffc02023e2:	6308                	ld	a0,0(a4)
ffffffffc02023e4:	9532                	add	a0,a0,a2
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc02023e6:	100027f3          	csrr	a5,sstatus
ffffffffc02023ea:	8b89                	andi	a5,a5,2
ffffffffc02023ec:	efad                	bnez	a5,ffffffffc0202466 <exit_range+0x212>
        pmm_manager->free_pages(base, n);
ffffffffc02023ee:	000db783          	ld	a5,0(s11)
ffffffffc02023f2:	4585                	li	a1,1
ffffffffc02023f4:	739c                	ld	a5,32(a5)
ffffffffc02023f6:	9782                	jalr	a5
ffffffffc02023f8:	000de717          	auipc	a4,0xde
ffffffffc02023fc:	e4070713          	addi	a4,a4,-448 # ffffffffc02e0238 <pages>
                pgdir[PDX1(d1start)] = 0;
ffffffffc0202400:	00043023          	sd	zero,0(s0)
    } while (d1start != 0 && d1start < end);
ffffffffc0202404:	ee0990e3          	bnez	s3,ffffffffc02022e4 <exit_range+0x90>
}
ffffffffc0202408:	70e6                	ld	ra,120(sp)
ffffffffc020240a:	7446                	ld	s0,112(sp)
ffffffffc020240c:	74a6                	ld	s1,104(sp)
ffffffffc020240e:	7906                	ld	s2,96(sp)
ffffffffc0202410:	69e6                	ld	s3,88(sp)
ffffffffc0202412:	6a46                	ld	s4,80(sp)
ffffffffc0202414:	6aa6                	ld	s5,72(sp)
ffffffffc0202416:	6b06                	ld	s6,64(sp)
ffffffffc0202418:	7be2                	ld	s7,56(sp)
ffffffffc020241a:	7c42                	ld	s8,48(sp)
ffffffffc020241c:	7ca2                	ld	s9,40(sp)
ffffffffc020241e:	7d02                	ld	s10,32(sp)
ffffffffc0202420:	6de2                	ld	s11,24(sp)
ffffffffc0202422:	6109                	addi	sp,sp,128
ffffffffc0202424:	8082                	ret
            if (free_pd0)
ffffffffc0202426:	ea0b8fe3          	beqz	s7,ffffffffc02022e4 <exit_range+0x90>
ffffffffc020242a:	bf45                	j	ffffffffc02023da <exit_range+0x186>
ffffffffc020242c:	e032                	sd	a2,0(sp)
        intr_disable();
ffffffffc020242e:	e42a                	sd	a0,8(sp)
ffffffffc0202430:	d40fe0ef          	jal	ra,ffffffffc0200970 <intr_disable>
        pmm_manager->free_pages(base, n);
ffffffffc0202434:	000db783          	ld	a5,0(s11)
ffffffffc0202438:	6522                	ld	a0,8(sp)
ffffffffc020243a:	4585                	li	a1,1
ffffffffc020243c:	739c                	ld	a5,32(a5)
ffffffffc020243e:	9782                	jalr	a5
        intr_enable();
ffffffffc0202440:	d2afe0ef          	jal	ra,ffffffffc020096a <intr_enable>
ffffffffc0202444:	6602                	ld	a2,0(sp)
ffffffffc0202446:	000de717          	auipc	a4,0xde
ffffffffc020244a:	df270713          	addi	a4,a4,-526 # ffffffffc02e0238 <pages>
ffffffffc020244e:	6885                	lui	a7,0x1
ffffffffc0202450:	00080337          	lui	t1,0x80
ffffffffc0202454:	fff80e37          	lui	t3,0xfff80
ffffffffc0202458:	000de817          	auipc	a6,0xde
ffffffffc020245c:	df080813          	addi	a6,a6,-528 # ffffffffc02e0248 <va_pa_offset>
                        pd0[PDX0(d0start)] = 0;
ffffffffc0202460:	0004b023          	sd	zero,0(s1)
ffffffffc0202464:	b7a5                	j	ffffffffc02023cc <exit_range+0x178>
ffffffffc0202466:	e02a                	sd	a0,0(sp)
        intr_disable();
ffffffffc0202468:	d08fe0ef          	jal	ra,ffffffffc0200970 <intr_disable>
        pmm_manager->free_pages(base, n);
ffffffffc020246c:	000db783          	ld	a5,0(s11)
ffffffffc0202470:	6502                	ld	a0,0(sp)
ffffffffc0202472:	4585                	li	a1,1
ffffffffc0202474:	739c                	ld	a5,32(a5)
ffffffffc0202476:	9782                	jalr	a5
        intr_enable();
ffffffffc0202478:	cf2fe0ef          	jal	ra,ffffffffc020096a <intr_enable>
ffffffffc020247c:	000de717          	auipc	a4,0xde
ffffffffc0202480:	dbc70713          	addi	a4,a4,-580 # ffffffffc02e0238 <pages>
                pgdir[PDX1(d1start)] = 0;
ffffffffc0202484:	00043023          	sd	zero,0(s0)
ffffffffc0202488:	bfb5                	j	ffffffffc0202404 <exit_range+0x1b0>
    assert(start % PGSIZE == 0 && end % PGSIZE == 0);
ffffffffc020248a:	00004697          	auipc	a3,0x4
ffffffffc020248e:	77668693          	addi	a3,a3,1910 # ffffffffc0206c00 <default_pmm_manager+0x188>
ffffffffc0202492:	00004617          	auipc	a2,0x4
ffffffffc0202496:	23660613          	addi	a2,a2,566 # ffffffffc02066c8 <commands+0x5f0>
ffffffffc020249a:	15a00593          	li	a1,346
ffffffffc020249e:	00004517          	auipc	a0,0x4
ffffffffc02024a2:	72a50513          	addi	a0,a0,1834 # ffffffffc0206bc8 <default_pmm_manager+0x150>
ffffffffc02024a6:	faffd0ef          	jal	ra,ffffffffc0200454 <__panic>
    return KADDR(page2pa(page));
ffffffffc02024aa:	00004617          	auipc	a2,0x4
ffffffffc02024ae:	60660613          	addi	a2,a2,1542 # ffffffffc0206ab0 <default_pmm_manager+0x38>
ffffffffc02024b2:	07100593          	li	a1,113
ffffffffc02024b6:	00004517          	auipc	a0,0x4
ffffffffc02024ba:	62250513          	addi	a0,a0,1570 # ffffffffc0206ad8 <default_pmm_manager+0x60>
ffffffffc02024be:	f97fd0ef          	jal	ra,ffffffffc0200454 <__panic>
ffffffffc02024c2:	8e1ff0ef          	jal	ra,ffffffffc0201da2 <pa2page.part.0>
    assert(USER_ACCESS(start, end));
ffffffffc02024c6:	00004697          	auipc	a3,0x4
ffffffffc02024ca:	76a68693          	addi	a3,a3,1898 # ffffffffc0206c30 <default_pmm_manager+0x1b8>
ffffffffc02024ce:	00004617          	auipc	a2,0x4
ffffffffc02024d2:	1fa60613          	addi	a2,a2,506 # ffffffffc02066c8 <commands+0x5f0>
ffffffffc02024d6:	15b00593          	li	a1,347
ffffffffc02024da:	00004517          	auipc	a0,0x4
ffffffffc02024de:	6ee50513          	addi	a0,a0,1774 # ffffffffc0206bc8 <default_pmm_manager+0x150>
ffffffffc02024e2:	f73fd0ef          	jal	ra,ffffffffc0200454 <__panic>

ffffffffc02024e6 <page_insert>:
{
ffffffffc02024e6:	7179                	addi	sp,sp,-48
ffffffffc02024e8:	e44e                	sd	s3,8(sp)
ffffffffc02024ea:	89b2                	mv	s3,a2
ffffffffc02024ec:	e84a                	sd	s2,16(sp)
    pte_t *ptep = get_pte(pgdir, la, 1);
ffffffffc02024ee:	4605                	li	a2,1
{
ffffffffc02024f0:	892e                	mv	s2,a1
    pte_t *ptep = get_pte(pgdir, la, 1);
ffffffffc02024f2:	85ce                	mv	a1,s3
{
ffffffffc02024f4:	ec26                	sd	s1,24(sp)
ffffffffc02024f6:	f406                	sd	ra,40(sp)
ffffffffc02024f8:	f022                	sd	s0,32(sp)
ffffffffc02024fa:	84b6                	mv	s1,a3
    pte_t *ptep = get_pte(pgdir, la, 1);
ffffffffc02024fc:	997ff0ef          	jal	ra,ffffffffc0201e92 <get_pte>
    if (ptep == NULL)
ffffffffc0202500:	c171                	beqz	a0,ffffffffc02025c4 <page_insert+0xde>
    if (*ptep & PTE_V)
ffffffffc0202502:	611c                	ld	a5,0(a0)
ffffffffc0202504:	0017f713          	andi	a4,a5,1
ffffffffc0202508:	eb39                	bnez	a4,ffffffffc020255e <page_insert+0x78>
    return &pages[PPN(pa) - nbase];
ffffffffc020250a:	000de797          	auipc	a5,0xde
ffffffffc020250e:	d2e7b783          	ld	a5,-722(a5) # ffffffffc02e0238 <pages>
    struct Page *old_page = NULL;
ffffffffc0202512:	4401                	li	s0,0
    if (old_page != page)
ffffffffc0202514:	01240763          	beq	s0,s2,ffffffffc0202522 <page_insert+0x3c>
    page->ref += 1;
ffffffffc0202518:	00092703          	lw	a4,0(s2) # ffffffffffe00000 <end+0x3fb1fd80>
ffffffffc020251c:	2705                	addiw	a4,a4,1
ffffffffc020251e:	00e92023          	sw	a4,0(s2)
    return page - pages + nbase;
ffffffffc0202522:	40f907b3          	sub	a5,s2,a5
ffffffffc0202526:	00080737          	lui	a4,0x80
ffffffffc020252a:	8799                	srai	a5,a5,0x6
ffffffffc020252c:	97ba                	add	a5,a5,a4
    return (ppn << PTE_PPN_SHIFT) | PTE_V | type;
ffffffffc020252e:	07aa                	slli	a5,a5,0xa
ffffffffc0202530:	8cdd                	or	s1,s1,a5
ffffffffc0202532:	0014e493          	ori	s1,s1,1
    *ptep = pte_create(page2ppn(page), PTE_V | perm);
ffffffffc0202536:	e104                	sd	s1,0(a0)
    asm volatile("sfence.vma %0" : : "r"(la));
ffffffffc0202538:	12098073          	sfence.vma	s3
    if (old_page != NULL && old_page != page && page_ref_dec(old_page) == 0)
ffffffffc020253c:	c801                	beqz	s0,ffffffffc020254c <page_insert+0x66>
ffffffffc020253e:	01240763          	beq	s0,s2,ffffffffc020254c <page_insert+0x66>
    page->ref -= 1;
ffffffffc0202542:	401c                	lw	a5,0(s0)
ffffffffc0202544:	fff7849b          	addiw	s1,a5,-1
ffffffffc0202548:	c004                	sw	s1,0(s0)
ffffffffc020254a:	cc85                	beqz	s1,ffffffffc0202582 <page_insert+0x9c>
    return 0;
ffffffffc020254c:	4481                	li	s1,0
}
ffffffffc020254e:	70a2                	ld	ra,40(sp)
ffffffffc0202550:	7402                	ld	s0,32(sp)
ffffffffc0202552:	6942                	ld	s2,16(sp)
ffffffffc0202554:	69a2                	ld	s3,8(sp)
ffffffffc0202556:	8526                	mv	a0,s1
ffffffffc0202558:	64e2                	ld	s1,24(sp)
ffffffffc020255a:	6145                	addi	sp,sp,48
ffffffffc020255c:	8082                	ret
    return pa2page(PTE_ADDR(pte));
ffffffffc020255e:	078a                	slli	a5,a5,0x2
ffffffffc0202560:	83b1                	srli	a5,a5,0xc
    if (PPN(pa) >= npage)
ffffffffc0202562:	000de717          	auipc	a4,0xde
ffffffffc0202566:	cce73703          	ld	a4,-818(a4) # ffffffffc02e0230 <npage>
ffffffffc020256a:	04e7ff63          	bgeu	a5,a4,ffffffffc02025c8 <page_insert+0xe2>
    return &pages[PPN(pa) - nbase];
ffffffffc020256e:	fff80437          	lui	s0,0xfff80
ffffffffc0202572:	943e                	add	s0,s0,a5
ffffffffc0202574:	041a                	slli	s0,s0,0x6
ffffffffc0202576:	000de797          	auipc	a5,0xde
ffffffffc020257a:	cc27b783          	ld	a5,-830(a5) # ffffffffc02e0238 <pages>
ffffffffc020257e:	943e                	add	s0,s0,a5
ffffffffc0202580:	bf51                	j	ffffffffc0202514 <page_insert+0x2e>
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0202582:	100027f3          	csrr	a5,sstatus
ffffffffc0202586:	8b89                	andi	a5,a5,2
ffffffffc0202588:	e38d                	bnez	a5,ffffffffc02025aa <page_insert+0xc4>
        pmm_manager->free_pages(base, n);
ffffffffc020258a:	000de797          	auipc	a5,0xde
ffffffffc020258e:	cb67b783          	ld	a5,-842(a5) # ffffffffc02e0240 <pmm_manager>
ffffffffc0202592:	739c                	ld	a5,32(a5)
ffffffffc0202594:	8522                	mv	a0,s0
ffffffffc0202596:	4585                	li	a1,1
ffffffffc0202598:	9782                	jalr	a5
}
ffffffffc020259a:	70a2                	ld	ra,40(sp)
ffffffffc020259c:	7402                	ld	s0,32(sp)
ffffffffc020259e:	6942                	ld	s2,16(sp)
ffffffffc02025a0:	69a2                	ld	s3,8(sp)
ffffffffc02025a2:	8526                	mv	a0,s1
ffffffffc02025a4:	64e2                	ld	s1,24(sp)
ffffffffc02025a6:	6145                	addi	sp,sp,48
ffffffffc02025a8:	8082                	ret
        intr_disable();
ffffffffc02025aa:	bc6fe0ef          	jal	ra,ffffffffc0200970 <intr_disable>
        pmm_manager->free_pages(base, n);
ffffffffc02025ae:	000de797          	auipc	a5,0xde
ffffffffc02025b2:	c927b783          	ld	a5,-878(a5) # ffffffffc02e0240 <pmm_manager>
ffffffffc02025b6:	739c                	ld	a5,32(a5)
ffffffffc02025b8:	4585                	li	a1,1
ffffffffc02025ba:	8522                	mv	a0,s0
ffffffffc02025bc:	9782                	jalr	a5
        intr_enable();
ffffffffc02025be:	bacfe0ef          	jal	ra,ffffffffc020096a <intr_enable>
ffffffffc02025c2:	b771                	j	ffffffffc020254e <page_insert+0x68>
        return -E_NO_MEM;
ffffffffc02025c4:	54f1                	li	s1,-4
ffffffffc02025c6:	b761                	j	ffffffffc020254e <page_insert+0x68>
ffffffffc02025c8:	fdaff0ef          	jal	ra,ffffffffc0201da2 <pa2page.part.0>

ffffffffc02025cc <page_remove>:
{
ffffffffc02025cc:	1101                	addi	sp,sp,-32
    pte_t *ptep = get_pte(pgdir, la, 0);
ffffffffc02025ce:	4601                	li	a2,0
{
ffffffffc02025d0:	e426                	sd	s1,8(sp)
ffffffffc02025d2:	ec06                	sd	ra,24(sp)
ffffffffc02025d4:	e822                	sd	s0,16(sp)
ffffffffc02025d6:	84ae                	mv	s1,a1
    pte_t *ptep = get_pte(pgdir, la, 0);
ffffffffc02025d8:	8bbff0ef          	jal	ra,ffffffffc0201e92 <get_pte>
    if (ptep == NULL || !(*ptep & PTE_V))
ffffffffc02025dc:	c509                	beqz	a0,ffffffffc02025e6 <page_remove+0x1a>
ffffffffc02025de:	611c                	ld	a5,0(a0)
ffffffffc02025e0:	0017f713          	andi	a4,a5,1
ffffffffc02025e4:	e711                	bnez	a4,ffffffffc02025f0 <page_remove+0x24>
}
ffffffffc02025e6:	60e2                	ld	ra,24(sp)
ffffffffc02025e8:	6442                	ld	s0,16(sp)
ffffffffc02025ea:	64a2                	ld	s1,8(sp)
ffffffffc02025ec:	6105                	addi	sp,sp,32
ffffffffc02025ee:	8082                	ret
    return pa2page(PTE_ADDR(pte));
ffffffffc02025f0:	078a                	slli	a5,a5,0x2
ffffffffc02025f2:	83b1                	srli	a5,a5,0xc
    if (PPN(pa) >= npage)
ffffffffc02025f4:	000de717          	auipc	a4,0xde
ffffffffc02025f8:	c3c73703          	ld	a4,-964(a4) # ffffffffc02e0230 <npage>
ffffffffc02025fc:	06e7f463          	bgeu	a5,a4,ffffffffc0202664 <page_remove+0x98>
    return &pages[PPN(pa) - nbase];
ffffffffc0202600:	fff80737          	lui	a4,0xfff80
ffffffffc0202604:	97ba                	add	a5,a5,a4
ffffffffc0202606:	000de417          	auipc	s0,0xde
ffffffffc020260a:	c3243403          	ld	s0,-974(s0) # ffffffffc02e0238 <pages>
ffffffffc020260e:	079a                	slli	a5,a5,0x6
ffffffffc0202610:	943e                	add	s0,s0,a5
    *ptep = 0;
ffffffffc0202612:	00053023          	sd	zero,0(a0)
    asm volatile("sfence.vma %0" : : "r"(la));
ffffffffc0202616:	12048073          	sfence.vma	s1
    page->ref -= 1;
ffffffffc020261a:	401c                	lw	a5,0(s0)
ffffffffc020261c:	fff7871b          	addiw	a4,a5,-1
ffffffffc0202620:	c018                	sw	a4,0(s0)
    if (page_ref_dec(page) == 0)
ffffffffc0202622:	f371                	bnez	a4,ffffffffc02025e6 <page_remove+0x1a>
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0202624:	100027f3          	csrr	a5,sstatus
ffffffffc0202628:	8b89                	andi	a5,a5,2
ffffffffc020262a:	ef89                	bnez	a5,ffffffffc0202644 <page_remove+0x78>
        pmm_manager->free_pages(base, n);
ffffffffc020262c:	000de797          	auipc	a5,0xde
ffffffffc0202630:	c147b783          	ld	a5,-1004(a5) # ffffffffc02e0240 <pmm_manager>
ffffffffc0202634:	8522                	mv	a0,s0
}
ffffffffc0202636:	6442                	ld	s0,16(sp)
ffffffffc0202638:	60e2                	ld	ra,24(sp)
ffffffffc020263a:	64a2                	ld	s1,8(sp)
        pmm_manager->free_pages(base, n);
ffffffffc020263c:	739c                	ld	a5,32(a5)
ffffffffc020263e:	4585                	li	a1,1
}
ffffffffc0202640:	6105                	addi	sp,sp,32
        pmm_manager->free_pages(base, n);
ffffffffc0202642:	8782                	jr	a5
        intr_disable();
ffffffffc0202644:	b2cfe0ef          	jal	ra,ffffffffc0200970 <intr_disable>
ffffffffc0202648:	000de797          	auipc	a5,0xde
ffffffffc020264c:	bf87b783          	ld	a5,-1032(a5) # ffffffffc02e0240 <pmm_manager>
ffffffffc0202650:	739c                	ld	a5,32(a5)
ffffffffc0202652:	8522                	mv	a0,s0
ffffffffc0202654:	4585                	li	a1,1
ffffffffc0202656:	9782                	jalr	a5
}
ffffffffc0202658:	6442                	ld	s0,16(sp)
ffffffffc020265a:	60e2                	ld	ra,24(sp)
ffffffffc020265c:	64a2                	ld	s1,8(sp)
ffffffffc020265e:	6105                	addi	sp,sp,32
        intr_enable();
ffffffffc0202660:	b0afe06f          	j	ffffffffc020096a <intr_enable>
ffffffffc0202664:	f3eff0ef          	jal	ra,ffffffffc0201da2 <pa2page.part.0>

ffffffffc0202668 <pmm_init>:
    pmm_manager = &default_pmm_manager;
ffffffffc0202668:	00004797          	auipc	a5,0x4
ffffffffc020266c:	41078793          	addi	a5,a5,1040 # ffffffffc0206a78 <default_pmm_manager>
    cprintf("memory management: %s\n", pmm_manager->name);
ffffffffc0202670:	638c                	ld	a1,0(a5)
{
ffffffffc0202672:	7159                	addi	sp,sp,-112
ffffffffc0202674:	f45e                	sd	s7,40(sp)
    cprintf("memory management: %s\n", pmm_manager->name);
ffffffffc0202676:	00004517          	auipc	a0,0x4
ffffffffc020267a:	5d250513          	addi	a0,a0,1490 # ffffffffc0206c48 <default_pmm_manager+0x1d0>
    pmm_manager = &default_pmm_manager;
ffffffffc020267e:	000deb97          	auipc	s7,0xde
ffffffffc0202682:	bc2b8b93          	addi	s7,s7,-1086 # ffffffffc02e0240 <pmm_manager>
{
ffffffffc0202686:	f486                	sd	ra,104(sp)
ffffffffc0202688:	e8ca                	sd	s2,80(sp)
ffffffffc020268a:	e4ce                	sd	s3,72(sp)
ffffffffc020268c:	e0d2                	sd	s4,64(sp)
    pmm_manager = &default_pmm_manager;
ffffffffc020268e:	00fbb023          	sd	a5,0(s7)
{
ffffffffc0202692:	f0a2                	sd	s0,96(sp)
ffffffffc0202694:	eca6                	sd	s1,88(sp)
ffffffffc0202696:	fc56                	sd	s5,56(sp)
ffffffffc0202698:	f85a                	sd	s6,48(sp)
ffffffffc020269a:	f062                	sd	s8,32(sp)
ffffffffc020269c:	ec66                	sd	s9,24(sp)
    cprintf("memory management: %s\n", pmm_manager->name);
ffffffffc020269e:	afbfd0ef          	jal	ra,ffffffffc0200198 <cprintf>
    pmm_manager->init();
ffffffffc02026a2:	000bb783          	ld	a5,0(s7)
    va_pa_offset = PHYSICAL_MEMORY_OFFSET;
ffffffffc02026a6:	000de997          	auipc	s3,0xde
ffffffffc02026aa:	ba298993          	addi	s3,s3,-1118 # ffffffffc02e0248 <va_pa_offset>
    pmm_manager->init();
ffffffffc02026ae:	679c                	ld	a5,8(a5)
ffffffffc02026b0:	9782                	jalr	a5
    uint64_t mem_base = get_memory_base();
ffffffffc02026b2:	aa4fe0ef          	jal	ra,ffffffffc0200956 <get_memory_base>
ffffffffc02026b6:	892a                	mv	s2,a0
    uint64_t mem_size = get_memory_size();
ffffffffc02026b8:	aa8fe0ef          	jal	ra,ffffffffc0200960 <get_memory_size>
    va_pa_offset = PHYSICAL_MEMORY_OFFSET;
ffffffffc02026bc:	55f5                	li	a1,-3
ffffffffc02026be:	05fa                	slli	a1,a1,0x1e
    if (mem_base != DRAM_BASE || mem_size == 0) {
ffffffffc02026c0:	4785                	li	a5,1
    va_pa_offset = PHYSICAL_MEMORY_OFFSET;
ffffffffc02026c2:	00b9b023          	sd	a1,0(s3)
    if (mem_base != DRAM_BASE || mem_size == 0) {
ffffffffc02026c6:	07fe                	slli	a5,a5,0x1f
    uint64_t mem_size = get_memory_size();
ffffffffc02026c8:	8a2a                	mv	s4,a0
    if (mem_base != DRAM_BASE || mem_size == 0) {
ffffffffc02026ca:	04f912e3          	bne	s2,a5,ffffffffc0202f0e <pmm_init+0x8a6>
ffffffffc02026ce:	040500e3          	beqz	a0,ffffffffc0202f0e <pmm_init+0x8a6>
    if (mem_end < mem_base) {  // address overflow
ffffffffc02026d2:	800007b7          	lui	a5,0x80000
    uint64_t mem_end = mem_base + mem_size;
ffffffffc02026d6:	992a                	add	s2,s2,a0
    if (mem_end < mem_base) {  // address overflow
ffffffffc02026d8:	fff7c793          	not	a5,a5
ffffffffc02026dc:	1327f3e3          	bgeu	a5,s2,ffffffffc0203002 <pmm_init+0x99a>
    if (mem_end > (KERNTOP - va_pa_offset)) {
ffffffffc02026e0:	47c5                	li	a5,17
ffffffffc02026e2:	07ee                	slli	a5,a5,0x1b
ffffffffc02026e4:	5927ef63          	bltu	a5,s2,ffffffffc0202c82 <pmm_init+0x61a>
ffffffffc02026e8:	40100793          	li	a5,1025
ffffffffc02026ec:	07d6                	slli	a5,a5,0x15
ffffffffc02026ee:	86ae                	mv	a3,a1
    if (mem_end <= (KERNBASE - va_pa_offset)) {
ffffffffc02026f0:	2327ffe3          	bgeu	a5,s2,ffffffffc020312e <pmm_init+0xac6>
    npage = mem_end / PGSIZE;
ffffffffc02026f4:	00c95793          	srli	a5,s2,0xc
ffffffffc02026f8:	000de497          	auipc	s1,0xde
ffffffffc02026fc:	b3848493          	addi	s1,s1,-1224 # ffffffffc02e0230 <npage>
ffffffffc0202700:	e09c                	sd	a5,0(s1)
    if (npage <= nbase) {
ffffffffc0202702:	000805b7          	lui	a1,0x80
ffffffffc0202706:	20f5f8e3          	bgeu	a1,a5,ffffffffc0203116 <pmm_init+0xaae>
        PADDR((uintptr_t)pages + sizeof(struct Page) * (npage - nbase));
ffffffffc020270a:	40b785b3          	sub	a1,a5,a1
ffffffffc020270e:	777d                	lui	a4,0xfffff
ffffffffc0202710:	000df797          	auipc	a5,0xdf
ffffffffc0202714:	b6f78793          	addi	a5,a5,-1169 # ffffffffc02e127f <end+0xfff>
ffffffffc0202718:	8ff9                	and	a5,a5,a4
    pages = (struct Page *)ROUNDUP((void *)end, PGSIZE);
ffffffffc020271a:	000deb17          	auipc	s6,0xde
ffffffffc020271e:	b1eb0b13          	addi	s6,s6,-1250 # ffffffffc02e0238 <pages>
        PADDR((uintptr_t)pages + sizeof(struct Page) * (npage - nbase));
ffffffffc0202722:	059a                	slli	a1,a1,0x6
    pages = (struct Page *)ROUNDUP((void *)end, PGSIZE);
ffffffffc0202724:	00fb3023          	sd	a5,0(s6)
        PADDR((uintptr_t)pages + sizeof(struct Page) * (npage - nbase));
ffffffffc0202728:	95be                	add	a1,a1,a5
ffffffffc020272a:	c0200737          	lui	a4,0xc0200
ffffffffc020272e:	1ce5e7e3          	bltu	a1,a4,ffffffffc02030fc <pmm_init+0xa94>
ffffffffc0202732:	8d95                	sub	a1,a1,a3
    for (size_t i = 0; i < npage - nbase; i++) {
ffffffffc0202734:	4801                	li	a6,0
ffffffffc0202736:	4305                	li	t1,1
ffffffffc0202738:	fff806b7          	lui	a3,0xfff80
    if (descriptor_end > mem_end) {
ffffffffc020273c:	00b97663          	bgeu	s2,a1,ffffffffc0202748 <pmm_init+0xe0>
ffffffffc0202740:	1a50006f          	j	ffffffffc02030e4 <pmm_init+0xa7c>
        struct Page *p = pages + i;
ffffffffc0202744:	000b3783          	ld	a5,0(s6)
ffffffffc0202748:	00681893          	slli	a7,a6,0x6
ffffffffc020274c:	97c6                	add	a5,a5,a7
        p->ref = 0;
ffffffffc020274e:	0007a023          	sw	zero,0(a5)
        p->flags = 0;
ffffffffc0202752:	0007b423          	sd	zero,8(a5)
        p->property = 0;
ffffffffc0202756:	0007a823          	sw	zero,16(a5)
ffffffffc020275a:	07a1                	addi	a5,a5,8
ffffffffc020275c:	4067b02f          	amoor.d	zero,t1,(a5)
    for (size_t i = 0; i < npage - nbase; i++) {
ffffffffc0202760:	609c                	ld	a5,0(s1)
ffffffffc0202762:	0805                	addi	a6,a6,1
ffffffffc0202764:	00d788b3          	add	a7,a5,a3
ffffffffc0202768:	fd186ee3          	bltu	a6,a7,ffffffffc0202744 <pmm_init+0xdc>
    uintptr_t freemem = ROUNDUP(descriptor_end, PGSIZE);
ffffffffc020276c:	6405                	lui	s0,0x1
ffffffffc020276e:	147d                	addi	s0,s0,-1
ffffffffc0202770:	95a2                	add	a1,a1,s0
ffffffffc0202772:	747d                	lui	s0,0xfffff
ffffffffc0202774:	8c6d                	and	s0,s0,a1
    uintptr_t managed_end = (uintptr_t)npage * PGSIZE;
ffffffffc0202776:	00c79713          	slli	a4,a5,0xc
    if (freemem < managed_end) {
ffffffffc020277a:	4ee46663          	bltu	s0,a4,ffffffffc0202c66 <pmm_init+0x5fe>
    cprintf("physical memory: base=0x%lx size=0x%lx end=0x%lx\n",
ffffffffc020277e:	4585                	li	a1,1
ffffffffc0202780:	86ca                	mv	a3,s2
ffffffffc0202782:	8652                	mv	a2,s4
ffffffffc0202784:	05fe                	slli	a1,a1,0x1f
ffffffffc0202786:	00004517          	auipc	a0,0x4
ffffffffc020278a:	63250513          	addi	a0,a0,1586 # ffffffffc0206db8 <default_pmm_manager+0x340>
ffffffffc020278e:	a0bfd0ef          	jal	ra,ffffffffc0200198 <cprintf>
    cprintf("page_init: npage=0x%lx pages=0x%016lx freemem=0x%lx\n",
ffffffffc0202792:	000b3603          	ld	a2,0(s6)
ffffffffc0202796:	608c                	ld	a1,0(s1)
ffffffffc0202798:	86a2                	mv	a3,s0
ffffffffc020279a:	00004517          	auipc	a0,0x4
ffffffffc020279e:	65650513          	addi	a0,a0,1622 # ffffffffc0206df0 <default_pmm_manager+0x378>
ffffffffc02027a2:	9f7fd0ef          	jal	ra,ffffffffc0200198 <cprintf>
    return page;
}

static void check_alloc_page(void)
{
    pmm_manager->check();
ffffffffc02027a6:	000bb783          	ld	a5,0(s7)
    boot_pgdir_va = (pte_t *)boot_page_table_sv39;
ffffffffc02027aa:	000de917          	auipc	s2,0xde
ffffffffc02027ae:	a7e90913          	addi	s2,s2,-1410 # ffffffffc02e0228 <boot_pgdir_va>
    pmm_manager->check();
ffffffffc02027b2:	7b9c                	ld	a5,48(a5)
ffffffffc02027b4:	9782                	jalr	a5
    cprintf("check_alloc_page() succeeded!\n");
ffffffffc02027b6:	00004517          	auipc	a0,0x4
ffffffffc02027ba:	67250513          	addi	a0,a0,1650 # ffffffffc0206e28 <default_pmm_manager+0x3b0>
ffffffffc02027be:	9dbfd0ef          	jal	ra,ffffffffc0200198 <cprintf>
    boot_pgdir_va = (pte_t *)boot_page_table_sv39;
ffffffffc02027c2:	00009697          	auipc	a3,0x9
ffffffffc02027c6:	83e68693          	addi	a3,a3,-1986 # ffffffffc020b000 <boot_page_table_sv39>
ffffffffc02027ca:	00d93023          	sd	a3,0(s2)
    boot_pgdir_pa = PADDR(boot_pgdir_va);
ffffffffc02027ce:	c02007b7          	lui	a5,0xc0200
ffffffffc02027d2:	0af6ede3          	bltu	a3,a5,ffffffffc020308c <pmm_init+0xa24>
ffffffffc02027d6:	0009b783          	ld	a5,0(s3)
ffffffffc02027da:	8e9d                	sub	a3,a3,a5
ffffffffc02027dc:	000de797          	auipc	a5,0xde
ffffffffc02027e0:	a4d7b223          	sd	a3,-1468(a5) # ffffffffc02e0220 <boot_pgdir_pa>
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc02027e4:	100027f3          	csrr	a5,sstatus
ffffffffc02027e8:	8b89                	andi	a5,a5,2
ffffffffc02027ea:	4e079363          	bnez	a5,ffffffffc0202cd0 <pmm_init+0x668>
        ret = pmm_manager->nr_free_pages();
ffffffffc02027ee:	000bb783          	ld	a5,0(s7)
ffffffffc02027f2:	779c                	ld	a5,40(a5)
ffffffffc02027f4:	9782                	jalr	a5
ffffffffc02027f6:	842a                	mv	s0,a0
    // so npage is always larger than KMEMSIZE / PGSIZE
    size_t nr_free_store;

    nr_free_store = nr_free_pages();

    assert(npage <= KERNTOP / PGSIZE);
ffffffffc02027f8:	6098                	ld	a4,0(s1)
ffffffffc02027fa:	c80007b7          	lui	a5,0xc8000
ffffffffc02027fe:	83b1                	srli	a5,a5,0xc
ffffffffc0202800:	0ce7e2e3          	bltu	a5,a4,ffffffffc02030c4 <pmm_init+0xa5c>
    assert(boot_pgdir_va != NULL && (uint32_t)PGOFF(boot_pgdir_va) == 0);
ffffffffc0202804:	00093503          	ld	a0,0(s2)
ffffffffc0202808:	08050ee3          	beqz	a0,ffffffffc02030a4 <pmm_init+0xa3c>
ffffffffc020280c:	03451793          	slli	a5,a0,0x34
ffffffffc0202810:	08079ae3          	bnez	a5,ffffffffc02030a4 <pmm_init+0xa3c>
    assert(get_page(boot_pgdir_va, 0x0, NULL) == NULL);
ffffffffc0202814:	4601                	li	a2,0
ffffffffc0202816:	4581                	li	a1,0
ffffffffc0202818:	8a3ff0ef          	jal	ra,ffffffffc02020ba <get_page>
ffffffffc020281c:	040518e3          	bnez	a0,ffffffffc020306c <pmm_init+0xa04>
ffffffffc0202820:	100027f3          	csrr	a5,sstatus
ffffffffc0202824:	8b89                	andi	a5,a5,2
ffffffffc0202826:	48079a63          	bnez	a5,ffffffffc0202cba <pmm_init+0x652>
        page = pmm_manager->alloc_pages(n);
ffffffffc020282a:	000bb783          	ld	a5,0(s7)
ffffffffc020282e:	4505                	li	a0,1
ffffffffc0202830:	6f9c                	ld	a5,24(a5)
ffffffffc0202832:	9782                	jalr	a5
ffffffffc0202834:	8a2a                	mv	s4,a0

    struct Page *p1, *p2;
    p1 = alloc_page();
    assert(page_insert(boot_pgdir_va, p1, 0x0, 0) == 0);
ffffffffc0202836:	00093503          	ld	a0,0(s2)
ffffffffc020283a:	4681                	li	a3,0
ffffffffc020283c:	4601                	li	a2,0
ffffffffc020283e:	85d2                	mv	a1,s4
ffffffffc0202840:	ca7ff0ef          	jal	ra,ffffffffc02024e6 <page_insert>
ffffffffc0202844:	6a051563          	bnez	a0,ffffffffc0202eee <pmm_init+0x886>

    pte_t *ptep;
    assert((ptep = get_pte(boot_pgdir_va, 0x0, 0)) != NULL);
ffffffffc0202848:	00093503          	ld	a0,0(s2)
ffffffffc020284c:	4601                	li	a2,0
ffffffffc020284e:	4581                	li	a1,0
ffffffffc0202850:	e42ff0ef          	jal	ra,ffffffffc0201e92 <get_pte>
ffffffffc0202854:	66050d63          	beqz	a0,ffffffffc0202ece <pmm_init+0x866>
    assert(pte2page(*ptep) == p1);
ffffffffc0202858:	611c                	ld	a5,0(a0)
    if (!(pte & PTE_V))
ffffffffc020285a:	0017f713          	andi	a4,a5,1
ffffffffc020285e:	5a070663          	beqz	a4,ffffffffc0202e0a <pmm_init+0x7a2>
    if (PPN(pa) >= npage)
ffffffffc0202862:	6098                	ld	a4,0(s1)
    return pa2page(PTE_ADDR(pte));
ffffffffc0202864:	078a                	slli	a5,a5,0x2
ffffffffc0202866:	83b1                	srli	a5,a5,0xc
    if (PPN(pa) >= npage)
ffffffffc0202868:	58e7ff63          	bgeu	a5,a4,ffffffffc0202e06 <pmm_init+0x79e>
    return &pages[PPN(pa) - nbase];
ffffffffc020286c:	000b3683          	ld	a3,0(s6)
ffffffffc0202870:	fff80637          	lui	a2,0xfff80
ffffffffc0202874:	97b2                	add	a5,a5,a2
ffffffffc0202876:	079a                	slli	a5,a5,0x6
ffffffffc0202878:	97b6                	add	a5,a5,a3
ffffffffc020287a:	76fa1463          	bne	s4,a5,ffffffffc0202fe2 <pmm_init+0x97a>
    assert(page_ref(p1) == 1);
ffffffffc020287e:	000a2683          	lw	a3,0(s4) # 1000 <_binary_obj___user_faultread_out_size-0x9130>
ffffffffc0202882:	4785                	li	a5,1
ffffffffc0202884:	72f69f63          	bne	a3,a5,ffffffffc0202fc2 <pmm_init+0x95a>

    ptep = (pte_t *)KADDR(PDE_ADDR(boot_pgdir_va[0]));
ffffffffc0202888:	00093503          	ld	a0,0(s2)
ffffffffc020288c:	77fd                	lui	a5,0xfffff
ffffffffc020288e:	6114                	ld	a3,0(a0)
ffffffffc0202890:	068a                	slli	a3,a3,0x2
ffffffffc0202892:	8efd                	and	a3,a3,a5
ffffffffc0202894:	00c6d613          	srli	a2,a3,0xc
ffffffffc0202898:	7ae67e63          	bgeu	a2,a4,ffffffffc0203054 <pmm_init+0x9ec>
ffffffffc020289c:	0009bc03          	ld	s8,0(s3)
    ptep = (pte_t *)KADDR(PDE_ADDR(ptep[0])) + 1;
ffffffffc02028a0:	96e2                	add	a3,a3,s8
ffffffffc02028a2:	0006ba83          	ld	s5,0(a3)
ffffffffc02028a6:	0a8a                	slli	s5,s5,0x2
ffffffffc02028a8:	00fafab3          	and	s5,s5,a5
ffffffffc02028ac:	00cad793          	srli	a5,s5,0xc
ffffffffc02028b0:	78e7f563          	bgeu	a5,a4,ffffffffc020303a <pmm_init+0x9d2>
    assert(get_pte(boot_pgdir_va, PGSIZE, 0) == ptep);
ffffffffc02028b4:	4601                	li	a2,0
ffffffffc02028b6:	6585                	lui	a1,0x1
    ptep = (pte_t *)KADDR(PDE_ADDR(ptep[0])) + 1;
ffffffffc02028b8:	9ae2                	add	s5,s5,s8
    assert(get_pte(boot_pgdir_va, PGSIZE, 0) == ptep);
ffffffffc02028ba:	dd8ff0ef          	jal	ra,ffffffffc0201e92 <get_pte>
    ptep = (pte_t *)KADDR(PDE_ADDR(ptep[0])) + 1;
ffffffffc02028be:	0aa1                	addi	s5,s5,8
    assert(get_pte(boot_pgdir_va, PGSIZE, 0) == ptep);
ffffffffc02028c0:	75551d63          	bne	a0,s5,ffffffffc020301a <pmm_init+0x9b2>
ffffffffc02028c4:	100027f3          	csrr	a5,sstatus
ffffffffc02028c8:	8b89                	andi	a5,a5,2
ffffffffc02028ca:	3c079d63          	bnez	a5,ffffffffc0202ca4 <pmm_init+0x63c>
        page = pmm_manager->alloc_pages(n);
ffffffffc02028ce:	000bb783          	ld	a5,0(s7)
ffffffffc02028d2:	4505                	li	a0,1
ffffffffc02028d4:	6f9c                	ld	a5,24(a5)
ffffffffc02028d6:	9782                	jalr	a5
ffffffffc02028d8:	8c2a                	mv	s8,a0

    p2 = alloc_page();
    assert(page_insert(boot_pgdir_va, p2, PGSIZE, PTE_U | PTE_W) == 0);
ffffffffc02028da:	00093503          	ld	a0,0(s2)
ffffffffc02028de:	46d1                	li	a3,20
ffffffffc02028e0:	6605                	lui	a2,0x1
ffffffffc02028e2:	85e2                	mv	a1,s8
ffffffffc02028e4:	c03ff0ef          	jal	ra,ffffffffc02024e6 <page_insert>
ffffffffc02028e8:	240510e3          	bnez	a0,ffffffffc0203328 <pmm_init+0xcc0>
    assert((ptep = get_pte(boot_pgdir_va, PGSIZE, 0)) != NULL);
ffffffffc02028ec:	00093503          	ld	a0,0(s2)
ffffffffc02028f0:	4601                	li	a2,0
ffffffffc02028f2:	6585                	lui	a1,0x1
ffffffffc02028f4:	d9eff0ef          	jal	ra,ffffffffc0201e92 <get_pte>
ffffffffc02028f8:	200508e3          	beqz	a0,ffffffffc0203308 <pmm_init+0xca0>
    assert(*ptep & PTE_U);
ffffffffc02028fc:	611c                	ld	a5,0(a0)
ffffffffc02028fe:	0107f713          	andi	a4,a5,16
ffffffffc0202902:	1e0703e3          	beqz	a4,ffffffffc02032e8 <pmm_init+0xc80>
    assert(*ptep & PTE_W);
ffffffffc0202906:	8b91                	andi	a5,a5,4
ffffffffc0202908:	1c0780e3          	beqz	a5,ffffffffc02032c8 <pmm_init+0xc60>
    assert(boot_pgdir_va[0] & PTE_U);
ffffffffc020290c:	00093503          	ld	a0,0(s2)
ffffffffc0202910:	611c                	ld	a5,0(a0)
ffffffffc0202912:	8bc1                	andi	a5,a5,16
ffffffffc0202914:	18078ae3          	beqz	a5,ffffffffc02032a8 <pmm_init+0xc40>
    assert(page_ref(p2) == 1);
ffffffffc0202918:	000c2703          	lw	a4,0(s8)
ffffffffc020291c:	4785                	li	a5,1
ffffffffc020291e:	16f715e3          	bne	a4,a5,ffffffffc0203288 <pmm_init+0xc20>

    assert(page_insert(boot_pgdir_va, p1, PGSIZE, 0) == 0);
ffffffffc0202922:	4681                	li	a3,0
ffffffffc0202924:	6605                	lui	a2,0x1
ffffffffc0202926:	85d2                	mv	a1,s4
ffffffffc0202928:	bbfff0ef          	jal	ra,ffffffffc02024e6 <page_insert>
ffffffffc020292c:	12051ee3          	bnez	a0,ffffffffc0203268 <pmm_init+0xc00>
    assert(page_ref(p1) == 2);
ffffffffc0202930:	000a2703          	lw	a4,0(s4)
ffffffffc0202934:	4789                	li	a5,2
ffffffffc0202936:	10f719e3          	bne	a4,a5,ffffffffc0203248 <pmm_init+0xbe0>
    assert(page_ref(p2) == 0);
ffffffffc020293a:	000c2783          	lw	a5,0(s8)
ffffffffc020293e:	0e0795e3          	bnez	a5,ffffffffc0203228 <pmm_init+0xbc0>
    assert((ptep = get_pte(boot_pgdir_va, PGSIZE, 0)) != NULL);
ffffffffc0202942:	00093503          	ld	a0,0(s2)
ffffffffc0202946:	4601                	li	a2,0
ffffffffc0202948:	6585                	lui	a1,0x1
ffffffffc020294a:	d48ff0ef          	jal	ra,ffffffffc0201e92 <get_pte>
ffffffffc020294e:	0a050de3          	beqz	a0,ffffffffc0203208 <pmm_init+0xba0>
    assert(pte2page(*ptep) == p1);
ffffffffc0202952:	6118                	ld	a4,0(a0)
    if (!(pte & PTE_V))
ffffffffc0202954:	00177793          	andi	a5,a4,1
ffffffffc0202958:	4a078963          	beqz	a5,ffffffffc0202e0a <pmm_init+0x7a2>
    if (PPN(pa) >= npage)
ffffffffc020295c:	6094                	ld	a3,0(s1)
    return pa2page(PTE_ADDR(pte));
ffffffffc020295e:	00271793          	slli	a5,a4,0x2
ffffffffc0202962:	83b1                	srli	a5,a5,0xc
    if (PPN(pa) >= npage)
ffffffffc0202964:	4ad7f163          	bgeu	a5,a3,ffffffffc0202e06 <pmm_init+0x79e>
    return &pages[PPN(pa) - nbase];
ffffffffc0202968:	000b3683          	ld	a3,0(s6)
ffffffffc020296c:	fff80ab7          	lui	s5,0xfff80
ffffffffc0202970:	97d6                	add	a5,a5,s5
ffffffffc0202972:	079a                	slli	a5,a5,0x6
ffffffffc0202974:	97b6                	add	a5,a5,a3
ffffffffc0202976:	06fa19e3          	bne	s4,a5,ffffffffc02031e8 <pmm_init+0xb80>
    assert((*ptep & PTE_U) == 0);
ffffffffc020297a:	8b41                	andi	a4,a4,16
ffffffffc020297c:	040716e3          	bnez	a4,ffffffffc02031c8 <pmm_init+0xb60>

    page_remove(boot_pgdir_va, 0x0);
ffffffffc0202980:	00093503          	ld	a0,0(s2)
ffffffffc0202984:	4581                	li	a1,0
ffffffffc0202986:	c47ff0ef          	jal	ra,ffffffffc02025cc <page_remove>
    assert(page_ref(p1) == 1);
ffffffffc020298a:	000a2c83          	lw	s9,0(s4)
ffffffffc020298e:	4785                	li	a5,1
ffffffffc0202990:	00fc9ce3          	bne	s9,a5,ffffffffc02031a8 <pmm_init+0xb40>
    assert(page_ref(p2) == 0);
ffffffffc0202994:	000c2783          	lw	a5,0(s8)
ffffffffc0202998:	7e079863          	bnez	a5,ffffffffc0203188 <pmm_init+0xb20>

    page_remove(boot_pgdir_va, PGSIZE);
ffffffffc020299c:	00093503          	ld	a0,0(s2)
ffffffffc02029a0:	6585                	lui	a1,0x1
ffffffffc02029a2:	c2bff0ef          	jal	ra,ffffffffc02025cc <page_remove>
    assert(page_ref(p1) == 0);
ffffffffc02029a6:	000a2783          	lw	a5,0(s4)
ffffffffc02029aa:	7a079f63          	bnez	a5,ffffffffc0203168 <pmm_init+0xb00>
    assert(page_ref(p2) == 0);
ffffffffc02029ae:	000c2783          	lw	a5,0(s8)
ffffffffc02029b2:	78079b63          	bnez	a5,ffffffffc0203148 <pmm_init+0xae0>

    assert(page_ref(pde2page(boot_pgdir_va[0])) == 1);
ffffffffc02029b6:	00093a03          	ld	s4,0(s2)
    if (PPN(pa) >= npage)
ffffffffc02029ba:	6098                	ld	a4,0(s1)
    return pa2page(PDE_ADDR(pde));
ffffffffc02029bc:	000a3683          	ld	a3,0(s4)
ffffffffc02029c0:	068a                	slli	a3,a3,0x2
ffffffffc02029c2:	82b1                	srli	a3,a3,0xc
    if (PPN(pa) >= npage)
ffffffffc02029c4:	44e6f163          	bgeu	a3,a4,ffffffffc0202e06 <pmm_init+0x79e>
    return &pages[PPN(pa) - nbase];
ffffffffc02029c8:	000b3503          	ld	a0,0(s6)
ffffffffc02029cc:	96d6                	add	a3,a3,s5
ffffffffc02029ce:	069a                	slli	a3,a3,0x6
    return page->ref;
ffffffffc02029d0:	00d507b3          	add	a5,a0,a3
ffffffffc02029d4:	439c                	lw	a5,0(a5)
ffffffffc02029d6:	5d979663          	bne	a5,s9,ffffffffc0202fa2 <pmm_init+0x93a>
    return page - pages + nbase;
ffffffffc02029da:	8699                	srai	a3,a3,0x6
ffffffffc02029dc:	000805b7          	lui	a1,0x80
ffffffffc02029e0:	96ae                	add	a3,a3,a1
    return KADDR(page2pa(page));
ffffffffc02029e2:	00c69613          	slli	a2,a3,0xc
ffffffffc02029e6:	8231                	srli	a2,a2,0xc
    return page2ppn(page) << PGSHIFT;
ffffffffc02029e8:	06b2                	slli	a3,a3,0xc
    return KADDR(page2pa(page));
ffffffffc02029ea:	5ae67063          	bgeu	a2,a4,ffffffffc0202f8a <pmm_init+0x922>

    pde_t *pd1 = boot_pgdir_va, *pd0 = page2kva(pde2page(boot_pgdir_va[0]));
    free_page(pde2page(pd0[0]));
ffffffffc02029ee:	0009b603          	ld	a2,0(s3)
ffffffffc02029f2:	96b2                	add	a3,a3,a2
    return pa2page(PDE_ADDR(pde));
ffffffffc02029f4:	629c                	ld	a5,0(a3)
ffffffffc02029f6:	078a                	slli	a5,a5,0x2
ffffffffc02029f8:	83b1                	srli	a5,a5,0xc
    if (PPN(pa) >= npage)
ffffffffc02029fa:	40e7f663          	bgeu	a5,a4,ffffffffc0202e06 <pmm_init+0x79e>
    return &pages[PPN(pa) - nbase];
ffffffffc02029fe:	8f8d                	sub	a5,a5,a1
ffffffffc0202a00:	079a                	slli	a5,a5,0x6
ffffffffc0202a02:	953e                	add	a0,a0,a5
ffffffffc0202a04:	100027f3          	csrr	a5,sstatus
ffffffffc0202a08:	8b89                	andi	a5,a5,2
ffffffffc0202a0a:	30079d63          	bnez	a5,ffffffffc0202d24 <pmm_init+0x6bc>
        pmm_manager->free_pages(base, n);
ffffffffc0202a0e:	000bb783          	ld	a5,0(s7)
ffffffffc0202a12:	4585                	li	a1,1
ffffffffc0202a14:	739c                	ld	a5,32(a5)
ffffffffc0202a16:	9782                	jalr	a5
    return pa2page(PDE_ADDR(pde));
ffffffffc0202a18:	000a3783          	ld	a5,0(s4)
    if (PPN(pa) >= npage)
ffffffffc0202a1c:	6098                	ld	a4,0(s1)
    return pa2page(PDE_ADDR(pde));
ffffffffc0202a1e:	078a                	slli	a5,a5,0x2
ffffffffc0202a20:	83b1                	srli	a5,a5,0xc
    if (PPN(pa) >= npage)
ffffffffc0202a22:	3ee7f263          	bgeu	a5,a4,ffffffffc0202e06 <pmm_init+0x79e>
    return &pages[PPN(pa) - nbase];
ffffffffc0202a26:	000b3503          	ld	a0,0(s6)
ffffffffc0202a2a:	fff80737          	lui	a4,0xfff80
ffffffffc0202a2e:	97ba                	add	a5,a5,a4
ffffffffc0202a30:	079a                	slli	a5,a5,0x6
ffffffffc0202a32:	953e                	add	a0,a0,a5
ffffffffc0202a34:	100027f3          	csrr	a5,sstatus
ffffffffc0202a38:	8b89                	andi	a5,a5,2
ffffffffc0202a3a:	2c079963          	bnez	a5,ffffffffc0202d0c <pmm_init+0x6a4>
ffffffffc0202a3e:	000bb783          	ld	a5,0(s7)
ffffffffc0202a42:	4585                	li	a1,1
ffffffffc0202a44:	739c                	ld	a5,32(a5)
ffffffffc0202a46:	9782                	jalr	a5
    free_page(pde2page(pd1[0]));
    boot_pgdir_va[0] = 0;
ffffffffc0202a48:	00093783          	ld	a5,0(s2)
ffffffffc0202a4c:	0007b023          	sd	zero,0(a5) # fffffffffffff000 <end+0x3fd1ed80>
    asm volatile("sfence.vma");
ffffffffc0202a50:	12000073          	sfence.vma
ffffffffc0202a54:	100027f3          	csrr	a5,sstatus
ffffffffc0202a58:	8b89                	andi	a5,a5,2
ffffffffc0202a5a:	28079f63          	bnez	a5,ffffffffc0202cf8 <pmm_init+0x690>
        ret = pmm_manager->nr_free_pages();
ffffffffc0202a5e:	000bb783          	ld	a5,0(s7)
ffffffffc0202a62:	779c                	ld	a5,40(a5)
ffffffffc0202a64:	9782                	jalr	a5
ffffffffc0202a66:	8a2a                	mv	s4,a0
    flush_tlb();

    assert(nr_free_store == nr_free_pages());
ffffffffc0202a68:	45441363          	bne	s0,s4,ffffffffc0202eae <pmm_init+0x846>

    cprintf("check_pgdir() succeeded!\n");
ffffffffc0202a6c:	00004517          	auipc	a0,0x4
ffffffffc0202a70:	6e450513          	addi	a0,a0,1764 # ffffffffc0207150 <default_pmm_manager+0x6d8>
ffffffffc0202a74:	f24fd0ef          	jal	ra,ffffffffc0200198 <cprintf>
ffffffffc0202a78:	100027f3          	csrr	a5,sstatus
ffffffffc0202a7c:	8b89                	andi	a5,a5,2
ffffffffc0202a7e:	26079363          	bnez	a5,ffffffffc0202ce4 <pmm_init+0x67c>
        ret = pmm_manager->nr_free_pages();
ffffffffc0202a82:	000bb783          	ld	a5,0(s7)
ffffffffc0202a86:	779c                	ld	a5,40(a5)
ffffffffc0202a88:	9782                	jalr	a5
ffffffffc0202a8a:	8c2a                	mv	s8,a0
    pte_t *ptep;
    int i;

    nr_free_store = nr_free_pages();

    for (i = ROUNDDOWN(KERNBASE, PGSIZE); i < npage * PGSIZE; i += PGSIZE)
ffffffffc0202a8c:	6098                	ld	a4,0(s1)
ffffffffc0202a8e:	c0200437          	lui	s0,0xc0200
    {
        assert((ptep = get_pte(boot_pgdir_va, (uintptr_t)KADDR(i), 0)) != NULL);
        assert(PTE_ADDR(*ptep) == i);
ffffffffc0202a92:	7afd                	lui	s5,0xfffff
    for (i = ROUNDDOWN(KERNBASE, PGSIZE); i < npage * PGSIZE; i += PGSIZE)
ffffffffc0202a94:	00c71793          	slli	a5,a4,0xc
ffffffffc0202a98:	6a05                	lui	s4,0x1
ffffffffc0202a9a:	02f47c63          	bgeu	s0,a5,ffffffffc0202ad2 <pmm_init+0x46a>
        assert((ptep = get_pte(boot_pgdir_va, (uintptr_t)KADDR(i), 0)) != NULL);
ffffffffc0202a9e:	00c45793          	srli	a5,s0,0xc
ffffffffc0202aa2:	00093503          	ld	a0,0(s2)
ffffffffc0202aa6:	30e7f363          	bgeu	a5,a4,ffffffffc0202dac <pmm_init+0x744>
ffffffffc0202aaa:	0009b583          	ld	a1,0(s3)
ffffffffc0202aae:	4601                	li	a2,0
ffffffffc0202ab0:	95a2                	add	a1,a1,s0
ffffffffc0202ab2:	be0ff0ef          	jal	ra,ffffffffc0201e92 <get_pte>
ffffffffc0202ab6:	32050863          	beqz	a0,ffffffffc0202de6 <pmm_init+0x77e>
        assert(PTE_ADDR(*ptep) == i);
ffffffffc0202aba:	611c                	ld	a5,0(a0)
ffffffffc0202abc:	078a                	slli	a5,a5,0x2
ffffffffc0202abe:	0157f7b3          	and	a5,a5,s5
ffffffffc0202ac2:	30879263          	bne	a5,s0,ffffffffc0202dc6 <pmm_init+0x75e>
    for (i = ROUNDDOWN(KERNBASE, PGSIZE); i < npage * PGSIZE; i += PGSIZE)
ffffffffc0202ac6:	6098                	ld	a4,0(s1)
ffffffffc0202ac8:	9452                	add	s0,s0,s4
ffffffffc0202aca:	00c71793          	slli	a5,a4,0xc
ffffffffc0202ace:	fcf468e3          	bltu	s0,a5,ffffffffc0202a9e <pmm_init+0x436>
    }

    assert(boot_pgdir_va[0] == 0);
ffffffffc0202ad2:	00093783          	ld	a5,0(s2)
ffffffffc0202ad6:	639c                	ld	a5,0(a5)
ffffffffc0202ad8:	3a079b63          	bnez	a5,ffffffffc0202e8e <pmm_init+0x826>
ffffffffc0202adc:	100027f3          	csrr	a5,sstatus
ffffffffc0202ae0:	8b89                	andi	a5,a5,2
ffffffffc0202ae2:	24079d63          	bnez	a5,ffffffffc0202d3c <pmm_init+0x6d4>
        page = pmm_manager->alloc_pages(n);
ffffffffc0202ae6:	000bb783          	ld	a5,0(s7)
ffffffffc0202aea:	4505                	li	a0,1
ffffffffc0202aec:	6f9c                	ld	a5,24(a5)
ffffffffc0202aee:	9782                	jalr	a5
ffffffffc0202af0:	8a2a                	mv	s4,a0

    struct Page *p;
    p = alloc_page();
    assert(page_insert(boot_pgdir_va, p, 0x100, PTE_W | PTE_R) == 0);
ffffffffc0202af2:	00093503          	ld	a0,0(s2)
ffffffffc0202af6:	4699                	li	a3,6
ffffffffc0202af8:	10000613          	li	a2,256
ffffffffc0202afc:	85d2                	mv	a1,s4
ffffffffc0202afe:	9e9ff0ef          	jal	ra,ffffffffc02024e6 <page_insert>
ffffffffc0202b02:	36051663          	bnez	a0,ffffffffc0202e6e <pmm_init+0x806>
    assert(page_ref(p) == 1);
ffffffffc0202b06:	000a2703          	lw	a4,0(s4) # 1000 <_binary_obj___user_faultread_out_size-0x9130>
ffffffffc0202b0a:	4785                	li	a5,1
ffffffffc0202b0c:	34f71163          	bne	a4,a5,ffffffffc0202e4e <pmm_init+0x7e6>
    assert(page_insert(boot_pgdir_va, p, 0x100 + PGSIZE, PTE_W | PTE_R) == 0);
ffffffffc0202b10:	00093503          	ld	a0,0(s2)
ffffffffc0202b14:	6405                	lui	s0,0x1
ffffffffc0202b16:	4699                	li	a3,6
ffffffffc0202b18:	10040613          	addi	a2,s0,256 # 1100 <_binary_obj___user_faultread_out_size-0x9030>
ffffffffc0202b1c:	85d2                	mv	a1,s4
ffffffffc0202b1e:	9c9ff0ef          	jal	ra,ffffffffc02024e6 <page_insert>
ffffffffc0202b22:	30051663          	bnez	a0,ffffffffc0202e2e <pmm_init+0x7c6>
    assert(page_ref(p) == 2);
ffffffffc0202b26:	000a2703          	lw	a4,0(s4)
ffffffffc0202b2a:	4789                	li	a5,2
ffffffffc0202b2c:	2ef71163          	bne	a4,a5,ffffffffc0202e0e <pmm_init+0x7a6>

    const char *str = "ucore: Hello world!!";
    strcpy((void *)0x100, str);
ffffffffc0202b30:	00004597          	auipc	a1,0x4
ffffffffc0202b34:	76858593          	addi	a1,a1,1896 # ffffffffc0207298 <default_pmm_manager+0x820>
ffffffffc0202b38:	10000513          	li	a0,256
ffffffffc0202b3c:	298030ef          	jal	ra,ffffffffc0205dd4 <strcpy>
    assert(strcmp((void *)0x100, (void *)(0x100 + PGSIZE)) == 0);
ffffffffc0202b40:	10040593          	addi	a1,s0,256
ffffffffc0202b44:	10000513          	li	a0,256
ffffffffc0202b48:	29e030ef          	jal	ra,ffffffffc0205de6 <strcmp>
ffffffffc0202b4c:	40051f63          	bnez	a0,ffffffffc0202f6a <pmm_init+0x902>
    return page - pages + nbase;
ffffffffc0202b50:	000b3683          	ld	a3,0(s6)
ffffffffc0202b54:	00080737          	lui	a4,0x80
    return KADDR(page2pa(page));
ffffffffc0202b58:	547d                	li	s0,-1
    return page - pages + nbase;
ffffffffc0202b5a:	40da06b3          	sub	a3,s4,a3
ffffffffc0202b5e:	8699                	srai	a3,a3,0x6
    return KADDR(page2pa(page));
ffffffffc0202b60:	609c                	ld	a5,0(s1)
    return page - pages + nbase;
ffffffffc0202b62:	96ba                	add	a3,a3,a4
    return KADDR(page2pa(page));
ffffffffc0202b64:	8031                	srli	s0,s0,0xc
ffffffffc0202b66:	0086f733          	and	a4,a3,s0
    return page2ppn(page) << PGSHIFT;
ffffffffc0202b6a:	06b2                	slli	a3,a3,0xc
    return KADDR(page2pa(page));
ffffffffc0202b6c:	40f77f63          	bgeu	a4,a5,ffffffffc0202f8a <pmm_init+0x922>

    *(char *)(page2kva(p) + 0x100) = '\0';
ffffffffc0202b70:	0009b783          	ld	a5,0(s3)
    assert(strlen((const char *)0x100) == 0);
ffffffffc0202b74:	10000513          	li	a0,256
    *(char *)(page2kva(p) + 0x100) = '\0';
ffffffffc0202b78:	96be                	add	a3,a3,a5
ffffffffc0202b7a:	10068023          	sb	zero,256(a3)
    assert(strlen((const char *)0x100) == 0);
ffffffffc0202b7e:	220030ef          	jal	ra,ffffffffc0205d9e <strlen>
ffffffffc0202b82:	3c051463          	bnez	a0,ffffffffc0202f4a <pmm_init+0x8e2>

    pde_t *pd1 = boot_pgdir_va, *pd0 = page2kva(pde2page(boot_pgdir_va[0]));
ffffffffc0202b86:	00093a83          	ld	s5,0(s2)
    if (PPN(pa) >= npage)
ffffffffc0202b8a:	609c                	ld	a5,0(s1)
    return pa2page(PDE_ADDR(pde));
ffffffffc0202b8c:	000ab683          	ld	a3,0(s5) # fffffffffffff000 <end+0x3fd1ed80>
ffffffffc0202b90:	068a                	slli	a3,a3,0x2
ffffffffc0202b92:	82b1                	srli	a3,a3,0xc
    if (PPN(pa) >= npage)
ffffffffc0202b94:	26f6f963          	bgeu	a3,a5,ffffffffc0202e06 <pmm_init+0x79e>
    return KADDR(page2pa(page));
ffffffffc0202b98:	8c75                	and	s0,s0,a3
    return page2ppn(page) << PGSHIFT;
ffffffffc0202b9a:	06b2                	slli	a3,a3,0xc
    return KADDR(page2pa(page));
ffffffffc0202b9c:	3ef47763          	bgeu	s0,a5,ffffffffc0202f8a <pmm_init+0x922>
ffffffffc0202ba0:	0009b403          	ld	s0,0(s3)
ffffffffc0202ba4:	9436                	add	s0,s0,a3
ffffffffc0202ba6:	100027f3          	csrr	a5,sstatus
ffffffffc0202baa:	8b89                	andi	a5,a5,2
ffffffffc0202bac:	1e079563          	bnez	a5,ffffffffc0202d96 <pmm_init+0x72e>
        pmm_manager->free_pages(base, n);
ffffffffc0202bb0:	000bb783          	ld	a5,0(s7)
ffffffffc0202bb4:	4585                	li	a1,1
ffffffffc0202bb6:	8552                	mv	a0,s4
ffffffffc0202bb8:	739c                	ld	a5,32(a5)
ffffffffc0202bba:	9782                	jalr	a5
    return pa2page(PDE_ADDR(pde));
ffffffffc0202bbc:	601c                	ld	a5,0(s0)
    if (PPN(pa) >= npage)
ffffffffc0202bbe:	6098                	ld	a4,0(s1)
    return pa2page(PDE_ADDR(pde));
ffffffffc0202bc0:	078a                	slli	a5,a5,0x2
ffffffffc0202bc2:	83b1                	srli	a5,a5,0xc
    if (PPN(pa) >= npage)
ffffffffc0202bc4:	24e7f163          	bgeu	a5,a4,ffffffffc0202e06 <pmm_init+0x79e>
    return &pages[PPN(pa) - nbase];
ffffffffc0202bc8:	000b3503          	ld	a0,0(s6)
ffffffffc0202bcc:	fff80737          	lui	a4,0xfff80
ffffffffc0202bd0:	97ba                	add	a5,a5,a4
ffffffffc0202bd2:	079a                	slli	a5,a5,0x6
ffffffffc0202bd4:	953e                	add	a0,a0,a5
ffffffffc0202bd6:	100027f3          	csrr	a5,sstatus
ffffffffc0202bda:	8b89                	andi	a5,a5,2
ffffffffc0202bdc:	1a079163          	bnez	a5,ffffffffc0202d7e <pmm_init+0x716>
ffffffffc0202be0:	000bb783          	ld	a5,0(s7)
ffffffffc0202be4:	4585                	li	a1,1
ffffffffc0202be6:	739c                	ld	a5,32(a5)
ffffffffc0202be8:	9782                	jalr	a5
    return pa2page(PDE_ADDR(pde));
ffffffffc0202bea:	000ab783          	ld	a5,0(s5)
    if (PPN(pa) >= npage)
ffffffffc0202bee:	6098                	ld	a4,0(s1)
    return pa2page(PDE_ADDR(pde));
ffffffffc0202bf0:	078a                	slli	a5,a5,0x2
ffffffffc0202bf2:	83b1                	srli	a5,a5,0xc
    if (PPN(pa) >= npage)
ffffffffc0202bf4:	20e7f963          	bgeu	a5,a4,ffffffffc0202e06 <pmm_init+0x79e>
    return &pages[PPN(pa) - nbase];
ffffffffc0202bf8:	000b3503          	ld	a0,0(s6)
ffffffffc0202bfc:	fff80737          	lui	a4,0xfff80
ffffffffc0202c00:	97ba                	add	a5,a5,a4
ffffffffc0202c02:	079a                	slli	a5,a5,0x6
ffffffffc0202c04:	953e                	add	a0,a0,a5
ffffffffc0202c06:	100027f3          	csrr	a5,sstatus
ffffffffc0202c0a:	8b89                	andi	a5,a5,2
ffffffffc0202c0c:	14079d63          	bnez	a5,ffffffffc0202d66 <pmm_init+0x6fe>
ffffffffc0202c10:	000bb783          	ld	a5,0(s7)
ffffffffc0202c14:	4585                	li	a1,1
ffffffffc0202c16:	739c                	ld	a5,32(a5)
ffffffffc0202c18:	9782                	jalr	a5
    free_page(p);
    free_page(pde2page(pd0[0]));
    free_page(pde2page(pd1[0]));
    boot_pgdir_va[0] = 0;
ffffffffc0202c1a:	00093783          	ld	a5,0(s2)
ffffffffc0202c1e:	0007b023          	sd	zero,0(a5)
    asm volatile("sfence.vma");
ffffffffc0202c22:	12000073          	sfence.vma
ffffffffc0202c26:	100027f3          	csrr	a5,sstatus
ffffffffc0202c2a:	8b89                	andi	a5,a5,2
ffffffffc0202c2c:	12079363          	bnez	a5,ffffffffc0202d52 <pmm_init+0x6ea>
        ret = pmm_manager->nr_free_pages();
ffffffffc0202c30:	000bb783          	ld	a5,0(s7)
ffffffffc0202c34:	779c                	ld	a5,40(a5)
ffffffffc0202c36:	9782                	jalr	a5
ffffffffc0202c38:	842a                	mv	s0,a0
    flush_tlb();

    assert(nr_free_store == nr_free_pages());
ffffffffc0202c3a:	2e8c1863          	bne	s8,s0,ffffffffc0202f2a <pmm_init+0x8c2>

    cprintf("check_boot_pgdir() succeeded!\n");
ffffffffc0202c3e:	00004517          	auipc	a0,0x4
ffffffffc0202c42:	6d250513          	addi	a0,a0,1746 # ffffffffc0207310 <default_pmm_manager+0x898>
ffffffffc0202c46:	d52fd0ef          	jal	ra,ffffffffc0200198 <cprintf>
}
ffffffffc0202c4a:	7406                	ld	s0,96(sp)
ffffffffc0202c4c:	70a6                	ld	ra,104(sp)
ffffffffc0202c4e:	64e6                	ld	s1,88(sp)
ffffffffc0202c50:	6946                	ld	s2,80(sp)
ffffffffc0202c52:	69a6                	ld	s3,72(sp)
ffffffffc0202c54:	6a06                	ld	s4,64(sp)
ffffffffc0202c56:	7ae2                	ld	s5,56(sp)
ffffffffc0202c58:	7b42                	ld	s6,48(sp)
ffffffffc0202c5a:	7ba2                	ld	s7,40(sp)
ffffffffc0202c5c:	7c02                	ld	s8,32(sp)
ffffffffc0202c5e:	6ce2                	ld	s9,24(sp)
ffffffffc0202c60:	6165                	addi	sp,sp,112
    kmalloc_init();
ffffffffc0202c62:	e8bfe06f          	j	ffffffffc0201aec <kmalloc_init>
    pmm_manager->init_memmap(base, n);
ffffffffc0202c66:	000bb703          	ld	a4,0(s7)
        size_t free_base = PPN(freemem) - nbase;
ffffffffc0202c6a:	00c45593          	srli	a1,s0,0xc
        init_memmap(pages + free_base, npage - nbase - free_base);
ffffffffc0202c6e:	000b3503          	ld	a0,0(s6)
        size_t free_base = PPN(freemem) - nbase;
ffffffffc0202c72:	96ae                	add	a3,a3,a1
    pmm_manager->init_memmap(base, n);
ffffffffc0202c74:	6b18                	ld	a4,16(a4)
        init_memmap(pages + free_base, npage - nbase - free_base);
ffffffffc0202c76:	069a                	slli	a3,a3,0x6
    pmm_manager->init_memmap(base, n);
ffffffffc0202c78:	40b785b3          	sub	a1,a5,a1
ffffffffc0202c7c:	9536                	add	a0,a0,a3
ffffffffc0202c7e:	9702                	jalr	a4
}
ffffffffc0202c80:	bcfd                	j	ffffffffc020277e <pmm_init+0x116>
        cprintf("page_init: memory end 0x%lx exceeds PHYSICAL_MEMORY_END, clamping\n",
ffffffffc0202c82:	85ca                	mv	a1,s2
ffffffffc0202c84:	00004517          	auipc	a0,0x4
ffffffffc0202c88:	04450513          	addi	a0,a0,68 # ffffffffc0206cc8 <default_pmm_manager+0x250>
ffffffffc0202c8c:	d0cfd0ef          	jal	ra,ffffffffc0200198 <cprintf>
        mem_end = KERNTOP - va_pa_offset;
ffffffffc0202c90:	0009b683          	ld	a3,0(s3)
ffffffffc0202c94:	c8000937          	lui	s2,0xc8000
    if (mem_end <= (KERNBASE - va_pa_offset)) {
ffffffffc0202c98:	c02007b7          	lui	a5,0xc0200
        mem_end = KERNTOP - va_pa_offset;
ffffffffc0202c9c:	40d90933          	sub	s2,s2,a3
    if (mem_end <= (KERNBASE - va_pa_offset)) {
ffffffffc0202ca0:	8f95                	sub	a5,a5,a3
ffffffffc0202ca2:	b4b9                	j	ffffffffc02026f0 <pmm_init+0x88>
        intr_disable();
ffffffffc0202ca4:	ccdfd0ef          	jal	ra,ffffffffc0200970 <intr_disable>
        page = pmm_manager->alloc_pages(n);
ffffffffc0202ca8:	000bb783          	ld	a5,0(s7)
ffffffffc0202cac:	4505                	li	a0,1
ffffffffc0202cae:	6f9c                	ld	a5,24(a5)
ffffffffc0202cb0:	9782                	jalr	a5
ffffffffc0202cb2:	8c2a                	mv	s8,a0
        intr_enable();
ffffffffc0202cb4:	cb7fd0ef          	jal	ra,ffffffffc020096a <intr_enable>
ffffffffc0202cb8:	b10d                	j	ffffffffc02028da <pmm_init+0x272>
        intr_disable();
ffffffffc0202cba:	cb7fd0ef          	jal	ra,ffffffffc0200970 <intr_disable>
ffffffffc0202cbe:	000bb783          	ld	a5,0(s7)
ffffffffc0202cc2:	4505                	li	a0,1
ffffffffc0202cc4:	6f9c                	ld	a5,24(a5)
ffffffffc0202cc6:	9782                	jalr	a5
ffffffffc0202cc8:	8a2a                	mv	s4,a0
        intr_enable();
ffffffffc0202cca:	ca1fd0ef          	jal	ra,ffffffffc020096a <intr_enable>
ffffffffc0202cce:	b6a5                	j	ffffffffc0202836 <pmm_init+0x1ce>
        intr_disable();
ffffffffc0202cd0:	ca1fd0ef          	jal	ra,ffffffffc0200970 <intr_disable>
        ret = pmm_manager->nr_free_pages();
ffffffffc0202cd4:	000bb783          	ld	a5,0(s7)
ffffffffc0202cd8:	779c                	ld	a5,40(a5)
ffffffffc0202cda:	9782                	jalr	a5
ffffffffc0202cdc:	842a                	mv	s0,a0
        intr_enable();
ffffffffc0202cde:	c8dfd0ef          	jal	ra,ffffffffc020096a <intr_enable>
ffffffffc0202ce2:	be19                	j	ffffffffc02027f8 <pmm_init+0x190>
        intr_disable();
ffffffffc0202ce4:	c8dfd0ef          	jal	ra,ffffffffc0200970 <intr_disable>
ffffffffc0202ce8:	000bb783          	ld	a5,0(s7)
ffffffffc0202cec:	779c                	ld	a5,40(a5)
ffffffffc0202cee:	9782                	jalr	a5
ffffffffc0202cf0:	8c2a                	mv	s8,a0
        intr_enable();
ffffffffc0202cf2:	c79fd0ef          	jal	ra,ffffffffc020096a <intr_enable>
ffffffffc0202cf6:	bb59                	j	ffffffffc0202a8c <pmm_init+0x424>
        intr_disable();
ffffffffc0202cf8:	c79fd0ef          	jal	ra,ffffffffc0200970 <intr_disable>
ffffffffc0202cfc:	000bb783          	ld	a5,0(s7)
ffffffffc0202d00:	779c                	ld	a5,40(a5)
ffffffffc0202d02:	9782                	jalr	a5
ffffffffc0202d04:	8a2a                	mv	s4,a0
        intr_enable();
ffffffffc0202d06:	c65fd0ef          	jal	ra,ffffffffc020096a <intr_enable>
ffffffffc0202d0a:	bbb9                	j	ffffffffc0202a68 <pmm_init+0x400>
ffffffffc0202d0c:	e42a                	sd	a0,8(sp)
        intr_disable();
ffffffffc0202d0e:	c63fd0ef          	jal	ra,ffffffffc0200970 <intr_disable>
        pmm_manager->free_pages(base, n);
ffffffffc0202d12:	000bb783          	ld	a5,0(s7)
ffffffffc0202d16:	6522                	ld	a0,8(sp)
ffffffffc0202d18:	4585                	li	a1,1
ffffffffc0202d1a:	739c                	ld	a5,32(a5)
ffffffffc0202d1c:	9782                	jalr	a5
        intr_enable();
ffffffffc0202d1e:	c4dfd0ef          	jal	ra,ffffffffc020096a <intr_enable>
ffffffffc0202d22:	b31d                	j	ffffffffc0202a48 <pmm_init+0x3e0>
ffffffffc0202d24:	e42a                	sd	a0,8(sp)
        intr_disable();
ffffffffc0202d26:	c4bfd0ef          	jal	ra,ffffffffc0200970 <intr_disable>
ffffffffc0202d2a:	000bb783          	ld	a5,0(s7)
ffffffffc0202d2e:	6522                	ld	a0,8(sp)
ffffffffc0202d30:	4585                	li	a1,1
ffffffffc0202d32:	739c                	ld	a5,32(a5)
ffffffffc0202d34:	9782                	jalr	a5
        intr_enable();
ffffffffc0202d36:	c35fd0ef          	jal	ra,ffffffffc020096a <intr_enable>
ffffffffc0202d3a:	b9f9                	j	ffffffffc0202a18 <pmm_init+0x3b0>
        intr_disable();
ffffffffc0202d3c:	c35fd0ef          	jal	ra,ffffffffc0200970 <intr_disable>
        page = pmm_manager->alloc_pages(n);
ffffffffc0202d40:	000bb783          	ld	a5,0(s7)
ffffffffc0202d44:	4505                	li	a0,1
ffffffffc0202d46:	6f9c                	ld	a5,24(a5)
ffffffffc0202d48:	9782                	jalr	a5
ffffffffc0202d4a:	8a2a                	mv	s4,a0
        intr_enable();
ffffffffc0202d4c:	c1ffd0ef          	jal	ra,ffffffffc020096a <intr_enable>
ffffffffc0202d50:	b34d                	j	ffffffffc0202af2 <pmm_init+0x48a>
        intr_disable();
ffffffffc0202d52:	c1ffd0ef          	jal	ra,ffffffffc0200970 <intr_disable>
        ret = pmm_manager->nr_free_pages();
ffffffffc0202d56:	000bb783          	ld	a5,0(s7)
ffffffffc0202d5a:	779c                	ld	a5,40(a5)
ffffffffc0202d5c:	9782                	jalr	a5
ffffffffc0202d5e:	842a                	mv	s0,a0
        intr_enable();
ffffffffc0202d60:	c0bfd0ef          	jal	ra,ffffffffc020096a <intr_enable>
ffffffffc0202d64:	bdd9                	j	ffffffffc0202c3a <pmm_init+0x5d2>
ffffffffc0202d66:	e42a                	sd	a0,8(sp)
        intr_disable();
ffffffffc0202d68:	c09fd0ef          	jal	ra,ffffffffc0200970 <intr_disable>
        pmm_manager->free_pages(base, n);
ffffffffc0202d6c:	000bb783          	ld	a5,0(s7)
ffffffffc0202d70:	6522                	ld	a0,8(sp)
ffffffffc0202d72:	4585                	li	a1,1
ffffffffc0202d74:	739c                	ld	a5,32(a5)
ffffffffc0202d76:	9782                	jalr	a5
        intr_enable();
ffffffffc0202d78:	bf3fd0ef          	jal	ra,ffffffffc020096a <intr_enable>
ffffffffc0202d7c:	bd79                	j	ffffffffc0202c1a <pmm_init+0x5b2>
ffffffffc0202d7e:	e42a                	sd	a0,8(sp)
        intr_disable();
ffffffffc0202d80:	bf1fd0ef          	jal	ra,ffffffffc0200970 <intr_disable>
ffffffffc0202d84:	000bb783          	ld	a5,0(s7)
ffffffffc0202d88:	6522                	ld	a0,8(sp)
ffffffffc0202d8a:	4585                	li	a1,1
ffffffffc0202d8c:	739c                	ld	a5,32(a5)
ffffffffc0202d8e:	9782                	jalr	a5
        intr_enable();
ffffffffc0202d90:	bdbfd0ef          	jal	ra,ffffffffc020096a <intr_enable>
ffffffffc0202d94:	bd99                	j	ffffffffc0202bea <pmm_init+0x582>
        intr_disable();
ffffffffc0202d96:	bdbfd0ef          	jal	ra,ffffffffc0200970 <intr_disable>
ffffffffc0202d9a:	000bb783          	ld	a5,0(s7)
ffffffffc0202d9e:	4585                	li	a1,1
ffffffffc0202da0:	8552                	mv	a0,s4
ffffffffc0202da2:	739c                	ld	a5,32(a5)
ffffffffc0202da4:	9782                	jalr	a5
        intr_enable();
ffffffffc0202da6:	bc5fd0ef          	jal	ra,ffffffffc020096a <intr_enable>
ffffffffc0202daa:	bd09                	j	ffffffffc0202bbc <pmm_init+0x554>
        assert((ptep = get_pte(boot_pgdir_va, (uintptr_t)KADDR(i), 0)) != NULL);
ffffffffc0202dac:	86a2                	mv	a3,s0
ffffffffc0202dae:	00004617          	auipc	a2,0x4
ffffffffc0202db2:	d0260613          	addi	a2,a2,-766 # ffffffffc0206ab0 <default_pmm_manager+0x38>
ffffffffc0202db6:	27b00593          	li	a1,635
ffffffffc0202dba:	00004517          	auipc	a0,0x4
ffffffffc0202dbe:	e0e50513          	addi	a0,a0,-498 # ffffffffc0206bc8 <default_pmm_manager+0x150>
ffffffffc0202dc2:	e92fd0ef          	jal	ra,ffffffffc0200454 <__panic>
        assert(PTE_ADDR(*ptep) == i);
ffffffffc0202dc6:	00004697          	auipc	a3,0x4
ffffffffc0202dca:	3ea68693          	addi	a3,a3,1002 # ffffffffc02071b0 <default_pmm_manager+0x738>
ffffffffc0202dce:	00004617          	auipc	a2,0x4
ffffffffc0202dd2:	8fa60613          	addi	a2,a2,-1798 # ffffffffc02066c8 <commands+0x5f0>
ffffffffc0202dd6:	27c00593          	li	a1,636
ffffffffc0202dda:	00004517          	auipc	a0,0x4
ffffffffc0202dde:	dee50513          	addi	a0,a0,-530 # ffffffffc0206bc8 <default_pmm_manager+0x150>
ffffffffc0202de2:	e72fd0ef          	jal	ra,ffffffffc0200454 <__panic>
        assert((ptep = get_pte(boot_pgdir_va, (uintptr_t)KADDR(i), 0)) != NULL);
ffffffffc0202de6:	00004697          	auipc	a3,0x4
ffffffffc0202dea:	38a68693          	addi	a3,a3,906 # ffffffffc0207170 <default_pmm_manager+0x6f8>
ffffffffc0202dee:	00004617          	auipc	a2,0x4
ffffffffc0202df2:	8da60613          	addi	a2,a2,-1830 # ffffffffc02066c8 <commands+0x5f0>
ffffffffc0202df6:	27b00593          	li	a1,635
ffffffffc0202dfa:	00004517          	auipc	a0,0x4
ffffffffc0202dfe:	dce50513          	addi	a0,a0,-562 # ffffffffc0206bc8 <default_pmm_manager+0x150>
ffffffffc0202e02:	e52fd0ef          	jal	ra,ffffffffc0200454 <__panic>
ffffffffc0202e06:	f9dfe0ef          	jal	ra,ffffffffc0201da2 <pa2page.part.0>
ffffffffc0202e0a:	fb5fe0ef          	jal	ra,ffffffffc0201dbe <pte2page.part.0>
    assert(page_ref(p) == 2);
ffffffffc0202e0e:	00004697          	auipc	a3,0x4
ffffffffc0202e12:	47268693          	addi	a3,a3,1138 # ffffffffc0207280 <default_pmm_manager+0x808>
ffffffffc0202e16:	00004617          	auipc	a2,0x4
ffffffffc0202e1a:	8b260613          	addi	a2,a2,-1870 # ffffffffc02066c8 <commands+0x5f0>
ffffffffc0202e1e:	28600593          	li	a1,646
ffffffffc0202e22:	00004517          	auipc	a0,0x4
ffffffffc0202e26:	da650513          	addi	a0,a0,-602 # ffffffffc0206bc8 <default_pmm_manager+0x150>
ffffffffc0202e2a:	e2afd0ef          	jal	ra,ffffffffc0200454 <__panic>
    assert(page_insert(boot_pgdir_va, p, 0x100 + PGSIZE, PTE_W | PTE_R) == 0);
ffffffffc0202e2e:	00004697          	auipc	a3,0x4
ffffffffc0202e32:	40a68693          	addi	a3,a3,1034 # ffffffffc0207238 <default_pmm_manager+0x7c0>
ffffffffc0202e36:	00004617          	auipc	a2,0x4
ffffffffc0202e3a:	89260613          	addi	a2,a2,-1902 # ffffffffc02066c8 <commands+0x5f0>
ffffffffc0202e3e:	28500593          	li	a1,645
ffffffffc0202e42:	00004517          	auipc	a0,0x4
ffffffffc0202e46:	d8650513          	addi	a0,a0,-634 # ffffffffc0206bc8 <default_pmm_manager+0x150>
ffffffffc0202e4a:	e0afd0ef          	jal	ra,ffffffffc0200454 <__panic>
    assert(page_ref(p) == 1);
ffffffffc0202e4e:	00004697          	auipc	a3,0x4
ffffffffc0202e52:	3d268693          	addi	a3,a3,978 # ffffffffc0207220 <default_pmm_manager+0x7a8>
ffffffffc0202e56:	00004617          	auipc	a2,0x4
ffffffffc0202e5a:	87260613          	addi	a2,a2,-1934 # ffffffffc02066c8 <commands+0x5f0>
ffffffffc0202e5e:	28400593          	li	a1,644
ffffffffc0202e62:	00004517          	auipc	a0,0x4
ffffffffc0202e66:	d6650513          	addi	a0,a0,-666 # ffffffffc0206bc8 <default_pmm_manager+0x150>
ffffffffc0202e6a:	deafd0ef          	jal	ra,ffffffffc0200454 <__panic>
    assert(page_insert(boot_pgdir_va, p, 0x100, PTE_W | PTE_R) == 0);
ffffffffc0202e6e:	00004697          	auipc	a3,0x4
ffffffffc0202e72:	37268693          	addi	a3,a3,882 # ffffffffc02071e0 <default_pmm_manager+0x768>
ffffffffc0202e76:	00004617          	auipc	a2,0x4
ffffffffc0202e7a:	85260613          	addi	a2,a2,-1966 # ffffffffc02066c8 <commands+0x5f0>
ffffffffc0202e7e:	28300593          	li	a1,643
ffffffffc0202e82:	00004517          	auipc	a0,0x4
ffffffffc0202e86:	d4650513          	addi	a0,a0,-698 # ffffffffc0206bc8 <default_pmm_manager+0x150>
ffffffffc0202e8a:	dcafd0ef          	jal	ra,ffffffffc0200454 <__panic>
    assert(boot_pgdir_va[0] == 0);
ffffffffc0202e8e:	00004697          	auipc	a3,0x4
ffffffffc0202e92:	33a68693          	addi	a3,a3,826 # ffffffffc02071c8 <default_pmm_manager+0x750>
ffffffffc0202e96:	00004617          	auipc	a2,0x4
ffffffffc0202e9a:	83260613          	addi	a2,a2,-1998 # ffffffffc02066c8 <commands+0x5f0>
ffffffffc0202e9e:	27f00593          	li	a1,639
ffffffffc0202ea2:	00004517          	auipc	a0,0x4
ffffffffc0202ea6:	d2650513          	addi	a0,a0,-730 # ffffffffc0206bc8 <default_pmm_manager+0x150>
ffffffffc0202eaa:	daafd0ef          	jal	ra,ffffffffc0200454 <__panic>
    assert(nr_free_store == nr_free_pages());
ffffffffc0202eae:	00004697          	auipc	a3,0x4
ffffffffc0202eb2:	27a68693          	addi	a3,a3,634 # ffffffffc0207128 <default_pmm_manager+0x6b0>
ffffffffc0202eb6:	00004617          	auipc	a2,0x4
ffffffffc0202eba:	81260613          	addi	a2,a2,-2030 # ffffffffc02066c8 <commands+0x5f0>
ffffffffc0202ebe:	26c00593          	li	a1,620
ffffffffc0202ec2:	00004517          	auipc	a0,0x4
ffffffffc0202ec6:	d0650513          	addi	a0,a0,-762 # ffffffffc0206bc8 <default_pmm_manager+0x150>
ffffffffc0202eca:	d8afd0ef          	jal	ra,ffffffffc0200454 <__panic>
    assert((ptep = get_pte(boot_pgdir_va, 0x0, 0)) != NULL);
ffffffffc0202ece:	00004697          	auipc	a3,0x4
ffffffffc0202ed2:	03a68693          	addi	a3,a3,58 # ffffffffc0206f08 <default_pmm_manager+0x490>
ffffffffc0202ed6:	00003617          	auipc	a2,0x3
ffffffffc0202eda:	7f260613          	addi	a2,a2,2034 # ffffffffc02066c8 <commands+0x5f0>
ffffffffc0202ede:	24500593          	li	a1,581
ffffffffc0202ee2:	00004517          	auipc	a0,0x4
ffffffffc0202ee6:	ce650513          	addi	a0,a0,-794 # ffffffffc0206bc8 <default_pmm_manager+0x150>
ffffffffc0202eea:	d6afd0ef          	jal	ra,ffffffffc0200454 <__panic>
    assert(page_insert(boot_pgdir_va, p1, 0x0, 0) == 0);
ffffffffc0202eee:	00004697          	auipc	a3,0x4
ffffffffc0202ef2:	fea68693          	addi	a3,a3,-22 # ffffffffc0206ed8 <default_pmm_manager+0x460>
ffffffffc0202ef6:	00003617          	auipc	a2,0x3
ffffffffc0202efa:	7d260613          	addi	a2,a2,2002 # ffffffffc02066c8 <commands+0x5f0>
ffffffffc0202efe:	24200593          	li	a1,578
ffffffffc0202f02:	00004517          	auipc	a0,0x4
ffffffffc0202f06:	cc650513          	addi	a0,a0,-826 # ffffffffc0206bc8 <default_pmm_manager+0x150>
ffffffffc0202f0a:	d4afd0ef          	jal	ra,ffffffffc0200454 <__panic>
        panic("page_init: incompatible memory layout (base=0x%lx, size=0x%lx)",
ffffffffc0202f0e:	8752                	mv	a4,s4
ffffffffc0202f10:	86ca                	mv	a3,s2
ffffffffc0202f12:	00004617          	auipc	a2,0x4
ffffffffc0202f16:	d4e60613          	addi	a2,a2,-690 # ffffffffc0206c60 <default_pmm_manager+0x1e8>
ffffffffc0202f1a:	06800593          	li	a1,104
ffffffffc0202f1e:	00004517          	auipc	a0,0x4
ffffffffc0202f22:	caa50513          	addi	a0,a0,-854 # ffffffffc0206bc8 <default_pmm_manager+0x150>
ffffffffc0202f26:	d2efd0ef          	jal	ra,ffffffffc0200454 <__panic>
    assert(nr_free_store == nr_free_pages());
ffffffffc0202f2a:	00004697          	auipc	a3,0x4
ffffffffc0202f2e:	1fe68693          	addi	a3,a3,510 # ffffffffc0207128 <default_pmm_manager+0x6b0>
ffffffffc0202f32:	00003617          	auipc	a2,0x3
ffffffffc0202f36:	79660613          	addi	a2,a2,1942 # ffffffffc02066c8 <commands+0x5f0>
ffffffffc0202f3a:	29600593          	li	a1,662
ffffffffc0202f3e:	00004517          	auipc	a0,0x4
ffffffffc0202f42:	c8a50513          	addi	a0,a0,-886 # ffffffffc0206bc8 <default_pmm_manager+0x150>
ffffffffc0202f46:	d0efd0ef          	jal	ra,ffffffffc0200454 <__panic>
    assert(strlen((const char *)0x100) == 0);
ffffffffc0202f4a:	00004697          	auipc	a3,0x4
ffffffffc0202f4e:	39e68693          	addi	a3,a3,926 # ffffffffc02072e8 <default_pmm_manager+0x870>
ffffffffc0202f52:	00003617          	auipc	a2,0x3
ffffffffc0202f56:	77660613          	addi	a2,a2,1910 # ffffffffc02066c8 <commands+0x5f0>
ffffffffc0202f5a:	28d00593          	li	a1,653
ffffffffc0202f5e:	00004517          	auipc	a0,0x4
ffffffffc0202f62:	c6a50513          	addi	a0,a0,-918 # ffffffffc0206bc8 <default_pmm_manager+0x150>
ffffffffc0202f66:	ceefd0ef          	jal	ra,ffffffffc0200454 <__panic>
    assert(strcmp((void *)0x100, (void *)(0x100 + PGSIZE)) == 0);
ffffffffc0202f6a:	00004697          	auipc	a3,0x4
ffffffffc0202f6e:	34668693          	addi	a3,a3,838 # ffffffffc02072b0 <default_pmm_manager+0x838>
ffffffffc0202f72:	00003617          	auipc	a2,0x3
ffffffffc0202f76:	75660613          	addi	a2,a2,1878 # ffffffffc02066c8 <commands+0x5f0>
ffffffffc0202f7a:	28a00593          	li	a1,650
ffffffffc0202f7e:	00004517          	auipc	a0,0x4
ffffffffc0202f82:	c4a50513          	addi	a0,a0,-950 # ffffffffc0206bc8 <default_pmm_manager+0x150>
ffffffffc0202f86:	ccefd0ef          	jal	ra,ffffffffc0200454 <__panic>
    return KADDR(page2pa(page));
ffffffffc0202f8a:	00004617          	auipc	a2,0x4
ffffffffc0202f8e:	b2660613          	addi	a2,a2,-1242 # ffffffffc0206ab0 <default_pmm_manager+0x38>
ffffffffc0202f92:	07100593          	li	a1,113
ffffffffc0202f96:	00004517          	auipc	a0,0x4
ffffffffc0202f9a:	b4250513          	addi	a0,a0,-1214 # ffffffffc0206ad8 <default_pmm_manager+0x60>
ffffffffc0202f9e:	cb6fd0ef          	jal	ra,ffffffffc0200454 <__panic>
    assert(page_ref(pde2page(boot_pgdir_va[0])) == 1);
ffffffffc0202fa2:	00004697          	auipc	a3,0x4
ffffffffc0202fa6:	15668693          	addi	a3,a3,342 # ffffffffc02070f8 <default_pmm_manager+0x680>
ffffffffc0202faa:	00003617          	auipc	a2,0x3
ffffffffc0202fae:	71e60613          	addi	a2,a2,1822 # ffffffffc02066c8 <commands+0x5f0>
ffffffffc0202fb2:	26400593          	li	a1,612
ffffffffc0202fb6:	00004517          	auipc	a0,0x4
ffffffffc0202fba:	c1250513          	addi	a0,a0,-1006 # ffffffffc0206bc8 <default_pmm_manager+0x150>
ffffffffc0202fbe:	c96fd0ef          	jal	ra,ffffffffc0200454 <__panic>
    assert(page_ref(p1) == 1);
ffffffffc0202fc2:	00004697          	auipc	a3,0x4
ffffffffc0202fc6:	f8e68693          	addi	a3,a3,-114 # ffffffffc0206f50 <default_pmm_manager+0x4d8>
ffffffffc0202fca:	00003617          	auipc	a2,0x3
ffffffffc0202fce:	6fe60613          	addi	a2,a2,1790 # ffffffffc02066c8 <commands+0x5f0>
ffffffffc0202fd2:	24700593          	li	a1,583
ffffffffc0202fd6:	00004517          	auipc	a0,0x4
ffffffffc0202fda:	bf250513          	addi	a0,a0,-1038 # ffffffffc0206bc8 <default_pmm_manager+0x150>
ffffffffc0202fde:	c76fd0ef          	jal	ra,ffffffffc0200454 <__panic>
    assert(pte2page(*ptep) == p1);
ffffffffc0202fe2:	00004697          	auipc	a3,0x4
ffffffffc0202fe6:	f5668693          	addi	a3,a3,-170 # ffffffffc0206f38 <default_pmm_manager+0x4c0>
ffffffffc0202fea:	00003617          	auipc	a2,0x3
ffffffffc0202fee:	6de60613          	addi	a2,a2,1758 # ffffffffc02066c8 <commands+0x5f0>
ffffffffc0202ff2:	24600593          	li	a1,582
ffffffffc0202ff6:	00004517          	auipc	a0,0x4
ffffffffc0202ffa:	bd250513          	addi	a0,a0,-1070 # ffffffffc0206bc8 <default_pmm_manager+0x150>
ffffffffc0202ffe:	c56fd0ef          	jal	ra,ffffffffc0200454 <__panic>
        panic("page_init: memory range overflow");
ffffffffc0203002:	00004617          	auipc	a2,0x4
ffffffffc0203006:	c9e60613          	addi	a2,a2,-866 # ffffffffc0206ca0 <default_pmm_manager+0x228>
ffffffffc020300a:	06d00593          	li	a1,109
ffffffffc020300e:	00004517          	auipc	a0,0x4
ffffffffc0203012:	bba50513          	addi	a0,a0,-1094 # ffffffffc0206bc8 <default_pmm_manager+0x150>
ffffffffc0203016:	c3efd0ef          	jal	ra,ffffffffc0200454 <__panic>
    assert(get_pte(boot_pgdir_va, PGSIZE, 0) == ptep);
ffffffffc020301a:	00004697          	auipc	a3,0x4
ffffffffc020301e:	f4e68693          	addi	a3,a3,-178 # ffffffffc0206f68 <default_pmm_manager+0x4f0>
ffffffffc0203022:	00003617          	auipc	a2,0x3
ffffffffc0203026:	6a660613          	addi	a2,a2,1702 # ffffffffc02066c8 <commands+0x5f0>
ffffffffc020302a:	24b00593          	li	a1,587
ffffffffc020302e:	00004517          	auipc	a0,0x4
ffffffffc0203032:	b9a50513          	addi	a0,a0,-1126 # ffffffffc0206bc8 <default_pmm_manager+0x150>
ffffffffc0203036:	c1efd0ef          	jal	ra,ffffffffc0200454 <__panic>
    ptep = (pte_t *)KADDR(PDE_ADDR(ptep[0])) + 1;
ffffffffc020303a:	86d6                	mv	a3,s5
ffffffffc020303c:	00004617          	auipc	a2,0x4
ffffffffc0203040:	a7460613          	addi	a2,a2,-1420 # ffffffffc0206ab0 <default_pmm_manager+0x38>
ffffffffc0203044:	24a00593          	li	a1,586
ffffffffc0203048:	00004517          	auipc	a0,0x4
ffffffffc020304c:	b8050513          	addi	a0,a0,-1152 # ffffffffc0206bc8 <default_pmm_manager+0x150>
ffffffffc0203050:	c04fd0ef          	jal	ra,ffffffffc0200454 <__panic>
    ptep = (pte_t *)KADDR(PDE_ADDR(boot_pgdir_va[0]));
ffffffffc0203054:	00004617          	auipc	a2,0x4
ffffffffc0203058:	a5c60613          	addi	a2,a2,-1444 # ffffffffc0206ab0 <default_pmm_manager+0x38>
ffffffffc020305c:	24900593          	li	a1,585
ffffffffc0203060:	00004517          	auipc	a0,0x4
ffffffffc0203064:	b6850513          	addi	a0,a0,-1176 # ffffffffc0206bc8 <default_pmm_manager+0x150>
ffffffffc0203068:	becfd0ef          	jal	ra,ffffffffc0200454 <__panic>
    assert(get_page(boot_pgdir_va, 0x0, NULL) == NULL);
ffffffffc020306c:	00004697          	auipc	a3,0x4
ffffffffc0203070:	e3c68693          	addi	a3,a3,-452 # ffffffffc0206ea8 <default_pmm_manager+0x430>
ffffffffc0203074:	00003617          	auipc	a2,0x3
ffffffffc0203078:	65460613          	addi	a2,a2,1620 # ffffffffc02066c8 <commands+0x5f0>
ffffffffc020307c:	23e00593          	li	a1,574
ffffffffc0203080:	00004517          	auipc	a0,0x4
ffffffffc0203084:	b4850513          	addi	a0,a0,-1208 # ffffffffc0206bc8 <default_pmm_manager+0x150>
ffffffffc0203088:	bccfd0ef          	jal	ra,ffffffffc0200454 <__panic>
    boot_pgdir_pa = PADDR(boot_pgdir_va);
ffffffffc020308c:	00004617          	auipc	a2,0x4
ffffffffc0203090:	acc60613          	addi	a2,a2,-1332 # ffffffffc0206b58 <default_pmm_manager+0xe0>
ffffffffc0203094:	0ec00593          	li	a1,236
ffffffffc0203098:	00004517          	auipc	a0,0x4
ffffffffc020309c:	b3050513          	addi	a0,a0,-1232 # ffffffffc0206bc8 <default_pmm_manager+0x150>
ffffffffc02030a0:	bb4fd0ef          	jal	ra,ffffffffc0200454 <__panic>
    assert(boot_pgdir_va != NULL && (uint32_t)PGOFF(boot_pgdir_va) == 0);
ffffffffc02030a4:	00004697          	auipc	a3,0x4
ffffffffc02030a8:	dc468693          	addi	a3,a3,-572 # ffffffffc0206e68 <default_pmm_manager+0x3f0>
ffffffffc02030ac:	00003617          	auipc	a2,0x3
ffffffffc02030b0:	61c60613          	addi	a2,a2,1564 # ffffffffc02066c8 <commands+0x5f0>
ffffffffc02030b4:	23d00593          	li	a1,573
ffffffffc02030b8:	00004517          	auipc	a0,0x4
ffffffffc02030bc:	b1050513          	addi	a0,a0,-1264 # ffffffffc0206bc8 <default_pmm_manager+0x150>
ffffffffc02030c0:	b94fd0ef          	jal	ra,ffffffffc0200454 <__panic>
    assert(npage <= KERNTOP / PGSIZE);
ffffffffc02030c4:	00004697          	auipc	a3,0x4
ffffffffc02030c8:	d8468693          	addi	a3,a3,-636 # ffffffffc0206e48 <default_pmm_manager+0x3d0>
ffffffffc02030cc:	00003617          	auipc	a2,0x3
ffffffffc02030d0:	5fc60613          	addi	a2,a2,1532 # ffffffffc02066c8 <commands+0x5f0>
ffffffffc02030d4:	23c00593          	li	a1,572
ffffffffc02030d8:	00004517          	auipc	a0,0x4
ffffffffc02030dc:	af050513          	addi	a0,a0,-1296 # ffffffffc0206bc8 <default_pmm_manager+0x150>
ffffffffc02030e0:	b74fd0ef          	jal	ra,ffffffffc0200454 <__panic>
        panic("page_init: not enough memory for page descriptors");
ffffffffc02030e4:	00004617          	auipc	a2,0x4
ffffffffc02030e8:	c9c60613          	addi	a2,a2,-868 # ffffffffc0206d80 <default_pmm_manager+0x308>
ffffffffc02030ec:	08d00593          	li	a1,141
ffffffffc02030f0:	00004517          	auipc	a0,0x4
ffffffffc02030f4:	ad850513          	addi	a0,a0,-1320 # ffffffffc0206bc8 <default_pmm_manager+0x150>
ffffffffc02030f8:	b5cfd0ef          	jal	ra,ffffffffc0200454 <__panic>
        PADDR((uintptr_t)pages + sizeof(struct Page) * (npage - nbase));
ffffffffc02030fc:	86ae                	mv	a3,a1
ffffffffc02030fe:	00004617          	auipc	a2,0x4
ffffffffc0203102:	a5a60613          	addi	a2,a2,-1446 # ffffffffc0206b58 <default_pmm_manager+0xe0>
ffffffffc0203106:	08b00593          	li	a1,139
ffffffffc020310a:	00004517          	auipc	a0,0x4
ffffffffc020310e:	abe50513          	addi	a0,a0,-1346 # ffffffffc0206bc8 <default_pmm_manager+0x150>
ffffffffc0203112:	b42fd0ef          	jal	ra,ffffffffc0200454 <__panic>
        panic("page_init: no manageable physical memory");
ffffffffc0203116:	00004617          	auipc	a2,0x4
ffffffffc020311a:	c3a60613          	addi	a2,a2,-966 # ffffffffc0206d50 <default_pmm_manager+0x2d8>
ffffffffc020311e:	08200593          	li	a1,130
ffffffffc0203122:	00004517          	auipc	a0,0x4
ffffffffc0203126:	aa650513          	addi	a0,a0,-1370 # ffffffffc0206bc8 <default_pmm_manager+0x150>
ffffffffc020312a:	b2afd0ef          	jal	ra,ffffffffc0200454 <__panic>
        panic("page_init: memory does not cover the kernel image (end=0x%lx)",
ffffffffc020312e:	86ca                	mv	a3,s2
ffffffffc0203130:	00004617          	auipc	a2,0x4
ffffffffc0203134:	be060613          	addi	a2,a2,-1056 # ffffffffc0206d10 <default_pmm_manager+0x298>
ffffffffc0203138:	07a00593          	li	a1,122
ffffffffc020313c:	00004517          	auipc	a0,0x4
ffffffffc0203140:	a8c50513          	addi	a0,a0,-1396 # ffffffffc0206bc8 <default_pmm_manager+0x150>
ffffffffc0203144:	b10fd0ef          	jal	ra,ffffffffc0200454 <__panic>
    assert(page_ref(p2) == 0);
ffffffffc0203148:	00004697          	auipc	a3,0x4
ffffffffc020314c:	f6868693          	addi	a3,a3,-152 # ffffffffc02070b0 <default_pmm_manager+0x638>
ffffffffc0203150:	00003617          	auipc	a2,0x3
ffffffffc0203154:	57860613          	addi	a2,a2,1400 # ffffffffc02066c8 <commands+0x5f0>
ffffffffc0203158:	26200593          	li	a1,610
ffffffffc020315c:	00004517          	auipc	a0,0x4
ffffffffc0203160:	a6c50513          	addi	a0,a0,-1428 # ffffffffc0206bc8 <default_pmm_manager+0x150>
ffffffffc0203164:	af0fd0ef          	jal	ra,ffffffffc0200454 <__panic>
    assert(page_ref(p1) == 0);
ffffffffc0203168:	00004697          	auipc	a3,0x4
ffffffffc020316c:	f7868693          	addi	a3,a3,-136 # ffffffffc02070e0 <default_pmm_manager+0x668>
ffffffffc0203170:	00003617          	auipc	a2,0x3
ffffffffc0203174:	55860613          	addi	a2,a2,1368 # ffffffffc02066c8 <commands+0x5f0>
ffffffffc0203178:	26100593          	li	a1,609
ffffffffc020317c:	00004517          	auipc	a0,0x4
ffffffffc0203180:	a4c50513          	addi	a0,a0,-1460 # ffffffffc0206bc8 <default_pmm_manager+0x150>
ffffffffc0203184:	ad0fd0ef          	jal	ra,ffffffffc0200454 <__panic>
    assert(page_ref(p2) == 0);
ffffffffc0203188:	00004697          	auipc	a3,0x4
ffffffffc020318c:	f2868693          	addi	a3,a3,-216 # ffffffffc02070b0 <default_pmm_manager+0x638>
ffffffffc0203190:	00003617          	auipc	a2,0x3
ffffffffc0203194:	53860613          	addi	a2,a2,1336 # ffffffffc02066c8 <commands+0x5f0>
ffffffffc0203198:	25e00593          	li	a1,606
ffffffffc020319c:	00004517          	auipc	a0,0x4
ffffffffc02031a0:	a2c50513          	addi	a0,a0,-1492 # ffffffffc0206bc8 <default_pmm_manager+0x150>
ffffffffc02031a4:	ab0fd0ef          	jal	ra,ffffffffc0200454 <__panic>
    assert(page_ref(p1) == 1);
ffffffffc02031a8:	00004697          	auipc	a3,0x4
ffffffffc02031ac:	da868693          	addi	a3,a3,-600 # ffffffffc0206f50 <default_pmm_manager+0x4d8>
ffffffffc02031b0:	00003617          	auipc	a2,0x3
ffffffffc02031b4:	51860613          	addi	a2,a2,1304 # ffffffffc02066c8 <commands+0x5f0>
ffffffffc02031b8:	25d00593          	li	a1,605
ffffffffc02031bc:	00004517          	auipc	a0,0x4
ffffffffc02031c0:	a0c50513          	addi	a0,a0,-1524 # ffffffffc0206bc8 <default_pmm_manager+0x150>
ffffffffc02031c4:	a90fd0ef          	jal	ra,ffffffffc0200454 <__panic>
    assert((*ptep & PTE_U) == 0);
ffffffffc02031c8:	00004697          	auipc	a3,0x4
ffffffffc02031cc:	f0068693          	addi	a3,a3,-256 # ffffffffc02070c8 <default_pmm_manager+0x650>
ffffffffc02031d0:	00003617          	auipc	a2,0x3
ffffffffc02031d4:	4f860613          	addi	a2,a2,1272 # ffffffffc02066c8 <commands+0x5f0>
ffffffffc02031d8:	25a00593          	li	a1,602
ffffffffc02031dc:	00004517          	auipc	a0,0x4
ffffffffc02031e0:	9ec50513          	addi	a0,a0,-1556 # ffffffffc0206bc8 <default_pmm_manager+0x150>
ffffffffc02031e4:	a70fd0ef          	jal	ra,ffffffffc0200454 <__panic>
    assert(pte2page(*ptep) == p1);
ffffffffc02031e8:	00004697          	auipc	a3,0x4
ffffffffc02031ec:	d5068693          	addi	a3,a3,-688 # ffffffffc0206f38 <default_pmm_manager+0x4c0>
ffffffffc02031f0:	00003617          	auipc	a2,0x3
ffffffffc02031f4:	4d860613          	addi	a2,a2,1240 # ffffffffc02066c8 <commands+0x5f0>
ffffffffc02031f8:	25900593          	li	a1,601
ffffffffc02031fc:	00004517          	auipc	a0,0x4
ffffffffc0203200:	9cc50513          	addi	a0,a0,-1588 # ffffffffc0206bc8 <default_pmm_manager+0x150>
ffffffffc0203204:	a50fd0ef          	jal	ra,ffffffffc0200454 <__panic>
    assert((ptep = get_pte(boot_pgdir_va, PGSIZE, 0)) != NULL);
ffffffffc0203208:	00004697          	auipc	a3,0x4
ffffffffc020320c:	dd068693          	addi	a3,a3,-560 # ffffffffc0206fd8 <default_pmm_manager+0x560>
ffffffffc0203210:	00003617          	auipc	a2,0x3
ffffffffc0203214:	4b860613          	addi	a2,a2,1208 # ffffffffc02066c8 <commands+0x5f0>
ffffffffc0203218:	25800593          	li	a1,600
ffffffffc020321c:	00004517          	auipc	a0,0x4
ffffffffc0203220:	9ac50513          	addi	a0,a0,-1620 # ffffffffc0206bc8 <default_pmm_manager+0x150>
ffffffffc0203224:	a30fd0ef          	jal	ra,ffffffffc0200454 <__panic>
    assert(page_ref(p2) == 0);
ffffffffc0203228:	00004697          	auipc	a3,0x4
ffffffffc020322c:	e8868693          	addi	a3,a3,-376 # ffffffffc02070b0 <default_pmm_manager+0x638>
ffffffffc0203230:	00003617          	auipc	a2,0x3
ffffffffc0203234:	49860613          	addi	a2,a2,1176 # ffffffffc02066c8 <commands+0x5f0>
ffffffffc0203238:	25700593          	li	a1,599
ffffffffc020323c:	00004517          	auipc	a0,0x4
ffffffffc0203240:	98c50513          	addi	a0,a0,-1652 # ffffffffc0206bc8 <default_pmm_manager+0x150>
ffffffffc0203244:	a10fd0ef          	jal	ra,ffffffffc0200454 <__panic>
    assert(page_ref(p1) == 2);
ffffffffc0203248:	00004697          	auipc	a3,0x4
ffffffffc020324c:	e5068693          	addi	a3,a3,-432 # ffffffffc0207098 <default_pmm_manager+0x620>
ffffffffc0203250:	00003617          	auipc	a2,0x3
ffffffffc0203254:	47860613          	addi	a2,a2,1144 # ffffffffc02066c8 <commands+0x5f0>
ffffffffc0203258:	25600593          	li	a1,598
ffffffffc020325c:	00004517          	auipc	a0,0x4
ffffffffc0203260:	96c50513          	addi	a0,a0,-1684 # ffffffffc0206bc8 <default_pmm_manager+0x150>
ffffffffc0203264:	9f0fd0ef          	jal	ra,ffffffffc0200454 <__panic>
    assert(page_insert(boot_pgdir_va, p1, PGSIZE, 0) == 0);
ffffffffc0203268:	00004697          	auipc	a3,0x4
ffffffffc020326c:	e0068693          	addi	a3,a3,-512 # ffffffffc0207068 <default_pmm_manager+0x5f0>
ffffffffc0203270:	00003617          	auipc	a2,0x3
ffffffffc0203274:	45860613          	addi	a2,a2,1112 # ffffffffc02066c8 <commands+0x5f0>
ffffffffc0203278:	25500593          	li	a1,597
ffffffffc020327c:	00004517          	auipc	a0,0x4
ffffffffc0203280:	94c50513          	addi	a0,a0,-1716 # ffffffffc0206bc8 <default_pmm_manager+0x150>
ffffffffc0203284:	9d0fd0ef          	jal	ra,ffffffffc0200454 <__panic>
    assert(page_ref(p2) == 1);
ffffffffc0203288:	00004697          	auipc	a3,0x4
ffffffffc020328c:	dc868693          	addi	a3,a3,-568 # ffffffffc0207050 <default_pmm_manager+0x5d8>
ffffffffc0203290:	00003617          	auipc	a2,0x3
ffffffffc0203294:	43860613          	addi	a2,a2,1080 # ffffffffc02066c8 <commands+0x5f0>
ffffffffc0203298:	25300593          	li	a1,595
ffffffffc020329c:	00004517          	auipc	a0,0x4
ffffffffc02032a0:	92c50513          	addi	a0,a0,-1748 # ffffffffc0206bc8 <default_pmm_manager+0x150>
ffffffffc02032a4:	9b0fd0ef          	jal	ra,ffffffffc0200454 <__panic>
    assert(boot_pgdir_va[0] & PTE_U);
ffffffffc02032a8:	00004697          	auipc	a3,0x4
ffffffffc02032ac:	d8868693          	addi	a3,a3,-632 # ffffffffc0207030 <default_pmm_manager+0x5b8>
ffffffffc02032b0:	00003617          	auipc	a2,0x3
ffffffffc02032b4:	41860613          	addi	a2,a2,1048 # ffffffffc02066c8 <commands+0x5f0>
ffffffffc02032b8:	25200593          	li	a1,594
ffffffffc02032bc:	00004517          	auipc	a0,0x4
ffffffffc02032c0:	90c50513          	addi	a0,a0,-1780 # ffffffffc0206bc8 <default_pmm_manager+0x150>
ffffffffc02032c4:	990fd0ef          	jal	ra,ffffffffc0200454 <__panic>
    assert(*ptep & PTE_W);
ffffffffc02032c8:	00004697          	auipc	a3,0x4
ffffffffc02032cc:	d5868693          	addi	a3,a3,-680 # ffffffffc0207020 <default_pmm_manager+0x5a8>
ffffffffc02032d0:	00003617          	auipc	a2,0x3
ffffffffc02032d4:	3f860613          	addi	a2,a2,1016 # ffffffffc02066c8 <commands+0x5f0>
ffffffffc02032d8:	25100593          	li	a1,593
ffffffffc02032dc:	00004517          	auipc	a0,0x4
ffffffffc02032e0:	8ec50513          	addi	a0,a0,-1812 # ffffffffc0206bc8 <default_pmm_manager+0x150>
ffffffffc02032e4:	970fd0ef          	jal	ra,ffffffffc0200454 <__panic>
    assert(*ptep & PTE_U);
ffffffffc02032e8:	00004697          	auipc	a3,0x4
ffffffffc02032ec:	d2868693          	addi	a3,a3,-728 # ffffffffc0207010 <default_pmm_manager+0x598>
ffffffffc02032f0:	00003617          	auipc	a2,0x3
ffffffffc02032f4:	3d860613          	addi	a2,a2,984 # ffffffffc02066c8 <commands+0x5f0>
ffffffffc02032f8:	25000593          	li	a1,592
ffffffffc02032fc:	00004517          	auipc	a0,0x4
ffffffffc0203300:	8cc50513          	addi	a0,a0,-1844 # ffffffffc0206bc8 <default_pmm_manager+0x150>
ffffffffc0203304:	950fd0ef          	jal	ra,ffffffffc0200454 <__panic>
    assert((ptep = get_pte(boot_pgdir_va, PGSIZE, 0)) != NULL);
ffffffffc0203308:	00004697          	auipc	a3,0x4
ffffffffc020330c:	cd068693          	addi	a3,a3,-816 # ffffffffc0206fd8 <default_pmm_manager+0x560>
ffffffffc0203310:	00003617          	auipc	a2,0x3
ffffffffc0203314:	3b860613          	addi	a2,a2,952 # ffffffffc02066c8 <commands+0x5f0>
ffffffffc0203318:	24f00593          	li	a1,591
ffffffffc020331c:	00004517          	auipc	a0,0x4
ffffffffc0203320:	8ac50513          	addi	a0,a0,-1876 # ffffffffc0206bc8 <default_pmm_manager+0x150>
ffffffffc0203324:	930fd0ef          	jal	ra,ffffffffc0200454 <__panic>
    assert(page_insert(boot_pgdir_va, p2, PGSIZE, PTE_U | PTE_W) == 0);
ffffffffc0203328:	00004697          	auipc	a3,0x4
ffffffffc020332c:	c7068693          	addi	a3,a3,-912 # ffffffffc0206f98 <default_pmm_manager+0x520>
ffffffffc0203330:	00003617          	auipc	a2,0x3
ffffffffc0203334:	39860613          	addi	a2,a2,920 # ffffffffc02066c8 <commands+0x5f0>
ffffffffc0203338:	24e00593          	li	a1,590
ffffffffc020333c:	00004517          	auipc	a0,0x4
ffffffffc0203340:	88c50513          	addi	a0,a0,-1908 # ffffffffc0206bc8 <default_pmm_manager+0x150>
ffffffffc0203344:	910fd0ef          	jal	ra,ffffffffc0200454 <__panic>

ffffffffc0203348 <copy_range>:
{
ffffffffc0203348:	7119                	addi	sp,sp,-128
ffffffffc020334a:	fc86                	sd	ra,120(sp)
ffffffffc020334c:	f8a2                	sd	s0,112(sp)
ffffffffc020334e:	f4a6                	sd	s1,104(sp)
ffffffffc0203350:	f0ca                	sd	s2,96(sp)
ffffffffc0203352:	ecce                	sd	s3,88(sp)
ffffffffc0203354:	e8d2                	sd	s4,80(sp)
ffffffffc0203356:	e4d6                	sd	s5,72(sp)
ffffffffc0203358:	e0da                	sd	s6,64(sp)
ffffffffc020335a:	fc5e                	sd	s7,56(sp)
ffffffffc020335c:	f862                	sd	s8,48(sp)
ffffffffc020335e:	f466                	sd	s9,40(sp)
ffffffffc0203360:	f06a                	sd	s10,32(sp)
ffffffffc0203362:	ec6e                	sd	s11,24(sp)
    assert(to != NULL && from != NULL && to != from);
ffffffffc0203364:	20050063          	beqz	a0,ffffffffc0203564 <copy_range+0x21c>
ffffffffc0203368:	892e                	mv	s2,a1
ffffffffc020336a:	1e058d63          	beqz	a1,ffffffffc0203564 <copy_range+0x21c>
ffffffffc020336e:	8a2a                	mv	s4,a0
ffffffffc0203370:	1eb50a63          	beq	a0,a1,ffffffffc0203564 <copy_range+0x21c>
    assert(start % PGSIZE == 0 && end % PGSIZE == 0);
ffffffffc0203374:	00d667b3          	or	a5,a2,a3
ffffffffc0203378:	17d2                	slli	a5,a5,0x34
ffffffffc020337a:	8432                	mv	s0,a2
ffffffffc020337c:	84b6                	mv	s1,a3
ffffffffc020337e:	20079363          	bnez	a5,ffffffffc0203584 <copy_range+0x23c>
    assert(USER_ACCESS(start, end));
ffffffffc0203382:	002007b7          	lui	a5,0x200
ffffffffc0203386:	1af66f63          	bltu	a2,a5,ffffffffc0203544 <copy_range+0x1fc>
ffffffffc020338a:	1ad67d63          	bgeu	a2,a3,ffffffffc0203544 <copy_range+0x1fc>
ffffffffc020338e:	4785                	li	a5,1
ffffffffc0203390:	07fe                	slli	a5,a5,0x1f
ffffffffc0203392:	1ad7e963          	bltu	a5,a3,ffffffffc0203544 <copy_range+0x1fc>
ffffffffc0203396:	5c7d                	li	s8,-1
ffffffffc0203398:	00cc5793          	srli	a5,s8,0xc
ffffffffc020339c:	8bba                	mv	s7,a4
        start += PGSIZE;
ffffffffc020339e:	6985                	lui	s3,0x1
    if (PPN(pa) >= npage)
ffffffffc02033a0:	000ddb17          	auipc	s6,0xdd
ffffffffc02033a4:	e90b0b13          	addi	s6,s6,-368 # ffffffffc02e0230 <npage>
    return &pages[PPN(pa) - nbase];
ffffffffc02033a8:	000dda97          	auipc	s5,0xdd
ffffffffc02033ac:	e90a8a93          	addi	s5,s5,-368 # ffffffffc02e0238 <pages>
    return KADDR(page2pa(page));
ffffffffc02033b0:	e43e                	sd	a5,8(sp)
        page = pmm_manager->alloc_pages(n);
ffffffffc02033b2:	000ddd17          	auipc	s10,0xdd
ffffffffc02033b6:	e8ed0d13          	addi	s10,s10,-370 # ffffffffc02e0240 <pmm_manager>
        pte_t *ptep = get_pte(from, start, 0);
ffffffffc02033ba:	4601                	li	a2,0
ffffffffc02033bc:	85a2                	mv	a1,s0
ffffffffc02033be:	854a                	mv	a0,s2
ffffffffc02033c0:	ad3fe0ef          	jal	ra,ffffffffc0201e92 <get_pte>
        if (ptep == NULL)
ffffffffc02033c4:	c575                	beqz	a0,ffffffffc02034b0 <copy_range+0x168>
        if (*ptep & PTE_V)
ffffffffc02033c6:	6114                	ld	a3,0(a0)
ffffffffc02033c8:	0016f793          	andi	a5,a3,1
ffffffffc02033cc:	e78d                	bnez	a5,ffffffffc02033f6 <copy_range+0xae>
        start += PGSIZE;
ffffffffc02033ce:	944e                	add	s0,s0,s3
    while (start < end)
ffffffffc02033d0:	fe9465e3          	bltu	s0,s1,ffffffffc02033ba <copy_range+0x72>
    return 0;
ffffffffc02033d4:	4701                	li	a4,0
}
ffffffffc02033d6:	70e6                	ld	ra,120(sp)
ffffffffc02033d8:	7446                	ld	s0,112(sp)
ffffffffc02033da:	74a6                	ld	s1,104(sp)
ffffffffc02033dc:	7906                	ld	s2,96(sp)
ffffffffc02033de:	69e6                	ld	s3,88(sp)
ffffffffc02033e0:	6a46                	ld	s4,80(sp)
ffffffffc02033e2:	6aa6                	ld	s5,72(sp)
ffffffffc02033e4:	6b06                	ld	s6,64(sp)
ffffffffc02033e6:	7be2                	ld	s7,56(sp)
ffffffffc02033e8:	7c42                	ld	s8,48(sp)
ffffffffc02033ea:	7ca2                	ld	s9,40(sp)
ffffffffc02033ec:	7d02                	ld	s10,32(sp)
ffffffffc02033ee:	6de2                	ld	s11,24(sp)
ffffffffc02033f0:	853a                	mv	a0,a4
ffffffffc02033f2:	6109                	addi	sp,sp,128
ffffffffc02033f4:	8082                	ret
    if (PPN(pa) >= npage)
ffffffffc02033f6:	000b3703          	ld	a4,0(s6)
    return pa2page(PTE_ADDR(pte));
ffffffffc02033fa:	00269793          	slli	a5,a3,0x2
ffffffffc02033fe:	83b1                	srli	a5,a5,0xc
            uint32_t perm = *ptep & PTE_USER;
ffffffffc0203400:	01f6fc13          	andi	s8,a3,31
    if (PPN(pa) >= npage)
ffffffffc0203404:	10e7f763          	bgeu	a5,a4,ffffffffc0203512 <copy_range+0x1ca>
    return &pages[PPN(pa) - nbase];
ffffffffc0203408:	000ab703          	ld	a4,0(s5)
ffffffffc020340c:	fff806b7          	lui	a3,0xfff80
ffffffffc0203410:	97b6                	add	a5,a5,a3
ffffffffc0203412:	079a                	slli	a5,a5,0x6
ffffffffc0203414:	00f70db3          	add	s11,a4,a5
            if (!share)
ffffffffc0203418:	060b9363          	bnez	s7,ffffffffc020347e <copy_range+0x136>
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc020341c:	10002773          	csrr	a4,sstatus
ffffffffc0203420:	8b09                	andi	a4,a4,2
ffffffffc0203422:	e345                	bnez	a4,ffffffffc02034c2 <copy_range+0x17a>
        page = pmm_manager->alloc_pages(n);
ffffffffc0203424:	000d3703          	ld	a4,0(s10)
ffffffffc0203428:	4505                	li	a0,1
ffffffffc020342a:	6f18                	ld	a4,24(a4)
ffffffffc020342c:	9702                	jalr	a4
ffffffffc020342e:	8caa                	mv	s9,a0
                if (newpage == NULL)
ffffffffc0203430:	0a0c8463          	beqz	s9,ffffffffc02034d8 <copy_range+0x190>
    return page - pages + nbase;
ffffffffc0203434:	000ab703          	ld	a4,0(s5)
    return KADDR(page2pa(page));
ffffffffc0203438:	67a2                	ld	a5,8(sp)
    return page - pages + nbase;
ffffffffc020343a:	00080537          	lui	a0,0x80
ffffffffc020343e:	40ec8633          	sub	a2,s9,a4
ffffffffc0203442:	8619                	srai	a2,a2,0x6
    return KADDR(page2pa(page));
ffffffffc0203444:	000b3883          	ld	a7,0(s6)
    return page - pages + nbase;
ffffffffc0203448:	962a                	add	a2,a2,a0
    return KADDR(page2pa(page));
ffffffffc020344a:	00f675b3          	and	a1,a2,a5
    return page2ppn(page) << PGSHIFT;
ffffffffc020344e:	0632                	slli	a2,a2,0xc
    return KADDR(page2pa(page));
ffffffffc0203450:	0b15f463          	bgeu	a1,a7,ffffffffc02034f8 <copy_range+0x1b0>
    return page - pages + nbase;
ffffffffc0203454:	40ed87b3          	sub	a5,s11,a4
    return KADDR(page2pa(page));
ffffffffc0203458:	000dd717          	auipc	a4,0xdd
ffffffffc020345c:	df070713          	addi	a4,a4,-528 # ffffffffc02e0248 <va_pa_offset>
ffffffffc0203460:	630c                	ld	a1,0(a4)
ffffffffc0203462:	6722                	ld	a4,8(sp)
    return page - pages + nbase;
ffffffffc0203464:	8799                	srai	a5,a5,0x6
ffffffffc0203466:	97aa                	add	a5,a5,a0
    return KADDR(page2pa(page));
ffffffffc0203468:	8f7d                	and	a4,a4,a5
ffffffffc020346a:	00b60533          	add	a0,a2,a1
    return page2ppn(page) << PGSHIFT;
ffffffffc020346e:	07b2                	slli	a5,a5,0xc
    return KADDR(page2pa(page));
ffffffffc0203470:	0b177d63          	bgeu	a4,a7,ffffffffc020352a <copy_range+0x1e2>
                memcpy(page2kva(newpage), page2kva(page), PGSIZE);
ffffffffc0203474:	6605                	lui	a2,0x1
ffffffffc0203476:	95be                	add	a1,a1,a5
ffffffffc0203478:	1db020ef          	jal	ra,ffffffffc0205e52 <memcpy>
ffffffffc020347c:	8de6                	mv	s11,s9
            int ret = page_insert(to, page, start, perm);
ffffffffc020347e:	86e2                	mv	a3,s8
ffffffffc0203480:	8622                	mv	a2,s0
ffffffffc0203482:	85ee                	mv	a1,s11
ffffffffc0203484:	8552                	mv	a0,s4
ffffffffc0203486:	860ff0ef          	jal	ra,ffffffffc02024e6 <page_insert>
ffffffffc020348a:	872a                	mv	a4,a0
            if (ret != 0)
ffffffffc020348c:	d129                	beqz	a0,ffffffffc02033ce <copy_range+0x86>
                if (!share)
ffffffffc020348e:	f40b94e3          	bnez	s7,ffffffffc02033d6 <copy_range+0x8e>
ffffffffc0203492:	100026f3          	csrr	a3,sstatus
ffffffffc0203496:	8a89                	andi	a3,a3,2
ffffffffc0203498:	e42a                	sd	a0,8(sp)
ffffffffc020349a:	e2a9                	bnez	a3,ffffffffc02034dc <copy_range+0x194>
        pmm_manager->free_pages(base, n);
ffffffffc020349c:	000dd697          	auipc	a3,0xdd
ffffffffc02034a0:	da46b683          	ld	a3,-604(a3) # ffffffffc02e0240 <pmm_manager>
ffffffffc02034a4:	7294                	ld	a3,32(a3)
ffffffffc02034a6:	4585                	li	a1,1
ffffffffc02034a8:	856e                	mv	a0,s11
ffffffffc02034aa:	9682                	jalr	a3
    if (flag)
ffffffffc02034ac:	6722                	ld	a4,8(sp)
ffffffffc02034ae:	b725                	j	ffffffffc02033d6 <copy_range+0x8e>
            start = ROUNDDOWN(start + PTSIZE, PTSIZE);
ffffffffc02034b0:	00200637          	lui	a2,0x200
ffffffffc02034b4:	9432                	add	s0,s0,a2
ffffffffc02034b6:	ffe00637          	lui	a2,0xffe00
ffffffffc02034ba:	8c71                	and	s0,s0,a2
    while (start < end)
ffffffffc02034bc:	ee946fe3          	bltu	s0,s1,ffffffffc02033ba <copy_range+0x72>
ffffffffc02034c0:	bf11                	j	ffffffffc02033d4 <copy_range+0x8c>
        intr_disable();
ffffffffc02034c2:	caefd0ef          	jal	ra,ffffffffc0200970 <intr_disable>
        page = pmm_manager->alloc_pages(n);
ffffffffc02034c6:	000d3703          	ld	a4,0(s10)
ffffffffc02034ca:	4505                	li	a0,1
ffffffffc02034cc:	6f18                	ld	a4,24(a4)
ffffffffc02034ce:	9702                	jalr	a4
ffffffffc02034d0:	8caa                	mv	s9,a0
        intr_enable();
ffffffffc02034d2:	c98fd0ef          	jal	ra,ffffffffc020096a <intr_enable>
ffffffffc02034d6:	bfa9                	j	ffffffffc0203430 <copy_range+0xe8>
                    return -E_NO_MEM;
ffffffffc02034d8:	5771                	li	a4,-4
ffffffffc02034da:	bdf5                	j	ffffffffc02033d6 <copy_range+0x8e>
        intr_disable();
ffffffffc02034dc:	c94fd0ef          	jal	ra,ffffffffc0200970 <intr_disable>
        pmm_manager->free_pages(base, n);
ffffffffc02034e0:	000dd697          	auipc	a3,0xdd
ffffffffc02034e4:	d606b683          	ld	a3,-672(a3) # ffffffffc02e0240 <pmm_manager>
ffffffffc02034e8:	7294                	ld	a3,32(a3)
ffffffffc02034ea:	4585                	li	a1,1
ffffffffc02034ec:	856e                	mv	a0,s11
ffffffffc02034ee:	9682                	jalr	a3
        intr_enable();
ffffffffc02034f0:	c7afd0ef          	jal	ra,ffffffffc020096a <intr_enable>
ffffffffc02034f4:	6722                	ld	a4,8(sp)
ffffffffc02034f6:	b5c5                	j	ffffffffc02033d6 <copy_range+0x8e>
ffffffffc02034f8:	86b2                	mv	a3,a2
ffffffffc02034fa:	07100593          	li	a1,113
ffffffffc02034fe:	00003617          	auipc	a2,0x3
ffffffffc0203502:	5b260613          	addi	a2,a2,1458 # ffffffffc0206ab0 <default_pmm_manager+0x38>
ffffffffc0203506:	00003517          	auipc	a0,0x3
ffffffffc020350a:	5d250513          	addi	a0,a0,1490 # ffffffffc0206ad8 <default_pmm_manager+0x60>
ffffffffc020350e:	f47fc0ef          	jal	ra,ffffffffc0200454 <__panic>
        panic("pa2page called with invalid pa");
ffffffffc0203512:	00003617          	auipc	a2,0x3
ffffffffc0203516:	66e60613          	addi	a2,a2,1646 # ffffffffc0206b80 <default_pmm_manager+0x108>
ffffffffc020351a:	06900593          	li	a1,105
ffffffffc020351e:	00003517          	auipc	a0,0x3
ffffffffc0203522:	5ba50513          	addi	a0,a0,1466 # ffffffffc0206ad8 <default_pmm_manager+0x60>
ffffffffc0203526:	f2ffc0ef          	jal	ra,ffffffffc0200454 <__panic>
    return KADDR(page2pa(page));
ffffffffc020352a:	86be                	mv	a3,a5
ffffffffc020352c:	00003617          	auipc	a2,0x3
ffffffffc0203530:	58460613          	addi	a2,a2,1412 # ffffffffc0206ab0 <default_pmm_manager+0x38>
ffffffffc0203534:	07100593          	li	a1,113
ffffffffc0203538:	00003517          	auipc	a0,0x3
ffffffffc020353c:	5a050513          	addi	a0,a0,1440 # ffffffffc0206ad8 <default_pmm_manager+0x60>
ffffffffc0203540:	f15fc0ef          	jal	ra,ffffffffc0200454 <__panic>
    assert(USER_ACCESS(start, end));
ffffffffc0203544:	00003697          	auipc	a3,0x3
ffffffffc0203548:	6ec68693          	addi	a3,a3,1772 # ffffffffc0206c30 <default_pmm_manager+0x1b8>
ffffffffc020354c:	00003617          	auipc	a2,0x3
ffffffffc0203550:	17c60613          	addi	a2,a2,380 # ffffffffc02066c8 <commands+0x5f0>
ffffffffc0203554:	1ca00593          	li	a1,458
ffffffffc0203558:	00003517          	auipc	a0,0x3
ffffffffc020355c:	67050513          	addi	a0,a0,1648 # ffffffffc0206bc8 <default_pmm_manager+0x150>
ffffffffc0203560:	ef5fc0ef          	jal	ra,ffffffffc0200454 <__panic>
    assert(to != NULL && from != NULL && to != from);
ffffffffc0203564:	00004697          	auipc	a3,0x4
ffffffffc0203568:	dcc68693          	addi	a3,a3,-564 # ffffffffc0207330 <default_pmm_manager+0x8b8>
ffffffffc020356c:	00003617          	auipc	a2,0x3
ffffffffc0203570:	15c60613          	addi	a2,a2,348 # ffffffffc02066c8 <commands+0x5f0>
ffffffffc0203574:	1c800593          	li	a1,456
ffffffffc0203578:	00003517          	auipc	a0,0x3
ffffffffc020357c:	65050513          	addi	a0,a0,1616 # ffffffffc0206bc8 <default_pmm_manager+0x150>
ffffffffc0203580:	ed5fc0ef          	jal	ra,ffffffffc0200454 <__panic>
    assert(start % PGSIZE == 0 && end % PGSIZE == 0);
ffffffffc0203584:	00003697          	auipc	a3,0x3
ffffffffc0203588:	67c68693          	addi	a3,a3,1660 # ffffffffc0206c00 <default_pmm_manager+0x188>
ffffffffc020358c:	00003617          	auipc	a2,0x3
ffffffffc0203590:	13c60613          	addi	a2,a2,316 # ffffffffc02066c8 <commands+0x5f0>
ffffffffc0203594:	1c900593          	li	a1,457
ffffffffc0203598:	00003517          	auipc	a0,0x3
ffffffffc020359c:	63050513          	addi	a0,a0,1584 # ffffffffc0206bc8 <default_pmm_manager+0x150>
ffffffffc02035a0:	eb5fc0ef          	jal	ra,ffffffffc0200454 <__panic>

ffffffffc02035a4 <print_pgdir>:
{
ffffffffc02035a4:	1141                	addi	sp,sp,-16
ffffffffc02035a6:	e406                	sd	ra,8(sp)
ffffffffc02035a8:	e022                	sd	s0,0(sp)
    uintptr_t pa = (read_csr(satp) & ((1UL << 44) - 1)) << PGSHIFT;
ffffffffc02035aa:	18002473          	csrr	s0,satp
ffffffffc02035ae:	fff006b7          	lui	a3,0xfff00
ffffffffc02035b2:	82a1                	srli	a3,a3,0x8
ffffffffc02035b4:	0432                	slli	s0,s0,0xc
ffffffffc02035b6:	8c75                	and	s0,s0,a3
    cprintf("Sv39 active page table at pa=%016lx\n", (unsigned long)pa);
ffffffffc02035b8:	85a2                	mv	a1,s0
ffffffffc02035ba:	00004517          	auipc	a0,0x4
ffffffffc02035be:	da650513          	addi	a0,a0,-602 # ffffffffc0207360 <default_pmm_manager+0x8e8>
ffffffffc02035c2:	bd7fc0ef          	jal	ra,ffffffffc0200198 <cprintf>
    print_pgtable(KADDR(pa), 2, 0);
ffffffffc02035c6:	00c45793          	srli	a5,s0,0xc
ffffffffc02035ca:	000dd717          	auipc	a4,0xdd
ffffffffc02035ce:	c6673703          	ld	a4,-922(a4) # ffffffffc02e0230 <npage>
ffffffffc02035d2:	00e7fe63          	bgeu	a5,a4,ffffffffc02035ee <print_pgdir+0x4a>
ffffffffc02035d6:	000dd517          	auipc	a0,0xdd
ffffffffc02035da:	c7253503          	ld	a0,-910(a0) # ffffffffc02e0248 <va_pa_offset>
ffffffffc02035de:	9522                	add	a0,a0,s0
}
ffffffffc02035e0:	6402                	ld	s0,0(sp)
ffffffffc02035e2:	60a2                	ld	ra,8(sp)
    print_pgtable(KADDR(pa), 2, 0);
ffffffffc02035e4:	4601                	li	a2,0
ffffffffc02035e6:	4589                	li	a1,2
}
ffffffffc02035e8:	0141                	addi	sp,sp,16
    print_pgtable(KADDR(pa), 2, 0);
ffffffffc02035ea:	ec8fe06f          	j	ffffffffc0201cb2 <print_pgtable>
ffffffffc02035ee:	86a2                	mv	a3,s0
ffffffffc02035f0:	00003617          	auipc	a2,0x3
ffffffffc02035f4:	4c060613          	addi	a2,a2,1216 # ffffffffc0206ab0 <default_pmm_manager+0x38>
ffffffffc02035f8:	20800593          	li	a1,520
ffffffffc02035fc:	00003517          	auipc	a0,0x3
ffffffffc0203600:	5cc50513          	addi	a0,a0,1484 # ffffffffc0206bc8 <default_pmm_manager+0x150>
ffffffffc0203604:	e51fc0ef          	jal	ra,ffffffffc0200454 <__panic>

ffffffffc0203608 <pgdir_alloc_page>:
{
ffffffffc0203608:	7179                	addi	sp,sp,-48
ffffffffc020360a:	ec26                	sd	s1,24(sp)
ffffffffc020360c:	e84a                	sd	s2,16(sp)
ffffffffc020360e:	e052                	sd	s4,0(sp)
ffffffffc0203610:	f406                	sd	ra,40(sp)
ffffffffc0203612:	f022                	sd	s0,32(sp)
ffffffffc0203614:	e44e                	sd	s3,8(sp)
ffffffffc0203616:	8a2a                	mv	s4,a0
ffffffffc0203618:	84ae                	mv	s1,a1
ffffffffc020361a:	8932                	mv	s2,a2
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc020361c:	100027f3          	csrr	a5,sstatus
ffffffffc0203620:	8b89                	andi	a5,a5,2
        page = pmm_manager->alloc_pages(n);
ffffffffc0203622:	000dd997          	auipc	s3,0xdd
ffffffffc0203626:	c1e98993          	addi	s3,s3,-994 # ffffffffc02e0240 <pmm_manager>
ffffffffc020362a:	ef8d                	bnez	a5,ffffffffc0203664 <pgdir_alloc_page+0x5c>
ffffffffc020362c:	0009b783          	ld	a5,0(s3)
ffffffffc0203630:	4505                	li	a0,1
ffffffffc0203632:	6f9c                	ld	a5,24(a5)
ffffffffc0203634:	9782                	jalr	a5
ffffffffc0203636:	842a                	mv	s0,a0
    if (page != NULL)
ffffffffc0203638:	cc09                	beqz	s0,ffffffffc0203652 <pgdir_alloc_page+0x4a>
        if (page_insert(pgdir, page, la, perm) != 0)
ffffffffc020363a:	86ca                	mv	a3,s2
ffffffffc020363c:	8626                	mv	a2,s1
ffffffffc020363e:	85a2                	mv	a1,s0
ffffffffc0203640:	8552                	mv	a0,s4
ffffffffc0203642:	ea5fe0ef          	jal	ra,ffffffffc02024e6 <page_insert>
ffffffffc0203646:	e915                	bnez	a0,ffffffffc020367a <pgdir_alloc_page+0x72>
        assert(page_ref(page) == 1);
ffffffffc0203648:	4018                	lw	a4,0(s0)
        page->pra_vaddr = la;
ffffffffc020364a:	fc04                	sd	s1,56(s0)
        assert(page_ref(page) == 1);
ffffffffc020364c:	4785                	li	a5,1
ffffffffc020364e:	04f71e63          	bne	a4,a5,ffffffffc02036aa <pgdir_alloc_page+0xa2>
}
ffffffffc0203652:	70a2                	ld	ra,40(sp)
ffffffffc0203654:	8522                	mv	a0,s0
ffffffffc0203656:	7402                	ld	s0,32(sp)
ffffffffc0203658:	64e2                	ld	s1,24(sp)
ffffffffc020365a:	6942                	ld	s2,16(sp)
ffffffffc020365c:	69a2                	ld	s3,8(sp)
ffffffffc020365e:	6a02                	ld	s4,0(sp)
ffffffffc0203660:	6145                	addi	sp,sp,48
ffffffffc0203662:	8082                	ret
        intr_disable();
ffffffffc0203664:	b0cfd0ef          	jal	ra,ffffffffc0200970 <intr_disable>
        page = pmm_manager->alloc_pages(n);
ffffffffc0203668:	0009b783          	ld	a5,0(s3)
ffffffffc020366c:	4505                	li	a0,1
ffffffffc020366e:	6f9c                	ld	a5,24(a5)
ffffffffc0203670:	9782                	jalr	a5
ffffffffc0203672:	842a                	mv	s0,a0
        intr_enable();
ffffffffc0203674:	af6fd0ef          	jal	ra,ffffffffc020096a <intr_enable>
ffffffffc0203678:	b7c1                	j	ffffffffc0203638 <pgdir_alloc_page+0x30>
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc020367a:	100027f3          	csrr	a5,sstatus
ffffffffc020367e:	8b89                	andi	a5,a5,2
ffffffffc0203680:	eb89                	bnez	a5,ffffffffc0203692 <pgdir_alloc_page+0x8a>
        pmm_manager->free_pages(base, n);
ffffffffc0203682:	0009b783          	ld	a5,0(s3)
ffffffffc0203686:	8522                	mv	a0,s0
ffffffffc0203688:	4585                	li	a1,1
ffffffffc020368a:	739c                	ld	a5,32(a5)
            return NULL;
ffffffffc020368c:	4401                	li	s0,0
        pmm_manager->free_pages(base, n);
ffffffffc020368e:	9782                	jalr	a5
    if (flag)
ffffffffc0203690:	b7c9                	j	ffffffffc0203652 <pgdir_alloc_page+0x4a>
        intr_disable();
ffffffffc0203692:	adefd0ef          	jal	ra,ffffffffc0200970 <intr_disable>
ffffffffc0203696:	0009b783          	ld	a5,0(s3)
ffffffffc020369a:	8522                	mv	a0,s0
ffffffffc020369c:	4585                	li	a1,1
ffffffffc020369e:	739c                	ld	a5,32(a5)
            return NULL;
ffffffffc02036a0:	4401                	li	s0,0
        pmm_manager->free_pages(base, n);
ffffffffc02036a2:	9782                	jalr	a5
        intr_enable();
ffffffffc02036a4:	ac6fd0ef          	jal	ra,ffffffffc020096a <intr_enable>
ffffffffc02036a8:	b76d                	j	ffffffffc0203652 <pgdir_alloc_page+0x4a>
        assert(page_ref(page) == 1);
ffffffffc02036aa:	00004697          	auipc	a3,0x4
ffffffffc02036ae:	cde68693          	addi	a3,a3,-802 # ffffffffc0207388 <default_pmm_manager+0x910>
ffffffffc02036b2:	00003617          	auipc	a2,0x3
ffffffffc02036b6:	01660613          	addi	a2,a2,22 # ffffffffc02066c8 <commands+0x5f0>
ffffffffc02036ba:	22300593          	li	a1,547
ffffffffc02036be:	00003517          	auipc	a0,0x3
ffffffffc02036c2:	50a50513          	addi	a0,a0,1290 # ffffffffc0206bc8 <default_pmm_manager+0x150>
ffffffffc02036c6:	d8ffc0ef          	jal	ra,ffffffffc0200454 <__panic>

ffffffffc02036ca <check_vma_overlap.part.0>:
    return vma;
}

// check_vma_overlap - check if vma1 overlaps vma2 ?
static inline void
check_vma_overlap(struct vma_struct *prev, struct vma_struct *next)
ffffffffc02036ca:	1141                	addi	sp,sp,-16
{
    assert(prev->vm_start < prev->vm_end);
    assert(prev->vm_end <= next->vm_start);
    assert(next->vm_start < next->vm_end);
ffffffffc02036cc:	00004697          	auipc	a3,0x4
ffffffffc02036d0:	cd468693          	addi	a3,a3,-812 # ffffffffc02073a0 <default_pmm_manager+0x928>
ffffffffc02036d4:	00003617          	auipc	a2,0x3
ffffffffc02036d8:	ff460613          	addi	a2,a2,-12 # ffffffffc02066c8 <commands+0x5f0>
ffffffffc02036dc:	07400593          	li	a1,116
ffffffffc02036e0:	00004517          	auipc	a0,0x4
ffffffffc02036e4:	ce050513          	addi	a0,a0,-800 # ffffffffc02073c0 <default_pmm_manager+0x948>
check_vma_overlap(struct vma_struct *prev, struct vma_struct *next)
ffffffffc02036e8:	e406                	sd	ra,8(sp)
    assert(next->vm_start < next->vm_end);
ffffffffc02036ea:	d6bfc0ef          	jal	ra,ffffffffc0200454 <__panic>

ffffffffc02036ee <mm_create>:
{
ffffffffc02036ee:	1141                	addi	sp,sp,-16
    struct mm_struct *mm = kmalloc(sizeof(struct mm_struct));
ffffffffc02036f0:	04000513          	li	a0,64
{
ffffffffc02036f4:	e406                	sd	ra,8(sp)
    struct mm_struct *mm = kmalloc(sizeof(struct mm_struct));
ffffffffc02036f6:	c16fe0ef          	jal	ra,ffffffffc0201b0c <kmalloc>
    if (mm != NULL)
ffffffffc02036fa:	cd19                	beqz	a0,ffffffffc0203718 <mm_create+0x2a>
    elm->prev = elm->next = elm;
ffffffffc02036fc:	e508                	sd	a0,8(a0)
ffffffffc02036fe:	e108                	sd	a0,0(a0)
        mm->mmap_cache = NULL;
ffffffffc0203700:	00053823          	sd	zero,16(a0)
        mm->pgdir = NULL;
ffffffffc0203704:	00053c23          	sd	zero,24(a0)
        mm->map_count = 0;
ffffffffc0203708:	02052023          	sw	zero,32(a0)
        mm->sm_priv = NULL;
ffffffffc020370c:	02053423          	sd	zero,40(a0)
}

static inline void
set_mm_count(struct mm_struct *mm, int val)
{
    mm->mm_count = val;
ffffffffc0203710:	02052823          	sw	zero,48(a0)
typedef volatile bool lock_t;

static inline void
lock_init(lock_t *lock)
{
    *lock = 0;
ffffffffc0203714:	02053c23          	sd	zero,56(a0)
}
ffffffffc0203718:	60a2                	ld	ra,8(sp)
ffffffffc020371a:	0141                	addi	sp,sp,16
ffffffffc020371c:	8082                	ret

ffffffffc020371e <find_vma>:
{
ffffffffc020371e:	86aa                	mv	a3,a0
    if (mm != NULL)
ffffffffc0203720:	c505                	beqz	a0,ffffffffc0203748 <find_vma+0x2a>
        vma = mm->mmap_cache;
ffffffffc0203722:	6908                	ld	a0,16(a0)
        if (!(vma != NULL && vma->vm_start <= addr && vma->vm_end > addr))
ffffffffc0203724:	c501                	beqz	a0,ffffffffc020372c <find_vma+0xe>
ffffffffc0203726:	651c                	ld	a5,8(a0)
ffffffffc0203728:	02f5f263          	bgeu	a1,a5,ffffffffc020374c <find_vma+0x2e>
    return listelm->next;
ffffffffc020372c:	669c                	ld	a5,8(a3)
            while ((le = list_next(le)) != list)
ffffffffc020372e:	00f68d63          	beq	a3,a5,ffffffffc0203748 <find_vma+0x2a>
                if (vma->vm_start <= addr && addr < vma->vm_end)
ffffffffc0203732:	fe87b703          	ld	a4,-24(a5) # 1fffe8 <_binary_obj___user_matrix_out_size+0x1f36f0>
ffffffffc0203736:	00e5e663          	bltu	a1,a4,ffffffffc0203742 <find_vma+0x24>
ffffffffc020373a:	ff07b703          	ld	a4,-16(a5)
ffffffffc020373e:	00e5ec63          	bltu	a1,a4,ffffffffc0203756 <find_vma+0x38>
ffffffffc0203742:	679c                	ld	a5,8(a5)
            while ((le = list_next(le)) != list)
ffffffffc0203744:	fef697e3          	bne	a3,a5,ffffffffc0203732 <find_vma+0x14>
    struct vma_struct *vma = NULL;
ffffffffc0203748:	4501                	li	a0,0
}
ffffffffc020374a:	8082                	ret
        if (!(vma != NULL && vma->vm_start <= addr && vma->vm_end > addr))
ffffffffc020374c:	691c                	ld	a5,16(a0)
ffffffffc020374e:	fcf5ffe3          	bgeu	a1,a5,ffffffffc020372c <find_vma+0xe>
            mm->mmap_cache = vma;
ffffffffc0203752:	ea88                	sd	a0,16(a3)
ffffffffc0203754:	8082                	ret
                vma = le2vma(le, list_link);
ffffffffc0203756:	fe078513          	addi	a0,a5,-32
            mm->mmap_cache = vma;
ffffffffc020375a:	ea88                	sd	a0,16(a3)
ffffffffc020375c:	8082                	ret

ffffffffc020375e <insert_vma_struct>:
}

// insert_vma_struct -insert vma in mm's list link
void insert_vma_struct(struct mm_struct *mm, struct vma_struct *vma)
{
    assert(vma->vm_start < vma->vm_end);
ffffffffc020375e:	6590                	ld	a2,8(a1)
ffffffffc0203760:	0105b803          	ld	a6,16(a1)
{
ffffffffc0203764:	1141                	addi	sp,sp,-16
ffffffffc0203766:	e406                	sd	ra,8(sp)
ffffffffc0203768:	87aa                	mv	a5,a0
    assert(vma->vm_start < vma->vm_end);
ffffffffc020376a:	01066763          	bltu	a2,a6,ffffffffc0203778 <insert_vma_struct+0x1a>
ffffffffc020376e:	a085                	j	ffffffffc02037ce <insert_vma_struct+0x70>

    list_entry_t *le = list;
    while ((le = list_next(le)) != list)
    {
        struct vma_struct *mmap_prev = le2vma(le, list_link);
        if (mmap_prev->vm_start > vma->vm_start)
ffffffffc0203770:	fe87b703          	ld	a4,-24(a5)
ffffffffc0203774:	04e66863          	bltu	a2,a4,ffffffffc02037c4 <insert_vma_struct+0x66>
ffffffffc0203778:	86be                	mv	a3,a5
ffffffffc020377a:	679c                	ld	a5,8(a5)
    while ((le = list_next(le)) != list)
ffffffffc020377c:	fef51ae3          	bne	a0,a5,ffffffffc0203770 <insert_vma_struct+0x12>
    }

    le_next = list_next(le_prev);

    /* check overlap */
    if (le_prev != list)
ffffffffc0203780:	02a68463          	beq	a3,a0,ffffffffc02037a8 <insert_vma_struct+0x4a>
    {
        check_vma_overlap(le2vma(le_prev, list_link), vma);
ffffffffc0203784:	ff06b703          	ld	a4,-16(a3)
    assert(prev->vm_start < prev->vm_end);
ffffffffc0203788:	fe86b883          	ld	a7,-24(a3)
ffffffffc020378c:	08e8f163          	bgeu	a7,a4,ffffffffc020380e <insert_vma_struct+0xb0>
    assert(prev->vm_end <= next->vm_start);
ffffffffc0203790:	04e66f63          	bltu	a2,a4,ffffffffc02037ee <insert_vma_struct+0x90>
    }
    if (le_next != list)
ffffffffc0203794:	00f50a63          	beq	a0,a5,ffffffffc02037a8 <insert_vma_struct+0x4a>
        if (mmap_prev->vm_start > vma->vm_start)
ffffffffc0203798:	fe87b703          	ld	a4,-24(a5)
    assert(prev->vm_end <= next->vm_start);
ffffffffc020379c:	05076963          	bltu	a4,a6,ffffffffc02037ee <insert_vma_struct+0x90>
    assert(next->vm_start < next->vm_end);
ffffffffc02037a0:	ff07b603          	ld	a2,-16(a5)
ffffffffc02037a4:	02c77363          	bgeu	a4,a2,ffffffffc02037ca <insert_vma_struct+0x6c>
    }

    vma->vm_mm = mm;
    list_add_after(le_prev, &(vma->list_link));

    mm->map_count++;
ffffffffc02037a8:	5118                	lw	a4,32(a0)
    vma->vm_mm = mm;
ffffffffc02037aa:	e188                	sd	a0,0(a1)
    list_add_after(le_prev, &(vma->list_link));
ffffffffc02037ac:	02058613          	addi	a2,a1,32
    prev->next = next->prev = elm;
ffffffffc02037b0:	e390                	sd	a2,0(a5)
ffffffffc02037b2:	e690                	sd	a2,8(a3)
}
ffffffffc02037b4:	60a2                	ld	ra,8(sp)
    elm->next = next;
ffffffffc02037b6:	f59c                	sd	a5,40(a1)
    elm->prev = prev;
ffffffffc02037b8:	f194                	sd	a3,32(a1)
    mm->map_count++;
ffffffffc02037ba:	0017079b          	addiw	a5,a4,1
ffffffffc02037be:	d11c                	sw	a5,32(a0)
}
ffffffffc02037c0:	0141                	addi	sp,sp,16
ffffffffc02037c2:	8082                	ret
    if (le_prev != list)
ffffffffc02037c4:	fca690e3          	bne	a3,a0,ffffffffc0203784 <insert_vma_struct+0x26>
ffffffffc02037c8:	bfd1                	j	ffffffffc020379c <insert_vma_struct+0x3e>
ffffffffc02037ca:	f01ff0ef          	jal	ra,ffffffffc02036ca <check_vma_overlap.part.0>
    assert(vma->vm_start < vma->vm_end);
ffffffffc02037ce:	00004697          	auipc	a3,0x4
ffffffffc02037d2:	c0268693          	addi	a3,a3,-1022 # ffffffffc02073d0 <default_pmm_manager+0x958>
ffffffffc02037d6:	00003617          	auipc	a2,0x3
ffffffffc02037da:	ef260613          	addi	a2,a2,-270 # ffffffffc02066c8 <commands+0x5f0>
ffffffffc02037de:	07a00593          	li	a1,122
ffffffffc02037e2:	00004517          	auipc	a0,0x4
ffffffffc02037e6:	bde50513          	addi	a0,a0,-1058 # ffffffffc02073c0 <default_pmm_manager+0x948>
ffffffffc02037ea:	c6bfc0ef          	jal	ra,ffffffffc0200454 <__panic>
    assert(prev->vm_end <= next->vm_start);
ffffffffc02037ee:	00004697          	auipc	a3,0x4
ffffffffc02037f2:	c2268693          	addi	a3,a3,-990 # ffffffffc0207410 <default_pmm_manager+0x998>
ffffffffc02037f6:	00003617          	auipc	a2,0x3
ffffffffc02037fa:	ed260613          	addi	a2,a2,-302 # ffffffffc02066c8 <commands+0x5f0>
ffffffffc02037fe:	07300593          	li	a1,115
ffffffffc0203802:	00004517          	auipc	a0,0x4
ffffffffc0203806:	bbe50513          	addi	a0,a0,-1090 # ffffffffc02073c0 <default_pmm_manager+0x948>
ffffffffc020380a:	c4bfc0ef          	jal	ra,ffffffffc0200454 <__panic>
    assert(prev->vm_start < prev->vm_end);
ffffffffc020380e:	00004697          	auipc	a3,0x4
ffffffffc0203812:	be268693          	addi	a3,a3,-1054 # ffffffffc02073f0 <default_pmm_manager+0x978>
ffffffffc0203816:	00003617          	auipc	a2,0x3
ffffffffc020381a:	eb260613          	addi	a2,a2,-334 # ffffffffc02066c8 <commands+0x5f0>
ffffffffc020381e:	07200593          	li	a1,114
ffffffffc0203822:	00004517          	auipc	a0,0x4
ffffffffc0203826:	b9e50513          	addi	a0,a0,-1122 # ffffffffc02073c0 <default_pmm_manager+0x948>
ffffffffc020382a:	c2bfc0ef          	jal	ra,ffffffffc0200454 <__panic>

ffffffffc020382e <mm_destroy>:

// mm_destroy - free mm and mm internal fields
void mm_destroy(struct mm_struct *mm)
{
    assert(mm_count(mm) == 0);
ffffffffc020382e:	591c                	lw	a5,48(a0)
{
ffffffffc0203830:	1141                	addi	sp,sp,-16
ffffffffc0203832:	e406                	sd	ra,8(sp)
ffffffffc0203834:	e022                	sd	s0,0(sp)
    assert(mm_count(mm) == 0);
ffffffffc0203836:	e78d                	bnez	a5,ffffffffc0203860 <mm_destroy+0x32>
ffffffffc0203838:	842a                	mv	s0,a0
    return listelm->next;
ffffffffc020383a:	6508                	ld	a0,8(a0)

    list_entry_t *list = &(mm->mmap_list), *le;
    while ((le = list_next(list)) != list)
ffffffffc020383c:	00a40c63          	beq	s0,a0,ffffffffc0203854 <mm_destroy+0x26>
    __list_del(listelm->prev, listelm->next);
ffffffffc0203840:	6118                	ld	a4,0(a0)
ffffffffc0203842:	651c                	ld	a5,8(a0)
    {
        list_del(le);
        kfree(le2vma(le, list_link)); // kfree vma
ffffffffc0203844:	1501                	addi	a0,a0,-32
    prev->next = next;
ffffffffc0203846:	e71c                	sd	a5,8(a4)
    next->prev = prev;
ffffffffc0203848:	e398                	sd	a4,0(a5)
ffffffffc020384a:	b72fe0ef          	jal	ra,ffffffffc0201bbc <kfree>
    return listelm->next;
ffffffffc020384e:	6408                	ld	a0,8(s0)
    while ((le = list_next(list)) != list)
ffffffffc0203850:	fea418e3          	bne	s0,a0,ffffffffc0203840 <mm_destroy+0x12>
    }
    kfree(mm); // kfree mm
ffffffffc0203854:	8522                	mv	a0,s0
    mm = NULL;
}
ffffffffc0203856:	6402                	ld	s0,0(sp)
ffffffffc0203858:	60a2                	ld	ra,8(sp)
ffffffffc020385a:	0141                	addi	sp,sp,16
    kfree(mm); // kfree mm
ffffffffc020385c:	b60fe06f          	j	ffffffffc0201bbc <kfree>
    assert(mm_count(mm) == 0);
ffffffffc0203860:	00004697          	auipc	a3,0x4
ffffffffc0203864:	bd068693          	addi	a3,a3,-1072 # ffffffffc0207430 <default_pmm_manager+0x9b8>
ffffffffc0203868:	00003617          	auipc	a2,0x3
ffffffffc020386c:	e6060613          	addi	a2,a2,-416 # ffffffffc02066c8 <commands+0x5f0>
ffffffffc0203870:	09e00593          	li	a1,158
ffffffffc0203874:	00004517          	auipc	a0,0x4
ffffffffc0203878:	b4c50513          	addi	a0,a0,-1204 # ffffffffc02073c0 <default_pmm_manager+0x948>
ffffffffc020387c:	bd9fc0ef          	jal	ra,ffffffffc0200454 <__panic>

ffffffffc0203880 <mm_map>:

int mm_map(struct mm_struct *mm, uintptr_t addr, size_t len, uint32_t vm_flags,
           struct vma_struct **vma_store)
{
ffffffffc0203880:	7139                	addi	sp,sp,-64
ffffffffc0203882:	f822                	sd	s0,48(sp)
    uintptr_t start = ROUNDDOWN(addr, PGSIZE), end = ROUNDUP(addr + len, PGSIZE);
ffffffffc0203884:	6405                	lui	s0,0x1
ffffffffc0203886:	147d                	addi	s0,s0,-1
ffffffffc0203888:	77fd                	lui	a5,0xfffff
ffffffffc020388a:	9622                	add	a2,a2,s0
ffffffffc020388c:	962e                	add	a2,a2,a1
{
ffffffffc020388e:	f426                	sd	s1,40(sp)
ffffffffc0203890:	fc06                	sd	ra,56(sp)
    uintptr_t start = ROUNDDOWN(addr, PGSIZE), end = ROUNDUP(addr + len, PGSIZE);
ffffffffc0203892:	00f5f4b3          	and	s1,a1,a5
{
ffffffffc0203896:	f04a                	sd	s2,32(sp)
ffffffffc0203898:	ec4e                	sd	s3,24(sp)
ffffffffc020389a:	e852                	sd	s4,16(sp)
ffffffffc020389c:	e456                	sd	s5,8(sp)
    if (!USER_ACCESS(start, end))
ffffffffc020389e:	002005b7          	lui	a1,0x200
ffffffffc02038a2:	00f67433          	and	s0,a2,a5
ffffffffc02038a6:	06b4e363          	bltu	s1,a1,ffffffffc020390c <mm_map+0x8c>
ffffffffc02038aa:	0684f163          	bgeu	s1,s0,ffffffffc020390c <mm_map+0x8c>
ffffffffc02038ae:	4785                	li	a5,1
ffffffffc02038b0:	07fe                	slli	a5,a5,0x1f
ffffffffc02038b2:	0487ed63          	bltu	a5,s0,ffffffffc020390c <mm_map+0x8c>
ffffffffc02038b6:	89aa                	mv	s3,a0
    {
        return -E_INVAL;
    }

    assert(mm != NULL);
ffffffffc02038b8:	cd21                	beqz	a0,ffffffffc0203910 <mm_map+0x90>

    int ret = -E_INVAL;

    struct vma_struct *vma;
    if ((vma = find_vma(mm, start)) != NULL && end > vma->vm_start)
ffffffffc02038ba:	85a6                	mv	a1,s1
ffffffffc02038bc:	8ab6                	mv	s5,a3
ffffffffc02038be:	8a3a                	mv	s4,a4
ffffffffc02038c0:	e5fff0ef          	jal	ra,ffffffffc020371e <find_vma>
ffffffffc02038c4:	c501                	beqz	a0,ffffffffc02038cc <mm_map+0x4c>
ffffffffc02038c6:	651c                	ld	a5,8(a0)
ffffffffc02038c8:	0487e263          	bltu	a5,s0,ffffffffc020390c <mm_map+0x8c>
    struct vma_struct *vma = kmalloc(sizeof(struct vma_struct));
ffffffffc02038cc:	03000513          	li	a0,48
ffffffffc02038d0:	a3cfe0ef          	jal	ra,ffffffffc0201b0c <kmalloc>
ffffffffc02038d4:	892a                	mv	s2,a0
    {
        goto out;
    }
    ret = -E_NO_MEM;
ffffffffc02038d6:	5571                	li	a0,-4
    if (vma != NULL)
ffffffffc02038d8:	02090163          	beqz	s2,ffffffffc02038fa <mm_map+0x7a>

    if ((vma = vma_create(start, end, vm_flags)) == NULL)
    {
        goto out;
    }
    insert_vma_struct(mm, vma);
ffffffffc02038dc:	854e                	mv	a0,s3
        vma->vm_start = vm_start;
ffffffffc02038de:	00993423          	sd	s1,8(s2) # ffffffffc8000008 <end+0x7d1fd88>
        vma->vm_end = vm_end;
ffffffffc02038e2:	00893823          	sd	s0,16(s2)
        vma->vm_flags = vm_flags;
ffffffffc02038e6:	01592c23          	sw	s5,24(s2)
    insert_vma_struct(mm, vma);
ffffffffc02038ea:	85ca                	mv	a1,s2
ffffffffc02038ec:	e73ff0ef          	jal	ra,ffffffffc020375e <insert_vma_struct>
    if (vma_store != NULL)
    {
        *vma_store = vma;
    }
    ret = 0;
ffffffffc02038f0:	4501                	li	a0,0
    if (vma_store != NULL)
ffffffffc02038f2:	000a0463          	beqz	s4,ffffffffc02038fa <mm_map+0x7a>
        *vma_store = vma;
ffffffffc02038f6:	012a3023          	sd	s2,0(s4)

out:
    return ret;
}
ffffffffc02038fa:	70e2                	ld	ra,56(sp)
ffffffffc02038fc:	7442                	ld	s0,48(sp)
ffffffffc02038fe:	74a2                	ld	s1,40(sp)
ffffffffc0203900:	7902                	ld	s2,32(sp)
ffffffffc0203902:	69e2                	ld	s3,24(sp)
ffffffffc0203904:	6a42                	ld	s4,16(sp)
ffffffffc0203906:	6aa2                	ld	s5,8(sp)
ffffffffc0203908:	6121                	addi	sp,sp,64
ffffffffc020390a:	8082                	ret
        return -E_INVAL;
ffffffffc020390c:	5575                	li	a0,-3
ffffffffc020390e:	b7f5                	j	ffffffffc02038fa <mm_map+0x7a>
    assert(mm != NULL);
ffffffffc0203910:	00004697          	auipc	a3,0x4
ffffffffc0203914:	b3868693          	addi	a3,a3,-1224 # ffffffffc0207448 <default_pmm_manager+0x9d0>
ffffffffc0203918:	00003617          	auipc	a2,0x3
ffffffffc020391c:	db060613          	addi	a2,a2,-592 # ffffffffc02066c8 <commands+0x5f0>
ffffffffc0203920:	0b300593          	li	a1,179
ffffffffc0203924:	00004517          	auipc	a0,0x4
ffffffffc0203928:	a9c50513          	addi	a0,a0,-1380 # ffffffffc02073c0 <default_pmm_manager+0x948>
ffffffffc020392c:	b29fc0ef          	jal	ra,ffffffffc0200454 <__panic>

ffffffffc0203930 <dup_mmap>:

//lab5  请补充你在lab5中的代码
//lab5 function3 2513907
int dup_mmap(struct mm_struct *to, struct mm_struct *from)
{
ffffffffc0203930:	7139                	addi	sp,sp,-64
ffffffffc0203932:	fc06                	sd	ra,56(sp)
ffffffffc0203934:	f822                	sd	s0,48(sp)
ffffffffc0203936:	f426                	sd	s1,40(sp)
ffffffffc0203938:	f04a                	sd	s2,32(sp)
ffffffffc020393a:	ec4e                	sd	s3,24(sp)
ffffffffc020393c:	e852                	sd	s4,16(sp)
ffffffffc020393e:	e456                	sd	s5,8(sp)
    assert(to != NULL && from != NULL && to != from);
ffffffffc0203940:	cd51                	beqz	a0,ffffffffc02039dc <dup_mmap+0xac>
ffffffffc0203942:	892e                	mv	s2,a1
ffffffffc0203944:	cdc1                	beqz	a1,ffffffffc02039dc <dup_mmap+0xac>
ffffffffc0203946:	84aa                	mv	s1,a0
ffffffffc0203948:	08b50a63          	beq	a0,a1,ffffffffc02039dc <dup_mmap+0xac>
    assert(to->pgdir != NULL && from->pgdir != NULL);
ffffffffc020394c:	6d1c                	ld	a5,24(a0)
ffffffffc020394e:	c7bd                	beqz	a5,ffffffffc02039bc <dup_mmap+0x8c>
ffffffffc0203950:	6d9c                	ld	a5,24(a1)
ffffffffc0203952:	c7ad                	beqz	a5,ffffffffc02039bc <dup_mmap+0x8c>
    assert(list_empty(&(to->mmap_list)));
ffffffffc0203954:	651c                	ld	a5,8(a0)

    // The caller holds from->mm_lock; to is private until fork succeeds.
    list_entry_t *list = &(from->mmap_list), *le = list;
ffffffffc0203956:	842e                	mv	s0,a1
    assert(list_empty(&(to->mmap_list)));
ffffffffc0203958:	02f50763          	beq	a0,a5,ffffffffc0203986 <dup_mmap+0x56>
ffffffffc020395c:	a045                	j	ffffffffc02039fc <dup_mmap+0xcc>
        if (newvma == NULL)
        {
            return -E_NO_MEM;
        }
        // Register first so exit_mmap can reclaim even a partial copy.
        insert_vma_struct(to, newvma);
ffffffffc020395e:	8526                	mv	a0,s1
        vma->vm_start = vm_start;
ffffffffc0203960:	0155b423          	sd	s5,8(a1) # 200008 <_binary_obj___user_matrix_out_size+0x1f3710>
        vma->vm_end = vm_end;
ffffffffc0203964:	0145b823          	sd	s4,16(a1)
        vma->vm_flags = vm_flags;
ffffffffc0203968:	0135ac23          	sw	s3,24(a1)
        insert_vma_struct(to, newvma);
ffffffffc020396c:	df3ff0ef          	jal	ra,ffffffffc020375e <insert_vma_struct>
        int ret = copy_range(to->pgdir, from->pgdir,
ffffffffc0203970:	ff043683          	ld	a3,-16(s0) # ff0 <_binary_obj___user_faultread_out_size-0x9140>
ffffffffc0203974:	fe843603          	ld	a2,-24(s0)
ffffffffc0203978:	01893583          	ld	a1,24(s2)
ffffffffc020397c:	6c88                	ld	a0,24(s1)
ffffffffc020397e:	4701                	li	a4,0
ffffffffc0203980:	9c9ff0ef          	jal	ra,ffffffffc0203348 <copy_range>
                             vma->vm_start, vma->vm_end, 0);
        if (ret != 0)
ffffffffc0203984:	e10d                	bnez	a0,ffffffffc02039a6 <dup_mmap+0x76>
ffffffffc0203986:	6400                	ld	s0,8(s0)
    while ((le = list_next(le)) != list)
ffffffffc0203988:	02890863          	beq	s2,s0,ffffffffc02039b8 <dup_mmap+0x88>
    struct vma_struct *vma = kmalloc(sizeof(struct vma_struct));
ffffffffc020398c:	03000513          	li	a0,48
            vma_create(vma->vm_start, vma->vm_end, vma->vm_flags);
ffffffffc0203990:	fe843a83          	ld	s5,-24(s0)
ffffffffc0203994:	ff043a03          	ld	s4,-16(s0)
ffffffffc0203998:	ff842983          	lw	s3,-8(s0)
    struct vma_struct *vma = kmalloc(sizeof(struct vma_struct));
ffffffffc020399c:	970fe0ef          	jal	ra,ffffffffc0201b0c <kmalloc>
ffffffffc02039a0:	85aa                	mv	a1,a0
    if (vma != NULL)
ffffffffc02039a2:	fd55                	bnez	a0,ffffffffc020395e <dup_mmap+0x2e>
            return -E_NO_MEM;
ffffffffc02039a4:	5571                	li	a0,-4
        {
            return ret;
        }
    }
    return 0;
}
ffffffffc02039a6:	70e2                	ld	ra,56(sp)
ffffffffc02039a8:	7442                	ld	s0,48(sp)
ffffffffc02039aa:	74a2                	ld	s1,40(sp)
ffffffffc02039ac:	7902                	ld	s2,32(sp)
ffffffffc02039ae:	69e2                	ld	s3,24(sp)
ffffffffc02039b0:	6a42                	ld	s4,16(sp)
ffffffffc02039b2:	6aa2                	ld	s5,8(sp)
ffffffffc02039b4:	6121                	addi	sp,sp,64
ffffffffc02039b6:	8082                	ret
    return 0;
ffffffffc02039b8:	4501                	li	a0,0
ffffffffc02039ba:	b7f5                	j	ffffffffc02039a6 <dup_mmap+0x76>
    assert(to->pgdir != NULL && from->pgdir != NULL);
ffffffffc02039bc:	00004697          	auipc	a3,0x4
ffffffffc02039c0:	a9c68693          	addi	a3,a3,-1380 # ffffffffc0207458 <default_pmm_manager+0x9e0>
ffffffffc02039c4:	00003617          	auipc	a2,0x3
ffffffffc02039c8:	d0460613          	addi	a2,a2,-764 # ffffffffc02066c8 <commands+0x5f0>
ffffffffc02039cc:	0d200593          	li	a1,210
ffffffffc02039d0:	00004517          	auipc	a0,0x4
ffffffffc02039d4:	9f050513          	addi	a0,a0,-1552 # ffffffffc02073c0 <default_pmm_manager+0x948>
ffffffffc02039d8:	a7dfc0ef          	jal	ra,ffffffffc0200454 <__panic>
    assert(to != NULL && from != NULL && to != from);
ffffffffc02039dc:	00004697          	auipc	a3,0x4
ffffffffc02039e0:	95468693          	addi	a3,a3,-1708 # ffffffffc0207330 <default_pmm_manager+0x8b8>
ffffffffc02039e4:	00003617          	auipc	a2,0x3
ffffffffc02039e8:	ce460613          	addi	a2,a2,-796 # ffffffffc02066c8 <commands+0x5f0>
ffffffffc02039ec:	0d100593          	li	a1,209
ffffffffc02039f0:	00004517          	auipc	a0,0x4
ffffffffc02039f4:	9d050513          	addi	a0,a0,-1584 # ffffffffc02073c0 <default_pmm_manager+0x948>
ffffffffc02039f8:	a5dfc0ef          	jal	ra,ffffffffc0200454 <__panic>
    assert(list_empty(&(to->mmap_list)));
ffffffffc02039fc:	00004697          	auipc	a3,0x4
ffffffffc0203a00:	a8c68693          	addi	a3,a3,-1396 # ffffffffc0207488 <default_pmm_manager+0xa10>
ffffffffc0203a04:	00003617          	auipc	a2,0x3
ffffffffc0203a08:	cc460613          	addi	a2,a2,-828 # ffffffffc02066c8 <commands+0x5f0>
ffffffffc0203a0c:	0d300593          	li	a1,211
ffffffffc0203a10:	00004517          	auipc	a0,0x4
ffffffffc0203a14:	9b050513          	addi	a0,a0,-1616 # ffffffffc02073c0 <default_pmm_manager+0x948>
ffffffffc0203a18:	a3dfc0ef          	jal	ra,ffffffffc0200454 <__panic>

ffffffffc0203a1c <exit_mmap>:

void exit_mmap(struct mm_struct *mm)
{
ffffffffc0203a1c:	1101                	addi	sp,sp,-32
ffffffffc0203a1e:	ec06                	sd	ra,24(sp)
ffffffffc0203a20:	e822                	sd	s0,16(sp)
ffffffffc0203a22:	e426                	sd	s1,8(sp)
ffffffffc0203a24:	e04a                	sd	s2,0(sp)
    assert(mm != NULL && mm_count(mm) == 0);
ffffffffc0203a26:	c531                	beqz	a0,ffffffffc0203a72 <exit_mmap+0x56>
ffffffffc0203a28:	591c                	lw	a5,48(a0)
ffffffffc0203a2a:	84aa                	mv	s1,a0
ffffffffc0203a2c:	e3b9                	bnez	a5,ffffffffc0203a72 <exit_mmap+0x56>
ffffffffc0203a2e:	6500                	ld	s0,8(a0)
    pde_t *pgdir = mm->pgdir;
ffffffffc0203a30:	01853903          	ld	s2,24(a0)
    list_entry_t *list = &(mm->mmap_list), *le = list;
    while ((le = list_next(le)) != list)
ffffffffc0203a34:	02850663          	beq	a0,s0,ffffffffc0203a60 <exit_mmap+0x44>
    {
        struct vma_struct *vma = le2vma(le, list_link);
        unmap_range(pgdir, vma->vm_start, vma->vm_end);
ffffffffc0203a38:	ff043603          	ld	a2,-16(s0)
ffffffffc0203a3c:	fe843583          	ld	a1,-24(s0)
ffffffffc0203a40:	854a                	mv	a0,s2
ffffffffc0203a42:	eccfe0ef          	jal	ra,ffffffffc020210e <unmap_range>
ffffffffc0203a46:	6400                	ld	s0,8(s0)
    while ((le = list_next(le)) != list)
ffffffffc0203a48:	fe8498e3          	bne	s1,s0,ffffffffc0203a38 <exit_mmap+0x1c>
ffffffffc0203a4c:	6400                	ld	s0,8(s0)
    }
    while ((le = list_next(le)) != list)
ffffffffc0203a4e:	00848c63          	beq	s1,s0,ffffffffc0203a66 <exit_mmap+0x4a>
    {
        struct vma_struct *vma = le2vma(le, list_link);
        exit_range(pgdir, vma->vm_start, vma->vm_end);
ffffffffc0203a52:	ff043603          	ld	a2,-16(s0)
ffffffffc0203a56:	fe843583          	ld	a1,-24(s0)
ffffffffc0203a5a:	854a                	mv	a0,s2
ffffffffc0203a5c:	ff8fe0ef          	jal	ra,ffffffffc0202254 <exit_range>
ffffffffc0203a60:	6400                	ld	s0,8(s0)
    while ((le = list_next(le)) != list)
ffffffffc0203a62:	fe8498e3          	bne	s1,s0,ffffffffc0203a52 <exit_mmap+0x36>
    }
}
ffffffffc0203a66:	60e2                	ld	ra,24(sp)
ffffffffc0203a68:	6442                	ld	s0,16(sp)
ffffffffc0203a6a:	64a2                	ld	s1,8(sp)
ffffffffc0203a6c:	6902                	ld	s2,0(sp)
ffffffffc0203a6e:	6105                	addi	sp,sp,32
ffffffffc0203a70:	8082                	ret
    assert(mm != NULL && mm_count(mm) == 0);
ffffffffc0203a72:	00004697          	auipc	a3,0x4
ffffffffc0203a76:	a3668693          	addi	a3,a3,-1482 # ffffffffc02074a8 <default_pmm_manager+0xa30>
ffffffffc0203a7a:	00003617          	auipc	a2,0x3
ffffffffc0203a7e:	c4e60613          	addi	a2,a2,-946 # ffffffffc02066c8 <commands+0x5f0>
ffffffffc0203a82:	0ee00593          	li	a1,238
ffffffffc0203a86:	00004517          	auipc	a0,0x4
ffffffffc0203a8a:	93a50513          	addi	a0,a0,-1734 # ffffffffc02073c0 <default_pmm_manager+0x948>
ffffffffc0203a8e:	9c7fc0ef          	jal	ra,ffffffffc0200454 <__panic>

ffffffffc0203a92 <vmm_init>:
}

// vmm_init - initialize virtual memory management
//          - now just call check_vmm to check correctness of vmm
void vmm_init(void)
{
ffffffffc0203a92:	7139                	addi	sp,sp,-64
    struct mm_struct *mm = kmalloc(sizeof(struct mm_struct));
ffffffffc0203a94:	04000513          	li	a0,64
{
ffffffffc0203a98:	fc06                	sd	ra,56(sp)
ffffffffc0203a9a:	f822                	sd	s0,48(sp)
ffffffffc0203a9c:	f426                	sd	s1,40(sp)
ffffffffc0203a9e:	f04a                	sd	s2,32(sp)
ffffffffc0203aa0:	ec4e                	sd	s3,24(sp)
ffffffffc0203aa2:	e852                	sd	s4,16(sp)
ffffffffc0203aa4:	e456                	sd	s5,8(sp)
    struct mm_struct *mm = kmalloc(sizeof(struct mm_struct));
ffffffffc0203aa6:	866fe0ef          	jal	ra,ffffffffc0201b0c <kmalloc>
    if (mm != NULL)
ffffffffc0203aaa:	2e050663          	beqz	a0,ffffffffc0203d96 <vmm_init+0x304>
ffffffffc0203aae:	84aa                	mv	s1,a0
    elm->prev = elm->next = elm;
ffffffffc0203ab0:	e508                	sd	a0,8(a0)
ffffffffc0203ab2:	e108                	sd	a0,0(a0)
        mm->mmap_cache = NULL;
ffffffffc0203ab4:	00053823          	sd	zero,16(a0)
        mm->pgdir = NULL;
ffffffffc0203ab8:	00053c23          	sd	zero,24(a0)
        mm->map_count = 0;
ffffffffc0203abc:	02052023          	sw	zero,32(a0)
        mm->sm_priv = NULL;
ffffffffc0203ac0:	02053423          	sd	zero,40(a0)
ffffffffc0203ac4:	02052823          	sw	zero,48(a0)
ffffffffc0203ac8:	02053c23          	sd	zero,56(a0)
ffffffffc0203acc:	03200413          	li	s0,50
ffffffffc0203ad0:	a811                	j	ffffffffc0203ae4 <vmm_init+0x52>
        vma->vm_start = vm_start;
ffffffffc0203ad2:	e500                	sd	s0,8(a0)
        vma->vm_end = vm_end;
ffffffffc0203ad4:	e91c                	sd	a5,16(a0)
        vma->vm_flags = vm_flags;
ffffffffc0203ad6:	00052c23          	sw	zero,24(a0)
    assert(mm != NULL);

    int step1 = 10, step2 = step1 * 10;

    int i;
    for (i = step1; i >= 1; i--)
ffffffffc0203ada:	146d                	addi	s0,s0,-5
    {
        struct vma_struct *vma = vma_create(i * 5, i * 5 + 2, 0);
        assert(vma != NULL);
        insert_vma_struct(mm, vma);
ffffffffc0203adc:	8526                	mv	a0,s1
ffffffffc0203ade:	c81ff0ef          	jal	ra,ffffffffc020375e <insert_vma_struct>
    for (i = step1; i >= 1; i--)
ffffffffc0203ae2:	c80d                	beqz	s0,ffffffffc0203b14 <vmm_init+0x82>
    struct vma_struct *vma = kmalloc(sizeof(struct vma_struct));
ffffffffc0203ae4:	03000513          	li	a0,48
ffffffffc0203ae8:	824fe0ef          	jal	ra,ffffffffc0201b0c <kmalloc>
ffffffffc0203aec:	85aa                	mv	a1,a0
ffffffffc0203aee:	00240793          	addi	a5,s0,2
    if (vma != NULL)
ffffffffc0203af2:	f165                	bnez	a0,ffffffffc0203ad2 <vmm_init+0x40>
        assert(vma != NULL);
ffffffffc0203af4:	00004697          	auipc	a3,0x4
ffffffffc0203af8:	b4c68693          	addi	a3,a3,-1204 # ffffffffc0207640 <default_pmm_manager+0xbc8>
ffffffffc0203afc:	00003617          	auipc	a2,0x3
ffffffffc0203b00:	bcc60613          	addi	a2,a2,-1076 # ffffffffc02066c8 <commands+0x5f0>
ffffffffc0203b04:	13200593          	li	a1,306
ffffffffc0203b08:	00004517          	auipc	a0,0x4
ffffffffc0203b0c:	8b850513          	addi	a0,a0,-1864 # ffffffffc02073c0 <default_pmm_manager+0x948>
ffffffffc0203b10:	945fc0ef          	jal	ra,ffffffffc0200454 <__panic>
ffffffffc0203b14:	03700413          	li	s0,55
    }

    for (i = step1 + 1; i <= step2; i++)
ffffffffc0203b18:	1f900913          	li	s2,505
ffffffffc0203b1c:	a819                	j	ffffffffc0203b32 <vmm_init+0xa0>
        vma->vm_start = vm_start;
ffffffffc0203b1e:	e500                	sd	s0,8(a0)
        vma->vm_end = vm_end;
ffffffffc0203b20:	e91c                	sd	a5,16(a0)
        vma->vm_flags = vm_flags;
ffffffffc0203b22:	00052c23          	sw	zero,24(a0)
    for (i = step1 + 1; i <= step2; i++)
ffffffffc0203b26:	0415                	addi	s0,s0,5
    {
        struct vma_struct *vma = vma_create(i * 5, i * 5 + 2, 0);
        assert(vma != NULL);
        insert_vma_struct(mm, vma);
ffffffffc0203b28:	8526                	mv	a0,s1
ffffffffc0203b2a:	c35ff0ef          	jal	ra,ffffffffc020375e <insert_vma_struct>
    for (i = step1 + 1; i <= step2; i++)
ffffffffc0203b2e:	03240a63          	beq	s0,s2,ffffffffc0203b62 <vmm_init+0xd0>
    struct vma_struct *vma = kmalloc(sizeof(struct vma_struct));
ffffffffc0203b32:	03000513          	li	a0,48
ffffffffc0203b36:	fd7fd0ef          	jal	ra,ffffffffc0201b0c <kmalloc>
ffffffffc0203b3a:	85aa                	mv	a1,a0
ffffffffc0203b3c:	00240793          	addi	a5,s0,2
    if (vma != NULL)
ffffffffc0203b40:	fd79                	bnez	a0,ffffffffc0203b1e <vmm_init+0x8c>
        assert(vma != NULL);
ffffffffc0203b42:	00004697          	auipc	a3,0x4
ffffffffc0203b46:	afe68693          	addi	a3,a3,-1282 # ffffffffc0207640 <default_pmm_manager+0xbc8>
ffffffffc0203b4a:	00003617          	auipc	a2,0x3
ffffffffc0203b4e:	b7e60613          	addi	a2,a2,-1154 # ffffffffc02066c8 <commands+0x5f0>
ffffffffc0203b52:	13900593          	li	a1,313
ffffffffc0203b56:	00004517          	auipc	a0,0x4
ffffffffc0203b5a:	86a50513          	addi	a0,a0,-1942 # ffffffffc02073c0 <default_pmm_manager+0x948>
ffffffffc0203b5e:	8f7fc0ef          	jal	ra,ffffffffc0200454 <__panic>
    return listelm->next;
ffffffffc0203b62:	649c                	ld	a5,8(s1)
ffffffffc0203b64:	471d                	li	a4,7
    }

    list_entry_t *le = list_next(&(mm->mmap_list));

    for (i = 1; i <= step2; i++)
ffffffffc0203b66:	1fb00593          	li	a1,507
    {
        assert(le != &(mm->mmap_list));
ffffffffc0203b6a:	16f48663          	beq	s1,a5,ffffffffc0203cd6 <vmm_init+0x244>
        struct vma_struct *mmap = le2vma(le, list_link);
        assert(mmap->vm_start == i * 5 && mmap->vm_end == i * 5 + 2);
ffffffffc0203b6e:	fe87b603          	ld	a2,-24(a5) # ffffffffffffefe8 <end+0x3fd1ed68>
ffffffffc0203b72:	ffe70693          	addi	a3,a4,-2
ffffffffc0203b76:	10d61063          	bne	a2,a3,ffffffffc0203c76 <vmm_init+0x1e4>
ffffffffc0203b7a:	ff07b683          	ld	a3,-16(a5)
ffffffffc0203b7e:	0ed71c63          	bne	a4,a3,ffffffffc0203c76 <vmm_init+0x1e4>
    for (i = 1; i <= step2; i++)
ffffffffc0203b82:	0715                	addi	a4,a4,5
ffffffffc0203b84:	679c                	ld	a5,8(a5)
ffffffffc0203b86:	feb712e3          	bne	a4,a1,ffffffffc0203b6a <vmm_init+0xd8>
ffffffffc0203b8a:	4a1d                	li	s4,7
ffffffffc0203b8c:	4415                	li	s0,5
        le = list_next(le);
    }

    for (i = 5; i <= 5 * step2; i += 5)
ffffffffc0203b8e:	1f900a93          	li	s5,505
    {
        struct vma_struct *vma1 = find_vma(mm, i);
ffffffffc0203b92:	85a2                	mv	a1,s0
ffffffffc0203b94:	8526                	mv	a0,s1
ffffffffc0203b96:	b89ff0ef          	jal	ra,ffffffffc020371e <find_vma>
ffffffffc0203b9a:	892a                	mv	s2,a0
        assert(vma1 != NULL);
ffffffffc0203b9c:	16050d63          	beqz	a0,ffffffffc0203d16 <vmm_init+0x284>
        struct vma_struct *vma2 = find_vma(mm, i + 1);
ffffffffc0203ba0:	00140593          	addi	a1,s0,1
ffffffffc0203ba4:	8526                	mv	a0,s1
ffffffffc0203ba6:	b79ff0ef          	jal	ra,ffffffffc020371e <find_vma>
ffffffffc0203baa:	89aa                	mv	s3,a0
        assert(vma2 != NULL);
ffffffffc0203bac:	14050563          	beqz	a0,ffffffffc0203cf6 <vmm_init+0x264>
        struct vma_struct *vma3 = find_vma(mm, i + 2);
ffffffffc0203bb0:	85d2                	mv	a1,s4
ffffffffc0203bb2:	8526                	mv	a0,s1
ffffffffc0203bb4:	b6bff0ef          	jal	ra,ffffffffc020371e <find_vma>
        assert(vma3 == NULL);
ffffffffc0203bb8:	16051f63          	bnez	a0,ffffffffc0203d36 <vmm_init+0x2a4>
        struct vma_struct *vma4 = find_vma(mm, i + 3);
ffffffffc0203bbc:	00340593          	addi	a1,s0,3
ffffffffc0203bc0:	8526                	mv	a0,s1
ffffffffc0203bc2:	b5dff0ef          	jal	ra,ffffffffc020371e <find_vma>
        assert(vma4 == NULL);
ffffffffc0203bc6:	1a051863          	bnez	a0,ffffffffc0203d76 <vmm_init+0x2e4>
        struct vma_struct *vma5 = find_vma(mm, i + 4);
ffffffffc0203bca:	00440593          	addi	a1,s0,4
ffffffffc0203bce:	8526                	mv	a0,s1
ffffffffc0203bd0:	b4fff0ef          	jal	ra,ffffffffc020371e <find_vma>
        assert(vma5 == NULL);
ffffffffc0203bd4:	18051163          	bnez	a0,ffffffffc0203d56 <vmm_init+0x2c4>

        assert(vma1->vm_start == i && vma1->vm_end == i + 2);
ffffffffc0203bd8:	00893783          	ld	a5,8(s2)
ffffffffc0203bdc:	0a879d63          	bne	a5,s0,ffffffffc0203c96 <vmm_init+0x204>
ffffffffc0203be0:	01093783          	ld	a5,16(s2)
ffffffffc0203be4:	0b479963          	bne	a5,s4,ffffffffc0203c96 <vmm_init+0x204>
        assert(vma2->vm_start == i && vma2->vm_end == i + 2);
ffffffffc0203be8:	0089b783          	ld	a5,8(s3)
ffffffffc0203bec:	0c879563          	bne	a5,s0,ffffffffc0203cb6 <vmm_init+0x224>
ffffffffc0203bf0:	0109b783          	ld	a5,16(s3)
ffffffffc0203bf4:	0d479163          	bne	a5,s4,ffffffffc0203cb6 <vmm_init+0x224>
    for (i = 5; i <= 5 * step2; i += 5)
ffffffffc0203bf8:	0415                	addi	s0,s0,5
ffffffffc0203bfa:	0a15                	addi	s4,s4,5
ffffffffc0203bfc:	f9541be3          	bne	s0,s5,ffffffffc0203b92 <vmm_init+0x100>
ffffffffc0203c00:	4411                	li	s0,4
    }

    for (i = 4; i >= 0; i--)
ffffffffc0203c02:	597d                	li	s2,-1
    {
        struct vma_struct *vma_below_5 = find_vma(mm, i);
ffffffffc0203c04:	85a2                	mv	a1,s0
ffffffffc0203c06:	8526                	mv	a0,s1
ffffffffc0203c08:	b17ff0ef          	jal	ra,ffffffffc020371e <find_vma>
ffffffffc0203c0c:	0004059b          	sext.w	a1,s0
        if (vma_below_5 != NULL)
ffffffffc0203c10:	c90d                	beqz	a0,ffffffffc0203c42 <vmm_init+0x1b0>
        {
            cprintf("vma_below_5: i %x, start %x, end %x\n", i, vma_below_5->vm_start, vma_below_5->vm_end);
ffffffffc0203c12:	6914                	ld	a3,16(a0)
ffffffffc0203c14:	6510                	ld	a2,8(a0)
ffffffffc0203c16:	00004517          	auipc	a0,0x4
ffffffffc0203c1a:	9b250513          	addi	a0,a0,-1614 # ffffffffc02075c8 <default_pmm_manager+0xb50>
ffffffffc0203c1e:	d7afc0ef          	jal	ra,ffffffffc0200198 <cprintf>
        }
        assert(vma_below_5 == NULL);
ffffffffc0203c22:	00004697          	auipc	a3,0x4
ffffffffc0203c26:	9ce68693          	addi	a3,a3,-1586 # ffffffffc02075f0 <default_pmm_manager+0xb78>
ffffffffc0203c2a:	00003617          	auipc	a2,0x3
ffffffffc0203c2e:	a9e60613          	addi	a2,a2,-1378 # ffffffffc02066c8 <commands+0x5f0>
ffffffffc0203c32:	15f00593          	li	a1,351
ffffffffc0203c36:	00003517          	auipc	a0,0x3
ffffffffc0203c3a:	78a50513          	addi	a0,a0,1930 # ffffffffc02073c0 <default_pmm_manager+0x948>
ffffffffc0203c3e:	817fc0ef          	jal	ra,ffffffffc0200454 <__panic>
    for (i = 4; i >= 0; i--)
ffffffffc0203c42:	147d                	addi	s0,s0,-1
ffffffffc0203c44:	fd2410e3          	bne	s0,s2,ffffffffc0203c04 <vmm_init+0x172>
    }

    mm_destroy(mm);
ffffffffc0203c48:	8526                	mv	a0,s1
ffffffffc0203c4a:	be5ff0ef          	jal	ra,ffffffffc020382e <mm_destroy>

    cprintf("check_vma_struct() succeeded!\n");
ffffffffc0203c4e:	00004517          	auipc	a0,0x4
ffffffffc0203c52:	9ba50513          	addi	a0,a0,-1606 # ffffffffc0207608 <default_pmm_manager+0xb90>
ffffffffc0203c56:	d42fc0ef          	jal	ra,ffffffffc0200198 <cprintf>
}
ffffffffc0203c5a:	7442                	ld	s0,48(sp)
ffffffffc0203c5c:	70e2                	ld	ra,56(sp)
ffffffffc0203c5e:	74a2                	ld	s1,40(sp)
ffffffffc0203c60:	7902                	ld	s2,32(sp)
ffffffffc0203c62:	69e2                	ld	s3,24(sp)
ffffffffc0203c64:	6a42                	ld	s4,16(sp)
ffffffffc0203c66:	6aa2                	ld	s5,8(sp)
    cprintf("check_vmm() succeeded.\n");
ffffffffc0203c68:	00004517          	auipc	a0,0x4
ffffffffc0203c6c:	9c050513          	addi	a0,a0,-1600 # ffffffffc0207628 <default_pmm_manager+0xbb0>
}
ffffffffc0203c70:	6121                	addi	sp,sp,64
    cprintf("check_vmm() succeeded.\n");
ffffffffc0203c72:	d26fc06f          	j	ffffffffc0200198 <cprintf>
        assert(mmap->vm_start == i * 5 && mmap->vm_end == i * 5 + 2);
ffffffffc0203c76:	00004697          	auipc	a3,0x4
ffffffffc0203c7a:	86a68693          	addi	a3,a3,-1942 # ffffffffc02074e0 <default_pmm_manager+0xa68>
ffffffffc0203c7e:	00003617          	auipc	a2,0x3
ffffffffc0203c82:	a4a60613          	addi	a2,a2,-1462 # ffffffffc02066c8 <commands+0x5f0>
ffffffffc0203c86:	14300593          	li	a1,323
ffffffffc0203c8a:	00003517          	auipc	a0,0x3
ffffffffc0203c8e:	73650513          	addi	a0,a0,1846 # ffffffffc02073c0 <default_pmm_manager+0x948>
ffffffffc0203c92:	fc2fc0ef          	jal	ra,ffffffffc0200454 <__panic>
        assert(vma1->vm_start == i && vma1->vm_end == i + 2);
ffffffffc0203c96:	00004697          	auipc	a3,0x4
ffffffffc0203c9a:	8d268693          	addi	a3,a3,-1838 # ffffffffc0207568 <default_pmm_manager+0xaf0>
ffffffffc0203c9e:	00003617          	auipc	a2,0x3
ffffffffc0203ca2:	a2a60613          	addi	a2,a2,-1494 # ffffffffc02066c8 <commands+0x5f0>
ffffffffc0203ca6:	15400593          	li	a1,340
ffffffffc0203caa:	00003517          	auipc	a0,0x3
ffffffffc0203cae:	71650513          	addi	a0,a0,1814 # ffffffffc02073c0 <default_pmm_manager+0x948>
ffffffffc0203cb2:	fa2fc0ef          	jal	ra,ffffffffc0200454 <__panic>
        assert(vma2->vm_start == i && vma2->vm_end == i + 2);
ffffffffc0203cb6:	00004697          	auipc	a3,0x4
ffffffffc0203cba:	8e268693          	addi	a3,a3,-1822 # ffffffffc0207598 <default_pmm_manager+0xb20>
ffffffffc0203cbe:	00003617          	auipc	a2,0x3
ffffffffc0203cc2:	a0a60613          	addi	a2,a2,-1526 # ffffffffc02066c8 <commands+0x5f0>
ffffffffc0203cc6:	15500593          	li	a1,341
ffffffffc0203cca:	00003517          	auipc	a0,0x3
ffffffffc0203cce:	6f650513          	addi	a0,a0,1782 # ffffffffc02073c0 <default_pmm_manager+0x948>
ffffffffc0203cd2:	f82fc0ef          	jal	ra,ffffffffc0200454 <__panic>
        assert(le != &(mm->mmap_list));
ffffffffc0203cd6:	00003697          	auipc	a3,0x3
ffffffffc0203cda:	7f268693          	addi	a3,a3,2034 # ffffffffc02074c8 <default_pmm_manager+0xa50>
ffffffffc0203cde:	00003617          	auipc	a2,0x3
ffffffffc0203ce2:	9ea60613          	addi	a2,a2,-1558 # ffffffffc02066c8 <commands+0x5f0>
ffffffffc0203ce6:	14100593          	li	a1,321
ffffffffc0203cea:	00003517          	auipc	a0,0x3
ffffffffc0203cee:	6d650513          	addi	a0,a0,1750 # ffffffffc02073c0 <default_pmm_manager+0x948>
ffffffffc0203cf2:	f62fc0ef          	jal	ra,ffffffffc0200454 <__panic>
        assert(vma2 != NULL);
ffffffffc0203cf6:	00004697          	auipc	a3,0x4
ffffffffc0203cfa:	83268693          	addi	a3,a3,-1998 # ffffffffc0207528 <default_pmm_manager+0xab0>
ffffffffc0203cfe:	00003617          	auipc	a2,0x3
ffffffffc0203d02:	9ca60613          	addi	a2,a2,-1590 # ffffffffc02066c8 <commands+0x5f0>
ffffffffc0203d06:	14c00593          	li	a1,332
ffffffffc0203d0a:	00003517          	auipc	a0,0x3
ffffffffc0203d0e:	6b650513          	addi	a0,a0,1718 # ffffffffc02073c0 <default_pmm_manager+0x948>
ffffffffc0203d12:	f42fc0ef          	jal	ra,ffffffffc0200454 <__panic>
        assert(vma1 != NULL);
ffffffffc0203d16:	00004697          	auipc	a3,0x4
ffffffffc0203d1a:	80268693          	addi	a3,a3,-2046 # ffffffffc0207518 <default_pmm_manager+0xaa0>
ffffffffc0203d1e:	00003617          	auipc	a2,0x3
ffffffffc0203d22:	9aa60613          	addi	a2,a2,-1622 # ffffffffc02066c8 <commands+0x5f0>
ffffffffc0203d26:	14a00593          	li	a1,330
ffffffffc0203d2a:	00003517          	auipc	a0,0x3
ffffffffc0203d2e:	69650513          	addi	a0,a0,1686 # ffffffffc02073c0 <default_pmm_manager+0x948>
ffffffffc0203d32:	f22fc0ef          	jal	ra,ffffffffc0200454 <__panic>
        assert(vma3 == NULL);
ffffffffc0203d36:	00004697          	auipc	a3,0x4
ffffffffc0203d3a:	80268693          	addi	a3,a3,-2046 # ffffffffc0207538 <default_pmm_manager+0xac0>
ffffffffc0203d3e:	00003617          	auipc	a2,0x3
ffffffffc0203d42:	98a60613          	addi	a2,a2,-1654 # ffffffffc02066c8 <commands+0x5f0>
ffffffffc0203d46:	14e00593          	li	a1,334
ffffffffc0203d4a:	00003517          	auipc	a0,0x3
ffffffffc0203d4e:	67650513          	addi	a0,a0,1654 # ffffffffc02073c0 <default_pmm_manager+0x948>
ffffffffc0203d52:	f02fc0ef          	jal	ra,ffffffffc0200454 <__panic>
        assert(vma5 == NULL);
ffffffffc0203d56:	00004697          	auipc	a3,0x4
ffffffffc0203d5a:	80268693          	addi	a3,a3,-2046 # ffffffffc0207558 <default_pmm_manager+0xae0>
ffffffffc0203d5e:	00003617          	auipc	a2,0x3
ffffffffc0203d62:	96a60613          	addi	a2,a2,-1686 # ffffffffc02066c8 <commands+0x5f0>
ffffffffc0203d66:	15200593          	li	a1,338
ffffffffc0203d6a:	00003517          	auipc	a0,0x3
ffffffffc0203d6e:	65650513          	addi	a0,a0,1622 # ffffffffc02073c0 <default_pmm_manager+0x948>
ffffffffc0203d72:	ee2fc0ef          	jal	ra,ffffffffc0200454 <__panic>
        assert(vma4 == NULL);
ffffffffc0203d76:	00003697          	auipc	a3,0x3
ffffffffc0203d7a:	7d268693          	addi	a3,a3,2002 # ffffffffc0207548 <default_pmm_manager+0xad0>
ffffffffc0203d7e:	00003617          	auipc	a2,0x3
ffffffffc0203d82:	94a60613          	addi	a2,a2,-1718 # ffffffffc02066c8 <commands+0x5f0>
ffffffffc0203d86:	15000593          	li	a1,336
ffffffffc0203d8a:	00003517          	auipc	a0,0x3
ffffffffc0203d8e:	63650513          	addi	a0,a0,1590 # ffffffffc02073c0 <default_pmm_manager+0x948>
ffffffffc0203d92:	ec2fc0ef          	jal	ra,ffffffffc0200454 <__panic>
    assert(mm != NULL);
ffffffffc0203d96:	00003697          	auipc	a3,0x3
ffffffffc0203d9a:	6b268693          	addi	a3,a3,1714 # ffffffffc0207448 <default_pmm_manager+0x9d0>
ffffffffc0203d9e:	00003617          	auipc	a2,0x3
ffffffffc0203da2:	92a60613          	addi	a2,a2,-1750 # ffffffffc02066c8 <commands+0x5f0>
ffffffffc0203da6:	12a00593          	li	a1,298
ffffffffc0203daa:	00003517          	auipc	a0,0x3
ffffffffc0203dae:	61650513          	addi	a0,a0,1558 # ffffffffc02073c0 <default_pmm_manager+0x948>
ffffffffc0203db2:	ea2fc0ef          	jal	ra,ffffffffc0200454 <__panic>

ffffffffc0203db6 <user_mem_check>:
}
bool user_mem_check(struct mm_struct *mm, uintptr_t addr, size_t len, bool write)
{
ffffffffc0203db6:	7179                	addi	sp,sp,-48
ffffffffc0203db8:	f022                	sd	s0,32(sp)
ffffffffc0203dba:	f406                	sd	ra,40(sp)
ffffffffc0203dbc:	ec26                	sd	s1,24(sp)
ffffffffc0203dbe:	e84a                	sd	s2,16(sp)
ffffffffc0203dc0:	e44e                	sd	s3,8(sp)
ffffffffc0203dc2:	e052                	sd	s4,0(sp)
ffffffffc0203dc4:	842e                	mv	s0,a1
    if (mm != NULL)
ffffffffc0203dc6:	c135                	beqz	a0,ffffffffc0203e2a <user_mem_check+0x74>
    {
        if (!USER_ACCESS(addr, addr + len))
ffffffffc0203dc8:	002007b7          	lui	a5,0x200
ffffffffc0203dcc:	04f5e663          	bltu	a1,a5,ffffffffc0203e18 <user_mem_check+0x62>
ffffffffc0203dd0:	00c584b3          	add	s1,a1,a2
ffffffffc0203dd4:	0495f263          	bgeu	a1,s1,ffffffffc0203e18 <user_mem_check+0x62>
ffffffffc0203dd8:	4785                	li	a5,1
ffffffffc0203dda:	07fe                	slli	a5,a5,0x1f
ffffffffc0203ddc:	0297ee63          	bltu	a5,s1,ffffffffc0203e18 <user_mem_check+0x62>
ffffffffc0203de0:	892a                	mv	s2,a0
ffffffffc0203de2:	89b6                	mv	s3,a3
            {
                return 0;
            }
            if (write && (vma->vm_flags & VM_STACK))
            {
                if (start < vma->vm_start + PGSIZE)
ffffffffc0203de4:	6a05                	lui	s4,0x1
ffffffffc0203de6:	a821                	j	ffffffffc0203dfe <user_mem_check+0x48>
            if (!(vma->vm_flags & ((write) ? VM_WRITE : VM_READ)))
ffffffffc0203de8:	0027f693          	andi	a3,a5,2
                if (start < vma->vm_start + PGSIZE)
ffffffffc0203dec:	9752                	add	a4,a4,s4
            if (write && (vma->vm_flags & VM_STACK))
ffffffffc0203dee:	8ba1                	andi	a5,a5,8
            if (!(vma->vm_flags & ((write) ? VM_WRITE : VM_READ)))
ffffffffc0203df0:	c685                	beqz	a3,ffffffffc0203e18 <user_mem_check+0x62>
            if (write && (vma->vm_flags & VM_STACK))
ffffffffc0203df2:	c399                	beqz	a5,ffffffffc0203df8 <user_mem_check+0x42>
                if (start < vma->vm_start + PGSIZE)
ffffffffc0203df4:	02e46263          	bltu	s0,a4,ffffffffc0203e18 <user_mem_check+0x62>
                { // check stack start & size
                    return 0;
                }
            }
            start = vma->vm_end;
ffffffffc0203df8:	6900                	ld	s0,16(a0)
        while (start < end)
ffffffffc0203dfa:	04947663          	bgeu	s0,s1,ffffffffc0203e46 <user_mem_check+0x90>
            if ((vma = find_vma(mm, start)) == NULL || start < vma->vm_start)
ffffffffc0203dfe:	85a2                	mv	a1,s0
ffffffffc0203e00:	854a                	mv	a0,s2
ffffffffc0203e02:	91dff0ef          	jal	ra,ffffffffc020371e <find_vma>
ffffffffc0203e06:	c909                	beqz	a0,ffffffffc0203e18 <user_mem_check+0x62>
ffffffffc0203e08:	6518                	ld	a4,8(a0)
ffffffffc0203e0a:	00e46763          	bltu	s0,a4,ffffffffc0203e18 <user_mem_check+0x62>
            if (!(vma->vm_flags & ((write) ? VM_WRITE : VM_READ)))
ffffffffc0203e0e:	4d1c                	lw	a5,24(a0)
ffffffffc0203e10:	fc099ce3          	bnez	s3,ffffffffc0203de8 <user_mem_check+0x32>
ffffffffc0203e14:	8b85                	andi	a5,a5,1
ffffffffc0203e16:	f3ed                	bnez	a5,ffffffffc0203df8 <user_mem_check+0x42>
            return 0;
ffffffffc0203e18:	4501                	li	a0,0
        }
        return 1;
    }
    return KERN_ACCESS(addr, addr + len);
}
ffffffffc0203e1a:	70a2                	ld	ra,40(sp)
ffffffffc0203e1c:	7402                	ld	s0,32(sp)
ffffffffc0203e1e:	64e2                	ld	s1,24(sp)
ffffffffc0203e20:	6942                	ld	s2,16(sp)
ffffffffc0203e22:	69a2                	ld	s3,8(sp)
ffffffffc0203e24:	6a02                	ld	s4,0(sp)
ffffffffc0203e26:	6145                	addi	sp,sp,48
ffffffffc0203e28:	8082                	ret
    return KERN_ACCESS(addr, addr + len);
ffffffffc0203e2a:	c02007b7          	lui	a5,0xc0200
ffffffffc0203e2e:	4501                	li	a0,0
ffffffffc0203e30:	fef5e5e3          	bltu	a1,a5,ffffffffc0203e1a <user_mem_check+0x64>
ffffffffc0203e34:	962e                	add	a2,a2,a1
ffffffffc0203e36:	fec5f2e3          	bgeu	a1,a2,ffffffffc0203e1a <user_mem_check+0x64>
ffffffffc0203e3a:	c8000537          	lui	a0,0xc8000
ffffffffc0203e3e:	0505                	addi	a0,a0,1
ffffffffc0203e40:	00a63533          	sltu	a0,a2,a0
ffffffffc0203e44:	bfd9                	j	ffffffffc0203e1a <user_mem_check+0x64>
        return 1;
ffffffffc0203e46:	4505                	li	a0,1
ffffffffc0203e48:	bfc9                	j	ffffffffc0203e1a <user_mem_check+0x64>

ffffffffc0203e4a <copy_from_user>:
{
ffffffffc0203e4a:	1101                	addi	sp,sp,-32
ffffffffc0203e4c:	e822                	sd	s0,16(sp)
ffffffffc0203e4e:	e426                	sd	s1,8(sp)
ffffffffc0203e50:	8432                	mv	s0,a2
ffffffffc0203e52:	84b6                	mv	s1,a3
ffffffffc0203e54:	e04a                	sd	s2,0(sp)
    if (!user_mem_check(mm, (uintptr_t)src, len, writable))
ffffffffc0203e56:	86ba                	mv	a3,a4
{
ffffffffc0203e58:	892e                	mv	s2,a1
    if (!user_mem_check(mm, (uintptr_t)src, len, writable))
ffffffffc0203e5a:	8626                	mv	a2,s1
ffffffffc0203e5c:	85a2                	mv	a1,s0
{
ffffffffc0203e5e:	ec06                	sd	ra,24(sp)
    if (!user_mem_check(mm, (uintptr_t)src, len, writable))
ffffffffc0203e60:	f57ff0ef          	jal	ra,ffffffffc0203db6 <user_mem_check>
ffffffffc0203e64:	c519                	beqz	a0,ffffffffc0203e72 <copy_from_user+0x28>
    memcpy(dst, src, len);
ffffffffc0203e66:	8626                	mv	a2,s1
ffffffffc0203e68:	85a2                	mv	a1,s0
ffffffffc0203e6a:	854a                	mv	a0,s2
ffffffffc0203e6c:	7e7010ef          	jal	ra,ffffffffc0205e52 <memcpy>
    return 1;
ffffffffc0203e70:	4505                	li	a0,1
}
ffffffffc0203e72:	60e2                	ld	ra,24(sp)
ffffffffc0203e74:	6442                	ld	s0,16(sp)
ffffffffc0203e76:	64a2                	ld	s1,8(sp)
ffffffffc0203e78:	6902                	ld	s2,0(sp)
ffffffffc0203e7a:	6105                	addi	sp,sp,32
ffffffffc0203e7c:	8082                	ret

ffffffffc0203e7e <copy_to_user>:
{
ffffffffc0203e7e:	1101                	addi	sp,sp,-32
ffffffffc0203e80:	e822                	sd	s0,16(sp)
ffffffffc0203e82:	8436                	mv	s0,a3
ffffffffc0203e84:	e04a                	sd	s2,0(sp)
    if (!user_mem_check(mm, (uintptr_t)dst, len, 1))
ffffffffc0203e86:	4685                	li	a3,1
{
ffffffffc0203e88:	8932                	mv	s2,a2
    if (!user_mem_check(mm, (uintptr_t)dst, len, 1))
ffffffffc0203e8a:	8622                	mv	a2,s0
{
ffffffffc0203e8c:	e426                	sd	s1,8(sp)
ffffffffc0203e8e:	ec06                	sd	ra,24(sp)
ffffffffc0203e90:	84ae                	mv	s1,a1
    if (!user_mem_check(mm, (uintptr_t)dst, len, 1))
ffffffffc0203e92:	f25ff0ef          	jal	ra,ffffffffc0203db6 <user_mem_check>
ffffffffc0203e96:	c519                	beqz	a0,ffffffffc0203ea4 <copy_to_user+0x26>
    memcpy(dst, src, len);
ffffffffc0203e98:	8622                	mv	a2,s0
ffffffffc0203e9a:	85ca                	mv	a1,s2
ffffffffc0203e9c:	8526                	mv	a0,s1
ffffffffc0203e9e:	7b5010ef          	jal	ra,ffffffffc0205e52 <memcpy>
    return 1;
ffffffffc0203ea2:	4505                	li	a0,1
}
ffffffffc0203ea4:	60e2                	ld	ra,24(sp)
ffffffffc0203ea6:	6442                	ld	s0,16(sp)
ffffffffc0203ea8:	64a2                	ld	s1,8(sp)
ffffffffc0203eaa:	6902                	ld	s2,0(sp)
ffffffffc0203eac:	6105                	addi	sp,sp,32
ffffffffc0203eae:	8082                	ret

ffffffffc0203eb0 <kernel_thread_entry>:
.text
.globl kernel_thread_entry
kernel_thread_entry:        # void kernel_thread(void)
	move a0, s1
ffffffffc0203eb0:	8526                	mv	a0,s1
	jalr s0
ffffffffc0203eb2:	9402                	jalr	s0

	jal do_exit
ffffffffc0203eb4:	5de000ef          	jal	ra,ffffffffc0204492 <do_exit>

ffffffffc0203eb8 <alloc_proc>:

//lab6 function1-1 YOUR CODE update alloc_proc 
// 2513447
static struct proc_struct *
alloc_proc(void)
{
ffffffffc0203eb8:	1141                	addi	sp,sp,-16
    struct proc_struct *proc = kmalloc(sizeof(struct proc_struct));
ffffffffc0203eba:	15800513          	li	a0,344
{
ffffffffc0203ebe:	e022                	sd	s0,0(sp)
ffffffffc0203ec0:	e406                	sd	ra,8(sp)
    struct proc_struct *proc = kmalloc(sizeof(struct proc_struct));
ffffffffc0203ec2:	c4bfd0ef          	jal	ra,ffffffffc0201b0c <kmalloc>
ffffffffc0203ec6:	842a                	mv	s0,a0
    if (proc == NULL) {
ffffffffc0203ec8:	cd39                	beqz	a0,ffffffffc0203f26 <alloc_proc+0x6e>
        return NULL;
    }

    memset(proc, 0, sizeof(struct proc_struct));
ffffffffc0203eca:	15800613          	li	a2,344
ffffffffc0203ece:	4581                	li	a1,0
ffffffffc0203ed0:	771010ef          	jal	ra,ffffffffc0205e40 <memset>
    proc->state = PROC_UNINIT;
ffffffffc0203ed4:	57fd                	li	a5,-1
ffffffffc0203ed6:	1782                	slli	a5,a5,0x20
    list_init(&(proc->hash_link));

    proc->rq = NULL;
    list_init(&proc->run_link);
    proc->time_slice = 0;
    proc->estimated_burst = 1;
ffffffffc0203ed8:	4605                	li	a2,1
    proc->state = PROC_UNINIT;
ffffffffc0203eda:	e01c                	sd	a5,0(s0)
    list_init(&(proc->list_link));
ffffffffc0203edc:	0c840693          	addi	a3,s0,200
    list_init(&(proc->hash_link));
ffffffffc0203ee0:	0d840713          	addi	a4,s0,216
    list_init(&proc->run_link);
ffffffffc0203ee4:	11040793          	addi	a5,s0,272
    proc->enqueue_time = 0;
    skew_heap_init(&proc->lab6_run_pool);
    proc->lab6_stride = 0;
ffffffffc0203ee8:	02061593          	slli	a1,a2,0x20
    proc->pgdir = boot_pgdir_pa;
ffffffffc0203eec:	000dc517          	auipc	a0,0xdc
ffffffffc0203ef0:	33453503          	ld	a0,820(a0) # ffffffffc02e0220 <boot_pgdir_pa>
ffffffffc0203ef4:	f448                	sd	a0,168(s0)
    elm->prev = elm->next = elm;
ffffffffc0203ef6:	e874                	sd	a3,208(s0)
ffffffffc0203ef8:	e474                	sd	a3,200(s0)
ffffffffc0203efa:	f078                	sd	a4,224(s0)
ffffffffc0203efc:	ec78                	sd	a4,216(s0)
    proc->rq = NULL;
ffffffffc0203efe:	10043423          	sd	zero,264(s0)
ffffffffc0203f02:	10f43c23          	sd	a5,280(s0)
ffffffffc0203f06:	10f43823          	sd	a5,272(s0)
    proc->time_slice = 0;
ffffffffc0203f0a:	12042823          	sw	zero,304(s0)
    proc->estimated_burst = 1;
ffffffffc0203f0e:	12c42023          	sw	a2,288(s0)
    proc->enqueue_time = 0;
ffffffffc0203f12:	12043423          	sd	zero,296(s0)
     compare_f comp) __attribute__((always_inline));

static inline void
skew_heap_init(skew_heap_entry_t *a)
{
     a->left = a->right = a->parent = NULL;
ffffffffc0203f16:	12043c23          	sd	zero,312(s0)
ffffffffc0203f1a:	14043023          	sd	zero,320(s0)
ffffffffc0203f1e:	14043423          	sd	zero,328(s0)
    proc->lab6_stride = 0;
ffffffffc0203f22:	14b43823          	sd	a1,336(s0)
    proc->lab6_priority = 1;
    return proc;
}
ffffffffc0203f26:	60a2                	ld	ra,8(sp)
ffffffffc0203f28:	8522                	mv	a0,s0
ffffffffc0203f2a:	6402                	ld	s0,0(sp)
ffffffffc0203f2c:	0141                	addi	sp,sp,16
ffffffffc0203f2e:	8082                	ret

ffffffffc0203f30 <forkret>:
// NOTE: the addr of forkret is setted in copy_thread function
//       after switch_to, the current proc will execute here.
static void
forkret(void)
{
    forkrets(current->tf);
ffffffffc0203f30:	000dc797          	auipc	a5,0xdc
ffffffffc0203f34:	3207b783          	ld	a5,800(a5) # ffffffffc02e0250 <current>
ffffffffc0203f38:	73c8                	ld	a0,160(a5)
ffffffffc0203f3a:	f11fc06f          	j	ffffffffc0200e4a <forkrets>

ffffffffc0203f3e <put_pgdir>:
    return pa2page(PADDR(kva));
ffffffffc0203f3e:	6d14                	ld	a3,24(a0)
}

// put_pgdir - free the memory space of PDT
static void
put_pgdir(struct mm_struct *mm)
{
ffffffffc0203f40:	1141                	addi	sp,sp,-16
ffffffffc0203f42:	e406                	sd	ra,8(sp)
ffffffffc0203f44:	c02007b7          	lui	a5,0xc0200
ffffffffc0203f48:	02f6ee63          	bltu	a3,a5,ffffffffc0203f84 <put_pgdir+0x46>
ffffffffc0203f4c:	000dc517          	auipc	a0,0xdc
ffffffffc0203f50:	2fc53503          	ld	a0,764(a0) # ffffffffc02e0248 <va_pa_offset>
ffffffffc0203f54:	8e89                	sub	a3,a3,a0
    if (PPN(pa) >= npage)
ffffffffc0203f56:	82b1                	srli	a3,a3,0xc
ffffffffc0203f58:	000dc797          	auipc	a5,0xdc
ffffffffc0203f5c:	2d87b783          	ld	a5,728(a5) # ffffffffc02e0230 <npage>
ffffffffc0203f60:	02f6fe63          	bgeu	a3,a5,ffffffffc0203f9c <put_pgdir+0x5e>
    return &pages[PPN(pa) - nbase];
ffffffffc0203f64:	00004517          	auipc	a0,0x4
ffffffffc0203f68:	78453503          	ld	a0,1924(a0) # ffffffffc02086e8 <nbase>
    free_page(kva2page(mm->pgdir));
}
ffffffffc0203f6c:	60a2                	ld	ra,8(sp)
ffffffffc0203f6e:	8e89                	sub	a3,a3,a0
ffffffffc0203f70:	069a                	slli	a3,a3,0x6
    free_page(kva2page(mm->pgdir));
ffffffffc0203f72:	000dc517          	auipc	a0,0xdc
ffffffffc0203f76:	2c653503          	ld	a0,710(a0) # ffffffffc02e0238 <pages>
ffffffffc0203f7a:	4585                	li	a1,1
ffffffffc0203f7c:	9536                	add	a0,a0,a3
}
ffffffffc0203f7e:	0141                	addi	sp,sp,16
    free_page(kva2page(mm->pgdir));
ffffffffc0203f80:	e99fd06f          	j	ffffffffc0201e18 <free_pages>
    return pa2page(PADDR(kva));
ffffffffc0203f84:	00003617          	auipc	a2,0x3
ffffffffc0203f88:	bd460613          	addi	a2,a2,-1068 # ffffffffc0206b58 <default_pmm_manager+0xe0>
ffffffffc0203f8c:	07700593          	li	a1,119
ffffffffc0203f90:	00003517          	auipc	a0,0x3
ffffffffc0203f94:	b4850513          	addi	a0,a0,-1208 # ffffffffc0206ad8 <default_pmm_manager+0x60>
ffffffffc0203f98:	cbcfc0ef          	jal	ra,ffffffffc0200454 <__panic>
        panic("pa2page called with invalid pa");
ffffffffc0203f9c:	00003617          	auipc	a2,0x3
ffffffffc0203fa0:	be460613          	addi	a2,a2,-1052 # ffffffffc0206b80 <default_pmm_manager+0x108>
ffffffffc0203fa4:	06900593          	li	a1,105
ffffffffc0203fa8:	00003517          	auipc	a0,0x3
ffffffffc0203fac:	b3050513          	addi	a0,a0,-1232 # ffffffffc0206ad8 <default_pmm_manager+0x60>
ffffffffc0203fb0:	ca4fc0ef          	jal	ra,ffffffffc0200454 <__panic>

ffffffffc0203fb4 <do_fork>:
}

//lab5 function3 2513907
int
do_fork(uint32_t clone_flags, uintptr_t stack, struct trapframe *tf)
{
ffffffffc0203fb4:	7119                	addi	sp,sp,-128
ffffffffc0203fb6:	ecce                	sd	s3,88(sp)
    int ret = -E_NO_FREE_PROC;
    struct proc_struct *proc;
    bool intr_flag;

    if (nr_process >= MAX_PROCESS)
ffffffffc0203fb8:	000dc997          	auipc	s3,0xdc
ffffffffc0203fbc:	2b098993          	addi	s3,s3,688 # ffffffffc02e0268 <nr_process>
ffffffffc0203fc0:	0009a703          	lw	a4,0(s3)
{
ffffffffc0203fc4:	fc86                	sd	ra,120(sp)
ffffffffc0203fc6:	f8a2                	sd	s0,112(sp)
ffffffffc0203fc8:	f4a6                	sd	s1,104(sp)
ffffffffc0203fca:	f0ca                	sd	s2,96(sp)
ffffffffc0203fcc:	e8d2                	sd	s4,80(sp)
ffffffffc0203fce:	e4d6                	sd	s5,72(sp)
ffffffffc0203fd0:	e0da                	sd	s6,64(sp)
ffffffffc0203fd2:	fc5e                	sd	s7,56(sp)
ffffffffc0203fd4:	f862                	sd	s8,48(sp)
ffffffffc0203fd6:	f466                	sd	s9,40(sp)
ffffffffc0203fd8:	f06a                	sd	s10,32(sp)
ffffffffc0203fda:	ec6e                	sd	s11,24(sp)
    if (nr_process >= MAX_PROCESS)
ffffffffc0203fdc:	6785                	lui	a5,0x1
ffffffffc0203fde:	3af75263          	bge	a4,a5,ffffffffc0204382 <do_fork+0x3ce>
ffffffffc0203fe2:	842a                	mv	s0,a0
ffffffffc0203fe4:	892e                	mv	s2,a1
ffffffffc0203fe6:	84b2                	mv	s1,a2
    {
        return ret;
    }
    if ((proc = alloc_proc()) == NULL)
ffffffffc0203fe8:	ed1ff0ef          	jal	ra,ffffffffc0203eb8 <alloc_proc>
ffffffffc0203fec:	8aaa                	mv	s5,a0
ffffffffc0203fee:	3a050163          	beqz	a0,ffffffffc0204390 <do_fork+0x3dc>
    {
        return -E_NO_MEM;
    }
    proc->parent = current;
ffffffffc0203ff2:	000dcb97          	auipc	s7,0xdc
ffffffffc0203ff6:	25eb8b93          	addi	s7,s7,606 # ffffffffc02e0250 <current>
ffffffffc0203ffa:	000bb783          	ld	a5,0(s7)
    proc->estimated_burst = current->estimated_burst;
ffffffffc0203ffe:	1207a603          	lw	a2,288(a5) # 1120 <_binary_obj___user_faultread_out_size-0x9010>
    proc->lab6_priority = current->lab6_priority;
ffffffffc0204002:	1547a683          	lw	a3,340(a5)
    assert(current->wait_state == 0);
ffffffffc0204006:	0ec7a703          	lw	a4,236(a5)
    proc->parent = current;
ffffffffc020400a:	f11c                	sd	a5,32(a0)
    proc->estimated_burst = current->estimated_burst;
ffffffffc020400c:	12c52023          	sw	a2,288(a0)
    proc->lab6_priority = current->lab6_priority;
ffffffffc0204010:	14d52a23          	sw	a3,340(a0)
    assert(current->wait_state == 0);
ffffffffc0204014:	3a071663          	bnez	a4,ffffffffc02043c0 <do_fork+0x40c>
    struct Page *page = alloc_pages(KSTACKPAGE);
ffffffffc0204018:	4509                	li	a0,2
ffffffffc020401a:	dc1fd0ef          	jal	ra,ffffffffc0201dda <alloc_pages>
    if (page != NULL)
ffffffffc020401e:	34050b63          	beqz	a0,ffffffffc0204374 <do_fork+0x3c0>
    return page - pages + nbase;
ffffffffc0204022:	000dcc17          	auipc	s8,0xdc
ffffffffc0204026:	216c0c13          	addi	s8,s8,534 # ffffffffc02e0238 <pages>
ffffffffc020402a:	000c3683          	ld	a3,0(s8)
ffffffffc020402e:	00004a17          	auipc	s4,0x4
ffffffffc0204032:	6baa0a13          	addi	s4,s4,1722 # ffffffffc02086e8 <nbase>
ffffffffc0204036:	000a3703          	ld	a4,0(s4)
ffffffffc020403a:	40d506b3          	sub	a3,a0,a3
    return KADDR(page2pa(page));
ffffffffc020403e:	000dcc97          	auipc	s9,0xdc
ffffffffc0204042:	1f2c8c93          	addi	s9,s9,498 # ffffffffc02e0230 <npage>
    return page - pages + nbase;
ffffffffc0204046:	8699                	srai	a3,a3,0x6
    return KADDR(page2pa(page));
ffffffffc0204048:	5b7d                	li	s6,-1
ffffffffc020404a:	000cb783          	ld	a5,0(s9)
    return page - pages + nbase;
ffffffffc020404e:	96ba                	add	a3,a3,a4
    return KADDR(page2pa(page));
ffffffffc0204050:	00cb5b13          	srli	s6,s6,0xc
ffffffffc0204054:	0166f633          	and	a2,a3,s6
    return page2ppn(page) << PGSHIFT;
ffffffffc0204058:	06b2                	slli	a3,a3,0xc
    return KADDR(page2pa(page));
ffffffffc020405a:	34f67763          	bgeu	a2,a5,ffffffffc02043a8 <do_fork+0x3f4>
    struct mm_struct *mm, *oldmm = current->mm;
ffffffffc020405e:	000bb603          	ld	a2,0(s7)
ffffffffc0204062:	000dcd97          	auipc	s11,0xdc
ffffffffc0204066:	1e6d8d93          	addi	s11,s11,486 # ffffffffc02e0248 <va_pa_offset>
ffffffffc020406a:	000db783          	ld	a5,0(s11)
ffffffffc020406e:	02863d03          	ld	s10,40(a2)
ffffffffc0204072:	96be                	add	a3,a3,a5
        proc->kstack = (uintptr_t)page2kva(page);
ffffffffc0204074:	00dab823          	sd	a3,16(s5)
    if (oldmm == NULL)
ffffffffc0204078:	2a0d0d63          	beqz	s10,ffffffffc0204332 <do_fork+0x37e>
    if (clone_flags & CLONE_VM)
ffffffffc020407c:	10047413          	andi	s0,s0,256
ffffffffc0204080:	14040f63          	beqz	s0,ffffffffc02041de <do_fork+0x22a>
}

static inline int
mm_count_inc(struct mm_struct *mm)
{
    mm->mm_count += 1;
ffffffffc0204084:	030d2703          	lw	a4,48(s10)
    proc->pgdir = PADDR(mm->pgdir);
ffffffffc0204088:	018d3783          	ld	a5,24(s10)
ffffffffc020408c:	c02006b7          	lui	a3,0xc0200
ffffffffc0204090:	2705                	addiw	a4,a4,1
ffffffffc0204092:	02ed2823          	sw	a4,48(s10)
    proc->mm = mm;
ffffffffc0204096:	03aab423          	sd	s10,40(s5)
    proc->pgdir = PADDR(mm->pgdir);
ffffffffc020409a:	34d7e363          	bltu	a5,a3,ffffffffc02043e0 <do_fork+0x42c>
ffffffffc020409e:	000db703          	ld	a4,0(s11)
    proc->tf = (struct trapframe *)(proc->kstack + KSTACKSIZE) - 1;
ffffffffc02040a2:	010ab683          	ld	a3,16(s5)
    proc->pgdir = PADDR(mm->pgdir);
ffffffffc02040a6:	8f99                	sub	a5,a5,a4
ffffffffc02040a8:	0afab423          	sd	a5,168(s5)
    proc->tf = (struct trapframe *)(proc->kstack + KSTACKSIZE) - 1;
ffffffffc02040ac:	6789                	lui	a5,0x2
ffffffffc02040ae:	ee078793          	addi	a5,a5,-288 # 1ee0 <_binary_obj___user_faultread_out_size-0x8250>
ffffffffc02040b2:	96be                	add	a3,a3,a5
ffffffffc02040b4:	0adab023          	sd	a3,160(s5)
    *(proc->tf) = *tf;
ffffffffc02040b8:	87a6                	mv	a5,s1
ffffffffc02040ba:	8736                	mv	a4,a3
ffffffffc02040bc:	12048893          	addi	a7,s1,288
ffffffffc02040c0:	0007b803          	ld	a6,0(a5)
ffffffffc02040c4:	6788                	ld	a0,8(a5)
ffffffffc02040c6:	6b8c                	ld	a1,16(a5)
ffffffffc02040c8:	6f90                	ld	a2,24(a5)
ffffffffc02040ca:	01073023          	sd	a6,0(a4)
ffffffffc02040ce:	e708                	sd	a0,8(a4)
ffffffffc02040d0:	eb0c                	sd	a1,16(a4)
ffffffffc02040d2:	ef10                	sd	a2,24(a4)
ffffffffc02040d4:	02078793          	addi	a5,a5,32
ffffffffc02040d8:	02070713          	addi	a4,a4,32
ffffffffc02040dc:	ff1792e3          	bne	a5,a7,ffffffffc02040c0 <do_fork+0x10c>
    proc->tf->gpr.a0 = 0;
ffffffffc02040e0:	0406b823          	sd	zero,80(a3) # ffffffffc0200050 <kern_init+0x6>
    if (esp != 0)
ffffffffc02040e4:	18091963          	bnez	s2,ffffffffc0204276 <do_fork+0x2c2>
    else if (tf->status & SSTATUS_SPP)
ffffffffc02040e8:	1004b783          	ld	a5,256(s1)
ffffffffc02040ec:	1007f793          	andi	a5,a5,256
ffffffffc02040f0:	c391                	beqz	a5,ffffffffc02040f4 <do_fork+0x140>
        proc->tf->gpr.sp = (uintptr_t)proc->tf;
ffffffffc02040f2:	ea94                	sd	a3,16(a3)
    proc->context.ra = (uintptr_t)forkret;
ffffffffc02040f4:	00000797          	auipc	a5,0x0
ffffffffc02040f8:	e3c78793          	addi	a5,a5,-452 # ffffffffc0203f30 <forkret>
ffffffffc02040fc:	02fab823          	sd	a5,48(s5)
    proc->context.sp = (uintptr_t)(proc->tf);
ffffffffc0204100:	02dabc23          	sd	a3,56(s5)
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0204104:	100027f3          	csrr	a5,sstatus
ffffffffc0204108:	8b89                	andi	a5,a5,2
ffffffffc020410a:	1c079563          	bnez	a5,ffffffffc02042d4 <do_fork+0x320>
    copy_thread(proc, stack, tf);

    local_intr_save(intr_flag);
    {
        // lock_mm may have scheduled another process during preparation.
        if (nr_process >= MAX_PROCESS)
ffffffffc020410e:	0009a703          	lw	a4,0(s3)
ffffffffc0204112:	6785                	lui	a5,0x1
    return 0;
ffffffffc0204114:	4481                	li	s1,0
ffffffffc0204116:	1cf75963          	bge	a4,a5,ffffffffc02042e8 <do_fork+0x334>
    if (++last_pid >= MAX_PID)
ffffffffc020411a:	000d8817          	auipc	a6,0xd8
ffffffffc020411e:	c6e80813          	addi	a6,a6,-914 # ffffffffc02dbd88 <last_pid.1>
ffffffffc0204122:	00082783          	lw	a5,0(a6)
ffffffffc0204126:	6709                	lui	a4,0x2
ffffffffc0204128:	0017851b          	addiw	a0,a5,1
ffffffffc020412c:	00a82023          	sw	a0,0(a6)
ffffffffc0204130:	14e55663          	bge	a0,a4,ffffffffc020427c <do_fork+0x2c8>
    if (last_pid >= next_safe)
ffffffffc0204134:	000d8317          	auipc	t1,0xd8
ffffffffc0204138:	c5830313          	addi	t1,t1,-936 # ffffffffc02dbd8c <next_safe.0>
ffffffffc020413c:	00032783          	lw	a5,0(t1)
ffffffffc0204140:	000dc417          	auipc	s0,0xdc
ffffffffc0204144:	07840413          	addi	s0,s0,120 # ffffffffc02e01b8 <proc_list>
ffffffffc0204148:	14f55263          	bge	a0,a5,ffffffffc020428c <do_fork+0x2d8>
        {
            local_intr_restore(intr_flag);
            ret = -E_NO_FREE_PROC;
            goto bad_mm;
        }
        proc->pid = get_pid();
ffffffffc020414c:	00aaa223          	sw	a0,4(s5)
    list_add(hash_list + pid_hashfn(proc->pid), &(proc->hash_link));
ffffffffc0204150:	45a9                	li	a1,10
ffffffffc0204152:	2501                	sext.w	a0,a0
ffffffffc0204154:	047010ef          	jal	ra,ffffffffc020599a <hash32>
ffffffffc0204158:	02051793          	slli	a5,a0,0x20
ffffffffc020415c:	01c7d513          	srli	a0,a5,0x1c
ffffffffc0204160:	000d8797          	auipc	a5,0xd8
ffffffffc0204164:	04878793          	addi	a5,a5,72 # ffffffffc02dc1a8 <hash_list>
ffffffffc0204168:	953e                	add	a0,a0,a5
    __list_add(elm, listelm, listelm->next);
ffffffffc020416a:	650c                	ld	a1,8(a0)
    if ((proc->optr = proc->parent->cptr) != NULL)
ffffffffc020416c:	020ab683          	ld	a3,32(s5)
    list_add(hash_list + pid_hashfn(proc->pid), &(proc->hash_link));
ffffffffc0204170:	0d8a8793          	addi	a5,s5,216
    prev->next = next->prev = elm;
ffffffffc0204174:	e19c                	sd	a5,0(a1)
    __list_add(elm, listelm, listelm->next);
ffffffffc0204176:	6410                	ld	a2,8(s0)
    prev->next = next->prev = elm;
ffffffffc0204178:	e51c                	sd	a5,8(a0)
    if ((proc->optr = proc->parent->cptr) != NULL)
ffffffffc020417a:	7af8                	ld	a4,240(a3)
    list_add(&proc_list, &(proc->list_link));
ffffffffc020417c:	0c8a8793          	addi	a5,s5,200
    elm->next = next;
ffffffffc0204180:	0ebab023          	sd	a1,224(s5)
    elm->prev = prev;
ffffffffc0204184:	0caabc23          	sd	a0,216(s5)
    prev->next = next->prev = elm;
ffffffffc0204188:	e21c                	sd	a5,0(a2)
ffffffffc020418a:	e41c                	sd	a5,8(s0)
    elm->next = next;
ffffffffc020418c:	0ccab823          	sd	a2,208(s5)
    elm->prev = prev;
ffffffffc0204190:	0c8ab423          	sd	s0,200(s5)
    proc->yptr = NULL;
ffffffffc0204194:	0e0abc23          	sd	zero,248(s5)
    if ((proc->optr = proc->parent->cptr) != NULL)
ffffffffc0204198:	10eab023          	sd	a4,256(s5)
ffffffffc020419c:	c319                	beqz	a4,ffffffffc02041a2 <do_fork+0x1ee>
        proc->optr->yptr = proc;
ffffffffc020419e:	0f573c23          	sd	s5,248(a4) # 20f8 <_binary_obj___user_faultread_out_size-0x8038>
    nr_process++;
ffffffffc02041a2:	0009a783          	lw	a5,0(s3)
    proc->parent->cptr = proc;
ffffffffc02041a6:	0f56b823          	sd	s5,240(a3)
        hash_proc(proc);
        set_links(proc);
        ret = proc->pid;
ffffffffc02041aa:	004aa403          	lw	s0,4(s5)
    nr_process++;
ffffffffc02041ae:	2785                	addiw	a5,a5,1
ffffffffc02041b0:	00f9a023          	sw	a5,0(s3)
    if (flag)
ffffffffc02041b4:	1a049d63          	bnez	s1,ffffffffc020436e <do_fork+0x3ba>
    }
    local_intr_restore(intr_flag);
    wakeup_proc(proc);
ffffffffc02041b8:	8556                	mv	a0,s5
ffffffffc02041ba:	448010ef          	jal	ra,ffffffffc0205602 <wakeup_proc>
bad_kstack:
    put_kstack(proc);
bad_proc:
    kfree(proc);
    return ret;
}
ffffffffc02041be:	70e6                	ld	ra,120(sp)
ffffffffc02041c0:	8522                	mv	a0,s0
ffffffffc02041c2:	7446                	ld	s0,112(sp)
ffffffffc02041c4:	74a6                	ld	s1,104(sp)
ffffffffc02041c6:	7906                	ld	s2,96(sp)
ffffffffc02041c8:	69e6                	ld	s3,88(sp)
ffffffffc02041ca:	6a46                	ld	s4,80(sp)
ffffffffc02041cc:	6aa6                	ld	s5,72(sp)
ffffffffc02041ce:	6b06                	ld	s6,64(sp)
ffffffffc02041d0:	7be2                	ld	s7,56(sp)
ffffffffc02041d2:	7c42                	ld	s8,48(sp)
ffffffffc02041d4:	7ca2                	ld	s9,40(sp)
ffffffffc02041d6:	7d02                	ld	s10,32(sp)
ffffffffc02041d8:	6de2                	ld	s11,24(sp)
ffffffffc02041da:	6109                	addi	sp,sp,128
ffffffffc02041dc:	8082                	ret
ffffffffc02041de:	e43a                	sd	a4,8(sp)
        if ((mm = mm_create()) == NULL)
ffffffffc02041e0:	d0eff0ef          	jal	ra,ffffffffc02036ee <mm_create>
ffffffffc02041e4:	8baa                	mv	s7,a0
ffffffffc02041e6:	1a050f63          	beqz	a0,ffffffffc02043a4 <do_fork+0x3f0>
    if ((page = alloc_page()) == NULL)
ffffffffc02041ea:	4505                	li	a0,1
ffffffffc02041ec:	beffd0ef          	jal	ra,ffffffffc0201dda <alloc_pages>
ffffffffc02041f0:	1a050563          	beqz	a0,ffffffffc020439a <do_fork+0x3e6>
    return page - pages + nbase;
ffffffffc02041f4:	000c3683          	ld	a3,0(s8)
ffffffffc02041f8:	6722                	ld	a4,8(sp)
    return KADDR(page2pa(page));
ffffffffc02041fa:	000cb783          	ld	a5,0(s9)
    return page - pages + nbase;
ffffffffc02041fe:	40d506b3          	sub	a3,a0,a3
ffffffffc0204202:	8699                	srai	a3,a3,0x6
ffffffffc0204204:	96ba                	add	a3,a3,a4
    return KADDR(page2pa(page));
ffffffffc0204206:	0166fb33          	and	s6,a3,s6
    return page2ppn(page) << PGSHIFT;
ffffffffc020420a:	06b2                	slli	a3,a3,0xc
    return KADDR(page2pa(page));
ffffffffc020420c:	18fb7e63          	bgeu	s6,a5,ffffffffc02043a8 <do_fork+0x3f4>
ffffffffc0204210:	000db403          	ld	s0,0(s11)
    memcpy(pgdir, boot_pgdir_va, PGSIZE);
ffffffffc0204214:	6605                	lui	a2,0x1
ffffffffc0204216:	000dc597          	auipc	a1,0xdc
ffffffffc020421a:	0125b583          	ld	a1,18(a1) # ffffffffc02e0228 <boot_pgdir_va>
ffffffffc020421e:	9436                	add	s0,s0,a3
ffffffffc0204220:	8522                	mv	a0,s0
ffffffffc0204222:	431010ef          	jal	ra,ffffffffc0205e52 <memcpy>
static inline void
lock_mm(struct mm_struct *mm)
{
    if (mm != NULL)
    {
        lock(&(mm->mm_lock));
ffffffffc0204226:	038d0b13          	addi	s6,s10,56
    mm->pgdir = pgdir;
ffffffffc020422a:	008bbc23          	sd	s0,24(s7)
 * test_and_set_bit - Atomically set a bit and return its old value
 * @nr:     the bit to set
 * @addr:   the address to count from
 * */
static inline bool test_and_set_bit(int nr, volatile void *addr) {
    return __test_and_op_bit(or, __NOP, nr, ((volatile unsigned long *)addr));
ffffffffc020422e:	4785                	li	a5,1
ffffffffc0204230:	40fb37af          	amoor.d	a5,a5,(s6)
}

static inline void
lock(lock_t *lock)
{
    while (!try_lock(lock))
ffffffffc0204234:	8b85                	andi	a5,a5,1
ffffffffc0204236:	4405                	li	s0,1
ffffffffc0204238:	c799                	beqz	a5,ffffffffc0204246 <do_fork+0x292>
    {
        schedule();
ffffffffc020423a:	47a010ef          	jal	ra,ffffffffc02056b4 <schedule>
ffffffffc020423e:	408b37af          	amoor.d	a5,s0,(s6)
    while (!try_lock(lock))
ffffffffc0204242:	8b85                	andi	a5,a5,1
ffffffffc0204244:	fbfd                	bnez	a5,ffffffffc020423a <do_fork+0x286>
        ret = dup_mmap(mm, oldmm);
ffffffffc0204246:	85ea                	mv	a1,s10
ffffffffc0204248:	855e                	mv	a0,s7
ffffffffc020424a:	ee6ff0ef          	jal	ra,ffffffffc0203930 <dup_mmap>
ffffffffc020424e:	842a                	mv	s0,a0
 * test_and_clear_bit - Atomically clear a bit and return its old value
 * @nr:     the bit to clear
 * @addr:   the address to count from
 * */
static inline bool test_and_clear_bit(int nr, volatile void *addr) {
    return __test_and_op_bit(and, __NOT, nr, ((volatile unsigned long *)addr));
ffffffffc0204250:	57f9                	li	a5,-2
ffffffffc0204252:	60fb37af          	amoand.d	a5,a5,(s6)
ffffffffc0204256:	8b85                	andi	a5,a5,1
}

static inline void
unlock(lock_t *lock)
{
    if (!test_and_clear_bit(0, lock))
ffffffffc0204258:	1c078963          	beqz	a5,ffffffffc020442a <do_fork+0x476>
        if (ret != 0)
ffffffffc020425c:	8d5e                	mv	s10,s7
ffffffffc020425e:	e20503e3          	beqz	a0,ffffffffc0204084 <do_fork+0xd0>
            exit_mmap(mm);
ffffffffc0204262:	855e                	mv	a0,s7
ffffffffc0204264:	fb8ff0ef          	jal	ra,ffffffffc0203a1c <exit_mmap>
            put_pgdir(mm);
ffffffffc0204268:	855e                	mv	a0,s7
ffffffffc020426a:	cd5ff0ef          	jal	ra,ffffffffc0203f3e <put_pgdir>
            mm_destroy(mm);
ffffffffc020426e:	855e                	mv	a0,s7
ffffffffc0204270:	dbeff0ef          	jal	ra,ffffffffc020382e <mm_destroy>
            return ret;
ffffffffc0204274:	a059                	j	ffffffffc02042fa <do_fork+0x346>
        proc->tf->gpr.sp = esp;
ffffffffc0204276:	0126b823          	sd	s2,16(a3)
ffffffffc020427a:	bdad                	j	ffffffffc02040f4 <do_fork+0x140>
        last_pid = 1;
ffffffffc020427c:	4785                	li	a5,1
ffffffffc020427e:	00f82023          	sw	a5,0(a6)
        goto inside;
ffffffffc0204282:	4505                	li	a0,1
ffffffffc0204284:	000d8317          	auipc	t1,0xd8
ffffffffc0204288:	b0830313          	addi	t1,t1,-1272 # ffffffffc02dbd8c <next_safe.0>
    return listelm->next;
ffffffffc020428c:	000dc417          	auipc	s0,0xdc
ffffffffc0204290:	f2c40413          	addi	s0,s0,-212 # ffffffffc02e01b8 <proc_list>
ffffffffc0204294:	00843e03          	ld	t3,8(s0)
        next_safe = MAX_PID;
ffffffffc0204298:	6789                	lui	a5,0x2
ffffffffc020429a:	00f32023          	sw	a5,0(t1)
ffffffffc020429e:	86aa                	mv	a3,a0
ffffffffc02042a0:	4581                	li	a1,0
        while ((le = list_next(le)) != list)
ffffffffc02042a2:	6e89                	lui	t4,0x2
ffffffffc02042a4:	0e8e0163          	beq	t3,s0,ffffffffc0204386 <do_fork+0x3d2>
ffffffffc02042a8:	88ae                	mv	a7,a1
ffffffffc02042aa:	87f2                	mv	a5,t3
ffffffffc02042ac:	6609                	lui	a2,0x2
ffffffffc02042ae:	a811                	j	ffffffffc02042c2 <do_fork+0x30e>
            else if (proc->pid > last_pid && next_safe > proc->pid)
ffffffffc02042b0:	00e6d663          	bge	a3,a4,ffffffffc02042bc <do_fork+0x308>
ffffffffc02042b4:	00c75463          	bge	a4,a2,ffffffffc02042bc <do_fork+0x308>
ffffffffc02042b8:	863a                	mv	a2,a4
ffffffffc02042ba:	4885                	li	a7,1
ffffffffc02042bc:	679c                	ld	a5,8(a5)
        while ((le = list_next(le)) != list)
ffffffffc02042be:	08878363          	beq	a5,s0,ffffffffc0204344 <do_fork+0x390>
            if (proc->pid == last_pid)
ffffffffc02042c2:	f3c7a703          	lw	a4,-196(a5) # 1f3c <_binary_obj___user_faultread_out_size-0x81f4>
ffffffffc02042c6:	fed715e3          	bne	a4,a3,ffffffffc02042b0 <do_fork+0x2fc>
                if (++last_pid >= next_safe)
ffffffffc02042ca:	2685                	addiw	a3,a3,1
ffffffffc02042cc:	0ac6d663          	bge	a3,a2,ffffffffc0204378 <do_fork+0x3c4>
ffffffffc02042d0:	4585                	li	a1,1
ffffffffc02042d2:	b7ed                	j	ffffffffc02042bc <do_fork+0x308>
        intr_disable();
ffffffffc02042d4:	e9cfc0ef          	jal	ra,ffffffffc0200970 <intr_disable>
        if (nr_process >= MAX_PROCESS)
ffffffffc02042d8:	0009a703          	lw	a4,0(s3)
ffffffffc02042dc:	6785                	lui	a5,0x1
        return 1;
ffffffffc02042de:	4485                	li	s1,1
ffffffffc02042e0:	e2f74de3          	blt	a4,a5,ffffffffc020411a <do_fork+0x166>
        intr_enable();
ffffffffc02042e4:	e86fc0ef          	jal	ra,ffffffffc020096a <intr_enable>
    if (proc->mm != NULL && mm_count_dec(proc->mm) == 0)
ffffffffc02042e8:	028ab503          	ld	a0,40(s5)
ffffffffc02042ec:	c511                	beqz	a0,ffffffffc02042f8 <do_fork+0x344>
    mm->mm_count -= 1;
ffffffffc02042ee:	591c                	lw	a5,48(a0)
ffffffffc02042f0:	fff7871b          	addiw	a4,a5,-1
ffffffffc02042f4:	d918                	sw	a4,48(a0)
ffffffffc02042f6:	c325                	beqz	a4,ffffffffc0204356 <do_fork+0x3a2>
            ret = -E_NO_FREE_PROC;
ffffffffc02042f8:	546d                	li	s0,-5
    free_pages(kva2page((void *)(proc->kstack)), KSTACKPAGE);
ffffffffc02042fa:	010ab683          	ld	a3,16(s5)
    return pa2page(PADDR(kva));
ffffffffc02042fe:	c02007b7          	lui	a5,0xc0200
ffffffffc0204302:	10f6e863          	bltu	a3,a5,ffffffffc0204412 <do_fork+0x45e>
ffffffffc0204306:	000db503          	ld	a0,0(s11)
    if (PPN(pa) >= npage)
ffffffffc020430a:	000cb783          	ld	a5,0(s9)
    return pa2page(PADDR(kva));
ffffffffc020430e:	8e89                	sub	a3,a3,a0
    if (PPN(pa) >= npage)
ffffffffc0204310:	82b1                	srli	a3,a3,0xc
ffffffffc0204312:	0ef6f463          	bgeu	a3,a5,ffffffffc02043fa <do_fork+0x446>
    return &pages[PPN(pa) - nbase];
ffffffffc0204316:	000a3783          	ld	a5,0(s4)
ffffffffc020431a:	000c3503          	ld	a0,0(s8)
ffffffffc020431e:	4589                	li	a1,2
ffffffffc0204320:	8e9d                	sub	a3,a3,a5
ffffffffc0204322:	069a                	slli	a3,a3,0x6
ffffffffc0204324:	9536                	add	a0,a0,a3
ffffffffc0204326:	af3fd0ef          	jal	ra,ffffffffc0201e18 <free_pages>
    kfree(proc);
ffffffffc020432a:	8556                	mv	a0,s5
ffffffffc020432c:	891fd0ef          	jal	ra,ffffffffc0201bbc <kfree>
    return ret;
ffffffffc0204330:	b579                	j	ffffffffc02041be <do_fork+0x20a>
        proc->pgdir = boot_pgdir_pa;
ffffffffc0204332:	000dc797          	auipc	a5,0xdc
ffffffffc0204336:	eee7b783          	ld	a5,-274(a5) # ffffffffc02e0220 <boot_pgdir_pa>
        proc->mm = NULL;
ffffffffc020433a:	020ab423          	sd	zero,40(s5)
        proc->pgdir = boot_pgdir_pa;
ffffffffc020433e:	0afab423          	sd	a5,168(s5)
        return 0;
ffffffffc0204342:	b3ad                	j	ffffffffc02040ac <do_fork+0xf8>
ffffffffc0204344:	c581                	beqz	a1,ffffffffc020434c <do_fork+0x398>
ffffffffc0204346:	00d82023          	sw	a3,0(a6)
        while ((le = list_next(le)) != list)
ffffffffc020434a:	8536                	mv	a0,a3
ffffffffc020434c:	e00880e3          	beqz	a7,ffffffffc020414c <do_fork+0x198>
ffffffffc0204350:	00c32023          	sw	a2,0(t1)
ffffffffc0204354:	bbe5                	j	ffffffffc020414c <do_fork+0x198>
        exit_mmap(proc->mm);
ffffffffc0204356:	ec6ff0ef          	jal	ra,ffffffffc0203a1c <exit_mmap>
        put_pgdir(proc->mm);
ffffffffc020435a:	028ab503          	ld	a0,40(s5)
            ret = -E_NO_FREE_PROC;
ffffffffc020435e:	546d                	li	s0,-5
        put_pgdir(proc->mm);
ffffffffc0204360:	bdfff0ef          	jal	ra,ffffffffc0203f3e <put_pgdir>
        mm_destroy(proc->mm);
ffffffffc0204364:	028ab503          	ld	a0,40(s5)
ffffffffc0204368:	cc6ff0ef          	jal	ra,ffffffffc020382e <mm_destroy>
ffffffffc020436c:	b779                	j	ffffffffc02042fa <do_fork+0x346>
ffffffffc020436e:	dfcfc0ef          	jal	ra,ffffffffc020096a <intr_enable>
ffffffffc0204372:	b599                	j	ffffffffc02041b8 <do_fork+0x204>
    return -E_NO_MEM;
ffffffffc0204374:	5471                	li	s0,-4
ffffffffc0204376:	bf55                	j	ffffffffc020432a <do_fork+0x376>
                    if (last_pid >= MAX_PID)
ffffffffc0204378:	01d6c363          	blt	a3,t4,ffffffffc020437e <do_fork+0x3ca>
                        last_pid = 1;
ffffffffc020437c:	4685                	li	a3,1
                    goto repeat;
ffffffffc020437e:	4585                	li	a1,1
ffffffffc0204380:	b715                	j	ffffffffc02042a4 <do_fork+0x2f0>
        return ret;
ffffffffc0204382:	546d                	li	s0,-5
ffffffffc0204384:	bd2d                	j	ffffffffc02041be <do_fork+0x20a>
ffffffffc0204386:	c599                	beqz	a1,ffffffffc0204394 <do_fork+0x3e0>
ffffffffc0204388:	00d82023          	sw	a3,0(a6)
    return last_pid;
ffffffffc020438c:	8536                	mv	a0,a3
ffffffffc020438e:	bb7d                	j	ffffffffc020414c <do_fork+0x198>
        return -E_NO_MEM;
ffffffffc0204390:	5471                	li	s0,-4
ffffffffc0204392:	b535                	j	ffffffffc02041be <do_fork+0x20a>
    return last_pid;
ffffffffc0204394:	00082503          	lw	a0,0(a6)
ffffffffc0204398:	bb55                	j	ffffffffc020414c <do_fork+0x198>
            mm_destroy(mm);
ffffffffc020439a:	855e                	mv	a0,s7
ffffffffc020439c:	c92ff0ef          	jal	ra,ffffffffc020382e <mm_destroy>
ffffffffc02043a0:	5471                	li	s0,-4
ffffffffc02043a2:	bfa1                	j	ffffffffc02042fa <do_fork+0x346>
            return -E_NO_MEM;
ffffffffc02043a4:	5471                	li	s0,-4
ffffffffc02043a6:	bf91                	j	ffffffffc02042fa <do_fork+0x346>
    return KADDR(page2pa(page));
ffffffffc02043a8:	00002617          	auipc	a2,0x2
ffffffffc02043ac:	70860613          	addi	a2,a2,1800 # ffffffffc0206ab0 <default_pmm_manager+0x38>
ffffffffc02043b0:	07100593          	li	a1,113
ffffffffc02043b4:	00002517          	auipc	a0,0x2
ffffffffc02043b8:	72450513          	addi	a0,a0,1828 # ffffffffc0206ad8 <default_pmm_manager+0x60>
ffffffffc02043bc:	898fc0ef          	jal	ra,ffffffffc0200454 <__panic>
    assert(current->wait_state == 0);
ffffffffc02043c0:	00003697          	auipc	a3,0x3
ffffffffc02043c4:	29068693          	addi	a3,a3,656 # ffffffffc0207650 <default_pmm_manager+0xbd8>
ffffffffc02043c8:	00002617          	auipc	a2,0x2
ffffffffc02043cc:	30060613          	addi	a2,a2,768 # ffffffffc02066c8 <commands+0x5f0>
ffffffffc02043d0:	19000593          	li	a1,400
ffffffffc02043d4:	00003517          	auipc	a0,0x3
ffffffffc02043d8:	29c50513          	addi	a0,a0,668 # ffffffffc0207670 <default_pmm_manager+0xbf8>
ffffffffc02043dc:	878fc0ef          	jal	ra,ffffffffc0200454 <__panic>
    proc->pgdir = PADDR(mm->pgdir);
ffffffffc02043e0:	86be                	mv	a3,a5
ffffffffc02043e2:	00002617          	auipc	a2,0x2
ffffffffc02043e6:	77660613          	addi	a2,a2,1910 # ffffffffc0206b58 <default_pmm_manager+0xe0>
ffffffffc02043ea:	15f00593          	li	a1,351
ffffffffc02043ee:	00003517          	auipc	a0,0x3
ffffffffc02043f2:	28250513          	addi	a0,a0,642 # ffffffffc0207670 <default_pmm_manager+0xbf8>
ffffffffc02043f6:	85efc0ef          	jal	ra,ffffffffc0200454 <__panic>
        panic("pa2page called with invalid pa");
ffffffffc02043fa:	00002617          	auipc	a2,0x2
ffffffffc02043fe:	78660613          	addi	a2,a2,1926 # ffffffffc0206b80 <default_pmm_manager+0x108>
ffffffffc0204402:	06900593          	li	a1,105
ffffffffc0204406:	00002517          	auipc	a0,0x2
ffffffffc020440a:	6d250513          	addi	a0,a0,1746 # ffffffffc0206ad8 <default_pmm_manager+0x60>
ffffffffc020440e:	846fc0ef          	jal	ra,ffffffffc0200454 <__panic>
    return pa2page(PADDR(kva));
ffffffffc0204412:	00002617          	auipc	a2,0x2
ffffffffc0204416:	74660613          	addi	a2,a2,1862 # ffffffffc0206b58 <default_pmm_manager+0xe0>
ffffffffc020441a:	07700593          	li	a1,119
ffffffffc020441e:	00002517          	auipc	a0,0x2
ffffffffc0204422:	6ba50513          	addi	a0,a0,1722 # ffffffffc0206ad8 <default_pmm_manager+0x60>
ffffffffc0204426:	82efc0ef          	jal	ra,ffffffffc0200454 <__panic>
    {
        panic("Unlock failed.\n");
ffffffffc020442a:	00003617          	auipc	a2,0x3
ffffffffc020442e:	25e60613          	addi	a2,a2,606 # ffffffffc0207688 <default_pmm_manager+0xc10>
ffffffffc0204432:	04000593          	li	a1,64
ffffffffc0204436:	00003517          	auipc	a0,0x3
ffffffffc020443a:	26250513          	addi	a0,a0,610 # ffffffffc0207698 <default_pmm_manager+0xc20>
ffffffffc020443e:	816fc0ef          	jal	ra,ffffffffc0200454 <__panic>

ffffffffc0204442 <kernel_thread>:
{
ffffffffc0204442:	7129                	addi	sp,sp,-320
ffffffffc0204444:	fa22                	sd	s0,304(sp)
ffffffffc0204446:	f626                	sd	s1,296(sp)
ffffffffc0204448:	f24a                	sd	s2,288(sp)
ffffffffc020444a:	84ae                	mv	s1,a1
ffffffffc020444c:	892a                	mv	s2,a0
ffffffffc020444e:	8432                	mv	s0,a2
    memset(&tf, 0, sizeof(tf));
ffffffffc0204450:	4581                	li	a1,0
ffffffffc0204452:	12000613          	li	a2,288
ffffffffc0204456:	850a                	mv	a0,sp
{
ffffffffc0204458:	fe06                	sd	ra,312(sp)
    memset(&tf, 0, sizeof(tf));
ffffffffc020445a:	1e7010ef          	jal	ra,ffffffffc0205e40 <memset>
    tf.epc = (uintptr_t)kernel_thread_entry;
ffffffffc020445e:	00000797          	auipc	a5,0x0
ffffffffc0204462:	a5278793          	addi	a5,a5,-1454 # ffffffffc0203eb0 <kernel_thread_entry>
    tf.gpr.s0 = (uintptr_t)fn;
ffffffffc0204466:	e0ca                	sd	s2,64(sp)
    tf.gpr.s1 = (uintptr_t)arg;
ffffffffc0204468:	e4a6                	sd	s1,72(sp)
    tf.epc = (uintptr_t)kernel_thread_entry;
ffffffffc020446a:	e63e                	sd	a5,264(sp)
    tf.status = (read_csr(sstatus) | SSTATUS_SPP | SSTATUS_SPIE) & ~SSTATUS_SIE;
ffffffffc020446c:	100027f3          	csrr	a5,sstatus
ffffffffc0204470:	edd7f793          	andi	a5,a5,-291
ffffffffc0204474:	1207e793          	ori	a5,a5,288
    return do_fork(clone_flags | CLONE_VM, 0, &tf);
ffffffffc0204478:	860a                	mv	a2,sp
ffffffffc020447a:	10046513          	ori	a0,s0,256
ffffffffc020447e:	4581                	li	a1,0
    tf.status = (read_csr(sstatus) | SSTATUS_SPP | SSTATUS_SPIE) & ~SSTATUS_SIE;
ffffffffc0204480:	e23e                	sd	a5,256(sp)
    return do_fork(clone_flags | CLONE_VM, 0, &tf);
ffffffffc0204482:	b33ff0ef          	jal	ra,ffffffffc0203fb4 <do_fork>
}
ffffffffc0204486:	70f2                	ld	ra,312(sp)
ffffffffc0204488:	7452                	ld	s0,304(sp)
ffffffffc020448a:	74b2                	ld	s1,296(sp)
ffffffffc020448c:	7912                	ld	s2,288(sp)
ffffffffc020448e:	6131                	addi	sp,sp,320
ffffffffc0204490:	8082                	ret

ffffffffc0204492 <do_exit>:


//lab5 function4 2513447
int do_exit(int error_code)
{
ffffffffc0204492:	7139                	addi	sp,sp,-64
ffffffffc0204494:	f822                	sd	s0,48(sp)
    if (current == idleproc || current == initproc)
ffffffffc0204496:	000dc417          	auipc	s0,0xdc
ffffffffc020449a:	dba40413          	addi	s0,s0,-582 # ffffffffc02e0250 <current>
ffffffffc020449e:	601c                	ld	a5,0(s0)
{
ffffffffc02044a0:	fc06                	sd	ra,56(sp)
ffffffffc02044a2:	f426                	sd	s1,40(sp)
ffffffffc02044a4:	f04a                	sd	s2,32(sp)
ffffffffc02044a6:	ec4e                	sd	s3,24(sp)
ffffffffc02044a8:	e852                	sd	s4,16(sp)
ffffffffc02044aa:	e456                	sd	s5,8(sp)
    if (current == idleproc || current == initproc)
ffffffffc02044ac:	000dc717          	auipc	a4,0xdc
ffffffffc02044b0:	dac73703          	ld	a4,-596(a4) # ffffffffc02e0258 <idleproc>
ffffffffc02044b4:	0ce78e63          	beq	a5,a4,ffffffffc0204590 <do_exit+0xfe>
ffffffffc02044b8:	000dc497          	auipc	s1,0xdc
ffffffffc02044bc:	da848493          	addi	s1,s1,-600 # ffffffffc02e0260 <initproc>
ffffffffc02044c0:	6098                	ld	a4,0(s1)
ffffffffc02044c2:	0ce78763          	beq	a5,a4,ffffffffc0204590 <do_exit+0xfe>
ffffffffc02044c6:	892a                	mv	s2,a0
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc02044c8:	100027f3          	csrr	a5,sstatus
ffffffffc02044cc:	8b89                	andi	a5,a5,2
    return 0;
ffffffffc02044ce:	4a01                	li	s4,0
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc02044d0:	0e079e63          	bnez	a5,ffffffffc02045cc <do_exit+0x13a>
        panic("idleproc/initproc cannot exit");
    }
    bool intr_flag;
    local_intr_save(intr_flag);
    {
        struct mm_struct *mm = current->mm;
ffffffffc02044d4:	601c                	ld	a5,0(s0)
ffffffffc02044d6:	0287b983          	ld	s3,40(a5)
        if (mm != NULL)
ffffffffc02044da:	02098e63          	beqz	s3,ffffffffc0204516 <do_exit+0x84>
        {
            // Never free a page table while satp still points at it.
            lsatp(boot_pgdir_pa);
ffffffffc02044de:	000dc697          	auipc	a3,0xdc
ffffffffc02044e2:	d4268693          	addi	a3,a3,-702 # ffffffffc02e0220 <boot_pgdir_pa>
#define barrier() __asm__ __volatile__("fence" ::: "memory")

static inline void
lsatp(unsigned long pgdir)
{
  write_csr(satp, 0x8000000000000000 | (pgdir >> RISCV_PGSHIFT));
ffffffffc02044e6:	629c                	ld	a5,0(a3)
ffffffffc02044e8:	577d                	li	a4,-1
ffffffffc02044ea:	177e                	slli	a4,a4,0x3f
ffffffffc02044ec:	83b1                	srli	a5,a5,0xc
ffffffffc02044ee:	8fd9                	or	a5,a5,a4
ffffffffc02044f0:	18079073          	csrw	satp,a5
    asm volatile("sfence.vma");
ffffffffc02044f4:	12000073          	sfence.vma
            flush_tlb();
            current->pgdir = boot_pgdir_pa;
ffffffffc02044f8:	6018                	ld	a4,0(s0)
ffffffffc02044fa:	6294                	ld	a3,0(a3)
    return mm->mm_count;
ffffffffc02044fc:	0309a783          	lw	a5,48(s3)
            current->mm = NULL;
ffffffffc0204500:	02073423          	sd	zero,40(a4)
            current->pgdir = boot_pgdir_pa;
ffffffffc0204504:	f754                	sd	a3,168(a4)
            assert(mm_count(mm) > 0);
ffffffffc0204506:	0ef05463          	blez	a5,ffffffffc02045ee <do_exit+0x15c>
    mm->mm_count -= 1;
ffffffffc020450a:	fff7871b          	addiw	a4,a5,-1
ffffffffc020450e:	02e9a823          	sw	a4,48(s3)
            if (mm_count_dec(mm) == 0)
ffffffffc0204512:	0e070e63          	beqz	a4,ffffffffc020460e <do_exit+0x17c>
                exit_mmap(mm);
                put_pgdir(mm);
                mm_destroy(mm);
            }
        }
        current->exit_code = error_code;
ffffffffc0204516:	601c                	ld	a5,0(s0)
        current->flags |= PF_EXITING;
ffffffffc0204518:	0b07a703          	lw	a4,176(a5)
        current->state = PROC_ZOMBIE;
        current->wait_state = 0;
        struct proc_struct *parent = current->parent;
ffffffffc020451c:	7388                	ld	a0,32(a5)
        current->exit_code = error_code;
ffffffffc020451e:	0f27a423          	sw	s2,232(a5)
        current->flags |= PF_EXITING;
ffffffffc0204522:	00176713          	ori	a4,a4,1
ffffffffc0204526:	0ae7a823          	sw	a4,176(a5)
        current->state = PROC_ZOMBIE;
ffffffffc020452a:	470d                	li	a4,3
ffffffffc020452c:	c398                	sw	a4,0(a5)
        current->wait_state = 0;
ffffffffc020452e:	0e07a623          	sw	zero,236(a5)
        assert(parent != NULL);
ffffffffc0204532:	0e050863          	beqz	a0,ffffffffc0204622 <do_exit+0x190>
        if (parent->state == PROC_SLEEPING && parent->wait_state == WT_CHILD)
ffffffffc0204536:	4118                	lw	a4,0(a0)
ffffffffc0204538:	4785                	li	a5,1
ffffffffc020453a:	08f70d63          	beq	a4,a5,ffffffffc02045d4 <do_exit+0x142>
        {
            wakeup_proc(parent);
        }
        // Move the youngest child repeatedly, preserving both sibling links.
        struct proc_struct *child;
        while ((child = current->cptr) != NULL)
ffffffffc020453e:	6014                	ld	a3,0(s0)
ffffffffc0204540:	7afc                	ld	a5,240(a3)
ffffffffc0204542:	c3bd                	beqz	a5,ffffffffc02045a8 <do_exit+0x116>
            if (initproc->cptr != NULL)
            {
                initproc->cptr->yptr = child;
            }
            initproc->cptr = child;
            if (child->state == PROC_ZOMBIE && initproc->state == PROC_SLEEPING &&
ffffffffc0204544:	80000ab7          	lui	s5,0x80000
ffffffffc0204548:	490d                	li	s2,3
ffffffffc020454a:	4985                	li	s3,1
ffffffffc020454c:	0a85                	addi	s5,s5,1
ffffffffc020454e:	a021                	j	ffffffffc0204556 <do_exit+0xc4>
        while ((child = current->cptr) != NULL)
ffffffffc0204550:	6014                	ld	a3,0(s0)
ffffffffc0204552:	7afc                	ld	a5,240(a3)
ffffffffc0204554:	cbb1                	beqz	a5,ffffffffc02045a8 <do_exit+0x116>
            current->cptr = child->optr;
ffffffffc0204556:	1007b703          	ld	a4,256(a5)
ffffffffc020455a:	faf8                	sd	a4,240(a3)
            if (child->optr != NULL)
ffffffffc020455c:	c319                	beqz	a4,ffffffffc0204562 <do_exit+0xd0>
                child->optr->yptr = NULL;
ffffffffc020455e:	0e073c23          	sd	zero,248(a4)
            child->parent = initproc;
ffffffffc0204562:	6088                	ld	a0,0(s1)
            child->yptr = NULL;
ffffffffc0204564:	0e07bc23          	sd	zero,248(a5)
            child->optr = initproc->cptr;
ffffffffc0204568:	7978                	ld	a4,240(a0)
            child->parent = initproc;
ffffffffc020456a:	f388                	sd	a0,32(a5)
            child->optr = initproc->cptr;
ffffffffc020456c:	10e7b023          	sd	a4,256(a5)
            if (initproc->cptr != NULL)
ffffffffc0204570:	c311                	beqz	a4,ffffffffc0204574 <do_exit+0xe2>
                initproc->cptr->yptr = child;
ffffffffc0204572:	ff7c                	sd	a5,248(a4)
            if (child->state == PROC_ZOMBIE && initproc->state == PROC_SLEEPING &&
ffffffffc0204574:	4398                	lw	a4,0(a5)
            initproc->cptr = child;
ffffffffc0204576:	f97c                	sd	a5,240(a0)
            if (child->state == PROC_ZOMBIE && initproc->state == PROC_SLEEPING &&
ffffffffc0204578:	fd271ce3          	bne	a4,s2,ffffffffc0204550 <do_exit+0xbe>
ffffffffc020457c:	411c                	lw	a5,0(a0)
ffffffffc020457e:	fd3799e3          	bne	a5,s3,ffffffffc0204550 <do_exit+0xbe>
ffffffffc0204582:	0ec52783          	lw	a5,236(a0)
ffffffffc0204586:	fd5795e3          	bne	a5,s5,ffffffffc0204550 <do_exit+0xbe>
                initproc->wait_state == WT_CHILD)
            {
                wakeup_proc(initproc);
ffffffffc020458a:	078010ef          	jal	ra,ffffffffc0205602 <wakeup_proc>
ffffffffc020458e:	b7c9                	j	ffffffffc0204550 <do_exit+0xbe>
        panic("idleproc/initproc cannot exit");
ffffffffc0204590:	00003617          	auipc	a2,0x3
ffffffffc0204594:	12060613          	addi	a2,a2,288 # ffffffffc02076b0 <default_pmm_manager+0xc38>
ffffffffc0204598:	1c200593          	li	a1,450
ffffffffc020459c:	00003517          	auipc	a0,0x3
ffffffffc02045a0:	0d450513          	addi	a0,a0,212 # ffffffffc0207670 <default_pmm_manager+0xbf8>
ffffffffc02045a4:	eb1fb0ef          	jal	ra,ffffffffc0200454 <__panic>
            }
        }
        current->need_resched = 1;
ffffffffc02045a8:	4785                	li	a5,1
ffffffffc02045aa:	ee9c                	sd	a5,24(a3)
    if (flag)
ffffffffc02045ac:	020a1e63          	bnez	s4,ffffffffc02045e8 <do_exit+0x156>
    }
    local_intr_restore(intr_flag);
    // Member B's do_wait owns removal from lists and freeing the stack/PCB.
    schedule();
ffffffffc02045b0:	104010ef          	jal	ra,ffffffffc02056b4 <schedule>
    panic("do_exit: zombie process resumed");
ffffffffc02045b4:	00003617          	auipc	a2,0x3
ffffffffc02045b8:	14460613          	addi	a2,a2,324 # ffffffffc02076f8 <default_pmm_manager+0xc80>
ffffffffc02045bc:	1fd00593          	li	a1,509
ffffffffc02045c0:	00003517          	auipc	a0,0x3
ffffffffc02045c4:	0b050513          	addi	a0,a0,176 # ffffffffc0207670 <default_pmm_manager+0xbf8>
ffffffffc02045c8:	e8dfb0ef          	jal	ra,ffffffffc0200454 <__panic>
        intr_disable();
ffffffffc02045cc:	ba4fc0ef          	jal	ra,ffffffffc0200970 <intr_disable>
        return 1;
ffffffffc02045d0:	4a05                	li	s4,1
ffffffffc02045d2:	b709                	j	ffffffffc02044d4 <do_exit+0x42>
        if (parent->state == PROC_SLEEPING && parent->wait_state == WT_CHILD)
ffffffffc02045d4:	0ec52703          	lw	a4,236(a0)
ffffffffc02045d8:	800007b7          	lui	a5,0x80000
ffffffffc02045dc:	0785                	addi	a5,a5,1
ffffffffc02045de:	f6f710e3          	bne	a4,a5,ffffffffc020453e <do_exit+0xac>
            wakeup_proc(parent);
ffffffffc02045e2:	020010ef          	jal	ra,ffffffffc0205602 <wakeup_proc>
ffffffffc02045e6:	bfa1                	j	ffffffffc020453e <do_exit+0xac>
        intr_enable();
ffffffffc02045e8:	b82fc0ef          	jal	ra,ffffffffc020096a <intr_enable>
ffffffffc02045ec:	b7d1                	j	ffffffffc02045b0 <do_exit+0x11e>
            assert(mm_count(mm) > 0);
ffffffffc02045ee:	00003697          	auipc	a3,0x3
ffffffffc02045f2:	0e268693          	addi	a3,a3,226 # ffffffffc02076d0 <default_pmm_manager+0xc58>
ffffffffc02045f6:	00002617          	auipc	a2,0x2
ffffffffc02045fa:	0d260613          	addi	a2,a2,210 # ffffffffc02066c8 <commands+0x5f0>
ffffffffc02045fe:	1cf00593          	li	a1,463
ffffffffc0204602:	00003517          	auipc	a0,0x3
ffffffffc0204606:	06e50513          	addi	a0,a0,110 # ffffffffc0207670 <default_pmm_manager+0xbf8>
ffffffffc020460a:	e4bfb0ef          	jal	ra,ffffffffc0200454 <__panic>
                exit_mmap(mm);
ffffffffc020460e:	854e                	mv	a0,s3
ffffffffc0204610:	c0cff0ef          	jal	ra,ffffffffc0203a1c <exit_mmap>
                put_pgdir(mm);
ffffffffc0204614:	854e                	mv	a0,s3
ffffffffc0204616:	929ff0ef          	jal	ra,ffffffffc0203f3e <put_pgdir>
                mm_destroy(mm);
ffffffffc020461a:	854e                	mv	a0,s3
ffffffffc020461c:	a12ff0ef          	jal	ra,ffffffffc020382e <mm_destroy>
ffffffffc0204620:	bddd                	j	ffffffffc0204516 <do_exit+0x84>
        assert(parent != NULL);
ffffffffc0204622:	00003697          	auipc	a3,0x3
ffffffffc0204626:	0c668693          	addi	a3,a3,198 # ffffffffc02076e8 <default_pmm_manager+0xc70>
ffffffffc020462a:	00002617          	auipc	a2,0x2
ffffffffc020462e:	09e60613          	addi	a2,a2,158 # ffffffffc02066c8 <commands+0x5f0>
ffffffffc0204632:	1dc00593          	li	a1,476
ffffffffc0204636:	00003517          	auipc	a0,0x3
ffffffffc020463a:	03a50513          	addi	a0,a0,58 # ffffffffc0207670 <default_pmm_manager+0xbf8>
ffffffffc020463e:	e17fb0ef          	jal	ra,ffffffffc0200454 <__panic>

ffffffffc0204642 <do_wait.part.0>:
    set_proc_name(current, local_name);
    return 0;
}

int
do_wait(int pid, int *code_store)
ffffffffc0204642:	711d                	addi	sp,sp,-96
ffffffffc0204644:	f852                	sd	s4,48(sp)
                local_intr_restore(intr_flag);
                return -E_BAD_PROC;
            }

            current->state = PROC_SLEEPING;
            current->wait_state = WT_CHILD;
ffffffffc0204646:	80000a37          	lui	s4,0x80000
do_wait(int pid, int *code_store)
ffffffffc020464a:	e4a6                	sd	s1,72(sp)
ffffffffc020464c:	e0ca                	sd	s2,64(sp)
ffffffffc020464e:	fc4e                	sd	s3,56(sp)
ffffffffc0204650:	f456                	sd	s5,40(sp)
ffffffffc0204652:	f05a                	sd	s6,32(sp)
ffffffffc0204654:	ec86                	sd	ra,88(sp)
ffffffffc0204656:	e8a2                	sd	s0,80(sp)
ffffffffc0204658:	ec5e                	sd	s7,24(sp)
ffffffffc020465a:	84aa                	mv	s1,a0
ffffffffc020465c:	8b2e                	mv	s6,a1
ffffffffc020465e:	000dc997          	auipc	s3,0xdc
ffffffffc0204662:	bf298993          	addi	s3,s3,-1038 # ffffffffc02e0250 <current>
        return 1;
ffffffffc0204666:	4a85                	li	s5,1
                if (p->state == PROC_ZOMBIE)
ffffffffc0204668:	490d                	li	s2,3
            current->wait_state = WT_CHILD;
ffffffffc020466a:	0a05                	addi	s4,s4,1
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc020466c:	100027f3          	csrr	a5,sstatus
ffffffffc0204670:	8b89                	andi	a5,a5,2
    return 0;
ffffffffc0204672:	4b81                	li	s7,0
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0204674:	efb1                	bnez	a5,ffffffffc02046d0 <do_wait.part.0+0x8e>
            if (current->flags & PF_EXITING)
ffffffffc0204676:	0009b683          	ld	a3,0(s3)
ffffffffc020467a:	0b06a783          	lw	a5,176(a3)
ffffffffc020467e:	8b85                	andi	a5,a5,1
ffffffffc0204680:	12079163          	bnez	a5,ffffffffc02047a2 <do_wait.part.0+0x160>
            for (struct proc_struct *p = current->cptr; p != NULL; p = p->optr)
ffffffffc0204684:	7ae0                	ld	s0,240(a3)
ffffffffc0204686:	10040063          	beqz	s0,ffffffffc0204786 <do_wait.part.0+0x144>
            bool has_child = 0;
ffffffffc020468a:	4701                	li	a4,0
                if (pid != 0 && p->pid != pid)
ffffffffc020468c:	c481                	beqz	s1,ffffffffc0204694 <do_wait.part.0+0x52>
ffffffffc020468e:	405c                	lw	a5,4(s0)
ffffffffc0204690:	00979663          	bne	a5,s1,ffffffffc020469c <do_wait.part.0+0x5a>
                if (p->state == PROC_ZOMBIE)
ffffffffc0204694:	401c                	lw	a5,0(s0)
ffffffffc0204696:	05278463          	beq	a5,s2,ffffffffc02046de <do_wait.part.0+0x9c>
                has_child = 1;
ffffffffc020469a:	4705                	li	a4,1
            for (struct proc_struct *p = current->cptr; p != NULL; p = p->optr)
ffffffffc020469c:	10043403          	ld	s0,256(s0)
ffffffffc02046a0:	f475                	bnez	s0,ffffffffc020468c <do_wait.part.0+0x4a>
            if (!has_child)
ffffffffc02046a2:	c375                	beqz	a4,ffffffffc0204786 <do_wait.part.0+0x144>
            current->state = PROC_SLEEPING;
ffffffffc02046a4:	0156a023          	sw	s5,0(a3)
            current->wait_state = WT_CHILD;
ffffffffc02046a8:	0f46a623          	sw	s4,236(a3)
    if (flag)
ffffffffc02046ac:	020b9663          	bnez	s7,ffffffffc02046d8 <do_wait.part.0+0x96>
        }
        local_intr_restore(intr_flag);

        schedule();
ffffffffc02046b0:	004010ef          	jal	ra,ffffffffc02056b4 <schedule>

        if (current->flags & PF_EXITING)
ffffffffc02046b4:	0009b703          	ld	a4,0(s3)
ffffffffc02046b8:	0b072783          	lw	a5,176(a4)
ffffffffc02046bc:	8b85                	andi	a5,a5,1
ffffffffc02046be:	0e079663          	bnez	a5,ffffffffc02047aa <do_wait.part.0+0x168>
        {
            do_exit(-E_KILLED);
        }
        current->wait_state = 0;
ffffffffc02046c2:	0e072623          	sw	zero,236(a4)
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc02046c6:	100027f3          	csrr	a5,sstatus
ffffffffc02046ca:	8b89                	andi	a5,a5,2
    return 0;
ffffffffc02046cc:	4b81                	li	s7,0
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc02046ce:	d7c5                	beqz	a5,ffffffffc0204676 <do_wait.part.0+0x34>
        intr_disable();
ffffffffc02046d0:	aa0fc0ef          	jal	ra,ffffffffc0200970 <intr_disable>
        return 1;
ffffffffc02046d4:	4b85                	li	s7,1
ffffffffc02046d6:	b745                	j	ffffffffc0204676 <do_wait.part.0+0x34>
        intr_enable();
ffffffffc02046d8:	a92fc0ef          	jal	ra,ffffffffc020096a <intr_enable>
ffffffffc02046dc:	bfd1                	j	ffffffffc02046b0 <do_wait.part.0+0x6e>
                if (code_store != NULL &&
ffffffffc02046de:	000b0b63          	beqz	s6,ffffffffc02046f4 <do_wait.part.0+0xb2>
                    !copy_to_user(current->mm, code_store,
ffffffffc02046e2:	7688                	ld	a0,40(a3)
ffffffffc02046e4:	0e840613          	addi	a2,s0,232
ffffffffc02046e8:	4691                	li	a3,4
ffffffffc02046ea:	85da                	mv	a1,s6
ffffffffc02046ec:	f92ff0ef          	jal	ra,ffffffffc0203e7e <copy_to_user>
                if (code_store != NULL &&
ffffffffc02046f0:	0e050863          	beqz	a0,ffffffffc02047e0 <do_wait.part.0+0x19e>
    __list_del(listelm->prev, listelm->next);
ffffffffc02046f4:	6c70                	ld	a2,216(s0)
ffffffffc02046f6:	7074                	ld	a3,224(s0)
    if (proc->optr != NULL)
ffffffffc02046f8:	10043783          	ld	a5,256(s0)
        proc->optr->yptr = proc->yptr;
ffffffffc02046fc:	7c78                	ld	a4,248(s0)
    prev->next = next;
ffffffffc02046fe:	e614                	sd	a3,8(a2)
    next->prev = prev;
ffffffffc0204700:	e290                	sd	a2,0(a3)
    __list_del(listelm->prev, listelm->next);
ffffffffc0204702:	6470                	ld	a2,200(s0)
ffffffffc0204704:	6874                	ld	a3,208(s0)
    prev->next = next;
ffffffffc0204706:	e614                	sd	a3,8(a2)
    next->prev = prev;
ffffffffc0204708:	e290                	sd	a2,0(a3)
    if (proc->optr != NULL)
ffffffffc020470a:	c399                	beqz	a5,ffffffffc0204710 <do_wait.part.0+0xce>
        proc->optr->yptr = proc->yptr;
ffffffffc020470c:	fff8                	sd	a4,248(a5)
    if (proc->yptr != NULL)
ffffffffc020470e:	7c78                	ld	a4,248(s0)
ffffffffc0204710:	c751                	beqz	a4,ffffffffc020479c <do_wait.part.0+0x15a>
        proc->yptr->optr = proc->optr;
ffffffffc0204712:	10f73023          	sd	a5,256(a4)
    nr_process--;
ffffffffc0204716:	000dc717          	auipc	a4,0xdc
ffffffffc020471a:	b5270713          	addi	a4,a4,-1198 # ffffffffc02e0268 <nr_process>
ffffffffc020471e:	431c                	lw	a5,0(a4)
ffffffffc0204720:	37fd                	addiw	a5,a5,-1
ffffffffc0204722:	c31c                	sw	a5,0(a4)
    if (flag)
ffffffffc0204724:	060b9963          	bnez	s7,ffffffffc0204796 <do_wait.part.0+0x154>
    free_pages(kva2page((void *)(proc->kstack)), KSTACKPAGE);
ffffffffc0204728:	6814                	ld	a3,16(s0)
    return pa2page(PADDR(kva));
ffffffffc020472a:	c02007b7          	lui	a5,0xc0200
ffffffffc020472e:	08f6e163          	bltu	a3,a5,ffffffffc02047b0 <do_wait.part.0+0x16e>
ffffffffc0204732:	000dc797          	auipc	a5,0xdc
ffffffffc0204736:	b167b783          	ld	a5,-1258(a5) # ffffffffc02e0248 <va_pa_offset>
ffffffffc020473a:	40f687b3          	sub	a5,a3,a5
    if (PPN(pa) >= npage)
ffffffffc020473e:	83b1                	srli	a5,a5,0xc
ffffffffc0204740:	000dc717          	auipc	a4,0xdc
ffffffffc0204744:	af073703          	ld	a4,-1296(a4) # ffffffffc02e0230 <npage>
ffffffffc0204748:	08e7f063          	bgeu	a5,a4,ffffffffc02047c8 <do_wait.part.0+0x186>
    return &pages[PPN(pa) - nbase];
ffffffffc020474c:	00004717          	auipc	a4,0x4
ffffffffc0204750:	f9c73703          	ld	a4,-100(a4) # ffffffffc02086e8 <nbase>
ffffffffc0204754:	8f99                	sub	a5,a5,a4
ffffffffc0204756:	079a                	slli	a5,a5,0x6
ffffffffc0204758:	000dc517          	auipc	a0,0xdc
ffffffffc020475c:	ae053503          	ld	a0,-1312(a0) # ffffffffc02e0238 <pages>
ffffffffc0204760:	953e                	add	a0,a0,a5
ffffffffc0204762:	4589                	li	a1,2
ffffffffc0204764:	eb4fd0ef          	jal	ra,ffffffffc0201e18 <free_pages>
                kfree(proc);
ffffffffc0204768:	8522                	mv	a0,s0
ffffffffc020476a:	c52fd0ef          	jal	ra,ffffffffc0201bbc <kfree>
                return 0;
ffffffffc020476e:	4501                	li	a0,0
    }
}
ffffffffc0204770:	60e6                	ld	ra,88(sp)
ffffffffc0204772:	6446                	ld	s0,80(sp)
ffffffffc0204774:	64a6                	ld	s1,72(sp)
ffffffffc0204776:	6906                	ld	s2,64(sp)
ffffffffc0204778:	79e2                	ld	s3,56(sp)
ffffffffc020477a:	7a42                	ld	s4,48(sp)
ffffffffc020477c:	7aa2                	ld	s5,40(sp)
ffffffffc020477e:	7b02                	ld	s6,32(sp)
ffffffffc0204780:	6be2                	ld	s7,24(sp)
ffffffffc0204782:	6125                	addi	sp,sp,96
ffffffffc0204784:	8082                	ret
                return -E_BAD_PROC;
ffffffffc0204786:	5579                	li	a0,-2
ffffffffc0204788:	fe0b84e3          	beqz	s7,ffffffffc0204770 <do_wait.part.0+0x12e>
ffffffffc020478c:	e42a                	sd	a0,8(sp)
        intr_enable();
ffffffffc020478e:	9dcfc0ef          	jal	ra,ffffffffc020096a <intr_enable>
ffffffffc0204792:	6522                	ld	a0,8(sp)
ffffffffc0204794:	bff1                	j	ffffffffc0204770 <do_wait.part.0+0x12e>
ffffffffc0204796:	9d4fc0ef          	jal	ra,ffffffffc020096a <intr_enable>
ffffffffc020479a:	b779                	j	ffffffffc0204728 <do_wait.part.0+0xe6>
        proc->parent->cptr = proc->optr;
ffffffffc020479c:	7018                	ld	a4,32(s0)
ffffffffc020479e:	fb7c                	sd	a5,240(a4)
ffffffffc02047a0:	bf9d                	j	ffffffffc0204716 <do_wait.part.0+0xd4>
    if (flag)
ffffffffc02047a2:	000b8463          	beqz	s7,ffffffffc02047aa <do_wait.part.0+0x168>
        intr_enable();
ffffffffc02047a6:	9c4fc0ef          	jal	ra,ffffffffc020096a <intr_enable>
                do_exit(-E_KILLED);
ffffffffc02047aa:	555d                	li	a0,-9
ffffffffc02047ac:	ce7ff0ef          	jal	ra,ffffffffc0204492 <do_exit>
    return pa2page(PADDR(kva));
ffffffffc02047b0:	00002617          	auipc	a2,0x2
ffffffffc02047b4:	3a860613          	addi	a2,a2,936 # ffffffffc0206b58 <default_pmm_manager+0xe0>
ffffffffc02047b8:	07700593          	li	a1,119
ffffffffc02047bc:	00002517          	auipc	a0,0x2
ffffffffc02047c0:	31c50513          	addi	a0,a0,796 # ffffffffc0206ad8 <default_pmm_manager+0x60>
ffffffffc02047c4:	c91fb0ef          	jal	ra,ffffffffc0200454 <__panic>
        panic("pa2page called with invalid pa");
ffffffffc02047c8:	00002617          	auipc	a2,0x2
ffffffffc02047cc:	3b860613          	addi	a2,a2,952 # ffffffffc0206b80 <default_pmm_manager+0x108>
ffffffffc02047d0:	06900593          	li	a1,105
ffffffffc02047d4:	00002517          	auipc	a0,0x2
ffffffffc02047d8:	30450513          	addi	a0,a0,772 # ffffffffc0206ad8 <default_pmm_manager+0x60>
ffffffffc02047dc:	c79fb0ef          	jal	ra,ffffffffc0200454 <__panic>
                    return -E_INVAL;
ffffffffc02047e0:	5575                	li	a0,-3
    if (flag)
ffffffffc02047e2:	f80b87e3          	beqz	s7,ffffffffc0204770 <do_wait.part.0+0x12e>
ffffffffc02047e6:	b75d                	j	ffffffffc020478c <do_wait.part.0+0x14a>

ffffffffc02047e8 <init_main>:
{
ffffffffc02047e8:	7179                	addi	sp,sp,-48
ffffffffc02047ea:	f406                	sd	ra,40(sp)
ffffffffc02047ec:	f022                	sd	s0,32(sp)
ffffffffc02047ee:	ec26                	sd	s1,24(sp)
ffffffffc02047f0:	e84a                	sd	s2,16(sp)
ffffffffc02047f2:	e44e                	sd	s3,8(sp)
ffffffffc02047f4:	84aa                	mv	s1,a0
    size_t nr_free_pages_store = nr_free_pages();
ffffffffc02047f6:	e62fd0ef          	jal	ra,ffffffffc0201e58 <nr_free_pages>
    memset(name, 0, sizeof(name));
ffffffffc02047fa:	4641                	li	a2,16
    cprintf("this initproc, pid = %d, name = \"%s\"\n", current->pid,
ffffffffc02047fc:	000dc917          	auipc	s2,0xdc
ffffffffc0204800:	a5493903          	ld	s2,-1452(s2) # ffffffffc02e0250 <current>
    memset(name, 0, sizeof(name));
ffffffffc0204804:	4581                	li	a1,0
    size_t nr_free_pages_store = nr_free_pages();
ffffffffc0204806:	842a                	mv	s0,a0
    memset(name, 0, sizeof(name));
ffffffffc0204808:	000dc517          	auipc	a0,0xdc
ffffffffc020480c:	9a050513          	addi	a0,a0,-1632 # ffffffffc02e01a8 <name.2>
    cprintf("this initproc, pid = %d, name = \"%s\"\n", current->pid,
ffffffffc0204810:	00492983          	lw	s3,4(s2)
    memset(name, 0, sizeof(name));
ffffffffc0204814:	62c010ef          	jal	ra,ffffffffc0205e40 <memset>
    return memcpy(name, proc->name, PROC_NAME_LEN);
ffffffffc0204818:	463d                	li	a2,15
ffffffffc020481a:	0b490593          	addi	a1,s2,180
ffffffffc020481e:	000dc517          	auipc	a0,0xdc
ffffffffc0204822:	98a50513          	addi	a0,a0,-1654 # ffffffffc02e01a8 <name.2>
ffffffffc0204826:	62c010ef          	jal	ra,ffffffffc0205e52 <memcpy>
ffffffffc020482a:	862a                	mv	a2,a0
    cprintf("this initproc, pid = %d, name = \"%s\"\n", current->pid,
ffffffffc020482c:	85ce                	mv	a1,s3
ffffffffc020482e:	00003517          	auipc	a0,0x3
ffffffffc0204832:	eea50513          	addi	a0,a0,-278 # ffffffffc0207718 <default_pmm_manager+0xca0>
ffffffffc0204836:	963fb0ef          	jal	ra,ffffffffc0200198 <cprintf>
    cprintf("To U: \"%s\".\n", (const char *)arg);
ffffffffc020483a:	85a6                	mv	a1,s1
ffffffffc020483c:	00003517          	auipc	a0,0x3
ffffffffc0204840:	f0450513          	addi	a0,a0,-252 # ffffffffc0207740 <default_pmm_manager+0xcc8>
ffffffffc0204844:	955fb0ef          	jal	ra,ffffffffc0200198 <cprintf>
    cprintf("To U: \"en.., Bye, Bye. :)\"\n");
ffffffffc0204848:	00003517          	auipc	a0,0x3
ffffffffc020484c:	f0850513          	addi	a0,a0,-248 # ffffffffc0207750 <default_pmm_manager+0xcd8>
ffffffffc0204850:	949fb0ef          	jal	ra,ffffffffc0200198 <cprintf>
    int ret = kernel_thread(user_main, NULL, 0);
ffffffffc0204854:	4601                	li	a2,0
ffffffffc0204856:	4581                	li	a1,0
ffffffffc0204858:	00001517          	auipc	a0,0x1
ffffffffc020485c:	ac450513          	addi	a0,a0,-1340 # ffffffffc020531c <user_main>
ffffffffc0204860:	be3ff0ef          	jal	ra,ffffffffc0204442 <kernel_thread>
    if (ret <= 0)
ffffffffc0204864:	14a05163          	blez	a0,ffffffffc02049a6 <init_main+0x1be>
    if (code_store != NULL &&
ffffffffc0204868:	4581                	li	a1,0
ffffffffc020486a:	4501                	li	a0,0
ffffffffc020486c:	dd7ff0ef          	jal	ra,ffffffffc0204642 <do_wait.part.0>
    while ((ret = do_wait(0, NULL)) == 0)
ffffffffc0204870:	dd65                	beqz	a0,ffffffffc0204868 <init_main+0x80>
    if (ret != -E_BAD_PROC)
ffffffffc0204872:	57f9                	li	a5,-2
ffffffffc0204874:	10f51c63          	bne	a0,a5,ffffffffc020498c <init_main+0x1a4>
    cprintf("all user-mode processes have quit.\n");
ffffffffc0204878:	00003517          	auipc	a0,0x3
ffffffffc020487c:	f5050513          	addi	a0,a0,-176 # ffffffffc02077c8 <default_pmm_manager+0xd50>
ffffffffc0204880:	919fb0ef          	jal	ra,ffffffffc0200198 <cprintf>
    assert(initproc->cptr == NULL);
ffffffffc0204884:	000dc797          	auipc	a5,0xdc
ffffffffc0204888:	9dc7b783          	ld	a5,-1572(a5) # ffffffffc02e0260 <initproc>
ffffffffc020488c:	7bf8                	ld	a4,240(a5)
ffffffffc020488e:	ef59                	bnez	a4,ffffffffc020492c <init_main+0x144>
    assert(initproc->yptr == NULL && initproc->optr == NULL);
ffffffffc0204890:	7ff8                	ld	a4,248(a5)
ffffffffc0204892:	ef2d                	bnez	a4,ffffffffc020490c <init_main+0x124>
ffffffffc0204894:	1007b703          	ld	a4,256(a5)
ffffffffc0204898:	eb35                	bnez	a4,ffffffffc020490c <init_main+0x124>
    assert(nr_process == 2);
ffffffffc020489a:	000dc697          	auipc	a3,0xdc
ffffffffc020489e:	9ce6a683          	lw	a3,-1586(a3) # ffffffffc02e0268 <nr_process>
ffffffffc02048a2:	4709                	li	a4,2
ffffffffc02048a4:	16e69d63          	bne	a3,a4,ffffffffc0204a1e <init_main+0x236>
    return list->next == list;
ffffffffc02048a8:	000dc717          	auipc	a4,0xdc
ffffffffc02048ac:	91070713          	addi	a4,a4,-1776 # ffffffffc02e01b8 <proc_list>
ffffffffc02048b0:	6714                	ld	a3,8(a4)
    assert(!list_empty(&proc_list));
ffffffffc02048b2:	14e68663          	beq	a3,a4,ffffffffc02049fe <init_main+0x216>
    assert(list_next(&proc_list) == &(initproc->list_link));
ffffffffc02048b6:	0c878613          	addi	a2,a5,200
ffffffffc02048ba:	12c69263          	bne	a3,a2,ffffffffc02049de <init_main+0x1f6>
    assert(list_prev(&proc_list) == &(initproc->list_link));
ffffffffc02048be:	6310                	ld	a2,0(a4)
ffffffffc02048c0:	0ed61f63          	bne	a2,a3,ffffffffc02049be <init_main+0x1d6>
    assert(list_next(&(initproc->list_link)) == &proc_list);
ffffffffc02048c4:	6bf4                	ld	a3,208(a5)
ffffffffc02048c6:	0ae69363          	bne	a3,a4,ffffffffc020496c <init_main+0x184>
    assert(list_prev(&(initproc->list_link)) == &proc_list);
ffffffffc02048ca:	67fc                	ld	a5,200(a5)
ffffffffc02048cc:	08e79063          	bne	a5,a4,ffffffffc020494c <init_main+0x164>
    size_t free_now = nr_free_pages();
ffffffffc02048d0:	d88fd0ef          	jal	ra,ffffffffc0201e58 <nr_free_pages>
ffffffffc02048d4:	862a                	mv	a2,a0
    if (nr_free_pages_store == free_now)
ffffffffc02048d6:	02a40463          	beq	s0,a0,ffffffffc02048fe <init_main+0x116>
        cprintf("init memory mismatch: before=%lu after=%lu\n",
ffffffffc02048da:	85a2                	mv	a1,s0
ffffffffc02048dc:	00003517          	auipc	a0,0x3
ffffffffc02048e0:	06c50513          	addi	a0,a0,108 # ffffffffc0207948 <default_pmm_manager+0xed0>
ffffffffc02048e4:	8b5fb0ef          	jal	ra,ffffffffc0200198 <cprintf>
    kmonitor(NULL);
ffffffffc02048e8:	4501                	li	a0,0
ffffffffc02048ea:	a23fb0ef          	jal	ra,ffffffffc020030c <kmonitor>
}
ffffffffc02048ee:	70a2                	ld	ra,40(sp)
ffffffffc02048f0:	7402                	ld	s0,32(sp)
ffffffffc02048f2:	64e2                	ld	s1,24(sp)
ffffffffc02048f4:	6942                	ld	s2,16(sp)
ffffffffc02048f6:	69a2                	ld	s3,8(sp)
ffffffffc02048f8:	4501                	li	a0,0
ffffffffc02048fa:	6145                	addi	sp,sp,48
ffffffffc02048fc:	8082                	ret
        cprintf("init check memory pass.\n");
ffffffffc02048fe:	00003517          	auipc	a0,0x3
ffffffffc0204902:	02a50513          	addi	a0,a0,42 # ffffffffc0207928 <default_pmm_manager+0xeb0>
ffffffffc0204906:	893fb0ef          	jal	ra,ffffffffc0200198 <cprintf>
ffffffffc020490a:	bff9                	j	ffffffffc02048e8 <init_main+0x100>
    assert(initproc->yptr == NULL && initproc->optr == NULL);
ffffffffc020490c:	00003697          	auipc	a3,0x3
ffffffffc0204910:	efc68693          	addi	a3,a3,-260 # ffffffffc0207808 <default_pmm_manager+0xd90>
ffffffffc0204914:	00002617          	auipc	a2,0x2
ffffffffc0204918:	db460613          	addi	a2,a2,-588 # ffffffffc02066c8 <commands+0x5f0>
ffffffffc020491c:	29800593          	li	a1,664
ffffffffc0204920:	00003517          	auipc	a0,0x3
ffffffffc0204924:	d5050513          	addi	a0,a0,-688 # ffffffffc0207670 <default_pmm_manager+0xbf8>
ffffffffc0204928:	b2dfb0ef          	jal	ra,ffffffffc0200454 <__panic>
    assert(initproc->cptr == NULL);
ffffffffc020492c:	00003697          	auipc	a3,0x3
ffffffffc0204930:	ec468693          	addi	a3,a3,-316 # ffffffffc02077f0 <default_pmm_manager+0xd78>
ffffffffc0204934:	00002617          	auipc	a2,0x2
ffffffffc0204938:	d9460613          	addi	a2,a2,-620 # ffffffffc02066c8 <commands+0x5f0>
ffffffffc020493c:	29700593          	li	a1,663
ffffffffc0204940:	00003517          	auipc	a0,0x3
ffffffffc0204944:	d3050513          	addi	a0,a0,-720 # ffffffffc0207670 <default_pmm_manager+0xbf8>
ffffffffc0204948:	b0dfb0ef          	jal	ra,ffffffffc0200454 <__panic>
    assert(list_prev(&(initproc->list_link)) == &proc_list);
ffffffffc020494c:	00003697          	auipc	a3,0x3
ffffffffc0204950:	fac68693          	addi	a3,a3,-84 # ffffffffc02078f8 <default_pmm_manager+0xe80>
ffffffffc0204954:	00002617          	auipc	a2,0x2
ffffffffc0204958:	d7460613          	addi	a2,a2,-652 # ffffffffc02066c8 <commands+0x5f0>
ffffffffc020495c:	29f00593          	li	a1,671
ffffffffc0204960:	00003517          	auipc	a0,0x3
ffffffffc0204964:	d1050513          	addi	a0,a0,-752 # ffffffffc0207670 <default_pmm_manager+0xbf8>
ffffffffc0204968:	aedfb0ef          	jal	ra,ffffffffc0200454 <__panic>
    assert(list_next(&(initproc->list_link)) == &proc_list);
ffffffffc020496c:	00003697          	auipc	a3,0x3
ffffffffc0204970:	f5c68693          	addi	a3,a3,-164 # ffffffffc02078c8 <default_pmm_manager+0xe50>
ffffffffc0204974:	00002617          	auipc	a2,0x2
ffffffffc0204978:	d5460613          	addi	a2,a2,-684 # ffffffffc02066c8 <commands+0x5f0>
ffffffffc020497c:	29e00593          	li	a1,670
ffffffffc0204980:	00003517          	auipc	a0,0x3
ffffffffc0204984:	cf050513          	addi	a0,a0,-784 # ffffffffc0207670 <default_pmm_manager+0xbf8>
ffffffffc0204988:	acdfb0ef          	jal	ra,ffffffffc0200454 <__panic>
        panic("init_main: do_wait failed with error %d.\n", ret);
ffffffffc020498c:	86aa                	mv	a3,a0
ffffffffc020498e:	00003617          	auipc	a2,0x3
ffffffffc0204992:	e0a60613          	addi	a2,a2,-502 # ffffffffc0207798 <default_pmm_manager+0xd20>
ffffffffc0204996:	29300593          	li	a1,659
ffffffffc020499a:	00003517          	auipc	a0,0x3
ffffffffc020499e:	cd650513          	addi	a0,a0,-810 # ffffffffc0207670 <default_pmm_manager+0xbf8>
ffffffffc02049a2:	ab3fb0ef          	jal	ra,ffffffffc0200454 <__panic>
        panic("init_main: failed to create user_main.\n");
ffffffffc02049a6:	00003617          	auipc	a2,0x3
ffffffffc02049aa:	dca60613          	addi	a2,a2,-566 # ffffffffc0207770 <default_pmm_manager+0xcf8>
ffffffffc02049ae:	28900593          	li	a1,649
ffffffffc02049b2:	00003517          	auipc	a0,0x3
ffffffffc02049b6:	cbe50513          	addi	a0,a0,-834 # ffffffffc0207670 <default_pmm_manager+0xbf8>
ffffffffc02049ba:	a9bfb0ef          	jal	ra,ffffffffc0200454 <__panic>
    assert(list_prev(&proc_list) == &(initproc->list_link));
ffffffffc02049be:	00003697          	auipc	a3,0x3
ffffffffc02049c2:	eda68693          	addi	a3,a3,-294 # ffffffffc0207898 <default_pmm_manager+0xe20>
ffffffffc02049c6:	00002617          	auipc	a2,0x2
ffffffffc02049ca:	d0260613          	addi	a2,a2,-766 # ffffffffc02066c8 <commands+0x5f0>
ffffffffc02049ce:	29d00593          	li	a1,669
ffffffffc02049d2:	00003517          	auipc	a0,0x3
ffffffffc02049d6:	c9e50513          	addi	a0,a0,-866 # ffffffffc0207670 <default_pmm_manager+0xbf8>
ffffffffc02049da:	a7bfb0ef          	jal	ra,ffffffffc0200454 <__panic>
    assert(list_next(&proc_list) == &(initproc->list_link));
ffffffffc02049de:	00003697          	auipc	a3,0x3
ffffffffc02049e2:	e8a68693          	addi	a3,a3,-374 # ffffffffc0207868 <default_pmm_manager+0xdf0>
ffffffffc02049e6:	00002617          	auipc	a2,0x2
ffffffffc02049ea:	ce260613          	addi	a2,a2,-798 # ffffffffc02066c8 <commands+0x5f0>
ffffffffc02049ee:	29c00593          	li	a1,668
ffffffffc02049f2:	00003517          	auipc	a0,0x3
ffffffffc02049f6:	c7e50513          	addi	a0,a0,-898 # ffffffffc0207670 <default_pmm_manager+0xbf8>
ffffffffc02049fa:	a5bfb0ef          	jal	ra,ffffffffc0200454 <__panic>
    assert(!list_empty(&proc_list));
ffffffffc02049fe:	00003697          	auipc	a3,0x3
ffffffffc0204a02:	e5268693          	addi	a3,a3,-430 # ffffffffc0207850 <default_pmm_manager+0xdd8>
ffffffffc0204a06:	00002617          	auipc	a2,0x2
ffffffffc0204a0a:	cc260613          	addi	a2,a2,-830 # ffffffffc02066c8 <commands+0x5f0>
ffffffffc0204a0e:	29b00593          	li	a1,667
ffffffffc0204a12:	00003517          	auipc	a0,0x3
ffffffffc0204a16:	c5e50513          	addi	a0,a0,-930 # ffffffffc0207670 <default_pmm_manager+0xbf8>
ffffffffc0204a1a:	a3bfb0ef          	jal	ra,ffffffffc0200454 <__panic>
    assert(nr_process == 2);
ffffffffc0204a1e:	00003697          	auipc	a3,0x3
ffffffffc0204a22:	e2268693          	addi	a3,a3,-478 # ffffffffc0207840 <default_pmm_manager+0xdc8>
ffffffffc0204a26:	00002617          	auipc	a2,0x2
ffffffffc0204a2a:	ca260613          	addi	a2,a2,-862 # ffffffffc02066c8 <commands+0x5f0>
ffffffffc0204a2e:	29900593          	li	a1,665
ffffffffc0204a32:	00003517          	auipc	a0,0x3
ffffffffc0204a36:	c3e50513          	addi	a0,a0,-962 # ffffffffc0207670 <default_pmm_manager+0xbf8>
ffffffffc0204a3a:	a1bfb0ef          	jal	ra,ffffffffc0200454 <__panic>

ffffffffc0204a3e <do_yield>:
    current->need_resched = 1;
ffffffffc0204a3e:	000dc797          	auipc	a5,0xdc
ffffffffc0204a42:	8127b783          	ld	a5,-2030(a5) # ffffffffc02e0250 <current>
ffffffffc0204a46:	4705                	li	a4,1
ffffffffc0204a48:	ef98                	sd	a4,24(a5)
}
ffffffffc0204a4a:	4501                	li	a0,0
ffffffffc0204a4c:	8082                	ret

ffffffffc0204a4e <do_kill>:
{
ffffffffc0204a4e:	7179                	addi	sp,sp,-48
    if (pid <= 0 || pid >= MAX_PID)
ffffffffc0204a50:	6789                	lui	a5,0x2
{
ffffffffc0204a52:	f406                	sd	ra,40(sp)
ffffffffc0204a54:	f022                	sd	s0,32(sp)
ffffffffc0204a56:	ec26                	sd	s1,24(sp)
    if (pid <= 0 || pid >= MAX_PID)
ffffffffc0204a58:	fff5071b          	addiw	a4,a0,-1
ffffffffc0204a5c:	17f9                	addi	a5,a5,-2
ffffffffc0204a5e:	0ae7ec63          	bltu	a5,a4,ffffffffc0204b16 <do_kill+0xc8>
ffffffffc0204a62:	842a                	mv	s0,a0
ffffffffc0204a64:	2501                	sext.w	a0,a0
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0204a66:	100027f3          	csrr	a5,sstatus
ffffffffc0204a6a:	8b89                	andi	a5,a5,2
    return 0;
ffffffffc0204a6c:	4481                	li	s1,0
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0204a6e:	efd1                	bnez	a5,ffffffffc0204b0a <do_kill+0xbc>
        list_entry_t *list = hash_list + pid_hashfn(pid), *le = list;
ffffffffc0204a70:	45a9                	li	a1,10
ffffffffc0204a72:	729000ef          	jal	ra,ffffffffc020599a <hash32>
ffffffffc0204a76:	02051793          	slli	a5,a0,0x20
ffffffffc0204a7a:	01c7d713          	srli	a4,a5,0x1c
ffffffffc0204a7e:	000d7517          	auipc	a0,0xd7
ffffffffc0204a82:	72a50513          	addi	a0,a0,1834 # ffffffffc02dc1a8 <hash_list>
ffffffffc0204a86:	972a                	add	a4,a4,a0
ffffffffc0204a88:	87ba                	mv	a5,a4
        while ((le = list_next(le)) != list)
ffffffffc0204a8a:	a029                	j	ffffffffc0204a94 <do_kill+0x46>
            if (proc->pid == pid)
ffffffffc0204a8c:	f2c7a683          	lw	a3,-212(a5) # 1f2c <_binary_obj___user_faultread_out_size-0x8204>
ffffffffc0204a90:	00868d63          	beq	a3,s0,ffffffffc0204aaa <do_kill+0x5c>
    return listelm->next;
ffffffffc0204a94:	679c                	ld	a5,8(a5)
        while ((le = list_next(le)) != list)
ffffffffc0204a96:	fef71be3          	bne	a4,a5,ffffffffc0204a8c <do_kill+0x3e>
    int ret = -E_INVAL;
ffffffffc0204a9a:	5475                	li	s0,-3
    if (flag)
ffffffffc0204a9c:	ecb9                	bnez	s1,ffffffffc0204afa <do_kill+0xac>
}
ffffffffc0204a9e:	70a2                	ld	ra,40(sp)
ffffffffc0204aa0:	8522                	mv	a0,s0
ffffffffc0204aa2:	7402                	ld	s0,32(sp)
ffffffffc0204aa4:	64e2                	ld	s1,24(sp)
ffffffffc0204aa6:	6145                	addi	sp,sp,48
ffffffffc0204aa8:	8082                	ret
            struct proc_struct *proc = le2proc(le, hash_link);
ffffffffc0204aaa:	f2878513          	addi	a0,a5,-216
        if (proc != NULL && proc != idleproc && proc != initproc)
ffffffffc0204aae:	000db717          	auipc	a4,0xdb
ffffffffc0204ab2:	7aa73703          	ld	a4,1962(a4) # ffffffffc02e0258 <idleproc>
ffffffffc0204ab6:	fea702e3          	beq	a4,a0,ffffffffc0204a9a <do_kill+0x4c>
ffffffffc0204aba:	000db717          	auipc	a4,0xdb
ffffffffc0204abe:	7a673703          	ld	a4,1958(a4) # ffffffffc02e0260 <initproc>
    int ret = -E_INVAL;
ffffffffc0204ac2:	5475                	li	s0,-3
        if (proc != NULL && proc != idleproc && proc != initproc)
ffffffffc0204ac4:	fca70ce3          	beq	a4,a0,ffffffffc0204a9c <do_kill+0x4e>
            if (proc->state == PROC_ZOMBIE || (proc->flags & PF_EXITING))
ffffffffc0204ac8:	f287a703          	lw	a4,-216(a5)
ffffffffc0204acc:	468d                	li	a3,3
                ret = -E_KILLED;
ffffffffc0204ace:	545d                	li	s0,-9
            if (proc->state == PROC_ZOMBIE || (proc->flags & PF_EXITING))
ffffffffc0204ad0:	fcd706e3          	beq	a4,a3,ffffffffc0204a9c <do_kill+0x4e>
ffffffffc0204ad4:	fd87a683          	lw	a3,-40(a5)
ffffffffc0204ad8:	0016f613          	andi	a2,a3,1
ffffffffc0204adc:	f261                	bnez	a2,ffffffffc0204a9c <do_kill+0x4e>
                proc->flags |= PF_EXITING;
ffffffffc0204ade:	0016e693          	ori	a3,a3,1
ffffffffc0204ae2:	fcd7ac23          	sw	a3,-40(a5)
                if (proc->state == PROC_SLEEPING && (proc->wait_state & WT_INTERRUPTED))
ffffffffc0204ae6:	4685                	li	a3,1
                ret = 0;
ffffffffc0204ae8:	4401                	li	s0,0
                if (proc->state == PROC_SLEEPING && (proc->wait_state & WT_INTERRUPTED))
ffffffffc0204aea:	fad719e3          	bne	a4,a3,ffffffffc0204a9c <do_kill+0x4e>
ffffffffc0204aee:	4bdc                	lw	a5,20(a5)
ffffffffc0204af0:	fa07d6e3          	bgez	a5,ffffffffc0204a9c <do_kill+0x4e>
                    wakeup_proc(proc);
ffffffffc0204af4:	30f000ef          	jal	ra,ffffffffc0205602 <wakeup_proc>
ffffffffc0204af8:	d0dd                	beqz	s1,ffffffffc0204a9e <do_kill+0x50>
        intr_enable();
ffffffffc0204afa:	e71fb0ef          	jal	ra,ffffffffc020096a <intr_enable>
}
ffffffffc0204afe:	70a2                	ld	ra,40(sp)
ffffffffc0204b00:	8522                	mv	a0,s0
ffffffffc0204b02:	7402                	ld	s0,32(sp)
ffffffffc0204b04:	64e2                	ld	s1,24(sp)
ffffffffc0204b06:	6145                	addi	sp,sp,48
ffffffffc0204b08:	8082                	ret
ffffffffc0204b0a:	e42a                	sd	a0,8(sp)
        intr_disable();
ffffffffc0204b0c:	e65fb0ef          	jal	ra,ffffffffc0200970 <intr_disable>
        return 1;
ffffffffc0204b10:	6522                	ld	a0,8(sp)
ffffffffc0204b12:	4485                	li	s1,1
ffffffffc0204b14:	bfb1                	j	ffffffffc0204a70 <do_kill+0x22>
        return -E_INVAL;
ffffffffc0204b16:	5475                	li	s0,-3
ffffffffc0204b18:	b759                	j	ffffffffc0204a9e <do_kill+0x50>

ffffffffc0204b1a <proc_init>:
{
ffffffffc0204b1a:	7179                	addi	sp,sp,-48
ffffffffc0204b1c:	ec26                	sd	s1,24(sp)
    elm->prev = elm->next = elm;
ffffffffc0204b1e:	000db797          	auipc	a5,0xdb
ffffffffc0204b22:	69a78793          	addi	a5,a5,1690 # ffffffffc02e01b8 <proc_list>
ffffffffc0204b26:	f406                	sd	ra,40(sp)
ffffffffc0204b28:	f022                	sd	s0,32(sp)
ffffffffc0204b2a:	e84a                	sd	s2,16(sp)
ffffffffc0204b2c:	e44e                	sd	s3,8(sp)
ffffffffc0204b2e:	000d7497          	auipc	s1,0xd7
ffffffffc0204b32:	67a48493          	addi	s1,s1,1658 # ffffffffc02dc1a8 <hash_list>
ffffffffc0204b36:	e79c                	sd	a5,8(a5)
ffffffffc0204b38:	e39c                	sd	a5,0(a5)
    for (int i = 0; i < HASH_LIST_SIZE; i++) {
ffffffffc0204b3a:	000db717          	auipc	a4,0xdb
ffffffffc0204b3e:	66e70713          	addi	a4,a4,1646 # ffffffffc02e01a8 <name.2>
ffffffffc0204b42:	87a6                	mv	a5,s1
ffffffffc0204b44:	e79c                	sd	a5,8(a5)
ffffffffc0204b46:	e39c                	sd	a5,0(a5)
ffffffffc0204b48:	07c1                	addi	a5,a5,16
ffffffffc0204b4a:	fee79de3          	bne	a5,a4,ffffffffc0204b44 <proc_init+0x2a>
    if ((idleproc = alloc_proc()) == NULL) {
ffffffffc0204b4e:	b6aff0ef          	jal	ra,ffffffffc0203eb8 <alloc_proc>
ffffffffc0204b52:	000db917          	auipc	s2,0xdb
ffffffffc0204b56:	70690913          	addi	s2,s2,1798 # ffffffffc02e0258 <idleproc>
ffffffffc0204b5a:	00a93023          	sd	a0,0(s2)
ffffffffc0204b5e:	10050363          	beqz	a0,ffffffffc0204c64 <proc_init+0x14a>
    idleproc->state = PROC_RUNNABLE;
ffffffffc0204b62:	4789                	li	a5,2
ffffffffc0204b64:	e11c                	sd	a5,0(a0)
    idleproc->kstack = (uintptr_t)bootstack;
ffffffffc0204b66:	00004797          	auipc	a5,0x4
ffffffffc0204b6a:	49a78793          	addi	a5,a5,1178 # ffffffffc0209000 <bootstack>
    idleproc->need_resched = 1;
ffffffffc0204b6e:	4405                	li	s0,1
    idleproc->kstack = (uintptr_t)bootstack;
ffffffffc0204b70:	e91c                	sd	a5,16(a0)
    memset(proc->name, 0, sizeof(proc->name));
ffffffffc0204b72:	0b450993          	addi	s3,a0,180
    idleproc->pgdir = boot_pgdir_pa;
ffffffffc0204b76:	000db797          	auipc	a5,0xdb
ffffffffc0204b7a:	6aa7b783          	ld	a5,1706(a5) # ffffffffc02e0220 <boot_pgdir_pa>
ffffffffc0204b7e:	f55c                	sd	a5,168(a0)
    idleproc->need_resched = 1;
ffffffffc0204b80:	ed00                	sd	s0,24(a0)
    memset(proc->name, 0, sizeof(proc->name));
ffffffffc0204b82:	4641                	li	a2,16
ffffffffc0204b84:	4581                	li	a1,0
    idleproc->runs = 0;
ffffffffc0204b86:	00052423          	sw	zero,8(a0)
    memset(proc->name, 0, sizeof(proc->name));
ffffffffc0204b8a:	854e                	mv	a0,s3
ffffffffc0204b8c:	2b4010ef          	jal	ra,ffffffffc0205e40 <memset>
    return memcpy(proc->name, name, PROC_NAME_LEN);
ffffffffc0204b90:	463d                	li	a2,15
ffffffffc0204b92:	00003597          	auipc	a1,0x3
ffffffffc0204b96:	e0658593          	addi	a1,a1,-506 # ffffffffc0207998 <default_pmm_manager+0xf20>
ffffffffc0204b9a:	854e                	mv	a0,s3
ffffffffc0204b9c:	2b6010ef          	jal	ra,ffffffffc0205e52 <memcpy>
    current = idleproc;
ffffffffc0204ba0:	00093783          	ld	a5,0(s2)
    int pid = kernel_thread(init_main, "Hello world!!", 0);
ffffffffc0204ba4:	4601                	li	a2,0
ffffffffc0204ba6:	00003597          	auipc	a1,0x3
ffffffffc0204baa:	dfa58593          	addi	a1,a1,-518 # ffffffffc02079a0 <default_pmm_manager+0xf28>
ffffffffc0204bae:	00000517          	auipc	a0,0x0
ffffffffc0204bb2:	c3a50513          	addi	a0,a0,-966 # ffffffffc02047e8 <init_main>
    current = idleproc;
ffffffffc0204bb6:	000db717          	auipc	a4,0xdb
ffffffffc0204bba:	68f73d23          	sd	a5,1690(a4) # ffffffffc02e0250 <current>
    nr_process = 1;
ffffffffc0204bbe:	000db797          	auipc	a5,0xdb
ffffffffc0204bc2:	6a87a523          	sw	s0,1706(a5) # ffffffffc02e0268 <nr_process>
    int pid = kernel_thread(init_main, "Hello world!!", 0);
ffffffffc0204bc6:	87dff0ef          	jal	ra,ffffffffc0204442 <kernel_thread>
ffffffffc0204bca:	842a                	mv	s0,a0
    if (pid <= 0) {
ffffffffc0204bcc:	0aa05863          	blez	a0,ffffffffc0204c7c <proc_init+0x162>
    if (0 < pid && pid < MAX_PID)
ffffffffc0204bd0:	6789                	lui	a5,0x2
ffffffffc0204bd2:	fff5071b          	addiw	a4,a0,-1
ffffffffc0204bd6:	17f9                	addi	a5,a5,-2
ffffffffc0204bd8:	2501                	sext.w	a0,a0
ffffffffc0204bda:	02e7e363          	bltu	a5,a4,ffffffffc0204c00 <proc_init+0xe6>
        list_entry_t *list = hash_list + pid_hashfn(pid), *le = list;
ffffffffc0204bde:	45a9                	li	a1,10
ffffffffc0204be0:	5bb000ef          	jal	ra,ffffffffc020599a <hash32>
ffffffffc0204be4:	02051793          	slli	a5,a0,0x20
ffffffffc0204be8:	01c7d693          	srli	a3,a5,0x1c
ffffffffc0204bec:	96a6                	add	a3,a3,s1
ffffffffc0204bee:	87b6                	mv	a5,a3
        while ((le = list_next(le)) != list)
ffffffffc0204bf0:	a029                	j	ffffffffc0204bfa <proc_init+0xe0>
            if (proc->pid == pid)
ffffffffc0204bf2:	f2c7a703          	lw	a4,-212(a5) # 1f2c <_binary_obj___user_faultread_out_size-0x8204>
ffffffffc0204bf6:	02e40963          	beq	s0,a4,ffffffffc0204c28 <proc_init+0x10e>
    return listelm->next;
ffffffffc0204bfa:	679c                	ld	a5,8(a5)
        while ((le = list_next(le)) != list)
ffffffffc0204bfc:	fef69be3          	bne	a3,a5,ffffffffc0204bf2 <proc_init+0xd8>
    initproc = find_proc(pid);
ffffffffc0204c00:	000db797          	auipc	a5,0xdb
ffffffffc0204c04:	6607b023          	sd	zero,1632(a5) # ffffffffc02e0260 <initproc>
    assert(initproc != NULL && initproc->pid == 1);
ffffffffc0204c08:	00003697          	auipc	a3,0x3
ffffffffc0204c0c:	dc868693          	addi	a3,a3,-568 # ffffffffc02079d0 <default_pmm_manager+0xf58>
ffffffffc0204c10:	00002617          	auipc	a2,0x2
ffffffffc0204c14:	ab860613          	addi	a2,a2,-1352 # ffffffffc02066c8 <commands+0x5f0>
ffffffffc0204c18:	25b00593          	li	a1,603
ffffffffc0204c1c:	00003517          	auipc	a0,0x3
ffffffffc0204c20:	a5450513          	addi	a0,a0,-1452 # ffffffffc0207670 <default_pmm_manager+0xbf8>
ffffffffc0204c24:	831fb0ef          	jal	ra,ffffffffc0200454 <__panic>
            struct proc_struct *proc = le2proc(le, hash_link);
ffffffffc0204c28:	f2878713          	addi	a4,a5,-216
    initproc = find_proc(pid);
ffffffffc0204c2c:	000db697          	auipc	a3,0xdb
ffffffffc0204c30:	62e6ba23          	sd	a4,1588(a3) # ffffffffc02e0260 <initproc>
    assert(initproc != NULL && initproc->pid == 1);
ffffffffc0204c34:	4705                	li	a4,1
ffffffffc0204c36:	fce419e3          	bne	s0,a4,ffffffffc0204c08 <proc_init+0xee>
    memset(proc->name, 0, sizeof(proc->name));
ffffffffc0204c3a:	fdc78413          	addi	s0,a5,-36
ffffffffc0204c3e:	4641                	li	a2,16
ffffffffc0204c40:	4581                	li	a1,0
ffffffffc0204c42:	8522                	mv	a0,s0
ffffffffc0204c44:	1fc010ef          	jal	ra,ffffffffc0205e40 <memset>
    return memcpy(proc->name, name, PROC_NAME_LEN);
ffffffffc0204c48:	8522                	mv	a0,s0
}
ffffffffc0204c4a:	7402                	ld	s0,32(sp)
ffffffffc0204c4c:	70a2                	ld	ra,40(sp)
ffffffffc0204c4e:	64e2                	ld	s1,24(sp)
ffffffffc0204c50:	6942                	ld	s2,16(sp)
ffffffffc0204c52:	69a2                	ld	s3,8(sp)
    return memcpy(proc->name, name, PROC_NAME_LEN);
ffffffffc0204c54:	463d                	li	a2,15
ffffffffc0204c56:	00003597          	auipc	a1,0x3
ffffffffc0204c5a:	da258593          	addi	a1,a1,-606 # ffffffffc02079f8 <default_pmm_manager+0xf80>
}
ffffffffc0204c5e:	6145                	addi	sp,sp,48
    return memcpy(proc->name, name, PROC_NAME_LEN);
ffffffffc0204c60:	1f20106f          	j	ffffffffc0205e52 <memcpy>
        panic("cannot allocate idleproc.\n");
ffffffffc0204c64:	00003617          	auipc	a2,0x3
ffffffffc0204c68:	d1460613          	addi	a2,a2,-748 # ffffffffc0207978 <default_pmm_manager+0xf00>
ffffffffc0204c6c:	24a00593          	li	a1,586
ffffffffc0204c70:	00003517          	auipc	a0,0x3
ffffffffc0204c74:	a0050513          	addi	a0,a0,-1536 # ffffffffc0207670 <default_pmm_manager+0xbf8>
ffffffffc0204c78:	fdcfb0ef          	jal	ra,ffffffffc0200454 <__panic>
        panic("cannot create initproc.\n");
ffffffffc0204c7c:	00003617          	auipc	a2,0x3
ffffffffc0204c80:	d3460613          	addi	a2,a2,-716 # ffffffffc02079b0 <default_pmm_manager+0xf38>
ffffffffc0204c84:	25800593          	li	a1,600
ffffffffc0204c88:	00003517          	auipc	a0,0x3
ffffffffc0204c8c:	9e850513          	addi	a0,a0,-1560 # ffffffffc0207670 <default_pmm_manager+0xbf8>
ffffffffc0204c90:	fc4fb0ef          	jal	ra,ffffffffc0200454 <__panic>

ffffffffc0204c94 <cpu_idle>:
cpu_idle(void) {
ffffffffc0204c94:	1141                	addi	sp,sp,-16
ffffffffc0204c96:	e022                	sd	s0,0(sp)
ffffffffc0204c98:	e406                	sd	ra,8(sp)
ffffffffc0204c9a:	000db417          	auipc	s0,0xdb
ffffffffc0204c9e:	5b640413          	addi	s0,s0,1462 # ffffffffc02e0250 <current>
        if (current->need_resched) {
ffffffffc0204ca2:	6018                	ld	a4,0(s0)
ffffffffc0204ca4:	6f1c                	ld	a5,24(a4)
ffffffffc0204ca6:	dffd                	beqz	a5,ffffffffc0204ca4 <cpu_idle+0x10>
            schedule();
ffffffffc0204ca8:	20d000ef          	jal	ra,ffffffffc02056b4 <schedule>
ffffffffc0204cac:	bfdd                	j	ffffffffc0204ca2 <cpu_idle+0xe>

ffffffffc0204cae <proc_run>:
proc_run(struct proc_struct *proc) {
ffffffffc0204cae:	7179                	addi	sp,sp,-48
ffffffffc0204cb0:	ec4a                	sd	s2,24(sp)
    if (proc != current) {
ffffffffc0204cb2:	000db917          	auipc	s2,0xdb
ffffffffc0204cb6:	59e90913          	addi	s2,s2,1438 # ffffffffc02e0250 <current>
proc_run(struct proc_struct *proc) {
ffffffffc0204cba:	f026                	sd	s1,32(sp)
    if (proc != current) {
ffffffffc0204cbc:	00093483          	ld	s1,0(s2)
proc_run(struct proc_struct *proc) {
ffffffffc0204cc0:	f406                	sd	ra,40(sp)
ffffffffc0204cc2:	e84e                	sd	s3,16(sp)
    if (proc != current) {
ffffffffc0204cc4:	02a48a63          	beq	s1,a0,ffffffffc0204cf8 <proc_run+0x4a>
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0204cc8:	100027f3          	csrr	a5,sstatus
ffffffffc0204ccc:	8b89                	andi	a5,a5,2
    return 0;
ffffffffc0204cce:	4981                	li	s3,0
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0204cd0:	e3a9                	bnez	a5,ffffffffc0204d12 <proc_run+0x64>
            write_csr(satp, ((uintptr_t)SATP_MODE_SV39 << 60) |
ffffffffc0204cd2:	755c                	ld	a5,168(a0)
ffffffffc0204cd4:	577d                	li	a4,-1
ffffffffc0204cd6:	177e                	slli	a4,a4,0x3f
ffffffffc0204cd8:	83b1                	srli	a5,a5,0xc
            current = proc;
ffffffffc0204cda:	00a93023          	sd	a0,0(s2)
            write_csr(satp, ((uintptr_t)SATP_MODE_SV39 << 60) |
ffffffffc0204cde:	8fd9                	or	a5,a5,a4
ffffffffc0204ce0:	18079073          	csrw	satp,a5
    asm volatile("sfence.vma");
ffffffffc0204ce4:	12000073          	sfence.vma
            switch_to(&(prev->context), &(next->context));
ffffffffc0204ce8:	03050593          	addi	a1,a0,48
ffffffffc0204cec:	03048513          	addi	a0,s1,48
ffffffffc0204cf0:	750000ef          	jal	ra,ffffffffc0205440 <switch_to>
    if (flag)
ffffffffc0204cf4:	00099863          	bnez	s3,ffffffffc0204d04 <proc_run+0x56>
}
ffffffffc0204cf8:	70a2                	ld	ra,40(sp)
ffffffffc0204cfa:	7482                	ld	s1,32(sp)
ffffffffc0204cfc:	6962                	ld	s2,24(sp)
ffffffffc0204cfe:	69c2                	ld	s3,16(sp)
ffffffffc0204d00:	6145                	addi	sp,sp,48
ffffffffc0204d02:	8082                	ret
ffffffffc0204d04:	70a2                	ld	ra,40(sp)
ffffffffc0204d06:	7482                	ld	s1,32(sp)
ffffffffc0204d08:	6962                	ld	s2,24(sp)
ffffffffc0204d0a:	69c2                	ld	s3,16(sp)
ffffffffc0204d0c:	6145                	addi	sp,sp,48
        intr_enable();
ffffffffc0204d0e:	c5dfb06f          	j	ffffffffc020096a <intr_enable>
ffffffffc0204d12:	e42a                	sd	a0,8(sp)
        intr_disable();
ffffffffc0204d14:	c5dfb0ef          	jal	ra,ffffffffc0200970 <intr_disable>
        return 1;
ffffffffc0204d18:	6522                	ld	a0,8(sp)
ffffffffc0204d1a:	4985                	li	s3,1
ffffffffc0204d1c:	bf5d                	j	ffffffffc0204cd2 <proc_run+0x24>

ffffffffc0204d1e <do_execve>:
    struct mm_struct *mm = current->mm;
ffffffffc0204d1e:	000db797          	auipc	a5,0xdb
ffffffffc0204d22:	53278793          	addi	a5,a5,1330 # ffffffffc02e0250 <current>
ffffffffc0204d26:	639c                	ld	a5,0(a5)
{
ffffffffc0204d28:	7169                	addi	sp,sp,-304
ffffffffc0204d2a:	fdd6                	sd	s5,248(sp)
ffffffffc0204d2c:	f606                	sd	ra,296(sp)
ffffffffc0204d2e:	f222                	sd	s0,288(sp)
ffffffffc0204d30:	ee26                	sd	s1,280(sp)
ffffffffc0204d32:	ea4a                	sd	s2,272(sp)
ffffffffc0204d34:	e64e                	sd	s3,264(sp)
ffffffffc0204d36:	e252                	sd	s4,256(sp)
ffffffffc0204d38:	f9da                	sd	s6,240(sp)
ffffffffc0204d3a:	f5de                	sd	s7,232(sp)
ffffffffc0204d3c:	f1e2                	sd	s8,224(sp)
ffffffffc0204d3e:	ede6                	sd	s9,216(sp)
ffffffffc0204d40:	e9ea                	sd	s10,208(sp)
ffffffffc0204d42:	e5ee                	sd	s11,200(sp)
    struct mm_struct *mm = current->mm;
ffffffffc0204d44:	0287ba83          	ld	s5,40(a5)
    if (name == NULL || binary == NULL || size == 0 || len == 0)
ffffffffc0204d48:	4c050863          	beqz	a0,ffffffffc0205218 <do_execve+0x4fa>
ffffffffc0204d4c:	84b2                	mv	s1,a2
ffffffffc0204d4e:	4c060563          	beqz	a2,ffffffffc0205218 <do_execve+0x4fa>
ffffffffc0204d52:	89b6                	mv	s3,a3
ffffffffc0204d54:	4c068263          	beqz	a3,ffffffffc0205218 <do_execve+0x4fa>
ffffffffc0204d58:	842e                	mv	s0,a1
ffffffffc0204d5a:	4a058f63          	beqz	a1,ffffffffc0205218 <do_execve+0x4fa>
ffffffffc0204d5e:	892a                	mv	s2,a0
    memset(local_name, 0, sizeof(local_name));
ffffffffc0204d60:	4641                	li	a2,16
ffffffffc0204d62:	4581                	li	a1,0
ffffffffc0204d64:	1828                	addi	a0,sp,56
ffffffffc0204d66:	0da010ef          	jal	ra,ffffffffc0205e40 <memset>
    size_t name_len = len > PROC_NAME_LEN ? PROC_NAME_LEN : len;
ffffffffc0204d6a:	47bd                	li	a5,15
ffffffffc0204d6c:	86a2                	mv	a3,s0
ffffffffc0204d6e:	4287e863          	bltu	a5,s0,ffffffffc020519e <do_execve+0x480>
    if (!copy_from_user(mm, local_name, name, name_len, 0))
ffffffffc0204d72:	4701                	li	a4,0
ffffffffc0204d74:	864a                	mv	a2,s2
ffffffffc0204d76:	182c                	addi	a1,sp,56
ffffffffc0204d78:	8556                	mv	a0,s5
ffffffffc0204d7a:	8d0ff0ef          	jal	ra,ffffffffc0203e4a <copy_from_user>
ffffffffc0204d7e:	48050d63          	beqz	a0,ffffffffc0205218 <do_execve+0x4fa>
        if (!user_mem_check(mm, (uintptr_t)binary, size, 0))
ffffffffc0204d82:	4681                	li	a3,0
ffffffffc0204d84:	864e                	mv	a2,s3
ffffffffc0204d86:	85a6                	mv	a1,s1
    if (mm != NULL)
ffffffffc0204d88:	420a8c63          	beqz	s5,ffffffffc02051c0 <do_execve+0x4a2>
        if (!user_mem_check(mm, (uintptr_t)binary, size, 0))
ffffffffc0204d8c:	8556                	mv	a0,s5
ffffffffc0204d8e:	828ff0ef          	jal	ra,ffffffffc0203db6 <user_mem_check>
ffffffffc0204d92:	48050363          	beqz	a0,ffffffffc0205218 <do_execve+0x4fa>
        npages = (size - 1) / PGSIZE + 1;
ffffffffc0204d96:	fff98793          	addi	a5,s3,-1
ffffffffc0204d9a:	83b1                	srli	a5,a5,0xc
ffffffffc0204d9c:	0785                	addi	a5,a5,1
        staged = alloc_pages(npages);
ffffffffc0204d9e:	853e                	mv	a0,a5
        npages = (size - 1) / PGSIZE + 1;
ffffffffc0204da0:	f03e                	sd	a5,32(sp)
        staged = alloc_pages(npages);
ffffffffc0204da2:	838fd0ef          	jal	ra,ffffffffc0201dda <alloc_pages>
ffffffffc0204da6:	ec2a                	sd	a0,24(sp)
        if (staged == NULL)
ffffffffc0204da8:	48050763          	beqz	a0,ffffffffc0205236 <do_execve+0x518>
    return page - pages + nbase;
ffffffffc0204dac:	000db697          	auipc	a3,0xdb
ffffffffc0204db0:	48c6b683          	ld	a3,1164(a3) # ffffffffc02e0238 <pages>
ffffffffc0204db4:	40d506b3          	sub	a3,a0,a3
ffffffffc0204db8:	8699                	srai	a3,a3,0x6
    return KADDR(page2pa(page));
ffffffffc0204dba:	597d                	li	s2,-1
    return page - pages + nbase;
ffffffffc0204dbc:	00004417          	auipc	s0,0x4
ffffffffc0204dc0:	92c43403          	ld	s0,-1748(s0) # ffffffffc02086e8 <nbase>
ffffffffc0204dc4:	96a2                	add	a3,a3,s0
    return KADDR(page2pa(page));
ffffffffc0204dc6:	00c95793          	srli	a5,s2,0xc
ffffffffc0204dca:	8ff5                	and	a5,a5,a3
ffffffffc0204dcc:	000db717          	auipc	a4,0xdb
ffffffffc0204dd0:	46473703          	ld	a4,1124(a4) # ffffffffc02e0230 <npage>
    return page2ppn(page) << PGSHIFT;
ffffffffc0204dd4:	06b2                	slli	a3,a3,0xc
    return KADDR(page2pa(page));
ffffffffc0204dd6:	46e7f463          	bgeu	a5,a4,ffffffffc020523e <do_execve+0x520>
ffffffffc0204dda:	000db417          	auipc	s0,0xdb
ffffffffc0204dde:	46e43403          	ld	s0,1134(s0) # ffffffffc02e0248 <va_pa_offset>
ffffffffc0204de2:	9436                	add	s0,s0,a3
        if (!copy_from_user(mm, image, binary, size, 0))
ffffffffc0204de4:	4701                	li	a4,0
ffffffffc0204de6:	86ce                	mv	a3,s3
ffffffffc0204de8:	8626                	mv	a2,s1
ffffffffc0204dea:	85a2                	mv	a1,s0
ffffffffc0204dec:	8556                	mv	a0,s5
ffffffffc0204dee:	85cff0ef          	jal	ra,ffffffffc0203e4a <copy_from_user>
ffffffffc0204df2:	e022                	sd	s0,0(sp)
ffffffffc0204df4:	40050e63          	beqz	a0,ffffffffc0205210 <do_execve+0x4f2>
        current->mm = NULL;
ffffffffc0204df8:	000db797          	auipc	a5,0xdb
ffffffffc0204dfc:	45878793          	addi	a5,a5,1112 # ffffffffc02e0250 <current>
ffffffffc0204e00:	6398                	ld	a4,0(a5)
        current->pgdir = boot_pgdir_pa;
ffffffffc0204e02:	000db697          	auipc	a3,0xdb
ffffffffc0204e06:	41e6b683          	ld	a3,1054(a3) # ffffffffc02e0220 <boot_pgdir_pa>
        write_csr(satp, ((uintptr_t)SATP_MODE_SV39 << 60) |
ffffffffc0204e0a:	00c6d793          	srli	a5,a3,0xc
ffffffffc0204e0e:	197e                	slli	s2,s2,0x3f
        current->mm = NULL;
ffffffffc0204e10:	02073423          	sd	zero,40(a4)
        current->pgdir = boot_pgdir_pa;
ffffffffc0204e14:	f754                	sd	a3,168(a4)
        write_csr(satp, ((uintptr_t)SATP_MODE_SV39 << 60) |
ffffffffc0204e16:	0127e933          	or	s2,a5,s2
ffffffffc0204e1a:	18091073          	csrw	satp,s2
    asm volatile("sfence.vma");
ffffffffc0204e1e:	12000073          	sfence.vma
ffffffffc0204e22:	030aa783          	lw	a5,48(s5) # ffffffff80000030 <_binary_obj___user_matrix_out_size+0xffffffff7fff3738>
ffffffffc0204e26:	fff7871b          	addiw	a4,a5,-1
ffffffffc0204e2a:	02eaa823          	sw	a4,48(s5)
        if (mm_count_dec(mm) == 0)
ffffffffc0204e2e:	36070f63          	beqz	a4,ffffffffc02051ac <do_execve+0x48e>
    if (binary == NULL || size < sizeof(struct elfhdr))
ffffffffc0204e32:	3e040963          	beqz	s0,ffffffffc0205224 <do_execve+0x506>
ffffffffc0204e36:	03f00793          	li	a5,63
ffffffffc0204e3a:	3f37f563          	bgeu	a5,s3,ffffffffc0205224 <do_execve+0x506>
    memcpy(&elf, binary, sizeof(struct elfhdr));
ffffffffc0204e3e:	04000613          	li	a2,64
ffffffffc0204e42:	85a2                	mv	a1,s0
ffffffffc0204e44:	0108                	addi	a0,sp,128
ffffffffc0204e46:	00c010ef          	jal	ra,ffffffffc0205e52 <memcpy>
        elf.e_elf[1] != 1 ||  // ELFDATA2LSB
ffffffffc0204e4a:	678a                	ld	a5,128(sp)
    if (elf.e_magic != ELF_MAGIC ||
ffffffffc0204e4c:	00004717          	auipc	a4,0x4
ffffffffc0204e50:	8a473703          	ld	a4,-1884(a4) # ffffffffc02086f0 <nbase+0x8>
        elf.e_elf[1] != 1 ||  // ELFDATA2LSB
ffffffffc0204e54:	07a2                	slli	a5,a5,0x8
ffffffffc0204e56:	83a1                	srli	a5,a5,0x8
    if (elf.e_magic != ELF_MAGIC ||
ffffffffc0204e58:	3ce79663          	bne	a5,a4,ffffffffc0205224 <do_execve+0x506>
        elf.e_machine != 243 ||  // EM_RISCV
ffffffffc0204e5c:	100f37b7          	lui	a5,0x100f3
ffffffffc0204e60:	674a                	ld	a4,144(sp)
ffffffffc0204e62:	0792                	slli	a5,a5,0x4
ffffffffc0204e64:	0789                	addi	a5,a5,2
ffffffffc0204e66:	3af71f63          	bne	a4,a5,ffffffffc0205224 <do_execve+0x506>
        elf.e_ehsize != sizeof(struct elfhdr) ||
ffffffffc0204e6a:	774a                	ld	a4,176(sp)
ffffffffc0204e6c:	5a7d                	li	s4,-1
ffffffffc0204e6e:	020a1793          	slli	a5,s4,0x20
ffffffffc0204e72:	8f7d                	and	a4,a4,a5
ffffffffc0204e74:	0e0017b7          	lui	a5,0xe001
ffffffffc0204e78:	07ea                	slli	a5,a5,0x1a
ffffffffc0204e7a:	3af71263          	bne	a4,a5,ffffffffc020521e <do_execve+0x500>
        elf.e_phnum == 0 ||
ffffffffc0204e7e:	0b815703          	lhu	a4,184(sp)
        elf.e_phentsize != sizeof(struct proghdr) ||
ffffffffc0204e82:	38070e63          	beqz	a4,ffffffffc020521e <do_execve+0x500>
        elf.e_phoff > size ||
ffffffffc0204e86:	778a                	ld	a5,160(sp)
        elf.e_phnum == 0 ||
ffffffffc0204e88:	38f9eb63          	bltu	s3,a5,ffffffffc020521e <do_execve+0x500>
        elf.e_phnum > (size - elf.e_phoff) / sizeof(struct proghdr))
ffffffffc0204e8c:	40f987b3          	sub	a5,s3,a5
ffffffffc0204e90:	03800693          	li	a3,56
ffffffffc0204e94:	02d7d7b3          	divu	a5,a5,a3
        elf.e_phoff > size ||
ffffffffc0204e98:	38e7e363          	bltu	a5,a4,ffffffffc020521e <do_execve+0x500>
    if ((mm = mm_create()) == NULL)
ffffffffc0204e9c:	853fe0ef          	jal	ra,ffffffffc02036ee <mm_create>
ffffffffc0204ea0:	842a                	mv	s0,a0
ffffffffc0204ea2:	38050763          	beqz	a0,ffffffffc0205230 <do_execve+0x512>
    if ((page = alloc_page()) == NULL)
ffffffffc0204ea6:	4505                	li	a0,1
ffffffffc0204ea8:	f33fc0ef          	jal	ra,ffffffffc0201dda <alloc_pages>
ffffffffc0204eac:	34050c63          	beqz	a0,ffffffffc0205204 <do_execve+0x4e6>
    return page - pages + nbase;
ffffffffc0204eb0:	000dbc17          	auipc	s8,0xdb
ffffffffc0204eb4:	388c0c13          	addi	s8,s8,904 # ffffffffc02e0238 <pages>
ffffffffc0204eb8:	000c3683          	ld	a3,0(s8)
    return KADDR(page2pa(page));
ffffffffc0204ebc:	000dbb97          	auipc	s7,0xdb
ffffffffc0204ec0:	374b8b93          	addi	s7,s7,884 # ffffffffc02e0230 <npage>
    return page - pages + nbase;
ffffffffc0204ec4:	00004b17          	auipc	s6,0x4
ffffffffc0204ec8:	824b3b03          	ld	s6,-2012(s6) # ffffffffc02086e8 <nbase>
ffffffffc0204ecc:	40d506b3          	sub	a3,a0,a3
ffffffffc0204ed0:	8699                	srai	a3,a3,0x6
    return KADDR(page2pa(page));
ffffffffc0204ed2:	000bb783          	ld	a5,0(s7)
    return page - pages + nbase;
ffffffffc0204ed6:	96da                	add	a3,a3,s6
    return KADDR(page2pa(page));
ffffffffc0204ed8:	00ca5a13          	srli	s4,s4,0xc
ffffffffc0204edc:	0146f733          	and	a4,a3,s4
    return page2ppn(page) << PGSHIFT;
ffffffffc0204ee0:	06b2                	slli	a3,a3,0xc
    return KADDR(page2pa(page));
ffffffffc0204ee2:	34f77e63          	bgeu	a4,a5,ffffffffc020523e <do_execve+0x520>
ffffffffc0204ee6:	000dbc97          	auipc	s9,0xdb
ffffffffc0204eea:	362c8c93          	addi	s9,s9,866 # ffffffffc02e0248 <va_pa_offset>
ffffffffc0204eee:	000cb483          	ld	s1,0(s9)
    memcpy(pgdir, boot_pgdir_va, PGSIZE);
ffffffffc0204ef2:	6605                	lui	a2,0x1
ffffffffc0204ef4:	000db597          	auipc	a1,0xdb
ffffffffc0204ef8:	3345b583          	ld	a1,820(a1) # ffffffffc02e0228 <boot_pgdir_va>
ffffffffc0204efc:	94b6                	add	s1,s1,a3
ffffffffc0204efe:	8526                	mv	a0,s1
ffffffffc0204f00:	753000ef          	jal	ra,ffffffffc0205e52 <memcpy>
    for (uint16_t i = 0; i < elf.e_phnum; i++)
ffffffffc0204f04:	0b815783          	lhu	a5,184(sp)
    mm->pgdir = pgdir;
ffffffffc0204f08:	ec04                	sd	s1,24(s0)
    for (uint16_t i = 0; i < elf.e_phnum; i++)
ffffffffc0204f0a:	1a078663          	beqz	a5,ffffffffc02050b6 <do_execve+0x398>
    bool entry_found = 0;
ffffffffc0204f0e:	f402                	sd	zero,40(sp)
    for (uint16_t i = 0; i < elf.e_phnum; i++)
ffffffffc0204f10:	4481                	li	s1,0
        size_t ph_off = elf.e_phoff + (size_t)i * sizeof(struct proghdr);
ffffffffc0204f12:	778a                	ld	a5,160(sp)
ffffffffc0204f14:	00349593          	slli	a1,s1,0x3
ffffffffc0204f18:	8d85                	sub	a1,a1,s1
ffffffffc0204f1a:	058e                	slli	a1,a1,0x3
ffffffffc0204f1c:	95be                	add	a1,a1,a5
        memcpy(&ph, binary + ph_off, sizeof(struct proghdr));
ffffffffc0204f1e:	6782                	ld	a5,0(sp)
ffffffffc0204f20:	03800613          	li	a2,56
ffffffffc0204f24:	00a8                	addi	a0,sp,72
ffffffffc0204f26:	95be                	add	a1,a1,a5
ffffffffc0204f28:	72b000ef          	jal	ra,ffffffffc0205e52 <memcpy>
        if (ph.p_type != ELF_PT_LOAD)
ffffffffc0204f2c:	4626                	lw	a2,72(sp)
ffffffffc0204f2e:	4505                	li	a0,1
ffffffffc0204f30:	1ca61663          	bne	a2,a0,ffffffffc02050fc <do_execve+0x3de>
        if (ph.p_filesz > ph.p_memsz)
ffffffffc0204f34:	75a6                	ld	a1,104(sp)
ffffffffc0204f36:	77c6                	ld	a5,112(sp)
ffffffffc0204f38:	16b7ef63          	bltu	a5,a1,ffffffffc02050b6 <do_execve+0x398>
        if (ph.p_memsz == 0)
ffffffffc0204f3c:	1c078063          	beqz	a5,ffffffffc02050fc <do_execve+0x3de>
        if (ph.p_offset > size || ph.p_filesz > size - ph.p_offset)
ffffffffc0204f40:	6746                	ld	a4,80(sp)
ffffffffc0204f42:	16e9ea63          	bltu	s3,a4,ffffffffc02050b6 <do_execve+0x398>
ffffffffc0204f46:	40e986b3          	sub	a3,s3,a4
ffffffffc0204f4a:	16b6e663          	bltu	a3,a1,ffffffffc02050b6 <do_execve+0x398>
        if (ph.p_align > 1)
ffffffffc0204f4e:	76e6                	ld	a3,120(sp)
ffffffffc0204f50:	00d57e63          	bgeu	a0,a3,ffffffffc0204f6c <do_execve+0x24e>
            if ((ph.p_align & (ph.p_align - 1)) != 0 ||
ffffffffc0204f54:	fff68513          	addi	a0,a3,-1
ffffffffc0204f58:	8d75                	and	a0,a0,a3
ffffffffc0204f5a:	14051e63          	bnez	a0,ffffffffc02050b6 <do_execve+0x398>
                (ph.p_va % ph.p_align) != (ph.p_offset % ph.p_align))
ffffffffc0204f5e:	6566                	ld	a0,88(sp)
ffffffffc0204f60:	02d77733          	remu	a4,a4,a3
ffffffffc0204f64:	02d576b3          	remu	a3,a0,a3
            if ((ph.p_align & (ph.p_align - 1)) != 0 ||
ffffffffc0204f68:	14e69763          	bne	a3,a4,ffffffffc02050b6 <do_execve+0x398>
        if ((ph.p_flags & (ELF_PF_R | ELF_PF_W | ELF_PF_X)) == 0)
ffffffffc0204f6c:	4736                	lw	a4,76(sp)
ffffffffc0204f6e:	00777693          	andi	a3,a4,7
ffffffffc0204f72:	14068263          	beqz	a3,ffffffffc02050b6 <do_execve+0x398>
        if (ph.p_flags & ELF_PF_R)
ffffffffc0204f76:	00477693          	andi	a3,a4,4
        uint32_t perm = PTE_U;
ffffffffc0204f7a:	4dc1                	li	s11,16
        if (ph.p_flags & ELF_PF_R)
ffffffffc0204f7c:	c299                	beqz	a3,ffffffffc0204f82 <do_execve+0x264>
            vm_flags |= VM_READ;
ffffffffc0204f7e:	86b2                	mv	a3,a2
            perm |= PTE_R;
ffffffffc0204f80:	4dc9                	li	s11,18
        if (ph.p_flags & ELF_PF_W)
ffffffffc0204f82:	00277613          	andi	a2,a4,2
ffffffffc0204f86:	c219                	beqz	a2,ffffffffc0204f8c <do_execve+0x26e>
            perm |= PTE_W | PTE_R;
ffffffffc0204f88:	4dd9                	li	s11,22
            vm_flags |= VM_WRITE | VM_READ;
ffffffffc0204f8a:	468d                	li	a3,3
        if (ph.p_flags & ELF_PF_X)
ffffffffc0204f8c:	00177613          	andi	a2,a4,1
ffffffffc0204f90:	20061963          	bnez	a2,ffffffffc02051a2 <do_execve+0x484>
        uintptr_t va = ph.p_va;
ffffffffc0204f94:	6566                	ld	a0,88(sp)
ffffffffc0204f96:	e42a                	sd	a0,8(sp)
        if (ph.p_memsz > ~(uintptr_t)0 - va)
ffffffffc0204f98:	fff54713          	not	a4,a0
ffffffffc0204f9c:	10f76d63          	bltu	a4,a5,ffffffffc02050b6 <do_execve+0x398>
        uintptr_t va_end = va + ph.p_memsz;
ffffffffc0204fa0:	872a                	mv	a4,a0
ffffffffc0204fa2:	97aa                	add	a5,a5,a0
        uintptr_t end = ROUNDUP(va_end, PGSIZE);
ffffffffc0204fa4:	6505                	lui	a0,0x1
ffffffffc0204fa6:	157d                	addi	a0,a0,-1
        uintptr_t start = ROUNDDOWN(va, PGSIZE);
ffffffffc0204fa8:	787d                	lui	a6,0xfffff
        uintptr_t end = ROUNDUP(va_end, PGSIZE);
ffffffffc0204faa:	00a78933          	add	s2,a5,a0
ffffffffc0204fae:	01097933          	and	s2,s2,a6
        uintptr_t start = ROUNDDOWN(va, PGSIZE);
ffffffffc0204fb2:	01077d33          	and	s10,a4,a6
        if (end < va_end)  // overflow while rounding up
ffffffffc0204fb6:	10f96063          	bltu	s2,a5,ffffffffc02050b6 <do_execve+0x398>
        if (start < USERBASE || end > USTACKTOP - USTACKSIZE)
ffffffffc0204fba:	002007b7          	lui	a5,0x200
ffffffffc0204fbe:	0efd6c63          	bltu	s10,a5,ffffffffc02050b6 <do_execve+0x398>
ffffffffc0204fc2:	7ff007b7          	lui	a5,0x7ff00
ffffffffc0204fc6:	0f27e863          	bltu	a5,s2,ffffffffc02050b6 <do_execve+0x398>
ffffffffc0204fca:	641c                	ld	a5,8(s0)
        while ((le = list_next(le)) != &mm->mmap_list)
ffffffffc0204fcc:	00f40d63          	beq	s0,a5,ffffffffc0204fe6 <do_execve+0x2c8>
            if (start < vma->vm_end && vma->vm_start < end)
ffffffffc0204fd0:	ff07b703          	ld	a4,-16(a5) # 7feffff0 <_binary_obj___user_matrix_out_size+0x7fef36f8>
ffffffffc0204fd4:	00ed7663          	bgeu	s10,a4,ffffffffc0204fe0 <do_execve+0x2c2>
ffffffffc0204fd8:	fe87b703          	ld	a4,-24(a5)
ffffffffc0204fdc:	0d276d63          	bltu	a4,s2,ffffffffc02050b6 <do_execve+0x398>
ffffffffc0204fe0:	679c                	ld	a5,8(a5)
        while ((le = list_next(le)) != &mm->mmap_list)
ffffffffc0204fe2:	fef417e3          	bne	s0,a5,ffffffffc0204fd0 <do_execve+0x2b2>
        if ((ph.p_flags & ELF_PF_X) &&
ffffffffc0204fe6:	ca11                	beqz	a2,ffffffffc0204ffa <do_execve+0x2dc>
            elf.e_entry >= va && elf.e_entry < va + ph.p_filesz)
ffffffffc0204fe8:	67ea                	ld	a5,152(sp)
        if ((ph.p_flags & ELF_PF_X) &&
ffffffffc0204fea:	6722                	ld	a4,8(sp)
ffffffffc0204fec:	00e7e763          	bltu	a5,a4,ffffffffc0204ffa <do_execve+0x2dc>
            elf.e_entry >= va && elf.e_entry < va + ph.p_filesz)
ffffffffc0204ff0:	95ba                	add	a1,a1,a4
ffffffffc0204ff2:	00b7f463          	bgeu	a5,a1,ffffffffc0204ffa <do_execve+0x2dc>
            entry_found = 1;
ffffffffc0204ff6:	4785                	li	a5,1
ffffffffc0204ff8:	f43e                	sd	a5,40(sp)
        if ((ret = mm_map(mm, start, end - start, vm_flags, NULL)) != 0)
ffffffffc0204ffa:	4701                	li	a4,0
ffffffffc0204ffc:	41a90633          	sub	a2,s2,s10
ffffffffc0205000:	85ea                	mv	a1,s10
ffffffffc0205002:	8522                	mv	a0,s0
ffffffffc0205004:	87dfe0ef          	jal	ra,ffffffffc0203880 <mm_map>
ffffffffc0205008:	e82a                	sd	a0,16(sp)
ffffffffc020500a:	e945                	bnez	a0,ffffffffc02050ba <do_execve+0x39c>
        for (uintptr_t addr = start; addr < end; addr += PGSIZE)
ffffffffc020500c:	052d7063          	bgeu	s10,s2,ffffffffc020504c <do_execve+0x32e>
            struct Page *page = pgdir_alloc_page(mm->pgdir, addr, perm);
ffffffffc0205010:	6c08                	ld	a0,24(s0)
ffffffffc0205012:	866e                	mv	a2,s11
ffffffffc0205014:	85ea                	mv	a1,s10
ffffffffc0205016:	df2fe0ef          	jal	ra,ffffffffc0203608 <pgdir_alloc_page>
            if (page == NULL)
ffffffffc020501a:	16050f63          	beqz	a0,ffffffffc0205198 <do_execve+0x47a>
    return page - pages + nbase;
ffffffffc020501e:	000c3703          	ld	a4,0(s8)
    return KADDR(page2pa(page));
ffffffffc0205022:	000bb783          	ld	a5,0(s7)
    return page - pages + nbase;
ffffffffc0205026:	8d19                	sub	a0,a0,a4
ffffffffc0205028:	8519                	srai	a0,a0,0x6
ffffffffc020502a:	955a                	add	a0,a0,s6
    return KADDR(page2pa(page));
ffffffffc020502c:	01457733          	and	a4,a0,s4
    return page2ppn(page) << PGSHIFT;
ffffffffc0205030:	0532                	slli	a0,a0,0xc
    return KADDR(page2pa(page));
ffffffffc0205032:	20f77563          	bgeu	a4,a5,ffffffffc020523c <do_execve+0x51e>
ffffffffc0205036:	000cb783          	ld	a5,0(s9)
            memset(page2kva(page), 0, PGSIZE);
ffffffffc020503a:	6605                	lui	a2,0x1
ffffffffc020503c:	4581                	li	a1,0
ffffffffc020503e:	953e                	add	a0,a0,a5
        for (uintptr_t addr = start; addr < end; addr += PGSIZE)
ffffffffc0205040:	6785                	lui	a5,0x1
ffffffffc0205042:	9d3e                	add	s10,s10,a5
            memset(page2kva(page), 0, PGSIZE);
ffffffffc0205044:	5fd000ef          	jal	ra,ffffffffc0205e40 <memset>
        for (uintptr_t addr = start; addr < end; addr += PGSIZE)
ffffffffc0205048:	fd2d64e3          	bltu	s10,s2,ffffffffc0205010 <do_execve+0x2f2>
        while (copied < ph.p_filesz)
ffffffffc020504c:	77a6                	ld	a5,104(sp)
        size_t copied = 0;
ffffffffc020504e:	4d81                	li	s11,0
        while (copied < ph.p_filesz)
ffffffffc0205050:	ebb1                	bnez	a5,ffffffffc02050a4 <do_execve+0x386>
ffffffffc0205052:	a06d                	j	ffffffffc02050fc <do_execve+0x3de>
            size_t page_off = PGOFF(addr);
ffffffffc0205054:	6705                	lui	a4,0x1
ffffffffc0205056:	fff70793          	addi	a5,a4,-1 # fff <_binary_obj___user_faultread_out_size-0x9131>
ffffffffc020505a:	00f977b3          	and	a5,s2,a5
            if (n > ph.p_filesz - copied)
ffffffffc020505e:	7926                	ld	s2,104(sp)
            size_t n = PGSIZE - page_off;
ffffffffc0205060:	8f1d                	sub	a4,a4,a5
            if (n > ph.p_filesz - copied)
ffffffffc0205062:	41b90933          	sub	s2,s2,s11
ffffffffc0205066:	01277363          	bgeu	a4,s2,ffffffffc020506c <do_execve+0x34e>
ffffffffc020506a:	893a                	mv	s2,a4
    return page - pages + nbase;
ffffffffc020506c:	000c3683          	ld	a3,0(s8)
    return KADDR(page2pa(page));
ffffffffc0205070:	000bb703          	ld	a4,0(s7)
    return page - pages + nbase;
ffffffffc0205074:	40d506b3          	sub	a3,a0,a3
ffffffffc0205078:	8699                	srai	a3,a3,0x6
ffffffffc020507a:	96da                	add	a3,a3,s6
    return KADDR(page2pa(page));
ffffffffc020507c:	0146f633          	and	a2,a3,s4
    return page2ppn(page) << PGSHIFT;
ffffffffc0205080:	06b2                	slli	a3,a3,0xc
    return KADDR(page2pa(page));
ffffffffc0205082:	1ae67e63          	bgeu	a2,a4,ffffffffc020523e <do_execve+0x520>
ffffffffc0205086:	000cb503          	ld	a0,0(s9)
                   (const char *)binary + ph.p_offset + copied, n);
ffffffffc020508a:	65c6                	ld	a1,80(sp)
            memcpy((char *)page2kva(page) + page_off,
ffffffffc020508c:	6702                	ld	a4,0(sp)
ffffffffc020508e:	9536                	add	a0,a0,a3
                   (const char *)binary + ph.p_offset + copied, n);
ffffffffc0205090:	95ee                	add	a1,a1,s11
            memcpy((char *)page2kva(page) + page_off,
ffffffffc0205092:	953e                	add	a0,a0,a5
ffffffffc0205094:	864a                	mv	a2,s2
ffffffffc0205096:	95ba                	add	a1,a1,a4
ffffffffc0205098:	5bb000ef          	jal	ra,ffffffffc0205e52 <memcpy>
        while (copied < ph.p_filesz)
ffffffffc020509c:	77a6                	ld	a5,104(sp)
            copied += n;
ffffffffc020509e:	9dca                	add	s11,s11,s2
        while (copied < ph.p_filesz)
ffffffffc02050a0:	04fdfe63          	bgeu	s11,a5,ffffffffc02050fc <do_execve+0x3de>
            uintptr_t addr = va + copied;
ffffffffc02050a4:	67a2                	ld	a5,8(sp)
            struct Page *page = get_page(mm->pgdir, addr, NULL);
ffffffffc02050a6:	6c08                	ld	a0,24(s0)
ffffffffc02050a8:	4601                	li	a2,0
            uintptr_t addr = va + copied;
ffffffffc02050aa:	01b78933          	add	s2,a5,s11
            struct Page *page = get_page(mm->pgdir, addr, NULL);
ffffffffc02050ae:	85ca                	mv	a1,s2
ffffffffc02050b0:	80afd0ef          	jal	ra,ffffffffc02020ba <get_page>
            if (page == NULL)
ffffffffc02050b4:	f145                	bnez	a0,ffffffffc0205054 <do_execve+0x336>
        ret = -E_INVAL_ELF;
ffffffffc02050b6:	57e1                	li	a5,-8
ffffffffc02050b8:	e83e                	sd	a5,16(sp)
    exit_mmap(mm);
ffffffffc02050ba:	8522                	mv	a0,s0
ffffffffc02050bc:	961fe0ef          	jal	ra,ffffffffc0203a1c <exit_mmap>
    put_pgdir(mm);
ffffffffc02050c0:	8522                	mv	a0,s0
ffffffffc02050c2:	e7dfe0ef          	jal	ra,ffffffffc0203f3e <put_pgdir>
    mm_destroy(mm);
ffffffffc02050c6:	8522                	mv	a0,s0
ffffffffc02050c8:	f66fe0ef          	jal	ra,ffffffffc020382e <mm_destroy>
    if (staged != NULL)
ffffffffc02050cc:	67e2                	ld	a5,24(sp)
ffffffffc02050ce:	c789                	beqz	a5,ffffffffc02050d8 <do_execve+0x3ba>
        free_pages(staged, npages);
ffffffffc02050d0:	7582                	ld	a1,32(sp)
ffffffffc02050d2:	6562                	ld	a0,24(sp)
ffffffffc02050d4:	d45fc0ef          	jal	ra,ffffffffc0201e18 <free_pages>
        if (mm != NULL)
ffffffffc02050d8:	220a9063          	bnez	s5,ffffffffc02052f8 <do_execve+0x5da>
}
ffffffffc02050dc:	70b2                	ld	ra,296(sp)
ffffffffc02050de:	7412                	ld	s0,288(sp)
ffffffffc02050e0:	6542                	ld	a0,16(sp)
ffffffffc02050e2:	64f2                	ld	s1,280(sp)
ffffffffc02050e4:	6952                	ld	s2,272(sp)
ffffffffc02050e6:	69b2                	ld	s3,264(sp)
ffffffffc02050e8:	6a12                	ld	s4,256(sp)
ffffffffc02050ea:	7aee                	ld	s5,248(sp)
ffffffffc02050ec:	7b4e                	ld	s6,240(sp)
ffffffffc02050ee:	7bae                	ld	s7,232(sp)
ffffffffc02050f0:	7c0e                	ld	s8,224(sp)
ffffffffc02050f2:	6cee                	ld	s9,216(sp)
ffffffffc02050f4:	6d4e                	ld	s10,208(sp)
ffffffffc02050f6:	6dae                	ld	s11,200(sp)
ffffffffc02050f8:	6155                	addi	sp,sp,304
ffffffffc02050fa:	8082                	ret
    for (uint16_t i = 0; i < elf.e_phnum; i++)
ffffffffc02050fc:	2485                	addiw	s1,s1,1
ffffffffc02050fe:	0b815783          	lhu	a5,184(sp)
ffffffffc0205102:	14c2                	slli	s1,s1,0x30
ffffffffc0205104:	90c1                	srli	s1,s1,0x30
ffffffffc0205106:	e0f4e6e3          	bltu	s1,a5,ffffffffc0204f12 <do_execve+0x1f4>
    if (!entry_found)
ffffffffc020510a:	77a2                	ld	a5,40(sp)
ffffffffc020510c:	d7cd                	beqz	a5,ffffffffc02050b6 <do_execve+0x398>
ffffffffc020510e:	641c                	ld	a5,8(s0)
    while ((le = list_next(le)) != &mm->mmap_list)
ffffffffc0205110:	02878363          	beq	a5,s0,ffffffffc0205136 <do_execve+0x418>
        if (vma->vm_start < USTACKTOP && stack_bottom < vma->vm_end)
ffffffffc0205114:	800006b7          	lui	a3,0x80000
ffffffffc0205118:	fff6c693          	not	a3,a3
ffffffffc020511c:	7ff00637          	lui	a2,0x7ff00
ffffffffc0205120:	fe87b703          	ld	a4,-24(a5) # fe8 <_binary_obj___user_faultread_out_size-0x9148>
ffffffffc0205124:	00e6e663          	bltu	a3,a4,ffffffffc0205130 <do_execve+0x412>
ffffffffc0205128:	ff07b703          	ld	a4,-16(a5)
ffffffffc020512c:	f8e665e3          	bltu	a2,a4,ffffffffc02050b6 <do_execve+0x398>
ffffffffc0205130:	679c                	ld	a5,8(a5)
    while ((le = list_next(le)) != &mm->mmap_list)
ffffffffc0205132:	fef417e3          	bne	s0,a5,ffffffffc0205120 <do_execve+0x402>
    if ((ret = mm_map(mm, stack_bottom, USTACKSIZE,
ffffffffc0205136:	4701                	li	a4,0
ffffffffc0205138:	46ad                	li	a3,11
ffffffffc020513a:	00100637          	lui	a2,0x100
ffffffffc020513e:	7ff005b7          	lui	a1,0x7ff00
ffffffffc0205142:	8522                	mv	a0,s0
ffffffffc0205144:	f3cfe0ef          	jal	ra,ffffffffc0203880 <mm_map>
ffffffffc0205148:	e82a                	sd	a0,16(sp)
ffffffffc020514a:	f925                	bnez	a0,ffffffffc02050ba <do_execve+0x39c>
ffffffffc020514c:	59fd                	li	s3,-1
    for (uintptr_t addr = stack_bottom + PGSIZE; addr < USTACKTOP; addr += PGSIZE)
ffffffffc020514e:	4485                	li	s1,1
ffffffffc0205150:	7ff01a37          	lui	s4,0x7ff01
ffffffffc0205154:	00c9d913          	srli	s2,s3,0xc
ffffffffc0205158:	04fe                	slli	s1,s1,0x1f
ffffffffc020515a:	a80d                	j	ffffffffc020518c <do_execve+0x46e>
    return page - pages + nbase;
ffffffffc020515c:	000c3683          	ld	a3,0(s8)
    return KADDR(page2pa(page));
ffffffffc0205160:	000bb783          	ld	a5,0(s7)
    return page - pages + nbase;
ffffffffc0205164:	40d506b3          	sub	a3,a0,a3
ffffffffc0205168:	8699                	srai	a3,a3,0x6
ffffffffc020516a:	96da                	add	a3,a3,s6
    return KADDR(page2pa(page));
ffffffffc020516c:	0126f733          	and	a4,a3,s2
    return page2ppn(page) << PGSHIFT;
ffffffffc0205170:	06b2                	slli	a3,a3,0xc
    return KADDR(page2pa(page));
ffffffffc0205172:	0cf77663          	bgeu	a4,a5,ffffffffc020523e <do_execve+0x520>
ffffffffc0205176:	000cb503          	ld	a0,0(s9)
        memset(page2kva(stack_page), 0, PGSIZE);
ffffffffc020517a:	6605                	lui	a2,0x1
ffffffffc020517c:	4581                	li	a1,0
ffffffffc020517e:	9536                	add	a0,a0,a3
ffffffffc0205180:	4c1000ef          	jal	ra,ffffffffc0205e40 <memset>
    for (uintptr_t addr = stack_bottom + PGSIZE; addr < USTACKTOP; addr += PGSIZE)
ffffffffc0205184:	6785                	lui	a5,0x1
ffffffffc0205186:	9a3e                	add	s4,s4,a5
ffffffffc0205188:	0c9a0763          	beq	s4,s1,ffffffffc0205256 <do_execve+0x538>
        struct Page *stack_page = pgdir_alloc_page(mm->pgdir, addr, PTE_U | PTE_R | PTE_W);
ffffffffc020518c:	6c08                	ld	a0,24(s0)
ffffffffc020518e:	4659                	li	a2,22
ffffffffc0205190:	85d2                	mv	a1,s4
ffffffffc0205192:	c76fe0ef          	jal	ra,ffffffffc0203608 <pgdir_alloc_page>
        if (stack_page == NULL)
ffffffffc0205196:	f179                	bnez	a0,ffffffffc020515c <do_execve+0x43e>
                ret = -E_NO_MEM;
ffffffffc0205198:	57f1                	li	a5,-4
ffffffffc020519a:	e83e                	sd	a5,16(sp)
ffffffffc020519c:	bf39                	j	ffffffffc02050ba <do_execve+0x39c>
    size_t name_len = len > PROC_NAME_LEN ? PROC_NAME_LEN : len;
ffffffffc020519e:	46bd                	li	a3,15
ffffffffc02051a0:	bec9                	j	ffffffffc0204d72 <do_execve+0x54>
            vm_flags |= VM_EXEC;
ffffffffc02051a2:	0046e693          	ori	a3,a3,4
            perm |= PTE_X;
ffffffffc02051a6:	008ded93          	ori	s11,s11,8
ffffffffc02051aa:	b3ed                	j	ffffffffc0204f94 <do_execve+0x276>
            exit_mmap(mm);
ffffffffc02051ac:	8556                	mv	a0,s5
ffffffffc02051ae:	86ffe0ef          	jal	ra,ffffffffc0203a1c <exit_mmap>
            put_pgdir(mm);
ffffffffc02051b2:	8556                	mv	a0,s5
ffffffffc02051b4:	d8bfe0ef          	jal	ra,ffffffffc0203f3e <put_pgdir>
            mm_destroy(mm);
ffffffffc02051b8:	8556                	mv	a0,s5
ffffffffc02051ba:	e74fe0ef          	jal	ra,ffffffffc020382e <mm_destroy>
ffffffffc02051be:	b995                	j	ffffffffc0204e32 <do_execve+0x114>
    else if (!user_mem_check(NULL, (uintptr_t)binary, size, 0))
ffffffffc02051c0:	4501                	li	a0,0
ffffffffc02051c2:	bf5fe0ef          	jal	ra,ffffffffc0203db6 <user_mem_check>
ffffffffc02051c6:	c929                	beqz	a0,ffffffffc0205218 <do_execve+0x4fa>
    if (binary == NULL || size < sizeof(struct elfhdr))
ffffffffc02051c8:	03f00793          	li	a5,63
ffffffffc02051cc:	0537ff63          	bgeu	a5,s3,ffffffffc020522a <do_execve+0x50c>
    memcpy(&elf, binary, sizeof(struct elfhdr));
ffffffffc02051d0:	04000613          	li	a2,64
ffffffffc02051d4:	85a6                	mv	a1,s1
ffffffffc02051d6:	0108                	addi	a0,sp,128
ffffffffc02051d8:	47b000ef          	jal	ra,ffffffffc0205e52 <memcpy>
        elf.e_elf[1] != 1 ||  // ELFDATA2LSB
ffffffffc02051dc:	678a                	ld	a5,128(sp)
    if (elf.e_magic != ELF_MAGIC ||
ffffffffc02051de:	00003717          	auipc	a4,0x3
ffffffffc02051e2:	51273703          	ld	a4,1298(a4) # ffffffffc02086f0 <nbase+0x8>
        elf.e_elf[1] != 1 ||  // ELFDATA2LSB
ffffffffc02051e6:	07a2                	slli	a5,a5,0x8
ffffffffc02051e8:	83a1                	srli	a5,a5,0x8
    if (elf.e_magic != ELF_MAGIC ||
ffffffffc02051ea:	04e79063          	bne	a5,a4,ffffffffc020522a <do_execve+0x50c>
        elf.e_machine != 243 ||  // EM_RISCV
ffffffffc02051ee:	100f37b7          	lui	a5,0x100f3
ffffffffc02051f2:	674a                	ld	a4,144(sp)
ffffffffc02051f4:	0792                	slli	a5,a5,0x4
ffffffffc02051f6:	0789                	addi	a5,a5,2
ffffffffc02051f8:	02f71963          	bne	a4,a5,ffffffffc020522a <do_execve+0x50c>
    struct Page *staged = NULL;
ffffffffc02051fc:	ec02                	sd	zero,24(sp)
        elf.e_machine != 243 ||  // EM_RISCV
ffffffffc02051fe:	e026                	sd	s1,0(sp)
    size_t npages = 0;
ffffffffc0205200:	f002                	sd	zero,32(sp)
ffffffffc0205202:	b1a5                	j	ffffffffc0204e6a <do_execve+0x14c>
        mm_destroy(mm);
ffffffffc0205204:	8522                	mv	a0,s0
ffffffffc0205206:	e28fe0ef          	jal	ra,ffffffffc020382e <mm_destroy>
        return -E_NO_MEM;
ffffffffc020520a:	57f1                	li	a5,-4
ffffffffc020520c:	e83e                	sd	a5,16(sp)
        return ret;
ffffffffc020520e:	bd7d                	j	ffffffffc02050cc <do_execve+0x3ae>
            free_pages(staged, npages);
ffffffffc0205210:	7582                	ld	a1,32(sp)
ffffffffc0205212:	6562                	ld	a0,24(sp)
ffffffffc0205214:	c05fc0ef          	jal	ra,ffffffffc0201e18 <free_pages>
            return -E_INVAL;
ffffffffc0205218:	57f5                	li	a5,-3
ffffffffc020521a:	e83e                	sd	a5,16(sp)
ffffffffc020521c:	b5c1                	j	ffffffffc02050dc <do_execve+0x3be>
        return -E_INVAL_ELF;
ffffffffc020521e:	57e1                	li	a5,-8
ffffffffc0205220:	e83e                	sd	a5,16(sp)
ffffffffc0205222:	b56d                	j	ffffffffc02050cc <do_execve+0x3ae>
ffffffffc0205224:	57e1                	li	a5,-8
ffffffffc0205226:	e83e                	sd	a5,16(sp)
ffffffffc0205228:	b565                	j	ffffffffc02050d0 <do_execve+0x3b2>
ffffffffc020522a:	57e1                	li	a5,-8
ffffffffc020522c:	e83e                	sd	a5,16(sp)
ffffffffc020522e:	b57d                	j	ffffffffc02050dc <do_execve+0x3be>
        return -E_NO_MEM;
ffffffffc0205230:	57f1                	li	a5,-4
ffffffffc0205232:	e83e                	sd	a5,16(sp)
ffffffffc0205234:	bd61                	j	ffffffffc02050cc <do_execve+0x3ae>
            return -E_NO_MEM;
ffffffffc0205236:	57f1                	li	a5,-4
ffffffffc0205238:	e83e                	sd	a5,16(sp)
ffffffffc020523a:	b54d                	j	ffffffffc02050dc <do_execve+0x3be>
ffffffffc020523c:	86aa                	mv	a3,a0
ffffffffc020523e:	00002617          	auipc	a2,0x2
ffffffffc0205242:	87260613          	addi	a2,a2,-1934 # ffffffffc0206ab0 <default_pmm_manager+0x38>
ffffffffc0205246:	07100593          	li	a1,113
ffffffffc020524a:	00002517          	auipc	a0,0x2
ffffffffc020524e:	88e50513          	addi	a0,a0,-1906 # ffffffffc0206ad8 <default_pmm_manager+0x60>
ffffffffc0205252:	a02fb0ef          	jal	ra,ffffffffc0200454 <__panic>
    if (current->tf == NULL)
ffffffffc0205256:	000db797          	auipc	a5,0xdb
ffffffffc020525a:	ffa78793          	addi	a5,a5,-6 # ffffffffc02e0250 <current>
ffffffffc020525e:	6398                	ld	a4,0(a5)
ffffffffc0205260:	735c                	ld	a5,160(a4)
ffffffffc0205262:	cbd5                	beqz	a5,ffffffffc0205316 <do_execve+0x5f8>
    mm->mm_count += 1;
ffffffffc0205264:	581c                	lw	a5,48(s0)
    current->pgdir = PADDR(mm->pgdir);
ffffffffc0205266:	6c14                	ld	a3,24(s0)
    current->mm = mm;
ffffffffc0205268:	f700                	sd	s0,40(a4)
ffffffffc020526a:	2785                	addiw	a5,a5,1
ffffffffc020526c:	d81c                	sw	a5,48(s0)
    current->pgdir = PADDR(mm->pgdir);
ffffffffc020526e:	c02007b7          	lui	a5,0xc0200
ffffffffc0205272:	08f6e663          	bltu	a3,a5,ffffffffc02052fe <do_execve+0x5e0>
ffffffffc0205276:	000cb783          	ld	a5,0(s9)
    write_csr(satp, ((uintptr_t)SATP_MODE_SV39 << 60) |
ffffffffc020527a:	19fe                	slli	s3,s3,0x3f
    current->pgdir = PADDR(mm->pgdir);
ffffffffc020527c:	8e9d                	sub	a3,a3,a5
    write_csr(satp, ((uintptr_t)SATP_MODE_SV39 << 60) |
ffffffffc020527e:	00c6d793          	srli	a5,a3,0xc
    current->pgdir = PADDR(mm->pgdir);
ffffffffc0205282:	f754                	sd	a3,168(a4)
    write_csr(satp, ((uintptr_t)SATP_MODE_SV39 << 60) |
ffffffffc0205284:	0137e9b3          	or	s3,a5,s3
ffffffffc0205288:	18099073          	csrw	satp,s3
    asm volatile("sfence.vma");
ffffffffc020528c:	12000073          	sfence.vma
    asm volatile("fence.i" ::: "memory");
ffffffffc0205290:	0000100f          	fence.i
    memset(current->tf, 0, sizeof(struct trapframe));
ffffffffc0205294:	000db417          	auipc	s0,0xdb
ffffffffc0205298:	fbc40413          	addi	s0,s0,-68 # ffffffffc02e0250 <current>
ffffffffc020529c:	601c                	ld	a5,0(s0)
ffffffffc020529e:	12000613          	li	a2,288
ffffffffc02052a2:	4581                	li	a1,0
ffffffffc02052a4:	73c8                	ld	a0,160(a5)
ffffffffc02052a6:	39b000ef          	jal	ra,ffffffffc0205e40 <memset>
    current->tf->epc = elf.e_entry;
ffffffffc02052aa:	601c                	ld	a5,0(s0)
ffffffffc02052ac:	73d8                	ld	a4,160(a5)
ffffffffc02052ae:	67ea                	ld	a5,152(sp)
    current->tf->gpr.sp = USTACKTOP;
ffffffffc02052b0:	01473823          	sd	s4,16(a4)
    current->tf->epc = elf.e_entry;
ffffffffc02052b4:	10f73423          	sd	a5,264(a4)
    uintptr_t status = read_csr(sstatus);
ffffffffc02052b8:	100027f3          	csrr	a5,sstatus
    status &= ~(SSTATUS_SPP | SSTATUS_SIE);
ffffffffc02052bc:	efd7f793          	andi	a5,a5,-259
    status |= SSTATUS_SPIE;
ffffffffc02052c0:	0207e793          	ori	a5,a5,32
    current->tf->status = status;
ffffffffc02052c4:	10f73023          	sd	a5,256(a4)
    if (staged != NULL)
ffffffffc02052c8:	67e2                	ld	a5,24(sp)
ffffffffc02052ca:	c789                	beqz	a5,ffffffffc02052d4 <do_execve+0x5b6>
        free_pages(staged, npages);
ffffffffc02052cc:	7582                	ld	a1,32(sp)
ffffffffc02052ce:	6562                	ld	a0,24(sp)
ffffffffc02052d0:	b49fc0ef          	jal	ra,ffffffffc0201e18 <free_pages>
    memset(proc->name, 0, sizeof(proc->name));
ffffffffc02052d4:	000db797          	auipc	a5,0xdb
ffffffffc02052d8:	f7c78793          	addi	a5,a5,-132 # ffffffffc02e0250 <current>
ffffffffc02052dc:	6380                	ld	s0,0(a5)
ffffffffc02052de:	4641                	li	a2,16
ffffffffc02052e0:	4581                	li	a1,0
ffffffffc02052e2:	0b440413          	addi	s0,s0,180
ffffffffc02052e6:	8522                	mv	a0,s0
ffffffffc02052e8:	359000ef          	jal	ra,ffffffffc0205e40 <memset>
    return memcpy(proc->name, name, PROC_NAME_LEN);
ffffffffc02052ec:	463d                	li	a2,15
ffffffffc02052ee:	182c                	addi	a1,sp,56
ffffffffc02052f0:	8522                	mv	a0,s0
ffffffffc02052f2:	361000ef          	jal	ra,ffffffffc0205e52 <memcpy>
ffffffffc02052f6:	b3dd                	j	ffffffffc02050dc <do_execve+0x3be>
            do_exit(ret);
ffffffffc02052f8:	6542                	ld	a0,16(sp)
ffffffffc02052fa:	998ff0ef          	jal	ra,ffffffffc0204492 <do_exit>
    current->pgdir = PADDR(mm->pgdir);
ffffffffc02052fe:	00002617          	auipc	a2,0x2
ffffffffc0205302:	85a60613          	addi	a2,a2,-1958 # ffffffffc0206b58 <default_pmm_manager+0xe0>
ffffffffc0205306:	3b500593          	li	a1,949
ffffffffc020530a:	00002517          	auipc	a0,0x2
ffffffffc020530e:	36650513          	addi	a0,a0,870 # ffffffffc0207670 <default_pmm_manager+0xbf8>
ffffffffc0205312:	942fb0ef          	jal	ra,ffffffffc0200454 <__panic>
        ret = -E_INVAL;
ffffffffc0205316:	57f5                	li	a5,-3
ffffffffc0205318:	e83e                	sd	a5,16(sp)
ffffffffc020531a:	b345                	j	ffffffffc02050ba <do_execve+0x39c>

ffffffffc020531c <user_main>:
{
ffffffffc020531c:	1141                	addi	sp,sp,-16
ffffffffc020531e:	e022                	sd	s0,0(sp)
    int ret = KERNEL_EXECVE2(TEST, TESTSTART, TESTSIZE);
ffffffffc0205320:	000db417          	auipc	s0,0xdb
ffffffffc0205324:	f3040413          	addi	s0,s0,-208 # ffffffffc02e0250 <current>
ffffffffc0205328:	601c                	ld	a5,0(s0)
ffffffffc020532a:	00002617          	auipc	a2,0x2
ffffffffc020532e:	6d660613          	addi	a2,a2,1750 # ffffffffc0207a00 <default_pmm_manager+0xf88>
ffffffffc0205332:	00002517          	auipc	a0,0x2
ffffffffc0205336:	6de50513          	addi	a0,a0,1758 # ffffffffc0207a10 <default_pmm_manager+0xf98>
ffffffffc020533a:	43cc                	lw	a1,4(a5)
{
ffffffffc020533c:	e406                	sd	ra,8(sp)
    int ret = KERNEL_EXECVE2(TEST, TESTSTART, TESTSIZE);
ffffffffc020533e:	e5bfa0ef          	jal	ra,ffffffffc0200198 <cprintf>
    int ret = do_execve(name, strlen(name) + 1, binary, size);
ffffffffc0205342:	00002517          	auipc	a0,0x2
ffffffffc0205346:	6be50513          	addi	a0,a0,1726 # ffffffffc0207a00 <default_pmm_manager+0xf88>
ffffffffc020534a:	255000ef          	jal	ra,ffffffffc0205d9e <strlen>
ffffffffc020534e:	00150593          	addi	a1,a0,1
ffffffffc0205352:	3fe07697          	auipc	a3,0x3fe07
ffffffffc0205356:	cbe68693          	addi	a3,a3,-834 # c010 <_binary_obj___user_schedbench_out_size>
ffffffffc020535a:	0008a617          	auipc	a2,0x8a
ffffffffc020535e:	80e60613          	addi	a2,a2,-2034 # ffffffffc028eb68 <_binary_obj___user_schedbench_out_start>
ffffffffc0205362:	00002517          	auipc	a0,0x2
ffffffffc0205366:	69e50513          	addi	a0,a0,1694 # ffffffffc0207a00 <default_pmm_manager+0xf88>
ffffffffc020536a:	9b5ff0ef          	jal	ra,ffffffffc0204d1e <do_execve>
    if (ret == 0 && current->tf != NULL)
ffffffffc020536e:	e911                	bnez	a0,ffffffffc0205382 <user_main+0x66>
ffffffffc0205370:	601c                	ld	a5,0(s0)
ffffffffc0205372:	73c8                	ld	a0,160(a5)
ffffffffc0205374:	c519                	beqz	a0,ffffffffc0205382 <user_main+0x66>
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0205376:	100027f3          	csrr	a5,sstatus
ffffffffc020537a:	8b89                	andi	a5,a5,2
ffffffffc020537c:	ef99                	bnez	a5,ffffffffc020539a <user_main+0x7e>
        forkrets(current->tf);
ffffffffc020537e:	acdfb0ef          	jal	ra,ffffffffc0200e4a <forkrets>
    panic("user_main: kernel_execve failed.\n");
ffffffffc0205382:	00002617          	auipc	a2,0x2
ffffffffc0205386:	6b660613          	addi	a2,a2,1718 # ffffffffc0207a38 <default_pmm_manager+0xfc0>
ffffffffc020538a:	2ba00593          	li	a1,698
ffffffffc020538e:	00002517          	auipc	a0,0x2
ffffffffc0205392:	2e250513          	addi	a0,a0,738 # ffffffffc0207670 <default_pmm_manager+0xbf8>
ffffffffc0205396:	8befb0ef          	jal	ra,ffffffffc0200454 <__panic>
        intr_disable();
ffffffffc020539a:	dd6fb0ef          	jal	ra,ffffffffc0200970 <intr_disable>
        forkrets(current->tf);
ffffffffc020539e:	601c                	ld	a5,0(s0)
ffffffffc02053a0:	73c8                	ld	a0,160(a5)
ffffffffc02053a2:	aa9fb0ef          	jal	ra,ffffffffc0200e4a <forkrets>
        intr_enable();
ffffffffc02053a6:	dc4fb0ef          	jal	ra,ffffffffc020096a <intr_enable>
ffffffffc02053aa:	bfe1                	j	ffffffffc0205382 <user_main+0x66>

ffffffffc02053ac <do_wait>:
    if (pid < 0)
ffffffffc02053ac:	02054b63          	bltz	a0,ffffffffc02053e2 <do_wait+0x36>
{
ffffffffc02053b0:	1101                	addi	sp,sp,-32
ffffffffc02053b2:	e822                	sd	s0,16(sp)
ffffffffc02053b4:	e426                	sd	s1,8(sp)
ffffffffc02053b6:	ec06                	sd	ra,24(sp)
ffffffffc02053b8:	842a                	mv	s0,a0
ffffffffc02053ba:	84ae                	mv	s1,a1
    if (code_store != NULL &&
ffffffffc02053bc:	c999                	beqz	a1,ffffffffc02053d2 <do_wait+0x26>
        !user_mem_check(current->mm, (uintptr_t)code_store, sizeof(int), 1))
ffffffffc02053be:	000db797          	auipc	a5,0xdb
ffffffffc02053c2:	e927b783          	ld	a5,-366(a5) # ffffffffc02e0250 <current>
ffffffffc02053c6:	7788                	ld	a0,40(a5)
ffffffffc02053c8:	4685                	li	a3,1
ffffffffc02053ca:	4611                	li	a2,4
ffffffffc02053cc:	9ebfe0ef          	jal	ra,ffffffffc0203db6 <user_mem_check>
    if (code_store != NULL &&
ffffffffc02053d0:	c919                	beqz	a0,ffffffffc02053e6 <do_wait+0x3a>
ffffffffc02053d2:	8522                	mv	a0,s0
}
ffffffffc02053d4:	6442                	ld	s0,16(sp)
ffffffffc02053d6:	60e2                	ld	ra,24(sp)
ffffffffc02053d8:	85a6                	mv	a1,s1
ffffffffc02053da:	64a2                	ld	s1,8(sp)
ffffffffc02053dc:	6105                	addi	sp,sp,32
ffffffffc02053de:	a64ff06f          	j	ffffffffc0204642 <do_wait.part.0>
        return -E_BAD_PROC;
ffffffffc02053e2:	5579                	li	a0,-2
}
ffffffffc02053e4:	8082                	ret
ffffffffc02053e6:	60e2                	ld	ra,24(sp)
ffffffffc02053e8:	6442                	ld	s0,16(sp)
ffffffffc02053ea:	64a2                	ld	s1,8(sp)
        return -E_INVAL;
ffffffffc02053ec:	5575                	li	a0,-3
}
ffffffffc02053ee:	6105                	addi	sp,sp,32
ffffffffc02053f0:	8082                	ret

ffffffffc02053f2 <lab6_set_priority>:


// For lab6, set the process's priority (bigger value will get more CPU time)
void lab6_set_priority(uint32_t priority)
{
ffffffffc02053f2:	1141                	addi	sp,sp,-16
ffffffffc02053f4:	e022                	sd	s0,0(sp)
    cprintf("set priority to %d\n", priority);
ffffffffc02053f6:	85aa                	mv	a1,a0
{
ffffffffc02053f8:	842a                	mv	s0,a0
    cprintf("set priority to %d\n", priority);
ffffffffc02053fa:	00002517          	auipc	a0,0x2
ffffffffc02053fe:	66650513          	addi	a0,a0,1638 # ffffffffc0207a60 <default_pmm_manager+0xfe8>
{
ffffffffc0205402:	e406                	sd	ra,8(sp)
    cprintf("set priority to %d\n", priority);
ffffffffc0205404:	d95fa0ef          	jal	ra,ffffffffc0200198 <cprintf>
    if (priority == 0)
        current->lab6_priority = 1;
ffffffffc0205408:	000db797          	auipc	a5,0xdb
ffffffffc020540c:	e487b783          	ld	a5,-440(a5) # ffffffffc02e0250 <current>
    if (priority == 0)
ffffffffc0205410:	e801                	bnez	s0,ffffffffc0205420 <lab6_set_priority+0x2e>
    else
        current->lab6_priority = priority;
}
ffffffffc0205412:	60a2                	ld	ra,8(sp)
ffffffffc0205414:	6402                	ld	s0,0(sp)
        current->lab6_priority = 1;
ffffffffc0205416:	4705                	li	a4,1
ffffffffc0205418:	14e7aa23          	sw	a4,340(a5)
}
ffffffffc020541c:	0141                	addi	sp,sp,16
ffffffffc020541e:	8082                	ret
ffffffffc0205420:	60a2                	ld	ra,8(sp)
        current->lab6_priority = priority;
ffffffffc0205422:	1487aa23          	sw	s0,340(a5)
}
ffffffffc0205426:	6402                	ld	s0,0(sp)
ffffffffc0205428:	0141                	addi	sp,sp,16
ffffffffc020542a:	8082                	ret

ffffffffc020542c <lab6_set_estimated_burst>:

void lab6_set_estimated_burst(uint32_t burst)
{
    current->estimated_burst = burst == 0 ? 1 : burst;
ffffffffc020542c:	000db717          	auipc	a4,0xdb
ffffffffc0205430:	e2473703          	ld	a4,-476(a4) # ffffffffc02e0250 <current>
ffffffffc0205434:	87aa                	mv	a5,a0
ffffffffc0205436:	e111                	bnez	a0,ffffffffc020543a <lab6_set_estimated_burst+0xe>
ffffffffc0205438:	4785                	li	a5,1
ffffffffc020543a:	12f72023          	sw	a5,288(a4)
}
ffffffffc020543e:	8082                	ret

ffffffffc0205440 <switch_to>:
    .globl switch_to
switch_to:              # void switch_to(struct context *from, struct context *to)
                        # a0 = from, a1 = to

    # save the callee-saved registers of the outgoing context into *from
    sd ra, 0(a0)
ffffffffc0205440:	00153023          	sd	ra,0(a0)
    sd sp, 8(a0)
ffffffffc0205444:	00253423          	sd	sp,8(a0)
    sd s0, 16(a0)
ffffffffc0205448:	e900                	sd	s0,16(a0)
    sd s1, 24(a0)
ffffffffc020544a:	ed04                	sd	s1,24(a0)
    sd s2, 32(a0)
ffffffffc020544c:	03253023          	sd	s2,32(a0)
    sd s3, 40(a0)
ffffffffc0205450:	03353423          	sd	s3,40(a0)
    sd s4, 48(a0)
ffffffffc0205454:	03453823          	sd	s4,48(a0)
    sd s5, 56(a0)
ffffffffc0205458:	03553c23          	sd	s5,56(a0)
    sd s6, 64(a0)
ffffffffc020545c:	05653023          	sd	s6,64(a0)
    sd s7, 72(a0)
ffffffffc0205460:	05753423          	sd	s7,72(a0)
    sd s8, 80(a0)
ffffffffc0205464:	05853823          	sd	s8,80(a0)
    sd s9, 88(a0)
ffffffffc0205468:	05953c23          	sd	s9,88(a0)
    sd s10, 96(a0)
ffffffffc020546c:	07a53023          	sd	s10,96(a0)
    sd s11, 104(a0)
ffffffffc0205470:	07b53423          	sd	s11,104(a0)

    # restore the callee-saved registers of the incoming context from *to
    ld ra, 0(a1)
ffffffffc0205474:	0005b083          	ld	ra,0(a1) # 7ff00000 <_binary_obj___user_matrix_out_size+0x7fef3708>
    ld sp, 8(a1)
ffffffffc0205478:	0085b103          	ld	sp,8(a1)
    ld s0, 16(a1)
ffffffffc020547c:	6980                	ld	s0,16(a1)
    ld s1, 24(a1)
ffffffffc020547e:	6d84                	ld	s1,24(a1)
    ld s2, 32(a1)
ffffffffc0205480:	0205b903          	ld	s2,32(a1)
    ld s3, 40(a1)
ffffffffc0205484:	0285b983          	ld	s3,40(a1)
    ld s4, 48(a1)
ffffffffc0205488:	0305ba03          	ld	s4,48(a1)
    ld s5, 56(a1)
ffffffffc020548c:	0385ba83          	ld	s5,56(a1)
    ld s6, 64(a1)
ffffffffc0205490:	0405bb03          	ld	s6,64(a1)
    ld s7, 72(a1)
ffffffffc0205494:	0485bb83          	ld	s7,72(a1)
    ld s8, 80(a1)
ffffffffc0205498:	0505bc03          	ld	s8,80(a1)
    ld s9, 88(a1)
ffffffffc020549c:	0585bc83          	ld	s9,88(a1)
    ld s10, 96(a1)
ffffffffc02054a0:	0605bd03          	ld	s10,96(a1)
    ld s11, 104(a1)
ffffffffc02054a4:	0685bd83          	ld	s11,104(a1)

    ret
ffffffffc02054a8:	8082                	ret

ffffffffc02054aa <common_init>:

//lab6 function2 2513907
static void common_init(struct run_queue *rq)
{
    list_init(&rq->run_list);
    rq->proc_num = 0;
ffffffffc02054aa:	4795                	li	a5,5
ffffffffc02054ac:	1782                	slli	a5,a5,0x20
    elm->prev = elm->next = elm;
ffffffffc02054ae:	e508                	sd	a0,8(a0)
ffffffffc02054b0:	e108                	sd	a0,0(a0)
ffffffffc02054b2:	e91c                	sd	a5,16(a0)
    rq->max_time_slice = MAX_TIME_SLICE;
}
ffffffffc02054b4:	8082                	ret

ffffffffc02054b6 <SJF_pick_next>:
    return listelm->next;
ffffffffc02054b6:	651c                	ld	a5,8(a0)
    .pick_next = RR_pick_next,
    .proc_tick = RR_proc_tick,
};

static struct proc_struct *SJF_pick_next(struct run_queue *rq)
{
ffffffffc02054b8:	872a                	mv	a4,a0
    struct proc_struct *best = NULL;
ffffffffc02054ba:	4501                	li	a0,0
    list_entry_t *le;
    for (le = list_next(&rq->run_list); le != &rq->run_list; le = list_next(le))
ffffffffc02054bc:	00e78e63          	beq	a5,a4,ffffffffc02054d8 <SJF_pick_next+0x22>
    {
        struct proc_struct *proc = le2proc(le, run_link);
        // Strict comparison preserves FIFO order for equal estimates.
        if (best == NULL || proc->estimated_burst < best->estimated_burst)
ffffffffc02054c0:	c511                	beqz	a0,ffffffffc02054cc <SJF_pick_next+0x16>
ffffffffc02054c2:	4b90                	lw	a2,16(a5)
ffffffffc02054c4:	12052683          	lw	a3,288(a0)
ffffffffc02054c8:	00d67463          	bgeu	a2,a3,ffffffffc02054d0 <SJF_pick_next+0x1a>
        struct proc_struct *proc = le2proc(le, run_link);
ffffffffc02054cc:	ef078513          	addi	a0,a5,-272
ffffffffc02054d0:	679c                	ld	a5,8(a5)
    for (le = list_next(&rq->run_list); le != &rq->run_list; le = list_next(le))
ffffffffc02054d2:	fee797e3          	bne	a5,a4,ffffffffc02054c0 <SJF_pick_next+0xa>
ffffffffc02054d6:	8082                	ret
        {
            best = proc;
        }
    }
    return best;
}
ffffffffc02054d8:	8082                	ret

ffffffffc02054da <nonpreemptive_proc_tick>:
static void nonpreemptive_proc_tick(struct run_queue *rq, struct proc_struct *proc)
{
    // Preserve both time_slice and any pending voluntary reschedule request.
    (void)rq;
    (void)proc;
}
ffffffffc02054da:	8082                	ret

ffffffffc02054dc <common_dequeue>:
    return list->next == list;
ffffffffc02054dc:	1185b683          	ld	a3,280(a1)
    assert(!list_empty(&proc->run_link) && proc->rq == rq && rq->proc_num > 0);
ffffffffc02054e0:	11058713          	addi	a4,a1,272
ffffffffc02054e4:	02d70563          	beq	a4,a3,ffffffffc020550e <common_dequeue+0x32>
ffffffffc02054e8:	1085b603          	ld	a2,264(a1)
ffffffffc02054ec:	02a61163          	bne	a2,a0,ffffffffc020550e <common_dequeue+0x32>
ffffffffc02054f0:	4a1c                	lw	a5,16(a2)
ffffffffc02054f2:	cf91                	beqz	a5,ffffffffc020550e <common_dequeue+0x32>
    __list_del(listelm->prev, listelm->next);
ffffffffc02054f4:	1105b503          	ld	a0,272(a1)
    rq->proc_num--;
ffffffffc02054f8:	37fd                	addiw	a5,a5,-1
    prev->next = next;
ffffffffc02054fa:	e514                	sd	a3,8(a0)
    next->prev = prev;
ffffffffc02054fc:	e288                	sd	a0,0(a3)
    elm->prev = elm->next = elm;
ffffffffc02054fe:	10e5bc23          	sd	a4,280(a1)
ffffffffc0205502:	10e5b823          	sd	a4,272(a1)
    proc->rq = NULL;
ffffffffc0205506:	1005b423          	sd	zero,264(a1)
    rq->proc_num--;
ffffffffc020550a:	ca1c                	sw	a5,16(a2)
ffffffffc020550c:	8082                	ret
{
ffffffffc020550e:	1141                	addi	sp,sp,-16
    assert(!list_empty(&proc->run_link) && proc->rq == rq && rq->proc_num > 0);
ffffffffc0205510:	00002697          	auipc	a3,0x2
ffffffffc0205514:	56868693          	addi	a3,a3,1384 # ffffffffc0207a78 <default_pmm_manager+0x1000>
ffffffffc0205518:	00001617          	auipc	a2,0x1
ffffffffc020551c:	1b060613          	addi	a2,a2,432 # ffffffffc02066c8 <commands+0x5f0>
ffffffffc0205520:	45e9                	li	a1,26
ffffffffc0205522:	00002517          	auipc	a0,0x2
ffffffffc0205526:	59e50513          	addi	a0,a0,1438 # ffffffffc0207ac0 <default_pmm_manager+0x1048>
{
ffffffffc020552a:	e406                	sd	ra,8(sp)
    assert(!list_empty(&proc->run_link) && proc->rq == rq && rq->proc_num > 0);
ffffffffc020552c:	f29fa0ef          	jal	ra,ffffffffc0200454 <__panic>

ffffffffc0205530 <common_enqueue.part.0>:
static void common_enqueue(struct run_queue *rq, struct proc_struct *proc)
ffffffffc0205530:	1141                	addi	sp,sp,-16
    assert(list_empty(&proc->run_link) && proc->rq == NULL);
ffffffffc0205532:	00002697          	auipc	a3,0x2
ffffffffc0205536:	5ae68693          	addi	a3,a3,1454 # ffffffffc0207ae0 <default_pmm_manager+0x1068>
ffffffffc020553a:	00001617          	auipc	a2,0x1
ffffffffc020553e:	18e60613          	addi	a2,a2,398 # ffffffffc02066c8 <commands+0x5f0>
ffffffffc0205542:	45c9                	li	a1,18
ffffffffc0205544:	00002517          	auipc	a0,0x2
ffffffffc0205548:	57c50513          	addi	a0,a0,1404 # ffffffffc0207ac0 <default_pmm_manager+0x1048>
static void common_enqueue(struct run_queue *rq, struct proc_struct *proc)
ffffffffc020554c:	e406                	sd	ra,8(sp)
    assert(list_empty(&proc->run_link) && proc->rq == NULL);
ffffffffc020554e:	f07fa0ef          	jal	ra,ffffffffc0200454 <__panic>

ffffffffc0205552 <common_enqueue>:
ffffffffc0205552:	1185b703          	ld	a4,280(a1)
ffffffffc0205556:	11058793          	addi	a5,a1,272
ffffffffc020555a:	02e79363          	bne	a5,a4,ffffffffc0205580 <common_enqueue+0x2e>
ffffffffc020555e:	1085b703          	ld	a4,264(a1)
ffffffffc0205562:	ef19                	bnez	a4,ffffffffc0205580 <common_enqueue+0x2e>
    __list_add(elm, listelm->prev, listelm);
ffffffffc0205564:	6114                	ld	a3,0(a0)
    rq->proc_num++;
ffffffffc0205566:	4918                	lw	a4,16(a0)
    prev->next = next->prev = elm;
ffffffffc0205568:	e11c                	sd	a5,0(a0)
ffffffffc020556a:	e69c                	sd	a5,8(a3)
    elm->next = next;
ffffffffc020556c:	10a5bc23          	sd	a0,280(a1)
    elm->prev = prev;
ffffffffc0205570:	10d5b823          	sd	a3,272(a1)
    proc->rq = rq;
ffffffffc0205574:	10a5b423          	sd	a0,264(a1)
    rq->proc_num++;
ffffffffc0205578:	0017079b          	addiw	a5,a4,1
ffffffffc020557c:	c91c                	sw	a5,16(a0)
ffffffffc020557e:	8082                	ret
{
ffffffffc0205580:	1141                	addi	sp,sp,-16
ffffffffc0205582:	e406                	sd	ra,8(sp)
ffffffffc0205584:	fadff0ef          	jal	ra,ffffffffc0205530 <common_enqueue.part.0>

ffffffffc0205588 <sched_class_proc_tick>:
    return sched_class->pick_next(rq);
}

void sched_class_proc_tick(struct proc_struct *proc)
{
    if (proc != idleproc)
ffffffffc0205588:	000db797          	auipc	a5,0xdb
ffffffffc020558c:	cd07b783          	ld	a5,-816(a5) # ffffffffc02e0258 <idleproc>
{
ffffffffc0205590:	85aa                	mv	a1,a0
    if (proc != idleproc)
ffffffffc0205592:	00a78c63          	beq	a5,a0,ffffffffc02055aa <sched_class_proc_tick+0x22>
    {
        sched_class->proc_tick(rq, proc);
ffffffffc0205596:	000db797          	auipc	a5,0xdb
ffffffffc020559a:	ce27b783          	ld	a5,-798(a5) # ffffffffc02e0278 <sched_class>
ffffffffc020559e:	779c                	ld	a5,40(a5)
ffffffffc02055a0:	000db517          	auipc	a0,0xdb
ffffffffc02055a4:	cd053503          	ld	a0,-816(a0) # ffffffffc02e0270 <rq>
ffffffffc02055a8:	8782                	jr	a5
    }
    else
    {
        proc->need_resched = 1;
ffffffffc02055aa:	4705                	li	a4,1
ffffffffc02055ac:	ef98                	sd	a4,24(a5)
    }
}
ffffffffc02055ae:	8082                	ret

ffffffffc02055b0 <sched_init>:

static struct run_queue __rq;

void sched_init(void)
{
ffffffffc02055b0:	1141                	addi	sp,sp,-16
    list_init(&timer_list);

#if defined(SCHED_FIFO)
    sched_class = &fifo_sched_class;
#elif defined(SCHED_SJF)
    sched_class = &sjf_sched_class;
ffffffffc02055b2:	000d6717          	auipc	a4,0xd6
ffffffffc02055b6:	79e70713          	addi	a4,a4,1950 # ffffffffc02dbd50 <sjf_sched_class>
{
ffffffffc02055ba:	e022                	sd	s0,0(sp)
ffffffffc02055bc:	e406                	sd	ra,8(sp)
    elm->prev = elm->next = elm;
ffffffffc02055be:	000db797          	auipc	a5,0xdb
ffffffffc02055c2:	c2a78793          	addi	a5,a5,-982 # ffffffffc02e01e8 <timer_list>
    sched_class = &default_sched_class;
#endif

    rq = &__rq;
    rq->max_time_slice = MAX_TIME_SLICE;
    sched_class->init(rq);
ffffffffc02055c6:	6714                	ld	a3,8(a4)
    rq = &__rq;
ffffffffc02055c8:	000db517          	auipc	a0,0xdb
ffffffffc02055cc:	c0050513          	addi	a0,a0,-1024 # ffffffffc02e01c8 <__rq>
ffffffffc02055d0:	e79c                	sd	a5,8(a5)
ffffffffc02055d2:	e39c                	sd	a5,0(a5)
    rq->max_time_slice = MAX_TIME_SLICE;
ffffffffc02055d4:	4795                	li	a5,5
ffffffffc02055d6:	c95c                	sw	a5,20(a0)
    sched_class = &sjf_sched_class;
ffffffffc02055d8:	000db417          	auipc	s0,0xdb
ffffffffc02055dc:	ca040413          	addi	s0,s0,-864 # ffffffffc02e0278 <sched_class>
    rq = &__rq;
ffffffffc02055e0:	000db797          	auipc	a5,0xdb
ffffffffc02055e4:	c8a7b823          	sd	a0,-880(a5) # ffffffffc02e0270 <rq>
    sched_class = &sjf_sched_class;
ffffffffc02055e8:	e018                	sd	a4,0(s0)
    sched_class->init(rq);
ffffffffc02055ea:	9682                	jalr	a3

    cprintf("sched class: %s\n", sched_class->name);
ffffffffc02055ec:	601c                	ld	a5,0(s0)
}
ffffffffc02055ee:	6402                	ld	s0,0(sp)
ffffffffc02055f0:	60a2                	ld	ra,8(sp)
    cprintf("sched class: %s\n", sched_class->name);
ffffffffc02055f2:	638c                	ld	a1,0(a5)
ffffffffc02055f4:	00002517          	auipc	a0,0x2
ffffffffc02055f8:	57450513          	addi	a0,a0,1396 # ffffffffc0207b68 <default_pmm_manager+0x10f0>
}
ffffffffc02055fc:	0141                	addi	sp,sp,16
    cprintf("sched class: %s\n", sched_class->name);
ffffffffc02055fe:	b9bfa06f          	j	ffffffffc0200198 <cprintf>

ffffffffc0205602 <wakeup_proc>:

void wakeup_proc(struct proc_struct *proc)
{
    assert(proc->state != PROC_ZOMBIE);
ffffffffc0205602:	4118                	lw	a4,0(a0)
{
ffffffffc0205604:	1101                	addi	sp,sp,-32
ffffffffc0205606:	ec06                	sd	ra,24(sp)
ffffffffc0205608:	e822                	sd	s0,16(sp)
ffffffffc020560a:	e426                	sd	s1,8(sp)
    assert(proc->state != PROC_ZOMBIE);
ffffffffc020560c:	478d                	li	a5,3
ffffffffc020560e:	08f70363          	beq	a4,a5,ffffffffc0205694 <wakeup_proc+0x92>
ffffffffc0205612:	842a                	mv	s0,a0
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0205614:	100027f3          	csrr	a5,sstatus
ffffffffc0205618:	8b89                	andi	a5,a5,2
    return 0;
ffffffffc020561a:	4481                	li	s1,0
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc020561c:	e7bd                	bnez	a5,ffffffffc020568a <wakeup_proc+0x88>
    bool intr_flag;
    local_intr_save(intr_flag);
    {
        if (proc->state != PROC_RUNNABLE)
ffffffffc020561e:	4789                	li	a5,2
ffffffffc0205620:	04f70863          	beq	a4,a5,ffffffffc0205670 <wakeup_proc+0x6e>
        {
            proc->state = PROC_RUNNABLE;
ffffffffc0205624:	c01c                	sw	a5,0(s0)
            proc->wait_state = 0;
ffffffffc0205626:	0e042623          	sw	zero,236(s0)
            if (proc != current)
ffffffffc020562a:	000db797          	auipc	a5,0xdb
ffffffffc020562e:	c267b783          	ld	a5,-986(a5) # ffffffffc02e0250 <current>
ffffffffc0205632:	02878363          	beq	a5,s0,ffffffffc0205658 <wakeup_proc+0x56>
    if (proc != idleproc)
ffffffffc0205636:	000db797          	auipc	a5,0xdb
ffffffffc020563a:	c227b783          	ld	a5,-990(a5) # ffffffffc02e0258 <idleproc>
ffffffffc020563e:	00f40d63          	beq	s0,a5,ffffffffc0205658 <wakeup_proc+0x56>
        sched_class->enqueue(rq, proc);
ffffffffc0205642:	000db797          	auipc	a5,0xdb
ffffffffc0205646:	c367b783          	ld	a5,-970(a5) # ffffffffc02e0278 <sched_class>
ffffffffc020564a:	6b9c                	ld	a5,16(a5)
ffffffffc020564c:	85a2                	mv	a1,s0
ffffffffc020564e:	000db517          	auipc	a0,0xdb
ffffffffc0205652:	c2253503          	ld	a0,-990(a0) # ffffffffc02e0270 <rq>
ffffffffc0205656:	9782                	jalr	a5
    if (flag)
ffffffffc0205658:	e491                	bnez	s1,ffffffffc0205664 <wakeup_proc+0x62>
        {
            warn("wakeup runnable process.\n");
        }
    }
    local_intr_restore(intr_flag);
}
ffffffffc020565a:	60e2                	ld	ra,24(sp)
ffffffffc020565c:	6442                	ld	s0,16(sp)
ffffffffc020565e:	64a2                	ld	s1,8(sp)
ffffffffc0205660:	6105                	addi	sp,sp,32
ffffffffc0205662:	8082                	ret
ffffffffc0205664:	6442                	ld	s0,16(sp)
ffffffffc0205666:	60e2                	ld	ra,24(sp)
ffffffffc0205668:	64a2                	ld	s1,8(sp)
ffffffffc020566a:	6105                	addi	sp,sp,32
        intr_enable();
ffffffffc020566c:	afefb06f          	j	ffffffffc020096a <intr_enable>
            warn("wakeup runnable process.\n");
ffffffffc0205670:	00002617          	auipc	a2,0x2
ffffffffc0205674:	54860613          	addi	a2,a2,1352 # ffffffffc0207bb8 <default_pmm_manager+0x1140>
ffffffffc0205678:	05d00593          	li	a1,93
ffffffffc020567c:	00002517          	auipc	a0,0x2
ffffffffc0205680:	52450513          	addi	a0,a0,1316 # ffffffffc0207ba0 <default_pmm_manager+0x1128>
ffffffffc0205684:	e39fa0ef          	jal	ra,ffffffffc02004bc <__warn>
ffffffffc0205688:	bfc1                	j	ffffffffc0205658 <wakeup_proc+0x56>
        intr_disable();
ffffffffc020568a:	ae6fb0ef          	jal	ra,ffffffffc0200970 <intr_disable>
        if (proc->state != PROC_RUNNABLE)
ffffffffc020568e:	4018                	lw	a4,0(s0)
        return 1;
ffffffffc0205690:	4485                	li	s1,1
ffffffffc0205692:	b771                	j	ffffffffc020561e <wakeup_proc+0x1c>
    assert(proc->state != PROC_ZOMBIE);
ffffffffc0205694:	00002697          	auipc	a3,0x2
ffffffffc0205698:	4ec68693          	addi	a3,a3,1260 # ffffffffc0207b80 <default_pmm_manager+0x1108>
ffffffffc020569c:	00001617          	auipc	a2,0x1
ffffffffc02056a0:	02c60613          	addi	a2,a2,44 # ffffffffc02066c8 <commands+0x5f0>
ffffffffc02056a4:	04e00593          	li	a1,78
ffffffffc02056a8:	00002517          	auipc	a0,0x2
ffffffffc02056ac:	4f850513          	addi	a0,a0,1272 # ffffffffc0207ba0 <default_pmm_manager+0x1128>
ffffffffc02056b0:	da5fa0ef          	jal	ra,ffffffffc0200454 <__panic>

ffffffffc02056b4 <schedule>:

//lab4 请补充你在lab4中的代码
// 2513447
void schedule(void)
{
ffffffffc02056b4:	7179                	addi	sp,sp,-48
ffffffffc02056b6:	f406                	sd	ra,40(sp)
ffffffffc02056b8:	f022                	sd	s0,32(sp)
ffffffffc02056ba:	ec26                	sd	s1,24(sp)
ffffffffc02056bc:	e84a                	sd	s2,16(sp)
ffffffffc02056be:	e44e                	sd	s3,8(sp)
ffffffffc02056c0:	e052                	sd	s4,0(sp)
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc02056c2:	100027f3          	csrr	a5,sstatus
ffffffffc02056c6:	8b89                	andi	a5,a5,2
ffffffffc02056c8:	4a01                	li	s4,0
ffffffffc02056ca:	e3cd                	bnez	a5,ffffffffc020576c <schedule+0xb8>
    bool intr_flag;
    local_intr_save(intr_flag);
    {
        current->need_resched = 0;
ffffffffc02056cc:	000db497          	auipc	s1,0xdb
ffffffffc02056d0:	b8448493          	addi	s1,s1,-1148 # ffffffffc02e0250 <current>
ffffffffc02056d4:	608c                	ld	a1,0(s1)
        sched_class->enqueue(rq, proc);
ffffffffc02056d6:	000db997          	auipc	s3,0xdb
ffffffffc02056da:	ba298993          	addi	s3,s3,-1118 # ffffffffc02e0278 <sched_class>
ffffffffc02056de:	000db917          	auipc	s2,0xdb
ffffffffc02056e2:	b9290913          	addi	s2,s2,-1134 # ffffffffc02e0270 <rq>
        if (current->state == PROC_RUNNABLE)
ffffffffc02056e6:	4194                	lw	a3,0(a1)
        current->need_resched = 0;
ffffffffc02056e8:	0005bc23          	sd	zero,24(a1)
        if (current->state == PROC_RUNNABLE)
ffffffffc02056ec:	4709                	li	a4,2
        sched_class->enqueue(rq, proc);
ffffffffc02056ee:	0009b783          	ld	a5,0(s3)
ffffffffc02056f2:	00093503          	ld	a0,0(s2)
        if (current->state == PROC_RUNNABLE)
ffffffffc02056f6:	04e68e63          	beq	a3,a4,ffffffffc0205752 <schedule+0x9e>
    return sched_class->pick_next(rq);
ffffffffc02056fa:	739c                	ld	a5,32(a5)
ffffffffc02056fc:	9782                	jalr	a5
ffffffffc02056fe:	842a                	mv	s0,a0
        {
            sched_class_enqueue(current);
        }

        struct proc_struct *next = sched_class_pick_next();
        if (next != NULL)
ffffffffc0205700:	c521                	beqz	a0,ffffffffc0205748 <schedule+0x94>
    sched_class->dequeue(rq, proc);
ffffffffc0205702:	0009b783          	ld	a5,0(s3)
ffffffffc0205706:	00093503          	ld	a0,0(s2)
ffffffffc020570a:	85a2                	mv	a1,s0
ffffffffc020570c:	6f9c                	ld	a5,24(a5)
ffffffffc020570e:	9782                	jalr	a5
        else
        {
            next = idleproc;
        }

        next->runs++;
ffffffffc0205710:	441c                	lw	a5,8(s0)
        if (next != current)
ffffffffc0205712:	6098                	ld	a4,0(s1)
        next->runs++;
ffffffffc0205714:	2785                	addiw	a5,a5,1
ffffffffc0205716:	c41c                	sw	a5,8(s0)
        if (next != current)
ffffffffc0205718:	00870563          	beq	a4,s0,ffffffffc0205722 <schedule+0x6e>
        {
            proc_run(next);
ffffffffc020571c:	8522                	mv	a0,s0
ffffffffc020571e:	d90ff0ef          	jal	ra,ffffffffc0204cae <proc_run>
    if (flag)
ffffffffc0205722:	000a1a63          	bnez	s4,ffffffffc0205736 <schedule+0x82>
        }
    }
    local_intr_restore(intr_flag);
}
ffffffffc0205726:	70a2                	ld	ra,40(sp)
ffffffffc0205728:	7402                	ld	s0,32(sp)
ffffffffc020572a:	64e2                	ld	s1,24(sp)
ffffffffc020572c:	6942                	ld	s2,16(sp)
ffffffffc020572e:	69a2                	ld	s3,8(sp)
ffffffffc0205730:	6a02                	ld	s4,0(sp)
ffffffffc0205732:	6145                	addi	sp,sp,48
ffffffffc0205734:	8082                	ret
ffffffffc0205736:	7402                	ld	s0,32(sp)
ffffffffc0205738:	70a2                	ld	ra,40(sp)
ffffffffc020573a:	64e2                	ld	s1,24(sp)
ffffffffc020573c:	6942                	ld	s2,16(sp)
ffffffffc020573e:	69a2                	ld	s3,8(sp)
ffffffffc0205740:	6a02                	ld	s4,0(sp)
ffffffffc0205742:	6145                	addi	sp,sp,48
        intr_enable();
ffffffffc0205744:	a26fb06f          	j	ffffffffc020096a <intr_enable>
            next = idleproc;
ffffffffc0205748:	000db417          	auipc	s0,0xdb
ffffffffc020574c:	b1043403          	ld	s0,-1264(s0) # ffffffffc02e0258 <idleproc>
ffffffffc0205750:	b7c1                	j	ffffffffc0205710 <schedule+0x5c>
    if (proc != idleproc)
ffffffffc0205752:	000db717          	auipc	a4,0xdb
ffffffffc0205756:	b0673703          	ld	a4,-1274(a4) # ffffffffc02e0258 <idleproc>
ffffffffc020575a:	fae580e3          	beq	a1,a4,ffffffffc02056fa <schedule+0x46>
        sched_class->enqueue(rq, proc);
ffffffffc020575e:	6b9c                	ld	a5,16(a5)
ffffffffc0205760:	9782                	jalr	a5
    return sched_class->pick_next(rq);
ffffffffc0205762:	0009b783          	ld	a5,0(s3)
ffffffffc0205766:	00093503          	ld	a0,0(s2)
ffffffffc020576a:	bf41                	j	ffffffffc02056fa <schedule+0x46>
        intr_disable();
ffffffffc020576c:	a04fb0ef          	jal	ra,ffffffffc0200970 <intr_disable>
        return 1;
ffffffffc0205770:	4a05                	li	s4,1
ffffffffc0205772:	bfa9                	j	ffffffffc02056cc <schedule+0x18>

ffffffffc0205774 <sys_getpid>:
    return do_kill(pid);
}

static int sys_getpid(uint64_t arg[])
{
    return current->pid;
ffffffffc0205774:	000db797          	auipc	a5,0xdb
ffffffffc0205778:	adc7b783          	ld	a5,-1316(a5) # ffffffffc02e0250 <current>
}
ffffffffc020577c:	43c8                	lw	a0,4(a5)
ffffffffc020577e:	8082                	ret

ffffffffc0205780 <sys_gettime>:
    return 0;
}


static int sys_gettime(uint64_t arg[]){
    return (int)ticks*10;
ffffffffc0205780:	000db797          	auipc	a5,0xdb
ffffffffc0205784:	a807b783          	ld	a5,-1408(a5) # ffffffffc02e0200 <ticks>
ffffffffc0205788:	0027951b          	slliw	a0,a5,0x2
ffffffffc020578c:	9d3d                	addw	a0,a0,a5
}
ffffffffc020578e:	0015151b          	slliw	a0,a0,0x1
ffffffffc0205792:	8082                	ret

ffffffffc0205794 <sys_lab6_set_priority>:
static int sys_lab6_set_priority(uint64_t arg[]){
    uint64_t priority = (uint64_t)arg[0];
    lab6_set_priority(priority);
ffffffffc0205794:	4108                	lw	a0,0(a0)
static int sys_lab6_set_priority(uint64_t arg[]){
ffffffffc0205796:	1141                	addi	sp,sp,-16
ffffffffc0205798:	e406                	sd	ra,8(sp)
    lab6_set_priority(priority);
ffffffffc020579a:	c59ff0ef          	jal	ra,ffffffffc02053f2 <lab6_set_priority>
    return 0;
}
ffffffffc020579e:	60a2                	ld	ra,8(sp)
ffffffffc02057a0:	4501                	li	a0,0
ffffffffc02057a2:	0141                	addi	sp,sp,16
ffffffffc02057a4:	8082                	ret

ffffffffc02057a6 <sys_lab6_set_estimated_burst>:
static int sys_lab6_set_estimated_burst(uint64_t arg[])
{
    lab6_set_estimated_burst((uint32_t)arg[0]);
ffffffffc02057a6:	4108                	lw	a0,0(a0)
{
ffffffffc02057a8:	1141                	addi	sp,sp,-16
ffffffffc02057aa:	e406                	sd	ra,8(sp)
    lab6_set_estimated_burst((uint32_t)arg[0]);
ffffffffc02057ac:	c81ff0ef          	jal	ra,ffffffffc020542c <lab6_set_estimated_burst>
    return 0;
}
ffffffffc02057b0:	60a2                	ld	ra,8(sp)
ffffffffc02057b2:	4501                	li	a0,0
ffffffffc02057b4:	0141                	addi	sp,sp,16
ffffffffc02057b6:	8082                	ret

ffffffffc02057b8 <sys_pgdir>:
{
ffffffffc02057b8:	1141                	addi	sp,sp,-16
ffffffffc02057ba:	e406                	sd	ra,8(sp)
    print_pgdir();
ffffffffc02057bc:	de9fd0ef          	jal	ra,ffffffffc02035a4 <print_pgdir>
}
ffffffffc02057c0:	60a2                	ld	ra,8(sp)
ffffffffc02057c2:	4501                	li	a0,0
ffffffffc02057c4:	0141                	addi	sp,sp,16
ffffffffc02057c6:	8082                	ret

ffffffffc02057c8 <sys_putc>:
    cputchar((int)arg[0]);
ffffffffc02057c8:	4108                	lw	a0,0(a0)
{
ffffffffc02057ca:	1141                	addi	sp,sp,-16
ffffffffc02057cc:	e406                	sd	ra,8(sp)
    cputchar((int)arg[0]);
ffffffffc02057ce:	a01fa0ef          	jal	ra,ffffffffc02001ce <cputchar>
}
ffffffffc02057d2:	60a2                	ld	ra,8(sp)
ffffffffc02057d4:	4501                	li	a0,0
ffffffffc02057d6:	0141                	addi	sp,sp,16
ffffffffc02057d8:	8082                	ret

ffffffffc02057da <sys_kill>:
    int pid = (int)arg[0];
ffffffffc02057da:	6108                	ld	a0,0(a0)
ffffffffc02057dc:	0005079b          	sext.w	a5,a0
    if ((int64_t)arg[0] != (int64_t)pid)
ffffffffc02057e0:	00f51463          	bne	a0,a5,ffffffffc02057e8 <sys_kill+0xe>
    return do_kill(pid);
ffffffffc02057e4:	a6aff06f          	j	ffffffffc0204a4e <do_kill>
}
ffffffffc02057e8:	5575                	li	a0,-3
ffffffffc02057ea:	8082                	ret

ffffffffc02057ec <sys_yield>:
    return do_yield();
ffffffffc02057ec:	a52ff06f          	j	ffffffffc0204a3e <do_yield>

ffffffffc02057f0 <syscall_buffer_ok>:
{
ffffffffc02057f0:	7139                	addi	sp,sp,-64
    struct mm_struct *mm = current->mm;
ffffffffc02057f2:	000db797          	auipc	a5,0xdb
ffffffffc02057f6:	a5e7b783          	ld	a5,-1442(a5) # ffffffffc02e0250 <current>
{
ffffffffc02057fa:	f04a                	sd	s2,32(sp)
    struct mm_struct *mm = current->mm;
ffffffffc02057fc:	0287b903          	ld	s2,40(a5)
{
ffffffffc0205800:	f822                	sd	s0,48(sp)
ffffffffc0205802:	f426                	sd	s1,40(sp)
ffffffffc0205804:	ec4e                	sd	s3,24(sp)
ffffffffc0205806:	fc06                	sd	ra,56(sp)
ffffffffc0205808:	e852                	sd	s4,16(sp)
ffffffffc020580a:	e456                	sd	s5,8(sp)
ffffffffc020580c:	842a                	mv	s0,a0
ffffffffc020580e:	84ae                	mv	s1,a1
ffffffffc0205810:	89b2                	mv	s3,a2
    if (mm == NULL && !trap_in_kernel(current->tf))
ffffffffc0205812:	04090763          	beqz	s2,ffffffffc0205860 <syscall_buffer_ok+0x70>
    if (!user_mem_check(mm, addr, len, write))
ffffffffc0205816:	86b2                	mv	a3,a2
ffffffffc0205818:	862e                	mv	a2,a1
ffffffffc020581a:	85aa                	mv	a1,a0
ffffffffc020581c:	854a                	mv	a0,s2
ffffffffc020581e:	d98fe0ef          	jal	ra,ffffffffc0203db6 <user_mem_check>
ffffffffc0205822:	c139                	beqz	a0,ffffffffc0205868 <syscall_buffer_ok+0x78>
        if (mm->pgdir == NULL)
ffffffffc0205824:	01893503          	ld	a0,24(s2)
ffffffffc0205828:	c121                	beqz	a0,ffffffffc0205868 <syscall_buffer_ok+0x78>
        for (uintptr_t la = ROUNDDOWN(addr, PGSIZE); la < end; la += PGSIZE)
ffffffffc020582a:	75fd                	lui	a1,0xfffff
        uintptr_t end = addr + len;
ffffffffc020582c:	94a2                	add	s1,s1,s0
        for (uintptr_t la = ROUNDDOWN(addr, PGSIZE); la < end; la += PGSIZE)
ffffffffc020582e:	8c6d                	and	s0,s0,a1
            if (ptep == NULL || (*ptep & (PTE_V | PTE_U | PTE_R)) !=
ffffffffc0205830:	4acd                	li	s5,19
        for (uintptr_t la = ROUNDDOWN(addr, PGSIZE); la < end; la += PGSIZE)
ffffffffc0205832:	6a05                	lui	s4,0x1
ffffffffc0205834:	04947d63          	bgeu	s0,s1,ffffffffc020588e <syscall_buffer_ok+0x9e>
            pte_t *ptep = get_pte(mm->pgdir, la, 0);
ffffffffc0205838:	85a2                	mv	a1,s0
ffffffffc020583a:	4601                	li	a2,0
ffffffffc020583c:	e56fc0ef          	jal	ra,ffffffffc0201e92 <get_pte>
        for (uintptr_t la = ROUNDDOWN(addr, PGSIZE); la < end; la += PGSIZE)
ffffffffc0205840:	9452                	add	s0,s0,s4
            if (ptep == NULL || (*ptep & (PTE_V | PTE_U | PTE_R)) !=
ffffffffc0205842:	c11d                	beqz	a0,ffffffffc0205868 <syscall_buffer_ok+0x78>
ffffffffc0205844:	611c                	ld	a5,0(a0)
ffffffffc0205846:	0137f713          	andi	a4,a5,19
            if (write && !(*ptep & PTE_W))
ffffffffc020584a:	8b91                	andi	a5,a5,4
            if (ptep == NULL || (*ptep & (PTE_V | PTE_U | PTE_R)) !=
ffffffffc020584c:	01571e63          	bne	a4,s5,ffffffffc0205868 <syscall_buffer_ok+0x78>
            if (write && !(*ptep & PTE_W))
ffffffffc0205850:	00098363          	beqz	s3,ffffffffc0205856 <syscall_buffer_ok+0x66>
ffffffffc0205854:	cb91                	beqz	a5,ffffffffc0205868 <syscall_buffer_ok+0x78>
        for (uintptr_t la = ROUNDDOWN(addr, PGSIZE); la < end; la += PGSIZE)
ffffffffc0205856:	02947c63          	bgeu	s0,s1,ffffffffc020588e <syscall_buffer_ok+0x9e>
            pte_t *ptep = get_pte(mm->pgdir, la, 0);
ffffffffc020585a:	01893503          	ld	a0,24(s2)
ffffffffc020585e:	bfe9                	j	ffffffffc0205838 <syscall_buffer_ok+0x48>
    if (mm == NULL && !trap_in_kernel(current->tf))
ffffffffc0205860:	73c8                	ld	a0,160(a5)
ffffffffc0205862:	930fb0ef          	jal	ra,ffffffffc0200992 <trap_in_kernel>
ffffffffc0205866:	e919                	bnez	a0,ffffffffc020587c <syscall_buffer_ok+0x8c>
        return 0;
ffffffffc0205868:	4501                	li	a0,0
}
ffffffffc020586a:	70e2                	ld	ra,56(sp)
ffffffffc020586c:	7442                	ld	s0,48(sp)
ffffffffc020586e:	74a2                	ld	s1,40(sp)
ffffffffc0205870:	7902                	ld	s2,32(sp)
ffffffffc0205872:	69e2                	ld	s3,24(sp)
ffffffffc0205874:	6a42                	ld	s4,16(sp)
ffffffffc0205876:	6aa2                	ld	s5,8(sp)
ffffffffc0205878:	6121                	addi	sp,sp,64
ffffffffc020587a:	8082                	ret
    if (!user_mem_check(mm, addr, len, write))
ffffffffc020587c:	86ce                	mv	a3,s3
ffffffffc020587e:	8626                	mv	a2,s1
ffffffffc0205880:	85a2                	mv	a1,s0
ffffffffc0205882:	4501                	li	a0,0
ffffffffc0205884:	d32fe0ef          	jal	ra,ffffffffc0203db6 <user_mem_check>
ffffffffc0205888:	00a03533          	snez	a0,a0
ffffffffc020588c:	bff9                	j	ffffffffc020586a <syscall_buffer_ok+0x7a>
    return 1;
ffffffffc020588e:	4505                	li	a0,1
ffffffffc0205890:	bfe9                	j	ffffffffc020586a <syscall_buffer_ok+0x7a>

ffffffffc0205892 <sys_exec>:
{
ffffffffc0205892:	7179                	addi	sp,sp,-48
ffffffffc0205894:	ec26                	sd	s1,24(sp)
    const char *name = (const char *)(uintptr_t)arg[0];
ffffffffc0205896:	6104                	ld	s1,0(a0)
{
ffffffffc0205898:	f022                	sd	s0,32(sp)
ffffffffc020589a:	e84a                	sd	s2,16(sp)
ffffffffc020589c:	e44e                	sd	s3,8(sp)
ffffffffc020589e:	f406                	sd	ra,40(sp)
    size_t len = (size_t)arg[1];
ffffffffc02058a0:	00853983          	ld	s3,8(a0)
    unsigned char *binary = (unsigned char *)(uintptr_t)arg[2];
ffffffffc02058a4:	01053903          	ld	s2,16(a0)
    size_t size = (size_t)arg[3];
ffffffffc02058a8:	6d00                	ld	s0,24(a0)
    if ((name != NULL && len != 0 &&
ffffffffc02058aa:	c099                	beqz	s1,ffffffffc02058b0 <sys_exec+0x1e>
ffffffffc02058ac:	02099563          	bnez	s3,ffffffffc02058d6 <sys_exec+0x44>
         !syscall_buffer_ok((uintptr_t)name, len, 0)) ||
ffffffffc02058b0:	c80d                	beqz	s0,ffffffffc02058e2 <sys_exec+0x50>
        size == 0 || !syscall_buffer_ok((uintptr_t)binary, size, 0))
ffffffffc02058b2:	4601                	li	a2,0
ffffffffc02058b4:	85a2                	mv	a1,s0
ffffffffc02058b6:	854a                	mv	a0,s2
ffffffffc02058b8:	f39ff0ef          	jal	ra,ffffffffc02057f0 <syscall_buffer_ok>
ffffffffc02058bc:	c11d                	beqz	a0,ffffffffc02058e2 <sys_exec+0x50>
    return do_execve(name, len, binary, size);
ffffffffc02058be:	86a2                	mv	a3,s0
}
ffffffffc02058c0:	7402                	ld	s0,32(sp)
ffffffffc02058c2:	70a2                	ld	ra,40(sp)
    return do_execve(name, len, binary, size);
ffffffffc02058c4:	864a                	mv	a2,s2
ffffffffc02058c6:	85ce                	mv	a1,s3
}
ffffffffc02058c8:	6942                	ld	s2,16(sp)
ffffffffc02058ca:	69a2                	ld	s3,8(sp)
    return do_execve(name, len, binary, size);
ffffffffc02058cc:	8526                	mv	a0,s1
}
ffffffffc02058ce:	64e2                	ld	s1,24(sp)
ffffffffc02058d0:	6145                	addi	sp,sp,48
    return do_execve(name, len, binary, size);
ffffffffc02058d2:	c4cff06f          	j	ffffffffc0204d1e <do_execve>
         !syscall_buffer_ok((uintptr_t)name, len, 0)) ||
ffffffffc02058d6:	4601                	li	a2,0
ffffffffc02058d8:	85ce                	mv	a1,s3
ffffffffc02058da:	8526                	mv	a0,s1
ffffffffc02058dc:	f15ff0ef          	jal	ra,ffffffffc02057f0 <syscall_buffer_ok>
    if ((name != NULL && len != 0 &&
ffffffffc02058e0:	f961                	bnez	a0,ffffffffc02058b0 <sys_exec+0x1e>
}
ffffffffc02058e2:	70a2                	ld	ra,40(sp)
ffffffffc02058e4:	7402                	ld	s0,32(sp)
ffffffffc02058e6:	64e2                	ld	s1,24(sp)
ffffffffc02058e8:	6942                	ld	s2,16(sp)
ffffffffc02058ea:	69a2                	ld	s3,8(sp)
ffffffffc02058ec:	5575                	li	a0,-3
ffffffffc02058ee:	6145                	addi	sp,sp,48
ffffffffc02058f0:	8082                	ret

ffffffffc02058f2 <sys_wait>:
    int pid = (int)arg[0];
ffffffffc02058f2:	611c                	ld	a5,0(a0)
{
ffffffffc02058f4:	1101                	addi	sp,sp,-32
ffffffffc02058f6:	e426                	sd	s1,8(sp)
ffffffffc02058f8:	ec06                	sd	ra,24(sp)
ffffffffc02058fa:	e822                	sd	s0,16(sp)
    int pid = (int)arg[0];
ffffffffc02058fc:	0007849b          	sext.w	s1,a5
    if ((int64_t)arg[0] != (int64_t)pid)
ffffffffc0205900:	02979263          	bne	a5,s1,ffffffffc0205924 <sys_wait+0x32>
    int *code_store = (int *)(uintptr_t)arg[1];
ffffffffc0205904:	6500                	ld	s0,8(a0)
    if (code_store != NULL &&
ffffffffc0205906:	c419                	beqz	s0,ffffffffc0205914 <sys_wait+0x22>
        !syscall_buffer_ok((uintptr_t)code_store, sizeof(*code_store), 1))
ffffffffc0205908:	4605                	li	a2,1
ffffffffc020590a:	4591                	li	a1,4
ffffffffc020590c:	8522                	mv	a0,s0
ffffffffc020590e:	ee3ff0ef          	jal	ra,ffffffffc02057f0 <syscall_buffer_ok>
    if (code_store != NULL &&
ffffffffc0205912:	c909                	beqz	a0,ffffffffc0205924 <sys_wait+0x32>
    return do_wait(pid, code_store);
ffffffffc0205914:	85a2                	mv	a1,s0
}
ffffffffc0205916:	6442                	ld	s0,16(sp)
ffffffffc0205918:	60e2                	ld	ra,24(sp)
    return do_wait(pid, code_store);
ffffffffc020591a:	8526                	mv	a0,s1
}
ffffffffc020591c:	64a2                	ld	s1,8(sp)
ffffffffc020591e:	6105                	addi	sp,sp,32
    return do_wait(pid, code_store);
ffffffffc0205920:	a8dff06f          	j	ffffffffc02053ac <do_wait>
}
ffffffffc0205924:	60e2                	ld	ra,24(sp)
ffffffffc0205926:	6442                	ld	s0,16(sp)
ffffffffc0205928:	64a2                	ld	s1,8(sp)
ffffffffc020592a:	5575                	li	a0,-3
ffffffffc020592c:	6105                	addi	sp,sp,32
ffffffffc020592e:	8082                	ret

ffffffffc0205930 <sys_fork>:
    struct trapframe *tf = current->tf;
ffffffffc0205930:	000db797          	auipc	a5,0xdb
ffffffffc0205934:	9207b783          	ld	a5,-1760(a5) # ffffffffc02e0250 <current>
ffffffffc0205938:	73d0                	ld	a2,160(a5)
    return do_fork(0, tf->gpr.sp, tf);
ffffffffc020593a:	4501                	li	a0,0
ffffffffc020593c:	6a0c                	ld	a1,16(a2)
ffffffffc020593e:	e76fe06f          	j	ffffffffc0203fb4 <do_fork>

ffffffffc0205942 <sys_exit>:
    return do_exit((int)arg[0]);
ffffffffc0205942:	4108                	lw	a0,0(a0)
ffffffffc0205944:	b4ffe06f          	j	ffffffffc0204492 <do_exit>

ffffffffc0205948 <syscall>:

#define NUM_SYSCALLS        ((sizeof(syscalls)) / (sizeof(syscalls[0])))

//lab5 function1 2513447
void syscall(void)
{
ffffffffc0205948:	7139                	addi	sp,sp,-64
    struct trapframe *tf = current->tf;
ffffffffc020594a:	000db797          	auipc	a5,0xdb
ffffffffc020594e:	9067b783          	ld	a5,-1786(a5) # ffffffffc02e0250 <current>
{
ffffffffc0205952:	f822                	sd	s0,48(sp)
    struct trapframe *tf = current->tf;
ffffffffc0205954:	73c0                	ld	s0,160(a5)
{
ffffffffc0205956:	fc06                	sd	ra,56(sp)
    // Keep all 64 bits until after the bounds check: 2^32+SYS_* is invalid.
    uint64_t num = tf->gpr.a0;
    uint64_t arg[5] = {tf->gpr.a1, tf->gpr.a2, tf->gpr.a3,
                       tf->gpr.a4, tf->gpr.a5};
    int ret = -E_INVAL;
    if (num < NUM_SYSCALLS && syscalls[num] != NULL)
ffffffffc0205958:	0ff00713          	li	a4,255
    uint64_t arg[5] = {tf->gpr.a1, tf->gpr.a2, tf->gpr.a3,
ffffffffc020595c:	05843883          	ld	a7,88(s0)
ffffffffc0205960:	06043803          	ld	a6,96(s0)
ffffffffc0205964:	742c                	ld	a1,104(s0)
ffffffffc0205966:	7830                	ld	a2,112(s0)
ffffffffc0205968:	7c34                	ld	a3,120(s0)
    uint64_t num = tf->gpr.a0;
ffffffffc020596a:	683c                	ld	a5,80(s0)
    uint64_t arg[5] = {tf->gpr.a1, tf->gpr.a2, tf->gpr.a3,
ffffffffc020596c:	e446                	sd	a7,8(sp)
ffffffffc020596e:	e842                	sd	a6,16(sp)
ffffffffc0205970:	ec2e                	sd	a1,24(sp)
ffffffffc0205972:	f032                	sd	a2,32(sp)
ffffffffc0205974:	f436                	sd	a3,40(sp)
    if (num < NUM_SYSCALLS && syscalls[num] != NULL)
ffffffffc0205976:	5575                	li	a0,-3
ffffffffc0205978:	00f76c63          	bltu	a4,a5,ffffffffc0205990 <syscall+0x48>
ffffffffc020597c:	078e                	slli	a5,a5,0x3
ffffffffc020597e:	00002717          	auipc	a4,0x2
ffffffffc0205982:	25a70713          	addi	a4,a4,602 # ffffffffc0207bd8 <syscalls>
ffffffffc0205986:	97ba                	add	a5,a5,a4
ffffffffc0205988:	639c                	ld	a5,0(a5)
ffffffffc020598a:	c399                	beqz	a5,ffffffffc0205990 <syscall+0x48>
    {
        ret = syscalls[num](arg);
ffffffffc020598c:	0028                	addi	a0,sp,8
ffffffffc020598e:	9782                	jalr	a5
    }
    // do_execve can replace the contents of this frame. Do not restore a copy.
    tf->gpr.a0 = (intptr_t)ret;
}
ffffffffc0205990:	70e2                	ld	ra,56(sp)
    tf->gpr.a0 = (intptr_t)ret;
ffffffffc0205992:	e828                	sd	a0,80(s0)
}
ffffffffc0205994:	7442                	ld	s0,48(sp)
ffffffffc0205996:	6121                	addi	sp,sp,64
ffffffffc0205998:	8082                	ret

ffffffffc020599a <hash32>:
 *
 * High bits are more random, so we use them.
 * */
uint32_t
hash32(uint32_t val, unsigned int bits) {
    uint32_t hash = val * GOLDEN_RATIO_PRIME_32;
ffffffffc020599a:	9e3707b7          	lui	a5,0x9e370
ffffffffc020599e:	2785                	addiw	a5,a5,1
ffffffffc02059a0:	02a7853b          	mulw	a0,a5,a0
    return (hash >> (32 - bits));
ffffffffc02059a4:	02000793          	li	a5,32
ffffffffc02059a8:	9f8d                	subw	a5,a5,a1
}
ffffffffc02059aa:	00f5553b          	srlw	a0,a0,a5
ffffffffc02059ae:	8082                	ret

ffffffffc02059b0 <printnum>:
 * */
static void
printnum(void (*putch)(int, void*), void *putdat,
        unsigned long long num, unsigned base, int width, int padc) {
    unsigned long long result = num;
    unsigned mod = do_div(result, base);
ffffffffc02059b0:	02069813          	slli	a6,a3,0x20
        unsigned long long num, unsigned base, int width, int padc) {
ffffffffc02059b4:	7179                	addi	sp,sp,-48
    unsigned mod = do_div(result, base);
ffffffffc02059b6:	02085813          	srli	a6,a6,0x20
        unsigned long long num, unsigned base, int width, int padc) {
ffffffffc02059ba:	e052                	sd	s4,0(sp)
    unsigned mod = do_div(result, base);
ffffffffc02059bc:	03067a33          	remu	s4,a2,a6
        unsigned long long num, unsigned base, int width, int padc) {
ffffffffc02059c0:	f022                	sd	s0,32(sp)
ffffffffc02059c2:	ec26                	sd	s1,24(sp)
ffffffffc02059c4:	e84a                	sd	s2,16(sp)
ffffffffc02059c6:	f406                	sd	ra,40(sp)
ffffffffc02059c8:	e44e                	sd	s3,8(sp)
ffffffffc02059ca:	84aa                	mv	s1,a0
ffffffffc02059cc:	892e                	mv	s2,a1
    // first recursively print all preceding (more significant) digits
    if (num >= base) {
        printnum(putch, putdat, result, base, width - 1, padc);
    } else {
        // print any needed pad characters before first digit
        while (-- width > 0)
ffffffffc02059ce:	fff7041b          	addiw	s0,a4,-1
    unsigned mod = do_div(result, base);
ffffffffc02059d2:	2a01                	sext.w	s4,s4
    if (num >= base) {
ffffffffc02059d4:	03067e63          	bgeu	a2,a6,ffffffffc0205a10 <printnum+0x60>
ffffffffc02059d8:	89be                	mv	s3,a5
        while (-- width > 0)
ffffffffc02059da:	00805763          	blez	s0,ffffffffc02059e8 <printnum+0x38>
ffffffffc02059de:	347d                	addiw	s0,s0,-1
            putch(padc, putdat);
ffffffffc02059e0:	85ca                	mv	a1,s2
ffffffffc02059e2:	854e                	mv	a0,s3
ffffffffc02059e4:	9482                	jalr	s1
        while (-- width > 0)
ffffffffc02059e6:	fc65                	bnez	s0,ffffffffc02059de <printnum+0x2e>
    }
    // then print this (the least significant) digit
    putch("0123456789abcdef"[mod], putdat);
ffffffffc02059e8:	1a02                	slli	s4,s4,0x20
ffffffffc02059ea:	00003797          	auipc	a5,0x3
ffffffffc02059ee:	9ee78793          	addi	a5,a5,-1554 # ffffffffc02083d8 <syscalls+0x800>
ffffffffc02059f2:	020a5a13          	srli	s4,s4,0x20
ffffffffc02059f6:	9a3e                	add	s4,s4,a5
    // Crashes if num >= base. No idea what going on here
    // Here is a quick fix
    // update: Stack grows downward and destory the SBI
    // sbi_console_putchar("0123456789abcdef"[mod]);
    // (*(int *)putdat)++;
}
ffffffffc02059f8:	7402                	ld	s0,32(sp)
    putch("0123456789abcdef"[mod], putdat);
ffffffffc02059fa:	000a4503          	lbu	a0,0(s4) # 1000 <_binary_obj___user_faultread_out_size-0x9130>
}
ffffffffc02059fe:	70a2                	ld	ra,40(sp)
ffffffffc0205a00:	69a2                	ld	s3,8(sp)
ffffffffc0205a02:	6a02                	ld	s4,0(sp)
    putch("0123456789abcdef"[mod], putdat);
ffffffffc0205a04:	85ca                	mv	a1,s2
ffffffffc0205a06:	87a6                	mv	a5,s1
}
ffffffffc0205a08:	6942                	ld	s2,16(sp)
ffffffffc0205a0a:	64e2                	ld	s1,24(sp)
ffffffffc0205a0c:	6145                	addi	sp,sp,48
    putch("0123456789abcdef"[mod], putdat);
ffffffffc0205a0e:	8782                	jr	a5
        printnum(putch, putdat, result, base, width - 1, padc);
ffffffffc0205a10:	03065633          	divu	a2,a2,a6
ffffffffc0205a14:	8722                	mv	a4,s0
ffffffffc0205a16:	f9bff0ef          	jal	ra,ffffffffc02059b0 <printnum>
ffffffffc0205a1a:	b7f9                	j	ffffffffc02059e8 <printnum+0x38>

ffffffffc0205a1c <vprintfmt>:
 *
 * Call this function if you are already dealing with a va_list.
 * Or you probably want printfmt() instead.
 * */
void
vprintfmt(void (*putch)(int, void*), void *putdat, const char *fmt, va_list ap) {
ffffffffc0205a1c:	7119                	addi	sp,sp,-128
ffffffffc0205a1e:	f4a6                	sd	s1,104(sp)
ffffffffc0205a20:	f0ca                	sd	s2,96(sp)
ffffffffc0205a22:	ecce                	sd	s3,88(sp)
ffffffffc0205a24:	e8d2                	sd	s4,80(sp)
ffffffffc0205a26:	e4d6                	sd	s5,72(sp)
ffffffffc0205a28:	e0da                	sd	s6,64(sp)
ffffffffc0205a2a:	fc5e                	sd	s7,56(sp)
ffffffffc0205a2c:	f06a                	sd	s10,32(sp)
ffffffffc0205a2e:	fc86                	sd	ra,120(sp)
ffffffffc0205a30:	f8a2                	sd	s0,112(sp)
ffffffffc0205a32:	f862                	sd	s8,48(sp)
ffffffffc0205a34:	f466                	sd	s9,40(sp)
ffffffffc0205a36:	ec6e                	sd	s11,24(sp)
ffffffffc0205a38:	892a                	mv	s2,a0
ffffffffc0205a3a:	84ae                	mv	s1,a1
ffffffffc0205a3c:	8d32                	mv	s10,a2
ffffffffc0205a3e:	8a36                	mv	s4,a3
    register int ch, err;
    unsigned long long num;
    int base, width, precision, lflag, altflag;

    while (1) {
        while ((ch = *(unsigned char *)fmt ++) != '%') {
ffffffffc0205a40:	02500993          	li	s3,37
            putch(ch, putdat);
        }

        // Process a %-escape sequence
        char padc = ' ';
        width = precision = -1;
ffffffffc0205a44:	5b7d                	li	s6,-1
ffffffffc0205a46:	00003a97          	auipc	s5,0x3
ffffffffc0205a4a:	9bea8a93          	addi	s5,s5,-1602 # ffffffffc0208404 <syscalls+0x82c>
        case 'e':
            err = va_arg(ap, int);
            if (err < 0) {
                err = -err;
            }
            if (err > MAXERROR || (p = error_string[err]) == NULL) {
ffffffffc0205a4e:	00003b97          	auipc	s7,0x3
ffffffffc0205a52:	bd2b8b93          	addi	s7,s7,-1070 # ffffffffc0208620 <error_string>
        while ((ch = *(unsigned char *)fmt ++) != '%') {
ffffffffc0205a56:	000d4503          	lbu	a0,0(s10)
ffffffffc0205a5a:	001d0413          	addi	s0,s10,1
ffffffffc0205a5e:	01350a63          	beq	a0,s3,ffffffffc0205a72 <vprintfmt+0x56>
            if (ch == '\0') {
ffffffffc0205a62:	c121                	beqz	a0,ffffffffc0205aa2 <vprintfmt+0x86>
            putch(ch, putdat);
ffffffffc0205a64:	85a6                	mv	a1,s1
        while ((ch = *(unsigned char *)fmt ++) != '%') {
ffffffffc0205a66:	0405                	addi	s0,s0,1
            putch(ch, putdat);
ffffffffc0205a68:	9902                	jalr	s2
        while ((ch = *(unsigned char *)fmt ++) != '%') {
ffffffffc0205a6a:	fff44503          	lbu	a0,-1(s0)
ffffffffc0205a6e:	ff351ae3          	bne	a0,s3,ffffffffc0205a62 <vprintfmt+0x46>
        switch (ch = *(unsigned char *)fmt ++) {
ffffffffc0205a72:	00044603          	lbu	a2,0(s0)
        char padc = ' ';
ffffffffc0205a76:	02000793          	li	a5,32
        lflag = altflag = 0;
ffffffffc0205a7a:	4c81                	li	s9,0
ffffffffc0205a7c:	4881                	li	a7,0
        width = precision = -1;
ffffffffc0205a7e:	5c7d                	li	s8,-1
ffffffffc0205a80:	5dfd                	li	s11,-1
ffffffffc0205a82:	05500513          	li	a0,85
                if (ch < '0' || ch > '9') {
ffffffffc0205a86:	4825                	li	a6,9
        switch (ch = *(unsigned char *)fmt ++) {
ffffffffc0205a88:	fdd6059b          	addiw	a1,a2,-35
ffffffffc0205a8c:	0ff5f593          	zext.b	a1,a1
ffffffffc0205a90:	00140d13          	addi	s10,s0,1
ffffffffc0205a94:	04b56263          	bltu	a0,a1,ffffffffc0205ad8 <vprintfmt+0xbc>
ffffffffc0205a98:	058a                	slli	a1,a1,0x2
ffffffffc0205a9a:	95d6                	add	a1,a1,s5
ffffffffc0205a9c:	4194                	lw	a3,0(a1)
ffffffffc0205a9e:	96d6                	add	a3,a3,s5
ffffffffc0205aa0:	8682                	jr	a3
            for (fmt --; fmt[-1] != '%'; fmt --)
                /* do nothing */;
            break;
        }
    }
}
ffffffffc0205aa2:	70e6                	ld	ra,120(sp)
ffffffffc0205aa4:	7446                	ld	s0,112(sp)
ffffffffc0205aa6:	74a6                	ld	s1,104(sp)
ffffffffc0205aa8:	7906                	ld	s2,96(sp)
ffffffffc0205aaa:	69e6                	ld	s3,88(sp)
ffffffffc0205aac:	6a46                	ld	s4,80(sp)
ffffffffc0205aae:	6aa6                	ld	s5,72(sp)
ffffffffc0205ab0:	6b06                	ld	s6,64(sp)
ffffffffc0205ab2:	7be2                	ld	s7,56(sp)
ffffffffc0205ab4:	7c42                	ld	s8,48(sp)
ffffffffc0205ab6:	7ca2                	ld	s9,40(sp)
ffffffffc0205ab8:	7d02                	ld	s10,32(sp)
ffffffffc0205aba:	6de2                	ld	s11,24(sp)
ffffffffc0205abc:	6109                	addi	sp,sp,128
ffffffffc0205abe:	8082                	ret
            padc = '0';
ffffffffc0205ac0:	87b2                	mv	a5,a2
            goto reswitch;
ffffffffc0205ac2:	00144603          	lbu	a2,1(s0)
        switch (ch = *(unsigned char *)fmt ++) {
ffffffffc0205ac6:	846a                	mv	s0,s10
ffffffffc0205ac8:	00140d13          	addi	s10,s0,1
ffffffffc0205acc:	fdd6059b          	addiw	a1,a2,-35
ffffffffc0205ad0:	0ff5f593          	zext.b	a1,a1
ffffffffc0205ad4:	fcb572e3          	bgeu	a0,a1,ffffffffc0205a98 <vprintfmt+0x7c>
            putch('%', putdat);
ffffffffc0205ad8:	85a6                	mv	a1,s1
ffffffffc0205ada:	02500513          	li	a0,37
ffffffffc0205ade:	9902                	jalr	s2
            for (fmt --; fmt[-1] != '%'; fmt --)
ffffffffc0205ae0:	fff44783          	lbu	a5,-1(s0)
ffffffffc0205ae4:	8d22                	mv	s10,s0
ffffffffc0205ae6:	f73788e3          	beq	a5,s3,ffffffffc0205a56 <vprintfmt+0x3a>
ffffffffc0205aea:	ffed4783          	lbu	a5,-2(s10)
ffffffffc0205aee:	1d7d                	addi	s10,s10,-1
ffffffffc0205af0:	ff379de3          	bne	a5,s3,ffffffffc0205aea <vprintfmt+0xce>
ffffffffc0205af4:	b78d                	j	ffffffffc0205a56 <vprintfmt+0x3a>
                precision = precision * 10 + ch - '0';
ffffffffc0205af6:	fd060c1b          	addiw	s8,a2,-48
                ch = *fmt;
ffffffffc0205afa:	00144603          	lbu	a2,1(s0)
        switch (ch = *(unsigned char *)fmt ++) {
ffffffffc0205afe:	846a                	mv	s0,s10
                if (ch < '0' || ch > '9') {
ffffffffc0205b00:	fd06069b          	addiw	a3,a2,-48
                ch = *fmt;
ffffffffc0205b04:	0006059b          	sext.w	a1,a2
                if (ch < '0' || ch > '9') {
ffffffffc0205b08:	02d86463          	bltu	a6,a3,ffffffffc0205b30 <vprintfmt+0x114>
                ch = *fmt;
ffffffffc0205b0c:	00144603          	lbu	a2,1(s0)
                precision = precision * 10 + ch - '0';
ffffffffc0205b10:	002c169b          	slliw	a3,s8,0x2
ffffffffc0205b14:	0186873b          	addw	a4,a3,s8
ffffffffc0205b18:	0017171b          	slliw	a4,a4,0x1
ffffffffc0205b1c:	9f2d                	addw	a4,a4,a1
                if (ch < '0' || ch > '9') {
ffffffffc0205b1e:	fd06069b          	addiw	a3,a2,-48
            for (precision = 0; ; ++ fmt) {
ffffffffc0205b22:	0405                	addi	s0,s0,1
                precision = precision * 10 + ch - '0';
ffffffffc0205b24:	fd070c1b          	addiw	s8,a4,-48
                ch = *fmt;
ffffffffc0205b28:	0006059b          	sext.w	a1,a2
                if (ch < '0' || ch > '9') {
ffffffffc0205b2c:	fed870e3          	bgeu	a6,a3,ffffffffc0205b0c <vprintfmt+0xf0>
            if (width < 0)
ffffffffc0205b30:	f40ddce3          	bgez	s11,ffffffffc0205a88 <vprintfmt+0x6c>
                width = precision, precision = -1;
ffffffffc0205b34:	8de2                	mv	s11,s8
ffffffffc0205b36:	5c7d                	li	s8,-1
ffffffffc0205b38:	bf81                	j	ffffffffc0205a88 <vprintfmt+0x6c>
            if (width < 0)
ffffffffc0205b3a:	fffdc693          	not	a3,s11
ffffffffc0205b3e:	96fd                	srai	a3,a3,0x3f
ffffffffc0205b40:	00ddfdb3          	and	s11,s11,a3
        switch (ch = *(unsigned char *)fmt ++) {
ffffffffc0205b44:	00144603          	lbu	a2,1(s0)
ffffffffc0205b48:	2d81                	sext.w	s11,s11
ffffffffc0205b4a:	846a                	mv	s0,s10
            goto reswitch;
ffffffffc0205b4c:	bf35                	j	ffffffffc0205a88 <vprintfmt+0x6c>
            precision = va_arg(ap, int);
ffffffffc0205b4e:	000a2c03          	lw	s8,0(s4)
        switch (ch = *(unsigned char *)fmt ++) {
ffffffffc0205b52:	00144603          	lbu	a2,1(s0)
            precision = va_arg(ap, int);
ffffffffc0205b56:	0a21                	addi	s4,s4,8
        switch (ch = *(unsigned char *)fmt ++) {
ffffffffc0205b58:	846a                	mv	s0,s10
            goto process_precision;
ffffffffc0205b5a:	bfd9                	j	ffffffffc0205b30 <vprintfmt+0x114>
    if (lflag >= 2) {
ffffffffc0205b5c:	4705                	li	a4,1
            precision = va_arg(ap, int);
ffffffffc0205b5e:	008a0593          	addi	a1,s4,8
    if (lflag >= 2) {
ffffffffc0205b62:	01174463          	blt	a4,a7,ffffffffc0205b6a <vprintfmt+0x14e>
    else if (lflag) {
ffffffffc0205b66:	1a088e63          	beqz	a7,ffffffffc0205d22 <vprintfmt+0x306>
        return va_arg(*ap, unsigned long);
ffffffffc0205b6a:	000a3603          	ld	a2,0(s4)
ffffffffc0205b6e:	46c1                	li	a3,16
ffffffffc0205b70:	8a2e                	mv	s4,a1
            printnum(putch, putdat, num, base, width, padc);
ffffffffc0205b72:	2781                	sext.w	a5,a5
ffffffffc0205b74:	876e                	mv	a4,s11
ffffffffc0205b76:	85a6                	mv	a1,s1
ffffffffc0205b78:	854a                	mv	a0,s2
ffffffffc0205b7a:	e37ff0ef          	jal	ra,ffffffffc02059b0 <printnum>
            break;
ffffffffc0205b7e:	bde1                	j	ffffffffc0205a56 <vprintfmt+0x3a>
            putch(va_arg(ap, int), putdat);
ffffffffc0205b80:	000a2503          	lw	a0,0(s4)
ffffffffc0205b84:	85a6                	mv	a1,s1
ffffffffc0205b86:	0a21                	addi	s4,s4,8
ffffffffc0205b88:	9902                	jalr	s2
            break;
ffffffffc0205b8a:	b5f1                	j	ffffffffc0205a56 <vprintfmt+0x3a>
    if (lflag >= 2) {
ffffffffc0205b8c:	4705                	li	a4,1
            precision = va_arg(ap, int);
ffffffffc0205b8e:	008a0593          	addi	a1,s4,8
    if (lflag >= 2) {
ffffffffc0205b92:	01174463          	blt	a4,a7,ffffffffc0205b9a <vprintfmt+0x17e>
    else if (lflag) {
ffffffffc0205b96:	18088163          	beqz	a7,ffffffffc0205d18 <vprintfmt+0x2fc>
        return va_arg(*ap, unsigned long);
ffffffffc0205b9a:	000a3603          	ld	a2,0(s4)
ffffffffc0205b9e:	46a9                	li	a3,10
ffffffffc0205ba0:	8a2e                	mv	s4,a1
ffffffffc0205ba2:	bfc1                	j	ffffffffc0205b72 <vprintfmt+0x156>
        switch (ch = *(unsigned char *)fmt ++) {
ffffffffc0205ba4:	00144603          	lbu	a2,1(s0)
            altflag = 1;
ffffffffc0205ba8:	4c85                	li	s9,1
        switch (ch = *(unsigned char *)fmt ++) {
ffffffffc0205baa:	846a                	mv	s0,s10
            goto reswitch;
ffffffffc0205bac:	bdf1                	j	ffffffffc0205a88 <vprintfmt+0x6c>
            putch(ch, putdat);
ffffffffc0205bae:	85a6                	mv	a1,s1
ffffffffc0205bb0:	02500513          	li	a0,37
ffffffffc0205bb4:	9902                	jalr	s2
            break;
ffffffffc0205bb6:	b545                	j	ffffffffc0205a56 <vprintfmt+0x3a>
        switch (ch = *(unsigned char *)fmt ++) {
ffffffffc0205bb8:	00144603          	lbu	a2,1(s0)
            lflag ++;
ffffffffc0205bbc:	2885                	addiw	a7,a7,1
        switch (ch = *(unsigned char *)fmt ++) {
ffffffffc0205bbe:	846a                	mv	s0,s10
            goto reswitch;
ffffffffc0205bc0:	b5e1                	j	ffffffffc0205a88 <vprintfmt+0x6c>
    if (lflag >= 2) {
ffffffffc0205bc2:	4705                	li	a4,1
            precision = va_arg(ap, int);
ffffffffc0205bc4:	008a0593          	addi	a1,s4,8
    if (lflag >= 2) {
ffffffffc0205bc8:	01174463          	blt	a4,a7,ffffffffc0205bd0 <vprintfmt+0x1b4>
    else if (lflag) {
ffffffffc0205bcc:	14088163          	beqz	a7,ffffffffc0205d0e <vprintfmt+0x2f2>
        return va_arg(*ap, unsigned long);
ffffffffc0205bd0:	000a3603          	ld	a2,0(s4)
ffffffffc0205bd4:	46a1                	li	a3,8
ffffffffc0205bd6:	8a2e                	mv	s4,a1
ffffffffc0205bd8:	bf69                	j	ffffffffc0205b72 <vprintfmt+0x156>
            putch('0', putdat);
ffffffffc0205bda:	03000513          	li	a0,48
ffffffffc0205bde:	85a6                	mv	a1,s1
ffffffffc0205be0:	e03e                	sd	a5,0(sp)
ffffffffc0205be2:	9902                	jalr	s2
            putch('x', putdat);
ffffffffc0205be4:	85a6                	mv	a1,s1
ffffffffc0205be6:	07800513          	li	a0,120
ffffffffc0205bea:	9902                	jalr	s2
            num = (unsigned long long)(uintptr_t)va_arg(ap, void *);
ffffffffc0205bec:	0a21                	addi	s4,s4,8
            goto number;
ffffffffc0205bee:	6782                	ld	a5,0(sp)
ffffffffc0205bf0:	46c1                	li	a3,16
            num = (unsigned long long)(uintptr_t)va_arg(ap, void *);
ffffffffc0205bf2:	ff8a3603          	ld	a2,-8(s4)
            goto number;
ffffffffc0205bf6:	bfb5                	j	ffffffffc0205b72 <vprintfmt+0x156>
            if ((p = va_arg(ap, char *)) == NULL) {
ffffffffc0205bf8:	000a3403          	ld	s0,0(s4)
ffffffffc0205bfc:	008a0713          	addi	a4,s4,8
ffffffffc0205c00:	e03a                	sd	a4,0(sp)
ffffffffc0205c02:	14040263          	beqz	s0,ffffffffc0205d46 <vprintfmt+0x32a>
            if (width > 0 && padc != '-') {
ffffffffc0205c06:	0fb05763          	blez	s11,ffffffffc0205cf4 <vprintfmt+0x2d8>
ffffffffc0205c0a:	02d00693          	li	a3,45
ffffffffc0205c0e:	0cd79163          	bne	a5,a3,ffffffffc0205cd0 <vprintfmt+0x2b4>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
ffffffffc0205c12:	00044783          	lbu	a5,0(s0)
ffffffffc0205c16:	0007851b          	sext.w	a0,a5
ffffffffc0205c1a:	cf85                	beqz	a5,ffffffffc0205c52 <vprintfmt+0x236>
ffffffffc0205c1c:	00140a13          	addi	s4,s0,1
                if (altflag && (ch < ' ' || ch > '~')) {
ffffffffc0205c20:	05e00413          	li	s0,94
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
ffffffffc0205c24:	000c4563          	bltz	s8,ffffffffc0205c2e <vprintfmt+0x212>
ffffffffc0205c28:	3c7d                	addiw	s8,s8,-1
ffffffffc0205c2a:	036c0263          	beq	s8,s6,ffffffffc0205c4e <vprintfmt+0x232>
                    putch('?', putdat);
ffffffffc0205c2e:	85a6                	mv	a1,s1
                if (altflag && (ch < ' ' || ch > '~')) {
ffffffffc0205c30:	0e0c8e63          	beqz	s9,ffffffffc0205d2c <vprintfmt+0x310>
ffffffffc0205c34:	3781                	addiw	a5,a5,-32
ffffffffc0205c36:	0ef47b63          	bgeu	s0,a5,ffffffffc0205d2c <vprintfmt+0x310>
                    putch('?', putdat);
ffffffffc0205c3a:	03f00513          	li	a0,63
ffffffffc0205c3e:	9902                	jalr	s2
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
ffffffffc0205c40:	000a4783          	lbu	a5,0(s4)
ffffffffc0205c44:	3dfd                	addiw	s11,s11,-1
ffffffffc0205c46:	0a05                	addi	s4,s4,1
ffffffffc0205c48:	0007851b          	sext.w	a0,a5
ffffffffc0205c4c:	ffe1                	bnez	a5,ffffffffc0205c24 <vprintfmt+0x208>
            for (; width > 0; width --) {
ffffffffc0205c4e:	01b05963          	blez	s11,ffffffffc0205c60 <vprintfmt+0x244>
ffffffffc0205c52:	3dfd                	addiw	s11,s11,-1
                putch(' ', putdat);
ffffffffc0205c54:	85a6                	mv	a1,s1
ffffffffc0205c56:	02000513          	li	a0,32
ffffffffc0205c5a:	9902                	jalr	s2
            for (; width > 0; width --) {
ffffffffc0205c5c:	fe0d9be3          	bnez	s11,ffffffffc0205c52 <vprintfmt+0x236>
            if ((p = va_arg(ap, char *)) == NULL) {
ffffffffc0205c60:	6a02                	ld	s4,0(sp)
ffffffffc0205c62:	bbd5                	j	ffffffffc0205a56 <vprintfmt+0x3a>
    if (lflag >= 2) {
ffffffffc0205c64:	4705                	li	a4,1
            precision = va_arg(ap, int);
ffffffffc0205c66:	008a0c93          	addi	s9,s4,8
    if (lflag >= 2) {
ffffffffc0205c6a:	01174463          	blt	a4,a7,ffffffffc0205c72 <vprintfmt+0x256>
    else if (lflag) {
ffffffffc0205c6e:	08088d63          	beqz	a7,ffffffffc0205d08 <vprintfmt+0x2ec>
        return va_arg(*ap, long);
ffffffffc0205c72:	000a3403          	ld	s0,0(s4)
            if ((long long)num < 0) {
ffffffffc0205c76:	0a044d63          	bltz	s0,ffffffffc0205d30 <vprintfmt+0x314>
            num = getint(&ap, lflag);
ffffffffc0205c7a:	8622                	mv	a2,s0
ffffffffc0205c7c:	8a66                	mv	s4,s9
ffffffffc0205c7e:	46a9                	li	a3,10
ffffffffc0205c80:	bdcd                	j	ffffffffc0205b72 <vprintfmt+0x156>
            err = va_arg(ap, int);
ffffffffc0205c82:	000a2783          	lw	a5,0(s4)
            if (err > MAXERROR || (p = error_string[err]) == NULL) {
ffffffffc0205c86:	4761                	li	a4,24
            err = va_arg(ap, int);
ffffffffc0205c88:	0a21                	addi	s4,s4,8
            if (err < 0) {
ffffffffc0205c8a:	41f7d69b          	sraiw	a3,a5,0x1f
ffffffffc0205c8e:	8fb5                	xor	a5,a5,a3
ffffffffc0205c90:	40d786bb          	subw	a3,a5,a3
            if (err > MAXERROR || (p = error_string[err]) == NULL) {
ffffffffc0205c94:	02d74163          	blt	a4,a3,ffffffffc0205cb6 <vprintfmt+0x29a>
ffffffffc0205c98:	00369793          	slli	a5,a3,0x3
ffffffffc0205c9c:	97de                	add	a5,a5,s7
ffffffffc0205c9e:	639c                	ld	a5,0(a5)
ffffffffc0205ca0:	cb99                	beqz	a5,ffffffffc0205cb6 <vprintfmt+0x29a>
                printfmt(putch, putdat, "%s", p);
ffffffffc0205ca2:	86be                	mv	a3,a5
ffffffffc0205ca4:	00000617          	auipc	a2,0x0
ffffffffc0205ca8:	1f460613          	addi	a2,a2,500 # ffffffffc0205e98 <etext+0x2e>
ffffffffc0205cac:	85a6                	mv	a1,s1
ffffffffc0205cae:	854a                	mv	a0,s2
ffffffffc0205cb0:	0ce000ef          	jal	ra,ffffffffc0205d7e <printfmt>
ffffffffc0205cb4:	b34d                	j	ffffffffc0205a56 <vprintfmt+0x3a>
                printfmt(putch, putdat, "error %d", err);
ffffffffc0205cb6:	00002617          	auipc	a2,0x2
ffffffffc0205cba:	74260613          	addi	a2,a2,1858 # ffffffffc02083f8 <syscalls+0x820>
ffffffffc0205cbe:	85a6                	mv	a1,s1
ffffffffc0205cc0:	854a                	mv	a0,s2
ffffffffc0205cc2:	0bc000ef          	jal	ra,ffffffffc0205d7e <printfmt>
ffffffffc0205cc6:	bb41                	j	ffffffffc0205a56 <vprintfmt+0x3a>
                p = "(null)";
ffffffffc0205cc8:	00002417          	auipc	s0,0x2
ffffffffc0205ccc:	72840413          	addi	s0,s0,1832 # ffffffffc02083f0 <syscalls+0x818>
                for (width -= strnlen(p, precision); width > 0; width --) {
ffffffffc0205cd0:	85e2                	mv	a1,s8
ffffffffc0205cd2:	8522                	mv	a0,s0
ffffffffc0205cd4:	e43e                	sd	a5,8(sp)
ffffffffc0205cd6:	0e2000ef          	jal	ra,ffffffffc0205db8 <strnlen>
ffffffffc0205cda:	40ad8dbb          	subw	s11,s11,a0
ffffffffc0205cde:	01b05b63          	blez	s11,ffffffffc0205cf4 <vprintfmt+0x2d8>
                    putch(padc, putdat);
ffffffffc0205ce2:	67a2                	ld	a5,8(sp)
ffffffffc0205ce4:	00078a1b          	sext.w	s4,a5
                for (width -= strnlen(p, precision); width > 0; width --) {
ffffffffc0205ce8:	3dfd                	addiw	s11,s11,-1
                    putch(padc, putdat);
ffffffffc0205cea:	85a6                	mv	a1,s1
ffffffffc0205cec:	8552                	mv	a0,s4
ffffffffc0205cee:	9902                	jalr	s2
                for (width -= strnlen(p, precision); width > 0; width --) {
ffffffffc0205cf0:	fe0d9ce3          	bnez	s11,ffffffffc0205ce8 <vprintfmt+0x2cc>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
ffffffffc0205cf4:	00044783          	lbu	a5,0(s0)
ffffffffc0205cf8:	00140a13          	addi	s4,s0,1
ffffffffc0205cfc:	0007851b          	sext.w	a0,a5
ffffffffc0205d00:	d3a5                	beqz	a5,ffffffffc0205c60 <vprintfmt+0x244>
                if (altflag && (ch < ' ' || ch > '~')) {
ffffffffc0205d02:	05e00413          	li	s0,94
ffffffffc0205d06:	bf39                	j	ffffffffc0205c24 <vprintfmt+0x208>
        return va_arg(*ap, int);
ffffffffc0205d08:	000a2403          	lw	s0,0(s4)
ffffffffc0205d0c:	b7ad                	j	ffffffffc0205c76 <vprintfmt+0x25a>
        return va_arg(*ap, unsigned int);
ffffffffc0205d0e:	000a6603          	lwu	a2,0(s4)
ffffffffc0205d12:	46a1                	li	a3,8
ffffffffc0205d14:	8a2e                	mv	s4,a1
ffffffffc0205d16:	bdb1                	j	ffffffffc0205b72 <vprintfmt+0x156>
ffffffffc0205d18:	000a6603          	lwu	a2,0(s4)
ffffffffc0205d1c:	46a9                	li	a3,10
ffffffffc0205d1e:	8a2e                	mv	s4,a1
ffffffffc0205d20:	bd89                	j	ffffffffc0205b72 <vprintfmt+0x156>
ffffffffc0205d22:	000a6603          	lwu	a2,0(s4)
ffffffffc0205d26:	46c1                	li	a3,16
ffffffffc0205d28:	8a2e                	mv	s4,a1
ffffffffc0205d2a:	b5a1                	j	ffffffffc0205b72 <vprintfmt+0x156>
                    putch(ch, putdat);
ffffffffc0205d2c:	9902                	jalr	s2
ffffffffc0205d2e:	bf09                	j	ffffffffc0205c40 <vprintfmt+0x224>
                putch('-', putdat);
ffffffffc0205d30:	85a6                	mv	a1,s1
ffffffffc0205d32:	02d00513          	li	a0,45
ffffffffc0205d36:	e03e                	sd	a5,0(sp)
ffffffffc0205d38:	9902                	jalr	s2
                num = -(long long)num;
ffffffffc0205d3a:	6782                	ld	a5,0(sp)
ffffffffc0205d3c:	8a66                	mv	s4,s9
ffffffffc0205d3e:	40800633          	neg	a2,s0
ffffffffc0205d42:	46a9                	li	a3,10
ffffffffc0205d44:	b53d                	j	ffffffffc0205b72 <vprintfmt+0x156>
            if (width > 0 && padc != '-') {
ffffffffc0205d46:	03b05163          	blez	s11,ffffffffc0205d68 <vprintfmt+0x34c>
ffffffffc0205d4a:	02d00693          	li	a3,45
ffffffffc0205d4e:	f6d79de3          	bne	a5,a3,ffffffffc0205cc8 <vprintfmt+0x2ac>
                p = "(null)";
ffffffffc0205d52:	00002417          	auipc	s0,0x2
ffffffffc0205d56:	69e40413          	addi	s0,s0,1694 # ffffffffc02083f0 <syscalls+0x818>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
ffffffffc0205d5a:	02800793          	li	a5,40
ffffffffc0205d5e:	02800513          	li	a0,40
ffffffffc0205d62:	00140a13          	addi	s4,s0,1
ffffffffc0205d66:	bd6d                	j	ffffffffc0205c20 <vprintfmt+0x204>
ffffffffc0205d68:	00002a17          	auipc	s4,0x2
ffffffffc0205d6c:	689a0a13          	addi	s4,s4,1673 # ffffffffc02083f1 <syscalls+0x819>
ffffffffc0205d70:	02800513          	li	a0,40
ffffffffc0205d74:	02800793          	li	a5,40
                if (altflag && (ch < ' ' || ch > '~')) {
ffffffffc0205d78:	05e00413          	li	s0,94
ffffffffc0205d7c:	b565                	j	ffffffffc0205c24 <vprintfmt+0x208>

ffffffffc0205d7e <printfmt>:
printfmt(void (*putch)(int, void*), void *putdat, const char *fmt, ...) {
ffffffffc0205d7e:	715d                	addi	sp,sp,-80
    va_start(ap, fmt);
ffffffffc0205d80:	02810313          	addi	t1,sp,40
printfmt(void (*putch)(int, void*), void *putdat, const char *fmt, ...) {
ffffffffc0205d84:	f436                	sd	a3,40(sp)
    vprintfmt(putch, putdat, fmt, ap);
ffffffffc0205d86:	869a                	mv	a3,t1
printfmt(void (*putch)(int, void*), void *putdat, const char *fmt, ...) {
ffffffffc0205d88:	ec06                	sd	ra,24(sp)
ffffffffc0205d8a:	f83a                	sd	a4,48(sp)
ffffffffc0205d8c:	fc3e                	sd	a5,56(sp)
ffffffffc0205d8e:	e0c2                	sd	a6,64(sp)
ffffffffc0205d90:	e4c6                	sd	a7,72(sp)
    va_start(ap, fmt);
ffffffffc0205d92:	e41a                	sd	t1,8(sp)
    vprintfmt(putch, putdat, fmt, ap);
ffffffffc0205d94:	c89ff0ef          	jal	ra,ffffffffc0205a1c <vprintfmt>
}
ffffffffc0205d98:	60e2                	ld	ra,24(sp)
ffffffffc0205d9a:	6161                	addi	sp,sp,80
ffffffffc0205d9c:	8082                	ret

ffffffffc0205d9e <strlen>:
 * The strlen() function returns the length of string @s.
 * */
size_t
strlen(const char *s) {
    size_t cnt = 0;
    while (*s ++ != '\0') {
ffffffffc0205d9e:	00054783          	lbu	a5,0(a0)
strlen(const char *s) {
ffffffffc0205da2:	872a                	mv	a4,a0
    size_t cnt = 0;
ffffffffc0205da4:	4501                	li	a0,0
    while (*s ++ != '\0') {
ffffffffc0205da6:	cb81                	beqz	a5,ffffffffc0205db6 <strlen+0x18>
        cnt ++;
ffffffffc0205da8:	0505                	addi	a0,a0,1
    while (*s ++ != '\0') {
ffffffffc0205daa:	00a707b3          	add	a5,a4,a0
ffffffffc0205dae:	0007c783          	lbu	a5,0(a5)
ffffffffc0205db2:	fbfd                	bnez	a5,ffffffffc0205da8 <strlen+0xa>
ffffffffc0205db4:	8082                	ret
    }
    return cnt;
}
ffffffffc0205db6:	8082                	ret

ffffffffc0205db8 <strnlen>:
 * @len if there is no '\0' character among the first @len characters
 * pointed by @s.
 * */
size_t
strnlen(const char *s, size_t len) {
    size_t cnt = 0;
ffffffffc0205db8:	4781                	li	a5,0
    while (cnt < len && *s ++ != '\0') {
ffffffffc0205dba:	e589                	bnez	a1,ffffffffc0205dc4 <strnlen+0xc>
ffffffffc0205dbc:	a811                	j	ffffffffc0205dd0 <strnlen+0x18>
        cnt ++;
ffffffffc0205dbe:	0785                	addi	a5,a5,1
    while (cnt < len && *s ++ != '\0') {
ffffffffc0205dc0:	00f58863          	beq	a1,a5,ffffffffc0205dd0 <strnlen+0x18>
ffffffffc0205dc4:	00f50733          	add	a4,a0,a5
ffffffffc0205dc8:	00074703          	lbu	a4,0(a4)
ffffffffc0205dcc:	fb6d                	bnez	a4,ffffffffc0205dbe <strnlen+0x6>
ffffffffc0205dce:	85be                	mv	a1,a5
    }
    return cnt;
}
ffffffffc0205dd0:	852e                	mv	a0,a1
ffffffffc0205dd2:	8082                	ret

ffffffffc0205dd4 <strcpy>:
char *
strcpy(char *dst, const char *src) {
#ifdef __HAVE_ARCH_STRCPY
    return __strcpy(dst, src);
#else
    char *p = dst;
ffffffffc0205dd4:	87aa                	mv	a5,a0
    while ((*p ++ = *src ++) != '\0')
ffffffffc0205dd6:	0005c703          	lbu	a4,0(a1) # fffffffffffff000 <end+0x3fd1ed80>
ffffffffc0205dda:	0785                	addi	a5,a5,1
ffffffffc0205ddc:	0585                	addi	a1,a1,1
ffffffffc0205dde:	fee78fa3          	sb	a4,-1(a5)
ffffffffc0205de2:	fb75                	bnez	a4,ffffffffc0205dd6 <strcpy+0x2>
        /* nothing */;
    return dst;
#endif /* __HAVE_ARCH_STRCPY */
}
ffffffffc0205de4:	8082                	ret

ffffffffc0205de6 <strcmp>:
int
strcmp(const char *s1, const char *s2) {
#ifdef __HAVE_ARCH_STRCMP
    return __strcmp(s1, s2);
#else
    while (*s1 != '\0' && *s1 == *s2) {
ffffffffc0205de6:	00054783          	lbu	a5,0(a0)
        s1 ++, s2 ++;
    }
    return (int)((unsigned char)*s1 - (unsigned char)*s2);
ffffffffc0205dea:	0005c703          	lbu	a4,0(a1)
    while (*s1 != '\0' && *s1 == *s2) {
ffffffffc0205dee:	cb89                	beqz	a5,ffffffffc0205e00 <strcmp+0x1a>
        s1 ++, s2 ++;
ffffffffc0205df0:	0505                	addi	a0,a0,1
ffffffffc0205df2:	0585                	addi	a1,a1,1
    while (*s1 != '\0' && *s1 == *s2) {
ffffffffc0205df4:	fee789e3          	beq	a5,a4,ffffffffc0205de6 <strcmp>
    return (int)((unsigned char)*s1 - (unsigned char)*s2);
ffffffffc0205df8:	0007851b          	sext.w	a0,a5
#endif /* __HAVE_ARCH_STRCMP */
}
ffffffffc0205dfc:	9d19                	subw	a0,a0,a4
ffffffffc0205dfe:	8082                	ret
ffffffffc0205e00:	4501                	li	a0,0
ffffffffc0205e02:	bfed                	j	ffffffffc0205dfc <strcmp+0x16>

ffffffffc0205e04 <strncmp>:
 * the characters differ, until a terminating null-character is reached, or
 * until @n characters match in both strings, whichever happens first.
 * */
int
strncmp(const char *s1, const char *s2, size_t n) {
    while (n > 0 && *s1 != '\0' && *s1 == *s2) {
ffffffffc0205e04:	c20d                	beqz	a2,ffffffffc0205e26 <strncmp+0x22>
ffffffffc0205e06:	962e                	add	a2,a2,a1
ffffffffc0205e08:	a031                	j	ffffffffc0205e14 <strncmp+0x10>
        n --, s1 ++, s2 ++;
ffffffffc0205e0a:	0505                	addi	a0,a0,1
    while (n > 0 && *s1 != '\0' && *s1 == *s2) {
ffffffffc0205e0c:	00e79a63          	bne	a5,a4,ffffffffc0205e20 <strncmp+0x1c>
ffffffffc0205e10:	00b60b63          	beq	a2,a1,ffffffffc0205e26 <strncmp+0x22>
ffffffffc0205e14:	00054783          	lbu	a5,0(a0)
        n --, s1 ++, s2 ++;
ffffffffc0205e18:	0585                	addi	a1,a1,1
    while (n > 0 && *s1 != '\0' && *s1 == *s2) {
ffffffffc0205e1a:	fff5c703          	lbu	a4,-1(a1)
ffffffffc0205e1e:	f7f5                	bnez	a5,ffffffffc0205e0a <strncmp+0x6>
    }
    return (n == 0) ? 0 : (int)((unsigned char)*s1 - (unsigned char)*s2);
ffffffffc0205e20:	40e7853b          	subw	a0,a5,a4
}
ffffffffc0205e24:	8082                	ret
    return (n == 0) ? 0 : (int)((unsigned char)*s1 - (unsigned char)*s2);
ffffffffc0205e26:	4501                	li	a0,0
ffffffffc0205e28:	8082                	ret

ffffffffc0205e2a <strchr>:
 * The strchr() function returns a pointer to the first occurrence of
 * character in @s. If the value is not found, the function returns 'NULL'.
 * */
char *
strchr(const char *s, char c) {
    while (*s != '\0') {
ffffffffc0205e2a:	00054783          	lbu	a5,0(a0)
ffffffffc0205e2e:	c799                	beqz	a5,ffffffffc0205e3c <strchr+0x12>
        if (*s == c) {
ffffffffc0205e30:	00f58763          	beq	a1,a5,ffffffffc0205e3e <strchr+0x14>
    while (*s != '\0') {
ffffffffc0205e34:	00154783          	lbu	a5,1(a0)
            return (char *)s;
        }
        s ++;
ffffffffc0205e38:	0505                	addi	a0,a0,1
    while (*s != '\0') {
ffffffffc0205e3a:	fbfd                	bnez	a5,ffffffffc0205e30 <strchr+0x6>
    }
    return NULL;
ffffffffc0205e3c:	4501                	li	a0,0
}
ffffffffc0205e3e:	8082                	ret

ffffffffc0205e40 <memset>:
memset(void *s, char c, size_t n) {
#ifdef __HAVE_ARCH_MEMSET
    return __memset(s, c, n);
#else
    char *p = s;
    while (n -- > 0) {
ffffffffc0205e40:	ca01                	beqz	a2,ffffffffc0205e50 <memset+0x10>
ffffffffc0205e42:	962a                	add	a2,a2,a0
    char *p = s;
ffffffffc0205e44:	87aa                	mv	a5,a0
        *p ++ = c;
ffffffffc0205e46:	0785                	addi	a5,a5,1
ffffffffc0205e48:	feb78fa3          	sb	a1,-1(a5)
    while (n -- > 0) {
ffffffffc0205e4c:	fec79de3          	bne	a5,a2,ffffffffc0205e46 <memset+0x6>
    }
    return s;
#endif /* __HAVE_ARCH_MEMSET */
}
ffffffffc0205e50:	8082                	ret

ffffffffc0205e52 <memcpy>:
#ifdef __HAVE_ARCH_MEMCPY
    return __memcpy(dst, src, n);
#else
    const char *s = src;
    char *d = dst;
    while (n -- > 0) {
ffffffffc0205e52:	ca19                	beqz	a2,ffffffffc0205e68 <memcpy+0x16>
ffffffffc0205e54:	962e                	add	a2,a2,a1
    char *d = dst;
ffffffffc0205e56:	87aa                	mv	a5,a0
        *d ++ = *s ++;
ffffffffc0205e58:	0005c703          	lbu	a4,0(a1)
ffffffffc0205e5c:	0585                	addi	a1,a1,1
ffffffffc0205e5e:	0785                	addi	a5,a5,1
ffffffffc0205e60:	fee78fa3          	sb	a4,-1(a5)
    while (n -- > 0) {
ffffffffc0205e64:	fec59ae3          	bne	a1,a2,ffffffffc0205e58 <memcpy+0x6>
    }
    return dst;
#endif /* __HAVE_ARCH_MEMCPY */
}
ffffffffc0205e68:	8082                	ret
