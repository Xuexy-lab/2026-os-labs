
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
ffffffffc020004a:	000ae517          	auipc	a0,0xae
ffffffffc020004e:	1b650513          	addi	a0,a0,438 # ffffffffc02ae200 <buf>
ffffffffc0200052:	000b2617          	auipc	a2,0xb2
ffffffffc0200056:	66260613          	addi	a2,a2,1634 # ffffffffc02b26b4 <end>
{
ffffffffc020005a:	1141                	addi	sp,sp,-16
    memset(edata, 0, end - edata);
ffffffffc020005c:	8e09                	sub	a2,a2,a0
ffffffffc020005e:	4581                	li	a1,0
{
ffffffffc0200060:	e406                	sd	ra,8(sp)
    memset(edata, 0, end - edata);
ffffffffc0200062:	060060ef          	jal	ra,ffffffffc02060c2 <memset>
    dtb_init();
ffffffffc0200066:	572000ef          	jal	ra,ffffffffc02005d8 <dtb_init>
    cons_init(); // init the console
ffffffffc020006a:	4e2000ef          	jal	ra,ffffffffc020054c <cons_init>

    const char *message = "(THU.CST) os is loading ...";
    cprintf("%s\n\n", message);
ffffffffc020006e:	00006597          	auipc	a1,0x6
ffffffffc0200072:	08258593          	addi	a1,a1,130 # ffffffffc02060f0 <etext+0x4>
ffffffffc0200076:	00006517          	auipc	a0,0x6
ffffffffc020007a:	09a50513          	addi	a0,a0,154 # ffffffffc0206110 <etext+0x24>
ffffffffc020007e:	116000ef          	jal	ra,ffffffffc0200194 <cprintf>

    print_kerninfo();
ffffffffc0200082:	15a000ef          	jal	ra,ffffffffc02001dc <print_kerninfo>

    // grade_backtrace();

    pmm_init(); // init physical memory management
ffffffffc0200086:	367020ef          	jal	ra,ffffffffc0202bec <pmm_init>

    pic_init(); // init interrupt controller
ffffffffc020008a:	10b000ef          	jal	ra,ffffffffc0200994 <pic_init>
    idt_init(); // init interrupt descriptor table
ffffffffc020008e:	109000ef          	jal	ra,ffffffffc0200996 <idt_init>

    vmm_init();  // init virtual memory management
ffffffffc0200092:	52f030ef          	jal	ra,ffffffffc0203dc0 <vmm_init>
    proc_init(); // init process table
ffffffffc0200096:	751040ef          	jal	ra,ffffffffc0204fe6 <proc_init>

    clock_init();  // init clock interrupt
ffffffffc020009a:	460000ef          	jal	ra,ffffffffc02004fa <clock_init>
    intr_enable(); // enable irq interrupt
ffffffffc020009e:	0eb000ef          	jal	ra,ffffffffc0200988 <intr_enable>

    cpu_idle(); // run idle process
ffffffffc02000a2:	0be050ef          	jal	ra,ffffffffc0205160 <cpu_idle>

ffffffffc02000a6 <readline>:
 * The readline() function returns the text of the line read. If some errors
 * are happened, NULL is returned. The return value is a global variable,
 * thus it should be copied before it is used.
 * */
char *
readline(const char *prompt) {
ffffffffc02000a6:	715d                	addi	sp,sp,-80
ffffffffc02000a8:	e486                	sd	ra,72(sp)
ffffffffc02000aa:	e0a6                	sd	s1,64(sp)
ffffffffc02000ac:	fc4a                	sd	s2,56(sp)
ffffffffc02000ae:	f84e                	sd	s3,48(sp)
ffffffffc02000b0:	f452                	sd	s4,40(sp)
ffffffffc02000b2:	f056                	sd	s5,32(sp)
ffffffffc02000b4:	ec5a                	sd	s6,24(sp)
ffffffffc02000b6:	e85e                	sd	s7,16(sp)
    if (prompt != NULL) {
ffffffffc02000b8:	c901                	beqz	a0,ffffffffc02000c8 <readline+0x22>
ffffffffc02000ba:	85aa                	mv	a1,a0
        cprintf("%s", prompt);
ffffffffc02000bc:	00006517          	auipc	a0,0x6
ffffffffc02000c0:	05c50513          	addi	a0,a0,92 # ffffffffc0206118 <etext+0x2c>
ffffffffc02000c4:	0d0000ef          	jal	ra,ffffffffc0200194 <cprintf>
readline(const char *prompt) {
ffffffffc02000c8:	4481                	li	s1,0
    while (1) {
        c = getchar();
        if (c < 0) {
            return NULL;
        }
        else if (c >= ' ' && i < BUFSIZE - 1) {
ffffffffc02000ca:	497d                	li	s2,31
            cputchar(c);
            buf[i ++] = c;
        }
        else if (c == '\b' && i > 0) {
ffffffffc02000cc:	49a1                	li	s3,8
            cputchar(c);
            i --;
        }
        else if (c == '\n' || c == '\r') {
ffffffffc02000ce:	4aa9                	li	s5,10
ffffffffc02000d0:	4b35                	li	s6,13
            buf[i ++] = c;
ffffffffc02000d2:	000aeb97          	auipc	s7,0xae
ffffffffc02000d6:	12eb8b93          	addi	s7,s7,302 # ffffffffc02ae200 <buf>
        else if (c >= ' ' && i < BUFSIZE - 1) {
ffffffffc02000da:	3fe00a13          	li	s4,1022
        c = getchar();
ffffffffc02000de:	0ee000ef          	jal	ra,ffffffffc02001cc <getchar>
        if (c < 0) {
ffffffffc02000e2:	00054a63          	bltz	a0,ffffffffc02000f6 <readline+0x50>
        else if (c >= ' ' && i < BUFSIZE - 1) {
ffffffffc02000e6:	00a95a63          	bge	s2,a0,ffffffffc02000fa <readline+0x54>
ffffffffc02000ea:	029a5263          	bge	s4,s1,ffffffffc020010e <readline+0x68>
        c = getchar();
ffffffffc02000ee:	0de000ef          	jal	ra,ffffffffc02001cc <getchar>
        if (c < 0) {
ffffffffc02000f2:	fe055ae3          	bgez	a0,ffffffffc02000e6 <readline+0x40>
            return NULL;
ffffffffc02000f6:	4501                	li	a0,0
ffffffffc02000f8:	a091                	j	ffffffffc020013c <readline+0x96>
        else if (c == '\b' && i > 0) {
ffffffffc02000fa:	03351463          	bne	a0,s3,ffffffffc0200122 <readline+0x7c>
ffffffffc02000fe:	e8a9                	bnez	s1,ffffffffc0200150 <readline+0xaa>
        c = getchar();
ffffffffc0200100:	0cc000ef          	jal	ra,ffffffffc02001cc <getchar>
        if (c < 0) {
ffffffffc0200104:	fe0549e3          	bltz	a0,ffffffffc02000f6 <readline+0x50>
        else if (c >= ' ' && i < BUFSIZE - 1) {
ffffffffc0200108:	fea959e3          	bge	s2,a0,ffffffffc02000fa <readline+0x54>
ffffffffc020010c:	4481                	li	s1,0
            cputchar(c);
ffffffffc020010e:	e42a                	sd	a0,8(sp)
ffffffffc0200110:	0ba000ef          	jal	ra,ffffffffc02001ca <cputchar>
            buf[i ++] = c;
ffffffffc0200114:	6522                	ld	a0,8(sp)
ffffffffc0200116:	009b87b3          	add	a5,s7,s1
ffffffffc020011a:	2485                	addiw	s1,s1,1
ffffffffc020011c:	00a78023          	sb	a0,0(a5)
ffffffffc0200120:	bf7d                	j	ffffffffc02000de <readline+0x38>
        else if (c == '\n' || c == '\r') {
ffffffffc0200122:	01550463          	beq	a0,s5,ffffffffc020012a <readline+0x84>
ffffffffc0200126:	fb651ce3          	bne	a0,s6,ffffffffc02000de <readline+0x38>
            cputchar(c);
ffffffffc020012a:	0a0000ef          	jal	ra,ffffffffc02001ca <cputchar>
            buf[i] = '\0';
ffffffffc020012e:	000ae517          	auipc	a0,0xae
ffffffffc0200132:	0d250513          	addi	a0,a0,210 # ffffffffc02ae200 <buf>
ffffffffc0200136:	94aa                	add	s1,s1,a0
ffffffffc0200138:	00048023          	sb	zero,0(s1)
            return buf;
        }
    }
}
ffffffffc020013c:	60a6                	ld	ra,72(sp)
ffffffffc020013e:	6486                	ld	s1,64(sp)
ffffffffc0200140:	7962                	ld	s2,56(sp)
ffffffffc0200142:	79c2                	ld	s3,48(sp)
ffffffffc0200144:	7a22                	ld	s4,40(sp)
ffffffffc0200146:	7a82                	ld	s5,32(sp)
ffffffffc0200148:	6b62                	ld	s6,24(sp)
ffffffffc020014a:	6bc2                	ld	s7,16(sp)
ffffffffc020014c:	6161                	addi	sp,sp,80
ffffffffc020014e:	8082                	ret
            cputchar(c);
ffffffffc0200150:	4521                	li	a0,8
ffffffffc0200152:	078000ef          	jal	ra,ffffffffc02001ca <cputchar>
            i --;
ffffffffc0200156:	34fd                	addiw	s1,s1,-1
ffffffffc0200158:	b759                	j	ffffffffc02000de <readline+0x38>

ffffffffc020015a <cputch>:
 * cputch - writes a single character @c to stdout, and it will
 * increace the value of counter pointed by @cnt.
 * */
static void
cputch(int c, int *cnt)
{
ffffffffc020015a:	1141                	addi	sp,sp,-16
ffffffffc020015c:	e022                	sd	s0,0(sp)
ffffffffc020015e:	e406                	sd	ra,8(sp)
ffffffffc0200160:	842e                	mv	s0,a1
    cons_putc(c);
ffffffffc0200162:	3ec000ef          	jal	ra,ffffffffc020054e <cons_putc>
    (*cnt)++;
ffffffffc0200166:	401c                	lw	a5,0(s0)
}
ffffffffc0200168:	60a2                	ld	ra,8(sp)
    (*cnt)++;
ffffffffc020016a:	2785                	addiw	a5,a5,1
ffffffffc020016c:	c01c                	sw	a5,0(s0)
}
ffffffffc020016e:	6402                	ld	s0,0(sp)
ffffffffc0200170:	0141                	addi	sp,sp,16
ffffffffc0200172:	8082                	ret

ffffffffc0200174 <vcprintf>:
 *
 * Call this function if you are already dealing with a va_list.
 * Or you probably want cprintf() instead.
 * */
int vcprintf(const char *fmt, va_list ap)
{
ffffffffc0200174:	1101                	addi	sp,sp,-32
ffffffffc0200176:	862a                	mv	a2,a0
ffffffffc0200178:	86ae                	mv	a3,a1
    int cnt = 0;
    vprintfmt((void *)cputch, &cnt, fmt, ap);
ffffffffc020017a:	00000517          	auipc	a0,0x0
ffffffffc020017e:	fe050513          	addi	a0,a0,-32 # ffffffffc020015a <cputch>
ffffffffc0200182:	006c                	addi	a1,sp,12
{
ffffffffc0200184:	ec06                	sd	ra,24(sp)
    int cnt = 0;
ffffffffc0200186:	c602                	sw	zero,12(sp)
    vprintfmt((void *)cputch, &cnt, fmt, ap);
ffffffffc0200188:	317050ef          	jal	ra,ffffffffc0205c9e <vprintfmt>
    return cnt;
}
ffffffffc020018c:	60e2                	ld	ra,24(sp)
ffffffffc020018e:	4532                	lw	a0,12(sp)
ffffffffc0200190:	6105                	addi	sp,sp,32
ffffffffc0200192:	8082                	ret

ffffffffc0200194 <cprintf>:
 *
 * The return value is the number of characters which would be
 * written to stdout.
 * */
int cprintf(const char *fmt, ...)
{
ffffffffc0200194:	711d                	addi	sp,sp,-96
    va_list ap;
    int cnt;
    va_start(ap, fmt);
ffffffffc0200196:	02810313          	addi	t1,sp,40 # ffffffffc020b028 <boot_page_table_sv39+0x28>
{
ffffffffc020019a:	8e2a                	mv	t3,a0
ffffffffc020019c:	f42e                	sd	a1,40(sp)
ffffffffc020019e:	f832                	sd	a2,48(sp)
ffffffffc02001a0:	fc36                	sd	a3,56(sp)
    vprintfmt((void *)cputch, &cnt, fmt, ap);
ffffffffc02001a2:	00000517          	auipc	a0,0x0
ffffffffc02001a6:	fb850513          	addi	a0,a0,-72 # ffffffffc020015a <cputch>
ffffffffc02001aa:	004c                	addi	a1,sp,4
ffffffffc02001ac:	869a                	mv	a3,t1
ffffffffc02001ae:	8672                	mv	a2,t3
{
ffffffffc02001b0:	ec06                	sd	ra,24(sp)
ffffffffc02001b2:	e0ba                	sd	a4,64(sp)
ffffffffc02001b4:	e4be                	sd	a5,72(sp)
ffffffffc02001b6:	e8c2                	sd	a6,80(sp)
ffffffffc02001b8:	ecc6                	sd	a7,88(sp)
    va_start(ap, fmt);
ffffffffc02001ba:	e41a                	sd	t1,8(sp)
    int cnt = 0;
ffffffffc02001bc:	c202                	sw	zero,4(sp)
    vprintfmt((void *)cputch, &cnt, fmt, ap);
ffffffffc02001be:	2e1050ef          	jal	ra,ffffffffc0205c9e <vprintfmt>
    cnt = vcprintf(fmt, ap);
    va_end(ap);
    return cnt;
}
ffffffffc02001c2:	60e2                	ld	ra,24(sp)
ffffffffc02001c4:	4512                	lw	a0,4(sp)
ffffffffc02001c6:	6125                	addi	sp,sp,96
ffffffffc02001c8:	8082                	ret

ffffffffc02001ca <cputchar>:

/* cputchar - writes a single character to stdout */
void cputchar(int c)
{
    cons_putc(c);
ffffffffc02001ca:	a651                	j	ffffffffc020054e <cons_putc>

ffffffffc02001cc <getchar>:
    return cnt;
}

/* getchar - reads a single non-zero character from stdin */
int getchar(void)
{
ffffffffc02001cc:	1141                	addi	sp,sp,-16
ffffffffc02001ce:	e406                	sd	ra,8(sp)
    int c;
    while ((c = cons_getc()) == 0)
ffffffffc02001d0:	3b2000ef          	jal	ra,ffffffffc0200582 <cons_getc>
ffffffffc02001d4:	dd75                	beqz	a0,ffffffffc02001d0 <getchar+0x4>
        /* do nothing */;
    return c;
}
ffffffffc02001d6:	60a2                	ld	ra,8(sp)
ffffffffc02001d8:	0141                	addi	sp,sp,16
ffffffffc02001da:	8082                	ret

ffffffffc02001dc <print_kerninfo>:
 * print_kerninfo - print the information about kernel, including the location
 * of kernel entry, the start addresses of data and text segements, the start
 * address of free memory and how many memory that kernel has used.
 * */
void print_kerninfo(void)
{
ffffffffc02001dc:	1141                	addi	sp,sp,-16
    extern char etext[], edata[], end[], kern_init[];
    cprintf("Special kernel symbols:\n");
ffffffffc02001de:	00006517          	auipc	a0,0x6
ffffffffc02001e2:	f4250513          	addi	a0,a0,-190 # ffffffffc0206120 <etext+0x34>
{
ffffffffc02001e6:	e406                	sd	ra,8(sp)
    cprintf("Special kernel symbols:\n");
ffffffffc02001e8:	fadff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  entry  0x%08x (virtual)\n", kern_init);
ffffffffc02001ec:	00000597          	auipc	a1,0x0
ffffffffc02001f0:	e5e58593          	addi	a1,a1,-418 # ffffffffc020004a <kern_init>
ffffffffc02001f4:	00006517          	auipc	a0,0x6
ffffffffc02001f8:	f4c50513          	addi	a0,a0,-180 # ffffffffc0206140 <etext+0x54>
ffffffffc02001fc:	f99ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  etext  0x%08x (virtual)\n", etext);
ffffffffc0200200:	00006597          	auipc	a1,0x6
ffffffffc0200204:	eec58593          	addi	a1,a1,-276 # ffffffffc02060ec <etext>
ffffffffc0200208:	00006517          	auipc	a0,0x6
ffffffffc020020c:	f5850513          	addi	a0,a0,-168 # ffffffffc0206160 <etext+0x74>
ffffffffc0200210:	f85ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  edata  0x%08x (virtual)\n", edata);
ffffffffc0200214:	000ae597          	auipc	a1,0xae
ffffffffc0200218:	fec58593          	addi	a1,a1,-20 # ffffffffc02ae200 <buf>
ffffffffc020021c:	00006517          	auipc	a0,0x6
ffffffffc0200220:	f6450513          	addi	a0,a0,-156 # ffffffffc0206180 <etext+0x94>
ffffffffc0200224:	f71ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  end    0x%08x (virtual)\n", end);
ffffffffc0200228:	000b2597          	auipc	a1,0xb2
ffffffffc020022c:	48c58593          	addi	a1,a1,1164 # ffffffffc02b26b4 <end>
ffffffffc0200230:	00006517          	auipc	a0,0x6
ffffffffc0200234:	f7050513          	addi	a0,a0,-144 # ffffffffc02061a0 <etext+0xb4>
ffffffffc0200238:	f5dff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("Kernel executable memory footprint: %dKB\n",
            (end - kern_init + 1023) / 1024);
ffffffffc020023c:	000b3597          	auipc	a1,0xb3
ffffffffc0200240:	87758593          	addi	a1,a1,-1929 # ffffffffc02b2ab3 <end+0x3ff>
ffffffffc0200244:	00000797          	auipc	a5,0x0
ffffffffc0200248:	e0678793          	addi	a5,a5,-506 # ffffffffc020004a <kern_init>
ffffffffc020024c:	40f587b3          	sub	a5,a1,a5
    cprintf("Kernel executable memory footprint: %dKB\n",
ffffffffc0200250:	43f7d593          	srai	a1,a5,0x3f
}
ffffffffc0200254:	60a2                	ld	ra,8(sp)
    cprintf("Kernel executable memory footprint: %dKB\n",
ffffffffc0200256:	3ff5f593          	andi	a1,a1,1023
ffffffffc020025a:	95be                	add	a1,a1,a5
ffffffffc020025c:	85a9                	srai	a1,a1,0xa
ffffffffc020025e:	00006517          	auipc	a0,0x6
ffffffffc0200262:	f6250513          	addi	a0,a0,-158 # ffffffffc02061c0 <etext+0xd4>
}
ffffffffc0200266:	0141                	addi	sp,sp,16
    cprintf("Kernel executable memory footprint: %dKB\n",
ffffffffc0200268:	b735                	j	ffffffffc0200194 <cprintf>

ffffffffc020026a <print_stackframe>:
 * jumping
 * to the kernel entry, the value of ebp has been set to zero, that's the
 * boundary.
 * */
void print_stackframe(void)
{
ffffffffc020026a:	1141                	addi	sp,sp,-16
    panic("Not Implemented!");
ffffffffc020026c:	00006617          	auipc	a2,0x6
ffffffffc0200270:	f8460613          	addi	a2,a2,-124 # ffffffffc02061f0 <etext+0x104>
ffffffffc0200274:	04f00593          	li	a1,79
ffffffffc0200278:	00006517          	auipc	a0,0x6
ffffffffc020027c:	f9050513          	addi	a0,a0,-112 # ffffffffc0206208 <etext+0x11c>
{
ffffffffc0200280:	e406                	sd	ra,8(sp)
    panic("Not Implemented!");
ffffffffc0200282:	1cc000ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc0200286 <mon_help>:
    }
}

/* mon_help - print the information about mon_* functions */
int mon_help(int argc, char **argv, struct trapframe *tf)
{
ffffffffc0200286:	1141                	addi	sp,sp,-16
    int i;
    for (i = 0; i < NCOMMANDS; i++)
    {
        cprintf("%s - %s\n", commands[i].name, commands[i].desc);
ffffffffc0200288:	00006617          	auipc	a2,0x6
ffffffffc020028c:	f9860613          	addi	a2,a2,-104 # ffffffffc0206220 <etext+0x134>
ffffffffc0200290:	00006597          	auipc	a1,0x6
ffffffffc0200294:	fb058593          	addi	a1,a1,-80 # ffffffffc0206240 <etext+0x154>
ffffffffc0200298:	00006517          	auipc	a0,0x6
ffffffffc020029c:	fb050513          	addi	a0,a0,-80 # ffffffffc0206248 <etext+0x15c>
{
ffffffffc02002a0:	e406                	sd	ra,8(sp)
        cprintf("%s - %s\n", commands[i].name, commands[i].desc);
ffffffffc02002a2:	ef3ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
ffffffffc02002a6:	00006617          	auipc	a2,0x6
ffffffffc02002aa:	fb260613          	addi	a2,a2,-78 # ffffffffc0206258 <etext+0x16c>
ffffffffc02002ae:	00006597          	auipc	a1,0x6
ffffffffc02002b2:	fd258593          	addi	a1,a1,-46 # ffffffffc0206280 <etext+0x194>
ffffffffc02002b6:	00006517          	auipc	a0,0x6
ffffffffc02002ba:	f9250513          	addi	a0,a0,-110 # ffffffffc0206248 <etext+0x15c>
ffffffffc02002be:	ed7ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
ffffffffc02002c2:	00006617          	auipc	a2,0x6
ffffffffc02002c6:	fce60613          	addi	a2,a2,-50 # ffffffffc0206290 <etext+0x1a4>
ffffffffc02002ca:	00006597          	auipc	a1,0x6
ffffffffc02002ce:	fe658593          	addi	a1,a1,-26 # ffffffffc02062b0 <etext+0x1c4>
ffffffffc02002d2:	00006517          	auipc	a0,0x6
ffffffffc02002d6:	f7650513          	addi	a0,a0,-138 # ffffffffc0206248 <etext+0x15c>
ffffffffc02002da:	ebbff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    }
    return 0;
}
ffffffffc02002de:	60a2                	ld	ra,8(sp)
ffffffffc02002e0:	4501                	li	a0,0
ffffffffc02002e2:	0141                	addi	sp,sp,16
ffffffffc02002e4:	8082                	ret

ffffffffc02002e6 <mon_kerninfo>:
/* *
 * mon_kerninfo - call print_kerninfo in kern/debug/kdebug.c to
 * print the memory occupancy in kernel.
 * */
int mon_kerninfo(int argc, char **argv, struct trapframe *tf)
{
ffffffffc02002e6:	1141                	addi	sp,sp,-16
ffffffffc02002e8:	e406                	sd	ra,8(sp)
    print_kerninfo();
ffffffffc02002ea:	ef3ff0ef          	jal	ra,ffffffffc02001dc <print_kerninfo>
    return 0;
}
ffffffffc02002ee:	60a2                	ld	ra,8(sp)
ffffffffc02002f0:	4501                	li	a0,0
ffffffffc02002f2:	0141                	addi	sp,sp,16
ffffffffc02002f4:	8082                	ret

ffffffffc02002f6 <mon_backtrace>:
/* *
 * mon_backtrace - call print_stackframe in kern/debug/kdebug.c to
 * print a backtrace of the stack.
 * */
int mon_backtrace(int argc, char **argv, struct trapframe *tf)
{
ffffffffc02002f6:	1141                	addi	sp,sp,-16
ffffffffc02002f8:	e406                	sd	ra,8(sp)
    print_stackframe();
ffffffffc02002fa:	f71ff0ef          	jal	ra,ffffffffc020026a <print_stackframe>
    return 0;
}
ffffffffc02002fe:	60a2                	ld	ra,8(sp)
ffffffffc0200300:	4501                	li	a0,0
ffffffffc0200302:	0141                	addi	sp,sp,16
ffffffffc0200304:	8082                	ret

ffffffffc0200306 <kmonitor>:
{
ffffffffc0200306:	7115                	addi	sp,sp,-224
ffffffffc0200308:	ed5e                	sd	s7,152(sp)
ffffffffc020030a:	8baa                	mv	s7,a0
    cprintf("Welcome to the kernel debug monitor!!\n");
ffffffffc020030c:	00006517          	auipc	a0,0x6
ffffffffc0200310:	fb450513          	addi	a0,a0,-76 # ffffffffc02062c0 <etext+0x1d4>
{
ffffffffc0200314:	ed86                	sd	ra,216(sp)
ffffffffc0200316:	e9a2                	sd	s0,208(sp)
ffffffffc0200318:	e5a6                	sd	s1,200(sp)
ffffffffc020031a:	e1ca                	sd	s2,192(sp)
ffffffffc020031c:	fd4e                	sd	s3,184(sp)
ffffffffc020031e:	f952                	sd	s4,176(sp)
ffffffffc0200320:	f556                	sd	s5,168(sp)
ffffffffc0200322:	f15a                	sd	s6,160(sp)
ffffffffc0200324:	e962                	sd	s8,144(sp)
ffffffffc0200326:	e566                	sd	s9,136(sp)
ffffffffc0200328:	e16a                	sd	s10,128(sp)
    cprintf("Welcome to the kernel debug monitor!!\n");
ffffffffc020032a:	e6bff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("Type 'help' for a list of commands.\n");
ffffffffc020032e:	00006517          	auipc	a0,0x6
ffffffffc0200332:	fba50513          	addi	a0,a0,-70 # ffffffffc02062e8 <etext+0x1fc>
ffffffffc0200336:	e5fff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    if (tf != NULL)
ffffffffc020033a:	000b8563          	beqz	s7,ffffffffc0200344 <kmonitor+0x3e>
        print_trapframe(tf);
ffffffffc020033e:	855e                	mv	a0,s7
ffffffffc0200340:	049000ef          	jal	ra,ffffffffc0200b88 <print_trapframe>
ffffffffc0200344:	00006c17          	auipc	s8,0x6
ffffffffc0200348:	014c0c13          	addi	s8,s8,20 # ffffffffc0206358 <commands>
        if ((buf = readline("K> ")) != NULL)
ffffffffc020034c:	00006917          	auipc	s2,0x6
ffffffffc0200350:	fc490913          	addi	s2,s2,-60 # ffffffffc0206310 <etext+0x224>
        while (*buf != '\0' && strchr(WHITESPACE, *buf) != NULL)
ffffffffc0200354:	00006497          	auipc	s1,0x6
ffffffffc0200358:	fc448493          	addi	s1,s1,-60 # ffffffffc0206318 <etext+0x22c>
        if (argc == MAXARGS - 1)
ffffffffc020035c:	49bd                	li	s3,15
            cprintf("Too many arguments (max %d).\n", MAXARGS);
ffffffffc020035e:	00006b17          	auipc	s6,0x6
ffffffffc0200362:	fc2b0b13          	addi	s6,s6,-62 # ffffffffc0206320 <etext+0x234>
        argv[argc++] = buf;
ffffffffc0200366:	00006a17          	auipc	s4,0x6
ffffffffc020036a:	edaa0a13          	addi	s4,s4,-294 # ffffffffc0206240 <etext+0x154>
    for (i = 0; i < NCOMMANDS; i++)
ffffffffc020036e:	4a8d                	li	s5,3
        if ((buf = readline("K> ")) != NULL)
ffffffffc0200370:	854a                	mv	a0,s2
ffffffffc0200372:	d35ff0ef          	jal	ra,ffffffffc02000a6 <readline>
ffffffffc0200376:	842a                	mv	s0,a0
ffffffffc0200378:	dd65                	beqz	a0,ffffffffc0200370 <kmonitor+0x6a>
        while (*buf != '\0' && strchr(WHITESPACE, *buf) != NULL)
ffffffffc020037a:	00054583          	lbu	a1,0(a0)
    int argc = 0;
ffffffffc020037e:	4c81                	li	s9,0
        while (*buf != '\0' && strchr(WHITESPACE, *buf) != NULL)
ffffffffc0200380:	e1bd                	bnez	a1,ffffffffc02003e6 <kmonitor+0xe0>
    if (argc == 0)
ffffffffc0200382:	fe0c87e3          	beqz	s9,ffffffffc0200370 <kmonitor+0x6a>
        if (strcmp(commands[i].name, argv[0]) == 0)
ffffffffc0200386:	6582                	ld	a1,0(sp)
ffffffffc0200388:	00006d17          	auipc	s10,0x6
ffffffffc020038c:	fd0d0d13          	addi	s10,s10,-48 # ffffffffc0206358 <commands>
        argv[argc++] = buf;
ffffffffc0200390:	8552                	mv	a0,s4
    for (i = 0; i < NCOMMANDS; i++)
ffffffffc0200392:	4401                	li	s0,0
ffffffffc0200394:	0d61                	addi	s10,s10,24
        if (strcmp(commands[i].name, argv[0]) == 0)
ffffffffc0200396:	4d3050ef          	jal	ra,ffffffffc0206068 <strcmp>
ffffffffc020039a:	c919                	beqz	a0,ffffffffc02003b0 <kmonitor+0xaa>
    for (i = 0; i < NCOMMANDS; i++)
ffffffffc020039c:	2405                	addiw	s0,s0,1
ffffffffc020039e:	0b540063          	beq	s0,s5,ffffffffc020043e <kmonitor+0x138>
        if (strcmp(commands[i].name, argv[0]) == 0)
ffffffffc02003a2:	000d3503          	ld	a0,0(s10)
ffffffffc02003a6:	6582                	ld	a1,0(sp)
    for (i = 0; i < NCOMMANDS; i++)
ffffffffc02003a8:	0d61                	addi	s10,s10,24
        if (strcmp(commands[i].name, argv[0]) == 0)
ffffffffc02003aa:	4bf050ef          	jal	ra,ffffffffc0206068 <strcmp>
ffffffffc02003ae:	f57d                	bnez	a0,ffffffffc020039c <kmonitor+0x96>
            return commands[i].func(argc - 1, argv + 1, tf);
ffffffffc02003b0:	00141793          	slli	a5,s0,0x1
ffffffffc02003b4:	97a2                	add	a5,a5,s0
ffffffffc02003b6:	078e                	slli	a5,a5,0x3
ffffffffc02003b8:	97e2                	add	a5,a5,s8
ffffffffc02003ba:	6b9c                	ld	a5,16(a5)
ffffffffc02003bc:	865e                	mv	a2,s7
ffffffffc02003be:	002c                	addi	a1,sp,8
ffffffffc02003c0:	fffc851b          	addiw	a0,s9,-1
ffffffffc02003c4:	9782                	jalr	a5
            if (runcmd(buf, tf) < 0)
ffffffffc02003c6:	fa0555e3          	bgez	a0,ffffffffc0200370 <kmonitor+0x6a>
}
ffffffffc02003ca:	60ee                	ld	ra,216(sp)
ffffffffc02003cc:	644e                	ld	s0,208(sp)
ffffffffc02003ce:	64ae                	ld	s1,200(sp)
ffffffffc02003d0:	690e                	ld	s2,192(sp)
ffffffffc02003d2:	79ea                	ld	s3,184(sp)
ffffffffc02003d4:	7a4a                	ld	s4,176(sp)
ffffffffc02003d6:	7aaa                	ld	s5,168(sp)
ffffffffc02003d8:	7b0a                	ld	s6,160(sp)
ffffffffc02003da:	6bea                	ld	s7,152(sp)
ffffffffc02003dc:	6c4a                	ld	s8,144(sp)
ffffffffc02003de:	6caa                	ld	s9,136(sp)
ffffffffc02003e0:	6d0a                	ld	s10,128(sp)
ffffffffc02003e2:	612d                	addi	sp,sp,224
ffffffffc02003e4:	8082                	ret
        while (*buf != '\0' && strchr(WHITESPACE, *buf) != NULL)
ffffffffc02003e6:	8526                	mv	a0,s1
ffffffffc02003e8:	4c5050ef          	jal	ra,ffffffffc02060ac <strchr>
ffffffffc02003ec:	c901                	beqz	a0,ffffffffc02003fc <kmonitor+0xf6>
ffffffffc02003ee:	00144583          	lbu	a1,1(s0)
            *buf++ = '\0';
ffffffffc02003f2:	00040023          	sb	zero,0(s0)
ffffffffc02003f6:	0405                	addi	s0,s0,1
        while (*buf != '\0' && strchr(WHITESPACE, *buf) != NULL)
ffffffffc02003f8:	d5c9                	beqz	a1,ffffffffc0200382 <kmonitor+0x7c>
ffffffffc02003fa:	b7f5                	j	ffffffffc02003e6 <kmonitor+0xe0>
        if (*buf == '\0')
ffffffffc02003fc:	00044783          	lbu	a5,0(s0)
ffffffffc0200400:	d3c9                	beqz	a5,ffffffffc0200382 <kmonitor+0x7c>
        if (argc == MAXARGS - 1)
ffffffffc0200402:	033c8963          	beq	s9,s3,ffffffffc0200434 <kmonitor+0x12e>
        argv[argc++] = buf;
ffffffffc0200406:	003c9793          	slli	a5,s9,0x3
ffffffffc020040a:	0118                	addi	a4,sp,128
ffffffffc020040c:	97ba                	add	a5,a5,a4
ffffffffc020040e:	f887b023          	sd	s0,-128(a5)
        while (*buf != '\0' && strchr(WHITESPACE, *buf) == NULL)
ffffffffc0200412:	00044583          	lbu	a1,0(s0)
        argv[argc++] = buf;
ffffffffc0200416:	2c85                	addiw	s9,s9,1
        while (*buf != '\0' && strchr(WHITESPACE, *buf) == NULL)
ffffffffc0200418:	e591                	bnez	a1,ffffffffc0200424 <kmonitor+0x11e>
ffffffffc020041a:	b7b5                	j	ffffffffc0200386 <kmonitor+0x80>
ffffffffc020041c:	00144583          	lbu	a1,1(s0)
            buf++;
ffffffffc0200420:	0405                	addi	s0,s0,1
        while (*buf != '\0' && strchr(WHITESPACE, *buf) == NULL)
ffffffffc0200422:	d1a5                	beqz	a1,ffffffffc0200382 <kmonitor+0x7c>
ffffffffc0200424:	8526                	mv	a0,s1
ffffffffc0200426:	487050ef          	jal	ra,ffffffffc02060ac <strchr>
ffffffffc020042a:	d96d                	beqz	a0,ffffffffc020041c <kmonitor+0x116>
        while (*buf != '\0' && strchr(WHITESPACE, *buf) != NULL)
ffffffffc020042c:	00044583          	lbu	a1,0(s0)
ffffffffc0200430:	d9a9                	beqz	a1,ffffffffc0200382 <kmonitor+0x7c>
ffffffffc0200432:	bf55                	j	ffffffffc02003e6 <kmonitor+0xe0>
            cprintf("Too many arguments (max %d).\n", MAXARGS);
ffffffffc0200434:	45c1                	li	a1,16
ffffffffc0200436:	855a                	mv	a0,s6
ffffffffc0200438:	d5dff0ef          	jal	ra,ffffffffc0200194 <cprintf>
ffffffffc020043c:	b7e9                	j	ffffffffc0200406 <kmonitor+0x100>
    cprintf("Unknown command '%s'\n", argv[0]);
ffffffffc020043e:	6582                	ld	a1,0(sp)
ffffffffc0200440:	00006517          	auipc	a0,0x6
ffffffffc0200444:	f0050513          	addi	a0,a0,-256 # ffffffffc0206340 <etext+0x254>
ffffffffc0200448:	d4dff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    return 0;
ffffffffc020044c:	b715                	j	ffffffffc0200370 <kmonitor+0x6a>

ffffffffc020044e <__panic>:
 * __panic - __panic is called on unresolvable fatal errors. it prints
 * "panic: 'message'", and then enters the kernel monitor.
 * */
void __panic(const char *file, int line, const char *fmt, ...)
{
    if (is_panic)
ffffffffc020044e:	000b2317          	auipc	t1,0xb2
ffffffffc0200452:	1ea30313          	addi	t1,t1,490 # ffffffffc02b2638 <is_panic>
ffffffffc0200456:	00033e03          	ld	t3,0(t1)
{
ffffffffc020045a:	715d                	addi	sp,sp,-80
ffffffffc020045c:	ec06                	sd	ra,24(sp)
ffffffffc020045e:	e822                	sd	s0,16(sp)
ffffffffc0200460:	f436                	sd	a3,40(sp)
ffffffffc0200462:	f83a                	sd	a4,48(sp)
ffffffffc0200464:	fc3e                	sd	a5,56(sp)
ffffffffc0200466:	e0c2                	sd	a6,64(sp)
ffffffffc0200468:	e4c6                	sd	a7,72(sp)
    if (is_panic)
ffffffffc020046a:	020e1a63          	bnez	t3,ffffffffc020049e <__panic+0x50>
    {
        goto panic_dead;
    }
    is_panic = 1;
ffffffffc020046e:	4785                	li	a5,1
ffffffffc0200470:	00f33023          	sd	a5,0(t1)

    // print the 'message'
    va_list ap;
    va_start(ap, fmt);
ffffffffc0200474:	8432                	mv	s0,a2
ffffffffc0200476:	103c                	addi	a5,sp,40
    cprintf("kernel panic at %s:%d:\n    ", file, line);
ffffffffc0200478:	862e                	mv	a2,a1
ffffffffc020047a:	85aa                	mv	a1,a0
ffffffffc020047c:	00006517          	auipc	a0,0x6
ffffffffc0200480:	f2450513          	addi	a0,a0,-220 # ffffffffc02063a0 <commands+0x48>
    va_start(ap, fmt);
ffffffffc0200484:	e43e                	sd	a5,8(sp)
    cprintf("kernel panic at %s:%d:\n    ", file, line);
ffffffffc0200486:	d0fff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    vcprintf(fmt, ap);
ffffffffc020048a:	65a2                	ld	a1,8(sp)
ffffffffc020048c:	8522                	mv	a0,s0
ffffffffc020048e:	ce7ff0ef          	jal	ra,ffffffffc0200174 <vcprintf>
    cprintf("\n");
ffffffffc0200492:	00007517          	auipc	a0,0x7
ffffffffc0200496:	fc650513          	addi	a0,a0,-58 # ffffffffc0207458 <default_pmm_manager+0x6a0>
ffffffffc020049a:	cfbff0ef          	jal	ra,ffffffffc0200194 <cprintf>
#endif
}

static inline void sbi_shutdown(void)
{
	SBI_CALL_0(SBI_SHUTDOWN);
ffffffffc020049e:	4501                	li	a0,0
ffffffffc02004a0:	4581                	li	a1,0
ffffffffc02004a2:	4601                	li	a2,0
ffffffffc02004a4:	48a1                	li	a7,8
ffffffffc02004a6:	00000073          	ecall
    va_end(ap);

panic_dead:
    // No debug monitor here
    sbi_shutdown();
    intr_disable();
ffffffffc02004aa:	4e4000ef          	jal	ra,ffffffffc020098e <intr_disable>
    while (1)
    {
        kmonitor(NULL);
ffffffffc02004ae:	4501                	li	a0,0
ffffffffc02004b0:	e57ff0ef          	jal	ra,ffffffffc0200306 <kmonitor>
    while (1)
ffffffffc02004b4:	bfed                	j	ffffffffc02004ae <__panic+0x60>

ffffffffc02004b6 <__warn>:
    }
}

/* __warn - like panic, but don't */
void __warn(const char *file, int line, const char *fmt, ...)
{
ffffffffc02004b6:	715d                	addi	sp,sp,-80
ffffffffc02004b8:	832e                	mv	t1,a1
ffffffffc02004ba:	e822                	sd	s0,16(sp)
    va_list ap;
    va_start(ap, fmt);
    cprintf("kernel warning at %s:%d:\n    ", file, line);
ffffffffc02004bc:	85aa                	mv	a1,a0
{
ffffffffc02004be:	8432                	mv	s0,a2
ffffffffc02004c0:	fc3e                	sd	a5,56(sp)
    cprintf("kernel warning at %s:%d:\n    ", file, line);
ffffffffc02004c2:	861a                	mv	a2,t1
    va_start(ap, fmt);
ffffffffc02004c4:	103c                	addi	a5,sp,40
    cprintf("kernel warning at %s:%d:\n    ", file, line);
ffffffffc02004c6:	00006517          	auipc	a0,0x6
ffffffffc02004ca:	efa50513          	addi	a0,a0,-262 # ffffffffc02063c0 <commands+0x68>
{
ffffffffc02004ce:	ec06                	sd	ra,24(sp)
ffffffffc02004d0:	f436                	sd	a3,40(sp)
ffffffffc02004d2:	f83a                	sd	a4,48(sp)
ffffffffc02004d4:	e0c2                	sd	a6,64(sp)
ffffffffc02004d6:	e4c6                	sd	a7,72(sp)
    va_start(ap, fmt);
ffffffffc02004d8:	e43e                	sd	a5,8(sp)
    cprintf("kernel warning at %s:%d:\n    ", file, line);
ffffffffc02004da:	cbbff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    vcprintf(fmt, ap);
ffffffffc02004de:	65a2                	ld	a1,8(sp)
ffffffffc02004e0:	8522                	mv	a0,s0
ffffffffc02004e2:	c93ff0ef          	jal	ra,ffffffffc0200174 <vcprintf>
    cprintf("\n");
ffffffffc02004e6:	00007517          	auipc	a0,0x7
ffffffffc02004ea:	f7250513          	addi	a0,a0,-142 # ffffffffc0207458 <default_pmm_manager+0x6a0>
ffffffffc02004ee:	ca7ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    va_end(ap);
}
ffffffffc02004f2:	60e2                	ld	ra,24(sp)
ffffffffc02004f4:	6442                	ld	s0,16(sp)
ffffffffc02004f6:	6161                	addi	sp,sp,80
ffffffffc02004f8:	8082                	ret

ffffffffc02004fa <clock_init>:
 * and then enable IRQ_TIMER.
 * */
void clock_init(void) {
    // divided by 500 when using Spike(2MHz)
    // divided by 100 when using QEMU(10MHz)
    timebase = 1e7 / 100;
ffffffffc02004fa:	67e1                	lui	a5,0x18
ffffffffc02004fc:	6a078793          	addi	a5,a5,1696 # 186a0 <_binary_obj___user_exit_out_size+0xce08>
ffffffffc0200500:	000b2717          	auipc	a4,0xb2
ffffffffc0200504:	14f73423          	sd	a5,328(a4) # ffffffffc02b2648 <timebase>
    __asm__ __volatile__("rdtime %0" : "=r"(n));
ffffffffc0200508:	c0102573          	rdtime	a0
	SBI_CALL_1(SBI_SET_TIMER, stime_value);
ffffffffc020050c:	4581                	li	a1,0
    ticks = 0;

    cprintf("++ setup timer interrupts\n");
}

void clock_set_next_event(void) { sbi_set_timer(get_cycles() + timebase); }
ffffffffc020050e:	953e                	add	a0,a0,a5
ffffffffc0200510:	4601                	li	a2,0
ffffffffc0200512:	4881                	li	a7,0
ffffffffc0200514:	00000073          	ecall
    set_csr(sie, MIP_STIP);
ffffffffc0200518:	02000793          	li	a5,32
ffffffffc020051c:	1047a7f3          	csrrs	a5,sie,a5
    cprintf("++ setup timer interrupts\n");
ffffffffc0200520:	00006517          	auipc	a0,0x6
ffffffffc0200524:	ec050513          	addi	a0,a0,-320 # ffffffffc02063e0 <commands+0x88>
    ticks = 0;
ffffffffc0200528:	000b2797          	auipc	a5,0xb2
ffffffffc020052c:	1007bc23          	sd	zero,280(a5) # ffffffffc02b2640 <ticks>
    cprintf("++ setup timer interrupts\n");
ffffffffc0200530:	b195                	j	ffffffffc0200194 <cprintf>

ffffffffc0200532 <clock_set_next_event>:
    __asm__ __volatile__("rdtime %0" : "=r"(n));
ffffffffc0200532:	c0102573          	rdtime	a0
void clock_set_next_event(void) { sbi_set_timer(get_cycles() + timebase); }
ffffffffc0200536:	000b2797          	auipc	a5,0xb2
ffffffffc020053a:	1127b783          	ld	a5,274(a5) # ffffffffc02b2648 <timebase>
ffffffffc020053e:	953e                	add	a0,a0,a5
ffffffffc0200540:	4581                	li	a1,0
ffffffffc0200542:	4601                	li	a2,0
ffffffffc0200544:	4881                	li	a7,0
ffffffffc0200546:	00000073          	ecall
ffffffffc020054a:	8082                	ret

ffffffffc020054c <cons_init>:

/* serial_intr - try to feed input characters from serial port */
void serial_intr(void) {}

/* cons_init - initializes the console devices */
void cons_init(void) {}
ffffffffc020054c:	8082                	ret

ffffffffc020054e <cons_putc>:
#include <riscv.h>
#include <assert.h>

static inline bool __intr_save(void)
{
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc020054e:	100027f3          	csrr	a5,sstatus
ffffffffc0200552:	8b89                	andi	a5,a5,2
#define SBI_CALL_1(which, arg0) SBI_CALL(which, arg0, 0, 0)
#define SBI_CALL_2(which, arg0, arg1) SBI_CALL(which, arg0, arg1, 0)

static inline void sbi_console_putchar(int ch)
{
	SBI_CALL_1(SBI_CONSOLE_PUTCHAR, ch);
ffffffffc0200554:	0ff57513          	zext.b	a0,a0
ffffffffc0200558:	e799                	bnez	a5,ffffffffc0200566 <cons_putc+0x18>
ffffffffc020055a:	4581                	li	a1,0
ffffffffc020055c:	4601                	li	a2,0
ffffffffc020055e:	4885                	li	a7,1
ffffffffc0200560:	00000073          	ecall
    return 0;
}

static inline void __intr_restore(bool flag)
{
    if (flag)
ffffffffc0200564:	8082                	ret

/* cons_putc - print a single character @c to console devices */
void cons_putc(int c) {
ffffffffc0200566:	1101                	addi	sp,sp,-32
ffffffffc0200568:	ec06                	sd	ra,24(sp)
ffffffffc020056a:	e42a                	sd	a0,8(sp)
        intr_disable();
ffffffffc020056c:	422000ef          	jal	ra,ffffffffc020098e <intr_disable>
ffffffffc0200570:	6522                	ld	a0,8(sp)
ffffffffc0200572:	4581                	li	a1,0
ffffffffc0200574:	4601                	li	a2,0
ffffffffc0200576:	4885                	li	a7,1
ffffffffc0200578:	00000073          	ecall
    local_intr_save(intr_flag);
    {
        sbi_console_putchar((unsigned char)c);
    }
    local_intr_restore(intr_flag);
}
ffffffffc020057c:	60e2                	ld	ra,24(sp)
ffffffffc020057e:	6105                	addi	sp,sp,32
    {
        intr_enable();
ffffffffc0200580:	a121                	j	ffffffffc0200988 <intr_enable>

ffffffffc0200582 <cons_getc>:

/* *
 * cons_getc - return the next input character from console,
 * or 0 if none waiting.
 * */
int cons_getc(void) {
ffffffffc0200582:	1141                	addi	sp,sp,-16
ffffffffc0200584:	e406                	sd	ra,8(sp)
ffffffffc0200586:	e022                	sd	s0,0(sp)
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0200588:	100027f3          	csrr	a5,sstatus
ffffffffc020058c:	8b89                	andi	a5,a5,2
ffffffffc020058e:	e38d                	bnez	a5,ffffffffc02005b0 <cons_getc+0x2e>
}

static inline int sbi_console_getchar(void)
{
	return SBI_CALL_0(SBI_CONSOLE_GETCHAR);
ffffffffc0200590:	4501                	li	a0,0
ffffffffc0200592:	4581                	li	a1,0
ffffffffc0200594:	4601                	li	a2,0
ffffffffc0200596:	4889                	li	a7,2
ffffffffc0200598:	00000073          	ecall
ffffffffc020059c:	0005041b          	sext.w	s0,a0
        c = sbi_console_getchar();
    }
    local_intr_restore(intr_flag);
    // Legacy SBI returns -1 when no character is available. The console
    // interface uses 0 so getchar waits instead of treating this as EOF.
    return c < 0 ? 0 : c;
ffffffffc02005a0:	fff44513          	not	a0,s0
ffffffffc02005a4:	957d                	srai	a0,a0,0x3f
}
ffffffffc02005a6:	60a2                	ld	ra,8(sp)
ffffffffc02005a8:	8d61                	and	a0,a0,s0
ffffffffc02005aa:	6402                	ld	s0,0(sp)
ffffffffc02005ac:	0141                	addi	sp,sp,16
ffffffffc02005ae:	8082                	ret
        intr_disable();
ffffffffc02005b0:	3de000ef          	jal	ra,ffffffffc020098e <intr_disable>
ffffffffc02005b4:	4501                	li	a0,0
ffffffffc02005b6:	4581                	li	a1,0
ffffffffc02005b8:	4601                	li	a2,0
ffffffffc02005ba:	4889                	li	a7,2
ffffffffc02005bc:	00000073          	ecall
ffffffffc02005c0:	0005041b          	sext.w	s0,a0
        intr_enable();
ffffffffc02005c4:	3c4000ef          	jal	ra,ffffffffc0200988 <intr_enable>
    return c < 0 ? 0 : c;
ffffffffc02005c8:	fff44513          	not	a0,s0
ffffffffc02005cc:	957d                	srai	a0,a0,0x3f
}
ffffffffc02005ce:	60a2                	ld	ra,8(sp)
ffffffffc02005d0:	8d61                	and	a0,a0,s0
ffffffffc02005d2:	6402                	ld	s0,0(sp)
ffffffffc02005d4:	0141                	addi	sp,sp,16
ffffffffc02005d6:	8082                	ret

ffffffffc02005d8 <dtb_init>:

// 保存解析出的系统物理内存信息
static uint64_t memory_base = 0;
static uint64_t memory_size = 0;

void dtb_init(void) {
ffffffffc02005d8:	7119                	addi	sp,sp,-128
    cprintf("DTB Init\n");
ffffffffc02005da:	00006517          	auipc	a0,0x6
ffffffffc02005de:	e2650513          	addi	a0,a0,-474 # ffffffffc0206400 <commands+0xa8>
void dtb_init(void) {
ffffffffc02005e2:	fc86                	sd	ra,120(sp)
ffffffffc02005e4:	f8a2                	sd	s0,112(sp)
ffffffffc02005e6:	e8d2                	sd	s4,80(sp)
ffffffffc02005e8:	f4a6                	sd	s1,104(sp)
ffffffffc02005ea:	f0ca                	sd	s2,96(sp)
ffffffffc02005ec:	ecce                	sd	s3,88(sp)
ffffffffc02005ee:	e4d6                	sd	s5,72(sp)
ffffffffc02005f0:	e0da                	sd	s6,64(sp)
ffffffffc02005f2:	fc5e                	sd	s7,56(sp)
ffffffffc02005f4:	f862                	sd	s8,48(sp)
ffffffffc02005f6:	f466                	sd	s9,40(sp)
ffffffffc02005f8:	f06a                	sd	s10,32(sp)
ffffffffc02005fa:	ec6e                	sd	s11,24(sp)
    cprintf("DTB Init\n");
ffffffffc02005fc:	b99ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("HartID: %ld\n", boot_hartid);
ffffffffc0200600:	0000c597          	auipc	a1,0xc
ffffffffc0200604:	a005b583          	ld	a1,-1536(a1) # ffffffffc020c000 <boot_hartid>
ffffffffc0200608:	00006517          	auipc	a0,0x6
ffffffffc020060c:	e0850513          	addi	a0,a0,-504 # ffffffffc0206410 <commands+0xb8>
ffffffffc0200610:	b85ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("DTB Address: 0x%lx\n", boot_dtb);
ffffffffc0200614:	0000c417          	auipc	s0,0xc
ffffffffc0200618:	9f440413          	addi	s0,s0,-1548 # ffffffffc020c008 <boot_dtb>
ffffffffc020061c:	600c                	ld	a1,0(s0)
ffffffffc020061e:	00006517          	auipc	a0,0x6
ffffffffc0200622:	e0250513          	addi	a0,a0,-510 # ffffffffc0206420 <commands+0xc8>
ffffffffc0200626:	b6fff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    
    if (boot_dtb == 0) {
ffffffffc020062a:	00043a03          	ld	s4,0(s0)
        cprintf("Error: DTB address is null\n");
ffffffffc020062e:	00006517          	auipc	a0,0x6
ffffffffc0200632:	e0a50513          	addi	a0,a0,-502 # ffffffffc0206438 <commands+0xe0>
    if (boot_dtb == 0) {
ffffffffc0200636:	120a0463          	beqz	s4,ffffffffc020075e <dtb_init+0x186>
        return;
    }
    
    // 转换为虚拟地址
    uintptr_t dtb_vaddr = boot_dtb + PHYSICAL_MEMORY_OFFSET;
ffffffffc020063a:	57f5                	li	a5,-3
ffffffffc020063c:	07fa                	slli	a5,a5,0x1e
ffffffffc020063e:	00fa0733          	add	a4,s4,a5
    const struct fdt_header *header = (const struct fdt_header *)dtb_vaddr;
    
    // 验证DTB
    uint32_t magic = fdt32_to_cpu(header->magic);
ffffffffc0200642:	431c                	lw	a5,0(a4)
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc0200644:	00ff0637          	lui	a2,0xff0
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc0200648:	6b41                	lui	s6,0x10
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc020064a:	0087d59b          	srliw	a1,a5,0x8
ffffffffc020064e:	0187969b          	slliw	a3,a5,0x18
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc0200652:	0187d51b          	srliw	a0,a5,0x18
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc0200656:	0105959b          	slliw	a1,a1,0x10
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc020065a:	0107d79b          	srliw	a5,a5,0x10
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc020065e:	8df1                	and	a1,a1,a2
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc0200660:	8ec9                	or	a3,a3,a0
ffffffffc0200662:	0087979b          	slliw	a5,a5,0x8
ffffffffc0200666:	1b7d                	addi	s6,s6,-1
ffffffffc0200668:	0167f7b3          	and	a5,a5,s6
ffffffffc020066c:	8dd5                	or	a1,a1,a3
ffffffffc020066e:	8ddd                	or	a1,a1,a5
    if (magic != 0xd00dfeed) {
ffffffffc0200670:	d00e07b7          	lui	a5,0xd00e0
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc0200674:	2581                	sext.w	a1,a1
    if (magic != 0xd00dfeed) {
ffffffffc0200676:	eed78793          	addi	a5,a5,-275 # ffffffffd00dfeed <end+0xfe2d839>
ffffffffc020067a:	10f59163          	bne	a1,a5,ffffffffc020077c <dtb_init+0x1a4>
        return;
    }
    
    // 提取内存信息
    uint64_t mem_base, mem_size;
    if (extract_memory_info(dtb_vaddr, header, &mem_base, &mem_size) == 0) {
ffffffffc020067e:	471c                	lw	a5,8(a4)
ffffffffc0200680:	4754                	lw	a3,12(a4)
    int in_memory_node = 0;
ffffffffc0200682:	4c81                	li	s9,0
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc0200684:	0087d59b          	srliw	a1,a5,0x8
ffffffffc0200688:	0086d51b          	srliw	a0,a3,0x8
ffffffffc020068c:	0186941b          	slliw	s0,a3,0x18
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc0200690:	0186d89b          	srliw	a7,a3,0x18
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc0200694:	01879a1b          	slliw	s4,a5,0x18
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc0200698:	0187d81b          	srliw	a6,a5,0x18
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc020069c:	0105151b          	slliw	a0,a0,0x10
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc02006a0:	0106d69b          	srliw	a3,a3,0x10
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc02006a4:	0105959b          	slliw	a1,a1,0x10
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc02006a8:	0107d79b          	srliw	a5,a5,0x10
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc02006ac:	8d71                	and	a0,a0,a2
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc02006ae:	01146433          	or	s0,s0,a7
ffffffffc02006b2:	0086969b          	slliw	a3,a3,0x8
ffffffffc02006b6:	010a6a33          	or	s4,s4,a6
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc02006ba:	8e6d                	and	a2,a2,a1
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc02006bc:	0087979b          	slliw	a5,a5,0x8
ffffffffc02006c0:	8c49                	or	s0,s0,a0
ffffffffc02006c2:	0166f6b3          	and	a3,a3,s6
ffffffffc02006c6:	00ca6a33          	or	s4,s4,a2
ffffffffc02006ca:	0167f7b3          	and	a5,a5,s6
ffffffffc02006ce:	8c55                	or	s0,s0,a3
ffffffffc02006d0:	00fa6a33          	or	s4,s4,a5
    const char *strings_base = (const char *)(dtb_vaddr + strings_offset);
ffffffffc02006d4:	1402                	slli	s0,s0,0x20
    const uint32_t *struct_ptr = (const uint32_t *)(dtb_vaddr + struct_offset);
ffffffffc02006d6:	1a02                	slli	s4,s4,0x20
    const char *strings_base = (const char *)(dtb_vaddr + strings_offset);
ffffffffc02006d8:	9001                	srli	s0,s0,0x20
    const uint32_t *struct_ptr = (const uint32_t *)(dtb_vaddr + struct_offset);
ffffffffc02006da:	020a5a13          	srli	s4,s4,0x20
    const char *strings_base = (const char *)(dtb_vaddr + strings_offset);
ffffffffc02006de:	943a                	add	s0,s0,a4
    const uint32_t *struct_ptr = (const uint32_t *)(dtb_vaddr + struct_offset);
ffffffffc02006e0:	9a3a                	add	s4,s4,a4
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc02006e2:	00ff0c37          	lui	s8,0xff0
        switch (token) {
ffffffffc02006e6:	4b8d                	li	s7,3
                if (in_memory_node && strcmp(prop_name, "reg") == 0 && prop_len >= 16) {
ffffffffc02006e8:	00006917          	auipc	s2,0x6
ffffffffc02006ec:	da090913          	addi	s2,s2,-608 # ffffffffc0206488 <commands+0x130>
ffffffffc02006f0:	49bd                	li	s3,15
        switch (token) {
ffffffffc02006f2:	4d91                	li	s11,4
ffffffffc02006f4:	4d05                	li	s10,1
                if (strncmp(name, "memory", 6) == 0) {
ffffffffc02006f6:	00006497          	auipc	s1,0x6
ffffffffc02006fa:	d8a48493          	addi	s1,s1,-630 # ffffffffc0206480 <commands+0x128>
        uint32_t token = fdt32_to_cpu(*struct_ptr++);
ffffffffc02006fe:	000a2703          	lw	a4,0(s4)
ffffffffc0200702:	004a0a93          	addi	s5,s4,4
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc0200706:	0087569b          	srliw	a3,a4,0x8
ffffffffc020070a:	0187179b          	slliw	a5,a4,0x18
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc020070e:	0187561b          	srliw	a2,a4,0x18
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc0200712:	0106969b          	slliw	a3,a3,0x10
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc0200716:	0107571b          	srliw	a4,a4,0x10
ffffffffc020071a:	8fd1                	or	a5,a5,a2
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc020071c:	0186f6b3          	and	a3,a3,s8
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc0200720:	0087171b          	slliw	a4,a4,0x8
ffffffffc0200724:	8fd5                	or	a5,a5,a3
ffffffffc0200726:	00eb7733          	and	a4,s6,a4
ffffffffc020072a:	8fd9                	or	a5,a5,a4
ffffffffc020072c:	2781                	sext.w	a5,a5
        switch (token) {
ffffffffc020072e:	09778c63          	beq	a5,s7,ffffffffc02007c6 <dtb_init+0x1ee>
ffffffffc0200732:	00fbea63          	bltu	s7,a5,ffffffffc0200746 <dtb_init+0x16e>
ffffffffc0200736:	07a78663          	beq	a5,s10,ffffffffc02007a2 <dtb_init+0x1ca>
ffffffffc020073a:	4709                	li	a4,2
ffffffffc020073c:	00e79763          	bne	a5,a4,ffffffffc020074a <dtb_init+0x172>
ffffffffc0200740:	4c81                	li	s9,0
ffffffffc0200742:	8a56                	mv	s4,s5
ffffffffc0200744:	bf6d                	j	ffffffffc02006fe <dtb_init+0x126>
ffffffffc0200746:	ffb78ee3          	beq	a5,s11,ffffffffc0200742 <dtb_init+0x16a>
        cprintf("  End:  0x%016lx\n", mem_base + mem_size - 1);
        // 保存到全局变量，供 PMM 查询
        memory_base = mem_base;
        memory_size = mem_size;
    } else {
        cprintf("Warning: Could not extract memory info from DTB\n");
ffffffffc020074a:	00006517          	auipc	a0,0x6
ffffffffc020074e:	db650513          	addi	a0,a0,-586 # ffffffffc0206500 <commands+0x1a8>
ffffffffc0200752:	a43ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    }
    cprintf("DTB init completed\n");
ffffffffc0200756:	00006517          	auipc	a0,0x6
ffffffffc020075a:	de250513          	addi	a0,a0,-542 # ffffffffc0206538 <commands+0x1e0>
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
ffffffffc0200778:	6109                	addi	sp,sp,128
    cprintf("DTB init completed\n");
ffffffffc020077a:	bc29                	j	ffffffffc0200194 <cprintf>
}
ffffffffc020077c:	7446                	ld	s0,112(sp)
ffffffffc020077e:	70e6                	ld	ra,120(sp)
ffffffffc0200780:	74a6                	ld	s1,104(sp)
ffffffffc0200782:	7906                	ld	s2,96(sp)
ffffffffc0200784:	69e6                	ld	s3,88(sp)
ffffffffc0200786:	6a46                	ld	s4,80(sp)
ffffffffc0200788:	6aa6                	ld	s5,72(sp)
ffffffffc020078a:	6b06                	ld	s6,64(sp)
ffffffffc020078c:	7be2                	ld	s7,56(sp)
ffffffffc020078e:	7c42                	ld	s8,48(sp)
ffffffffc0200790:	7ca2                	ld	s9,40(sp)
ffffffffc0200792:	7d02                	ld	s10,32(sp)
ffffffffc0200794:	6de2                	ld	s11,24(sp)
        cprintf("Error: Invalid DTB magic number: 0x%x\n", magic);
ffffffffc0200796:	00006517          	auipc	a0,0x6
ffffffffc020079a:	cc250513          	addi	a0,a0,-830 # ffffffffc0206458 <commands+0x100>
}
ffffffffc020079e:	6109                	addi	sp,sp,128
        cprintf("Error: Invalid DTB magic number: 0x%x\n", magic);
ffffffffc02007a0:	bad5                	j	ffffffffc0200194 <cprintf>
                int name_len = strlen(name);
ffffffffc02007a2:	8556                	mv	a0,s5
ffffffffc02007a4:	07d050ef          	jal	ra,ffffffffc0206020 <strlen>
ffffffffc02007a8:	8a2a                	mv	s4,a0
                if (strncmp(name, "memory", 6) == 0) {
ffffffffc02007aa:	4619                	li	a2,6
ffffffffc02007ac:	85a6                	mv	a1,s1
ffffffffc02007ae:	8556                	mv	a0,s5
                int name_len = strlen(name);
ffffffffc02007b0:	2a01                	sext.w	s4,s4
                if (strncmp(name, "memory", 6) == 0) {
ffffffffc02007b2:	0d5050ef          	jal	ra,ffffffffc0206086 <strncmp>
ffffffffc02007b6:	e111                	bnez	a0,ffffffffc02007ba <dtb_init+0x1e2>
                    in_memory_node = 1;
ffffffffc02007b8:	4c85                	li	s9,1
                struct_ptr = (const uint32_t *)(((uintptr_t)struct_ptr + name_len + 4) & ~3);
ffffffffc02007ba:	0a91                	addi	s5,s5,4
ffffffffc02007bc:	9ad2                	add	s5,s5,s4
ffffffffc02007be:	ffcafa93          	andi	s5,s5,-4
        switch (token) {
ffffffffc02007c2:	8a56                	mv	s4,s5
ffffffffc02007c4:	bf2d                	j	ffffffffc02006fe <dtb_init+0x126>
                uint32_t prop_len = fdt32_to_cpu(*struct_ptr++);
ffffffffc02007c6:	004a2783          	lw	a5,4(s4)
                uint32_t prop_nameoff = fdt32_to_cpu(*struct_ptr++);
ffffffffc02007ca:	00ca0693          	addi	a3,s4,12
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc02007ce:	0087d71b          	srliw	a4,a5,0x8
ffffffffc02007d2:	01879a9b          	slliw	s5,a5,0x18
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc02007d6:	0187d61b          	srliw	a2,a5,0x18
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc02007da:	0107171b          	slliw	a4,a4,0x10
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc02007de:	0107d79b          	srliw	a5,a5,0x10
ffffffffc02007e2:	00caeab3          	or	s5,s5,a2
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc02007e6:	01877733          	and	a4,a4,s8
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc02007ea:	0087979b          	slliw	a5,a5,0x8
ffffffffc02007ee:	00eaeab3          	or	s5,s5,a4
ffffffffc02007f2:	00fb77b3          	and	a5,s6,a5
ffffffffc02007f6:	00faeab3          	or	s5,s5,a5
ffffffffc02007fa:	2a81                	sext.w	s5,s5
                if (in_memory_node && strcmp(prop_name, "reg") == 0 && prop_len >= 16) {
ffffffffc02007fc:	000c9c63          	bnez	s9,ffffffffc0200814 <dtb_init+0x23c>
                struct_ptr = (const uint32_t *)(((uintptr_t)struct_ptr + prop_len + 3) & ~3);
ffffffffc0200800:	1a82                	slli	s5,s5,0x20
ffffffffc0200802:	00368793          	addi	a5,a3,3
ffffffffc0200806:	020ada93          	srli	s5,s5,0x20
ffffffffc020080a:	9abe                	add	s5,s5,a5
ffffffffc020080c:	ffcafa93          	andi	s5,s5,-4
        switch (token) {
ffffffffc0200810:	8a56                	mv	s4,s5
ffffffffc0200812:	b5f5                	j	ffffffffc02006fe <dtb_init+0x126>
                uint32_t prop_nameoff = fdt32_to_cpu(*struct_ptr++);
ffffffffc0200814:	008a2783          	lw	a5,8(s4)
                if (in_memory_node && strcmp(prop_name, "reg") == 0 && prop_len >= 16) {
ffffffffc0200818:	85ca                	mv	a1,s2
ffffffffc020081a:	e436                	sd	a3,8(sp)
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc020081c:	0087d51b          	srliw	a0,a5,0x8
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc0200820:	0187d61b          	srliw	a2,a5,0x18
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc0200824:	0187971b          	slliw	a4,a5,0x18
ffffffffc0200828:	0105151b          	slliw	a0,a0,0x10
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc020082c:	0107d79b          	srliw	a5,a5,0x10
ffffffffc0200830:	8f51                	or	a4,a4,a2
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc0200832:	01857533          	and	a0,a0,s8
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc0200836:	0087979b          	slliw	a5,a5,0x8
ffffffffc020083a:	8d59                	or	a0,a0,a4
ffffffffc020083c:	00fb77b3          	and	a5,s6,a5
ffffffffc0200840:	8d5d                	or	a0,a0,a5
                const char *prop_name = strings_base + prop_nameoff;
ffffffffc0200842:	1502                	slli	a0,a0,0x20
ffffffffc0200844:	9101                	srli	a0,a0,0x20
                if (in_memory_node && strcmp(prop_name, "reg") == 0 && prop_len >= 16) {
ffffffffc0200846:	9522                	add	a0,a0,s0
ffffffffc0200848:	021050ef          	jal	ra,ffffffffc0206068 <strcmp>
ffffffffc020084c:	66a2                	ld	a3,8(sp)
ffffffffc020084e:	f94d                	bnez	a0,ffffffffc0200800 <dtb_init+0x228>
ffffffffc0200850:	fb59f8e3          	bgeu	s3,s5,ffffffffc0200800 <dtb_init+0x228>
                    *mem_base = fdt64_to_cpu(reg_data[0]);
ffffffffc0200854:	00ca3783          	ld	a5,12(s4)
                    *mem_size = fdt64_to_cpu(reg_data[1]);
ffffffffc0200858:	014a3703          	ld	a4,20(s4)
        cprintf("Physical Memory from DTB:\n");
ffffffffc020085c:	00006517          	auipc	a0,0x6
ffffffffc0200860:	c3450513          	addi	a0,a0,-972 # ffffffffc0206490 <commands+0x138>
           fdt32_to_cpu(x >> 32);
ffffffffc0200864:	4207d613          	srai	a2,a5,0x20
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc0200868:	0087d31b          	srliw	t1,a5,0x8
           fdt32_to_cpu(x >> 32);
ffffffffc020086c:	42075593          	srai	a1,a4,0x20
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc0200870:	0187de1b          	srliw	t3,a5,0x18
ffffffffc0200874:	0186581b          	srliw	a6,a2,0x18
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc0200878:	0187941b          	slliw	s0,a5,0x18
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc020087c:	0107d89b          	srliw	a7,a5,0x10
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc0200880:	0187d693          	srli	a3,a5,0x18
ffffffffc0200884:	01861f1b          	slliw	t5,a2,0x18
ffffffffc0200888:	0087579b          	srliw	a5,a4,0x8
ffffffffc020088c:	0103131b          	slliw	t1,t1,0x10
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc0200890:	0106561b          	srliw	a2,a2,0x10
ffffffffc0200894:	010f6f33          	or	t5,t5,a6
ffffffffc0200898:	0187529b          	srliw	t0,a4,0x18
ffffffffc020089c:	0185df9b          	srliw	t6,a1,0x18
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc02008a0:	01837333          	and	t1,t1,s8
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc02008a4:	01c46433          	or	s0,s0,t3
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc02008a8:	0186f6b3          	and	a3,a3,s8
ffffffffc02008ac:	01859e1b          	slliw	t3,a1,0x18
ffffffffc02008b0:	01871e9b          	slliw	t4,a4,0x18
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc02008b4:	0107581b          	srliw	a6,a4,0x10
ffffffffc02008b8:	0086161b          	slliw	a2,a2,0x8
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc02008bc:	8361                	srli	a4,a4,0x18
ffffffffc02008be:	0107979b          	slliw	a5,a5,0x10
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc02008c2:	0105d59b          	srliw	a1,a1,0x10
ffffffffc02008c6:	01e6e6b3          	or	a3,a3,t5
ffffffffc02008ca:	00cb7633          	and	a2,s6,a2
ffffffffc02008ce:	0088181b          	slliw	a6,a6,0x8
ffffffffc02008d2:	0085959b          	slliw	a1,a1,0x8
ffffffffc02008d6:	00646433          	or	s0,s0,t1
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc02008da:	0187f7b3          	and	a5,a5,s8
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc02008de:	01fe6333          	or	t1,t3,t6
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc02008e2:	01877c33          	and	s8,a4,s8
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc02008e6:	0088989b          	slliw	a7,a7,0x8
ffffffffc02008ea:	011b78b3          	and	a7,s6,a7
ffffffffc02008ee:	005eeeb3          	or	t4,t4,t0
ffffffffc02008f2:	00c6e733          	or	a4,a3,a2
ffffffffc02008f6:	006c6c33          	or	s8,s8,t1
ffffffffc02008fa:	010b76b3          	and	a3,s6,a6
ffffffffc02008fe:	00bb7b33          	and	s6,s6,a1
ffffffffc0200902:	01d7e7b3          	or	a5,a5,t4
ffffffffc0200906:	016c6b33          	or	s6,s8,s6
ffffffffc020090a:	01146433          	or	s0,s0,a7
ffffffffc020090e:	8fd5                	or	a5,a5,a3
           fdt32_to_cpu(x >> 32);
ffffffffc0200910:	1702                	slli	a4,a4,0x20
ffffffffc0200912:	1b02                	slli	s6,s6,0x20
    return ((uint64_t)fdt32_to_cpu(x & 0xffffffff) << 32) | 
ffffffffc0200914:	1782                	slli	a5,a5,0x20
           fdt32_to_cpu(x >> 32);
ffffffffc0200916:	9301                	srli	a4,a4,0x20
    return ((uint64_t)fdt32_to_cpu(x & 0xffffffff) << 32) | 
ffffffffc0200918:	1402                	slli	s0,s0,0x20
           fdt32_to_cpu(x >> 32);
ffffffffc020091a:	020b5b13          	srli	s6,s6,0x20
    return ((uint64_t)fdt32_to_cpu(x & 0xffffffff) << 32) | 
ffffffffc020091e:	0167eb33          	or	s6,a5,s6
ffffffffc0200922:	8c59                	or	s0,s0,a4
        cprintf("Physical Memory from DTB:\n");
ffffffffc0200924:	871ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
        cprintf("  Base: 0x%016lx\n", mem_base);
ffffffffc0200928:	85a2                	mv	a1,s0
ffffffffc020092a:	00006517          	auipc	a0,0x6
ffffffffc020092e:	b8650513          	addi	a0,a0,-1146 # ffffffffc02064b0 <commands+0x158>
ffffffffc0200932:	863ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
        cprintf("  Size: 0x%016lx (%ld MB)\n", mem_size, mem_size / (1024 * 1024));
ffffffffc0200936:	014b5613          	srli	a2,s6,0x14
ffffffffc020093a:	85da                	mv	a1,s6
ffffffffc020093c:	00006517          	auipc	a0,0x6
ffffffffc0200940:	b8c50513          	addi	a0,a0,-1140 # ffffffffc02064c8 <commands+0x170>
ffffffffc0200944:	851ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
        cprintf("  End:  0x%016lx\n", mem_base + mem_size - 1);
ffffffffc0200948:	008b05b3          	add	a1,s6,s0
ffffffffc020094c:	15fd                	addi	a1,a1,-1
ffffffffc020094e:	00006517          	auipc	a0,0x6
ffffffffc0200952:	b9a50513          	addi	a0,a0,-1126 # ffffffffc02064e8 <commands+0x190>
ffffffffc0200956:	83fff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("DTB init completed\n");
ffffffffc020095a:	00006517          	auipc	a0,0x6
ffffffffc020095e:	bde50513          	addi	a0,a0,-1058 # ffffffffc0206538 <commands+0x1e0>
        memory_base = mem_base;
ffffffffc0200962:	000b2797          	auipc	a5,0xb2
ffffffffc0200966:	ce87b723          	sd	s0,-786(a5) # ffffffffc02b2650 <memory_base>
        memory_size = mem_size;
ffffffffc020096a:	000b2797          	auipc	a5,0xb2
ffffffffc020096e:	cf67b723          	sd	s6,-786(a5) # ffffffffc02b2658 <memory_size>
    cprintf("DTB init completed\n");
ffffffffc0200972:	b3f5                	j	ffffffffc020075e <dtb_init+0x186>

ffffffffc0200974 <get_memory_base>:

uint64_t get_memory_base(void) {
    return memory_base;
}
ffffffffc0200974:	000b2517          	auipc	a0,0xb2
ffffffffc0200978:	cdc53503          	ld	a0,-804(a0) # ffffffffc02b2650 <memory_base>
ffffffffc020097c:	8082                	ret

ffffffffc020097e <get_memory_size>:

uint64_t get_memory_size(void) {
    return memory_size;
}
ffffffffc020097e:	000b2517          	auipc	a0,0xb2
ffffffffc0200982:	cda53503          	ld	a0,-806(a0) # ffffffffc02b2658 <memory_size>
ffffffffc0200986:	8082                	ret

ffffffffc0200988 <intr_enable>:
#include <intr.h>
#include <riscv.h>

/* intr_enable - enable irq interrupt */
void intr_enable(void) { set_csr(sstatus, SSTATUS_SIE); }
ffffffffc0200988:	100167f3          	csrrsi	a5,sstatus,2
ffffffffc020098c:	8082                	ret

ffffffffc020098e <intr_disable>:

/* intr_disable - disable irq interrupt */
void intr_disable(void) { clear_csr(sstatus, SSTATUS_SIE); }
ffffffffc020098e:	100177f3          	csrrci	a5,sstatus,2
ffffffffc0200992:	8082                	ret

ffffffffc0200994 <pic_init>:
#include <picirq.h>

void pic_enable(unsigned int irq) {}

/* pic_init - initialize the 8259A interrupt controllers */
void pic_init(void) {}
ffffffffc0200994:	8082                	ret

ffffffffc0200996 <idt_init>:
void idt_init(void)
{
    extern void __alltraps(void);
    /* Set sscratch register to 0, indicating to exception vector that we are
     * presently executing in the kernel */
    write_csr(sscratch, 0);
ffffffffc0200996:	14005073          	csrwi	sscratch,0
    /* Set the exception vector address */
    write_csr(stvec, &__alltraps);
ffffffffc020099a:	00000797          	auipc	a5,0x0
ffffffffc020099e:	49678793          	addi	a5,a5,1174 # ffffffffc0200e30 <__alltraps>
ffffffffc02009a2:	10579073          	csrw	stvec,a5
    /* Allow kernel to access user memory */
    set_csr(sstatus, SSTATUS_SUM);
ffffffffc02009a6:	000407b7          	lui	a5,0x40
ffffffffc02009aa:	1007a7f3          	csrrs	a5,sstatus,a5
}
ffffffffc02009ae:	8082                	ret

ffffffffc02009b0 <trap_in_kernel>:

/* trap_in_kernel - test if trap happened in kernel */
bool trap_in_kernel(struct trapframe *tf)
{
    return (tf->status & SSTATUS_SPP) != 0;
ffffffffc02009b0:	10053503          	ld	a0,256(a0)
ffffffffc02009b4:	8121                	srli	a0,a0,0x8
}
ffffffffc02009b6:	8905                	andi	a0,a0,1
ffffffffc02009b8:	8082                	ret

ffffffffc02009ba <print_regs>:
    cprintf("  cause    0x%08x\n", tf->cause);
}

void print_regs(struct pushregs *gpr)
{
    cprintf("  zero     0x%08x\n", gpr->zero);
ffffffffc02009ba:	610c                	ld	a1,0(a0)
{
ffffffffc02009bc:	1141                	addi	sp,sp,-16
ffffffffc02009be:	e022                	sd	s0,0(sp)
ffffffffc02009c0:	842a                	mv	s0,a0
    cprintf("  zero     0x%08x\n", gpr->zero);
ffffffffc02009c2:	00006517          	auipc	a0,0x6
ffffffffc02009c6:	b8e50513          	addi	a0,a0,-1138 # ffffffffc0206550 <commands+0x1f8>
{
ffffffffc02009ca:	e406                	sd	ra,8(sp)
    cprintf("  zero     0x%08x\n", gpr->zero);
ffffffffc02009cc:	fc8ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  ra       0x%08x\n", gpr->ra);
ffffffffc02009d0:	640c                	ld	a1,8(s0)
ffffffffc02009d2:	00006517          	auipc	a0,0x6
ffffffffc02009d6:	b9650513          	addi	a0,a0,-1130 # ffffffffc0206568 <commands+0x210>
ffffffffc02009da:	fbaff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  sp       0x%08x\n", gpr->sp);
ffffffffc02009de:	680c                	ld	a1,16(s0)
ffffffffc02009e0:	00006517          	auipc	a0,0x6
ffffffffc02009e4:	ba050513          	addi	a0,a0,-1120 # ffffffffc0206580 <commands+0x228>
ffffffffc02009e8:	facff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  gp       0x%08x\n", gpr->gp);
ffffffffc02009ec:	6c0c                	ld	a1,24(s0)
ffffffffc02009ee:	00006517          	auipc	a0,0x6
ffffffffc02009f2:	baa50513          	addi	a0,a0,-1110 # ffffffffc0206598 <commands+0x240>
ffffffffc02009f6:	f9eff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  tp       0x%08x\n", gpr->tp);
ffffffffc02009fa:	700c                	ld	a1,32(s0)
ffffffffc02009fc:	00006517          	auipc	a0,0x6
ffffffffc0200a00:	bb450513          	addi	a0,a0,-1100 # ffffffffc02065b0 <commands+0x258>
ffffffffc0200a04:	f90ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  t0       0x%08x\n", gpr->t0);
ffffffffc0200a08:	740c                	ld	a1,40(s0)
ffffffffc0200a0a:	00006517          	auipc	a0,0x6
ffffffffc0200a0e:	bbe50513          	addi	a0,a0,-1090 # ffffffffc02065c8 <commands+0x270>
ffffffffc0200a12:	f82ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  t1       0x%08x\n", gpr->t1);
ffffffffc0200a16:	780c                	ld	a1,48(s0)
ffffffffc0200a18:	00006517          	auipc	a0,0x6
ffffffffc0200a1c:	bc850513          	addi	a0,a0,-1080 # ffffffffc02065e0 <commands+0x288>
ffffffffc0200a20:	f74ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  t2       0x%08x\n", gpr->t2);
ffffffffc0200a24:	7c0c                	ld	a1,56(s0)
ffffffffc0200a26:	00006517          	auipc	a0,0x6
ffffffffc0200a2a:	bd250513          	addi	a0,a0,-1070 # ffffffffc02065f8 <commands+0x2a0>
ffffffffc0200a2e:	f66ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  s0       0x%08x\n", gpr->s0);
ffffffffc0200a32:	602c                	ld	a1,64(s0)
ffffffffc0200a34:	00006517          	auipc	a0,0x6
ffffffffc0200a38:	bdc50513          	addi	a0,a0,-1060 # ffffffffc0206610 <commands+0x2b8>
ffffffffc0200a3c:	f58ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  s1       0x%08x\n", gpr->s1);
ffffffffc0200a40:	642c                	ld	a1,72(s0)
ffffffffc0200a42:	00006517          	auipc	a0,0x6
ffffffffc0200a46:	be650513          	addi	a0,a0,-1050 # ffffffffc0206628 <commands+0x2d0>
ffffffffc0200a4a:	f4aff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  a0       0x%08x\n", gpr->a0);
ffffffffc0200a4e:	682c                	ld	a1,80(s0)
ffffffffc0200a50:	00006517          	auipc	a0,0x6
ffffffffc0200a54:	bf050513          	addi	a0,a0,-1040 # ffffffffc0206640 <commands+0x2e8>
ffffffffc0200a58:	f3cff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  a1       0x%08x\n", gpr->a1);
ffffffffc0200a5c:	6c2c                	ld	a1,88(s0)
ffffffffc0200a5e:	00006517          	auipc	a0,0x6
ffffffffc0200a62:	bfa50513          	addi	a0,a0,-1030 # ffffffffc0206658 <commands+0x300>
ffffffffc0200a66:	f2eff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  a2       0x%08x\n", gpr->a2);
ffffffffc0200a6a:	702c                	ld	a1,96(s0)
ffffffffc0200a6c:	00006517          	auipc	a0,0x6
ffffffffc0200a70:	c0450513          	addi	a0,a0,-1020 # ffffffffc0206670 <commands+0x318>
ffffffffc0200a74:	f20ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  a3       0x%08x\n", gpr->a3);
ffffffffc0200a78:	742c                	ld	a1,104(s0)
ffffffffc0200a7a:	00006517          	auipc	a0,0x6
ffffffffc0200a7e:	c0e50513          	addi	a0,a0,-1010 # ffffffffc0206688 <commands+0x330>
ffffffffc0200a82:	f12ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  a4       0x%08x\n", gpr->a4);
ffffffffc0200a86:	782c                	ld	a1,112(s0)
ffffffffc0200a88:	00006517          	auipc	a0,0x6
ffffffffc0200a8c:	c1850513          	addi	a0,a0,-1000 # ffffffffc02066a0 <commands+0x348>
ffffffffc0200a90:	f04ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  a5       0x%08x\n", gpr->a5);
ffffffffc0200a94:	7c2c                	ld	a1,120(s0)
ffffffffc0200a96:	00006517          	auipc	a0,0x6
ffffffffc0200a9a:	c2250513          	addi	a0,a0,-990 # ffffffffc02066b8 <commands+0x360>
ffffffffc0200a9e:	ef6ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  a6       0x%08x\n", gpr->a6);
ffffffffc0200aa2:	604c                	ld	a1,128(s0)
ffffffffc0200aa4:	00006517          	auipc	a0,0x6
ffffffffc0200aa8:	c2c50513          	addi	a0,a0,-980 # ffffffffc02066d0 <commands+0x378>
ffffffffc0200aac:	ee8ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  a7       0x%08x\n", gpr->a7);
ffffffffc0200ab0:	644c                	ld	a1,136(s0)
ffffffffc0200ab2:	00006517          	auipc	a0,0x6
ffffffffc0200ab6:	c3650513          	addi	a0,a0,-970 # ffffffffc02066e8 <commands+0x390>
ffffffffc0200aba:	edaff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  s2       0x%08x\n", gpr->s2);
ffffffffc0200abe:	684c                	ld	a1,144(s0)
ffffffffc0200ac0:	00006517          	auipc	a0,0x6
ffffffffc0200ac4:	c4050513          	addi	a0,a0,-960 # ffffffffc0206700 <commands+0x3a8>
ffffffffc0200ac8:	eccff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  s3       0x%08x\n", gpr->s3);
ffffffffc0200acc:	6c4c                	ld	a1,152(s0)
ffffffffc0200ace:	00006517          	auipc	a0,0x6
ffffffffc0200ad2:	c4a50513          	addi	a0,a0,-950 # ffffffffc0206718 <commands+0x3c0>
ffffffffc0200ad6:	ebeff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  s4       0x%08x\n", gpr->s4);
ffffffffc0200ada:	704c                	ld	a1,160(s0)
ffffffffc0200adc:	00006517          	auipc	a0,0x6
ffffffffc0200ae0:	c5450513          	addi	a0,a0,-940 # ffffffffc0206730 <commands+0x3d8>
ffffffffc0200ae4:	eb0ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  s5       0x%08x\n", gpr->s5);
ffffffffc0200ae8:	744c                	ld	a1,168(s0)
ffffffffc0200aea:	00006517          	auipc	a0,0x6
ffffffffc0200aee:	c5e50513          	addi	a0,a0,-930 # ffffffffc0206748 <commands+0x3f0>
ffffffffc0200af2:	ea2ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  s6       0x%08x\n", gpr->s6);
ffffffffc0200af6:	784c                	ld	a1,176(s0)
ffffffffc0200af8:	00006517          	auipc	a0,0x6
ffffffffc0200afc:	c6850513          	addi	a0,a0,-920 # ffffffffc0206760 <commands+0x408>
ffffffffc0200b00:	e94ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  s7       0x%08x\n", gpr->s7);
ffffffffc0200b04:	7c4c                	ld	a1,184(s0)
ffffffffc0200b06:	00006517          	auipc	a0,0x6
ffffffffc0200b0a:	c7250513          	addi	a0,a0,-910 # ffffffffc0206778 <commands+0x420>
ffffffffc0200b0e:	e86ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  s8       0x%08x\n", gpr->s8);
ffffffffc0200b12:	606c                	ld	a1,192(s0)
ffffffffc0200b14:	00006517          	auipc	a0,0x6
ffffffffc0200b18:	c7c50513          	addi	a0,a0,-900 # ffffffffc0206790 <commands+0x438>
ffffffffc0200b1c:	e78ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  s9       0x%08x\n", gpr->s9);
ffffffffc0200b20:	646c                	ld	a1,200(s0)
ffffffffc0200b22:	00006517          	auipc	a0,0x6
ffffffffc0200b26:	c8650513          	addi	a0,a0,-890 # ffffffffc02067a8 <commands+0x450>
ffffffffc0200b2a:	e6aff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  s10      0x%08x\n", gpr->s10);
ffffffffc0200b2e:	686c                	ld	a1,208(s0)
ffffffffc0200b30:	00006517          	auipc	a0,0x6
ffffffffc0200b34:	c9050513          	addi	a0,a0,-880 # ffffffffc02067c0 <commands+0x468>
ffffffffc0200b38:	e5cff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  s11      0x%08x\n", gpr->s11);
ffffffffc0200b3c:	6c6c                	ld	a1,216(s0)
ffffffffc0200b3e:	00006517          	auipc	a0,0x6
ffffffffc0200b42:	c9a50513          	addi	a0,a0,-870 # ffffffffc02067d8 <commands+0x480>
ffffffffc0200b46:	e4eff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  t3       0x%08x\n", gpr->t3);
ffffffffc0200b4a:	706c                	ld	a1,224(s0)
ffffffffc0200b4c:	00006517          	auipc	a0,0x6
ffffffffc0200b50:	ca450513          	addi	a0,a0,-860 # ffffffffc02067f0 <commands+0x498>
ffffffffc0200b54:	e40ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  t4       0x%08x\n", gpr->t4);
ffffffffc0200b58:	746c                	ld	a1,232(s0)
ffffffffc0200b5a:	00006517          	auipc	a0,0x6
ffffffffc0200b5e:	cae50513          	addi	a0,a0,-850 # ffffffffc0206808 <commands+0x4b0>
ffffffffc0200b62:	e32ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  t5       0x%08x\n", gpr->t5);
ffffffffc0200b66:	786c                	ld	a1,240(s0)
ffffffffc0200b68:	00006517          	auipc	a0,0x6
ffffffffc0200b6c:	cb850513          	addi	a0,a0,-840 # ffffffffc0206820 <commands+0x4c8>
ffffffffc0200b70:	e24ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  t6       0x%08x\n", gpr->t6);
ffffffffc0200b74:	7c6c                	ld	a1,248(s0)
}
ffffffffc0200b76:	6402                	ld	s0,0(sp)
ffffffffc0200b78:	60a2                	ld	ra,8(sp)
    cprintf("  t6       0x%08x\n", gpr->t6);
ffffffffc0200b7a:	00006517          	auipc	a0,0x6
ffffffffc0200b7e:	cbe50513          	addi	a0,a0,-834 # ffffffffc0206838 <commands+0x4e0>
}
ffffffffc0200b82:	0141                	addi	sp,sp,16
    cprintf("  t6       0x%08x\n", gpr->t6);
ffffffffc0200b84:	e10ff06f          	j	ffffffffc0200194 <cprintf>

ffffffffc0200b88 <print_trapframe>:
{
ffffffffc0200b88:	1141                	addi	sp,sp,-16
ffffffffc0200b8a:	e022                	sd	s0,0(sp)
    cprintf("trapframe at %p\n", tf);
ffffffffc0200b8c:	85aa                	mv	a1,a0
{
ffffffffc0200b8e:	842a                	mv	s0,a0
    cprintf("trapframe at %p\n", tf);
ffffffffc0200b90:	00006517          	auipc	a0,0x6
ffffffffc0200b94:	cc050513          	addi	a0,a0,-832 # ffffffffc0206850 <commands+0x4f8>
{
ffffffffc0200b98:	e406                	sd	ra,8(sp)
    cprintf("trapframe at %p\n", tf);
ffffffffc0200b9a:	dfaff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    print_regs(&tf->gpr);
ffffffffc0200b9e:	8522                	mv	a0,s0
ffffffffc0200ba0:	e1bff0ef          	jal	ra,ffffffffc02009ba <print_regs>
    cprintf("  status   0x%08x\n", tf->status);
ffffffffc0200ba4:	10043583          	ld	a1,256(s0)
ffffffffc0200ba8:	00006517          	auipc	a0,0x6
ffffffffc0200bac:	cc050513          	addi	a0,a0,-832 # ffffffffc0206868 <commands+0x510>
ffffffffc0200bb0:	de4ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  epc      0x%08x\n", tf->epc);
ffffffffc0200bb4:	10843583          	ld	a1,264(s0)
ffffffffc0200bb8:	00006517          	auipc	a0,0x6
ffffffffc0200bbc:	cc850513          	addi	a0,a0,-824 # ffffffffc0206880 <commands+0x528>
ffffffffc0200bc0:	dd4ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  tval 0x%08x\n", tf->tval);
ffffffffc0200bc4:	11043583          	ld	a1,272(s0)
ffffffffc0200bc8:	00006517          	auipc	a0,0x6
ffffffffc0200bcc:	cd050513          	addi	a0,a0,-816 # ffffffffc0206898 <commands+0x540>
ffffffffc0200bd0:	dc4ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  cause    0x%08x\n", tf->cause);
ffffffffc0200bd4:	11843583          	ld	a1,280(s0)
}
ffffffffc0200bd8:	6402                	ld	s0,0(sp)
ffffffffc0200bda:	60a2                	ld	ra,8(sp)
    cprintf("  cause    0x%08x\n", tf->cause);
ffffffffc0200bdc:	00006517          	auipc	a0,0x6
ffffffffc0200be0:	ccc50513          	addi	a0,a0,-820 # ffffffffc02068a8 <commands+0x550>
}
ffffffffc0200be4:	0141                	addi	sp,sp,16
    cprintf("  cause    0x%08x\n", tf->cause);
ffffffffc0200be6:	daeff06f          	j	ffffffffc0200194 <cprintf>

ffffffffc0200bea <interrupt_handler>:

//lab3 请补充你在lab3中的代码 2513447
//lab3 function2 2513907、2513447
void interrupt_handler(struct trapframe *tf)
{
    uintptr_t cause = tf->cause & ~((uintptr_t)1 << (sizeof(tf->cause) * 8 - 1));
ffffffffc0200bea:	11853683          	ld	a3,280(a0)
{
ffffffffc0200bee:	1101                	addi	sp,sp,-32
ffffffffc0200bf0:	e822                	sd	s0,16(sp)
    uintptr_t cause = tf->cause & ~((uintptr_t)1 << (sizeof(tf->cause) * 8 - 1));
ffffffffc0200bf2:	0686                	slli	a3,a3,0x1
{
ffffffffc0200bf4:	ec06                	sd	ra,24(sp)
    switch (cause)
ffffffffc0200bf6:	4405                	li	s0,1
    uintptr_t cause = tf->cause & ~((uintptr_t)1 << (sizeof(tf->cause) * 8 - 1));
ffffffffc0200bf8:	8285                	srli	a3,a3,0x1
    switch (cause)
ffffffffc0200bfa:	02868863          	beq	a3,s0,ffffffffc0200c2a <interrupt_handler+0x40>
ffffffffc0200bfe:	4795                	li	a5,5
ffffffffc0200c00:	04f69d63          	bne	a3,a5,ffffffffc0200c5a <interrupt_handler+0x70>
    {
    case IRQ_S_TIMER:
        clock_set_next_event();
ffffffffc0200c04:	92fff0ef          	jal	ra,ffffffffc0200532 <clock_set_next_event>
        ticks++;
ffffffffc0200c08:	000b2797          	auipc	a5,0xb2
ffffffffc0200c0c:	a3878793          	addi	a5,a5,-1480 # ffffffffc02b2640 <ticks>
ffffffffc0200c10:	6398                	ld	a4,0(a5)
ffffffffc0200c12:	0705                	addi	a4,a4,1
ffffffffc0200c14:	e398                	sd	a4,0(a5)
        if (ticks % TICK_NUM == 0)
ffffffffc0200c16:	639c                	ld	a5,0(a5)
ffffffffc0200c18:	06400713          	li	a4,100
ffffffffc0200c1c:	02e7f7b3          	remu	a5,a5,a4
ffffffffc0200c20:	cb99                	beqz	a5,ffffffffc0200c36 <interrupt_handler+0x4c>
        break;
    default:
        print_trapframe(tf);
        panic("unhandled interrupt: %lu", (unsigned long)cause);
    }
}
ffffffffc0200c22:	60e2                	ld	ra,24(sp)
ffffffffc0200c24:	6442                	ld	s0,16(sp)
ffffffffc0200c26:	6105                	addi	sp,sp,32
ffffffffc0200c28:	8082                	ret
        clear_csr(sip, MIP_SSIP);
ffffffffc0200c2a:	144177f3          	csrrci	a5,sip,2
}
ffffffffc0200c2e:	60e2                	ld	ra,24(sp)
ffffffffc0200c30:	6442                	ld	s0,16(sp)
ffffffffc0200c32:	6105                	addi	sp,sp,32
ffffffffc0200c34:	8082                	ret
    cprintf("%d ticks\n", TICK_NUM);
ffffffffc0200c36:	06400593          	li	a1,100
ffffffffc0200c3a:	00006517          	auipc	a0,0x6
ffffffffc0200c3e:	c8650513          	addi	a0,a0,-890 # ffffffffc02068c0 <commands+0x568>
ffffffffc0200c42:	d52ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
            if (current != NULL)
ffffffffc0200c46:	000b2797          	auipc	a5,0xb2
ffffffffc0200c4a:	a527b783          	ld	a5,-1454(a5) # ffffffffc02b2698 <current>
ffffffffc0200c4e:	dbf1                	beqz	a5,ffffffffc0200c22 <interrupt_handler+0x38>
}
ffffffffc0200c50:	60e2                	ld	ra,24(sp)
                current->need_resched = 1;
ffffffffc0200c52:	ef80                	sd	s0,24(a5)
}
ffffffffc0200c54:	6442                	ld	s0,16(sp)
ffffffffc0200c56:	6105                	addi	sp,sp,32
ffffffffc0200c58:	8082                	ret
ffffffffc0200c5a:	e436                	sd	a3,8(sp)
        print_trapframe(tf);
ffffffffc0200c5c:	f2dff0ef          	jal	ra,ffffffffc0200b88 <print_trapframe>
        panic("unhandled interrupt: %lu", (unsigned long)cause);
ffffffffc0200c60:	66a2                	ld	a3,8(sp)
ffffffffc0200c62:	00006617          	auipc	a2,0x6
ffffffffc0200c66:	c6e60613          	addi	a2,a2,-914 # ffffffffc02068d0 <commands+0x578>
ffffffffc0200c6a:	07700593          	li	a1,119
ffffffffc0200c6e:	00006517          	auipc	a0,0x6
ffffffffc0200c72:	c8250513          	addi	a0,a0,-894 # ffffffffc02068f0 <commands+0x598>
ffffffffc0200c76:	fd8ff0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc0200c7a <exception_handler>:

//lab5 function1 2513447 update exception_handler
void exception_handler(struct trapframe *tf)
{
    switch (tf->cause)
ffffffffc0200c7a:	11853783          	ld	a5,280(a0)
{
ffffffffc0200c7e:	1101                	addi	sp,sp,-32
ffffffffc0200c80:	e822                	sd	s0,16(sp)
ffffffffc0200c82:	ec06                	sd	ra,24(sp)
ffffffffc0200c84:	e426                	sd	s1,8(sp)
ffffffffc0200c86:	e04a                	sd	s2,0(sp)
    switch (tf->cause)
ffffffffc0200c88:	4721                	li	a4,8
{
ffffffffc0200c8a:	842a                	mv	s0,a0
    switch (tf->cause)
ffffffffc0200c8c:	02e78d63          	beq	a5,a4,ffffffffc0200cc6 <exception_handler+0x4c>
ffffffffc0200c90:	473d                	li	a4,15
ffffffffc0200c92:	08e78a63          	beq	a5,a4,ffffffffc0200d26 <exception_handler+0xac>
ffffffffc0200c96:	470d                	li	a4,3
ffffffffc0200c98:	04e78d63          	beq	a5,a4,ffffffffc0200cf2 <exception_handler+0x78>
    default:
        break;
    }
    // Do not fetch an instruction from an untrusted/possibly unmapped epc.
    // Lab3's skip-and-continue policy is unsafe for a Lab5 user process.
    print_trapframe(tf);
ffffffffc0200c9c:	8522                	mv	a0,s0
ffffffffc0200c9e:	eebff0ef          	jal	ra,ffffffffc0200b88 <print_trapframe>
    return (tf->status & SSTATUS_SPP) != 0;
ffffffffc0200ca2:	10043783          	ld	a5,256(s0)
ffffffffc0200ca6:	1007f793          	andi	a5,a5,256
    if (!trap_in_kernel(tf) && current != NULL)
ffffffffc0200caa:	ebf9                	bnez	a5,ffffffffc0200d80 <exception_handler+0x106>
ffffffffc0200cac:	000b2797          	auipc	a5,0xb2
ffffffffc0200cb0:	9ec7b783          	ld	a5,-1556(a5) # ffffffffc02b2698 <current>
ffffffffc0200cb4:	c7f1                	beqz	a5,ffffffffc0200d80 <exception_handler+0x106>
    {
        do_exit(-E_KILLED);
ffffffffc0200cb6:	555d                	li	a0,-9
        return;
    }
    panic("unrecoverable kernel exception: cause=%lu epc=0x%lx tval=0x%lx",
          (unsigned long)tf->cause, (unsigned long)tf->epc,
          (unsigned long)tf->tval);
}
ffffffffc0200cb8:	6442                	ld	s0,16(sp)
ffffffffc0200cba:	60e2                	ld	ra,24(sp)
ffffffffc0200cbc:	64a2                	ld	s1,8(sp)
ffffffffc0200cbe:	6902                	ld	s2,0(sp)
ffffffffc0200cc0:	6105                	addi	sp,sp,32
        do_exit(-E_KILLED);
ffffffffc0200cc2:	41b0306f          	j	ffffffffc02048dc <do_exit>
    return (tf->status & SSTATUS_SPP) != 0;
ffffffffc0200cc6:	10053783          	ld	a5,256(a0)
ffffffffc0200cca:	1007f793          	andi	a5,a5,256
        if (!trap_in_kernel(tf) && current != NULL)
ffffffffc0200cce:	f7f9                	bnez	a5,ffffffffc0200c9c <exception_handler+0x22>
ffffffffc0200cd0:	000b2797          	auipc	a5,0xb2
ffffffffc0200cd4:	9c87b783          	ld	a5,-1592(a5) # ffffffffc02b2698 <current>
ffffffffc0200cd8:	d3f1                	beqz	a5,ffffffffc0200c9c <exception_handler+0x22>
            tf->epc += 4;
ffffffffc0200cda:	10853783          	ld	a5,264(a0)
ffffffffc0200cde:	0791                	addi	a5,a5,4
            tf->epc += 4;
ffffffffc0200ce0:	10f43423          	sd	a5,264(s0)
}
ffffffffc0200ce4:	6442                	ld	s0,16(sp)
ffffffffc0200ce6:	60e2                	ld	ra,24(sp)
ffffffffc0200ce8:	64a2                	ld	s1,8(sp)
ffffffffc0200cea:	6902                	ld	s2,0(sp)
ffffffffc0200cec:	6105                	addi	sp,sp,32
            syscall();
ffffffffc0200cee:	6df0406f          	j	ffffffffc0205bcc <syscall>
    return (tf->status & SSTATUS_SPP) != 0;
ffffffffc0200cf2:	10053783          	ld	a5,256(a0)
ffffffffc0200cf6:	1007f793          	andi	a5,a5,256
        if (trap_in_kernel(tf) && current != NULL && current->mm == NULL &&
ffffffffc0200cfa:	d3cd                	beqz	a5,ffffffffc0200c9c <exception_handler+0x22>
ffffffffc0200cfc:	000b2797          	auipc	a5,0xb2
ffffffffc0200d00:	99c7b783          	ld	a5,-1636(a5) # ffffffffc02b2698 <current>
ffffffffc0200d04:	dfc1                	beqz	a5,ffffffffc0200c9c <exception_handler+0x22>
ffffffffc0200d06:	779c                	ld	a5,40(a5)
ffffffffc0200d08:	fbd1                	bnez	a5,ffffffffc0200c9c <exception_handler+0x22>
ffffffffc0200d0a:	00000793          	li	a5,0
ffffffffc0200d0e:	d7d9                	beqz	a5,ffffffffc0200c9c <exception_handler+0x22>
            tf->epc == (uintptr_t)kernel_execve_trap && tf->gpr.a0 == SYS_exec)
ffffffffc0200d10:	10853703          	ld	a4,264(a0)
            kernel_execve_trap != NULL &&
ffffffffc0200d14:	f8f714e3          	bne	a4,a5,ffffffffc0200c9c <exception_handler+0x22>
            tf->epc == (uintptr_t)kernel_execve_trap && tf->gpr.a0 == SYS_exec)
ffffffffc0200d18:	6938                	ld	a4,80(a0)
ffffffffc0200d1a:	4791                	li	a5,4
ffffffffc0200d1c:	f8f710e3          	bne	a4,a5,ffffffffc0200c9c <exception_handler+0x22>
            tf->epc += 4;
ffffffffc0200d20:	00400793          	li	a5,4
ffffffffc0200d24:	bf75                	j	ffffffffc0200ce0 <exception_handler+0x66>
    return (tf->status & SSTATUS_SPP) != 0;
ffffffffc0200d26:	10053783          	ld	a5,256(a0)
ffffffffc0200d2a:	1007f793          	andi	a5,a5,256
        if (!trap_in_kernel(tf) && current != NULL && current->mm != NULL)
ffffffffc0200d2e:	f7bd                	bnez	a5,ffffffffc0200c9c <exception_handler+0x22>
ffffffffc0200d30:	000b2497          	auipc	s1,0xb2
ffffffffc0200d34:	96848493          	addi	s1,s1,-1688 # ffffffffc02b2698 <current>
ffffffffc0200d38:	609c                	ld	a5,0(s1)
ffffffffc0200d3a:	d3ad                	beqz	a5,ffffffffc0200c9c <exception_handler+0x22>
ffffffffc0200d3c:	7788                	ld	a0,40(a5)
ffffffffc0200d3e:	dd39                	beqz	a0,ffffffffc0200c9c <exception_handler+0x22>
            int ret = cow_handle_fault(current->mm, tf->tval);
ffffffffc0200d40:	11043583          	ld	a1,272(s0)
ffffffffc0200d44:	4a2030ef          	jal	ra,ffffffffc02041e6 <cow_handle_fault>
ffffffffc0200d48:	892a                	mv	s2,a0
            if (ret == 0)
ffffffffc0200d4a:	e519                	bnez	a0,ffffffffc0200d58 <exception_handler+0xde>
}
ffffffffc0200d4c:	60e2                	ld	ra,24(sp)
ffffffffc0200d4e:	6442                	ld	s0,16(sp)
ffffffffc0200d50:	64a2                	ld	s1,8(sp)
ffffffffc0200d52:	6902                	ld	s2,0(sp)
ffffffffc0200d54:	6105                	addi	sp,sp,32
ffffffffc0200d56:	8082                	ret
            cprintf("COW/store fault: pid=%d addr=0x%lx error=%d\n",
ffffffffc0200d58:	609c                	ld	a5,0(s1)
ffffffffc0200d5a:	11043603          	ld	a2,272(s0)
ffffffffc0200d5e:	86aa                	mv	a3,a0
ffffffffc0200d60:	43cc                	lw	a1,4(a5)
ffffffffc0200d62:	00006517          	auipc	a0,0x6
ffffffffc0200d66:	ba650513          	addi	a0,a0,-1114 # ffffffffc0206908 <commands+0x5b0>
ffffffffc0200d6a:	c2aff0ef          	jal	ra,ffffffffc0200194 <cprintf>
            print_trapframe(tf);
ffffffffc0200d6e:	8522                	mv	a0,s0
ffffffffc0200d70:	e19ff0ef          	jal	ra,ffffffffc0200b88 <print_trapframe>
            do_exit(ret == -E_NO_MEM ? -E_NO_MEM : -E_KILLED);
ffffffffc0200d74:	57f1                	li	a5,-4
ffffffffc0200d76:	00f90363          	beq	s2,a5,ffffffffc0200d7c <exception_handler+0x102>
ffffffffc0200d7a:	595d                	li	s2,-9
ffffffffc0200d7c:	854a                	mv	a0,s2
ffffffffc0200d7e:	bf2d                	j	ffffffffc0200cb8 <exception_handler+0x3e>
    panic("unrecoverable kernel exception: cause=%lu epc=0x%lx tval=0x%lx",
ffffffffc0200d80:	11043783          	ld	a5,272(s0)
ffffffffc0200d84:	10843703          	ld	a4,264(s0)
ffffffffc0200d88:	11843683          	ld	a3,280(s0)
ffffffffc0200d8c:	00006617          	auipc	a2,0x6
ffffffffc0200d90:	bac60613          	addi	a2,a2,-1108 # ffffffffc0206938 <commands+0x5e0>
ffffffffc0200d94:	0ae00593          	li	a1,174
ffffffffc0200d98:	00006517          	auipc	a0,0x6
ffffffffc0200d9c:	b5850513          	addi	a0,a0,-1192 # ffffffffc02068f0 <commands+0x598>
ffffffffc0200da0:	eaeff0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc0200da4 <trap>:
 * trap - handles or dispatches an exception/interrupt. if and when trap() returns,
 * the code in kern/trap/trapentry.S restores the old CPU state saved in the
 * trapframe and then uses the iret instruction to return from the exception.
 * */
void trap(struct trapframe *tf)
{
ffffffffc0200da4:	1101                	addi	sp,sp,-32
ffffffffc0200da6:	e822                	sd	s0,16(sp)
    // dispatch based on what type of trap occurred
    //    cputs("some trap");
    if (current == NULL)
ffffffffc0200da8:	000b2417          	auipc	s0,0xb2
ffffffffc0200dac:	8f040413          	addi	s0,s0,-1808 # ffffffffc02b2698 <current>
ffffffffc0200db0:	6018                	ld	a4,0(s0)
{
ffffffffc0200db2:	ec06                	sd	ra,24(sp)
ffffffffc0200db4:	e426                	sd	s1,8(sp)
ffffffffc0200db6:	e04a                	sd	s2,0(sp)
    if ((intptr_t)tf->cause < 0)
ffffffffc0200db8:	11853683          	ld	a3,280(a0)
    if (current == NULL)
ffffffffc0200dbc:	cf1d                	beqz	a4,ffffffffc0200dfa <trap+0x56>
    return (tf->status & SSTATUS_SPP) != 0;
ffffffffc0200dbe:	10053483          	ld	s1,256(a0)
    {
        trap_dispatch(tf);
    }
    else
    {
        struct trapframe *otf = current->tf;
ffffffffc0200dc2:	0a073903          	ld	s2,160(a4)
        current->tf = tf;
ffffffffc0200dc6:	f348                	sd	a0,160(a4)
    return (tf->status & SSTATUS_SPP) != 0;
ffffffffc0200dc8:	1004f493          	andi	s1,s1,256
    if ((intptr_t)tf->cause < 0)
ffffffffc0200dcc:	0206c463          	bltz	a3,ffffffffc0200df4 <trap+0x50>
        exception_handler(tf);
ffffffffc0200dd0:	eabff0ef          	jal	ra,ffffffffc0200c7a <exception_handler>

        bool in_kernel = trap_in_kernel(tf);

        trap_dispatch(tf);

        current->tf = otf;
ffffffffc0200dd4:	601c                	ld	a5,0(s0)
ffffffffc0200dd6:	0b27b023          	sd	s2,160(a5)
        if (!in_kernel)
ffffffffc0200dda:	e499                	bnez	s1,ffffffffc0200de8 <trap+0x44>
        {
            if (current->flags & PF_EXITING)
ffffffffc0200ddc:	0b07a703          	lw	a4,176(a5)
ffffffffc0200de0:	8b05                	andi	a4,a4,1
ffffffffc0200de2:	e329                	bnez	a4,ffffffffc0200e24 <trap+0x80>
            {
                do_exit(-E_KILLED);
            }
            if (current->need_resched)
ffffffffc0200de4:	6f9c                	ld	a5,24(a5)
ffffffffc0200de6:	eb85                	bnez	a5,ffffffffc0200e16 <trap+0x72>
            {
                schedule();
            }
        }
    }
}
ffffffffc0200de8:	60e2                	ld	ra,24(sp)
ffffffffc0200dea:	6442                	ld	s0,16(sp)
ffffffffc0200dec:	64a2                	ld	s1,8(sp)
ffffffffc0200dee:	6902                	ld	s2,0(sp)
ffffffffc0200df0:	6105                	addi	sp,sp,32
ffffffffc0200df2:	8082                	ret
        interrupt_handler(tf);
ffffffffc0200df4:	df7ff0ef          	jal	ra,ffffffffc0200bea <interrupt_handler>
ffffffffc0200df8:	bff1                	j	ffffffffc0200dd4 <trap+0x30>
    if ((intptr_t)tf->cause < 0)
ffffffffc0200dfa:	0006c863          	bltz	a3,ffffffffc0200e0a <trap+0x66>
}
ffffffffc0200dfe:	6442                	ld	s0,16(sp)
ffffffffc0200e00:	60e2                	ld	ra,24(sp)
ffffffffc0200e02:	64a2                	ld	s1,8(sp)
ffffffffc0200e04:	6902                	ld	s2,0(sp)
ffffffffc0200e06:	6105                	addi	sp,sp,32
        exception_handler(tf);
ffffffffc0200e08:	bd8d                	j	ffffffffc0200c7a <exception_handler>
}
ffffffffc0200e0a:	6442                	ld	s0,16(sp)
ffffffffc0200e0c:	60e2                	ld	ra,24(sp)
ffffffffc0200e0e:	64a2                	ld	s1,8(sp)
ffffffffc0200e10:	6902                	ld	s2,0(sp)
ffffffffc0200e12:	6105                	addi	sp,sp,32
        interrupt_handler(tf);
ffffffffc0200e14:	bbd9                	j	ffffffffc0200bea <interrupt_handler>
}
ffffffffc0200e16:	6442                	ld	s0,16(sp)
ffffffffc0200e18:	60e2                	ld	ra,24(sp)
ffffffffc0200e1a:	64a2                	ld	s1,8(sp)
ffffffffc0200e1c:	6902                	ld	s2,0(sp)
ffffffffc0200e1e:	6105                	addi	sp,sp,32
                schedule();
ffffffffc0200e20:	3890406f          	j	ffffffffc02059a8 <schedule>
                do_exit(-E_KILLED);
ffffffffc0200e24:	555d                	li	a0,-9
ffffffffc0200e26:	2b7030ef          	jal	ra,ffffffffc02048dc <do_exit>
            if (current->need_resched)
ffffffffc0200e2a:	601c                	ld	a5,0(s0)
ffffffffc0200e2c:	bf65                	j	ffffffffc0200de4 <trap+0x40>
	...

ffffffffc0200e30 <__alltraps>:
    LOAD x2, 2*REGBYTES(sp)
    .endm

    .globl __alltraps
__alltraps:
    SAVE_ALL
ffffffffc0200e30:	14011173          	csrrw	sp,sscratch,sp
ffffffffc0200e34:	00011463          	bnez	sp,ffffffffc0200e3c <__alltraps+0xc>
ffffffffc0200e38:	14002173          	csrr	sp,sscratch
ffffffffc0200e3c:	712d                	addi	sp,sp,-288
ffffffffc0200e3e:	e002                	sd	zero,0(sp)
ffffffffc0200e40:	e406                	sd	ra,8(sp)
ffffffffc0200e42:	ec0e                	sd	gp,24(sp)
ffffffffc0200e44:	f012                	sd	tp,32(sp)
ffffffffc0200e46:	f416                	sd	t0,40(sp)
ffffffffc0200e48:	f81a                	sd	t1,48(sp)
ffffffffc0200e4a:	fc1e                	sd	t2,56(sp)
ffffffffc0200e4c:	e0a2                	sd	s0,64(sp)
ffffffffc0200e4e:	e4a6                	sd	s1,72(sp)
ffffffffc0200e50:	e8aa                	sd	a0,80(sp)
ffffffffc0200e52:	ecae                	sd	a1,88(sp)
ffffffffc0200e54:	f0b2                	sd	a2,96(sp)
ffffffffc0200e56:	f4b6                	sd	a3,104(sp)
ffffffffc0200e58:	f8ba                	sd	a4,112(sp)
ffffffffc0200e5a:	fcbe                	sd	a5,120(sp)
ffffffffc0200e5c:	e142                	sd	a6,128(sp)
ffffffffc0200e5e:	e546                	sd	a7,136(sp)
ffffffffc0200e60:	e94a                	sd	s2,144(sp)
ffffffffc0200e62:	ed4e                	sd	s3,152(sp)
ffffffffc0200e64:	f152                	sd	s4,160(sp)
ffffffffc0200e66:	f556                	sd	s5,168(sp)
ffffffffc0200e68:	f95a                	sd	s6,176(sp)
ffffffffc0200e6a:	fd5e                	sd	s7,184(sp)
ffffffffc0200e6c:	e1e2                	sd	s8,192(sp)
ffffffffc0200e6e:	e5e6                	sd	s9,200(sp)
ffffffffc0200e70:	e9ea                	sd	s10,208(sp)
ffffffffc0200e72:	edee                	sd	s11,216(sp)
ffffffffc0200e74:	f1f2                	sd	t3,224(sp)
ffffffffc0200e76:	f5f6                	sd	t4,232(sp)
ffffffffc0200e78:	f9fa                	sd	t5,240(sp)
ffffffffc0200e7a:	fdfe                	sd	t6,248(sp)
ffffffffc0200e7c:	14001473          	csrrw	s0,sscratch,zero
ffffffffc0200e80:	100024f3          	csrr	s1,sstatus
ffffffffc0200e84:	14102973          	csrr	s2,sepc
ffffffffc0200e88:	143029f3          	csrr	s3,stval
ffffffffc0200e8c:	14202a73          	csrr	s4,scause
ffffffffc0200e90:	e822                	sd	s0,16(sp)
ffffffffc0200e92:	e226                	sd	s1,256(sp)
ffffffffc0200e94:	e64a                	sd	s2,264(sp)
ffffffffc0200e96:	ea4e                	sd	s3,272(sp)
ffffffffc0200e98:	ee52                	sd	s4,280(sp)

    #lab3:填写你在lab3中实现的代码 2513447
    move a0, sp
ffffffffc0200e9a:	850a                	mv	a0,sp
    jal trap
ffffffffc0200e9c:	f09ff0ef          	jal	ra,ffffffffc0200da4 <trap>

ffffffffc0200ea0 <__trapret>:
    # sp should be the same as before "jal trap"

    .globl __trapret
__trapret:
    RESTORE_ALL
ffffffffc0200ea0:	6492                	ld	s1,256(sp)
ffffffffc0200ea2:	6932                	ld	s2,264(sp)
ffffffffc0200ea4:	10049073          	csrw	sstatus,s1
ffffffffc0200ea8:	14191073          	csrw	sepc,s2
ffffffffc0200eac:	14001073          	csrw	sscratch,zero
ffffffffc0200eb0:	1004f413          	andi	s0,s1,256
ffffffffc0200eb4:	e401                	bnez	s0,ffffffffc0200ebc <__trapret+0x1c>
ffffffffc0200eb6:	1200                	addi	s0,sp,288
ffffffffc0200eb8:	14041073          	csrw	sscratch,s0
ffffffffc0200ebc:	60a2                	ld	ra,8(sp)
ffffffffc0200ebe:	61e2                	ld	gp,24(sp)
ffffffffc0200ec0:	7202                	ld	tp,32(sp)
ffffffffc0200ec2:	72a2                	ld	t0,40(sp)
ffffffffc0200ec4:	7342                	ld	t1,48(sp)
ffffffffc0200ec6:	73e2                	ld	t2,56(sp)
ffffffffc0200ec8:	6406                	ld	s0,64(sp)
ffffffffc0200eca:	64a6                	ld	s1,72(sp)
ffffffffc0200ecc:	6546                	ld	a0,80(sp)
ffffffffc0200ece:	65e6                	ld	a1,88(sp)
ffffffffc0200ed0:	7606                	ld	a2,96(sp)
ffffffffc0200ed2:	76a6                	ld	a3,104(sp)
ffffffffc0200ed4:	7746                	ld	a4,112(sp)
ffffffffc0200ed6:	77e6                	ld	a5,120(sp)
ffffffffc0200ed8:	680a                	ld	a6,128(sp)
ffffffffc0200eda:	68aa                	ld	a7,136(sp)
ffffffffc0200edc:	694a                	ld	s2,144(sp)
ffffffffc0200ede:	69ea                	ld	s3,152(sp)
ffffffffc0200ee0:	7a0a                	ld	s4,160(sp)
ffffffffc0200ee2:	7aaa                	ld	s5,168(sp)
ffffffffc0200ee4:	7b4a                	ld	s6,176(sp)
ffffffffc0200ee6:	7bea                	ld	s7,184(sp)
ffffffffc0200ee8:	6c0e                	ld	s8,192(sp)
ffffffffc0200eea:	6cae                	ld	s9,200(sp)
ffffffffc0200eec:	6d4e                	ld	s10,208(sp)
ffffffffc0200eee:	6dee                	ld	s11,216(sp)
ffffffffc0200ef0:	7e0e                	ld	t3,224(sp)
ffffffffc0200ef2:	7eae                	ld	t4,232(sp)
ffffffffc0200ef4:	7f4e                	ld	t5,240(sp)
ffffffffc0200ef6:	7fee                	ld	t6,248(sp)
ffffffffc0200ef8:	6142                	ld	sp,16(sp)
    # return from supervisor call
    sret
ffffffffc0200efa:	10200073          	sret

ffffffffc0200efe <forkrets>:
 
    .globl forkrets
forkrets:
    # set stack to this new process's trapframe
    move sp, a0
ffffffffc0200efe:	812a                	mv	sp,a0
    j __trapret
ffffffffc0200f00:	b745                	j	ffffffffc0200ea0 <__trapret>

ffffffffc0200f02 <cow_share_page>:
           (*ptep & (PTE_R | PTE_X)) != 0 &&
           (!(*ptep & PTE_W) || (*ptep & PTE_R));
}

int cow_share_page(pde_t *to, pde_t *from, uintptr_t addr)
{
ffffffffc0200f02:	7139                	addi	sp,sp,-64
ffffffffc0200f04:	f426                	sd	s1,40(sp)
    addr = ROUNDDOWN(addr, PGSIZE);
ffffffffc0200f06:	77fd                	lui	a5,0xfffff
{
ffffffffc0200f08:	fc06                	sd	ra,56(sp)
ffffffffc0200f0a:	f822                	sd	s0,48(sp)
ffffffffc0200f0c:	f04a                	sd	s2,32(sp)
ffffffffc0200f0e:	ec4e                	sd	s3,24(sp)
ffffffffc0200f10:	e852                	sd	s4,16(sp)
ffffffffc0200f12:	e456                	sd	s5,8(sp)
    addr = ROUNDDOWN(addr, PGSIZE);
ffffffffc0200f14:	00f674b3          	and	s1,a2,a5
    if (to == NULL || from == NULL || to == from ||
ffffffffc0200f18:	c929                	beqz	a0,ffffffffc0200f6a <cow_share_page+0x68>
ffffffffc0200f1a:	842e                	mv	s0,a1
ffffffffc0200f1c:	c5b9                	beqz	a1,ffffffffc0200f6a <cow_share_page+0x68>
ffffffffc0200f1e:	8aaa                	mv	s5,a0
ffffffffc0200f20:	04b50563          	beq	a0,a1,ffffffffc0200f6a <cow_share_page+0x68>
        !USER_ACCESS(addr, addr + PGSIZE))
ffffffffc0200f24:	ffe007b7          	lui	a5,0xffe00
ffffffffc0200f28:	97a6                	add	a5,a5,s1
    if (to == NULL || from == NULL || to == from ||
ffffffffc0200f2a:	7fdff737          	lui	a4,0x7fdff
ffffffffc0200f2e:	02f76e63          	bltu	a4,a5,ffffffffc0200f6a <cow_share_page+0x68>
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0200f32:	100027f3          	csrr	a5,sstatus
ffffffffc0200f36:	8b89                	andi	a5,a5,2
ffffffffc0200f38:	e3f1                	bnez	a5,ffffffffc0200ffc <cow_share_page+0xfa>

    // This kernel uses local interrupt exclusion, not SMP page locks.
    bool intr_flag;
    local_intr_save(intr_flag);
    int ret = -E_INVAL;
    pte_t *ptep = get_pte(from, addr, 0);
ffffffffc0200f3a:	4601                	li	a2,0
ffffffffc0200f3c:	85a6                	mv	a1,s1
ffffffffc0200f3e:	8522                	mv	a0,s0
ffffffffc0200f40:	38e010ef          	jal	ra,ffffffffc02022ce <get_pte>
ffffffffc0200f44:	892a                	mv	s2,a0
           (*ptep & (PTE_R | PTE_X)) != 0 &&
ffffffffc0200f46:	c115                	beqz	a0,ffffffffc0200f6a <cow_share_page+0x68>
    return ptep != NULL && (*ptep & (PTE_V | PTE_U)) == (PTE_V | PTE_U) &&
ffffffffc0200f48:	611c                	ld	a5,0(a0)
ffffffffc0200f4a:	4745                	li	a4,17
    int ret = -E_INVAL;
ffffffffc0200f4c:	59f5                	li	s3,-3
    return ptep != NULL && (*ptep & (PTE_V | PTE_U)) == (PTE_V | PTE_U) &&
ffffffffc0200f4e:	0117f693          	andi	a3,a5,17
ffffffffc0200f52:	00e68e63          	beq	a3,a4,ffffffffc0200f6e <cow_share_page+0x6c>
    // Failure leaves the parent unchanged; partial target page tables are
    // reclaimed by the existing copy_mm/exit_mmap failure path.
out:
    local_intr_restore(intr_flag);
    return ret;
}
ffffffffc0200f56:	70e2                	ld	ra,56(sp)
ffffffffc0200f58:	7442                	ld	s0,48(sp)
ffffffffc0200f5a:	74a2                	ld	s1,40(sp)
ffffffffc0200f5c:	7902                	ld	s2,32(sp)
ffffffffc0200f5e:	6a42                	ld	s4,16(sp)
ffffffffc0200f60:	6aa2                	ld	s5,8(sp)
ffffffffc0200f62:	854e                	mv	a0,s3
ffffffffc0200f64:	69e2                	ld	s3,24(sp)
ffffffffc0200f66:	6121                	addi	sp,sp,64
ffffffffc0200f68:	8082                	ret
        return -E_INVAL;
ffffffffc0200f6a:	59f5                	li	s3,-3
ffffffffc0200f6c:	b7ed                	j	ffffffffc0200f56 <cow_share_page+0x54>
           (*ptep & (PTE_R | PTE_X)) != 0 &&
ffffffffc0200f6e:	00a7f713          	andi	a4,a5,10
    return 0;
ffffffffc0200f72:	4a01                	li	s4,0
    return ptep != NULL && (*ptep & (PTE_V | PTE_U)) == (PTE_V | PTE_U) &&
ffffffffc0200f74:	d36d                	beqz	a4,ffffffffc0200f56 <cow_share_page+0x54>
           (!(*ptep & PTE_W) || (*ptep & PTE_R));
ffffffffc0200f76:	0067f713          	andi	a4,a5,6
           (*ptep & (PTE_R | PTE_X)) != 0 &&
ffffffffc0200f7a:	4691                	li	a3,4
    int ret = -E_INVAL;
ffffffffc0200f7c:	59f5                	li	s3,-3
           (*ptep & (PTE_R | PTE_X)) != 0 &&
ffffffffc0200f7e:	04d70563          	beq	a4,a3,ffffffffc0200fc8 <cow_share_page+0xc6>
    if (perm & PTE_W)
ffffffffc0200f82:	0047f713          	andi	a4,a5,4
    uint32_t perm = *ptep & COW_PTE_FLAGS;
ffffffffc0200f86:	0007869b          	sext.w	a3,a5
    if (perm & PTE_W)
ffffffffc0200f8a:	e725                	bnez	a4,ffffffffc0200ff2 <cow_share_page+0xf0>
    uint32_t perm = *ptep & COW_PTE_FLAGS;
ffffffffc0200f8c:	3ff6f693          	andi	a3,a3,1023
}

static inline struct Page *
pte2page(pte_t pte)
{
    if (!(pte & PTE_V))
ffffffffc0200f90:	0017f713          	andi	a4,a5,1
ffffffffc0200f94:	c755                	beqz	a4,ffffffffc0201040 <cow_share_page+0x13e>
    {
        panic("pte2page called with invalid pte");
    }
    return pa2page(PTE_ADDR(pte));
ffffffffc0200f96:	078a                	slli	a5,a5,0x2
ffffffffc0200f98:	83b1                	srli	a5,a5,0xc
    if (PPN(pa) >= npage)
ffffffffc0200f9a:	000b1717          	auipc	a4,0xb1
ffffffffc0200f9e:	6de73703          	ld	a4,1758(a4) # ffffffffc02b2678 <npage>
ffffffffc0200fa2:	08e7f363          	bgeu	a5,a4,ffffffffc0201028 <cow_share_page+0x126>
    return &pages[PPN(pa) - nbase];
ffffffffc0200fa6:	00007597          	auipc	a1,0x7
ffffffffc0200faa:	22a5b583          	ld	a1,554(a1) # ffffffffc02081d0 <nbase>
ffffffffc0200fae:	8f8d                	sub	a5,a5,a1
ffffffffc0200fb0:	079a                	slli	a5,a5,0x6
    ret = page_insert(to, pte2page(*ptep), addr, perm);
ffffffffc0200fb2:	000b1597          	auipc	a1,0xb1
ffffffffc0200fb6:	6ce5b583          	ld	a1,1742(a1) # ffffffffc02b2680 <pages>
ffffffffc0200fba:	8626                	mv	a2,s1
ffffffffc0200fbc:	95be                	add	a1,a1,a5
ffffffffc0200fbe:	8556                	mv	a0,s5
ffffffffc0200fc0:	163010ef          	jal	ra,ffffffffc0202922 <page_insert>
ffffffffc0200fc4:	89aa                	mv	s3,a0
    if (ret == 0 && (*ptep & PTE_W))
ffffffffc0200fc6:	c511                	beqz	a0,ffffffffc0200fd2 <cow_share_page+0xd0>
    if (flag)
ffffffffc0200fc8:	f80a07e3          	beqz	s4,ffffffffc0200f56 <cow_share_page+0x54>
        intr_enable();
ffffffffc0200fcc:	9bdff0ef          	jal	ra,ffffffffc0200988 <intr_enable>
ffffffffc0200fd0:	b759                	j	ffffffffc0200f56 <cow_share_page+0x54>
ffffffffc0200fd2:	00093783          	ld	a5,0(s2)
ffffffffc0200fd6:	0047f713          	andi	a4,a5,4
ffffffffc0200fda:	d77d                	beqz	a4,ffffffffc0200fc8 <cow_share_page+0xc6>
        *ptep = (*ptep & ~PTE_W) | PTE_COW;
ffffffffc0200fdc:	efb7f793          	andi	a5,a5,-261
ffffffffc0200fe0:	1007e793          	ori	a5,a5,256
ffffffffc0200fe4:	00f93023          	sd	a5,0(s2)
        tlb_invalidate(from, addr);
ffffffffc0200fe8:	85a6                	mv	a1,s1
ffffffffc0200fea:	8522                	mv	a0,s0
ffffffffc0200fec:	0e1020ef          	jal	ra,ffffffffc02038cc <tlb_invalidate>
ffffffffc0200ff0:	bfe1                	j	ffffffffc0200fc8 <cow_share_page+0xc6>
        perm = (perm & ~PTE_W) | PTE_COW;
ffffffffc0200ff2:	2fb6f693          	andi	a3,a3,763
ffffffffc0200ff6:	1006e693          	ori	a3,a3,256
ffffffffc0200ffa:	bf59                	j	ffffffffc0200f90 <cow_share_page+0x8e>
        intr_disable();
ffffffffc0200ffc:	993ff0ef          	jal	ra,ffffffffc020098e <intr_disable>
    pte_t *ptep = get_pte(from, addr, 0);
ffffffffc0201000:	4601                	li	a2,0
ffffffffc0201002:	85a6                	mv	a1,s1
ffffffffc0201004:	8522                	mv	a0,s0
ffffffffc0201006:	2c8010ef          	jal	ra,ffffffffc02022ce <get_pte>
ffffffffc020100a:	892a                	mv	s2,a0
           (*ptep & (PTE_R | PTE_X)) != 0 &&
ffffffffc020100c:	c519                	beqz	a0,ffffffffc020101a <cow_share_page+0x118>
    return ptep != NULL && (*ptep & (PTE_V | PTE_U)) == (PTE_V | PTE_U) &&
ffffffffc020100e:	611c                	ld	a5,0(a0)
ffffffffc0201010:	4745                	li	a4,17
ffffffffc0201012:	0117f693          	andi	a3,a5,17
ffffffffc0201016:	00e68463          	beq	a3,a4,ffffffffc020101e <cow_share_page+0x11c>
    int ret = -E_INVAL;
ffffffffc020101a:	59f5                	li	s3,-3
ffffffffc020101c:	bf45                	j	ffffffffc0200fcc <cow_share_page+0xca>
           (*ptep & (PTE_R | PTE_X)) != 0 &&
ffffffffc020101e:	00a7f713          	andi	a4,a5,10
    return ptep != NULL && (*ptep & (PTE_V | PTE_U)) == (PTE_V | PTE_U) &&
ffffffffc0201022:	df65                	beqz	a4,ffffffffc020101a <cow_share_page+0x118>
        return 1;
ffffffffc0201024:	4a05                	li	s4,1
ffffffffc0201026:	bf81                	j	ffffffffc0200f76 <cow_share_page+0x74>
        panic("pa2page called with invalid pa");
ffffffffc0201028:	00006617          	auipc	a2,0x6
ffffffffc020102c:	98860613          	addi	a2,a2,-1656 # ffffffffc02069b0 <commands+0x658>
ffffffffc0201030:	06900593          	li	a1,105
ffffffffc0201034:	00006517          	auipc	a0,0x6
ffffffffc0201038:	96c50513          	addi	a0,a0,-1684 # ffffffffc02069a0 <commands+0x648>
ffffffffc020103c:	c12ff0ef          	jal	ra,ffffffffc020044e <__panic>
        panic("pte2page called with invalid pte");
ffffffffc0201040:	00006617          	auipc	a2,0x6
ffffffffc0201044:	93860613          	addi	a2,a2,-1736 # ffffffffc0206978 <commands+0x620>
ffffffffc0201048:	07f00593          	li	a1,127
ffffffffc020104c:	00006517          	auipc	a0,0x6
ffffffffc0201050:	95450513          	addi	a0,a0,-1708 # ffffffffc02069a0 <commands+0x648>
ffffffffc0201054:	bfaff0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc0201058 <cow_resolve>:

int cow_resolve(pde_t *pgdir, uintptr_t addr)
{
ffffffffc0201058:	711d                	addi	sp,sp,-96
ffffffffc020105a:	e8a2                	sd	s0,80(sp)
    addr = ROUNDDOWN(addr, PGSIZE);
ffffffffc020105c:	77fd                	lui	a5,0xfffff
{
ffffffffc020105e:	ec86                	sd	ra,88(sp)
ffffffffc0201060:	e4a6                	sd	s1,72(sp)
ffffffffc0201062:	e0ca                	sd	s2,64(sp)
ffffffffc0201064:	fc4e                	sd	s3,56(sp)
ffffffffc0201066:	f852                	sd	s4,48(sp)
ffffffffc0201068:	f456                	sd	s5,40(sp)
ffffffffc020106a:	f05a                	sd	s6,32(sp)
ffffffffc020106c:	ec5e                	sd	s7,24(sp)
ffffffffc020106e:	e862                	sd	s8,16(sp)
ffffffffc0201070:	e466                	sd	s9,8(sp)
    addr = ROUNDDOWN(addr, PGSIZE);
ffffffffc0201072:	00f5f433          	and	s0,a1,a5
    if (pgdir == NULL || !USER_ACCESS(addr, addr + PGSIZE))
ffffffffc0201076:	c915                	beqz	a0,ffffffffc02010aa <cow_resolve+0x52>
ffffffffc0201078:	ffe007b7          	lui	a5,0xffe00
ffffffffc020107c:	97a2                	add	a5,a5,s0
ffffffffc020107e:	7fdff737          	lui	a4,0x7fdff
ffffffffc0201082:	02f76463          	bltu	a4,a5,ffffffffc02010aa <cow_resolve+0x52>
ffffffffc0201086:	892a                	mv	s2,a0
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0201088:	100027f3          	csrr	a5,sstatus
ffffffffc020108c:	8b89                	andi	a5,a5,2
ffffffffc020108e:	10079d63          	bnez	a5,ffffffffc02011a8 <cow_resolve+0x150>
    }

    bool intr_flag;
    local_intr_save(intr_flag);
    int ret = -E_INVAL;
    pte_t *ptep = get_pte(pgdir, addr, 0);
ffffffffc0201092:	4601                	li	a2,0
ffffffffc0201094:	85a2                	mv	a1,s0
ffffffffc0201096:	238010ef          	jal	ra,ffffffffc02022ce <get_pte>
           (*ptep & (PTE_R | PTE_X)) != 0 &&
ffffffffc020109a:	c901                	beqz	a0,ffffffffc02010aa <cow_resolve+0x52>
    return ptep != NULL && (*ptep & (PTE_V | PTE_U)) == (PTE_V | PTE_U) &&
ffffffffc020109c:	00053a83          	ld	s5,0(a0)
ffffffffc02010a0:	47c5                	li	a5,17
ffffffffc02010a2:	011af713          	andi	a4,s5,17
ffffffffc02010a6:	02f70163          	beq	a4,a5,ffffffffc02010c8 <cow_resolve+0x70>
    int ret = -E_INVAL;
ffffffffc02010aa:	54f5                	li	s1,-3
        free_page(newpage);
    }
out:
    local_intr_restore(intr_flag);
    return ret;
}
ffffffffc02010ac:	60e6                	ld	ra,88(sp)
ffffffffc02010ae:	6446                	ld	s0,80(sp)
ffffffffc02010b0:	6906                	ld	s2,64(sp)
ffffffffc02010b2:	79e2                	ld	s3,56(sp)
ffffffffc02010b4:	7a42                	ld	s4,48(sp)
ffffffffc02010b6:	7aa2                	ld	s5,40(sp)
ffffffffc02010b8:	7b02                	ld	s6,32(sp)
ffffffffc02010ba:	6be2                	ld	s7,24(sp)
ffffffffc02010bc:	6c42                	ld	s8,16(sp)
ffffffffc02010be:	6ca2                	ld	s9,8(sp)
ffffffffc02010c0:	8526                	mv	a0,s1
ffffffffc02010c2:	64a6                	ld	s1,72(sp)
ffffffffc02010c4:	6125                	addi	sp,sp,96
ffffffffc02010c6:	8082                	ret
           (*ptep & (PTE_R | PTE_X)) != 0 &&
ffffffffc02010c8:	00aaf793          	andi	a5,s5,10
    return 0;
ffffffffc02010cc:	4981                	li	s3,0
    return ptep != NULL && (*ptep & (PTE_V | PTE_U)) == (PTE_V | PTE_U) &&
ffffffffc02010ce:	dff1                	beqz	a5,ffffffffc02010aa <cow_resolve+0x52>
           (!(*ptep & PTE_W) || (*ptep & PTE_R));
ffffffffc02010d0:	006af793          	andi	a5,s5,6
           (*ptep & (PTE_R | PTE_X)) != 0 &&
ffffffffc02010d4:	4711                	li	a4,4
    int ret = -E_INVAL;
ffffffffc02010d6:	54f5                	li	s1,-3
           (*ptep & (PTE_R | PTE_X)) != 0 &&
ffffffffc02010d8:	00e78963          	beq	a5,a4,ffffffffc02010ea <cow_resolve+0x92>
    if (!cow_user_leaf(ptep) || !(*ptep & PTE_COW) || !(*ptep & PTE_R))
ffffffffc02010dc:	102af793          	andi	a5,s5,258
ffffffffc02010e0:	10200713          	li	a4,258
    int ret = -E_INVAL;
ffffffffc02010e4:	54f5                	li	s1,-3
    if (!cow_user_leaf(ptep) || !(*ptep & PTE_COW) || !(*ptep & PTE_R))
ffffffffc02010e6:	00e78763          	beq	a5,a4,ffffffffc02010f4 <cow_resolve+0x9c>
    if (flag)
ffffffffc02010ea:	fc0981e3          	beqz	s3,ffffffffc02010ac <cow_resolve+0x54>
        intr_enable();
ffffffffc02010ee:	89bff0ef          	jal	ra,ffffffffc0200988 <intr_enable>
ffffffffc02010f2:	bf6d                	j	ffffffffc02010ac <cow_resolve+0x54>
    if (!(pte & PTE_V))
ffffffffc02010f4:	001af793          	andi	a5,s5,1
ffffffffc02010f8:	12078563          	beqz	a5,ffffffffc0201222 <cow_resolve+0x1ca>
    if (PPN(pa) >= npage)
ffffffffc02010fc:	000b1c17          	auipc	s8,0xb1
ffffffffc0201100:	57cc0c13          	addi	s8,s8,1404 # ffffffffc02b2678 <npage>
ffffffffc0201104:	000c3703          	ld	a4,0(s8)
    return pa2page(PTE_ADDR(pte));
ffffffffc0201108:	002a9793          	slli	a5,s5,0x2
ffffffffc020110c:	83b1                	srli	a5,a5,0xc
    if (PPN(pa) >= npage)
ffffffffc020110e:	0ee7fe63          	bgeu	a5,a4,ffffffffc020120a <cow_resolve+0x1b2>
    return &pages[PPN(pa) - nbase];
ffffffffc0201112:	000b1c97          	auipc	s9,0xb1
ffffffffc0201116:	56ec8c93          	addi	s9,s9,1390 # ffffffffc02b2680 <pages>
ffffffffc020111a:	000cba03          	ld	s4,0(s9)
ffffffffc020111e:	00007b97          	auipc	s7,0x7
ffffffffc0201122:	0b2bbb83          	ld	s7,178(s7) # ffffffffc02081d0 <nbase>
ffffffffc0201126:	417787b3          	sub	a5,a5,s7
ffffffffc020112a:	079a                	slli	a5,a5,0x6
ffffffffc020112c:	9a3e                	add	s4,s4,a5
}

static inline int
page_ref(struct Page *page)
{
    return page->ref;
ffffffffc020112e:	000a2703          	lw	a4,0(s4)
    if (page_ref(page) == 1)
ffffffffc0201132:	4785                	li	a5,1
ffffffffc0201134:	0af70263          	beq	a4,a5,ffffffffc02011d8 <cow_resolve+0x180>
    if (page_ref(page) < 1)
ffffffffc0201138:	fae059e3          	blez	a4,ffffffffc02010ea <cow_resolve+0x92>
    struct Page *newpage = alloc_page();
ffffffffc020113c:	4505                	li	a0,1
ffffffffc020113e:	0d8010ef          	jal	ra,ffffffffc0202216 <alloc_pages>
ffffffffc0201142:	8b2a                	mv	s6,a0
    if (newpage == NULL)
ffffffffc0201144:	c941                	beqz	a0,ffffffffc02011d4 <cow_resolve+0x17c>
    return page - pages + nbase;
ffffffffc0201146:	000cb783          	ld	a5,0(s9)
    return KADDR(page2pa(page));
ffffffffc020114a:	577d                	li	a4,-1
ffffffffc020114c:	000c3603          	ld	a2,0(s8)
    return page - pages + nbase;
ffffffffc0201150:	40f506b3          	sub	a3,a0,a5
ffffffffc0201154:	8699                	srai	a3,a3,0x6
ffffffffc0201156:	96de                	add	a3,a3,s7
    return KADDR(page2pa(page));
ffffffffc0201158:	8331                	srli	a4,a4,0xc
ffffffffc020115a:	00e6f5b3          	and	a1,a3,a4
    return page2ppn(page) << PGSHIFT;
ffffffffc020115e:	06b2                	slli	a3,a3,0xc
    return KADDR(page2pa(page));
ffffffffc0201160:	08c5f963          	bgeu	a1,a2,ffffffffc02011f2 <cow_resolve+0x19a>
    return page - pages + nbase;
ffffffffc0201164:	40fa07b3          	sub	a5,s4,a5
ffffffffc0201168:	8799                	srai	a5,a5,0x6
ffffffffc020116a:	97de                	add	a5,a5,s7
    return KADDR(page2pa(page));
ffffffffc020116c:	000b1597          	auipc	a1,0xb1
ffffffffc0201170:	5245b583          	ld	a1,1316(a1) # ffffffffc02b2690 <va_pa_offset>
ffffffffc0201174:	8f7d                	and	a4,a4,a5
ffffffffc0201176:	00b68533          	add	a0,a3,a1
    return page2ppn(page) << PGSHIFT;
ffffffffc020117a:	07b2                	slli	a5,a5,0xc
    return KADDR(page2pa(page));
ffffffffc020117c:	06c77a63          	bgeu	a4,a2,ffffffffc02011f0 <cow_resolve+0x198>
    memcpy(page2kva(newpage), page2kva(page), PGSIZE);
ffffffffc0201180:	95be                	add	a1,a1,a5
ffffffffc0201182:	6605                	lui	a2,0x1
ffffffffc0201184:	751040ef          	jal	ra,ffffffffc02060d4 <memcpy>
    uint32_t perm = ((*ptep & COW_PTE_FLAGS) | PTE_W) & ~PTE_COW;
ffffffffc0201188:	2fbaf693          	andi	a3,s5,763
    ret = page_insert(pgdir, newpage, addr, perm);
ffffffffc020118c:	0046e693          	ori	a3,a3,4
ffffffffc0201190:	8622                	mv	a2,s0
ffffffffc0201192:	85da                	mv	a1,s6
ffffffffc0201194:	854a                	mv	a0,s2
ffffffffc0201196:	78c010ef          	jal	ra,ffffffffc0202922 <page_insert>
ffffffffc020119a:	84aa                	mv	s1,a0
    if (ret != 0)
ffffffffc020119c:	d539                	beqz	a0,ffffffffc02010ea <cow_resolve+0x92>
        free_page(newpage);
ffffffffc020119e:	4585                	li	a1,1
ffffffffc02011a0:	855a                	mv	a0,s6
ffffffffc02011a2:	0b2010ef          	jal	ra,ffffffffc0202254 <free_pages>
ffffffffc02011a6:	b791                	j	ffffffffc02010ea <cow_resolve+0x92>
        intr_disable();
ffffffffc02011a8:	fe6ff0ef          	jal	ra,ffffffffc020098e <intr_disable>
    pte_t *ptep = get_pte(pgdir, addr, 0);
ffffffffc02011ac:	4601                	li	a2,0
ffffffffc02011ae:	85a2                	mv	a1,s0
ffffffffc02011b0:	854a                	mv	a0,s2
ffffffffc02011b2:	11c010ef          	jal	ra,ffffffffc02022ce <get_pte>
           (*ptep & (PTE_R | PTE_X)) != 0 &&
ffffffffc02011b6:	c901                	beqz	a0,ffffffffc02011c6 <cow_resolve+0x16e>
    return ptep != NULL && (*ptep & (PTE_V | PTE_U)) == (PTE_V | PTE_U) &&
ffffffffc02011b8:	00053a83          	ld	s5,0(a0)
ffffffffc02011bc:	47c5                	li	a5,17
ffffffffc02011be:	011af713          	andi	a4,s5,17
ffffffffc02011c2:	00f70463          	beq	a4,a5,ffffffffc02011ca <cow_resolve+0x172>
    int ret = -E_INVAL;
ffffffffc02011c6:	54f5                	li	s1,-3
ffffffffc02011c8:	b71d                	j	ffffffffc02010ee <cow_resolve+0x96>
           (*ptep & (PTE_R | PTE_X)) != 0 &&
ffffffffc02011ca:	00aaf793          	andi	a5,s5,10
    return ptep != NULL && (*ptep & (PTE_V | PTE_U)) == (PTE_V | PTE_U) &&
ffffffffc02011ce:	dfe5                	beqz	a5,ffffffffc02011c6 <cow_resolve+0x16e>
        return 1;
ffffffffc02011d0:	4985                	li	s3,1
ffffffffc02011d2:	bdfd                	j	ffffffffc02010d0 <cow_resolve+0x78>
        ret = -E_NO_MEM;
ffffffffc02011d4:	54f1                	li	s1,-4
ffffffffc02011d6:	bf11                	j	ffffffffc02010ea <cow_resolve+0x92>
        *ptep = (*ptep | PTE_W) & ~PTE_COW;
ffffffffc02011d8:	efbafa93          	andi	s5,s5,-261
ffffffffc02011dc:	004aea93          	ori	s5,s5,4
ffffffffc02011e0:	01553023          	sd	s5,0(a0)
        tlb_invalidate(pgdir, addr);
ffffffffc02011e4:	85a2                	mv	a1,s0
ffffffffc02011e6:	854a                	mv	a0,s2
ffffffffc02011e8:	6e4020ef          	jal	ra,ffffffffc02038cc <tlb_invalidate>
        ret = 0;
ffffffffc02011ec:	4481                	li	s1,0
        goto out;
ffffffffc02011ee:	bdf5                	j	ffffffffc02010ea <cow_resolve+0x92>
ffffffffc02011f0:	86be                	mv	a3,a5
ffffffffc02011f2:	00005617          	auipc	a2,0x5
ffffffffc02011f6:	7de60613          	addi	a2,a2,2014 # ffffffffc02069d0 <commands+0x678>
ffffffffc02011fa:	07100593          	li	a1,113
ffffffffc02011fe:	00005517          	auipc	a0,0x5
ffffffffc0201202:	7a250513          	addi	a0,a0,1954 # ffffffffc02069a0 <commands+0x648>
ffffffffc0201206:	a48ff0ef          	jal	ra,ffffffffc020044e <__panic>
        panic("pa2page called with invalid pa");
ffffffffc020120a:	00005617          	auipc	a2,0x5
ffffffffc020120e:	7a660613          	addi	a2,a2,1958 # ffffffffc02069b0 <commands+0x658>
ffffffffc0201212:	06900593          	li	a1,105
ffffffffc0201216:	00005517          	auipc	a0,0x5
ffffffffc020121a:	78a50513          	addi	a0,a0,1930 # ffffffffc02069a0 <commands+0x648>
ffffffffc020121e:	a30ff0ef          	jal	ra,ffffffffc020044e <__panic>
        panic("pte2page called with invalid pte");
ffffffffc0201222:	00005617          	auipc	a2,0x5
ffffffffc0201226:	75660613          	addi	a2,a2,1878 # ffffffffc0206978 <commands+0x620>
ffffffffc020122a:	07f00593          	li	a1,127
ffffffffc020122e:	00005517          	auipc	a0,0x5
ffffffffc0201232:	77250513          	addi	a0,a0,1906 # ffffffffc02069a0 <commands+0x648>
ffffffffc0201236:	a18ff0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc020123a <default_init>:
 * list_init - initialize a new entry
 * @elm:        new entry to be initialized
 * */
static inline void
list_init(list_entry_t *elm) {
    elm->prev = elm->next = elm;
ffffffffc020123a:	000ad797          	auipc	a5,0xad
ffffffffc020123e:	3c678793          	addi	a5,a5,966 # ffffffffc02ae600 <free_area>
ffffffffc0201242:	e79c                	sd	a5,8(a5)
ffffffffc0201244:	e39c                	sd	a5,0(a5)

//刚开机，没有进行任何分配：空闲链表清空，空闲页数归零
static void
default_init(void) {
    list_init(&free_list);
    nr_free = 0;
ffffffffc0201246:	0007a823          	sw	zero,16(a5)
}
ffffffffc020124a:	8082                	ret

ffffffffc020124c <default_nr_free_pages>:

//返回全局变量nr_free（number of free pages
static size_t
default_nr_free_pages(void) {
    return nr_free;
}
ffffffffc020124c:	000ad517          	auipc	a0,0xad
ffffffffc0201250:	3c456503          	lwu	a0,964(a0) # ffffffffc02ae610 <free_area+0x10>
ffffffffc0201254:	8082                	ret

ffffffffc0201256 <default_check>:

// below code is used to check the first fit allocation algorithm (your EXERCISE 1)
// NOTICE: You SHOULD NOT CHANGE basic_check, default_check functions!
static void
default_check(void)
{
ffffffffc0201256:	715d                	addi	sp,sp,-80
ffffffffc0201258:	e0a2                	sd	s0,64(sp)
 * list_next - get the next entry
 * @listelm:    the list head
 **/
static inline list_entry_t *
list_next(list_entry_t *listelm) {
    return listelm->next;
ffffffffc020125a:	000ad417          	auipc	s0,0xad
ffffffffc020125e:	3a640413          	addi	s0,s0,934 # ffffffffc02ae600 <free_area>
ffffffffc0201262:	641c                	ld	a5,8(s0)
ffffffffc0201264:	e486                	sd	ra,72(sp)
ffffffffc0201266:	fc26                	sd	s1,56(sp)
ffffffffc0201268:	f84a                	sd	s2,48(sp)
ffffffffc020126a:	f44e                	sd	s3,40(sp)
ffffffffc020126c:	f052                	sd	s4,32(sp)
ffffffffc020126e:	ec56                	sd	s5,24(sp)
ffffffffc0201270:	e85a                	sd	s6,16(sp)
ffffffffc0201272:	e45e                	sd	s7,8(sp)
ffffffffc0201274:	e062                	sd	s8,0(sp)
    int count = 0, total = 0;
    list_entry_t *le = &free_list;
    while ((le = list_next(le)) != &free_list)
ffffffffc0201276:	2a878d63          	beq	a5,s0,ffffffffc0201530 <default_check+0x2da>
    int count = 0, total = 0;
ffffffffc020127a:	4481                	li	s1,0
ffffffffc020127c:	4901                	li	s2,0
 * test_bit - Determine whether a bit is set
 * @nr:     the bit to test
 * @addr:   the address to count from
 * */
static inline bool test_bit(int nr, volatile void *addr) {
    return (((*(volatile unsigned long *)addr) >> nr) & 1);
ffffffffc020127e:	ff07b703          	ld	a4,-16(a5)
    {
        struct Page *p = le2page(le, page_link);
        assert(PageProperty(p));
ffffffffc0201282:	8b09                	andi	a4,a4,2
ffffffffc0201284:	2a070a63          	beqz	a4,ffffffffc0201538 <default_check+0x2e2>
        count++, total += p->property;
ffffffffc0201288:	ff87a703          	lw	a4,-8(a5)
ffffffffc020128c:	679c                	ld	a5,8(a5)
ffffffffc020128e:	2905                	addiw	s2,s2,1
ffffffffc0201290:	9cb9                	addw	s1,s1,a4
    while ((le = list_next(le)) != &free_list)
ffffffffc0201292:	fe8796e3          	bne	a5,s0,ffffffffc020127e <default_check+0x28>
    }
    assert(total == nr_free_pages());
ffffffffc0201296:	89a6                	mv	s3,s1
ffffffffc0201298:	7fd000ef          	jal	ra,ffffffffc0202294 <nr_free_pages>
ffffffffc020129c:	6f351e63          	bne	a0,s3,ffffffffc0201998 <default_check+0x742>
    assert((p0 = alloc_page()) != NULL);
ffffffffc02012a0:	4505                	li	a0,1
ffffffffc02012a2:	775000ef          	jal	ra,ffffffffc0202216 <alloc_pages>
ffffffffc02012a6:	8aaa                	mv	s5,a0
ffffffffc02012a8:	42050863          	beqz	a0,ffffffffc02016d8 <default_check+0x482>
    assert((p1 = alloc_page()) != NULL);
ffffffffc02012ac:	4505                	li	a0,1
ffffffffc02012ae:	769000ef          	jal	ra,ffffffffc0202216 <alloc_pages>
ffffffffc02012b2:	89aa                	mv	s3,a0
ffffffffc02012b4:	70050263          	beqz	a0,ffffffffc02019b8 <default_check+0x762>
    assert((p2 = alloc_page()) != NULL);
ffffffffc02012b8:	4505                	li	a0,1
ffffffffc02012ba:	75d000ef          	jal	ra,ffffffffc0202216 <alloc_pages>
ffffffffc02012be:	8a2a                	mv	s4,a0
ffffffffc02012c0:	48050c63          	beqz	a0,ffffffffc0201758 <default_check+0x502>
    assert(p0 != p1 && p0 != p2 && p1 != p2);
ffffffffc02012c4:	293a8a63          	beq	s5,s3,ffffffffc0201558 <default_check+0x302>
ffffffffc02012c8:	28aa8863          	beq	s5,a0,ffffffffc0201558 <default_check+0x302>
ffffffffc02012cc:	28a98663          	beq	s3,a0,ffffffffc0201558 <default_check+0x302>
    assert(page_ref(p0) == 0 && page_ref(p1) == 0 && page_ref(p2) == 0);
ffffffffc02012d0:	000aa783          	lw	a5,0(s5)
ffffffffc02012d4:	2a079263          	bnez	a5,ffffffffc0201578 <default_check+0x322>
ffffffffc02012d8:	0009a783          	lw	a5,0(s3)
ffffffffc02012dc:	28079e63          	bnez	a5,ffffffffc0201578 <default_check+0x322>
ffffffffc02012e0:	411c                	lw	a5,0(a0)
ffffffffc02012e2:	28079b63          	bnez	a5,ffffffffc0201578 <default_check+0x322>
    return page - pages + nbase;
ffffffffc02012e6:	000b1797          	auipc	a5,0xb1
ffffffffc02012ea:	39a7b783          	ld	a5,922(a5) # ffffffffc02b2680 <pages>
ffffffffc02012ee:	40fa8733          	sub	a4,s5,a5
ffffffffc02012f2:	00007617          	auipc	a2,0x7
ffffffffc02012f6:	ede63603          	ld	a2,-290(a2) # ffffffffc02081d0 <nbase>
ffffffffc02012fa:	8719                	srai	a4,a4,0x6
ffffffffc02012fc:	9732                	add	a4,a4,a2
    assert(page2pa(p0) < npage * PGSIZE);
ffffffffc02012fe:	000b1697          	auipc	a3,0xb1
ffffffffc0201302:	37a6b683          	ld	a3,890(a3) # ffffffffc02b2678 <npage>
ffffffffc0201306:	06b2                	slli	a3,a3,0xc
    return page2ppn(page) << PGSHIFT;
ffffffffc0201308:	0732                	slli	a4,a4,0xc
ffffffffc020130a:	28d77763          	bgeu	a4,a3,ffffffffc0201598 <default_check+0x342>
    return page - pages + nbase;
ffffffffc020130e:	40f98733          	sub	a4,s3,a5
ffffffffc0201312:	8719                	srai	a4,a4,0x6
ffffffffc0201314:	9732                	add	a4,a4,a2
    return page2ppn(page) << PGSHIFT;
ffffffffc0201316:	0732                	slli	a4,a4,0xc
    assert(page2pa(p1) < npage * PGSIZE);
ffffffffc0201318:	4cd77063          	bgeu	a4,a3,ffffffffc02017d8 <default_check+0x582>
    return page - pages + nbase;
ffffffffc020131c:	40f507b3          	sub	a5,a0,a5
ffffffffc0201320:	8799                	srai	a5,a5,0x6
ffffffffc0201322:	97b2                	add	a5,a5,a2
    return page2ppn(page) << PGSHIFT;
ffffffffc0201324:	07b2                	slli	a5,a5,0xc
    assert(page2pa(p2) < npage * PGSIZE);
ffffffffc0201326:	30d7f963          	bgeu	a5,a3,ffffffffc0201638 <default_check+0x3e2>
    assert(alloc_page() == NULL);
ffffffffc020132a:	4505                	li	a0,1
    list_entry_t free_list_store = free_list;
ffffffffc020132c:	00043c03          	ld	s8,0(s0)
ffffffffc0201330:	00843b83          	ld	s7,8(s0)
    unsigned int nr_free_store = nr_free;
ffffffffc0201334:	01042b03          	lw	s6,16(s0)
    elm->prev = elm->next = elm;
ffffffffc0201338:	e400                	sd	s0,8(s0)
ffffffffc020133a:	e000                	sd	s0,0(s0)
    nr_free = 0;
ffffffffc020133c:	000ad797          	auipc	a5,0xad
ffffffffc0201340:	2c07aa23          	sw	zero,724(a5) # ffffffffc02ae610 <free_area+0x10>
    assert(alloc_page() == NULL);
ffffffffc0201344:	6d3000ef          	jal	ra,ffffffffc0202216 <alloc_pages>
ffffffffc0201348:	2c051863          	bnez	a0,ffffffffc0201618 <default_check+0x3c2>
    free_page(p0);
ffffffffc020134c:	4585                	li	a1,1
ffffffffc020134e:	8556                	mv	a0,s5
ffffffffc0201350:	705000ef          	jal	ra,ffffffffc0202254 <free_pages>
    free_page(p1);
ffffffffc0201354:	4585                	li	a1,1
ffffffffc0201356:	854e                	mv	a0,s3
ffffffffc0201358:	6fd000ef          	jal	ra,ffffffffc0202254 <free_pages>
    free_page(p2);
ffffffffc020135c:	4585                	li	a1,1
ffffffffc020135e:	8552                	mv	a0,s4
ffffffffc0201360:	6f5000ef          	jal	ra,ffffffffc0202254 <free_pages>
    assert(nr_free == 3);
ffffffffc0201364:	4818                	lw	a4,16(s0)
ffffffffc0201366:	478d                	li	a5,3
ffffffffc0201368:	28f71863          	bne	a4,a5,ffffffffc02015f8 <default_check+0x3a2>
    assert((p0 = alloc_page()) != NULL);
ffffffffc020136c:	4505                	li	a0,1
ffffffffc020136e:	6a9000ef          	jal	ra,ffffffffc0202216 <alloc_pages>
ffffffffc0201372:	89aa                	mv	s3,a0
ffffffffc0201374:	26050263          	beqz	a0,ffffffffc02015d8 <default_check+0x382>
    assert((p1 = alloc_page()) != NULL);
ffffffffc0201378:	4505                	li	a0,1
ffffffffc020137a:	69d000ef          	jal	ra,ffffffffc0202216 <alloc_pages>
ffffffffc020137e:	8aaa                	mv	s5,a0
ffffffffc0201380:	3a050c63          	beqz	a0,ffffffffc0201738 <default_check+0x4e2>
    assert((p2 = alloc_page()) != NULL);
ffffffffc0201384:	4505                	li	a0,1
ffffffffc0201386:	691000ef          	jal	ra,ffffffffc0202216 <alloc_pages>
ffffffffc020138a:	8a2a                	mv	s4,a0
ffffffffc020138c:	38050663          	beqz	a0,ffffffffc0201718 <default_check+0x4c2>
    assert(alloc_page() == NULL);
ffffffffc0201390:	4505                	li	a0,1
ffffffffc0201392:	685000ef          	jal	ra,ffffffffc0202216 <alloc_pages>
ffffffffc0201396:	36051163          	bnez	a0,ffffffffc02016f8 <default_check+0x4a2>
    free_page(p0);
ffffffffc020139a:	4585                	li	a1,1
ffffffffc020139c:	854e                	mv	a0,s3
ffffffffc020139e:	6b7000ef          	jal	ra,ffffffffc0202254 <free_pages>
    assert(!list_empty(&free_list));
ffffffffc02013a2:	641c                	ld	a5,8(s0)
ffffffffc02013a4:	20878a63          	beq	a5,s0,ffffffffc02015b8 <default_check+0x362>
    assert((p = alloc_page()) == p0);
ffffffffc02013a8:	4505                	li	a0,1
ffffffffc02013aa:	66d000ef          	jal	ra,ffffffffc0202216 <alloc_pages>
ffffffffc02013ae:	30a99563          	bne	s3,a0,ffffffffc02016b8 <default_check+0x462>
    assert(alloc_page() == NULL);
ffffffffc02013b2:	4505                	li	a0,1
ffffffffc02013b4:	663000ef          	jal	ra,ffffffffc0202216 <alloc_pages>
ffffffffc02013b8:	2e051063          	bnez	a0,ffffffffc0201698 <default_check+0x442>
    assert(nr_free == 0);
ffffffffc02013bc:	481c                	lw	a5,16(s0)
ffffffffc02013be:	2a079d63          	bnez	a5,ffffffffc0201678 <default_check+0x422>
    free_page(p);
ffffffffc02013c2:	854e                	mv	a0,s3
ffffffffc02013c4:	4585                	li	a1,1
    free_list = free_list_store;
ffffffffc02013c6:	01843023          	sd	s8,0(s0)
ffffffffc02013ca:	01743423          	sd	s7,8(s0)
    nr_free = nr_free_store;
ffffffffc02013ce:	01642823          	sw	s6,16(s0)
    free_page(p);
ffffffffc02013d2:	683000ef          	jal	ra,ffffffffc0202254 <free_pages>
    free_page(p1);
ffffffffc02013d6:	4585                	li	a1,1
ffffffffc02013d8:	8556                	mv	a0,s5
ffffffffc02013da:	67b000ef          	jal	ra,ffffffffc0202254 <free_pages>
    free_page(p2);
ffffffffc02013de:	4585                	li	a1,1
ffffffffc02013e0:	8552                	mv	a0,s4
ffffffffc02013e2:	673000ef          	jal	ra,ffffffffc0202254 <free_pages>

    basic_check();

    struct Page *p0 = alloc_pages(5), *p1, *p2;
ffffffffc02013e6:	4515                	li	a0,5
ffffffffc02013e8:	62f000ef          	jal	ra,ffffffffc0202216 <alloc_pages>
ffffffffc02013ec:	89aa                	mv	s3,a0
    assert(p0 != NULL);
ffffffffc02013ee:	26050563          	beqz	a0,ffffffffc0201658 <default_check+0x402>
ffffffffc02013f2:	651c                	ld	a5,8(a0)
ffffffffc02013f4:	8385                	srli	a5,a5,0x1
ffffffffc02013f6:	8b85                	andi	a5,a5,1
    assert(!PageProperty(p0));
ffffffffc02013f8:	54079063          	bnez	a5,ffffffffc0201938 <default_check+0x6e2>

    list_entry_t free_list_store = free_list;
    list_init(&free_list);
    assert(list_empty(&free_list));
    assert(alloc_page() == NULL);
ffffffffc02013fc:	4505                	li	a0,1
    list_entry_t free_list_store = free_list;
ffffffffc02013fe:	00043b03          	ld	s6,0(s0)
ffffffffc0201402:	00843a83          	ld	s5,8(s0)
ffffffffc0201406:	e000                	sd	s0,0(s0)
ffffffffc0201408:	e400                	sd	s0,8(s0)
    assert(alloc_page() == NULL);
ffffffffc020140a:	60d000ef          	jal	ra,ffffffffc0202216 <alloc_pages>
ffffffffc020140e:	50051563          	bnez	a0,ffffffffc0201918 <default_check+0x6c2>

    unsigned int nr_free_store = nr_free;
    nr_free = 0;

    free_pages(p0 + 2, 3);
ffffffffc0201412:	08098a13          	addi	s4,s3,128
ffffffffc0201416:	8552                	mv	a0,s4
ffffffffc0201418:	458d                	li	a1,3
    unsigned int nr_free_store = nr_free;
ffffffffc020141a:	01042b83          	lw	s7,16(s0)
    nr_free = 0;
ffffffffc020141e:	000ad797          	auipc	a5,0xad
ffffffffc0201422:	1e07a923          	sw	zero,498(a5) # ffffffffc02ae610 <free_area+0x10>
    free_pages(p0 + 2, 3);
ffffffffc0201426:	62f000ef          	jal	ra,ffffffffc0202254 <free_pages>
    assert(alloc_pages(4) == NULL);
ffffffffc020142a:	4511                	li	a0,4
ffffffffc020142c:	5eb000ef          	jal	ra,ffffffffc0202216 <alloc_pages>
ffffffffc0201430:	4c051463          	bnez	a0,ffffffffc02018f8 <default_check+0x6a2>
ffffffffc0201434:	0889b783          	ld	a5,136(s3)
ffffffffc0201438:	8385                	srli	a5,a5,0x1
ffffffffc020143a:	8b85                	andi	a5,a5,1
    assert(PageProperty(p0 + 2) && p0[2].property == 3);
ffffffffc020143c:	48078e63          	beqz	a5,ffffffffc02018d8 <default_check+0x682>
ffffffffc0201440:	0909a703          	lw	a4,144(s3)
ffffffffc0201444:	478d                	li	a5,3
ffffffffc0201446:	48f71963          	bne	a4,a5,ffffffffc02018d8 <default_check+0x682>
    assert((p1 = alloc_pages(3)) != NULL);
ffffffffc020144a:	450d                	li	a0,3
ffffffffc020144c:	5cb000ef          	jal	ra,ffffffffc0202216 <alloc_pages>
ffffffffc0201450:	8c2a                	mv	s8,a0
ffffffffc0201452:	46050363          	beqz	a0,ffffffffc02018b8 <default_check+0x662>
    assert(alloc_page() == NULL);
ffffffffc0201456:	4505                	li	a0,1
ffffffffc0201458:	5bf000ef          	jal	ra,ffffffffc0202216 <alloc_pages>
ffffffffc020145c:	42051e63          	bnez	a0,ffffffffc0201898 <default_check+0x642>
    assert(p0 + 2 == p1);
ffffffffc0201460:	418a1c63          	bne	s4,s8,ffffffffc0201878 <default_check+0x622>

    p2 = p0 + 1;
    free_page(p0);
ffffffffc0201464:	4585                	li	a1,1
ffffffffc0201466:	854e                	mv	a0,s3
ffffffffc0201468:	5ed000ef          	jal	ra,ffffffffc0202254 <free_pages>
    free_pages(p1, 3);
ffffffffc020146c:	458d                	li	a1,3
ffffffffc020146e:	8552                	mv	a0,s4
ffffffffc0201470:	5e5000ef          	jal	ra,ffffffffc0202254 <free_pages>
ffffffffc0201474:	0089b783          	ld	a5,8(s3)
    p2 = p0 + 1;
ffffffffc0201478:	04098c13          	addi	s8,s3,64
ffffffffc020147c:	8385                	srli	a5,a5,0x1
ffffffffc020147e:	8b85                	andi	a5,a5,1
    assert(PageProperty(p0) && p0->property == 1);
ffffffffc0201480:	3c078c63          	beqz	a5,ffffffffc0201858 <default_check+0x602>
ffffffffc0201484:	0109a703          	lw	a4,16(s3)
ffffffffc0201488:	4785                	li	a5,1
ffffffffc020148a:	3cf71763          	bne	a4,a5,ffffffffc0201858 <default_check+0x602>
ffffffffc020148e:	008a3783          	ld	a5,8(s4)
ffffffffc0201492:	8385                	srli	a5,a5,0x1
ffffffffc0201494:	8b85                	andi	a5,a5,1
    assert(PageProperty(p1) && p1->property == 3);
ffffffffc0201496:	3a078163          	beqz	a5,ffffffffc0201838 <default_check+0x5e2>
ffffffffc020149a:	010a2703          	lw	a4,16(s4)
ffffffffc020149e:	478d                	li	a5,3
ffffffffc02014a0:	38f71c63          	bne	a4,a5,ffffffffc0201838 <default_check+0x5e2>

    assert((p0 = alloc_page()) == p2 - 1);
ffffffffc02014a4:	4505                	li	a0,1
ffffffffc02014a6:	571000ef          	jal	ra,ffffffffc0202216 <alloc_pages>
ffffffffc02014aa:	36a99763          	bne	s3,a0,ffffffffc0201818 <default_check+0x5c2>
    free_page(p0);
ffffffffc02014ae:	4585                	li	a1,1
ffffffffc02014b0:	5a5000ef          	jal	ra,ffffffffc0202254 <free_pages>
    assert((p0 = alloc_pages(2)) == p2 + 1);
ffffffffc02014b4:	4509                	li	a0,2
ffffffffc02014b6:	561000ef          	jal	ra,ffffffffc0202216 <alloc_pages>
ffffffffc02014ba:	32aa1f63          	bne	s4,a0,ffffffffc02017f8 <default_check+0x5a2>

    free_pages(p0, 2);
ffffffffc02014be:	4589                	li	a1,2
ffffffffc02014c0:	595000ef          	jal	ra,ffffffffc0202254 <free_pages>
    free_page(p2);
ffffffffc02014c4:	4585                	li	a1,1
ffffffffc02014c6:	8562                	mv	a0,s8
ffffffffc02014c8:	58d000ef          	jal	ra,ffffffffc0202254 <free_pages>

    assert((p0 = alloc_pages(5)) != NULL);
ffffffffc02014cc:	4515                	li	a0,5
ffffffffc02014ce:	549000ef          	jal	ra,ffffffffc0202216 <alloc_pages>
ffffffffc02014d2:	89aa                	mv	s3,a0
ffffffffc02014d4:	48050263          	beqz	a0,ffffffffc0201958 <default_check+0x702>
    assert(alloc_page() == NULL);
ffffffffc02014d8:	4505                	li	a0,1
ffffffffc02014da:	53d000ef          	jal	ra,ffffffffc0202216 <alloc_pages>
ffffffffc02014de:	2c051d63          	bnez	a0,ffffffffc02017b8 <default_check+0x562>

    assert(nr_free == 0);
ffffffffc02014e2:	481c                	lw	a5,16(s0)
ffffffffc02014e4:	2a079a63          	bnez	a5,ffffffffc0201798 <default_check+0x542>
    nr_free = nr_free_store;

    free_list = free_list_store;
    free_pages(p0, 5);
ffffffffc02014e8:	4595                	li	a1,5
ffffffffc02014ea:	854e                	mv	a0,s3
    nr_free = nr_free_store;
ffffffffc02014ec:	01742823          	sw	s7,16(s0)
    free_list = free_list_store;
ffffffffc02014f0:	01643023          	sd	s6,0(s0)
ffffffffc02014f4:	01543423          	sd	s5,8(s0)
    free_pages(p0, 5);
ffffffffc02014f8:	55d000ef          	jal	ra,ffffffffc0202254 <free_pages>
    return listelm->next;
ffffffffc02014fc:	641c                	ld	a5,8(s0)

    le = &free_list;
    while ((le = list_next(le)) != &free_list)
ffffffffc02014fe:	00878963          	beq	a5,s0,ffffffffc0201510 <default_check+0x2ba>
    {
        struct Page *p = le2page(le, page_link);
        count--, total -= p->property;
ffffffffc0201502:	ff87a703          	lw	a4,-8(a5)
ffffffffc0201506:	679c                	ld	a5,8(a5)
ffffffffc0201508:	397d                	addiw	s2,s2,-1
ffffffffc020150a:	9c99                	subw	s1,s1,a4
    while ((le = list_next(le)) != &free_list)
ffffffffc020150c:	fe879be3          	bne	a5,s0,ffffffffc0201502 <default_check+0x2ac>
    }
    assert(count == 0);
ffffffffc0201510:	26091463          	bnez	s2,ffffffffc0201778 <default_check+0x522>
    assert(total == 0);
ffffffffc0201514:	46049263          	bnez	s1,ffffffffc0201978 <default_check+0x722>
}
ffffffffc0201518:	60a6                	ld	ra,72(sp)
ffffffffc020151a:	6406                	ld	s0,64(sp)
ffffffffc020151c:	74e2                	ld	s1,56(sp)
ffffffffc020151e:	7942                	ld	s2,48(sp)
ffffffffc0201520:	79a2                	ld	s3,40(sp)
ffffffffc0201522:	7a02                	ld	s4,32(sp)
ffffffffc0201524:	6ae2                	ld	s5,24(sp)
ffffffffc0201526:	6b42                	ld	s6,16(sp)
ffffffffc0201528:	6ba2                	ld	s7,8(sp)
ffffffffc020152a:	6c02                	ld	s8,0(sp)
ffffffffc020152c:	6161                	addi	sp,sp,80
ffffffffc020152e:	8082                	ret
    while ((le = list_next(le)) != &free_list)
ffffffffc0201530:	4981                	li	s3,0
    int count = 0, total = 0;
ffffffffc0201532:	4481                	li	s1,0
ffffffffc0201534:	4901                	li	s2,0
ffffffffc0201536:	b38d                	j	ffffffffc0201298 <default_check+0x42>
        assert(PageProperty(p));
ffffffffc0201538:	00005697          	auipc	a3,0x5
ffffffffc020153c:	4c068693          	addi	a3,a3,1216 # ffffffffc02069f8 <commands+0x6a0>
ffffffffc0201540:	00005617          	auipc	a2,0x5
ffffffffc0201544:	4c860613          	addi	a2,a2,1224 # ffffffffc0206a08 <commands+0x6b0>
ffffffffc0201548:	0e800593          	li	a1,232
ffffffffc020154c:	00005517          	auipc	a0,0x5
ffffffffc0201550:	4d450513          	addi	a0,a0,1236 # ffffffffc0206a20 <commands+0x6c8>
ffffffffc0201554:	efbfe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(p0 != p1 && p0 != p2 && p1 != p2);
ffffffffc0201558:	00005697          	auipc	a3,0x5
ffffffffc020155c:	56068693          	addi	a3,a3,1376 # ffffffffc0206ab8 <commands+0x760>
ffffffffc0201560:	00005617          	auipc	a2,0x5
ffffffffc0201564:	4a860613          	addi	a2,a2,1192 # ffffffffc0206a08 <commands+0x6b0>
ffffffffc0201568:	0b300593          	li	a1,179
ffffffffc020156c:	00005517          	auipc	a0,0x5
ffffffffc0201570:	4b450513          	addi	a0,a0,1204 # ffffffffc0206a20 <commands+0x6c8>
ffffffffc0201574:	edbfe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(page_ref(p0) == 0 && page_ref(p1) == 0 && page_ref(p2) == 0);
ffffffffc0201578:	00005697          	auipc	a3,0x5
ffffffffc020157c:	56868693          	addi	a3,a3,1384 # ffffffffc0206ae0 <commands+0x788>
ffffffffc0201580:	00005617          	auipc	a2,0x5
ffffffffc0201584:	48860613          	addi	a2,a2,1160 # ffffffffc0206a08 <commands+0x6b0>
ffffffffc0201588:	0b400593          	li	a1,180
ffffffffc020158c:	00005517          	auipc	a0,0x5
ffffffffc0201590:	49450513          	addi	a0,a0,1172 # ffffffffc0206a20 <commands+0x6c8>
ffffffffc0201594:	ebbfe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(page2pa(p0) < npage * PGSIZE);
ffffffffc0201598:	00005697          	auipc	a3,0x5
ffffffffc020159c:	58868693          	addi	a3,a3,1416 # ffffffffc0206b20 <commands+0x7c8>
ffffffffc02015a0:	00005617          	auipc	a2,0x5
ffffffffc02015a4:	46860613          	addi	a2,a2,1128 # ffffffffc0206a08 <commands+0x6b0>
ffffffffc02015a8:	0b600593          	li	a1,182
ffffffffc02015ac:	00005517          	auipc	a0,0x5
ffffffffc02015b0:	47450513          	addi	a0,a0,1140 # ffffffffc0206a20 <commands+0x6c8>
ffffffffc02015b4:	e9bfe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(!list_empty(&free_list));
ffffffffc02015b8:	00005697          	auipc	a3,0x5
ffffffffc02015bc:	5f068693          	addi	a3,a3,1520 # ffffffffc0206ba8 <commands+0x850>
ffffffffc02015c0:	00005617          	auipc	a2,0x5
ffffffffc02015c4:	44860613          	addi	a2,a2,1096 # ffffffffc0206a08 <commands+0x6b0>
ffffffffc02015c8:	0cf00593          	li	a1,207
ffffffffc02015cc:	00005517          	auipc	a0,0x5
ffffffffc02015d0:	45450513          	addi	a0,a0,1108 # ffffffffc0206a20 <commands+0x6c8>
ffffffffc02015d4:	e7bfe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert((p0 = alloc_page()) != NULL);
ffffffffc02015d8:	00005697          	auipc	a3,0x5
ffffffffc02015dc:	48068693          	addi	a3,a3,1152 # ffffffffc0206a58 <commands+0x700>
ffffffffc02015e0:	00005617          	auipc	a2,0x5
ffffffffc02015e4:	42860613          	addi	a2,a2,1064 # ffffffffc0206a08 <commands+0x6b0>
ffffffffc02015e8:	0c800593          	li	a1,200
ffffffffc02015ec:	00005517          	auipc	a0,0x5
ffffffffc02015f0:	43450513          	addi	a0,a0,1076 # ffffffffc0206a20 <commands+0x6c8>
ffffffffc02015f4:	e5bfe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(nr_free == 3);
ffffffffc02015f8:	00005697          	auipc	a3,0x5
ffffffffc02015fc:	5a068693          	addi	a3,a3,1440 # ffffffffc0206b98 <commands+0x840>
ffffffffc0201600:	00005617          	auipc	a2,0x5
ffffffffc0201604:	40860613          	addi	a2,a2,1032 # ffffffffc0206a08 <commands+0x6b0>
ffffffffc0201608:	0c600593          	li	a1,198
ffffffffc020160c:	00005517          	auipc	a0,0x5
ffffffffc0201610:	41450513          	addi	a0,a0,1044 # ffffffffc0206a20 <commands+0x6c8>
ffffffffc0201614:	e3bfe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(alloc_page() == NULL);
ffffffffc0201618:	00005697          	auipc	a3,0x5
ffffffffc020161c:	56868693          	addi	a3,a3,1384 # ffffffffc0206b80 <commands+0x828>
ffffffffc0201620:	00005617          	auipc	a2,0x5
ffffffffc0201624:	3e860613          	addi	a2,a2,1000 # ffffffffc0206a08 <commands+0x6b0>
ffffffffc0201628:	0c100593          	li	a1,193
ffffffffc020162c:	00005517          	auipc	a0,0x5
ffffffffc0201630:	3f450513          	addi	a0,a0,1012 # ffffffffc0206a20 <commands+0x6c8>
ffffffffc0201634:	e1bfe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(page2pa(p2) < npage * PGSIZE);
ffffffffc0201638:	00005697          	auipc	a3,0x5
ffffffffc020163c:	52868693          	addi	a3,a3,1320 # ffffffffc0206b60 <commands+0x808>
ffffffffc0201640:	00005617          	auipc	a2,0x5
ffffffffc0201644:	3c860613          	addi	a2,a2,968 # ffffffffc0206a08 <commands+0x6b0>
ffffffffc0201648:	0b800593          	li	a1,184
ffffffffc020164c:	00005517          	auipc	a0,0x5
ffffffffc0201650:	3d450513          	addi	a0,a0,980 # ffffffffc0206a20 <commands+0x6c8>
ffffffffc0201654:	dfbfe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(p0 != NULL);
ffffffffc0201658:	00005697          	auipc	a3,0x5
ffffffffc020165c:	59868693          	addi	a3,a3,1432 # ffffffffc0206bf0 <commands+0x898>
ffffffffc0201660:	00005617          	auipc	a2,0x5
ffffffffc0201664:	3a860613          	addi	a2,a2,936 # ffffffffc0206a08 <commands+0x6b0>
ffffffffc0201668:	0f000593          	li	a1,240
ffffffffc020166c:	00005517          	auipc	a0,0x5
ffffffffc0201670:	3b450513          	addi	a0,a0,948 # ffffffffc0206a20 <commands+0x6c8>
ffffffffc0201674:	ddbfe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(nr_free == 0);
ffffffffc0201678:	00005697          	auipc	a3,0x5
ffffffffc020167c:	56868693          	addi	a3,a3,1384 # ffffffffc0206be0 <commands+0x888>
ffffffffc0201680:	00005617          	auipc	a2,0x5
ffffffffc0201684:	38860613          	addi	a2,a2,904 # ffffffffc0206a08 <commands+0x6b0>
ffffffffc0201688:	0d500593          	li	a1,213
ffffffffc020168c:	00005517          	auipc	a0,0x5
ffffffffc0201690:	39450513          	addi	a0,a0,916 # ffffffffc0206a20 <commands+0x6c8>
ffffffffc0201694:	dbbfe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(alloc_page() == NULL);
ffffffffc0201698:	00005697          	auipc	a3,0x5
ffffffffc020169c:	4e868693          	addi	a3,a3,1256 # ffffffffc0206b80 <commands+0x828>
ffffffffc02016a0:	00005617          	auipc	a2,0x5
ffffffffc02016a4:	36860613          	addi	a2,a2,872 # ffffffffc0206a08 <commands+0x6b0>
ffffffffc02016a8:	0d300593          	li	a1,211
ffffffffc02016ac:	00005517          	auipc	a0,0x5
ffffffffc02016b0:	37450513          	addi	a0,a0,884 # ffffffffc0206a20 <commands+0x6c8>
ffffffffc02016b4:	d9bfe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert((p = alloc_page()) == p0);
ffffffffc02016b8:	00005697          	auipc	a3,0x5
ffffffffc02016bc:	50868693          	addi	a3,a3,1288 # ffffffffc0206bc0 <commands+0x868>
ffffffffc02016c0:	00005617          	auipc	a2,0x5
ffffffffc02016c4:	34860613          	addi	a2,a2,840 # ffffffffc0206a08 <commands+0x6b0>
ffffffffc02016c8:	0d200593          	li	a1,210
ffffffffc02016cc:	00005517          	auipc	a0,0x5
ffffffffc02016d0:	35450513          	addi	a0,a0,852 # ffffffffc0206a20 <commands+0x6c8>
ffffffffc02016d4:	d7bfe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert((p0 = alloc_page()) != NULL);
ffffffffc02016d8:	00005697          	auipc	a3,0x5
ffffffffc02016dc:	38068693          	addi	a3,a3,896 # ffffffffc0206a58 <commands+0x700>
ffffffffc02016e0:	00005617          	auipc	a2,0x5
ffffffffc02016e4:	32860613          	addi	a2,a2,808 # ffffffffc0206a08 <commands+0x6b0>
ffffffffc02016e8:	0af00593          	li	a1,175
ffffffffc02016ec:	00005517          	auipc	a0,0x5
ffffffffc02016f0:	33450513          	addi	a0,a0,820 # ffffffffc0206a20 <commands+0x6c8>
ffffffffc02016f4:	d5bfe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(alloc_page() == NULL);
ffffffffc02016f8:	00005697          	auipc	a3,0x5
ffffffffc02016fc:	48868693          	addi	a3,a3,1160 # ffffffffc0206b80 <commands+0x828>
ffffffffc0201700:	00005617          	auipc	a2,0x5
ffffffffc0201704:	30860613          	addi	a2,a2,776 # ffffffffc0206a08 <commands+0x6b0>
ffffffffc0201708:	0cc00593          	li	a1,204
ffffffffc020170c:	00005517          	auipc	a0,0x5
ffffffffc0201710:	31450513          	addi	a0,a0,788 # ffffffffc0206a20 <commands+0x6c8>
ffffffffc0201714:	d3bfe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert((p2 = alloc_page()) != NULL);
ffffffffc0201718:	00005697          	auipc	a3,0x5
ffffffffc020171c:	38068693          	addi	a3,a3,896 # ffffffffc0206a98 <commands+0x740>
ffffffffc0201720:	00005617          	auipc	a2,0x5
ffffffffc0201724:	2e860613          	addi	a2,a2,744 # ffffffffc0206a08 <commands+0x6b0>
ffffffffc0201728:	0ca00593          	li	a1,202
ffffffffc020172c:	00005517          	auipc	a0,0x5
ffffffffc0201730:	2f450513          	addi	a0,a0,756 # ffffffffc0206a20 <commands+0x6c8>
ffffffffc0201734:	d1bfe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert((p1 = alloc_page()) != NULL);
ffffffffc0201738:	00005697          	auipc	a3,0x5
ffffffffc020173c:	34068693          	addi	a3,a3,832 # ffffffffc0206a78 <commands+0x720>
ffffffffc0201740:	00005617          	auipc	a2,0x5
ffffffffc0201744:	2c860613          	addi	a2,a2,712 # ffffffffc0206a08 <commands+0x6b0>
ffffffffc0201748:	0c900593          	li	a1,201
ffffffffc020174c:	00005517          	auipc	a0,0x5
ffffffffc0201750:	2d450513          	addi	a0,a0,724 # ffffffffc0206a20 <commands+0x6c8>
ffffffffc0201754:	cfbfe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert((p2 = alloc_page()) != NULL);
ffffffffc0201758:	00005697          	auipc	a3,0x5
ffffffffc020175c:	34068693          	addi	a3,a3,832 # ffffffffc0206a98 <commands+0x740>
ffffffffc0201760:	00005617          	auipc	a2,0x5
ffffffffc0201764:	2a860613          	addi	a2,a2,680 # ffffffffc0206a08 <commands+0x6b0>
ffffffffc0201768:	0b100593          	li	a1,177
ffffffffc020176c:	00005517          	auipc	a0,0x5
ffffffffc0201770:	2b450513          	addi	a0,a0,692 # ffffffffc0206a20 <commands+0x6c8>
ffffffffc0201774:	cdbfe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(count == 0);
ffffffffc0201778:	00005697          	auipc	a3,0x5
ffffffffc020177c:	5c868693          	addi	a3,a3,1480 # ffffffffc0206d40 <commands+0x9e8>
ffffffffc0201780:	00005617          	auipc	a2,0x5
ffffffffc0201784:	28860613          	addi	a2,a2,648 # ffffffffc0206a08 <commands+0x6b0>
ffffffffc0201788:	11e00593          	li	a1,286
ffffffffc020178c:	00005517          	auipc	a0,0x5
ffffffffc0201790:	29450513          	addi	a0,a0,660 # ffffffffc0206a20 <commands+0x6c8>
ffffffffc0201794:	cbbfe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(nr_free == 0);
ffffffffc0201798:	00005697          	auipc	a3,0x5
ffffffffc020179c:	44868693          	addi	a3,a3,1096 # ffffffffc0206be0 <commands+0x888>
ffffffffc02017a0:	00005617          	auipc	a2,0x5
ffffffffc02017a4:	26860613          	addi	a2,a2,616 # ffffffffc0206a08 <commands+0x6b0>
ffffffffc02017a8:	11200593          	li	a1,274
ffffffffc02017ac:	00005517          	auipc	a0,0x5
ffffffffc02017b0:	27450513          	addi	a0,a0,628 # ffffffffc0206a20 <commands+0x6c8>
ffffffffc02017b4:	c9bfe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(alloc_page() == NULL);
ffffffffc02017b8:	00005697          	auipc	a3,0x5
ffffffffc02017bc:	3c868693          	addi	a3,a3,968 # ffffffffc0206b80 <commands+0x828>
ffffffffc02017c0:	00005617          	auipc	a2,0x5
ffffffffc02017c4:	24860613          	addi	a2,a2,584 # ffffffffc0206a08 <commands+0x6b0>
ffffffffc02017c8:	11000593          	li	a1,272
ffffffffc02017cc:	00005517          	auipc	a0,0x5
ffffffffc02017d0:	25450513          	addi	a0,a0,596 # ffffffffc0206a20 <commands+0x6c8>
ffffffffc02017d4:	c7bfe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(page2pa(p1) < npage * PGSIZE);
ffffffffc02017d8:	00005697          	auipc	a3,0x5
ffffffffc02017dc:	36868693          	addi	a3,a3,872 # ffffffffc0206b40 <commands+0x7e8>
ffffffffc02017e0:	00005617          	auipc	a2,0x5
ffffffffc02017e4:	22860613          	addi	a2,a2,552 # ffffffffc0206a08 <commands+0x6b0>
ffffffffc02017e8:	0b700593          	li	a1,183
ffffffffc02017ec:	00005517          	auipc	a0,0x5
ffffffffc02017f0:	23450513          	addi	a0,a0,564 # ffffffffc0206a20 <commands+0x6c8>
ffffffffc02017f4:	c5bfe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert((p0 = alloc_pages(2)) == p2 + 1);
ffffffffc02017f8:	00005697          	auipc	a3,0x5
ffffffffc02017fc:	50868693          	addi	a3,a3,1288 # ffffffffc0206d00 <commands+0x9a8>
ffffffffc0201800:	00005617          	auipc	a2,0x5
ffffffffc0201804:	20860613          	addi	a2,a2,520 # ffffffffc0206a08 <commands+0x6b0>
ffffffffc0201808:	10a00593          	li	a1,266
ffffffffc020180c:	00005517          	auipc	a0,0x5
ffffffffc0201810:	21450513          	addi	a0,a0,532 # ffffffffc0206a20 <commands+0x6c8>
ffffffffc0201814:	c3bfe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert((p0 = alloc_page()) == p2 - 1);
ffffffffc0201818:	00005697          	auipc	a3,0x5
ffffffffc020181c:	4c868693          	addi	a3,a3,1224 # ffffffffc0206ce0 <commands+0x988>
ffffffffc0201820:	00005617          	auipc	a2,0x5
ffffffffc0201824:	1e860613          	addi	a2,a2,488 # ffffffffc0206a08 <commands+0x6b0>
ffffffffc0201828:	10800593          	li	a1,264
ffffffffc020182c:	00005517          	auipc	a0,0x5
ffffffffc0201830:	1f450513          	addi	a0,a0,500 # ffffffffc0206a20 <commands+0x6c8>
ffffffffc0201834:	c1bfe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(PageProperty(p1) && p1->property == 3);
ffffffffc0201838:	00005697          	auipc	a3,0x5
ffffffffc020183c:	48068693          	addi	a3,a3,1152 # ffffffffc0206cb8 <commands+0x960>
ffffffffc0201840:	00005617          	auipc	a2,0x5
ffffffffc0201844:	1c860613          	addi	a2,a2,456 # ffffffffc0206a08 <commands+0x6b0>
ffffffffc0201848:	10600593          	li	a1,262
ffffffffc020184c:	00005517          	auipc	a0,0x5
ffffffffc0201850:	1d450513          	addi	a0,a0,468 # ffffffffc0206a20 <commands+0x6c8>
ffffffffc0201854:	bfbfe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(PageProperty(p0) && p0->property == 1);
ffffffffc0201858:	00005697          	auipc	a3,0x5
ffffffffc020185c:	43868693          	addi	a3,a3,1080 # ffffffffc0206c90 <commands+0x938>
ffffffffc0201860:	00005617          	auipc	a2,0x5
ffffffffc0201864:	1a860613          	addi	a2,a2,424 # ffffffffc0206a08 <commands+0x6b0>
ffffffffc0201868:	10500593          	li	a1,261
ffffffffc020186c:	00005517          	auipc	a0,0x5
ffffffffc0201870:	1b450513          	addi	a0,a0,436 # ffffffffc0206a20 <commands+0x6c8>
ffffffffc0201874:	bdbfe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(p0 + 2 == p1);
ffffffffc0201878:	00005697          	auipc	a3,0x5
ffffffffc020187c:	40868693          	addi	a3,a3,1032 # ffffffffc0206c80 <commands+0x928>
ffffffffc0201880:	00005617          	auipc	a2,0x5
ffffffffc0201884:	18860613          	addi	a2,a2,392 # ffffffffc0206a08 <commands+0x6b0>
ffffffffc0201888:	10000593          	li	a1,256
ffffffffc020188c:	00005517          	auipc	a0,0x5
ffffffffc0201890:	19450513          	addi	a0,a0,404 # ffffffffc0206a20 <commands+0x6c8>
ffffffffc0201894:	bbbfe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(alloc_page() == NULL);
ffffffffc0201898:	00005697          	auipc	a3,0x5
ffffffffc020189c:	2e868693          	addi	a3,a3,744 # ffffffffc0206b80 <commands+0x828>
ffffffffc02018a0:	00005617          	auipc	a2,0x5
ffffffffc02018a4:	16860613          	addi	a2,a2,360 # ffffffffc0206a08 <commands+0x6b0>
ffffffffc02018a8:	0ff00593          	li	a1,255
ffffffffc02018ac:	00005517          	auipc	a0,0x5
ffffffffc02018b0:	17450513          	addi	a0,a0,372 # ffffffffc0206a20 <commands+0x6c8>
ffffffffc02018b4:	b9bfe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert((p1 = alloc_pages(3)) != NULL);
ffffffffc02018b8:	00005697          	auipc	a3,0x5
ffffffffc02018bc:	3a868693          	addi	a3,a3,936 # ffffffffc0206c60 <commands+0x908>
ffffffffc02018c0:	00005617          	auipc	a2,0x5
ffffffffc02018c4:	14860613          	addi	a2,a2,328 # ffffffffc0206a08 <commands+0x6b0>
ffffffffc02018c8:	0fe00593          	li	a1,254
ffffffffc02018cc:	00005517          	auipc	a0,0x5
ffffffffc02018d0:	15450513          	addi	a0,a0,340 # ffffffffc0206a20 <commands+0x6c8>
ffffffffc02018d4:	b7bfe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(PageProperty(p0 + 2) && p0[2].property == 3);
ffffffffc02018d8:	00005697          	auipc	a3,0x5
ffffffffc02018dc:	35868693          	addi	a3,a3,856 # ffffffffc0206c30 <commands+0x8d8>
ffffffffc02018e0:	00005617          	auipc	a2,0x5
ffffffffc02018e4:	12860613          	addi	a2,a2,296 # ffffffffc0206a08 <commands+0x6b0>
ffffffffc02018e8:	0fd00593          	li	a1,253
ffffffffc02018ec:	00005517          	auipc	a0,0x5
ffffffffc02018f0:	13450513          	addi	a0,a0,308 # ffffffffc0206a20 <commands+0x6c8>
ffffffffc02018f4:	b5bfe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(alloc_pages(4) == NULL);
ffffffffc02018f8:	00005697          	auipc	a3,0x5
ffffffffc02018fc:	32068693          	addi	a3,a3,800 # ffffffffc0206c18 <commands+0x8c0>
ffffffffc0201900:	00005617          	auipc	a2,0x5
ffffffffc0201904:	10860613          	addi	a2,a2,264 # ffffffffc0206a08 <commands+0x6b0>
ffffffffc0201908:	0fc00593          	li	a1,252
ffffffffc020190c:	00005517          	auipc	a0,0x5
ffffffffc0201910:	11450513          	addi	a0,a0,276 # ffffffffc0206a20 <commands+0x6c8>
ffffffffc0201914:	b3bfe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(alloc_page() == NULL);
ffffffffc0201918:	00005697          	auipc	a3,0x5
ffffffffc020191c:	26868693          	addi	a3,a3,616 # ffffffffc0206b80 <commands+0x828>
ffffffffc0201920:	00005617          	auipc	a2,0x5
ffffffffc0201924:	0e860613          	addi	a2,a2,232 # ffffffffc0206a08 <commands+0x6b0>
ffffffffc0201928:	0f600593          	li	a1,246
ffffffffc020192c:	00005517          	auipc	a0,0x5
ffffffffc0201930:	0f450513          	addi	a0,a0,244 # ffffffffc0206a20 <commands+0x6c8>
ffffffffc0201934:	b1bfe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(!PageProperty(p0));
ffffffffc0201938:	00005697          	auipc	a3,0x5
ffffffffc020193c:	2c868693          	addi	a3,a3,712 # ffffffffc0206c00 <commands+0x8a8>
ffffffffc0201940:	00005617          	auipc	a2,0x5
ffffffffc0201944:	0c860613          	addi	a2,a2,200 # ffffffffc0206a08 <commands+0x6b0>
ffffffffc0201948:	0f100593          	li	a1,241
ffffffffc020194c:	00005517          	auipc	a0,0x5
ffffffffc0201950:	0d450513          	addi	a0,a0,212 # ffffffffc0206a20 <commands+0x6c8>
ffffffffc0201954:	afbfe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert((p0 = alloc_pages(5)) != NULL);
ffffffffc0201958:	00005697          	auipc	a3,0x5
ffffffffc020195c:	3c868693          	addi	a3,a3,968 # ffffffffc0206d20 <commands+0x9c8>
ffffffffc0201960:	00005617          	auipc	a2,0x5
ffffffffc0201964:	0a860613          	addi	a2,a2,168 # ffffffffc0206a08 <commands+0x6b0>
ffffffffc0201968:	10f00593          	li	a1,271
ffffffffc020196c:	00005517          	auipc	a0,0x5
ffffffffc0201970:	0b450513          	addi	a0,a0,180 # ffffffffc0206a20 <commands+0x6c8>
ffffffffc0201974:	adbfe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(total == 0);
ffffffffc0201978:	00005697          	auipc	a3,0x5
ffffffffc020197c:	3d868693          	addi	a3,a3,984 # ffffffffc0206d50 <commands+0x9f8>
ffffffffc0201980:	00005617          	auipc	a2,0x5
ffffffffc0201984:	08860613          	addi	a2,a2,136 # ffffffffc0206a08 <commands+0x6b0>
ffffffffc0201988:	11f00593          	li	a1,287
ffffffffc020198c:	00005517          	auipc	a0,0x5
ffffffffc0201990:	09450513          	addi	a0,a0,148 # ffffffffc0206a20 <commands+0x6c8>
ffffffffc0201994:	abbfe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(total == nr_free_pages());
ffffffffc0201998:	00005697          	auipc	a3,0x5
ffffffffc020199c:	0a068693          	addi	a3,a3,160 # ffffffffc0206a38 <commands+0x6e0>
ffffffffc02019a0:	00005617          	auipc	a2,0x5
ffffffffc02019a4:	06860613          	addi	a2,a2,104 # ffffffffc0206a08 <commands+0x6b0>
ffffffffc02019a8:	0eb00593          	li	a1,235
ffffffffc02019ac:	00005517          	auipc	a0,0x5
ffffffffc02019b0:	07450513          	addi	a0,a0,116 # ffffffffc0206a20 <commands+0x6c8>
ffffffffc02019b4:	a9bfe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert((p1 = alloc_page()) != NULL);
ffffffffc02019b8:	00005697          	auipc	a3,0x5
ffffffffc02019bc:	0c068693          	addi	a3,a3,192 # ffffffffc0206a78 <commands+0x720>
ffffffffc02019c0:	00005617          	auipc	a2,0x5
ffffffffc02019c4:	04860613          	addi	a2,a2,72 # ffffffffc0206a08 <commands+0x6b0>
ffffffffc02019c8:	0b000593          	li	a1,176
ffffffffc02019cc:	00005517          	auipc	a0,0x5
ffffffffc02019d0:	05450513          	addi	a0,a0,84 # ffffffffc0206a20 <commands+0x6c8>
ffffffffc02019d4:	a7bfe0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc02019d8 <default_free_pages>:
default_free_pages(struct Page *base, size_t n) {
ffffffffc02019d8:	1141                	addi	sp,sp,-16
ffffffffc02019da:	e406                	sd	ra,8(sp)
    assert(n > 0);
ffffffffc02019dc:	14058163          	beqz	a1,ffffffffc0201b1e <default_free_pages+0x146>
    for (; p != base + n; p ++) {
ffffffffc02019e0:	00659693          	slli	a3,a1,0x6
ffffffffc02019e4:	96aa                	add	a3,a3,a0
ffffffffc02019e6:	87aa                	mv	a5,a0
ffffffffc02019e8:	02d50263          	beq	a0,a3,ffffffffc0201a0c <default_free_pages+0x34>
ffffffffc02019ec:	6798                	ld	a4,8(a5)
ffffffffc02019ee:	8b05                	andi	a4,a4,1
        assert(!PageReserved(p) && !PageProperty(p));
ffffffffc02019f0:	10071763          	bnez	a4,ffffffffc0201afe <default_free_pages+0x126>
ffffffffc02019f4:	6798                	ld	a4,8(a5)
ffffffffc02019f6:	8b09                	andi	a4,a4,2
ffffffffc02019f8:	10071363          	bnez	a4,ffffffffc0201afe <default_free_pages+0x126>
        p->flags = 0;
ffffffffc02019fc:	0007b423          	sd	zero,8(a5)
}

static inline void
set_page_ref(struct Page *page, int val)
{
    page->ref = val;
ffffffffc0201a00:	0007a023          	sw	zero,0(a5)
    for (; p != base + n; p ++) {
ffffffffc0201a04:	04078793          	addi	a5,a5,64
ffffffffc0201a08:	fed792e3          	bne	a5,a3,ffffffffc02019ec <default_free_pages+0x14>
    base->property = n;
ffffffffc0201a0c:	2581                	sext.w	a1,a1
ffffffffc0201a0e:	c90c                	sw	a1,16(a0)
    SetPageProperty(base);
ffffffffc0201a10:	00850813          	addi	a6,a0,8
    __op_bit(or, __NOP, nr, ((volatile unsigned long *)addr));
ffffffffc0201a14:	4789                	li	a5,2
ffffffffc0201a16:	40f8302f          	amoor.d	zero,a5,(a6)
    nr_free += n;
ffffffffc0201a1a:	000ad617          	auipc	a2,0xad
ffffffffc0201a1e:	be660613          	addi	a2,a2,-1050 # ffffffffc02ae600 <free_area>
ffffffffc0201a22:	4a18                	lw	a4,16(a2)
    return list->next == list;
ffffffffc0201a24:	661c                	ld	a5,8(a2)
ffffffffc0201a26:	9db9                	addw	a1,a1,a4
ffffffffc0201a28:	ca0c                	sw	a1,16(a2)
    if (list_empty(&free_list)) {
ffffffffc0201a2a:	00c79763          	bne	a5,a2,ffffffffc0201a38 <default_free_pages+0x60>
ffffffffc0201a2e:	a8b1                	j	ffffffffc0201a8a <default_free_pages+0xb2>
    return listelm->next;
ffffffffc0201a30:	6794                	ld	a3,8(a5)
            } else if (list_next(le) == &free_list) {
ffffffffc0201a32:	06c68563          	beq	a3,a2,ffffffffc0201a9c <default_free_pages+0xc4>
ffffffffc0201a36:	87b6                	mv	a5,a3
            struct Page* page = le2page(le, page_link);
ffffffffc0201a38:	fe878713          	addi	a4,a5,-24
ffffffffc0201a3c:	86ba                	mv	a3,a4
            if (base < page) {
ffffffffc0201a3e:	fee579e3          	bgeu	a0,a4,ffffffffc0201a30 <default_free_pages+0x58>
    __list_add(elm, listelm->prev, listelm);
ffffffffc0201a42:	638c                	ld	a1,0(a5)
                list_add_before(le, &(base->page_link));
ffffffffc0201a44:	01850713          	addi	a4,a0,24
 * This is only for internal list manipulation where we know
 * the prev/next entries already!
 * */
static inline void
__list_add(list_entry_t *elm, list_entry_t *prev, list_entry_t *next) {
    prev->next = next->prev = elm;
ffffffffc0201a48:	e398                	sd	a4,0(a5)
ffffffffc0201a4a:	e598                	sd	a4,8(a1)
    elm->next = next;
ffffffffc0201a4c:	f11c                	sd	a5,32(a0)
    elm->prev = prev;
ffffffffc0201a4e:	ed0c                	sd	a1,24(a0)
    if (le != &free_list) {//free list是哨兵节点
ffffffffc0201a50:	02c58263          	beq	a1,a2,ffffffffc0201a74 <default_free_pages+0x9c>
        if (p + p->property == base) {
ffffffffc0201a54:	ff85a683          	lw	a3,-8(a1)
        p = le2page(le, page_link);
ffffffffc0201a58:	fe858713          	addi	a4,a1,-24
        if (p + p->property == base) {
ffffffffc0201a5c:	02069893          	slli	a7,a3,0x20
ffffffffc0201a60:	01a8d793          	srli	a5,a7,0x1a
ffffffffc0201a64:	97ba                	add	a5,a5,a4
ffffffffc0201a66:	04f50b63          	beq	a0,a5,ffffffffc0201abc <default_free_pages+0xe4>
    return listelm->next;
ffffffffc0201a6a:	711c                	ld	a5,32(a0)
    if (le != &free_list) {//同理判断，因为使用循环链表，因为不用额外判断空和边界，使得代码更简洁
ffffffffc0201a6c:	fe878693          	addi	a3,a5,-24
ffffffffc0201a70:	00c78a63          	beq	a5,a2,ffffffffc0201a84 <default_free_pages+0xac>
        if (base + base->property == p) {
ffffffffc0201a74:	4910                	lw	a2,16(a0)
ffffffffc0201a76:	02061593          	slli	a1,a2,0x20
ffffffffc0201a7a:	01a5d713          	srli	a4,a1,0x1a
ffffffffc0201a7e:	972a                	add	a4,a4,a0
ffffffffc0201a80:	04e68f63          	beq	a3,a4,ffffffffc0201ade <default_free_pages+0x106>
}
ffffffffc0201a84:	60a2                	ld	ra,8(sp)
ffffffffc0201a86:	0141                	addi	sp,sp,16
ffffffffc0201a88:	8082                	ret
ffffffffc0201a8a:	60a2                	ld	ra,8(sp)
        list_add(&free_list, &(base->page_link));
ffffffffc0201a8c:	01850713          	addi	a4,a0,24
    prev->next = next->prev = elm;
ffffffffc0201a90:	e398                	sd	a4,0(a5)
ffffffffc0201a92:	e798                	sd	a4,8(a5)
    elm->next = next;
ffffffffc0201a94:	f11c                	sd	a5,32(a0)
    elm->prev = prev;
ffffffffc0201a96:	ed1c                	sd	a5,24(a0)
}
ffffffffc0201a98:	0141                	addi	sp,sp,16
ffffffffc0201a9a:	8082                	ret
                list_add(le, &(base->page_link));
ffffffffc0201a9c:	01850693          	addi	a3,a0,24
ffffffffc0201aa0:	85be                	mv	a1,a5
    prev->next = next->prev = elm;
ffffffffc0201aa2:	e794                	sd	a3,8(a5)
ffffffffc0201aa4:	e214                	sd	a3,0(a2)
        if (p + p->property == base) {
ffffffffc0201aa6:	ff85a683          	lw	a3,-8(a1)
    elm->prev = prev;
ffffffffc0201aaa:	ed1c                	sd	a5,24(a0)
    elm->next = next;
ffffffffc0201aac:	f110                	sd	a2,32(a0)
ffffffffc0201aae:	02069893          	slli	a7,a3,0x20
ffffffffc0201ab2:	01a8d793          	srli	a5,a7,0x1a
ffffffffc0201ab6:	97ba                	add	a5,a5,a4
ffffffffc0201ab8:	faf519e3          	bne	a0,a5,ffffffffc0201a6a <default_free_pages+0x92>
            p->property += base->property;
ffffffffc0201abc:	491c                	lw	a5,16(a0)
ffffffffc0201abe:	9ebd                	addw	a3,a3,a5
ffffffffc0201ac0:	fed5ac23          	sw	a3,-8(a1)
    __op_bit(and, __NOT, nr, ((volatile unsigned long *)addr));
ffffffffc0201ac4:	57f5                	li	a5,-3
ffffffffc0201ac6:	60f8302f          	amoand.d	zero,a5,(a6)
    __list_del(listelm->prev, listelm->next);
ffffffffc0201aca:	01853803          	ld	a6,24(a0)
ffffffffc0201ace:	7114                	ld	a3,32(a0)
            base = p;
ffffffffc0201ad0:	853a                	mv	a0,a4
 * This is only for internal list manipulation where we know
 * the prev/next entries already!
 * */
static inline void
__list_del(list_entry_t *prev, list_entry_t *next) {
    prev->next = next;
ffffffffc0201ad2:	00d83423          	sd	a3,8(a6)
    return listelm->next;
ffffffffc0201ad6:	659c                	ld	a5,8(a1)
    next->prev = prev;
ffffffffc0201ad8:	0106b023          	sd	a6,0(a3)
ffffffffc0201adc:	bf41                	j	ffffffffc0201a6c <default_free_pages+0x94>
            base->property += p->property;
ffffffffc0201ade:	ff87a703          	lw	a4,-8(a5)
ffffffffc0201ae2:	ff078693          	addi	a3,a5,-16
ffffffffc0201ae6:	9e39                	addw	a2,a2,a4
ffffffffc0201ae8:	c910                	sw	a2,16(a0)
ffffffffc0201aea:	5775                	li	a4,-3
ffffffffc0201aec:	60e6b02f          	amoand.d	zero,a4,(a3)
    __list_del(listelm->prev, listelm->next);
ffffffffc0201af0:	6398                	ld	a4,0(a5)
ffffffffc0201af2:	679c                	ld	a5,8(a5)
}
ffffffffc0201af4:	60a2                	ld	ra,8(sp)
    prev->next = next;
ffffffffc0201af6:	e71c                	sd	a5,8(a4)
    next->prev = prev;
ffffffffc0201af8:	e398                	sd	a4,0(a5)
ffffffffc0201afa:	0141                	addi	sp,sp,16
ffffffffc0201afc:	8082                	ret
        assert(!PageReserved(p) && !PageProperty(p));
ffffffffc0201afe:	00005697          	auipc	a3,0x5
ffffffffc0201b02:	26a68693          	addi	a3,a3,618 # ffffffffc0206d68 <commands+0xa10>
ffffffffc0201b06:	00005617          	auipc	a2,0x5
ffffffffc0201b0a:	f0260613          	addi	a2,a2,-254 # ffffffffc0206a08 <commands+0x6b0>
ffffffffc0201b0e:	07000593          	li	a1,112
ffffffffc0201b12:	00005517          	auipc	a0,0x5
ffffffffc0201b16:	f0e50513          	addi	a0,a0,-242 # ffffffffc0206a20 <commands+0x6c8>
ffffffffc0201b1a:	935fe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(n > 0);
ffffffffc0201b1e:	00005697          	auipc	a3,0x5
ffffffffc0201b22:	24268693          	addi	a3,a3,578 # ffffffffc0206d60 <commands+0xa08>
ffffffffc0201b26:	00005617          	auipc	a2,0x5
ffffffffc0201b2a:	ee260613          	addi	a2,a2,-286 # ffffffffc0206a08 <commands+0x6b0>
ffffffffc0201b2e:	06d00593          	li	a1,109
ffffffffc0201b32:	00005517          	auipc	a0,0x5
ffffffffc0201b36:	eee50513          	addi	a0,a0,-274 # ffffffffc0206a20 <commands+0x6c8>
ffffffffc0201b3a:	915fe0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc0201b3e <default_alloc_pages>:
    assert(n > 0);
ffffffffc0201b3e:	c941                	beqz	a0,ffffffffc0201bce <default_alloc_pages+0x90>
    if (n > nr_free) {
ffffffffc0201b40:	000ad597          	auipc	a1,0xad
ffffffffc0201b44:	ac058593          	addi	a1,a1,-1344 # ffffffffc02ae600 <free_area>
ffffffffc0201b48:	0105a803          	lw	a6,16(a1)
ffffffffc0201b4c:	872a                	mv	a4,a0
ffffffffc0201b4e:	02081793          	slli	a5,a6,0x20
ffffffffc0201b52:	9381                	srli	a5,a5,0x20
ffffffffc0201b54:	00a7ee63          	bltu	a5,a0,ffffffffc0201b70 <default_alloc_pages+0x32>
    list_entry_t *le = &free_list;//使用le遍历所有free list
ffffffffc0201b58:	87ae                	mv	a5,a1
ffffffffc0201b5a:	a801                	j	ffffffffc0201b6a <default_alloc_pages+0x2c>
        if (p->property >= n) {
ffffffffc0201b5c:	ff87a683          	lw	a3,-8(a5)
ffffffffc0201b60:	02069613          	slli	a2,a3,0x20
ffffffffc0201b64:	9201                	srli	a2,a2,0x20
ffffffffc0201b66:	00e67763          	bgeu	a2,a4,ffffffffc0201b74 <default_alloc_pages+0x36>
    return listelm->next;
ffffffffc0201b6a:	679c                	ld	a5,8(a5)
    while ((le = list_next(le)) != &free_list) {
ffffffffc0201b6c:	feb798e3          	bne	a5,a1,ffffffffc0201b5c <default_alloc_pages+0x1e>
        return NULL;
ffffffffc0201b70:	4501                	li	a0,0
}
ffffffffc0201b72:	8082                	ret
    return listelm->prev;
ffffffffc0201b74:	0007b883          	ld	a7,0(a5)
    __list_del(listelm->prev, listelm->next);
ffffffffc0201b78:	0087b303          	ld	t1,8(a5)
        struct Page *p = le2page(le, page_link);//把头页的结点转成页指针
ffffffffc0201b7c:	fe878513          	addi	a0,a5,-24
            p->property = page->property - n;
ffffffffc0201b80:	00070e1b          	sext.w	t3,a4
    prev->next = next;
ffffffffc0201b84:	0068b423          	sd	t1,8(a7)
    next->prev = prev;
ffffffffc0201b88:	01133023          	sd	a7,0(t1)
        if (page->property > n) {
ffffffffc0201b8c:	02c77863          	bgeu	a4,a2,ffffffffc0201bbc <default_alloc_pages+0x7e>
            struct Page *p = page + n;
ffffffffc0201b90:	071a                	slli	a4,a4,0x6
ffffffffc0201b92:	972a                	add	a4,a4,a0
            p->property = page->property - n;
ffffffffc0201b94:	41c686bb          	subw	a3,a3,t3
ffffffffc0201b98:	cb14                	sw	a3,16(a4)
    __op_bit(or, __NOP, nr, ((volatile unsigned long *)addr));
ffffffffc0201b9a:	00870613          	addi	a2,a4,8 # 7fdff008 <_binary_obj___user_exit_out_size+0x7fdf3770>
ffffffffc0201b9e:	4689                	li	a3,2
ffffffffc0201ba0:	40d6302f          	amoor.d	zero,a3,(a2)
    __list_add(elm, listelm, listelm->next);
ffffffffc0201ba4:	0088b683          	ld	a3,8(a7)
            list_add(prev, &(p->page_link));
ffffffffc0201ba8:	01870613          	addi	a2,a4,24
        nr_free -= n;
ffffffffc0201bac:	0105a803          	lw	a6,16(a1)
    prev->next = next->prev = elm;
ffffffffc0201bb0:	e290                	sd	a2,0(a3)
ffffffffc0201bb2:	00c8b423          	sd	a2,8(a7)
    elm->next = next;
ffffffffc0201bb6:	f314                	sd	a3,32(a4)
    elm->prev = prev;
ffffffffc0201bb8:	01173c23          	sd	a7,24(a4)
ffffffffc0201bbc:	41c8083b          	subw	a6,a6,t3
ffffffffc0201bc0:	0105a823          	sw	a6,16(a1)
    __op_bit(and, __NOT, nr, ((volatile unsigned long *)addr));
ffffffffc0201bc4:	5775                	li	a4,-3
ffffffffc0201bc6:	17c1                	addi	a5,a5,-16
ffffffffc0201bc8:	60e7b02f          	amoand.d	zero,a4,(a5)
}
ffffffffc0201bcc:	8082                	ret
default_alloc_pages(size_t n) {
ffffffffc0201bce:	1141                	addi	sp,sp,-16
    assert(n > 0);
ffffffffc0201bd0:	00005697          	auipc	a3,0x5
ffffffffc0201bd4:	19068693          	addi	a3,a3,400 # ffffffffc0206d60 <commands+0xa08>
ffffffffc0201bd8:	00005617          	auipc	a2,0x5
ffffffffc0201bdc:	e3060613          	addi	a2,a2,-464 # ffffffffc0206a08 <commands+0x6b0>
ffffffffc0201be0:	04900593          	li	a1,73
ffffffffc0201be4:	00005517          	auipc	a0,0x5
ffffffffc0201be8:	e3c50513          	addi	a0,a0,-452 # ffffffffc0206a20 <commands+0x6c8>
default_alloc_pages(size_t n) {
ffffffffc0201bec:	e406                	sd	ra,8(sp)
    assert(n > 0);
ffffffffc0201bee:	861fe0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc0201bf2 <default_init_memmap>:
default_init_memmap(struct Page *base, size_t n) {
ffffffffc0201bf2:	1141                	addi	sp,sp,-16
ffffffffc0201bf4:	e406                	sd	ra,8(sp)
    assert(n > 0);
ffffffffc0201bf6:	c9d5                	beqz	a1,ffffffffc0201caa <default_init_memmap+0xb8>
    for (; p != base + n; p ++) {
ffffffffc0201bf8:	00659693          	slli	a3,a1,0x6
ffffffffc0201bfc:	96aa                	add	a3,a3,a0
ffffffffc0201bfe:	87aa                	mv	a5,a0
ffffffffc0201c00:	00d50f63          	beq	a0,a3,ffffffffc0201c1e <default_init_memmap+0x2c>
    return (((*(volatile unsigned long *)addr) >> nr) & 1);
ffffffffc0201c04:	6798                	ld	a4,8(a5)
ffffffffc0201c06:	8b05                	andi	a4,a4,1
        assert(PageReserved(p)); //断言是保留页（特殊的权限，保护不被随意修改），防止已经被伙伴系统接管
ffffffffc0201c08:	c349                	beqz	a4,ffffffffc0201c8a <default_init_memmap+0x98>
        p->flags = p->property = 0;//清零页的标志位集合，首页状态
ffffffffc0201c0a:	0007a823          	sw	zero,16(a5)
ffffffffc0201c0e:	0007b423          	sd	zero,8(a5)
ffffffffc0201c12:	0007a023          	sw	zero,0(a5)
    for (; p != base + n; p ++) {
ffffffffc0201c16:	04078793          	addi	a5,a5,64
ffffffffc0201c1a:	fed795e3          	bne	a5,a3,ffffffffc0201c04 <default_init_memmap+0x12>
    base->property = n;
ffffffffc0201c1e:	2581                	sext.w	a1,a1
ffffffffc0201c20:	c90c                	sw	a1,16(a0)
    __op_bit(or, __NOP, nr, ((volatile unsigned long *)addr));
ffffffffc0201c22:	4789                	li	a5,2
ffffffffc0201c24:	00850713          	addi	a4,a0,8
ffffffffc0201c28:	40f7302f          	amoor.d	zero,a5,(a4)
    nr_free += n;
ffffffffc0201c2c:	000ad697          	auipc	a3,0xad
ffffffffc0201c30:	9d468693          	addi	a3,a3,-1580 # ffffffffc02ae600 <free_area>
ffffffffc0201c34:	4a98                	lw	a4,16(a3)
    return list->next == list;
ffffffffc0201c36:	669c                	ld	a5,8(a3)
ffffffffc0201c38:	9db9                	addw	a1,a1,a4
ffffffffc0201c3a:	ca8c                	sw	a1,16(a3)
    if (list_empty(&free_list)) {
ffffffffc0201c3c:	00d79763          	bne	a5,a3,ffffffffc0201c4a <default_init_memmap+0x58>
ffffffffc0201c40:	a01d                	j	ffffffffc0201c66 <default_init_memmap+0x74>
    return listelm->next;
ffffffffc0201c42:	6798                	ld	a4,8(a5)
            } else if (list_next(le) == &free_list) { //如果都没有比base大的，就放在最后
ffffffffc0201c44:	02d70a63          	beq	a4,a3,ffffffffc0201c78 <default_init_memmap+0x86>
ffffffffc0201c48:	87ba                	mv	a5,a4
            struct Page* page = le2page(le, page_link);
ffffffffc0201c4a:	fe878713          	addi	a4,a5,-24
            if (base < page) {
ffffffffc0201c4e:	fee57ae3          	bgeu	a0,a4,ffffffffc0201c42 <default_init_memmap+0x50>
    __list_add(elm, listelm->prev, listelm);
ffffffffc0201c52:	6398                	ld	a4,0(a5)
                list_add_before(le, &(base->page_link));
ffffffffc0201c54:	01850693          	addi	a3,a0,24
    prev->next = next->prev = elm;
ffffffffc0201c58:	e394                	sd	a3,0(a5)
}
ffffffffc0201c5a:	60a2                	ld	ra,8(sp)
ffffffffc0201c5c:	e714                	sd	a3,8(a4)
    elm->next = next;
ffffffffc0201c5e:	f11c                	sd	a5,32(a0)
    elm->prev = prev;
ffffffffc0201c60:	ed18                	sd	a4,24(a0)
ffffffffc0201c62:	0141                	addi	sp,sp,16
ffffffffc0201c64:	8082                	ret
ffffffffc0201c66:	60a2                	ld	ra,8(sp)
        list_add(&free_list, &(base->page_link));
ffffffffc0201c68:	01850713          	addi	a4,a0,24
    prev->next = next->prev = elm;
ffffffffc0201c6c:	e398                	sd	a4,0(a5)
ffffffffc0201c6e:	e798                	sd	a4,8(a5)
    elm->next = next;
ffffffffc0201c70:	f11c                	sd	a5,32(a0)
    elm->prev = prev;
ffffffffc0201c72:	ed1c                	sd	a5,24(a0)
}
ffffffffc0201c74:	0141                	addi	sp,sp,16
ffffffffc0201c76:	8082                	ret
ffffffffc0201c78:	60a2                	ld	ra,8(sp)
                list_add(le, &(base->page_link));
ffffffffc0201c7a:	01850713          	addi	a4,a0,24
    prev->next = next->prev = elm;
ffffffffc0201c7e:	e798                	sd	a4,8(a5)
ffffffffc0201c80:	e298                	sd	a4,0(a3)
    elm->next = next;
ffffffffc0201c82:	f114                	sd	a3,32(a0)
    elm->prev = prev;
ffffffffc0201c84:	ed1c                	sd	a5,24(a0)
}
ffffffffc0201c86:	0141                	addi	sp,sp,16
ffffffffc0201c88:	8082                	ret
        assert(PageReserved(p)); //断言是保留页（特殊的权限，保护不被随意修改），防止已经被伙伴系统接管
ffffffffc0201c8a:	00005697          	auipc	a3,0x5
ffffffffc0201c8e:	10668693          	addi	a3,a3,262 # ffffffffc0206d90 <commands+0xa38>
ffffffffc0201c92:	00005617          	auipc	a2,0x5
ffffffffc0201c96:	d7660613          	addi	a2,a2,-650 # ffffffffc0206a08 <commands+0x6b0>
ffffffffc0201c9a:	02b00593          	li	a1,43
ffffffffc0201c9e:	00005517          	auipc	a0,0x5
ffffffffc0201ca2:	d8250513          	addi	a0,a0,-638 # ffffffffc0206a20 <commands+0x6c8>
ffffffffc0201ca6:	fa8fe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(n > 0);
ffffffffc0201caa:	00005697          	auipc	a3,0x5
ffffffffc0201cae:	0b668693          	addi	a3,a3,182 # ffffffffc0206d60 <commands+0xa08>
ffffffffc0201cb2:	00005617          	auipc	a2,0x5
ffffffffc0201cb6:	d5660613          	addi	a2,a2,-682 # ffffffffc0206a08 <commands+0x6b0>
ffffffffc0201cba:	02700593          	li	a1,39
ffffffffc0201cbe:	00005517          	auipc	a0,0x5
ffffffffc0201cc2:	d6250513          	addi	a0,a0,-670 # ffffffffc0206a20 <commands+0x6c8>
ffffffffc0201cc6:	f88fe0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc0201cca <slob_free>:
static void slob_free(void *block, int size)
{
	slob_t *cur, *b = (slob_t *)block;
	unsigned long flags;

	if (!block)
ffffffffc0201cca:	c94d                	beqz	a0,ffffffffc0201d7c <slob_free+0xb2>
{
ffffffffc0201ccc:	1141                	addi	sp,sp,-16
ffffffffc0201cce:	e022                	sd	s0,0(sp)
ffffffffc0201cd0:	e406                	sd	ra,8(sp)
ffffffffc0201cd2:	842a                	mv	s0,a0
		return;

	if (size)
ffffffffc0201cd4:	e9c1                	bnez	a1,ffffffffc0201d64 <slob_free+0x9a>
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0201cd6:	100027f3          	csrr	a5,sstatus
ffffffffc0201cda:	8b89                	andi	a5,a5,2
    return 0;
ffffffffc0201cdc:	4501                	li	a0,0
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0201cde:	ebd9                	bnez	a5,ffffffffc0201d74 <slob_free+0xaa>
		b->units = SLOB_UNITS(size);

	/* Find reinsertion point */
	spin_lock_irqsave(&slob_lock, flags);
	for (cur = slobfree; !(b > cur && b < cur->next); cur = cur->next)
ffffffffc0201ce0:	000ac617          	auipc	a2,0xac
ffffffffc0201ce4:	51060613          	addi	a2,a2,1296 # ffffffffc02ae1f0 <slobfree>
ffffffffc0201ce8:	621c                	ld	a5,0(a2)
		if (cur >= cur->next && (b > cur || b < cur->next))
ffffffffc0201cea:	873e                	mv	a4,a5
	for (cur = slobfree; !(b > cur && b < cur->next); cur = cur->next)
ffffffffc0201cec:	679c                	ld	a5,8(a5)
ffffffffc0201cee:	02877a63          	bgeu	a4,s0,ffffffffc0201d22 <slob_free+0x58>
ffffffffc0201cf2:	00f46463          	bltu	s0,a5,ffffffffc0201cfa <slob_free+0x30>
		if (cur >= cur->next && (b > cur || b < cur->next))
ffffffffc0201cf6:	fef76ae3          	bltu	a4,a5,ffffffffc0201cea <slob_free+0x20>
			break;

	if (b + b->units == cur->next)
ffffffffc0201cfa:	400c                	lw	a1,0(s0)
ffffffffc0201cfc:	00459693          	slli	a3,a1,0x4
ffffffffc0201d00:	96a2                	add	a3,a3,s0
ffffffffc0201d02:	02d78a63          	beq	a5,a3,ffffffffc0201d36 <slob_free+0x6c>
		b->next = cur->next->next;
	}
	else
		b->next = cur->next;

	if (cur + cur->units == b)
ffffffffc0201d06:	4314                	lw	a3,0(a4)
		b->next = cur->next;
ffffffffc0201d08:	e41c                	sd	a5,8(s0)
	if (cur + cur->units == b)
ffffffffc0201d0a:	00469793          	slli	a5,a3,0x4
ffffffffc0201d0e:	97ba                	add	a5,a5,a4
ffffffffc0201d10:	02f40e63          	beq	s0,a5,ffffffffc0201d4c <slob_free+0x82>
	{
		cur->units += b->units;
		cur->next = b->next;
	}
	else
		cur->next = b;
ffffffffc0201d14:	e700                	sd	s0,8(a4)

	slobfree = cur;
ffffffffc0201d16:	e218                	sd	a4,0(a2)
    if (flag)
ffffffffc0201d18:	e129                	bnez	a0,ffffffffc0201d5a <slob_free+0x90>

	spin_unlock_irqrestore(&slob_lock, flags);
}
ffffffffc0201d1a:	60a2                	ld	ra,8(sp)
ffffffffc0201d1c:	6402                	ld	s0,0(sp)
ffffffffc0201d1e:	0141                	addi	sp,sp,16
ffffffffc0201d20:	8082                	ret
		if (cur >= cur->next && (b > cur || b < cur->next))
ffffffffc0201d22:	fcf764e3          	bltu	a4,a5,ffffffffc0201cea <slob_free+0x20>
ffffffffc0201d26:	fcf472e3          	bgeu	s0,a5,ffffffffc0201cea <slob_free+0x20>
	if (b + b->units == cur->next)
ffffffffc0201d2a:	400c                	lw	a1,0(s0)
ffffffffc0201d2c:	00459693          	slli	a3,a1,0x4
ffffffffc0201d30:	96a2                	add	a3,a3,s0
ffffffffc0201d32:	fcd79ae3          	bne	a5,a3,ffffffffc0201d06 <slob_free+0x3c>
		b->units += cur->next->units;
ffffffffc0201d36:	4394                	lw	a3,0(a5)
		b->next = cur->next->next;
ffffffffc0201d38:	679c                	ld	a5,8(a5)
		b->units += cur->next->units;
ffffffffc0201d3a:	9db5                	addw	a1,a1,a3
ffffffffc0201d3c:	c00c                	sw	a1,0(s0)
	if (cur + cur->units == b)
ffffffffc0201d3e:	4314                	lw	a3,0(a4)
		b->next = cur->next->next;
ffffffffc0201d40:	e41c                	sd	a5,8(s0)
	if (cur + cur->units == b)
ffffffffc0201d42:	00469793          	slli	a5,a3,0x4
ffffffffc0201d46:	97ba                	add	a5,a5,a4
ffffffffc0201d48:	fcf416e3          	bne	s0,a5,ffffffffc0201d14 <slob_free+0x4a>
		cur->units += b->units;
ffffffffc0201d4c:	401c                	lw	a5,0(s0)
		cur->next = b->next;
ffffffffc0201d4e:	640c                	ld	a1,8(s0)
	slobfree = cur;
ffffffffc0201d50:	e218                	sd	a4,0(a2)
		cur->units += b->units;
ffffffffc0201d52:	9ebd                	addw	a3,a3,a5
ffffffffc0201d54:	c314                	sw	a3,0(a4)
		cur->next = b->next;
ffffffffc0201d56:	e70c                	sd	a1,8(a4)
ffffffffc0201d58:	d169                	beqz	a0,ffffffffc0201d1a <slob_free+0x50>
}
ffffffffc0201d5a:	6402                	ld	s0,0(sp)
ffffffffc0201d5c:	60a2                	ld	ra,8(sp)
ffffffffc0201d5e:	0141                	addi	sp,sp,16
        intr_enable();
ffffffffc0201d60:	c29fe06f          	j	ffffffffc0200988 <intr_enable>
		b->units = SLOB_UNITS(size);
ffffffffc0201d64:	25bd                	addiw	a1,a1,15
ffffffffc0201d66:	8191                	srli	a1,a1,0x4
ffffffffc0201d68:	c10c                	sw	a1,0(a0)
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0201d6a:	100027f3          	csrr	a5,sstatus
ffffffffc0201d6e:	8b89                	andi	a5,a5,2
    return 0;
ffffffffc0201d70:	4501                	li	a0,0
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0201d72:	d7bd                	beqz	a5,ffffffffc0201ce0 <slob_free+0x16>
        intr_disable();
ffffffffc0201d74:	c1bfe0ef          	jal	ra,ffffffffc020098e <intr_disable>
        return 1;
ffffffffc0201d78:	4505                	li	a0,1
ffffffffc0201d7a:	b79d                	j	ffffffffc0201ce0 <slob_free+0x16>
ffffffffc0201d7c:	8082                	ret

ffffffffc0201d7e <__slob_get_free_pages.constprop.0>:
	struct Page *page = alloc_pages(1 << order);
ffffffffc0201d7e:	4785                	li	a5,1
static void *__slob_get_free_pages(gfp_t gfp, int order)
ffffffffc0201d80:	1141                	addi	sp,sp,-16
	struct Page *page = alloc_pages(1 << order);
ffffffffc0201d82:	00a7953b          	sllw	a0,a5,a0
static void *__slob_get_free_pages(gfp_t gfp, int order)
ffffffffc0201d86:	e406                	sd	ra,8(sp)
	struct Page *page = alloc_pages(1 << order);
ffffffffc0201d88:	48e000ef          	jal	ra,ffffffffc0202216 <alloc_pages>
	if (!page)
ffffffffc0201d8c:	c91d                	beqz	a0,ffffffffc0201dc2 <__slob_get_free_pages.constprop.0+0x44>
    return page - pages + nbase;
ffffffffc0201d8e:	000b1697          	auipc	a3,0xb1
ffffffffc0201d92:	8f26b683          	ld	a3,-1806(a3) # ffffffffc02b2680 <pages>
ffffffffc0201d96:	8d15                	sub	a0,a0,a3
ffffffffc0201d98:	8519                	srai	a0,a0,0x6
ffffffffc0201d9a:	00006697          	auipc	a3,0x6
ffffffffc0201d9e:	4366b683          	ld	a3,1078(a3) # ffffffffc02081d0 <nbase>
ffffffffc0201da2:	9536                	add	a0,a0,a3
    return KADDR(page2pa(page));
ffffffffc0201da4:	00c51793          	slli	a5,a0,0xc
ffffffffc0201da8:	83b1                	srli	a5,a5,0xc
ffffffffc0201daa:	000b1717          	auipc	a4,0xb1
ffffffffc0201dae:	8ce73703          	ld	a4,-1842(a4) # ffffffffc02b2678 <npage>
    return page2ppn(page) << PGSHIFT;
ffffffffc0201db2:	0532                	slli	a0,a0,0xc
    return KADDR(page2pa(page));
ffffffffc0201db4:	00e7fa63          	bgeu	a5,a4,ffffffffc0201dc8 <__slob_get_free_pages.constprop.0+0x4a>
ffffffffc0201db8:	000b1697          	auipc	a3,0xb1
ffffffffc0201dbc:	8d86b683          	ld	a3,-1832(a3) # ffffffffc02b2690 <va_pa_offset>
ffffffffc0201dc0:	9536                	add	a0,a0,a3
}
ffffffffc0201dc2:	60a2                	ld	ra,8(sp)
ffffffffc0201dc4:	0141                	addi	sp,sp,16
ffffffffc0201dc6:	8082                	ret
ffffffffc0201dc8:	86aa                	mv	a3,a0
ffffffffc0201dca:	00005617          	auipc	a2,0x5
ffffffffc0201dce:	c0660613          	addi	a2,a2,-1018 # ffffffffc02069d0 <commands+0x678>
ffffffffc0201dd2:	07100593          	li	a1,113
ffffffffc0201dd6:	00005517          	auipc	a0,0x5
ffffffffc0201dda:	bca50513          	addi	a0,a0,-1078 # ffffffffc02069a0 <commands+0x648>
ffffffffc0201dde:	e70fe0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc0201de2 <slob_alloc.constprop.0>:
static void *slob_alloc(size_t size, gfp_t gfp, int align)
ffffffffc0201de2:	1101                	addi	sp,sp,-32
ffffffffc0201de4:	ec06                	sd	ra,24(sp)
ffffffffc0201de6:	e822                	sd	s0,16(sp)
ffffffffc0201de8:	e426                	sd	s1,8(sp)
ffffffffc0201dea:	e04a                	sd	s2,0(sp)
	assert((size + SLOB_UNIT) < PAGE_SIZE);
ffffffffc0201dec:	01050713          	addi	a4,a0,16
ffffffffc0201df0:	6785                	lui	a5,0x1
ffffffffc0201df2:	0cf77363          	bgeu	a4,a5,ffffffffc0201eb8 <slob_alloc.constprop.0+0xd6>
	int delta = 0, units = SLOB_UNITS(size);
ffffffffc0201df6:	00f50493          	addi	s1,a0,15
ffffffffc0201dfa:	8091                	srli	s1,s1,0x4
ffffffffc0201dfc:	2481                	sext.w	s1,s1
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0201dfe:	10002673          	csrr	a2,sstatus
ffffffffc0201e02:	8a09                	andi	a2,a2,2
ffffffffc0201e04:	e25d                	bnez	a2,ffffffffc0201eaa <slob_alloc.constprop.0+0xc8>
	prev = slobfree;
ffffffffc0201e06:	000ac917          	auipc	s2,0xac
ffffffffc0201e0a:	3ea90913          	addi	s2,s2,1002 # ffffffffc02ae1f0 <slobfree>
ffffffffc0201e0e:	00093683          	ld	a3,0(s2)
	for (cur = prev->next;; prev = cur, cur = cur->next)
ffffffffc0201e12:	669c                	ld	a5,8(a3)
		if (cur->units >= units + delta)
ffffffffc0201e14:	4398                	lw	a4,0(a5)
ffffffffc0201e16:	08975e63          	bge	a4,s1,ffffffffc0201eb2 <slob_alloc.constprop.0+0xd0>
		if (cur == slobfree)
ffffffffc0201e1a:	00f68b63          	beq	a3,a5,ffffffffc0201e30 <slob_alloc.constprop.0+0x4e>
	for (cur = prev->next;; prev = cur, cur = cur->next)
ffffffffc0201e1e:	6780                	ld	s0,8(a5)
		if (cur->units >= units + delta)
ffffffffc0201e20:	4018                	lw	a4,0(s0)
ffffffffc0201e22:	02975a63          	bge	a4,s1,ffffffffc0201e56 <slob_alloc.constprop.0+0x74>
		if (cur == slobfree)
ffffffffc0201e26:	00093683          	ld	a3,0(s2)
ffffffffc0201e2a:	87a2                	mv	a5,s0
ffffffffc0201e2c:	fef699e3          	bne	a3,a5,ffffffffc0201e1e <slob_alloc.constprop.0+0x3c>
    if (flag)
ffffffffc0201e30:	ee31                	bnez	a2,ffffffffc0201e8c <slob_alloc.constprop.0+0xaa>
			cur = (slob_t *)__slob_get_free_page(gfp);
ffffffffc0201e32:	4501                	li	a0,0
ffffffffc0201e34:	f4bff0ef          	jal	ra,ffffffffc0201d7e <__slob_get_free_pages.constprop.0>
ffffffffc0201e38:	842a                	mv	s0,a0
			if (!cur)
ffffffffc0201e3a:	cd05                	beqz	a0,ffffffffc0201e72 <slob_alloc.constprop.0+0x90>
			slob_free(cur, PAGE_SIZE);
ffffffffc0201e3c:	6585                	lui	a1,0x1
ffffffffc0201e3e:	e8dff0ef          	jal	ra,ffffffffc0201cca <slob_free>
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0201e42:	10002673          	csrr	a2,sstatus
ffffffffc0201e46:	8a09                	andi	a2,a2,2
ffffffffc0201e48:	ee05                	bnez	a2,ffffffffc0201e80 <slob_alloc.constprop.0+0x9e>
			cur = slobfree;
ffffffffc0201e4a:	00093783          	ld	a5,0(s2)
	for (cur = prev->next;; prev = cur, cur = cur->next)
ffffffffc0201e4e:	6780                	ld	s0,8(a5)
		if (cur->units >= units + delta)
ffffffffc0201e50:	4018                	lw	a4,0(s0)
ffffffffc0201e52:	fc974ae3          	blt	a4,s1,ffffffffc0201e26 <slob_alloc.constprop.0+0x44>
			if (cur->units == units)	/* exact fit? */
ffffffffc0201e56:	04e48763          	beq	s1,a4,ffffffffc0201ea4 <slob_alloc.constprop.0+0xc2>
				prev->next = cur + units;
ffffffffc0201e5a:	00449693          	slli	a3,s1,0x4
ffffffffc0201e5e:	96a2                	add	a3,a3,s0
ffffffffc0201e60:	e794                	sd	a3,8(a5)
				prev->next->next = cur->next;
ffffffffc0201e62:	640c                	ld	a1,8(s0)
				prev->next->units = cur->units - units;
ffffffffc0201e64:	9f05                	subw	a4,a4,s1
ffffffffc0201e66:	c298                	sw	a4,0(a3)
				prev->next->next = cur->next;
ffffffffc0201e68:	e68c                	sd	a1,8(a3)
				cur->units = units;
ffffffffc0201e6a:	c004                	sw	s1,0(s0)
			slobfree = prev;
ffffffffc0201e6c:	00f93023          	sd	a5,0(s2)
    if (flag)
ffffffffc0201e70:	e20d                	bnez	a2,ffffffffc0201e92 <slob_alloc.constprop.0+0xb0>
}
ffffffffc0201e72:	60e2                	ld	ra,24(sp)
ffffffffc0201e74:	8522                	mv	a0,s0
ffffffffc0201e76:	6442                	ld	s0,16(sp)
ffffffffc0201e78:	64a2                	ld	s1,8(sp)
ffffffffc0201e7a:	6902                	ld	s2,0(sp)
ffffffffc0201e7c:	6105                	addi	sp,sp,32
ffffffffc0201e7e:	8082                	ret
        intr_disable();
ffffffffc0201e80:	b0ffe0ef          	jal	ra,ffffffffc020098e <intr_disable>
			cur = slobfree;
ffffffffc0201e84:	00093783          	ld	a5,0(s2)
        return 1;
ffffffffc0201e88:	4605                	li	a2,1
ffffffffc0201e8a:	b7d1                	j	ffffffffc0201e4e <slob_alloc.constprop.0+0x6c>
        intr_enable();
ffffffffc0201e8c:	afdfe0ef          	jal	ra,ffffffffc0200988 <intr_enable>
ffffffffc0201e90:	b74d                	j	ffffffffc0201e32 <slob_alloc.constprop.0+0x50>
ffffffffc0201e92:	af7fe0ef          	jal	ra,ffffffffc0200988 <intr_enable>
}
ffffffffc0201e96:	60e2                	ld	ra,24(sp)
ffffffffc0201e98:	8522                	mv	a0,s0
ffffffffc0201e9a:	6442                	ld	s0,16(sp)
ffffffffc0201e9c:	64a2                	ld	s1,8(sp)
ffffffffc0201e9e:	6902                	ld	s2,0(sp)
ffffffffc0201ea0:	6105                	addi	sp,sp,32
ffffffffc0201ea2:	8082                	ret
				prev->next = cur->next; /* unlink */
ffffffffc0201ea4:	6418                	ld	a4,8(s0)
ffffffffc0201ea6:	e798                	sd	a4,8(a5)
ffffffffc0201ea8:	b7d1                	j	ffffffffc0201e6c <slob_alloc.constprop.0+0x8a>
        intr_disable();
ffffffffc0201eaa:	ae5fe0ef          	jal	ra,ffffffffc020098e <intr_disable>
        return 1;
ffffffffc0201eae:	4605                	li	a2,1
ffffffffc0201eb0:	bf99                	j	ffffffffc0201e06 <slob_alloc.constprop.0+0x24>
		if (cur->units >= units + delta)
ffffffffc0201eb2:	843e                	mv	s0,a5
ffffffffc0201eb4:	87b6                	mv	a5,a3
ffffffffc0201eb6:	b745                	j	ffffffffc0201e56 <slob_alloc.constprop.0+0x74>
	assert((size + SLOB_UNIT) < PAGE_SIZE);
ffffffffc0201eb8:	00005697          	auipc	a3,0x5
ffffffffc0201ebc:	f3868693          	addi	a3,a3,-200 # ffffffffc0206df0 <default_pmm_manager+0x38>
ffffffffc0201ec0:	00005617          	auipc	a2,0x5
ffffffffc0201ec4:	b4860613          	addi	a2,a2,-1208 # ffffffffc0206a08 <commands+0x6b0>
ffffffffc0201ec8:	06300593          	li	a1,99
ffffffffc0201ecc:	00005517          	auipc	a0,0x5
ffffffffc0201ed0:	f4450513          	addi	a0,a0,-188 # ffffffffc0206e10 <default_pmm_manager+0x58>
ffffffffc0201ed4:	d7afe0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc0201ed8 <kmalloc_init>:
	cprintf("use SLOB allocator\n");
}

inline void
kmalloc_init(void)
{
ffffffffc0201ed8:	1141                	addi	sp,sp,-16
	cprintf("use SLOB allocator\n");
ffffffffc0201eda:	00005517          	auipc	a0,0x5
ffffffffc0201ede:	f4e50513          	addi	a0,a0,-178 # ffffffffc0206e28 <default_pmm_manager+0x70>
{
ffffffffc0201ee2:	e406                	sd	ra,8(sp)
	cprintf("use SLOB allocator\n");
ffffffffc0201ee4:	ab0fe0ef          	jal	ra,ffffffffc0200194 <cprintf>
	slob_init();
	cprintf("kmalloc_init() succeeded!\n");
}
ffffffffc0201ee8:	60a2                	ld	ra,8(sp)
	cprintf("kmalloc_init() succeeded!\n");
ffffffffc0201eea:	00005517          	auipc	a0,0x5
ffffffffc0201eee:	f5650513          	addi	a0,a0,-170 # ffffffffc0206e40 <default_pmm_manager+0x88>
}
ffffffffc0201ef2:	0141                	addi	sp,sp,16
	cprintf("kmalloc_init() succeeded!\n");
ffffffffc0201ef4:	aa0fe06f          	j	ffffffffc0200194 <cprintf>

ffffffffc0201ef8 <kmalloc_free_bytes>:

//lab5 integration memory accounting 2513447
// slob_free keeps reusable blocks in its arena instead of returning PMM pages.
// This is a read-only snapshot; it does not change allocation/reclaim policy.
size_t kmalloc_free_bytes(void)
{
ffffffffc0201ef8:	1101                	addi	sp,sp,-32
ffffffffc0201efa:	ec06                	sd	ra,24(sp)
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0201efc:	100027f3          	csrr	a5,sstatus
ffffffffc0201f00:	8b89                	andi	a5,a5,2
ffffffffc0201f02:	4581                	li	a1,0
ffffffffc0201f04:	ef95                	bnez	a5,ffffffffc0201f40 <kmalloc_free_bytes+0x48>
	size_t total = 0;
	bool intr_flag;
	local_intr_save(intr_flag);
	slob_t *start = slobfree, *node = start;
ffffffffc0201f06:	000ac697          	auipc	a3,0xac
ffffffffc0201f0a:	2ea6b683          	ld	a3,746(a3) # ffffffffc02ae1f0 <slobfree>
ffffffffc0201f0e:	87b6                	mv	a5,a3
	size_t total = 0;
ffffffffc0201f10:	4501                	li	a0,0
ffffffffc0201f12:	000ac617          	auipc	a2,0xac
ffffffffc0201f16:	2ce60613          	addi	a2,a2,718 # ffffffffc02ae1e0 <arena>
	do
	{
		if (node != &arena)
ffffffffc0201f1a:	00c78563          	beq	a5,a2,ffffffffc0201f24 <kmalloc_free_bytes+0x2c>
			total += (size_t)node->units * SLOB_UNIT;
ffffffffc0201f1e:	4398                	lw	a4,0(a5)
ffffffffc0201f20:	0712                	slli	a4,a4,0x4
ffffffffc0201f22:	953a                	add	a0,a0,a4
		node = node->next;
ffffffffc0201f24:	679c                	ld	a5,8(a5)
	} while (node != start);
ffffffffc0201f26:	fef69ae3          	bne	a3,a5,ffffffffc0201f1a <kmalloc_free_bytes+0x22>
    if (flag)
ffffffffc0201f2a:	e581                	bnez	a1,ffffffffc0201f32 <kmalloc_free_bytes+0x3a>
	local_intr_restore(intr_flag);
	return total;
}
ffffffffc0201f2c:	60e2                	ld	ra,24(sp)
ffffffffc0201f2e:	6105                	addi	sp,sp,32
ffffffffc0201f30:	8082                	ret
ffffffffc0201f32:	e42a                	sd	a0,8(sp)
        intr_enable();
ffffffffc0201f34:	a55fe0ef          	jal	ra,ffffffffc0200988 <intr_enable>
ffffffffc0201f38:	60e2                	ld	ra,24(sp)
ffffffffc0201f3a:	6522                	ld	a0,8(sp)
ffffffffc0201f3c:	6105                	addi	sp,sp,32
ffffffffc0201f3e:	8082                	ret
        intr_disable();
ffffffffc0201f40:	a4ffe0ef          	jal	ra,ffffffffc020098e <intr_disable>
        return 1;
ffffffffc0201f44:	4585                	li	a1,1
ffffffffc0201f46:	b7c1                	j	ffffffffc0201f06 <kmalloc_free_bytes+0xe>

ffffffffc0201f48 <kmalloc>:
	return 0;
}

void *
kmalloc(size_t size)
{
ffffffffc0201f48:	1101                	addi	sp,sp,-32
ffffffffc0201f4a:	e04a                	sd	s2,0(sp)
	if (size < PAGE_SIZE - SLOB_UNIT)
ffffffffc0201f4c:	6905                	lui	s2,0x1
{
ffffffffc0201f4e:	e822                	sd	s0,16(sp)
ffffffffc0201f50:	ec06                	sd	ra,24(sp)
ffffffffc0201f52:	e426                	sd	s1,8(sp)
	if (size < PAGE_SIZE - SLOB_UNIT)
ffffffffc0201f54:	fef90793          	addi	a5,s2,-17 # fef <_binary_obj___user_faultread_out_size-0x9319>
{
ffffffffc0201f58:	842a                	mv	s0,a0
	if (size < PAGE_SIZE - SLOB_UNIT)
ffffffffc0201f5a:	04a7f963          	bgeu	a5,a0,ffffffffc0201fac <kmalloc+0x64>
	bb = slob_alloc(sizeof(bigblock_t), gfp, 0);
ffffffffc0201f5e:	4561                	li	a0,24
ffffffffc0201f60:	e83ff0ef          	jal	ra,ffffffffc0201de2 <slob_alloc.constprop.0>
ffffffffc0201f64:	84aa                	mv	s1,a0
	if (!bb)
ffffffffc0201f66:	c929                	beqz	a0,ffffffffc0201fb8 <kmalloc+0x70>
	bb->order = find_order(size);
ffffffffc0201f68:	0004079b          	sext.w	a5,s0
	int order = 0;
ffffffffc0201f6c:	4501                	li	a0,0
	for (; size > 4096; size >>= 1)
ffffffffc0201f6e:	00f95763          	bge	s2,a5,ffffffffc0201f7c <kmalloc+0x34>
ffffffffc0201f72:	6705                	lui	a4,0x1
ffffffffc0201f74:	8785                	srai	a5,a5,0x1
		order++;
ffffffffc0201f76:	2505                	addiw	a0,a0,1
	for (; size > 4096; size >>= 1)
ffffffffc0201f78:	fef74ee3          	blt	a4,a5,ffffffffc0201f74 <kmalloc+0x2c>
	bb->order = find_order(size);
ffffffffc0201f7c:	c088                	sw	a0,0(s1)
	bb->pages = (void *)__slob_get_free_pages(gfp, bb->order);
ffffffffc0201f7e:	e01ff0ef          	jal	ra,ffffffffc0201d7e <__slob_get_free_pages.constprop.0>
ffffffffc0201f82:	e488                	sd	a0,8(s1)
ffffffffc0201f84:	842a                	mv	s0,a0
	if (bb->pages)
ffffffffc0201f86:	c525                	beqz	a0,ffffffffc0201fee <kmalloc+0xa6>
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0201f88:	100027f3          	csrr	a5,sstatus
ffffffffc0201f8c:	8b89                	andi	a5,a5,2
ffffffffc0201f8e:	ef8d                	bnez	a5,ffffffffc0201fc8 <kmalloc+0x80>
		bb->next = bigblocks;
ffffffffc0201f90:	000b0797          	auipc	a5,0xb0
ffffffffc0201f94:	6d078793          	addi	a5,a5,1744 # ffffffffc02b2660 <bigblocks>
ffffffffc0201f98:	6398                	ld	a4,0(a5)
		bigblocks = bb;
ffffffffc0201f9a:	e384                	sd	s1,0(a5)
		bb->next = bigblocks;
ffffffffc0201f9c:	e898                	sd	a4,16(s1)
	return __kmalloc(size, 0);
}
ffffffffc0201f9e:	60e2                	ld	ra,24(sp)
ffffffffc0201fa0:	8522                	mv	a0,s0
ffffffffc0201fa2:	6442                	ld	s0,16(sp)
ffffffffc0201fa4:	64a2                	ld	s1,8(sp)
ffffffffc0201fa6:	6902                	ld	s2,0(sp)
ffffffffc0201fa8:	6105                	addi	sp,sp,32
ffffffffc0201faa:	8082                	ret
		m = slob_alloc(size + SLOB_UNIT, gfp, 0);
ffffffffc0201fac:	0541                	addi	a0,a0,16
ffffffffc0201fae:	e35ff0ef          	jal	ra,ffffffffc0201de2 <slob_alloc.constprop.0>
		return m ? (void *)(m + 1) : 0;
ffffffffc0201fb2:	01050413          	addi	s0,a0,16
ffffffffc0201fb6:	f565                	bnez	a0,ffffffffc0201f9e <kmalloc+0x56>
ffffffffc0201fb8:	4401                	li	s0,0
}
ffffffffc0201fba:	60e2                	ld	ra,24(sp)
ffffffffc0201fbc:	8522                	mv	a0,s0
ffffffffc0201fbe:	6442                	ld	s0,16(sp)
ffffffffc0201fc0:	64a2                	ld	s1,8(sp)
ffffffffc0201fc2:	6902                	ld	s2,0(sp)
ffffffffc0201fc4:	6105                	addi	sp,sp,32
ffffffffc0201fc6:	8082                	ret
        intr_disable();
ffffffffc0201fc8:	9c7fe0ef          	jal	ra,ffffffffc020098e <intr_disable>
		bb->next = bigblocks;
ffffffffc0201fcc:	000b0797          	auipc	a5,0xb0
ffffffffc0201fd0:	69478793          	addi	a5,a5,1684 # ffffffffc02b2660 <bigblocks>
ffffffffc0201fd4:	6398                	ld	a4,0(a5)
		bigblocks = bb;
ffffffffc0201fd6:	e384                	sd	s1,0(a5)
		bb->next = bigblocks;
ffffffffc0201fd8:	e898                	sd	a4,16(s1)
        intr_enable();
ffffffffc0201fda:	9affe0ef          	jal	ra,ffffffffc0200988 <intr_enable>
		return bb->pages;
ffffffffc0201fde:	6480                	ld	s0,8(s1)
}
ffffffffc0201fe0:	60e2                	ld	ra,24(sp)
ffffffffc0201fe2:	64a2                	ld	s1,8(sp)
ffffffffc0201fe4:	8522                	mv	a0,s0
ffffffffc0201fe6:	6442                	ld	s0,16(sp)
ffffffffc0201fe8:	6902                	ld	s2,0(sp)
ffffffffc0201fea:	6105                	addi	sp,sp,32
ffffffffc0201fec:	8082                	ret
	slob_free(bb, sizeof(bigblock_t));
ffffffffc0201fee:	45e1                	li	a1,24
ffffffffc0201ff0:	8526                	mv	a0,s1
ffffffffc0201ff2:	cd9ff0ef          	jal	ra,ffffffffc0201cca <slob_free>
	return __kmalloc(size, 0);
ffffffffc0201ff6:	b765                	j	ffffffffc0201f9e <kmalloc+0x56>

ffffffffc0201ff8 <kfree>:
void kfree(void *block)
{
	bigblock_t *bb, **last = &bigblocks;
	unsigned long flags;

	if (!block)
ffffffffc0201ff8:	c169                	beqz	a0,ffffffffc02020ba <kfree+0xc2>
{
ffffffffc0201ffa:	1101                	addi	sp,sp,-32
ffffffffc0201ffc:	e822                	sd	s0,16(sp)
ffffffffc0201ffe:	ec06                	sd	ra,24(sp)
ffffffffc0202000:	e426                	sd	s1,8(sp)
		return;

	if (!((unsigned long)block & (PAGE_SIZE - 1)))
ffffffffc0202002:	03451793          	slli	a5,a0,0x34
ffffffffc0202006:	842a                	mv	s0,a0
ffffffffc0202008:	e3d9                	bnez	a5,ffffffffc020208e <kfree+0x96>
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc020200a:	100027f3          	csrr	a5,sstatus
ffffffffc020200e:	8b89                	andi	a5,a5,2
ffffffffc0202010:	e7d9                	bnez	a5,ffffffffc020209e <kfree+0xa6>
	{
		/* might be on the big block list */
		spin_lock_irqsave(&block_lock, flags);
		for (bb = bigblocks; bb; last = &bb->next, bb = bb->next)
ffffffffc0202012:	000b0797          	auipc	a5,0xb0
ffffffffc0202016:	64e7b783          	ld	a5,1614(a5) # ffffffffc02b2660 <bigblocks>
    return 0;
ffffffffc020201a:	4601                	li	a2,0
ffffffffc020201c:	cbad                	beqz	a5,ffffffffc020208e <kfree+0x96>
	bigblock_t *bb, **last = &bigblocks;
ffffffffc020201e:	000b0697          	auipc	a3,0xb0
ffffffffc0202022:	64268693          	addi	a3,a3,1602 # ffffffffc02b2660 <bigblocks>
ffffffffc0202026:	a021                	j	ffffffffc020202e <kfree+0x36>
		for (bb = bigblocks; bb; last = &bb->next, bb = bb->next)
ffffffffc0202028:	01048693          	addi	a3,s1,16
ffffffffc020202c:	c3a5                	beqz	a5,ffffffffc020208c <kfree+0x94>
		{
			if (bb->pages == block)
ffffffffc020202e:	6798                	ld	a4,8(a5)
ffffffffc0202030:	84be                	mv	s1,a5
			{
				*last = bb->next;
ffffffffc0202032:	6b9c                	ld	a5,16(a5)
			if (bb->pages == block)
ffffffffc0202034:	fe871ae3          	bne	a4,s0,ffffffffc0202028 <kfree+0x30>
				*last = bb->next;
ffffffffc0202038:	e29c                	sd	a5,0(a3)
    if (flag)
ffffffffc020203a:	ee2d                	bnez	a2,ffffffffc02020b4 <kfree+0xbc>
    return pa2page(PADDR(kva));
ffffffffc020203c:	c02007b7          	lui	a5,0xc0200
				spin_unlock_irqrestore(&block_lock, flags);
				__slob_free_pages((unsigned long)block, bb->order);
ffffffffc0202040:	4098                	lw	a4,0(s1)
ffffffffc0202042:	08f46963          	bltu	s0,a5,ffffffffc02020d4 <kfree+0xdc>
ffffffffc0202046:	000b0697          	auipc	a3,0xb0
ffffffffc020204a:	64a6b683          	ld	a3,1610(a3) # ffffffffc02b2690 <va_pa_offset>
ffffffffc020204e:	8c15                	sub	s0,s0,a3
    if (PPN(pa) >= npage)
ffffffffc0202050:	8031                	srli	s0,s0,0xc
ffffffffc0202052:	000b0797          	auipc	a5,0xb0
ffffffffc0202056:	6267b783          	ld	a5,1574(a5) # ffffffffc02b2678 <npage>
ffffffffc020205a:	06f47163          	bgeu	s0,a5,ffffffffc02020bc <kfree+0xc4>
    return &pages[PPN(pa) - nbase];
ffffffffc020205e:	00006517          	auipc	a0,0x6
ffffffffc0202062:	17253503          	ld	a0,370(a0) # ffffffffc02081d0 <nbase>
ffffffffc0202066:	8c09                	sub	s0,s0,a0
ffffffffc0202068:	041a                	slli	s0,s0,0x6
	free_pages(kva2page(kva), 1 << order);
ffffffffc020206a:	000b0517          	auipc	a0,0xb0
ffffffffc020206e:	61653503          	ld	a0,1558(a0) # ffffffffc02b2680 <pages>
ffffffffc0202072:	4585                	li	a1,1
ffffffffc0202074:	9522                	add	a0,a0,s0
ffffffffc0202076:	00e595bb          	sllw	a1,a1,a4
ffffffffc020207a:	1da000ef          	jal	ra,ffffffffc0202254 <free_pages>
		spin_unlock_irqrestore(&block_lock, flags);
	}

	slob_free((slob_t *)block - 1, 0);
	return;
}
ffffffffc020207e:	6442                	ld	s0,16(sp)
ffffffffc0202080:	60e2                	ld	ra,24(sp)
				slob_free(bb, sizeof(bigblock_t));
ffffffffc0202082:	8526                	mv	a0,s1
}
ffffffffc0202084:	64a2                	ld	s1,8(sp)
				slob_free(bb, sizeof(bigblock_t));
ffffffffc0202086:	45e1                	li	a1,24
}
ffffffffc0202088:	6105                	addi	sp,sp,32
	slob_free((slob_t *)block - 1, 0);
ffffffffc020208a:	b181                	j	ffffffffc0201cca <slob_free>
ffffffffc020208c:	e20d                	bnez	a2,ffffffffc02020ae <kfree+0xb6>
ffffffffc020208e:	ff040513          	addi	a0,s0,-16
}
ffffffffc0202092:	6442                	ld	s0,16(sp)
ffffffffc0202094:	60e2                	ld	ra,24(sp)
ffffffffc0202096:	64a2                	ld	s1,8(sp)
	slob_free((slob_t *)block - 1, 0);
ffffffffc0202098:	4581                	li	a1,0
}
ffffffffc020209a:	6105                	addi	sp,sp,32
	slob_free((slob_t *)block - 1, 0);
ffffffffc020209c:	b13d                	j	ffffffffc0201cca <slob_free>
        intr_disable();
ffffffffc020209e:	8f1fe0ef          	jal	ra,ffffffffc020098e <intr_disable>
		for (bb = bigblocks; bb; last = &bb->next, bb = bb->next)
ffffffffc02020a2:	000b0797          	auipc	a5,0xb0
ffffffffc02020a6:	5be7b783          	ld	a5,1470(a5) # ffffffffc02b2660 <bigblocks>
        return 1;
ffffffffc02020aa:	4605                	li	a2,1
ffffffffc02020ac:	fbad                	bnez	a5,ffffffffc020201e <kfree+0x26>
        intr_enable();
ffffffffc02020ae:	8dbfe0ef          	jal	ra,ffffffffc0200988 <intr_enable>
ffffffffc02020b2:	bff1                	j	ffffffffc020208e <kfree+0x96>
ffffffffc02020b4:	8d5fe0ef          	jal	ra,ffffffffc0200988 <intr_enable>
ffffffffc02020b8:	b751                	j	ffffffffc020203c <kfree+0x44>
ffffffffc02020ba:	8082                	ret
        panic("pa2page called with invalid pa");
ffffffffc02020bc:	00005617          	auipc	a2,0x5
ffffffffc02020c0:	8f460613          	addi	a2,a2,-1804 # ffffffffc02069b0 <commands+0x658>
ffffffffc02020c4:	06900593          	li	a1,105
ffffffffc02020c8:	00005517          	auipc	a0,0x5
ffffffffc02020cc:	8d850513          	addi	a0,a0,-1832 # ffffffffc02069a0 <commands+0x648>
ffffffffc02020d0:	b7efe0ef          	jal	ra,ffffffffc020044e <__panic>
    return pa2page(PADDR(kva));
ffffffffc02020d4:	86a2                	mv	a3,s0
ffffffffc02020d6:	00005617          	auipc	a2,0x5
ffffffffc02020da:	d8a60613          	addi	a2,a2,-630 # ffffffffc0206e60 <default_pmm_manager+0xa8>
ffffffffc02020de:	07700593          	li	a1,119
ffffffffc02020e2:	00005517          	auipc	a0,0x5
ffffffffc02020e6:	8be50513          	addi	a0,a0,-1858 # ffffffffc02069a0 <commands+0x648>
ffffffffc02020ea:	b64fe0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc02020ee <print_pgtable>:
    return 0;
}

/* Integration helper: Sv39 page-table diagnostic, absent from previous labs. */
static void print_pgtable(pte_t *table, int level, uintptr_t base)
{
ffffffffc02020ee:	711d                	addi	sp,sp,-96
    for (size_t i = 0; i < NPTEENTRY; i++)
    {
        pte_t pte = table[i];
        if (!(pte & PTE_V)) continue;
        uintptr_t la = base | (i << (PGSHIFT + 9 * level));
ffffffffc02020f0:	0035979b          	slliw	a5,a1,0x3
{
ffffffffc02020f4:	e0ca                	sd	s2,64(sp)
ffffffffc02020f6:	f852                	sd	s4,48(sp)
        uintptr_t la = base | (i << (PGSHIFT + 9 * level));
ffffffffc02020f8:	9fad                	addw	a5,a5,a1
        if (la & (1UL << 38)) la |= ~((1UL << 39) - 1);
ffffffffc02020fa:	4905                	li	s2,1
ffffffffc02020fc:	5a7d                	li	s4,-1
{
ffffffffc02020fe:	e8a2                	sd	s0,80(sp)
ffffffffc0202100:	e4a6                	sd	s1,72(sp)
ffffffffc0202102:	fc4e                	sd	s3,56(sp)
ffffffffc0202104:	f456                	sd	s5,40(sp)
ffffffffc0202106:	f05a                	sd	s6,32(sp)
ffffffffc0202108:	ec5e                	sd	s7,24(sp)
ffffffffc020210a:	e862                	sd	s8,16(sp)
ffffffffc020210c:	e466                	sd	s9,8(sp)
ffffffffc020210e:	ec86                	sd	ra,88(sp)
ffffffffc0202110:	842e                	mv	s0,a1
ffffffffc0202112:	89b2                	mv	s3,a2
ffffffffc0202114:	00c7849b          	addiw	s1,a5,12
ffffffffc0202118:	8caa                	mv	s9,a0
    for (size_t i = 0; i < NPTEENTRY; i++)
ffffffffc020211a:	4c01                	li	s8,0
        if (la & (1UL << 38)) la |= ~((1UL << 39) - 1);
ffffffffc020211c:	191a                	slli	s2,s2,0x26
        if (pte & (PTE_R | PTE_W | PTE_X))
            cprintf("L%d va=%016lx pa=%016lx flags=%03lx\n", level,
                    (unsigned long)la, (unsigned long)PTE_ADDR(pte),
                    (unsigned long)(pte & 0x3ff));
        else if (level > 0)
            print_pgtable(KADDR(PTE_ADDR(pte)), level - 1, la);
ffffffffc020211e:	000b0b97          	auipc	s7,0xb0
ffffffffc0202122:	55ab8b93          	addi	s7,s7,1370 # ffffffffc02b2678 <npage>
ffffffffc0202126:	fff58b1b          	addiw	s6,a1,-1
ffffffffc020212a:	000b0a97          	auipc	s5,0xb0
ffffffffc020212e:	566a8a93          	addi	s5,s5,1382 # ffffffffc02b2690 <va_pa_offset>
        if (la & (1UL << 38)) la |= ~((1UL << 39) - 1);
ffffffffc0202132:	1a1e                	slli	s4,s4,0x27
ffffffffc0202134:	a03d                	j	ffffffffc0202162 <print_pgtable+0x74>
        else if (level > 0)
ffffffffc0202136:	c005                	beqz	s0,ffffffffc0202156 <print_pgtable+0x68>
            print_pgtable(KADDR(PTE_ADDR(pte)), level - 1, la);
ffffffffc0202138:	070a                	slli	a4,a4,0x2
ffffffffc020213a:	757d                	lui	a0,0xfffff
ffffffffc020213c:	000bb683          	ld	a3,0(s7)
ffffffffc0202140:	8f69                	and	a4,a4,a0
ffffffffc0202142:	00c75793          	srli	a5,a4,0xc
ffffffffc0202146:	06d7ff63          	bgeu	a5,a3,ffffffffc02021c4 <print_pgtable+0xd6>
ffffffffc020214a:	000ab503          	ld	a0,0(s5)
ffffffffc020214e:	85da                	mv	a1,s6
ffffffffc0202150:	953a                	add	a0,a0,a4
ffffffffc0202152:	f9dff0ef          	jal	ra,ffffffffc02020ee <print_pgtable>
    for (size_t i = 0; i < NPTEENTRY; i++)
ffffffffc0202156:	0c05                	addi	s8,s8,1
ffffffffc0202158:	20000793          	li	a5,512
ffffffffc020215c:	0ca1                	addi	s9,s9,8
ffffffffc020215e:	04fc0663          	beq	s8,a5,ffffffffc02021aa <print_pgtable+0xbc>
        pte_t pte = table[i];
ffffffffc0202162:	000cb703          	ld	a4,0(s9)
        if (!(pte & PTE_V)) continue;
ffffffffc0202166:	00177793          	andi	a5,a4,1
ffffffffc020216a:	d7f5                	beqz	a5,ffffffffc0202156 <print_pgtable+0x68>
        uintptr_t la = base | (i << (PGSHIFT + 9 * level));
ffffffffc020216c:	009c1633          	sll	a2,s8,s1
ffffffffc0202170:	01366633          	or	a2,a2,s3
        if (la & (1UL << 38)) la |= ~((1UL << 39) - 1);
ffffffffc0202174:	012677b3          	and	a5,a2,s2
ffffffffc0202178:	c399                	beqz	a5,ffffffffc020217e <print_pgtable+0x90>
ffffffffc020217a:	01466633          	or	a2,a2,s4
        if (pte & (PTE_R | PTE_W | PTE_X))
ffffffffc020217e:	00e77793          	andi	a5,a4,14
ffffffffc0202182:	dbd5                	beqz	a5,ffffffffc0202136 <print_pgtable+0x48>
            cprintf("L%d va=%016lx pa=%016lx flags=%03lx\n", level,
ffffffffc0202184:	77fd                	lui	a5,0xfffff
                    (unsigned long)la, (unsigned long)PTE_ADDR(pte),
ffffffffc0202186:	00271693          	slli	a3,a4,0x2
            cprintf("L%d va=%016lx pa=%016lx flags=%03lx\n", level,
ffffffffc020218a:	8efd                	and	a3,a3,a5
ffffffffc020218c:	3ff77713          	andi	a4,a4,1023
ffffffffc0202190:	85a2                	mv	a1,s0
ffffffffc0202192:	00005517          	auipc	a0,0x5
ffffffffc0202196:	cf650513          	addi	a0,a0,-778 # ffffffffc0206e88 <default_pmm_manager+0xd0>
ffffffffc020219a:	ffbfd0ef          	jal	ra,ffffffffc0200194 <cprintf>
    for (size_t i = 0; i < NPTEENTRY; i++)
ffffffffc020219e:	0c05                	addi	s8,s8,1
ffffffffc02021a0:	20000793          	li	a5,512
ffffffffc02021a4:	0ca1                	addi	s9,s9,8
ffffffffc02021a6:	fafc1ee3          	bne	s8,a5,ffffffffc0202162 <print_pgtable+0x74>
    }
}
ffffffffc02021aa:	60e6                	ld	ra,88(sp)
ffffffffc02021ac:	6446                	ld	s0,80(sp)
ffffffffc02021ae:	64a6                	ld	s1,72(sp)
ffffffffc02021b0:	6906                	ld	s2,64(sp)
ffffffffc02021b2:	79e2                	ld	s3,56(sp)
ffffffffc02021b4:	7a42                	ld	s4,48(sp)
ffffffffc02021b6:	7aa2                	ld	s5,40(sp)
ffffffffc02021b8:	7b02                	ld	s6,32(sp)
ffffffffc02021ba:	6be2                	ld	s7,24(sp)
ffffffffc02021bc:	6c42                	ld	s8,16(sp)
ffffffffc02021be:	6ca2                	ld	s9,8(sp)
ffffffffc02021c0:	6125                	addi	sp,sp,96
ffffffffc02021c2:	8082                	ret
            print_pgtable(KADDR(PTE_ADDR(pte)), level - 1, la);
ffffffffc02021c4:	86ba                	mv	a3,a4
ffffffffc02021c6:	00005617          	auipc	a2,0x5
ffffffffc02021ca:	80a60613          	addi	a2,a2,-2038 # ffffffffc02069d0 <commands+0x678>
ffffffffc02021ce:	2d400593          	li	a1,724
ffffffffc02021d2:	00005517          	auipc	a0,0x5
ffffffffc02021d6:	cde50513          	addi	a0,a0,-802 # ffffffffc0206eb0 <default_pmm_manager+0xf8>
ffffffffc02021da:	a74fe0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc02021de <pa2page.part.0>:
{
    return page2ppn(page) << PGSHIFT;
}

static inline struct Page *
pa2page(uintptr_t pa)
ffffffffc02021de:	1141                	addi	sp,sp,-16
{
    if (PPN(pa) >= npage)
    {
        panic("pa2page called with invalid pa");
ffffffffc02021e0:	00004617          	auipc	a2,0x4
ffffffffc02021e4:	7d060613          	addi	a2,a2,2000 # ffffffffc02069b0 <commands+0x658>
ffffffffc02021e8:	06900593          	li	a1,105
ffffffffc02021ec:	00004517          	auipc	a0,0x4
ffffffffc02021f0:	7b450513          	addi	a0,a0,1972 # ffffffffc02069a0 <commands+0x648>
pa2page(uintptr_t pa)
ffffffffc02021f4:	e406                	sd	ra,8(sp)
        panic("pa2page called with invalid pa");
ffffffffc02021f6:	a58fe0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc02021fa <pte2page.part.0>:
{
    return pa2page(PADDR(kva));
}

static inline struct Page *
pte2page(pte_t pte)
ffffffffc02021fa:	1141                	addi	sp,sp,-16
{
    if (!(pte & PTE_V))
    {
        panic("pte2page called with invalid pte");
ffffffffc02021fc:	00004617          	auipc	a2,0x4
ffffffffc0202200:	77c60613          	addi	a2,a2,1916 # ffffffffc0206978 <commands+0x620>
ffffffffc0202204:	07f00593          	li	a1,127
ffffffffc0202208:	00004517          	auipc	a0,0x4
ffffffffc020220c:	79850513          	addi	a0,a0,1944 # ffffffffc02069a0 <commands+0x648>
pte2page(pte_t pte)
ffffffffc0202210:	e406                	sd	ra,8(sp)
        panic("pte2page called with invalid pte");
ffffffffc0202212:	a3cfe0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc0202216 <alloc_pages>:
#include <riscv.h>
#include <assert.h>

static inline bool __intr_save(void)
{
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0202216:	100027f3          	csrr	a5,sstatus
ffffffffc020221a:	8b89                	andi	a5,a5,2
ffffffffc020221c:	e799                	bnez	a5,ffffffffc020222a <alloc_pages+0x14>
        page = pmm_manager->alloc_pages(n);
ffffffffc020221e:	000b0797          	auipc	a5,0xb0
ffffffffc0202222:	46a7b783          	ld	a5,1130(a5) # ffffffffc02b2688 <pmm_manager>
ffffffffc0202226:	6f9c                	ld	a5,24(a5)
ffffffffc0202228:	8782                	jr	a5
{
ffffffffc020222a:	1141                	addi	sp,sp,-16
ffffffffc020222c:	e406                	sd	ra,8(sp)
ffffffffc020222e:	e022                	sd	s0,0(sp)
ffffffffc0202230:	842a                	mv	s0,a0
    {
        intr_disable();
ffffffffc0202232:	f5cfe0ef          	jal	ra,ffffffffc020098e <intr_disable>
        page = pmm_manager->alloc_pages(n);
ffffffffc0202236:	000b0797          	auipc	a5,0xb0
ffffffffc020223a:	4527b783          	ld	a5,1106(a5) # ffffffffc02b2688 <pmm_manager>
ffffffffc020223e:	6f9c                	ld	a5,24(a5)
ffffffffc0202240:	8522                	mv	a0,s0
ffffffffc0202242:	9782                	jalr	a5
ffffffffc0202244:	842a                	mv	s0,a0

static inline void __intr_restore(bool flag)
{
    if (flag)
    {
        intr_enable();
ffffffffc0202246:	f42fe0ef          	jal	ra,ffffffffc0200988 <intr_enable>
}
ffffffffc020224a:	60a2                	ld	ra,8(sp)
ffffffffc020224c:	8522                	mv	a0,s0
ffffffffc020224e:	6402                	ld	s0,0(sp)
ffffffffc0202250:	0141                	addi	sp,sp,16
ffffffffc0202252:	8082                	ret

ffffffffc0202254 <free_pages>:
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0202254:	100027f3          	csrr	a5,sstatus
ffffffffc0202258:	8b89                	andi	a5,a5,2
ffffffffc020225a:	e799                	bnez	a5,ffffffffc0202268 <free_pages+0x14>
        pmm_manager->free_pages(base, n);
ffffffffc020225c:	000b0797          	auipc	a5,0xb0
ffffffffc0202260:	42c7b783          	ld	a5,1068(a5) # ffffffffc02b2688 <pmm_manager>
ffffffffc0202264:	739c                	ld	a5,32(a5)
ffffffffc0202266:	8782                	jr	a5
{
ffffffffc0202268:	1101                	addi	sp,sp,-32
ffffffffc020226a:	ec06                	sd	ra,24(sp)
ffffffffc020226c:	e822                	sd	s0,16(sp)
ffffffffc020226e:	e426                	sd	s1,8(sp)
ffffffffc0202270:	842a                	mv	s0,a0
ffffffffc0202272:	84ae                	mv	s1,a1
        intr_disable();
ffffffffc0202274:	f1afe0ef          	jal	ra,ffffffffc020098e <intr_disable>
        pmm_manager->free_pages(base, n);
ffffffffc0202278:	000b0797          	auipc	a5,0xb0
ffffffffc020227c:	4107b783          	ld	a5,1040(a5) # ffffffffc02b2688 <pmm_manager>
ffffffffc0202280:	739c                	ld	a5,32(a5)
ffffffffc0202282:	85a6                	mv	a1,s1
ffffffffc0202284:	8522                	mv	a0,s0
ffffffffc0202286:	9782                	jalr	a5
}
ffffffffc0202288:	6442                	ld	s0,16(sp)
ffffffffc020228a:	60e2                	ld	ra,24(sp)
ffffffffc020228c:	64a2                	ld	s1,8(sp)
ffffffffc020228e:	6105                	addi	sp,sp,32
        intr_enable();
ffffffffc0202290:	ef8fe06f          	j	ffffffffc0200988 <intr_enable>

ffffffffc0202294 <nr_free_pages>:
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0202294:	100027f3          	csrr	a5,sstatus
ffffffffc0202298:	8b89                	andi	a5,a5,2
ffffffffc020229a:	e799                	bnez	a5,ffffffffc02022a8 <nr_free_pages+0x14>
        ret = pmm_manager->nr_free_pages();
ffffffffc020229c:	000b0797          	auipc	a5,0xb0
ffffffffc02022a0:	3ec7b783          	ld	a5,1004(a5) # ffffffffc02b2688 <pmm_manager>
ffffffffc02022a4:	779c                	ld	a5,40(a5)
ffffffffc02022a6:	8782                	jr	a5
{
ffffffffc02022a8:	1141                	addi	sp,sp,-16
ffffffffc02022aa:	e406                	sd	ra,8(sp)
ffffffffc02022ac:	e022                	sd	s0,0(sp)
        intr_disable();
ffffffffc02022ae:	ee0fe0ef          	jal	ra,ffffffffc020098e <intr_disable>
        ret = pmm_manager->nr_free_pages();
ffffffffc02022b2:	000b0797          	auipc	a5,0xb0
ffffffffc02022b6:	3d67b783          	ld	a5,982(a5) # ffffffffc02b2688 <pmm_manager>
ffffffffc02022ba:	779c                	ld	a5,40(a5)
ffffffffc02022bc:	9782                	jalr	a5
ffffffffc02022be:	842a                	mv	s0,a0
        intr_enable();
ffffffffc02022c0:	ec8fe0ef          	jal	ra,ffffffffc0200988 <intr_enable>
}
ffffffffc02022c4:	60a2                	ld	ra,8(sp)
ffffffffc02022c6:	8522                	mv	a0,s0
ffffffffc02022c8:	6402                	ld	s0,0(sp)
ffffffffc02022ca:	0141                	addi	sp,sp,16
ffffffffc02022cc:	8082                	ret

ffffffffc02022ce <get_pte>:
    pde_t *pdep1 = &pgdir[PDX1(la)];
ffffffffc02022ce:	01e5d793          	srli	a5,a1,0x1e
ffffffffc02022d2:	1ff7f793          	andi	a5,a5,511
{
ffffffffc02022d6:	7139                	addi	sp,sp,-64
    pde_t *pdep1 = &pgdir[PDX1(la)];
ffffffffc02022d8:	078e                	slli	a5,a5,0x3
{
ffffffffc02022da:	f426                	sd	s1,40(sp)
    pde_t *pdep1 = &pgdir[PDX1(la)];
ffffffffc02022dc:	00f504b3          	add	s1,a0,a5
    if (!(*pdep1 & PTE_V))
ffffffffc02022e0:	6094                	ld	a3,0(s1)
{
ffffffffc02022e2:	f04a                	sd	s2,32(sp)
ffffffffc02022e4:	ec4e                	sd	s3,24(sp)
ffffffffc02022e6:	e852                	sd	s4,16(sp)
ffffffffc02022e8:	fc06                	sd	ra,56(sp)
ffffffffc02022ea:	f822                	sd	s0,48(sp)
ffffffffc02022ec:	e456                	sd	s5,8(sp)
ffffffffc02022ee:	e05a                	sd	s6,0(sp)
    if (!(*pdep1 & PTE_V))
ffffffffc02022f0:	0016f793          	andi	a5,a3,1
{
ffffffffc02022f4:	892e                	mv	s2,a1
ffffffffc02022f6:	8a32                	mv	s4,a2
ffffffffc02022f8:	000b0997          	auipc	s3,0xb0
ffffffffc02022fc:	38098993          	addi	s3,s3,896 # ffffffffc02b2678 <npage>
    if (!(*pdep1 & PTE_V))
ffffffffc0202300:	efbd                	bnez	a5,ffffffffc020237e <get_pte+0xb0>
        if (!create || (page = alloc_page()) == NULL)
ffffffffc0202302:	14060c63          	beqz	a2,ffffffffc020245a <get_pte+0x18c>
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0202306:	100027f3          	csrr	a5,sstatus
ffffffffc020230a:	8b89                	andi	a5,a5,2
ffffffffc020230c:	14079963          	bnez	a5,ffffffffc020245e <get_pte+0x190>
        page = pmm_manager->alloc_pages(n);
ffffffffc0202310:	000b0797          	auipc	a5,0xb0
ffffffffc0202314:	3787b783          	ld	a5,888(a5) # ffffffffc02b2688 <pmm_manager>
ffffffffc0202318:	6f9c                	ld	a5,24(a5)
ffffffffc020231a:	4505                	li	a0,1
ffffffffc020231c:	9782                	jalr	a5
ffffffffc020231e:	842a                	mv	s0,a0
        if (!create || (page = alloc_page()) == NULL)
ffffffffc0202320:	12040d63          	beqz	s0,ffffffffc020245a <get_pte+0x18c>
    return page - pages + nbase;
ffffffffc0202324:	000b0b17          	auipc	s6,0xb0
ffffffffc0202328:	35cb0b13          	addi	s6,s6,860 # ffffffffc02b2680 <pages>
ffffffffc020232c:	000b3503          	ld	a0,0(s6)
ffffffffc0202330:	00080ab7          	lui	s5,0x80
        memset(KADDR(pa), 0, PGSIZE);
ffffffffc0202334:	000b0997          	auipc	s3,0xb0
ffffffffc0202338:	34498993          	addi	s3,s3,836 # ffffffffc02b2678 <npage>
ffffffffc020233c:	40a40533          	sub	a0,s0,a0
ffffffffc0202340:	8519                	srai	a0,a0,0x6
ffffffffc0202342:	9556                	add	a0,a0,s5
ffffffffc0202344:	0009b703          	ld	a4,0(s3)
ffffffffc0202348:	00c51793          	slli	a5,a0,0xc
}

static inline void
set_page_ref(struct Page *page, int val)
{
    page->ref = val;
ffffffffc020234c:	4685                	li	a3,1
ffffffffc020234e:	c014                	sw	a3,0(s0)
ffffffffc0202350:	83b1                	srli	a5,a5,0xc
    return page2ppn(page) << PGSHIFT;
ffffffffc0202352:	0532                	slli	a0,a0,0xc
ffffffffc0202354:	16e7f763          	bgeu	a5,a4,ffffffffc02024c2 <get_pte+0x1f4>
ffffffffc0202358:	000b0797          	auipc	a5,0xb0
ffffffffc020235c:	3387b783          	ld	a5,824(a5) # ffffffffc02b2690 <va_pa_offset>
ffffffffc0202360:	6605                	lui	a2,0x1
ffffffffc0202362:	4581                	li	a1,0
ffffffffc0202364:	953e                	add	a0,a0,a5
ffffffffc0202366:	55d030ef          	jal	ra,ffffffffc02060c2 <memset>
    return page - pages + nbase;
ffffffffc020236a:	000b3683          	ld	a3,0(s6)
ffffffffc020236e:	40d406b3          	sub	a3,s0,a3
ffffffffc0202372:	8699                	srai	a3,a3,0x6
ffffffffc0202374:	96d6                	add	a3,a3,s5
}

// construct PTE from a page and permission bits
static inline pte_t pte_create(uintptr_t ppn, int type)
{
    return (ppn << PTE_PPN_SHIFT) | PTE_V | type;
ffffffffc0202376:	06aa                	slli	a3,a3,0xa
ffffffffc0202378:	0116e693          	ori	a3,a3,17
        *pdep1 = pte_create(page2ppn(page), PTE_U | PTE_V);
ffffffffc020237c:	e094                	sd	a3,0(s1)
    pde_t *pdep0 = &((pde_t *)KADDR(PDE_ADDR(*pdep1)))[PDX0(la)];
ffffffffc020237e:	77fd                	lui	a5,0xfffff
ffffffffc0202380:	068a                	slli	a3,a3,0x2
ffffffffc0202382:	0009b703          	ld	a4,0(s3)
ffffffffc0202386:	8efd                	and	a3,a3,a5
ffffffffc0202388:	00c6d793          	srli	a5,a3,0xc
ffffffffc020238c:	10e7ff63          	bgeu	a5,a4,ffffffffc02024aa <get_pte+0x1dc>
ffffffffc0202390:	000b0a97          	auipc	s5,0xb0
ffffffffc0202394:	300a8a93          	addi	s5,s5,768 # ffffffffc02b2690 <va_pa_offset>
ffffffffc0202398:	000ab403          	ld	s0,0(s5)
ffffffffc020239c:	01595793          	srli	a5,s2,0x15
ffffffffc02023a0:	1ff7f793          	andi	a5,a5,511
ffffffffc02023a4:	96a2                	add	a3,a3,s0
ffffffffc02023a6:	00379413          	slli	s0,a5,0x3
ffffffffc02023aa:	9436                	add	s0,s0,a3
    if (!(*pdep0 & PTE_V))
ffffffffc02023ac:	6014                	ld	a3,0(s0)
ffffffffc02023ae:	0016f793          	andi	a5,a3,1
ffffffffc02023b2:	ebad                	bnez	a5,ffffffffc0202424 <get_pte+0x156>
        if (!create || (page = alloc_page()) == NULL)
ffffffffc02023b4:	0a0a0363          	beqz	s4,ffffffffc020245a <get_pte+0x18c>
ffffffffc02023b8:	100027f3          	csrr	a5,sstatus
ffffffffc02023bc:	8b89                	andi	a5,a5,2
ffffffffc02023be:	efcd                	bnez	a5,ffffffffc0202478 <get_pte+0x1aa>
        page = pmm_manager->alloc_pages(n);
ffffffffc02023c0:	000b0797          	auipc	a5,0xb0
ffffffffc02023c4:	2c87b783          	ld	a5,712(a5) # ffffffffc02b2688 <pmm_manager>
ffffffffc02023c8:	6f9c                	ld	a5,24(a5)
ffffffffc02023ca:	4505                	li	a0,1
ffffffffc02023cc:	9782                	jalr	a5
ffffffffc02023ce:	84aa                	mv	s1,a0
        if (!create || (page = alloc_page()) == NULL)
ffffffffc02023d0:	c4c9                	beqz	s1,ffffffffc020245a <get_pte+0x18c>
    return page - pages + nbase;
ffffffffc02023d2:	000b0b17          	auipc	s6,0xb0
ffffffffc02023d6:	2aeb0b13          	addi	s6,s6,686 # ffffffffc02b2680 <pages>
ffffffffc02023da:	000b3503          	ld	a0,0(s6)
ffffffffc02023de:	00080a37          	lui	s4,0x80
        memset(KADDR(pa), 0, PGSIZE);
ffffffffc02023e2:	0009b703          	ld	a4,0(s3)
ffffffffc02023e6:	40a48533          	sub	a0,s1,a0
ffffffffc02023ea:	8519                	srai	a0,a0,0x6
ffffffffc02023ec:	9552                	add	a0,a0,s4
ffffffffc02023ee:	00c51793          	slli	a5,a0,0xc
    page->ref = val;
ffffffffc02023f2:	4685                	li	a3,1
ffffffffc02023f4:	c094                	sw	a3,0(s1)
ffffffffc02023f6:	83b1                	srli	a5,a5,0xc
    return page2ppn(page) << PGSHIFT;
ffffffffc02023f8:	0532                	slli	a0,a0,0xc
ffffffffc02023fa:	0ee7f163          	bgeu	a5,a4,ffffffffc02024dc <get_pte+0x20e>
ffffffffc02023fe:	000ab783          	ld	a5,0(s5)
ffffffffc0202402:	6605                	lui	a2,0x1
ffffffffc0202404:	4581                	li	a1,0
ffffffffc0202406:	953e                	add	a0,a0,a5
ffffffffc0202408:	4bb030ef          	jal	ra,ffffffffc02060c2 <memset>
    return page - pages + nbase;
ffffffffc020240c:	000b3683          	ld	a3,0(s6)
ffffffffc0202410:	40d486b3          	sub	a3,s1,a3
ffffffffc0202414:	8699                	srai	a3,a3,0x6
ffffffffc0202416:	96d2                	add	a3,a3,s4
    return (ppn << PTE_PPN_SHIFT) | PTE_V | type;
ffffffffc0202418:	06aa                	slli	a3,a3,0xa
ffffffffc020241a:	0116e693          	ori	a3,a3,17
        *pdep0 = pte_create(page2ppn(page), PTE_U | PTE_V);
ffffffffc020241e:	e014                	sd	a3,0(s0)
    return &((pte_t *)KADDR(PDE_ADDR(*pdep0)))[PTX(la)];
ffffffffc0202420:	0009b703          	ld	a4,0(s3)
ffffffffc0202424:	068a                	slli	a3,a3,0x2
ffffffffc0202426:	757d                	lui	a0,0xfffff
ffffffffc0202428:	8ee9                	and	a3,a3,a0
ffffffffc020242a:	00c6d793          	srli	a5,a3,0xc
ffffffffc020242e:	06e7f263          	bgeu	a5,a4,ffffffffc0202492 <get_pte+0x1c4>
ffffffffc0202432:	000ab503          	ld	a0,0(s5)
ffffffffc0202436:	00c95913          	srli	s2,s2,0xc
ffffffffc020243a:	1ff97913          	andi	s2,s2,511
ffffffffc020243e:	96aa                	add	a3,a3,a0
ffffffffc0202440:	00391513          	slli	a0,s2,0x3
ffffffffc0202444:	9536                	add	a0,a0,a3
}
ffffffffc0202446:	70e2                	ld	ra,56(sp)
ffffffffc0202448:	7442                	ld	s0,48(sp)
ffffffffc020244a:	74a2                	ld	s1,40(sp)
ffffffffc020244c:	7902                	ld	s2,32(sp)
ffffffffc020244e:	69e2                	ld	s3,24(sp)
ffffffffc0202450:	6a42                	ld	s4,16(sp)
ffffffffc0202452:	6aa2                	ld	s5,8(sp)
ffffffffc0202454:	6b02                	ld	s6,0(sp)
ffffffffc0202456:	6121                	addi	sp,sp,64
ffffffffc0202458:	8082                	ret
            return NULL;
ffffffffc020245a:	4501                	li	a0,0
ffffffffc020245c:	b7ed                	j	ffffffffc0202446 <get_pte+0x178>
        intr_disable();
ffffffffc020245e:	d30fe0ef          	jal	ra,ffffffffc020098e <intr_disable>
        page = pmm_manager->alloc_pages(n);
ffffffffc0202462:	000b0797          	auipc	a5,0xb0
ffffffffc0202466:	2267b783          	ld	a5,550(a5) # ffffffffc02b2688 <pmm_manager>
ffffffffc020246a:	6f9c                	ld	a5,24(a5)
ffffffffc020246c:	4505                	li	a0,1
ffffffffc020246e:	9782                	jalr	a5
ffffffffc0202470:	842a                	mv	s0,a0
        intr_enable();
ffffffffc0202472:	d16fe0ef          	jal	ra,ffffffffc0200988 <intr_enable>
ffffffffc0202476:	b56d                	j	ffffffffc0202320 <get_pte+0x52>
        intr_disable();
ffffffffc0202478:	d16fe0ef          	jal	ra,ffffffffc020098e <intr_disable>
ffffffffc020247c:	000b0797          	auipc	a5,0xb0
ffffffffc0202480:	20c7b783          	ld	a5,524(a5) # ffffffffc02b2688 <pmm_manager>
ffffffffc0202484:	6f9c                	ld	a5,24(a5)
ffffffffc0202486:	4505                	li	a0,1
ffffffffc0202488:	9782                	jalr	a5
ffffffffc020248a:	84aa                	mv	s1,a0
        intr_enable();
ffffffffc020248c:	cfcfe0ef          	jal	ra,ffffffffc0200988 <intr_enable>
ffffffffc0202490:	b781                	j	ffffffffc02023d0 <get_pte+0x102>
    return &((pte_t *)KADDR(PDE_ADDR(*pdep0)))[PTX(la)];
ffffffffc0202492:	00004617          	auipc	a2,0x4
ffffffffc0202496:	53e60613          	addi	a2,a2,1342 # ffffffffc02069d0 <commands+0x678>
ffffffffc020249a:	12000593          	li	a1,288
ffffffffc020249e:	00005517          	auipc	a0,0x5
ffffffffc02024a2:	a1250513          	addi	a0,a0,-1518 # ffffffffc0206eb0 <default_pmm_manager+0xf8>
ffffffffc02024a6:	fa9fd0ef          	jal	ra,ffffffffc020044e <__panic>
    pde_t *pdep0 = &((pde_t *)KADDR(PDE_ADDR(*pdep1)))[PDX0(la)];
ffffffffc02024aa:	00004617          	auipc	a2,0x4
ffffffffc02024ae:	52660613          	addi	a2,a2,1318 # ffffffffc02069d0 <commands+0x678>
ffffffffc02024b2:	11300593          	li	a1,275
ffffffffc02024b6:	00005517          	auipc	a0,0x5
ffffffffc02024ba:	9fa50513          	addi	a0,a0,-1542 # ffffffffc0206eb0 <default_pmm_manager+0xf8>
ffffffffc02024be:	f91fd0ef          	jal	ra,ffffffffc020044e <__panic>
        memset(KADDR(pa), 0, PGSIZE);
ffffffffc02024c2:	86aa                	mv	a3,a0
ffffffffc02024c4:	00004617          	auipc	a2,0x4
ffffffffc02024c8:	50c60613          	addi	a2,a2,1292 # ffffffffc02069d0 <commands+0x678>
ffffffffc02024cc:	10f00593          	li	a1,271
ffffffffc02024d0:	00005517          	auipc	a0,0x5
ffffffffc02024d4:	9e050513          	addi	a0,a0,-1568 # ffffffffc0206eb0 <default_pmm_manager+0xf8>
ffffffffc02024d8:	f77fd0ef          	jal	ra,ffffffffc020044e <__panic>
        memset(KADDR(pa), 0, PGSIZE);
ffffffffc02024dc:	86aa                	mv	a3,a0
ffffffffc02024de:	00004617          	auipc	a2,0x4
ffffffffc02024e2:	4f260613          	addi	a2,a2,1266 # ffffffffc02069d0 <commands+0x678>
ffffffffc02024e6:	11d00593          	li	a1,285
ffffffffc02024ea:	00005517          	auipc	a0,0x5
ffffffffc02024ee:	9c650513          	addi	a0,a0,-1594 # ffffffffc0206eb0 <default_pmm_manager+0xf8>
ffffffffc02024f2:	f5dfd0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc02024f6 <get_page>:
{
ffffffffc02024f6:	1141                	addi	sp,sp,-16
ffffffffc02024f8:	e022                	sd	s0,0(sp)
ffffffffc02024fa:	8432                	mv	s0,a2
    pte_t *ptep = get_pte(pgdir, la, 0);
ffffffffc02024fc:	4601                	li	a2,0
{
ffffffffc02024fe:	e406                	sd	ra,8(sp)
    pte_t *ptep = get_pte(pgdir, la, 0);
ffffffffc0202500:	dcfff0ef          	jal	ra,ffffffffc02022ce <get_pte>
    if (ptep_store != NULL)
ffffffffc0202504:	c011                	beqz	s0,ffffffffc0202508 <get_page+0x12>
        *ptep_store = ptep;
ffffffffc0202506:	e008                	sd	a0,0(s0)
    if (ptep != NULL && *ptep & PTE_V)
ffffffffc0202508:	c511                	beqz	a0,ffffffffc0202514 <get_page+0x1e>
ffffffffc020250a:	611c                	ld	a5,0(a0)
    return NULL;
ffffffffc020250c:	4501                	li	a0,0
    if (ptep != NULL && *ptep & PTE_V)
ffffffffc020250e:	0017f713          	andi	a4,a5,1
ffffffffc0202512:	e709                	bnez	a4,ffffffffc020251c <get_page+0x26>
}
ffffffffc0202514:	60a2                	ld	ra,8(sp)
ffffffffc0202516:	6402                	ld	s0,0(sp)
ffffffffc0202518:	0141                	addi	sp,sp,16
ffffffffc020251a:	8082                	ret
    return pa2page(PTE_ADDR(pte));
ffffffffc020251c:	078a                	slli	a5,a5,0x2
ffffffffc020251e:	83b1                	srli	a5,a5,0xc
    if (PPN(pa) >= npage)
ffffffffc0202520:	000b0717          	auipc	a4,0xb0
ffffffffc0202524:	15873703          	ld	a4,344(a4) # ffffffffc02b2678 <npage>
ffffffffc0202528:	00e7ff63          	bgeu	a5,a4,ffffffffc0202546 <get_page+0x50>
ffffffffc020252c:	60a2                	ld	ra,8(sp)
ffffffffc020252e:	6402                	ld	s0,0(sp)
    return &pages[PPN(pa) - nbase];
ffffffffc0202530:	fff80537          	lui	a0,0xfff80
ffffffffc0202534:	97aa                	add	a5,a5,a0
ffffffffc0202536:	079a                	slli	a5,a5,0x6
ffffffffc0202538:	000b0517          	auipc	a0,0xb0
ffffffffc020253c:	14853503          	ld	a0,328(a0) # ffffffffc02b2680 <pages>
ffffffffc0202540:	953e                	add	a0,a0,a5
ffffffffc0202542:	0141                	addi	sp,sp,16
ffffffffc0202544:	8082                	ret
ffffffffc0202546:	c99ff0ef          	jal	ra,ffffffffc02021de <pa2page.part.0>

ffffffffc020254a <unmap_range>:
{
ffffffffc020254a:	7159                	addi	sp,sp,-112
    assert(start % PGSIZE == 0 && end % PGSIZE == 0);
ffffffffc020254c:	00c5e7b3          	or	a5,a1,a2
{
ffffffffc0202550:	f486                	sd	ra,104(sp)
ffffffffc0202552:	f0a2                	sd	s0,96(sp)
ffffffffc0202554:	eca6                	sd	s1,88(sp)
ffffffffc0202556:	e8ca                	sd	s2,80(sp)
ffffffffc0202558:	e4ce                	sd	s3,72(sp)
ffffffffc020255a:	e0d2                	sd	s4,64(sp)
ffffffffc020255c:	fc56                	sd	s5,56(sp)
ffffffffc020255e:	f85a                	sd	s6,48(sp)
ffffffffc0202560:	f45e                	sd	s7,40(sp)
ffffffffc0202562:	f062                	sd	s8,32(sp)
ffffffffc0202564:	ec66                	sd	s9,24(sp)
ffffffffc0202566:	e86a                	sd	s10,16(sp)
    assert(start % PGSIZE == 0 && end % PGSIZE == 0);
ffffffffc0202568:	17d2                	slli	a5,a5,0x34
ffffffffc020256a:	e3ed                	bnez	a5,ffffffffc020264c <unmap_range+0x102>
    assert(USER_ACCESS(start, end));
ffffffffc020256c:	002007b7          	lui	a5,0x200
ffffffffc0202570:	842e                	mv	s0,a1
ffffffffc0202572:	0ef5ed63          	bltu	a1,a5,ffffffffc020266c <unmap_range+0x122>
ffffffffc0202576:	8932                	mv	s2,a2
ffffffffc0202578:	0ec5fa63          	bgeu	a1,a2,ffffffffc020266c <unmap_range+0x122>
ffffffffc020257c:	4785                	li	a5,1
ffffffffc020257e:	07fe                	slli	a5,a5,0x1f
ffffffffc0202580:	0ec7e663          	bltu	a5,a2,ffffffffc020266c <unmap_range+0x122>
ffffffffc0202584:	89aa                	mv	s3,a0
        start += PGSIZE;
ffffffffc0202586:	6a05                	lui	s4,0x1
    if (PPN(pa) >= npage)
ffffffffc0202588:	000b0c97          	auipc	s9,0xb0
ffffffffc020258c:	0f0c8c93          	addi	s9,s9,240 # ffffffffc02b2678 <npage>
    return &pages[PPN(pa) - nbase];
ffffffffc0202590:	000b0c17          	auipc	s8,0xb0
ffffffffc0202594:	0f0c0c13          	addi	s8,s8,240 # ffffffffc02b2680 <pages>
ffffffffc0202598:	fff80bb7          	lui	s7,0xfff80
        pmm_manager->free_pages(base, n);
ffffffffc020259c:	000b0d17          	auipc	s10,0xb0
ffffffffc02025a0:	0ecd0d13          	addi	s10,s10,236 # ffffffffc02b2688 <pmm_manager>
            start = ROUNDDOWN(start + PTSIZE, PTSIZE);
ffffffffc02025a4:	00200b37          	lui	s6,0x200
ffffffffc02025a8:	ffe00ab7          	lui	s5,0xffe00
        pte_t *ptep = get_pte(pgdir, start, 0);
ffffffffc02025ac:	4601                	li	a2,0
ffffffffc02025ae:	85a2                	mv	a1,s0
ffffffffc02025b0:	854e                	mv	a0,s3
ffffffffc02025b2:	d1dff0ef          	jal	ra,ffffffffc02022ce <get_pte>
ffffffffc02025b6:	84aa                	mv	s1,a0
        if (ptep == NULL)
ffffffffc02025b8:	cd29                	beqz	a0,ffffffffc0202612 <unmap_range+0xc8>
        if (*ptep != 0)
ffffffffc02025ba:	611c                	ld	a5,0(a0)
ffffffffc02025bc:	e395                	bnez	a5,ffffffffc02025e0 <unmap_range+0x96>
        start += PGSIZE;
ffffffffc02025be:	9452                	add	s0,s0,s4
    } while (start != 0 && start < end);
ffffffffc02025c0:	ff2466e3          	bltu	s0,s2,ffffffffc02025ac <unmap_range+0x62>
}
ffffffffc02025c4:	70a6                	ld	ra,104(sp)
ffffffffc02025c6:	7406                	ld	s0,96(sp)
ffffffffc02025c8:	64e6                	ld	s1,88(sp)
ffffffffc02025ca:	6946                	ld	s2,80(sp)
ffffffffc02025cc:	69a6                	ld	s3,72(sp)
ffffffffc02025ce:	6a06                	ld	s4,64(sp)
ffffffffc02025d0:	7ae2                	ld	s5,56(sp)
ffffffffc02025d2:	7b42                	ld	s6,48(sp)
ffffffffc02025d4:	7ba2                	ld	s7,40(sp)
ffffffffc02025d6:	7c02                	ld	s8,32(sp)
ffffffffc02025d8:	6ce2                	ld	s9,24(sp)
ffffffffc02025da:	6d42                	ld	s10,16(sp)
ffffffffc02025dc:	6165                	addi	sp,sp,112
ffffffffc02025de:	8082                	ret
    if (*ptep & PTE_V)
ffffffffc02025e0:	0017f713          	andi	a4,a5,1
ffffffffc02025e4:	df69                	beqz	a4,ffffffffc02025be <unmap_range+0x74>
    if (PPN(pa) >= npage)
ffffffffc02025e6:	000cb703          	ld	a4,0(s9)
    return pa2page(PTE_ADDR(pte));
ffffffffc02025ea:	078a                	slli	a5,a5,0x2
ffffffffc02025ec:	83b1                	srli	a5,a5,0xc
    if (PPN(pa) >= npage)
ffffffffc02025ee:	08e7ff63          	bgeu	a5,a4,ffffffffc020268c <unmap_range+0x142>
    return &pages[PPN(pa) - nbase];
ffffffffc02025f2:	000c3503          	ld	a0,0(s8)
ffffffffc02025f6:	97de                	add	a5,a5,s7
ffffffffc02025f8:	079a                	slli	a5,a5,0x6
ffffffffc02025fa:	953e                	add	a0,a0,a5
    page->ref -= 1;
ffffffffc02025fc:	411c                	lw	a5,0(a0)
ffffffffc02025fe:	fff7871b          	addiw	a4,a5,-1
ffffffffc0202602:	c118                	sw	a4,0(a0)
        if (page_ref(page) == 0)
ffffffffc0202604:	cf11                	beqz	a4,ffffffffc0202620 <unmap_range+0xd6>
        *ptep = 0;
ffffffffc0202606:	0004b023          	sd	zero,0(s1)
    asm volatile("sfence.vma %0" : : "r"(la));
ffffffffc020260a:	12040073          	sfence.vma	s0
        start += PGSIZE;
ffffffffc020260e:	9452                	add	s0,s0,s4
    } while (start != 0 && start < end);
ffffffffc0202610:	bf45                	j	ffffffffc02025c0 <unmap_range+0x76>
            start = ROUNDDOWN(start + PTSIZE, PTSIZE);
ffffffffc0202612:	945a                	add	s0,s0,s6
ffffffffc0202614:	01547433          	and	s0,s0,s5
    } while (start != 0 && start < end);
ffffffffc0202618:	d455                	beqz	s0,ffffffffc02025c4 <unmap_range+0x7a>
ffffffffc020261a:	f92469e3          	bltu	s0,s2,ffffffffc02025ac <unmap_range+0x62>
ffffffffc020261e:	b75d                	j	ffffffffc02025c4 <unmap_range+0x7a>
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0202620:	100027f3          	csrr	a5,sstatus
ffffffffc0202624:	8b89                	andi	a5,a5,2
ffffffffc0202626:	e799                	bnez	a5,ffffffffc0202634 <unmap_range+0xea>
        pmm_manager->free_pages(base, n);
ffffffffc0202628:	000d3783          	ld	a5,0(s10)
ffffffffc020262c:	4585                	li	a1,1
ffffffffc020262e:	739c                	ld	a5,32(a5)
ffffffffc0202630:	9782                	jalr	a5
    if (flag)
ffffffffc0202632:	bfd1                	j	ffffffffc0202606 <unmap_range+0xbc>
ffffffffc0202634:	e42a                	sd	a0,8(sp)
        intr_disable();
ffffffffc0202636:	b58fe0ef          	jal	ra,ffffffffc020098e <intr_disable>
ffffffffc020263a:	000d3783          	ld	a5,0(s10)
ffffffffc020263e:	6522                	ld	a0,8(sp)
ffffffffc0202640:	4585                	li	a1,1
ffffffffc0202642:	739c                	ld	a5,32(a5)
ffffffffc0202644:	9782                	jalr	a5
        intr_enable();
ffffffffc0202646:	b42fe0ef          	jal	ra,ffffffffc0200988 <intr_enable>
ffffffffc020264a:	bf75                	j	ffffffffc0202606 <unmap_range+0xbc>
    assert(start % PGSIZE == 0 && end % PGSIZE == 0);
ffffffffc020264c:	00005697          	auipc	a3,0x5
ffffffffc0202650:	87468693          	addi	a3,a3,-1932 # ffffffffc0206ec0 <default_pmm_manager+0x108>
ffffffffc0202654:	00004617          	auipc	a2,0x4
ffffffffc0202658:	3b460613          	addi	a2,a2,948 # ffffffffc0206a08 <commands+0x6b0>
ffffffffc020265c:	14600593          	li	a1,326
ffffffffc0202660:	00005517          	auipc	a0,0x5
ffffffffc0202664:	85050513          	addi	a0,a0,-1968 # ffffffffc0206eb0 <default_pmm_manager+0xf8>
ffffffffc0202668:	de7fd0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(USER_ACCESS(start, end));
ffffffffc020266c:	00005697          	auipc	a3,0x5
ffffffffc0202670:	88468693          	addi	a3,a3,-1916 # ffffffffc0206ef0 <default_pmm_manager+0x138>
ffffffffc0202674:	00004617          	auipc	a2,0x4
ffffffffc0202678:	39460613          	addi	a2,a2,916 # ffffffffc0206a08 <commands+0x6b0>
ffffffffc020267c:	14700593          	li	a1,327
ffffffffc0202680:	00005517          	auipc	a0,0x5
ffffffffc0202684:	83050513          	addi	a0,a0,-2000 # ffffffffc0206eb0 <default_pmm_manager+0xf8>
ffffffffc0202688:	dc7fd0ef          	jal	ra,ffffffffc020044e <__panic>
ffffffffc020268c:	b53ff0ef          	jal	ra,ffffffffc02021de <pa2page.part.0>

ffffffffc0202690 <exit_range>:
{
ffffffffc0202690:	7119                	addi	sp,sp,-128
    assert(start % PGSIZE == 0 && end % PGSIZE == 0);
ffffffffc0202692:	00c5e7b3          	or	a5,a1,a2
{
ffffffffc0202696:	fc86                	sd	ra,120(sp)
ffffffffc0202698:	f8a2                	sd	s0,112(sp)
ffffffffc020269a:	f4a6                	sd	s1,104(sp)
ffffffffc020269c:	f0ca                	sd	s2,96(sp)
ffffffffc020269e:	ecce                	sd	s3,88(sp)
ffffffffc02026a0:	e8d2                	sd	s4,80(sp)
ffffffffc02026a2:	e4d6                	sd	s5,72(sp)
ffffffffc02026a4:	e0da                	sd	s6,64(sp)
ffffffffc02026a6:	fc5e                	sd	s7,56(sp)
ffffffffc02026a8:	f862                	sd	s8,48(sp)
ffffffffc02026aa:	f466                	sd	s9,40(sp)
ffffffffc02026ac:	f06a                	sd	s10,32(sp)
ffffffffc02026ae:	ec6e                	sd	s11,24(sp)
    assert(start % PGSIZE == 0 && end % PGSIZE == 0);
ffffffffc02026b0:	17d2                	slli	a5,a5,0x34
ffffffffc02026b2:	20079a63          	bnez	a5,ffffffffc02028c6 <exit_range+0x236>
    assert(USER_ACCESS(start, end));
ffffffffc02026b6:	002007b7          	lui	a5,0x200
ffffffffc02026ba:	24f5e463          	bltu	a1,a5,ffffffffc0202902 <exit_range+0x272>
ffffffffc02026be:	8ab2                	mv	s5,a2
ffffffffc02026c0:	24c5f163          	bgeu	a1,a2,ffffffffc0202902 <exit_range+0x272>
ffffffffc02026c4:	4785                	li	a5,1
ffffffffc02026c6:	07fe                	slli	a5,a5,0x1f
ffffffffc02026c8:	22c7ed63          	bltu	a5,a2,ffffffffc0202902 <exit_range+0x272>
    d1start = ROUNDDOWN(start, PDSIZE);
ffffffffc02026cc:	c00009b7          	lui	s3,0xc0000
ffffffffc02026d0:	0135f9b3          	and	s3,a1,s3
    d0start = ROUNDDOWN(start, PTSIZE);
ffffffffc02026d4:	ffe00937          	lui	s2,0xffe00
ffffffffc02026d8:	400007b7          	lui	a5,0x40000
    return KADDR(page2pa(page));
ffffffffc02026dc:	5cfd                	li	s9,-1
ffffffffc02026de:	8c2a                	mv	s8,a0
ffffffffc02026e0:	0125f933          	and	s2,a1,s2
ffffffffc02026e4:	99be                	add	s3,s3,a5
    if (PPN(pa) >= npage)
ffffffffc02026e6:	000b0d17          	auipc	s10,0xb0
ffffffffc02026ea:	f92d0d13          	addi	s10,s10,-110 # ffffffffc02b2678 <npage>
    return KADDR(page2pa(page));
ffffffffc02026ee:	00ccdc93          	srli	s9,s9,0xc
    return &pages[PPN(pa) - nbase];
ffffffffc02026f2:	000b0717          	auipc	a4,0xb0
ffffffffc02026f6:	f8e70713          	addi	a4,a4,-114 # ffffffffc02b2680 <pages>
        pmm_manager->free_pages(base, n);
ffffffffc02026fa:	000b0d97          	auipc	s11,0xb0
ffffffffc02026fe:	f8ed8d93          	addi	s11,s11,-114 # ffffffffc02b2688 <pmm_manager>
        pde1 = pgdir[PDX1(d1start)];
ffffffffc0202702:	c0000437          	lui	s0,0xc0000
ffffffffc0202706:	944e                	add	s0,s0,s3
ffffffffc0202708:	8079                	srli	s0,s0,0x1e
ffffffffc020270a:	1ff47413          	andi	s0,s0,511
ffffffffc020270e:	040e                	slli	s0,s0,0x3
ffffffffc0202710:	9462                	add	s0,s0,s8
ffffffffc0202712:	00043a03          	ld	s4,0(s0) # ffffffffc0000000 <_binary_obj___user_exit_out_size+0xffffffffbfff4768>
        if (pde1 & PTE_V)
ffffffffc0202716:	001a7793          	andi	a5,s4,1
ffffffffc020271a:	eb99                	bnez	a5,ffffffffc0202730 <exit_range+0xa0>
    } while (d1start != 0 && d1start < end);
ffffffffc020271c:	12098463          	beqz	s3,ffffffffc0202844 <exit_range+0x1b4>
ffffffffc0202720:	400007b7          	lui	a5,0x40000
ffffffffc0202724:	97ce                	add	a5,a5,s3
ffffffffc0202726:	894e                	mv	s2,s3
ffffffffc0202728:	1159fe63          	bgeu	s3,s5,ffffffffc0202844 <exit_range+0x1b4>
ffffffffc020272c:	89be                	mv	s3,a5
ffffffffc020272e:	bfd1                	j	ffffffffc0202702 <exit_range+0x72>
    if (PPN(pa) >= npage)
ffffffffc0202730:	000d3783          	ld	a5,0(s10)
    return pa2page(PDE_ADDR(pde));
ffffffffc0202734:	0a0a                	slli	s4,s4,0x2
ffffffffc0202736:	00ca5a13          	srli	s4,s4,0xc
    if (PPN(pa) >= npage)
ffffffffc020273a:	1cfa7263          	bgeu	s4,a5,ffffffffc02028fe <exit_range+0x26e>
    return &pages[PPN(pa) - nbase];
ffffffffc020273e:	fff80637          	lui	a2,0xfff80
ffffffffc0202742:	9652                	add	a2,a2,s4
    return page - pages + nbase;
ffffffffc0202744:	000806b7          	lui	a3,0x80
ffffffffc0202748:	96b2                	add	a3,a3,a2
    return KADDR(page2pa(page));
ffffffffc020274a:	0196f5b3          	and	a1,a3,s9
    return &pages[PPN(pa) - nbase];
ffffffffc020274e:	061a                	slli	a2,a2,0x6
    return page2ppn(page) << PGSHIFT;
ffffffffc0202750:	06b2                	slli	a3,a3,0xc
    return KADDR(page2pa(page));
ffffffffc0202752:	18f5fa63          	bgeu	a1,a5,ffffffffc02028e6 <exit_range+0x256>
ffffffffc0202756:	000b0817          	auipc	a6,0xb0
ffffffffc020275a:	f3a80813          	addi	a6,a6,-198 # ffffffffc02b2690 <va_pa_offset>
ffffffffc020275e:	00083b03          	ld	s6,0(a6)
            free_pd0 = 1;
ffffffffc0202762:	4b85                	li	s7,1
    return &pages[PPN(pa) - nbase];
ffffffffc0202764:	fff80e37          	lui	t3,0xfff80
    return KADDR(page2pa(page));
ffffffffc0202768:	9b36                	add	s6,s6,a3
    return page - pages + nbase;
ffffffffc020276a:	00080337          	lui	t1,0x80
ffffffffc020276e:	6885                	lui	a7,0x1
ffffffffc0202770:	a819                	j	ffffffffc0202786 <exit_range+0xf6>
                    free_pd0 = 0;
ffffffffc0202772:	4b81                	li	s7,0
                d0start += PTSIZE;
ffffffffc0202774:	002007b7          	lui	a5,0x200
ffffffffc0202778:	993e                	add	s2,s2,a5
            } while (d0start != 0 && d0start < d1start + PDSIZE && d0start < end);
ffffffffc020277a:	08090c63          	beqz	s2,ffffffffc0202812 <exit_range+0x182>
ffffffffc020277e:	09397a63          	bgeu	s2,s3,ffffffffc0202812 <exit_range+0x182>
ffffffffc0202782:	0f597063          	bgeu	s2,s5,ffffffffc0202862 <exit_range+0x1d2>
                pde0 = pd0[PDX0(d0start)];
ffffffffc0202786:	01595493          	srli	s1,s2,0x15
ffffffffc020278a:	1ff4f493          	andi	s1,s1,511
ffffffffc020278e:	048e                	slli	s1,s1,0x3
ffffffffc0202790:	94da                	add	s1,s1,s6
ffffffffc0202792:	609c                	ld	a5,0(s1)
                if (pde0 & PTE_V)
ffffffffc0202794:	0017f693          	andi	a3,a5,1
ffffffffc0202798:	dee9                	beqz	a3,ffffffffc0202772 <exit_range+0xe2>
    if (PPN(pa) >= npage)
ffffffffc020279a:	000d3583          	ld	a1,0(s10)
    return pa2page(PDE_ADDR(pde));
ffffffffc020279e:	078a                	slli	a5,a5,0x2
ffffffffc02027a0:	83b1                	srli	a5,a5,0xc
    if (PPN(pa) >= npage)
ffffffffc02027a2:	14b7fe63          	bgeu	a5,a1,ffffffffc02028fe <exit_range+0x26e>
    return &pages[PPN(pa) - nbase];
ffffffffc02027a6:	97f2                	add	a5,a5,t3
    return page - pages + nbase;
ffffffffc02027a8:	006786b3          	add	a3,a5,t1
    return KADDR(page2pa(page));
ffffffffc02027ac:	0196feb3          	and	t4,a3,s9
    return &pages[PPN(pa) - nbase];
ffffffffc02027b0:	00679513          	slli	a0,a5,0x6
    return page2ppn(page) << PGSHIFT;
ffffffffc02027b4:	06b2                	slli	a3,a3,0xc
    return KADDR(page2pa(page));
ffffffffc02027b6:	12bef863          	bgeu	t4,a1,ffffffffc02028e6 <exit_range+0x256>
ffffffffc02027ba:	00083783          	ld	a5,0(a6)
ffffffffc02027be:	96be                	add	a3,a3,a5
                    for (int i = 0; i < NPTEENTRY; i++)
ffffffffc02027c0:	011685b3          	add	a1,a3,a7
                        if (pt[i] & PTE_V)
ffffffffc02027c4:	629c                	ld	a5,0(a3)
ffffffffc02027c6:	8b85                	andi	a5,a5,1
ffffffffc02027c8:	f7d5                	bnez	a5,ffffffffc0202774 <exit_range+0xe4>
                    for (int i = 0; i < NPTEENTRY; i++)
ffffffffc02027ca:	06a1                	addi	a3,a3,8
ffffffffc02027cc:	fed59ce3          	bne	a1,a3,ffffffffc02027c4 <exit_range+0x134>
    return &pages[PPN(pa) - nbase];
ffffffffc02027d0:	631c                	ld	a5,0(a4)
ffffffffc02027d2:	953e                	add	a0,a0,a5
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc02027d4:	100027f3          	csrr	a5,sstatus
ffffffffc02027d8:	8b89                	andi	a5,a5,2
ffffffffc02027da:	e7d9                	bnez	a5,ffffffffc0202868 <exit_range+0x1d8>
        pmm_manager->free_pages(base, n);
ffffffffc02027dc:	000db783          	ld	a5,0(s11)
ffffffffc02027e0:	4585                	li	a1,1
ffffffffc02027e2:	e032                	sd	a2,0(sp)
ffffffffc02027e4:	739c                	ld	a5,32(a5)
ffffffffc02027e6:	9782                	jalr	a5
    if (flag)
ffffffffc02027e8:	6602                	ld	a2,0(sp)
ffffffffc02027ea:	000b0817          	auipc	a6,0xb0
ffffffffc02027ee:	ea680813          	addi	a6,a6,-346 # ffffffffc02b2690 <va_pa_offset>
ffffffffc02027f2:	fff80e37          	lui	t3,0xfff80
ffffffffc02027f6:	00080337          	lui	t1,0x80
ffffffffc02027fa:	6885                	lui	a7,0x1
ffffffffc02027fc:	000b0717          	auipc	a4,0xb0
ffffffffc0202800:	e8470713          	addi	a4,a4,-380 # ffffffffc02b2680 <pages>
                        pd0[PDX0(d0start)] = 0;
ffffffffc0202804:	0004b023          	sd	zero,0(s1)
                d0start += PTSIZE;
ffffffffc0202808:	002007b7          	lui	a5,0x200
ffffffffc020280c:	993e                	add	s2,s2,a5
            } while (d0start != 0 && d0start < d1start + PDSIZE && d0start < end);
ffffffffc020280e:	f60918e3          	bnez	s2,ffffffffc020277e <exit_range+0xee>
            if (free_pd0)
ffffffffc0202812:	f00b85e3          	beqz	s7,ffffffffc020271c <exit_range+0x8c>
    if (PPN(pa) >= npage)
ffffffffc0202816:	000d3783          	ld	a5,0(s10)
ffffffffc020281a:	0efa7263          	bgeu	s4,a5,ffffffffc02028fe <exit_range+0x26e>
    return &pages[PPN(pa) - nbase];
ffffffffc020281e:	6308                	ld	a0,0(a4)
ffffffffc0202820:	9532                	add	a0,a0,a2
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0202822:	100027f3          	csrr	a5,sstatus
ffffffffc0202826:	8b89                	andi	a5,a5,2
ffffffffc0202828:	efad                	bnez	a5,ffffffffc02028a2 <exit_range+0x212>
        pmm_manager->free_pages(base, n);
ffffffffc020282a:	000db783          	ld	a5,0(s11)
ffffffffc020282e:	4585                	li	a1,1
ffffffffc0202830:	739c                	ld	a5,32(a5)
ffffffffc0202832:	9782                	jalr	a5
ffffffffc0202834:	000b0717          	auipc	a4,0xb0
ffffffffc0202838:	e4c70713          	addi	a4,a4,-436 # ffffffffc02b2680 <pages>
                pgdir[PDX1(d1start)] = 0;
ffffffffc020283c:	00043023          	sd	zero,0(s0)
    } while (d1start != 0 && d1start < end);
ffffffffc0202840:	ee0990e3          	bnez	s3,ffffffffc0202720 <exit_range+0x90>
}
ffffffffc0202844:	70e6                	ld	ra,120(sp)
ffffffffc0202846:	7446                	ld	s0,112(sp)
ffffffffc0202848:	74a6                	ld	s1,104(sp)
ffffffffc020284a:	7906                	ld	s2,96(sp)
ffffffffc020284c:	69e6                	ld	s3,88(sp)
ffffffffc020284e:	6a46                	ld	s4,80(sp)
ffffffffc0202850:	6aa6                	ld	s5,72(sp)
ffffffffc0202852:	6b06                	ld	s6,64(sp)
ffffffffc0202854:	7be2                	ld	s7,56(sp)
ffffffffc0202856:	7c42                	ld	s8,48(sp)
ffffffffc0202858:	7ca2                	ld	s9,40(sp)
ffffffffc020285a:	7d02                	ld	s10,32(sp)
ffffffffc020285c:	6de2                	ld	s11,24(sp)
ffffffffc020285e:	6109                	addi	sp,sp,128
ffffffffc0202860:	8082                	ret
            if (free_pd0)
ffffffffc0202862:	ea0b8fe3          	beqz	s7,ffffffffc0202720 <exit_range+0x90>
ffffffffc0202866:	bf45                	j	ffffffffc0202816 <exit_range+0x186>
ffffffffc0202868:	e032                	sd	a2,0(sp)
        intr_disable();
ffffffffc020286a:	e42a                	sd	a0,8(sp)
ffffffffc020286c:	922fe0ef          	jal	ra,ffffffffc020098e <intr_disable>
        pmm_manager->free_pages(base, n);
ffffffffc0202870:	000db783          	ld	a5,0(s11)
ffffffffc0202874:	6522                	ld	a0,8(sp)
ffffffffc0202876:	4585                	li	a1,1
ffffffffc0202878:	739c                	ld	a5,32(a5)
ffffffffc020287a:	9782                	jalr	a5
        intr_enable();
ffffffffc020287c:	90cfe0ef          	jal	ra,ffffffffc0200988 <intr_enable>
ffffffffc0202880:	6602                	ld	a2,0(sp)
ffffffffc0202882:	000b0717          	auipc	a4,0xb0
ffffffffc0202886:	dfe70713          	addi	a4,a4,-514 # ffffffffc02b2680 <pages>
ffffffffc020288a:	6885                	lui	a7,0x1
ffffffffc020288c:	00080337          	lui	t1,0x80
ffffffffc0202890:	fff80e37          	lui	t3,0xfff80
ffffffffc0202894:	000b0817          	auipc	a6,0xb0
ffffffffc0202898:	dfc80813          	addi	a6,a6,-516 # ffffffffc02b2690 <va_pa_offset>
                        pd0[PDX0(d0start)] = 0;
ffffffffc020289c:	0004b023          	sd	zero,0(s1)
ffffffffc02028a0:	b7a5                	j	ffffffffc0202808 <exit_range+0x178>
ffffffffc02028a2:	e02a                	sd	a0,0(sp)
        intr_disable();
ffffffffc02028a4:	8eafe0ef          	jal	ra,ffffffffc020098e <intr_disable>
        pmm_manager->free_pages(base, n);
ffffffffc02028a8:	000db783          	ld	a5,0(s11)
ffffffffc02028ac:	6502                	ld	a0,0(sp)
ffffffffc02028ae:	4585                	li	a1,1
ffffffffc02028b0:	739c                	ld	a5,32(a5)
ffffffffc02028b2:	9782                	jalr	a5
        intr_enable();
ffffffffc02028b4:	8d4fe0ef          	jal	ra,ffffffffc0200988 <intr_enable>
ffffffffc02028b8:	000b0717          	auipc	a4,0xb0
ffffffffc02028bc:	dc870713          	addi	a4,a4,-568 # ffffffffc02b2680 <pages>
                pgdir[PDX1(d1start)] = 0;
ffffffffc02028c0:	00043023          	sd	zero,0(s0)
ffffffffc02028c4:	bfb5                	j	ffffffffc0202840 <exit_range+0x1b0>
    assert(start % PGSIZE == 0 && end % PGSIZE == 0);
ffffffffc02028c6:	00004697          	auipc	a3,0x4
ffffffffc02028ca:	5fa68693          	addi	a3,a3,1530 # ffffffffc0206ec0 <default_pmm_manager+0x108>
ffffffffc02028ce:	00004617          	auipc	a2,0x4
ffffffffc02028d2:	13a60613          	addi	a2,a2,314 # ffffffffc0206a08 <commands+0x6b0>
ffffffffc02028d6:	15b00593          	li	a1,347
ffffffffc02028da:	00004517          	auipc	a0,0x4
ffffffffc02028de:	5d650513          	addi	a0,a0,1494 # ffffffffc0206eb0 <default_pmm_manager+0xf8>
ffffffffc02028e2:	b6dfd0ef          	jal	ra,ffffffffc020044e <__panic>
    return KADDR(page2pa(page));
ffffffffc02028e6:	00004617          	auipc	a2,0x4
ffffffffc02028ea:	0ea60613          	addi	a2,a2,234 # ffffffffc02069d0 <commands+0x678>
ffffffffc02028ee:	07100593          	li	a1,113
ffffffffc02028f2:	00004517          	auipc	a0,0x4
ffffffffc02028f6:	0ae50513          	addi	a0,a0,174 # ffffffffc02069a0 <commands+0x648>
ffffffffc02028fa:	b55fd0ef          	jal	ra,ffffffffc020044e <__panic>
ffffffffc02028fe:	8e1ff0ef          	jal	ra,ffffffffc02021de <pa2page.part.0>
    assert(USER_ACCESS(start, end));
ffffffffc0202902:	00004697          	auipc	a3,0x4
ffffffffc0202906:	5ee68693          	addi	a3,a3,1518 # ffffffffc0206ef0 <default_pmm_manager+0x138>
ffffffffc020290a:	00004617          	auipc	a2,0x4
ffffffffc020290e:	0fe60613          	addi	a2,a2,254 # ffffffffc0206a08 <commands+0x6b0>
ffffffffc0202912:	15c00593          	li	a1,348
ffffffffc0202916:	00004517          	auipc	a0,0x4
ffffffffc020291a:	59a50513          	addi	a0,a0,1434 # ffffffffc0206eb0 <default_pmm_manager+0xf8>
ffffffffc020291e:	b31fd0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc0202922 <page_insert>:
{
ffffffffc0202922:	7179                	addi	sp,sp,-48
ffffffffc0202924:	e44e                	sd	s3,8(sp)
ffffffffc0202926:	89b2                	mv	s3,a2
ffffffffc0202928:	e84a                	sd	s2,16(sp)
    pte_t *ptep = get_pte(pgdir, la, 1);
ffffffffc020292a:	4605                	li	a2,1
{
ffffffffc020292c:	892e                	mv	s2,a1
    pte_t *ptep = get_pte(pgdir, la, 1);
ffffffffc020292e:	85ce                	mv	a1,s3
{
ffffffffc0202930:	ec26                	sd	s1,24(sp)
ffffffffc0202932:	f406                	sd	ra,40(sp)
ffffffffc0202934:	f022                	sd	s0,32(sp)
ffffffffc0202936:	84b6                	mv	s1,a3
    pte_t *ptep = get_pte(pgdir, la, 1);
ffffffffc0202938:	997ff0ef          	jal	ra,ffffffffc02022ce <get_pte>
    if (ptep == NULL)
ffffffffc020293c:	c171                	beqz	a0,ffffffffc0202a00 <page_insert+0xde>
    if (*ptep & PTE_V)
ffffffffc020293e:	611c                	ld	a5,0(a0)
ffffffffc0202940:	0017f713          	andi	a4,a5,1
ffffffffc0202944:	eb39                	bnez	a4,ffffffffc020299a <page_insert+0x78>
    return &pages[PPN(pa) - nbase];
ffffffffc0202946:	000b0797          	auipc	a5,0xb0
ffffffffc020294a:	d3a7b783          	ld	a5,-710(a5) # ffffffffc02b2680 <pages>
    struct Page *old_page = NULL;
ffffffffc020294e:	4401                	li	s0,0
    if (old_page != page)
ffffffffc0202950:	01240763          	beq	s0,s2,ffffffffc020295e <page_insert+0x3c>
    page->ref += 1;
ffffffffc0202954:	00092703          	lw	a4,0(s2) # ffffffffffe00000 <end+0x3fb4d94c>
ffffffffc0202958:	2705                	addiw	a4,a4,1
ffffffffc020295a:	00e92023          	sw	a4,0(s2)
    return page - pages + nbase;
ffffffffc020295e:	40f907b3          	sub	a5,s2,a5
ffffffffc0202962:	00080737          	lui	a4,0x80
ffffffffc0202966:	8799                	srai	a5,a5,0x6
ffffffffc0202968:	97ba                	add	a5,a5,a4
    return (ppn << PTE_PPN_SHIFT) | PTE_V | type;
ffffffffc020296a:	07aa                	slli	a5,a5,0xa
ffffffffc020296c:	8cdd                	or	s1,s1,a5
ffffffffc020296e:	0014e493          	ori	s1,s1,1
    *ptep = pte_create(page2ppn(page), PTE_V | perm);
ffffffffc0202972:	e104                	sd	s1,0(a0)
    asm volatile("sfence.vma %0" : : "r"(la));
ffffffffc0202974:	12098073          	sfence.vma	s3
    if (old_page != NULL && old_page != page && page_ref_dec(old_page) == 0)
ffffffffc0202978:	c801                	beqz	s0,ffffffffc0202988 <page_insert+0x66>
ffffffffc020297a:	01240763          	beq	s0,s2,ffffffffc0202988 <page_insert+0x66>
    page->ref -= 1;
ffffffffc020297e:	401c                	lw	a5,0(s0)
ffffffffc0202980:	fff7849b          	addiw	s1,a5,-1
ffffffffc0202984:	c004                	sw	s1,0(s0)
ffffffffc0202986:	cc85                	beqz	s1,ffffffffc02029be <page_insert+0x9c>
    return 0;
ffffffffc0202988:	4481                	li	s1,0
}
ffffffffc020298a:	70a2                	ld	ra,40(sp)
ffffffffc020298c:	7402                	ld	s0,32(sp)
ffffffffc020298e:	6942                	ld	s2,16(sp)
ffffffffc0202990:	69a2                	ld	s3,8(sp)
ffffffffc0202992:	8526                	mv	a0,s1
ffffffffc0202994:	64e2                	ld	s1,24(sp)
ffffffffc0202996:	6145                	addi	sp,sp,48
ffffffffc0202998:	8082                	ret
    return pa2page(PTE_ADDR(pte));
ffffffffc020299a:	078a                	slli	a5,a5,0x2
ffffffffc020299c:	83b1                	srli	a5,a5,0xc
    if (PPN(pa) >= npage)
ffffffffc020299e:	000b0717          	auipc	a4,0xb0
ffffffffc02029a2:	cda73703          	ld	a4,-806(a4) # ffffffffc02b2678 <npage>
ffffffffc02029a6:	04e7ff63          	bgeu	a5,a4,ffffffffc0202a04 <page_insert+0xe2>
    return &pages[PPN(pa) - nbase];
ffffffffc02029aa:	fff80437          	lui	s0,0xfff80
ffffffffc02029ae:	943e                	add	s0,s0,a5
ffffffffc02029b0:	041a                	slli	s0,s0,0x6
ffffffffc02029b2:	000b0797          	auipc	a5,0xb0
ffffffffc02029b6:	cce7b783          	ld	a5,-818(a5) # ffffffffc02b2680 <pages>
ffffffffc02029ba:	943e                	add	s0,s0,a5
ffffffffc02029bc:	bf51                	j	ffffffffc0202950 <page_insert+0x2e>
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc02029be:	100027f3          	csrr	a5,sstatus
ffffffffc02029c2:	8b89                	andi	a5,a5,2
ffffffffc02029c4:	e38d                	bnez	a5,ffffffffc02029e6 <page_insert+0xc4>
        pmm_manager->free_pages(base, n);
ffffffffc02029c6:	000b0797          	auipc	a5,0xb0
ffffffffc02029ca:	cc27b783          	ld	a5,-830(a5) # ffffffffc02b2688 <pmm_manager>
ffffffffc02029ce:	739c                	ld	a5,32(a5)
ffffffffc02029d0:	8522                	mv	a0,s0
ffffffffc02029d2:	4585                	li	a1,1
ffffffffc02029d4:	9782                	jalr	a5
}
ffffffffc02029d6:	70a2                	ld	ra,40(sp)
ffffffffc02029d8:	7402                	ld	s0,32(sp)
ffffffffc02029da:	6942                	ld	s2,16(sp)
ffffffffc02029dc:	69a2                	ld	s3,8(sp)
ffffffffc02029de:	8526                	mv	a0,s1
ffffffffc02029e0:	64e2                	ld	s1,24(sp)
ffffffffc02029e2:	6145                	addi	sp,sp,48
ffffffffc02029e4:	8082                	ret
        intr_disable();
ffffffffc02029e6:	fa9fd0ef          	jal	ra,ffffffffc020098e <intr_disable>
        pmm_manager->free_pages(base, n);
ffffffffc02029ea:	000b0797          	auipc	a5,0xb0
ffffffffc02029ee:	c9e7b783          	ld	a5,-866(a5) # ffffffffc02b2688 <pmm_manager>
ffffffffc02029f2:	739c                	ld	a5,32(a5)
ffffffffc02029f4:	4585                	li	a1,1
ffffffffc02029f6:	8522                	mv	a0,s0
ffffffffc02029f8:	9782                	jalr	a5
        intr_enable();
ffffffffc02029fa:	f8ffd0ef          	jal	ra,ffffffffc0200988 <intr_enable>
ffffffffc02029fe:	b771                	j	ffffffffc020298a <page_insert+0x68>
        return -E_NO_MEM;
ffffffffc0202a00:	54f1                	li	s1,-4
ffffffffc0202a02:	b761                	j	ffffffffc020298a <page_insert+0x68>
ffffffffc0202a04:	fdaff0ef          	jal	ra,ffffffffc02021de <pa2page.part.0>

ffffffffc0202a08 <copy_range>:
{
ffffffffc0202a08:	711d                	addi	sp,sp,-96
ffffffffc0202a0a:	ec86                	sd	ra,88(sp)
ffffffffc0202a0c:	e8a2                	sd	s0,80(sp)
ffffffffc0202a0e:	e4a6                	sd	s1,72(sp)
ffffffffc0202a10:	e0ca                	sd	s2,64(sp)
ffffffffc0202a12:	fc4e                	sd	s3,56(sp)
ffffffffc0202a14:	f852                	sd	s4,48(sp)
ffffffffc0202a16:	f456                	sd	s5,40(sp)
ffffffffc0202a18:	f05a                	sd	s6,32(sp)
ffffffffc0202a1a:	ec5e                	sd	s7,24(sp)
ffffffffc0202a1c:	e862                	sd	s8,16(sp)
ffffffffc0202a1e:	e466                	sd	s9,8(sp)
ffffffffc0202a20:	e06a                	sd	s10,0(sp)
    assert(to != NULL && from != NULL && to != from);
ffffffffc0202a22:	c56d                	beqz	a0,ffffffffc0202b0c <copy_range+0x104>
ffffffffc0202a24:	84ae                	mv	s1,a1
ffffffffc0202a26:	c1fd                	beqz	a1,ffffffffc0202b0c <copy_range+0x104>
ffffffffc0202a28:	89aa                	mv	s3,a0
ffffffffc0202a2a:	0eb50163          	beq	a0,a1,ffffffffc0202b0c <copy_range+0x104>
    assert(start % PGSIZE == 0 && end % PGSIZE == 0);
ffffffffc0202a2e:	00d667b3          	or	a5,a2,a3
ffffffffc0202a32:	17d2                	slli	a5,a5,0x34
ffffffffc0202a34:	8432                	mv	s0,a2
ffffffffc0202a36:	8936                	mv	s2,a3
ffffffffc0202a38:	0e079a63          	bnez	a5,ffffffffc0202b2c <copy_range+0x124>
    assert(USER_ACCESS(start, end));
ffffffffc0202a3c:	002007b7          	lui	a5,0x200
ffffffffc0202a40:	0af66663          	bltu	a2,a5,ffffffffc0202aec <copy_range+0xe4>
ffffffffc0202a44:	0ad67463          	bgeu	a2,a3,ffffffffc0202aec <copy_range+0xe4>
ffffffffc0202a48:	4785                	li	a5,1
ffffffffc0202a4a:	07fe                	slli	a5,a5,0x1f
ffffffffc0202a4c:	0ad7e063          	bltu	a5,a3,ffffffffc0202aec <copy_range+0xe4>
ffffffffc0202a50:	8a3a                	mv	s4,a4
    if (PPN(pa) >= npage)
ffffffffc0202a52:	000b0c17          	auipc	s8,0xb0
ffffffffc0202a56:	c26c0c13          	addi	s8,s8,-986 # ffffffffc02b2678 <npage>
    return &pages[PPN(pa) - nbase];
ffffffffc0202a5a:	000b0b97          	auipc	s7,0xb0
ffffffffc0202a5e:	c26b8b93          	addi	s7,s7,-986 # ffffffffc02b2680 <pages>
ffffffffc0202a62:	fff80b37          	lui	s6,0xfff80
                start += PGSIZE;
ffffffffc0202a66:	6a85                	lui	s5,0x1
            start = ROUNDDOWN(start + PTSIZE, PTSIZE);
ffffffffc0202a68:	00200d37          	lui	s10,0x200
ffffffffc0202a6c:	ffe00cb7          	lui	s9,0xffe00
        pte_t *ptep = get_pte(from, start, 0);
ffffffffc0202a70:	4601                	li	a2,0
ffffffffc0202a72:	85a2                	mv	a1,s0
ffffffffc0202a74:	8526                	mv	a0,s1
ffffffffc0202a76:	859ff0ef          	jal	ra,ffffffffc02022ce <get_pte>
        if (ptep == NULL)
ffffffffc0202a7a:	c13d                	beqz	a0,ffffffffc0202ae0 <copy_range+0xd8>
        if (*ptep & PTE_V)
ffffffffc0202a7c:	6114                	ld	a3,0(a0)
ffffffffc0202a7e:	0016f793          	andi	a5,a3,1
ffffffffc0202a82:	cbb1                	beqz	a5,ffffffffc0202ad6 <copy_range+0xce>
            if (!share)
ffffffffc0202a84:	020a1663          	bnez	s4,ffffffffc0202ab0 <copy_range+0xa8>
                int ret = cow_share_page(to, from, start);
ffffffffc0202a88:	8622                	mv	a2,s0
ffffffffc0202a8a:	85a6                	mv	a1,s1
ffffffffc0202a8c:	854e                	mv	a0,s3
ffffffffc0202a8e:	c74fe0ef          	jal	ra,ffffffffc0200f02 <cow_share_page>
                if (ret != 0) return ret;
ffffffffc0202a92:	c131                	beqz	a0,ffffffffc0202ad6 <copy_range+0xce>
}
ffffffffc0202a94:	60e6                	ld	ra,88(sp)
ffffffffc0202a96:	6446                	ld	s0,80(sp)
ffffffffc0202a98:	64a6                	ld	s1,72(sp)
ffffffffc0202a9a:	6906                	ld	s2,64(sp)
ffffffffc0202a9c:	79e2                	ld	s3,56(sp)
ffffffffc0202a9e:	7a42                	ld	s4,48(sp)
ffffffffc0202aa0:	7aa2                	ld	s5,40(sp)
ffffffffc0202aa2:	7b02                	ld	s6,32(sp)
ffffffffc0202aa4:	6be2                	ld	s7,24(sp)
ffffffffc0202aa6:	6c42                	ld	s8,16(sp)
ffffffffc0202aa8:	6ca2                	ld	s9,8(sp)
ffffffffc0202aaa:	6d02                	ld	s10,0(sp)
ffffffffc0202aac:	6125                	addi	sp,sp,96
ffffffffc0202aae:	8082                	ret
    if (PPN(pa) >= npage)
ffffffffc0202ab0:	000c3703          	ld	a4,0(s8)
    return pa2page(PTE_ADDR(pte));
ffffffffc0202ab4:	00269793          	slli	a5,a3,0x2
ffffffffc0202ab8:	83b1                	srli	a5,a5,0xc
            uint32_t perm = *ptep & (PTE_USER | PTE_COW);
ffffffffc0202aba:	11f6f693          	andi	a3,a3,287
    if (PPN(pa) >= npage)
ffffffffc0202abe:	08e7f763          	bgeu	a5,a4,ffffffffc0202b4c <copy_range+0x144>
    return &pages[PPN(pa) - nbase];
ffffffffc0202ac2:	000bb583          	ld	a1,0(s7)
ffffffffc0202ac6:	97da                	add	a5,a5,s6
ffffffffc0202ac8:	079a                	slli	a5,a5,0x6
            int ret = page_insert(to, page, start, perm);
ffffffffc0202aca:	8622                	mv	a2,s0
ffffffffc0202acc:	95be                	add	a1,a1,a5
ffffffffc0202ace:	854e                	mv	a0,s3
ffffffffc0202ad0:	e53ff0ef          	jal	ra,ffffffffc0202922 <page_insert>
            if (ret != 0)
ffffffffc0202ad4:	f161                	bnez	a0,ffffffffc0202a94 <copy_range+0x8c>
                start += PGSIZE;
ffffffffc0202ad6:	9456                	add	s0,s0,s5
    while (start < end)
ffffffffc0202ad8:	f9246ce3          	bltu	s0,s2,ffffffffc0202a70 <copy_range+0x68>
    return 0;
ffffffffc0202adc:	4501                	li	a0,0
ffffffffc0202ade:	bf5d                	j	ffffffffc0202a94 <copy_range+0x8c>
            start = ROUNDDOWN(start + PTSIZE, PTSIZE);
ffffffffc0202ae0:	946a                	add	s0,s0,s10
ffffffffc0202ae2:	01947433          	and	s0,s0,s9
    while (start < end)
ffffffffc0202ae6:	f92465e3          	bltu	s0,s2,ffffffffc0202a70 <copy_range+0x68>
ffffffffc0202aea:	bfcd                	j	ffffffffc0202adc <copy_range+0xd4>
    assert(USER_ACCESS(start, end));
ffffffffc0202aec:	00004697          	auipc	a3,0x4
ffffffffc0202af0:	40468693          	addi	a3,a3,1028 # ffffffffc0206ef0 <default_pmm_manager+0x138>
ffffffffc0202af4:	00004617          	auipc	a2,0x4
ffffffffc0202af8:	f1460613          	addi	a2,a2,-236 # ffffffffc0206a08 <commands+0x6b0>
ffffffffc0202afc:	19c00593          	li	a1,412
ffffffffc0202b00:	00004517          	auipc	a0,0x4
ffffffffc0202b04:	3b050513          	addi	a0,a0,944 # ffffffffc0206eb0 <default_pmm_manager+0xf8>
ffffffffc0202b08:	947fd0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(to != NULL && from != NULL && to != from);
ffffffffc0202b0c:	00004697          	auipc	a3,0x4
ffffffffc0202b10:	3fc68693          	addi	a3,a3,1020 # ffffffffc0206f08 <default_pmm_manager+0x150>
ffffffffc0202b14:	00004617          	auipc	a2,0x4
ffffffffc0202b18:	ef460613          	addi	a2,a2,-268 # ffffffffc0206a08 <commands+0x6b0>
ffffffffc0202b1c:	19a00593          	li	a1,410
ffffffffc0202b20:	00004517          	auipc	a0,0x4
ffffffffc0202b24:	39050513          	addi	a0,a0,912 # ffffffffc0206eb0 <default_pmm_manager+0xf8>
ffffffffc0202b28:	927fd0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(start % PGSIZE == 0 && end % PGSIZE == 0);
ffffffffc0202b2c:	00004697          	auipc	a3,0x4
ffffffffc0202b30:	39468693          	addi	a3,a3,916 # ffffffffc0206ec0 <default_pmm_manager+0x108>
ffffffffc0202b34:	00004617          	auipc	a2,0x4
ffffffffc0202b38:	ed460613          	addi	a2,a2,-300 # ffffffffc0206a08 <commands+0x6b0>
ffffffffc0202b3c:	19b00593          	li	a1,411
ffffffffc0202b40:	00004517          	auipc	a0,0x4
ffffffffc0202b44:	37050513          	addi	a0,a0,880 # ffffffffc0206eb0 <default_pmm_manager+0xf8>
ffffffffc0202b48:	907fd0ef          	jal	ra,ffffffffc020044e <__panic>
ffffffffc0202b4c:	e92ff0ef          	jal	ra,ffffffffc02021de <pa2page.part.0>

ffffffffc0202b50 <page_remove>:
{
ffffffffc0202b50:	1101                	addi	sp,sp,-32
    pte_t *ptep = get_pte(pgdir, la, 0);
ffffffffc0202b52:	4601                	li	a2,0
{
ffffffffc0202b54:	e426                	sd	s1,8(sp)
ffffffffc0202b56:	ec06                	sd	ra,24(sp)
ffffffffc0202b58:	e822                	sd	s0,16(sp)
ffffffffc0202b5a:	84ae                	mv	s1,a1
    pte_t *ptep = get_pte(pgdir, la, 0);
ffffffffc0202b5c:	f72ff0ef          	jal	ra,ffffffffc02022ce <get_pte>
    if (ptep == NULL || !(*ptep & PTE_V))
ffffffffc0202b60:	c509                	beqz	a0,ffffffffc0202b6a <page_remove+0x1a>
ffffffffc0202b62:	611c                	ld	a5,0(a0)
ffffffffc0202b64:	0017f713          	andi	a4,a5,1
ffffffffc0202b68:	e711                	bnez	a4,ffffffffc0202b74 <page_remove+0x24>
}
ffffffffc0202b6a:	60e2                	ld	ra,24(sp)
ffffffffc0202b6c:	6442                	ld	s0,16(sp)
ffffffffc0202b6e:	64a2                	ld	s1,8(sp)
ffffffffc0202b70:	6105                	addi	sp,sp,32
ffffffffc0202b72:	8082                	ret
    return pa2page(PTE_ADDR(pte));
ffffffffc0202b74:	078a                	slli	a5,a5,0x2
ffffffffc0202b76:	83b1                	srli	a5,a5,0xc
    if (PPN(pa) >= npage)
ffffffffc0202b78:	000b0717          	auipc	a4,0xb0
ffffffffc0202b7c:	b0073703          	ld	a4,-1280(a4) # ffffffffc02b2678 <npage>
ffffffffc0202b80:	06e7f463          	bgeu	a5,a4,ffffffffc0202be8 <page_remove+0x98>
    return &pages[PPN(pa) - nbase];
ffffffffc0202b84:	fff80737          	lui	a4,0xfff80
ffffffffc0202b88:	97ba                	add	a5,a5,a4
ffffffffc0202b8a:	000b0417          	auipc	s0,0xb0
ffffffffc0202b8e:	af643403          	ld	s0,-1290(s0) # ffffffffc02b2680 <pages>
ffffffffc0202b92:	079a                	slli	a5,a5,0x6
ffffffffc0202b94:	943e                	add	s0,s0,a5
    *ptep = 0;
ffffffffc0202b96:	00053023          	sd	zero,0(a0)
    asm volatile("sfence.vma %0" : : "r"(la));
ffffffffc0202b9a:	12048073          	sfence.vma	s1
    page->ref -= 1;
ffffffffc0202b9e:	401c                	lw	a5,0(s0)
ffffffffc0202ba0:	fff7871b          	addiw	a4,a5,-1
ffffffffc0202ba4:	c018                	sw	a4,0(s0)
    if (page_ref_dec(page) == 0)
ffffffffc0202ba6:	f371                	bnez	a4,ffffffffc0202b6a <page_remove+0x1a>
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0202ba8:	100027f3          	csrr	a5,sstatus
ffffffffc0202bac:	8b89                	andi	a5,a5,2
ffffffffc0202bae:	ef89                	bnez	a5,ffffffffc0202bc8 <page_remove+0x78>
        pmm_manager->free_pages(base, n);
ffffffffc0202bb0:	000b0797          	auipc	a5,0xb0
ffffffffc0202bb4:	ad87b783          	ld	a5,-1320(a5) # ffffffffc02b2688 <pmm_manager>
ffffffffc0202bb8:	8522                	mv	a0,s0
}
ffffffffc0202bba:	6442                	ld	s0,16(sp)
ffffffffc0202bbc:	60e2                	ld	ra,24(sp)
ffffffffc0202bbe:	64a2                	ld	s1,8(sp)
        pmm_manager->free_pages(base, n);
ffffffffc0202bc0:	739c                	ld	a5,32(a5)
ffffffffc0202bc2:	4585                	li	a1,1
}
ffffffffc0202bc4:	6105                	addi	sp,sp,32
        pmm_manager->free_pages(base, n);
ffffffffc0202bc6:	8782                	jr	a5
        intr_disable();
ffffffffc0202bc8:	dc7fd0ef          	jal	ra,ffffffffc020098e <intr_disable>
ffffffffc0202bcc:	000b0797          	auipc	a5,0xb0
ffffffffc0202bd0:	abc7b783          	ld	a5,-1348(a5) # ffffffffc02b2688 <pmm_manager>
ffffffffc0202bd4:	739c                	ld	a5,32(a5)
ffffffffc0202bd6:	8522                	mv	a0,s0
ffffffffc0202bd8:	4585                	li	a1,1
ffffffffc0202bda:	9782                	jalr	a5
}
ffffffffc0202bdc:	6442                	ld	s0,16(sp)
ffffffffc0202bde:	60e2                	ld	ra,24(sp)
ffffffffc0202be0:	64a2                	ld	s1,8(sp)
ffffffffc0202be2:	6105                	addi	sp,sp,32
        intr_enable();
ffffffffc0202be4:	da5fd06f          	j	ffffffffc0200988 <intr_enable>
ffffffffc0202be8:	df6ff0ef          	jal	ra,ffffffffc02021de <pa2page.part.0>

ffffffffc0202bec <pmm_init>:
    pmm_manager = &default_pmm_manager;
ffffffffc0202bec:	00004797          	auipc	a5,0x4
ffffffffc0202bf0:	1cc78793          	addi	a5,a5,460 # ffffffffc0206db8 <default_pmm_manager>
    cprintf("memory management: %s\n", pmm_manager->name);
ffffffffc0202bf4:	638c                	ld	a1,0(a5)
{
ffffffffc0202bf6:	7159                	addi	sp,sp,-112
ffffffffc0202bf8:	f45e                	sd	s7,40(sp)
    cprintf("memory management: %s\n", pmm_manager->name);
ffffffffc0202bfa:	00004517          	auipc	a0,0x4
ffffffffc0202bfe:	33e50513          	addi	a0,a0,830 # ffffffffc0206f38 <default_pmm_manager+0x180>
    pmm_manager = &default_pmm_manager;
ffffffffc0202c02:	000b0b97          	auipc	s7,0xb0
ffffffffc0202c06:	a86b8b93          	addi	s7,s7,-1402 # ffffffffc02b2688 <pmm_manager>
{
ffffffffc0202c0a:	f486                	sd	ra,104(sp)
ffffffffc0202c0c:	e8ca                	sd	s2,80(sp)
ffffffffc0202c0e:	e4ce                	sd	s3,72(sp)
ffffffffc0202c10:	e0d2                	sd	s4,64(sp)
    pmm_manager = &default_pmm_manager;
ffffffffc0202c12:	00fbb023          	sd	a5,0(s7)
{
ffffffffc0202c16:	f0a2                	sd	s0,96(sp)
ffffffffc0202c18:	eca6                	sd	s1,88(sp)
ffffffffc0202c1a:	fc56                	sd	s5,56(sp)
ffffffffc0202c1c:	f85a                	sd	s6,48(sp)
ffffffffc0202c1e:	f062                	sd	s8,32(sp)
ffffffffc0202c20:	ec66                	sd	s9,24(sp)
    cprintf("memory management: %s\n", pmm_manager->name);
ffffffffc0202c22:	d72fd0ef          	jal	ra,ffffffffc0200194 <cprintf>
    pmm_manager->init();
ffffffffc0202c26:	000bb783          	ld	a5,0(s7)
    va_pa_offset = PHYSICAL_MEMORY_OFFSET;
ffffffffc0202c2a:	000b0997          	auipc	s3,0xb0
ffffffffc0202c2e:	a6698993          	addi	s3,s3,-1434 # ffffffffc02b2690 <va_pa_offset>
    pmm_manager->init();
ffffffffc0202c32:	679c                	ld	a5,8(a5)
ffffffffc0202c34:	9782                	jalr	a5
    uint64_t mem_base = get_memory_base();
ffffffffc0202c36:	d3ffd0ef          	jal	ra,ffffffffc0200974 <get_memory_base>
ffffffffc0202c3a:	892a                	mv	s2,a0
    uint64_t mem_size = get_memory_size();
ffffffffc0202c3c:	d43fd0ef          	jal	ra,ffffffffc020097e <get_memory_size>
    va_pa_offset = PHYSICAL_MEMORY_OFFSET;
ffffffffc0202c40:	55f5                	li	a1,-3
ffffffffc0202c42:	05fa                	slli	a1,a1,0x1e
    if (mem_base != DRAM_BASE || mem_size == 0) {
ffffffffc0202c44:	4785                	li	a5,1
    va_pa_offset = PHYSICAL_MEMORY_OFFSET;
ffffffffc0202c46:	00b9b023          	sd	a1,0(s3)
    if (mem_base != DRAM_BASE || mem_size == 0) {
ffffffffc0202c4a:	07fe                	slli	a5,a5,0x1f
    uint64_t mem_size = get_memory_size();
ffffffffc0202c4c:	8a2a                	mv	s4,a0
    if (mem_base != DRAM_BASE || mem_size == 0) {
ffffffffc0202c4e:	04f912e3          	bne	s2,a5,ffffffffc0203492 <pmm_init+0x8a6>
ffffffffc0202c52:	040500e3          	beqz	a0,ffffffffc0203492 <pmm_init+0x8a6>
    if (mem_end < mem_base) {  // address overflow
ffffffffc0202c56:	800007b7          	lui	a5,0x80000
    uint64_t mem_end = mem_base + mem_size;
ffffffffc0202c5a:	992a                	add	s2,s2,a0
    if (mem_end < mem_base) {  // address overflow
ffffffffc0202c5c:	fff7c793          	not	a5,a5
ffffffffc0202c60:	1327f3e3          	bgeu	a5,s2,ffffffffc0203586 <pmm_init+0x99a>
    if (mem_end > (KERNTOP - va_pa_offset)) {
ffffffffc0202c64:	47c5                	li	a5,17
ffffffffc0202c66:	07ee                	slli	a5,a5,0x1b
ffffffffc0202c68:	5927ef63          	bltu	a5,s2,ffffffffc0203206 <pmm_init+0x61a>
ffffffffc0202c6c:	40100793          	li	a5,1025
ffffffffc0202c70:	07d6                	slli	a5,a5,0x15
ffffffffc0202c72:	86ae                	mv	a3,a1
    if (mem_end <= (KERNBASE - va_pa_offset)) {
ffffffffc0202c74:	2327ffe3          	bgeu	a5,s2,ffffffffc02036b2 <pmm_init+0xac6>
    npage = mem_end / PGSIZE;
ffffffffc0202c78:	00c95793          	srli	a5,s2,0xc
ffffffffc0202c7c:	000b0497          	auipc	s1,0xb0
ffffffffc0202c80:	9fc48493          	addi	s1,s1,-1540 # ffffffffc02b2678 <npage>
ffffffffc0202c84:	e09c                	sd	a5,0(s1)
    if (npage <= nbase) {
ffffffffc0202c86:	000805b7          	lui	a1,0x80
ffffffffc0202c8a:	20f5f8e3          	bgeu	a1,a5,ffffffffc020369a <pmm_init+0xaae>
        PADDR((uintptr_t)pages + sizeof(struct Page) * (npage - nbase));
ffffffffc0202c8e:	40b785b3          	sub	a1,a5,a1
ffffffffc0202c92:	777d                	lui	a4,0xfffff
ffffffffc0202c94:	000b1797          	auipc	a5,0xb1
ffffffffc0202c98:	a1f78793          	addi	a5,a5,-1505 # ffffffffc02b36b3 <end+0xfff>
ffffffffc0202c9c:	8ff9                	and	a5,a5,a4
    pages = (struct Page *)ROUNDUP((void *)end, PGSIZE);
ffffffffc0202c9e:	000b0b17          	auipc	s6,0xb0
ffffffffc0202ca2:	9e2b0b13          	addi	s6,s6,-1566 # ffffffffc02b2680 <pages>
        PADDR((uintptr_t)pages + sizeof(struct Page) * (npage - nbase));
ffffffffc0202ca6:	059a                	slli	a1,a1,0x6
    pages = (struct Page *)ROUNDUP((void *)end, PGSIZE);
ffffffffc0202ca8:	00fb3023          	sd	a5,0(s6)
        PADDR((uintptr_t)pages + sizeof(struct Page) * (npage - nbase));
ffffffffc0202cac:	95be                	add	a1,a1,a5
ffffffffc0202cae:	c0200737          	lui	a4,0xc0200
ffffffffc0202cb2:	1ce5e7e3          	bltu	a1,a4,ffffffffc0203680 <pmm_init+0xa94>
ffffffffc0202cb6:	8d95                	sub	a1,a1,a3
    for (size_t i = 0; i < npage - nbase; i++) {
ffffffffc0202cb8:	4801                	li	a6,0
 *
 * Note that @nr may be almost arbitrarily large; this function is not
 * restricted to acting on a single-word quantity.
 * */
static inline void set_bit(int nr, volatile void *addr) {
    __op_bit(or, __NOP, nr, ((volatile unsigned long *)addr));
ffffffffc0202cba:	4305                	li	t1,1
ffffffffc0202cbc:	fff806b7          	lui	a3,0xfff80
    if (descriptor_end > mem_end) {
ffffffffc0202cc0:	00b97663          	bgeu	s2,a1,ffffffffc0202ccc <pmm_init+0xe0>
ffffffffc0202cc4:	1a50006f          	j	ffffffffc0203668 <pmm_init+0xa7c>
        struct Page *p = pages + i;
ffffffffc0202cc8:	000b3783          	ld	a5,0(s6)
ffffffffc0202ccc:	00681893          	slli	a7,a6,0x6
ffffffffc0202cd0:	97c6                	add	a5,a5,a7
        p->ref = 0;
ffffffffc0202cd2:	0007a023          	sw	zero,0(a5)
        p->flags = 0;
ffffffffc0202cd6:	0007b423          	sd	zero,8(a5)
        p->property = 0;
ffffffffc0202cda:	0007a823          	sw	zero,16(a5)
ffffffffc0202cde:	07a1                	addi	a5,a5,8
ffffffffc0202ce0:	4067b02f          	amoor.d	zero,t1,(a5)
    for (size_t i = 0; i < npage - nbase; i++) {
ffffffffc0202ce4:	609c                	ld	a5,0(s1)
ffffffffc0202ce6:	0805                	addi	a6,a6,1
ffffffffc0202ce8:	00d788b3          	add	a7,a5,a3
ffffffffc0202cec:	fd186ee3          	bltu	a6,a7,ffffffffc0202cc8 <pmm_init+0xdc>
    uintptr_t freemem = ROUNDUP(descriptor_end, PGSIZE);
ffffffffc0202cf0:	6405                	lui	s0,0x1
ffffffffc0202cf2:	147d                	addi	s0,s0,-1
ffffffffc0202cf4:	95a2                	add	a1,a1,s0
ffffffffc0202cf6:	747d                	lui	s0,0xfffff
ffffffffc0202cf8:	8c6d                	and	s0,s0,a1
    uintptr_t managed_end = (uintptr_t)npage * PGSIZE;
ffffffffc0202cfa:	00c79713          	slli	a4,a5,0xc
    if (freemem < managed_end) {
ffffffffc0202cfe:	4ee46663          	bltu	s0,a4,ffffffffc02031ea <pmm_init+0x5fe>
    cprintf("physical memory: base=0x%lx size=0x%lx end=0x%lx\n",
ffffffffc0202d02:	4585                	li	a1,1
ffffffffc0202d04:	86ca                	mv	a3,s2
ffffffffc0202d06:	8652                	mv	a2,s4
ffffffffc0202d08:	05fe                	slli	a1,a1,0x1f
ffffffffc0202d0a:	00004517          	auipc	a0,0x4
ffffffffc0202d0e:	39e50513          	addi	a0,a0,926 # ffffffffc02070a8 <default_pmm_manager+0x2f0>
ffffffffc0202d12:	c82fd0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("page_init: npage=0x%lx pages=0x%016lx freemem=0x%lx\n",
ffffffffc0202d16:	000b3603          	ld	a2,0(s6)
ffffffffc0202d1a:	608c                	ld	a1,0(s1)
ffffffffc0202d1c:	86a2                	mv	a3,s0
ffffffffc0202d1e:	00004517          	auipc	a0,0x4
ffffffffc0202d22:	3c250513          	addi	a0,a0,962 # ffffffffc02070e0 <default_pmm_manager+0x328>
ffffffffc0202d26:	c6efd0ef          	jal	ra,ffffffffc0200194 <cprintf>
    pmm_manager->check();
ffffffffc0202d2a:	000bb783          	ld	a5,0(s7)
    boot_pgdir_va = (pte_t *)boot_page_table_sv39;
ffffffffc0202d2e:	000b0917          	auipc	s2,0xb0
ffffffffc0202d32:	94290913          	addi	s2,s2,-1726 # ffffffffc02b2670 <boot_pgdir_va>
    pmm_manager->check();
ffffffffc0202d36:	7b9c                	ld	a5,48(a5)
ffffffffc0202d38:	9782                	jalr	a5
    cprintf("check_alloc_page() succeeded!\n");
ffffffffc0202d3a:	00004517          	auipc	a0,0x4
ffffffffc0202d3e:	3de50513          	addi	a0,a0,990 # ffffffffc0207118 <default_pmm_manager+0x360>
ffffffffc0202d42:	c52fd0ef          	jal	ra,ffffffffc0200194 <cprintf>
    boot_pgdir_va = (pte_t *)boot_page_table_sv39;
ffffffffc0202d46:	00008697          	auipc	a3,0x8
ffffffffc0202d4a:	2ba68693          	addi	a3,a3,698 # ffffffffc020b000 <boot_page_table_sv39>
ffffffffc0202d4e:	00d93023          	sd	a3,0(s2)
    boot_pgdir_pa = PADDR(boot_pgdir_va);
ffffffffc0202d52:	c02007b7          	lui	a5,0xc0200
ffffffffc0202d56:	0af6ede3          	bltu	a3,a5,ffffffffc0203610 <pmm_init+0xa24>
ffffffffc0202d5a:	0009b783          	ld	a5,0(s3)
ffffffffc0202d5e:	8e9d                	sub	a3,a3,a5
ffffffffc0202d60:	000b0797          	auipc	a5,0xb0
ffffffffc0202d64:	90d7b423          	sd	a3,-1784(a5) # ffffffffc02b2668 <boot_pgdir_pa>
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0202d68:	100027f3          	csrr	a5,sstatus
ffffffffc0202d6c:	8b89                	andi	a5,a5,2
ffffffffc0202d6e:	4e079363          	bnez	a5,ffffffffc0203254 <pmm_init+0x668>
        ret = pmm_manager->nr_free_pages();
ffffffffc0202d72:	000bb783          	ld	a5,0(s7)
ffffffffc0202d76:	779c                	ld	a5,40(a5)
ffffffffc0202d78:	9782                	jalr	a5
ffffffffc0202d7a:	842a                	mv	s0,a0
    assert(npage <= KERNTOP / PGSIZE);
ffffffffc0202d7c:	6098                	ld	a4,0(s1)
ffffffffc0202d7e:	c80007b7          	lui	a5,0xc8000
ffffffffc0202d82:	83b1                	srli	a5,a5,0xc
ffffffffc0202d84:	0ce7e2e3          	bltu	a5,a4,ffffffffc0203648 <pmm_init+0xa5c>
    assert(boot_pgdir_va != NULL && (uint32_t)PGOFF(boot_pgdir_va) == 0);
ffffffffc0202d88:	00093503          	ld	a0,0(s2)
ffffffffc0202d8c:	08050ee3          	beqz	a0,ffffffffc0203628 <pmm_init+0xa3c>
ffffffffc0202d90:	03451793          	slli	a5,a0,0x34
ffffffffc0202d94:	08079ae3          	bnez	a5,ffffffffc0203628 <pmm_init+0xa3c>
    assert(get_page(boot_pgdir_va, 0x0, NULL) == NULL);
ffffffffc0202d98:	4601                	li	a2,0
ffffffffc0202d9a:	4581                	li	a1,0
ffffffffc0202d9c:	f5aff0ef          	jal	ra,ffffffffc02024f6 <get_page>
ffffffffc0202da0:	040518e3          	bnez	a0,ffffffffc02035f0 <pmm_init+0xa04>
ffffffffc0202da4:	100027f3          	csrr	a5,sstatus
ffffffffc0202da8:	8b89                	andi	a5,a5,2
ffffffffc0202daa:	48079a63          	bnez	a5,ffffffffc020323e <pmm_init+0x652>
        page = pmm_manager->alloc_pages(n);
ffffffffc0202dae:	000bb783          	ld	a5,0(s7)
ffffffffc0202db2:	4505                	li	a0,1
ffffffffc0202db4:	6f9c                	ld	a5,24(a5)
ffffffffc0202db6:	9782                	jalr	a5
ffffffffc0202db8:	8a2a                	mv	s4,a0
    assert(page_insert(boot_pgdir_va, p1, 0x0, 0) == 0);
ffffffffc0202dba:	00093503          	ld	a0,0(s2)
ffffffffc0202dbe:	4681                	li	a3,0
ffffffffc0202dc0:	4601                	li	a2,0
ffffffffc0202dc2:	85d2                	mv	a1,s4
ffffffffc0202dc4:	b5fff0ef          	jal	ra,ffffffffc0202922 <page_insert>
ffffffffc0202dc8:	6a051563          	bnez	a0,ffffffffc0203472 <pmm_init+0x886>
    assert((ptep = get_pte(boot_pgdir_va, 0x0, 0)) != NULL);
ffffffffc0202dcc:	00093503          	ld	a0,0(s2)
ffffffffc0202dd0:	4601                	li	a2,0
ffffffffc0202dd2:	4581                	li	a1,0
ffffffffc0202dd4:	cfaff0ef          	jal	ra,ffffffffc02022ce <get_pte>
ffffffffc0202dd8:	66050d63          	beqz	a0,ffffffffc0203452 <pmm_init+0x866>
    assert(pte2page(*ptep) == p1);
ffffffffc0202ddc:	611c                	ld	a5,0(a0)
    if (!(pte & PTE_V))
ffffffffc0202dde:	0017f713          	andi	a4,a5,1
ffffffffc0202de2:	5a070663          	beqz	a4,ffffffffc020338e <pmm_init+0x7a2>
    if (PPN(pa) >= npage)
ffffffffc0202de6:	6098                	ld	a4,0(s1)
    return pa2page(PTE_ADDR(pte));
ffffffffc0202de8:	078a                	slli	a5,a5,0x2
ffffffffc0202dea:	83b1                	srli	a5,a5,0xc
    if (PPN(pa) >= npage)
ffffffffc0202dec:	58e7ff63          	bgeu	a5,a4,ffffffffc020338a <pmm_init+0x79e>
    return &pages[PPN(pa) - nbase];
ffffffffc0202df0:	000b3683          	ld	a3,0(s6)
ffffffffc0202df4:	fff80637          	lui	a2,0xfff80
ffffffffc0202df8:	97b2                	add	a5,a5,a2
ffffffffc0202dfa:	079a                	slli	a5,a5,0x6
ffffffffc0202dfc:	97b6                	add	a5,a5,a3
ffffffffc0202dfe:	76fa1463          	bne	s4,a5,ffffffffc0203566 <pmm_init+0x97a>
    assert(page_ref(p1) == 1);
ffffffffc0202e02:	000a2683          	lw	a3,0(s4) # 1000 <_binary_obj___user_faultread_out_size-0x9308>
ffffffffc0202e06:	4785                	li	a5,1
ffffffffc0202e08:	72f69f63          	bne	a3,a5,ffffffffc0203546 <pmm_init+0x95a>
    ptep = (pte_t *)KADDR(PDE_ADDR(boot_pgdir_va[0]));
ffffffffc0202e0c:	00093503          	ld	a0,0(s2)
ffffffffc0202e10:	77fd                	lui	a5,0xfffff
ffffffffc0202e12:	6114                	ld	a3,0(a0)
ffffffffc0202e14:	068a                	slli	a3,a3,0x2
ffffffffc0202e16:	8efd                	and	a3,a3,a5
ffffffffc0202e18:	00c6d613          	srli	a2,a3,0xc
ffffffffc0202e1c:	7ae67e63          	bgeu	a2,a4,ffffffffc02035d8 <pmm_init+0x9ec>
ffffffffc0202e20:	0009bc03          	ld	s8,0(s3)
    ptep = (pte_t *)KADDR(PDE_ADDR(ptep[0])) + 1;
ffffffffc0202e24:	96e2                	add	a3,a3,s8
ffffffffc0202e26:	0006ba83          	ld	s5,0(a3)
ffffffffc0202e2a:	0a8a                	slli	s5,s5,0x2
ffffffffc0202e2c:	00fafab3          	and	s5,s5,a5
ffffffffc0202e30:	00cad793          	srli	a5,s5,0xc
ffffffffc0202e34:	78e7f563          	bgeu	a5,a4,ffffffffc02035be <pmm_init+0x9d2>
    assert(get_pte(boot_pgdir_va, PGSIZE, 0) == ptep);
ffffffffc0202e38:	4601                	li	a2,0
ffffffffc0202e3a:	6585                	lui	a1,0x1
    ptep = (pte_t *)KADDR(PDE_ADDR(ptep[0])) + 1;
ffffffffc0202e3c:	9ae2                	add	s5,s5,s8
    assert(get_pte(boot_pgdir_va, PGSIZE, 0) == ptep);
ffffffffc0202e3e:	c90ff0ef          	jal	ra,ffffffffc02022ce <get_pte>
    ptep = (pte_t *)KADDR(PDE_ADDR(ptep[0])) + 1;
ffffffffc0202e42:	0aa1                	addi	s5,s5,8
    assert(get_pte(boot_pgdir_va, PGSIZE, 0) == ptep);
ffffffffc0202e44:	75551d63          	bne	a0,s5,ffffffffc020359e <pmm_init+0x9b2>
ffffffffc0202e48:	100027f3          	csrr	a5,sstatus
ffffffffc0202e4c:	8b89                	andi	a5,a5,2
ffffffffc0202e4e:	3c079d63          	bnez	a5,ffffffffc0203228 <pmm_init+0x63c>
        page = pmm_manager->alloc_pages(n);
ffffffffc0202e52:	000bb783          	ld	a5,0(s7)
ffffffffc0202e56:	4505                	li	a0,1
ffffffffc0202e58:	6f9c                	ld	a5,24(a5)
ffffffffc0202e5a:	9782                	jalr	a5
ffffffffc0202e5c:	8c2a                	mv	s8,a0
    assert(page_insert(boot_pgdir_va, p2, PGSIZE, PTE_U | PTE_W) == 0);
ffffffffc0202e5e:	00093503          	ld	a0,0(s2)
ffffffffc0202e62:	46d1                	li	a3,20
ffffffffc0202e64:	6605                	lui	a2,0x1
ffffffffc0202e66:	85e2                	mv	a1,s8
ffffffffc0202e68:	abbff0ef          	jal	ra,ffffffffc0202922 <page_insert>
ffffffffc0202e6c:	240510e3          	bnez	a0,ffffffffc02038ac <pmm_init+0xcc0>
    assert((ptep = get_pte(boot_pgdir_va, PGSIZE, 0)) != NULL);
ffffffffc0202e70:	00093503          	ld	a0,0(s2)
ffffffffc0202e74:	4601                	li	a2,0
ffffffffc0202e76:	6585                	lui	a1,0x1
ffffffffc0202e78:	c56ff0ef          	jal	ra,ffffffffc02022ce <get_pte>
ffffffffc0202e7c:	200508e3          	beqz	a0,ffffffffc020388c <pmm_init+0xca0>
    assert(*ptep & PTE_U);
ffffffffc0202e80:	611c                	ld	a5,0(a0)
ffffffffc0202e82:	0107f713          	andi	a4,a5,16
ffffffffc0202e86:	1e0703e3          	beqz	a4,ffffffffc020386c <pmm_init+0xc80>
    assert(*ptep & PTE_W);
ffffffffc0202e8a:	8b91                	andi	a5,a5,4
ffffffffc0202e8c:	1c0780e3          	beqz	a5,ffffffffc020384c <pmm_init+0xc60>
    assert(boot_pgdir_va[0] & PTE_U);
ffffffffc0202e90:	00093503          	ld	a0,0(s2)
ffffffffc0202e94:	611c                	ld	a5,0(a0)
ffffffffc0202e96:	8bc1                	andi	a5,a5,16
ffffffffc0202e98:	18078ae3          	beqz	a5,ffffffffc020382c <pmm_init+0xc40>
    assert(page_ref(p2) == 1);
ffffffffc0202e9c:	000c2703          	lw	a4,0(s8)
ffffffffc0202ea0:	4785                	li	a5,1
ffffffffc0202ea2:	16f715e3          	bne	a4,a5,ffffffffc020380c <pmm_init+0xc20>
    assert(page_insert(boot_pgdir_va, p1, PGSIZE, 0) == 0);
ffffffffc0202ea6:	4681                	li	a3,0
ffffffffc0202ea8:	6605                	lui	a2,0x1
ffffffffc0202eaa:	85d2                	mv	a1,s4
ffffffffc0202eac:	a77ff0ef          	jal	ra,ffffffffc0202922 <page_insert>
ffffffffc0202eb0:	12051ee3          	bnez	a0,ffffffffc02037ec <pmm_init+0xc00>
    assert(page_ref(p1) == 2);
ffffffffc0202eb4:	000a2703          	lw	a4,0(s4)
ffffffffc0202eb8:	4789                	li	a5,2
ffffffffc0202eba:	10f719e3          	bne	a4,a5,ffffffffc02037cc <pmm_init+0xbe0>
    assert(page_ref(p2) == 0);
ffffffffc0202ebe:	000c2783          	lw	a5,0(s8)
ffffffffc0202ec2:	0e0795e3          	bnez	a5,ffffffffc02037ac <pmm_init+0xbc0>
    assert((ptep = get_pte(boot_pgdir_va, PGSIZE, 0)) != NULL);
ffffffffc0202ec6:	00093503          	ld	a0,0(s2)
ffffffffc0202eca:	4601                	li	a2,0
ffffffffc0202ecc:	6585                	lui	a1,0x1
ffffffffc0202ece:	c00ff0ef          	jal	ra,ffffffffc02022ce <get_pte>
ffffffffc0202ed2:	0a050de3          	beqz	a0,ffffffffc020378c <pmm_init+0xba0>
    assert(pte2page(*ptep) == p1);
ffffffffc0202ed6:	6118                	ld	a4,0(a0)
    if (!(pte & PTE_V))
ffffffffc0202ed8:	00177793          	andi	a5,a4,1
ffffffffc0202edc:	4a078963          	beqz	a5,ffffffffc020338e <pmm_init+0x7a2>
    if (PPN(pa) >= npage)
ffffffffc0202ee0:	6094                	ld	a3,0(s1)
    return pa2page(PTE_ADDR(pte));
ffffffffc0202ee2:	00271793          	slli	a5,a4,0x2
ffffffffc0202ee6:	83b1                	srli	a5,a5,0xc
    if (PPN(pa) >= npage)
ffffffffc0202ee8:	4ad7f163          	bgeu	a5,a3,ffffffffc020338a <pmm_init+0x79e>
    return &pages[PPN(pa) - nbase];
ffffffffc0202eec:	000b3683          	ld	a3,0(s6)
ffffffffc0202ef0:	fff80ab7          	lui	s5,0xfff80
ffffffffc0202ef4:	97d6                	add	a5,a5,s5
ffffffffc0202ef6:	079a                	slli	a5,a5,0x6
ffffffffc0202ef8:	97b6                	add	a5,a5,a3
ffffffffc0202efa:	06fa19e3          	bne	s4,a5,ffffffffc020376c <pmm_init+0xb80>
    assert((*ptep & PTE_U) == 0);
ffffffffc0202efe:	8b41                	andi	a4,a4,16
ffffffffc0202f00:	040716e3          	bnez	a4,ffffffffc020374c <pmm_init+0xb60>
    page_remove(boot_pgdir_va, 0x0);
ffffffffc0202f04:	00093503          	ld	a0,0(s2)
ffffffffc0202f08:	4581                	li	a1,0
ffffffffc0202f0a:	c47ff0ef          	jal	ra,ffffffffc0202b50 <page_remove>
    assert(page_ref(p1) == 1);
ffffffffc0202f0e:	000a2c83          	lw	s9,0(s4)
ffffffffc0202f12:	4785                	li	a5,1
ffffffffc0202f14:	00fc9ce3          	bne	s9,a5,ffffffffc020372c <pmm_init+0xb40>
    assert(page_ref(p2) == 0);
ffffffffc0202f18:	000c2783          	lw	a5,0(s8)
ffffffffc0202f1c:	7e079863          	bnez	a5,ffffffffc020370c <pmm_init+0xb20>
    page_remove(boot_pgdir_va, PGSIZE);
ffffffffc0202f20:	00093503          	ld	a0,0(s2)
ffffffffc0202f24:	6585                	lui	a1,0x1
ffffffffc0202f26:	c2bff0ef          	jal	ra,ffffffffc0202b50 <page_remove>
    assert(page_ref(p1) == 0);
ffffffffc0202f2a:	000a2783          	lw	a5,0(s4)
ffffffffc0202f2e:	7a079f63          	bnez	a5,ffffffffc02036ec <pmm_init+0xb00>
    assert(page_ref(p2) == 0);
ffffffffc0202f32:	000c2783          	lw	a5,0(s8)
ffffffffc0202f36:	78079b63          	bnez	a5,ffffffffc02036cc <pmm_init+0xae0>
    assert(page_ref(pde2page(boot_pgdir_va[0])) == 1);
ffffffffc0202f3a:	00093a03          	ld	s4,0(s2)
    if (PPN(pa) >= npage)
ffffffffc0202f3e:	6098                	ld	a4,0(s1)
    return pa2page(PDE_ADDR(pde));
ffffffffc0202f40:	000a3683          	ld	a3,0(s4)
ffffffffc0202f44:	068a                	slli	a3,a3,0x2
ffffffffc0202f46:	82b1                	srli	a3,a3,0xc
    if (PPN(pa) >= npage)
ffffffffc0202f48:	44e6f163          	bgeu	a3,a4,ffffffffc020338a <pmm_init+0x79e>
    return &pages[PPN(pa) - nbase];
ffffffffc0202f4c:	000b3503          	ld	a0,0(s6)
ffffffffc0202f50:	96d6                	add	a3,a3,s5
ffffffffc0202f52:	069a                	slli	a3,a3,0x6
    return page->ref;
ffffffffc0202f54:	00d507b3          	add	a5,a0,a3
ffffffffc0202f58:	439c                	lw	a5,0(a5)
ffffffffc0202f5a:	5d979663          	bne	a5,s9,ffffffffc0203526 <pmm_init+0x93a>
    return page - pages + nbase;
ffffffffc0202f5e:	8699                	srai	a3,a3,0x6
ffffffffc0202f60:	000805b7          	lui	a1,0x80
ffffffffc0202f64:	96ae                	add	a3,a3,a1
    return KADDR(page2pa(page));
ffffffffc0202f66:	00c69613          	slli	a2,a3,0xc
ffffffffc0202f6a:	8231                	srli	a2,a2,0xc
    return page2ppn(page) << PGSHIFT;
ffffffffc0202f6c:	06b2                	slli	a3,a3,0xc
    return KADDR(page2pa(page));
ffffffffc0202f6e:	5ae67063          	bgeu	a2,a4,ffffffffc020350e <pmm_init+0x922>
    free_page(pde2page(pd0[0]));
ffffffffc0202f72:	0009b603          	ld	a2,0(s3)
ffffffffc0202f76:	96b2                	add	a3,a3,a2
    return pa2page(PDE_ADDR(pde));
ffffffffc0202f78:	629c                	ld	a5,0(a3)
ffffffffc0202f7a:	078a                	slli	a5,a5,0x2
ffffffffc0202f7c:	83b1                	srli	a5,a5,0xc
    if (PPN(pa) >= npage)
ffffffffc0202f7e:	40e7f663          	bgeu	a5,a4,ffffffffc020338a <pmm_init+0x79e>
    return &pages[PPN(pa) - nbase];
ffffffffc0202f82:	8f8d                	sub	a5,a5,a1
ffffffffc0202f84:	079a                	slli	a5,a5,0x6
ffffffffc0202f86:	953e                	add	a0,a0,a5
ffffffffc0202f88:	100027f3          	csrr	a5,sstatus
ffffffffc0202f8c:	8b89                	andi	a5,a5,2
ffffffffc0202f8e:	30079d63          	bnez	a5,ffffffffc02032a8 <pmm_init+0x6bc>
        pmm_manager->free_pages(base, n);
ffffffffc0202f92:	000bb783          	ld	a5,0(s7)
ffffffffc0202f96:	4585                	li	a1,1
ffffffffc0202f98:	739c                	ld	a5,32(a5)
ffffffffc0202f9a:	9782                	jalr	a5
    return pa2page(PDE_ADDR(pde));
ffffffffc0202f9c:	000a3783          	ld	a5,0(s4)
    if (PPN(pa) >= npage)
ffffffffc0202fa0:	6098                	ld	a4,0(s1)
    return pa2page(PDE_ADDR(pde));
ffffffffc0202fa2:	078a                	slli	a5,a5,0x2
ffffffffc0202fa4:	83b1                	srli	a5,a5,0xc
    if (PPN(pa) >= npage)
ffffffffc0202fa6:	3ee7f263          	bgeu	a5,a4,ffffffffc020338a <pmm_init+0x79e>
    return &pages[PPN(pa) - nbase];
ffffffffc0202faa:	000b3503          	ld	a0,0(s6)
ffffffffc0202fae:	fff80737          	lui	a4,0xfff80
ffffffffc0202fb2:	97ba                	add	a5,a5,a4
ffffffffc0202fb4:	079a                	slli	a5,a5,0x6
ffffffffc0202fb6:	953e                	add	a0,a0,a5
ffffffffc0202fb8:	100027f3          	csrr	a5,sstatus
ffffffffc0202fbc:	8b89                	andi	a5,a5,2
ffffffffc0202fbe:	2c079963          	bnez	a5,ffffffffc0203290 <pmm_init+0x6a4>
ffffffffc0202fc2:	000bb783          	ld	a5,0(s7)
ffffffffc0202fc6:	4585                	li	a1,1
ffffffffc0202fc8:	739c                	ld	a5,32(a5)
ffffffffc0202fca:	9782                	jalr	a5
    boot_pgdir_va[0] = 0;
ffffffffc0202fcc:	00093783          	ld	a5,0(s2)
ffffffffc0202fd0:	0007b023          	sd	zero,0(a5) # fffffffffffff000 <end+0x3fd4c94c>
    asm volatile("sfence.vma");
ffffffffc0202fd4:	12000073          	sfence.vma
ffffffffc0202fd8:	100027f3          	csrr	a5,sstatus
ffffffffc0202fdc:	8b89                	andi	a5,a5,2
ffffffffc0202fde:	28079f63          	bnez	a5,ffffffffc020327c <pmm_init+0x690>
        ret = pmm_manager->nr_free_pages();
ffffffffc0202fe2:	000bb783          	ld	a5,0(s7)
ffffffffc0202fe6:	779c                	ld	a5,40(a5)
ffffffffc0202fe8:	9782                	jalr	a5
ffffffffc0202fea:	8a2a                	mv	s4,a0
    assert(nr_free_store == nr_free_pages());
ffffffffc0202fec:	45441363          	bne	s0,s4,ffffffffc0203432 <pmm_init+0x846>
    cprintf("check_pgdir() succeeded!\n");
ffffffffc0202ff0:	00004517          	auipc	a0,0x4
ffffffffc0202ff4:	45050513          	addi	a0,a0,1104 # ffffffffc0207440 <default_pmm_manager+0x688>
ffffffffc0202ff8:	99cfd0ef          	jal	ra,ffffffffc0200194 <cprintf>
ffffffffc0202ffc:	100027f3          	csrr	a5,sstatus
ffffffffc0203000:	8b89                	andi	a5,a5,2
ffffffffc0203002:	26079363          	bnez	a5,ffffffffc0203268 <pmm_init+0x67c>
        ret = pmm_manager->nr_free_pages();
ffffffffc0203006:	000bb783          	ld	a5,0(s7)
ffffffffc020300a:	779c                	ld	a5,40(a5)
ffffffffc020300c:	9782                	jalr	a5
ffffffffc020300e:	8c2a                	mv	s8,a0
    for (i = ROUNDDOWN(KERNBASE, PGSIZE); i < npage * PGSIZE; i += PGSIZE)
ffffffffc0203010:	6098                	ld	a4,0(s1)
ffffffffc0203012:	c0200437          	lui	s0,0xc0200
        assert(PTE_ADDR(*ptep) == i);
ffffffffc0203016:	7afd                	lui	s5,0xfffff
    for (i = ROUNDDOWN(KERNBASE, PGSIZE); i < npage * PGSIZE; i += PGSIZE)
ffffffffc0203018:	00c71793          	slli	a5,a4,0xc
ffffffffc020301c:	6a05                	lui	s4,0x1
ffffffffc020301e:	02f47c63          	bgeu	s0,a5,ffffffffc0203056 <pmm_init+0x46a>
        assert((ptep = get_pte(boot_pgdir_va, (uintptr_t)KADDR(i), 0)) != NULL);
ffffffffc0203022:	00c45793          	srli	a5,s0,0xc
ffffffffc0203026:	00093503          	ld	a0,0(s2)
ffffffffc020302a:	30e7f363          	bgeu	a5,a4,ffffffffc0203330 <pmm_init+0x744>
ffffffffc020302e:	0009b583          	ld	a1,0(s3)
ffffffffc0203032:	4601                	li	a2,0
ffffffffc0203034:	95a2                	add	a1,a1,s0
ffffffffc0203036:	a98ff0ef          	jal	ra,ffffffffc02022ce <get_pte>
ffffffffc020303a:	32050863          	beqz	a0,ffffffffc020336a <pmm_init+0x77e>
        assert(PTE_ADDR(*ptep) == i);
ffffffffc020303e:	611c                	ld	a5,0(a0)
ffffffffc0203040:	078a                	slli	a5,a5,0x2
ffffffffc0203042:	0157f7b3          	and	a5,a5,s5
ffffffffc0203046:	30879263          	bne	a5,s0,ffffffffc020334a <pmm_init+0x75e>
    for (i = ROUNDDOWN(KERNBASE, PGSIZE); i < npage * PGSIZE; i += PGSIZE)
ffffffffc020304a:	6098                	ld	a4,0(s1)
ffffffffc020304c:	9452                	add	s0,s0,s4
ffffffffc020304e:	00c71793          	slli	a5,a4,0xc
ffffffffc0203052:	fcf468e3          	bltu	s0,a5,ffffffffc0203022 <pmm_init+0x436>
    assert(boot_pgdir_va[0] == 0);
ffffffffc0203056:	00093783          	ld	a5,0(s2)
ffffffffc020305a:	639c                	ld	a5,0(a5)
ffffffffc020305c:	3a079b63          	bnez	a5,ffffffffc0203412 <pmm_init+0x826>
ffffffffc0203060:	100027f3          	csrr	a5,sstatus
ffffffffc0203064:	8b89                	andi	a5,a5,2
ffffffffc0203066:	24079d63          	bnez	a5,ffffffffc02032c0 <pmm_init+0x6d4>
        page = pmm_manager->alloc_pages(n);
ffffffffc020306a:	000bb783          	ld	a5,0(s7)
ffffffffc020306e:	4505                	li	a0,1
ffffffffc0203070:	6f9c                	ld	a5,24(a5)
ffffffffc0203072:	9782                	jalr	a5
ffffffffc0203074:	8a2a                	mv	s4,a0
    assert(page_insert(boot_pgdir_va, p, 0x100, PTE_W | PTE_R) == 0);
ffffffffc0203076:	00093503          	ld	a0,0(s2)
ffffffffc020307a:	4699                	li	a3,6
ffffffffc020307c:	10000613          	li	a2,256
ffffffffc0203080:	85d2                	mv	a1,s4
ffffffffc0203082:	8a1ff0ef          	jal	ra,ffffffffc0202922 <page_insert>
ffffffffc0203086:	36051663          	bnez	a0,ffffffffc02033f2 <pmm_init+0x806>
    assert(page_ref(p) == 1);
ffffffffc020308a:	000a2703          	lw	a4,0(s4) # 1000 <_binary_obj___user_faultread_out_size-0x9308>
ffffffffc020308e:	4785                	li	a5,1
ffffffffc0203090:	34f71163          	bne	a4,a5,ffffffffc02033d2 <pmm_init+0x7e6>
    assert(page_insert(boot_pgdir_va, p, 0x100 + PGSIZE, PTE_W | PTE_R) == 0);
ffffffffc0203094:	00093503          	ld	a0,0(s2)
ffffffffc0203098:	6405                	lui	s0,0x1
ffffffffc020309a:	4699                	li	a3,6
ffffffffc020309c:	10040613          	addi	a2,s0,256 # 1100 <_binary_obj___user_faultread_out_size-0x9208>
ffffffffc02030a0:	85d2                	mv	a1,s4
ffffffffc02030a2:	881ff0ef          	jal	ra,ffffffffc0202922 <page_insert>
ffffffffc02030a6:	30051663          	bnez	a0,ffffffffc02033b2 <pmm_init+0x7c6>
    assert(page_ref(p) == 2);
ffffffffc02030aa:	000a2703          	lw	a4,0(s4)
ffffffffc02030ae:	4789                	li	a5,2
ffffffffc02030b0:	2ef71163          	bne	a4,a5,ffffffffc0203392 <pmm_init+0x7a6>
    strcpy((void *)0x100, str);
ffffffffc02030b4:	00004597          	auipc	a1,0x4
ffffffffc02030b8:	4d458593          	addi	a1,a1,1236 # ffffffffc0207588 <default_pmm_manager+0x7d0>
ffffffffc02030bc:	10000513          	li	a0,256
ffffffffc02030c0:	797020ef          	jal	ra,ffffffffc0206056 <strcpy>
    assert(strcmp((void *)0x100, (void *)(0x100 + PGSIZE)) == 0);
ffffffffc02030c4:	10040593          	addi	a1,s0,256
ffffffffc02030c8:	10000513          	li	a0,256
ffffffffc02030cc:	79d020ef          	jal	ra,ffffffffc0206068 <strcmp>
ffffffffc02030d0:	40051f63          	bnez	a0,ffffffffc02034ee <pmm_init+0x902>
    return page - pages + nbase;
ffffffffc02030d4:	000b3683          	ld	a3,0(s6)
ffffffffc02030d8:	00080737          	lui	a4,0x80
    return KADDR(page2pa(page));
ffffffffc02030dc:	547d                	li	s0,-1
    return page - pages + nbase;
ffffffffc02030de:	40da06b3          	sub	a3,s4,a3
ffffffffc02030e2:	8699                	srai	a3,a3,0x6
    return KADDR(page2pa(page));
ffffffffc02030e4:	609c                	ld	a5,0(s1)
    return page - pages + nbase;
ffffffffc02030e6:	96ba                	add	a3,a3,a4
    return KADDR(page2pa(page));
ffffffffc02030e8:	8031                	srli	s0,s0,0xc
ffffffffc02030ea:	0086f733          	and	a4,a3,s0
    return page2ppn(page) << PGSHIFT;
ffffffffc02030ee:	06b2                	slli	a3,a3,0xc
    return KADDR(page2pa(page));
ffffffffc02030f0:	40f77f63          	bgeu	a4,a5,ffffffffc020350e <pmm_init+0x922>
    *(char *)(page2kva(p) + 0x100) = '\0';
ffffffffc02030f4:	0009b783          	ld	a5,0(s3)
    assert(strlen((const char *)0x100) == 0);
ffffffffc02030f8:	10000513          	li	a0,256
    *(char *)(page2kva(p) + 0x100) = '\0';
ffffffffc02030fc:	96be                	add	a3,a3,a5
ffffffffc02030fe:	10068023          	sb	zero,256(a3)
    assert(strlen((const char *)0x100) == 0);
ffffffffc0203102:	71f020ef          	jal	ra,ffffffffc0206020 <strlen>
ffffffffc0203106:	3c051463          	bnez	a0,ffffffffc02034ce <pmm_init+0x8e2>
    pde_t *pd1 = boot_pgdir_va, *pd0 = page2kva(pde2page(boot_pgdir_va[0]));
ffffffffc020310a:	00093a83          	ld	s5,0(s2)
    if (PPN(pa) >= npage)
ffffffffc020310e:	609c                	ld	a5,0(s1)
    return pa2page(PDE_ADDR(pde));
ffffffffc0203110:	000ab683          	ld	a3,0(s5) # fffffffffffff000 <end+0x3fd4c94c>
ffffffffc0203114:	068a                	slli	a3,a3,0x2
ffffffffc0203116:	82b1                	srli	a3,a3,0xc
    if (PPN(pa) >= npage)
ffffffffc0203118:	26f6f963          	bgeu	a3,a5,ffffffffc020338a <pmm_init+0x79e>
    return KADDR(page2pa(page));
ffffffffc020311c:	8c75                	and	s0,s0,a3
    return page2ppn(page) << PGSHIFT;
ffffffffc020311e:	06b2                	slli	a3,a3,0xc
    return KADDR(page2pa(page));
ffffffffc0203120:	3ef47763          	bgeu	s0,a5,ffffffffc020350e <pmm_init+0x922>
ffffffffc0203124:	0009b403          	ld	s0,0(s3)
ffffffffc0203128:	9436                	add	s0,s0,a3
ffffffffc020312a:	100027f3          	csrr	a5,sstatus
ffffffffc020312e:	8b89                	andi	a5,a5,2
ffffffffc0203130:	1e079563          	bnez	a5,ffffffffc020331a <pmm_init+0x72e>
        pmm_manager->free_pages(base, n);
ffffffffc0203134:	000bb783          	ld	a5,0(s7)
ffffffffc0203138:	4585                	li	a1,1
ffffffffc020313a:	8552                	mv	a0,s4
ffffffffc020313c:	739c                	ld	a5,32(a5)
ffffffffc020313e:	9782                	jalr	a5
    return pa2page(PDE_ADDR(pde));
ffffffffc0203140:	601c                	ld	a5,0(s0)
    if (PPN(pa) >= npage)
ffffffffc0203142:	6098                	ld	a4,0(s1)
    return pa2page(PDE_ADDR(pde));
ffffffffc0203144:	078a                	slli	a5,a5,0x2
ffffffffc0203146:	83b1                	srli	a5,a5,0xc
    if (PPN(pa) >= npage)
ffffffffc0203148:	24e7f163          	bgeu	a5,a4,ffffffffc020338a <pmm_init+0x79e>
    return &pages[PPN(pa) - nbase];
ffffffffc020314c:	000b3503          	ld	a0,0(s6)
ffffffffc0203150:	fff80737          	lui	a4,0xfff80
ffffffffc0203154:	97ba                	add	a5,a5,a4
ffffffffc0203156:	079a                	slli	a5,a5,0x6
ffffffffc0203158:	953e                	add	a0,a0,a5
ffffffffc020315a:	100027f3          	csrr	a5,sstatus
ffffffffc020315e:	8b89                	andi	a5,a5,2
ffffffffc0203160:	1a079163          	bnez	a5,ffffffffc0203302 <pmm_init+0x716>
ffffffffc0203164:	000bb783          	ld	a5,0(s7)
ffffffffc0203168:	4585                	li	a1,1
ffffffffc020316a:	739c                	ld	a5,32(a5)
ffffffffc020316c:	9782                	jalr	a5
    return pa2page(PDE_ADDR(pde));
ffffffffc020316e:	000ab783          	ld	a5,0(s5)
    if (PPN(pa) >= npage)
ffffffffc0203172:	6098                	ld	a4,0(s1)
    return pa2page(PDE_ADDR(pde));
ffffffffc0203174:	078a                	slli	a5,a5,0x2
ffffffffc0203176:	83b1                	srli	a5,a5,0xc
    if (PPN(pa) >= npage)
ffffffffc0203178:	20e7f963          	bgeu	a5,a4,ffffffffc020338a <pmm_init+0x79e>
    return &pages[PPN(pa) - nbase];
ffffffffc020317c:	000b3503          	ld	a0,0(s6)
ffffffffc0203180:	fff80737          	lui	a4,0xfff80
ffffffffc0203184:	97ba                	add	a5,a5,a4
ffffffffc0203186:	079a                	slli	a5,a5,0x6
ffffffffc0203188:	953e                	add	a0,a0,a5
ffffffffc020318a:	100027f3          	csrr	a5,sstatus
ffffffffc020318e:	8b89                	andi	a5,a5,2
ffffffffc0203190:	14079d63          	bnez	a5,ffffffffc02032ea <pmm_init+0x6fe>
ffffffffc0203194:	000bb783          	ld	a5,0(s7)
ffffffffc0203198:	4585                	li	a1,1
ffffffffc020319a:	739c                	ld	a5,32(a5)
ffffffffc020319c:	9782                	jalr	a5
    boot_pgdir_va[0] = 0;
ffffffffc020319e:	00093783          	ld	a5,0(s2)
ffffffffc02031a2:	0007b023          	sd	zero,0(a5)
    asm volatile("sfence.vma");
ffffffffc02031a6:	12000073          	sfence.vma
ffffffffc02031aa:	100027f3          	csrr	a5,sstatus
ffffffffc02031ae:	8b89                	andi	a5,a5,2
ffffffffc02031b0:	12079363          	bnez	a5,ffffffffc02032d6 <pmm_init+0x6ea>
        ret = pmm_manager->nr_free_pages();
ffffffffc02031b4:	000bb783          	ld	a5,0(s7)
ffffffffc02031b8:	779c                	ld	a5,40(a5)
ffffffffc02031ba:	9782                	jalr	a5
ffffffffc02031bc:	842a                	mv	s0,a0
    assert(nr_free_store == nr_free_pages());
ffffffffc02031be:	2e8c1863          	bne	s8,s0,ffffffffc02034ae <pmm_init+0x8c2>
    cprintf("check_boot_pgdir() succeeded!\n");
ffffffffc02031c2:	00004517          	auipc	a0,0x4
ffffffffc02031c6:	43e50513          	addi	a0,a0,1086 # ffffffffc0207600 <default_pmm_manager+0x848>
ffffffffc02031ca:	fcbfc0ef          	jal	ra,ffffffffc0200194 <cprintf>
}
ffffffffc02031ce:	7406                	ld	s0,96(sp)
ffffffffc02031d0:	70a6                	ld	ra,104(sp)
ffffffffc02031d2:	64e6                	ld	s1,88(sp)
ffffffffc02031d4:	6946                	ld	s2,80(sp)
ffffffffc02031d6:	69a6                	ld	s3,72(sp)
ffffffffc02031d8:	6a06                	ld	s4,64(sp)
ffffffffc02031da:	7ae2                	ld	s5,56(sp)
ffffffffc02031dc:	7b42                	ld	s6,48(sp)
ffffffffc02031de:	7ba2                	ld	s7,40(sp)
ffffffffc02031e0:	7c02                	ld	s8,32(sp)
ffffffffc02031e2:	6ce2                	ld	s9,24(sp)
ffffffffc02031e4:	6165                	addi	sp,sp,112
    kmalloc_init();
ffffffffc02031e6:	cf3fe06f          	j	ffffffffc0201ed8 <kmalloc_init>
    pmm_manager->init_memmap(base, n);
ffffffffc02031ea:	000bb703          	ld	a4,0(s7)
        size_t free_base = PPN(freemem) - nbase;
ffffffffc02031ee:	00c45593          	srli	a1,s0,0xc
        init_memmap(pages + free_base, npage - nbase - free_base);
ffffffffc02031f2:	000b3503          	ld	a0,0(s6)
        size_t free_base = PPN(freemem) - nbase;
ffffffffc02031f6:	96ae                	add	a3,a3,a1
    pmm_manager->init_memmap(base, n);
ffffffffc02031f8:	6b18                	ld	a4,16(a4)
        init_memmap(pages + free_base, npage - nbase - free_base);
ffffffffc02031fa:	069a                	slli	a3,a3,0x6
    pmm_manager->init_memmap(base, n);
ffffffffc02031fc:	40b785b3          	sub	a1,a5,a1
ffffffffc0203200:	9536                	add	a0,a0,a3
ffffffffc0203202:	9702                	jalr	a4
}
ffffffffc0203204:	bcfd                	j	ffffffffc0202d02 <pmm_init+0x116>
        cprintf("page_init: memory end 0x%lx exceeds PHYSICAL_MEMORY_END, clamping\n",
ffffffffc0203206:	85ca                	mv	a1,s2
ffffffffc0203208:	00004517          	auipc	a0,0x4
ffffffffc020320c:	db050513          	addi	a0,a0,-592 # ffffffffc0206fb8 <default_pmm_manager+0x200>
ffffffffc0203210:	f85fc0ef          	jal	ra,ffffffffc0200194 <cprintf>
        mem_end = KERNTOP - va_pa_offset;
ffffffffc0203214:	0009b683          	ld	a3,0(s3)
ffffffffc0203218:	c8000937          	lui	s2,0xc8000
    if (mem_end <= (KERNBASE - va_pa_offset)) {
ffffffffc020321c:	c02007b7          	lui	a5,0xc0200
        mem_end = KERNTOP - va_pa_offset;
ffffffffc0203220:	40d90933          	sub	s2,s2,a3
    if (mem_end <= (KERNBASE - va_pa_offset)) {
ffffffffc0203224:	8f95                	sub	a5,a5,a3
ffffffffc0203226:	b4b9                	j	ffffffffc0202c74 <pmm_init+0x88>
        intr_disable();
ffffffffc0203228:	f66fd0ef          	jal	ra,ffffffffc020098e <intr_disable>
        page = pmm_manager->alloc_pages(n);
ffffffffc020322c:	000bb783          	ld	a5,0(s7)
ffffffffc0203230:	4505                	li	a0,1
ffffffffc0203232:	6f9c                	ld	a5,24(a5)
ffffffffc0203234:	9782                	jalr	a5
ffffffffc0203236:	8c2a                	mv	s8,a0
        intr_enable();
ffffffffc0203238:	f50fd0ef          	jal	ra,ffffffffc0200988 <intr_enable>
ffffffffc020323c:	b10d                	j	ffffffffc0202e5e <pmm_init+0x272>
        intr_disable();
ffffffffc020323e:	f50fd0ef          	jal	ra,ffffffffc020098e <intr_disable>
ffffffffc0203242:	000bb783          	ld	a5,0(s7)
ffffffffc0203246:	4505                	li	a0,1
ffffffffc0203248:	6f9c                	ld	a5,24(a5)
ffffffffc020324a:	9782                	jalr	a5
ffffffffc020324c:	8a2a                	mv	s4,a0
        intr_enable();
ffffffffc020324e:	f3afd0ef          	jal	ra,ffffffffc0200988 <intr_enable>
ffffffffc0203252:	b6a5                	j	ffffffffc0202dba <pmm_init+0x1ce>
        intr_disable();
ffffffffc0203254:	f3afd0ef          	jal	ra,ffffffffc020098e <intr_disable>
        ret = pmm_manager->nr_free_pages();
ffffffffc0203258:	000bb783          	ld	a5,0(s7)
ffffffffc020325c:	779c                	ld	a5,40(a5)
ffffffffc020325e:	9782                	jalr	a5
ffffffffc0203260:	842a                	mv	s0,a0
        intr_enable();
ffffffffc0203262:	f26fd0ef          	jal	ra,ffffffffc0200988 <intr_enable>
ffffffffc0203266:	be19                	j	ffffffffc0202d7c <pmm_init+0x190>
        intr_disable();
ffffffffc0203268:	f26fd0ef          	jal	ra,ffffffffc020098e <intr_disable>
ffffffffc020326c:	000bb783          	ld	a5,0(s7)
ffffffffc0203270:	779c                	ld	a5,40(a5)
ffffffffc0203272:	9782                	jalr	a5
ffffffffc0203274:	8c2a                	mv	s8,a0
        intr_enable();
ffffffffc0203276:	f12fd0ef          	jal	ra,ffffffffc0200988 <intr_enable>
ffffffffc020327a:	bb59                	j	ffffffffc0203010 <pmm_init+0x424>
        intr_disable();
ffffffffc020327c:	f12fd0ef          	jal	ra,ffffffffc020098e <intr_disable>
ffffffffc0203280:	000bb783          	ld	a5,0(s7)
ffffffffc0203284:	779c                	ld	a5,40(a5)
ffffffffc0203286:	9782                	jalr	a5
ffffffffc0203288:	8a2a                	mv	s4,a0
        intr_enable();
ffffffffc020328a:	efefd0ef          	jal	ra,ffffffffc0200988 <intr_enable>
ffffffffc020328e:	bbb9                	j	ffffffffc0202fec <pmm_init+0x400>
ffffffffc0203290:	e42a                	sd	a0,8(sp)
        intr_disable();
ffffffffc0203292:	efcfd0ef          	jal	ra,ffffffffc020098e <intr_disable>
        pmm_manager->free_pages(base, n);
ffffffffc0203296:	000bb783          	ld	a5,0(s7)
ffffffffc020329a:	6522                	ld	a0,8(sp)
ffffffffc020329c:	4585                	li	a1,1
ffffffffc020329e:	739c                	ld	a5,32(a5)
ffffffffc02032a0:	9782                	jalr	a5
        intr_enable();
ffffffffc02032a2:	ee6fd0ef          	jal	ra,ffffffffc0200988 <intr_enable>
ffffffffc02032a6:	b31d                	j	ffffffffc0202fcc <pmm_init+0x3e0>
ffffffffc02032a8:	e42a                	sd	a0,8(sp)
        intr_disable();
ffffffffc02032aa:	ee4fd0ef          	jal	ra,ffffffffc020098e <intr_disable>
ffffffffc02032ae:	000bb783          	ld	a5,0(s7)
ffffffffc02032b2:	6522                	ld	a0,8(sp)
ffffffffc02032b4:	4585                	li	a1,1
ffffffffc02032b6:	739c                	ld	a5,32(a5)
ffffffffc02032b8:	9782                	jalr	a5
        intr_enable();
ffffffffc02032ba:	ecefd0ef          	jal	ra,ffffffffc0200988 <intr_enable>
ffffffffc02032be:	b9f9                	j	ffffffffc0202f9c <pmm_init+0x3b0>
        intr_disable();
ffffffffc02032c0:	ecefd0ef          	jal	ra,ffffffffc020098e <intr_disable>
        page = pmm_manager->alloc_pages(n);
ffffffffc02032c4:	000bb783          	ld	a5,0(s7)
ffffffffc02032c8:	4505                	li	a0,1
ffffffffc02032ca:	6f9c                	ld	a5,24(a5)
ffffffffc02032cc:	9782                	jalr	a5
ffffffffc02032ce:	8a2a                	mv	s4,a0
        intr_enable();
ffffffffc02032d0:	eb8fd0ef          	jal	ra,ffffffffc0200988 <intr_enable>
ffffffffc02032d4:	b34d                	j	ffffffffc0203076 <pmm_init+0x48a>
        intr_disable();
ffffffffc02032d6:	eb8fd0ef          	jal	ra,ffffffffc020098e <intr_disable>
        ret = pmm_manager->nr_free_pages();
ffffffffc02032da:	000bb783          	ld	a5,0(s7)
ffffffffc02032de:	779c                	ld	a5,40(a5)
ffffffffc02032e0:	9782                	jalr	a5
ffffffffc02032e2:	842a                	mv	s0,a0
        intr_enable();
ffffffffc02032e4:	ea4fd0ef          	jal	ra,ffffffffc0200988 <intr_enable>
ffffffffc02032e8:	bdd9                	j	ffffffffc02031be <pmm_init+0x5d2>
ffffffffc02032ea:	e42a                	sd	a0,8(sp)
        intr_disable();
ffffffffc02032ec:	ea2fd0ef          	jal	ra,ffffffffc020098e <intr_disable>
        pmm_manager->free_pages(base, n);
ffffffffc02032f0:	000bb783          	ld	a5,0(s7)
ffffffffc02032f4:	6522                	ld	a0,8(sp)
ffffffffc02032f6:	4585                	li	a1,1
ffffffffc02032f8:	739c                	ld	a5,32(a5)
ffffffffc02032fa:	9782                	jalr	a5
        intr_enable();
ffffffffc02032fc:	e8cfd0ef          	jal	ra,ffffffffc0200988 <intr_enable>
ffffffffc0203300:	bd79                	j	ffffffffc020319e <pmm_init+0x5b2>
ffffffffc0203302:	e42a                	sd	a0,8(sp)
        intr_disable();
ffffffffc0203304:	e8afd0ef          	jal	ra,ffffffffc020098e <intr_disable>
ffffffffc0203308:	000bb783          	ld	a5,0(s7)
ffffffffc020330c:	6522                	ld	a0,8(sp)
ffffffffc020330e:	4585                	li	a1,1
ffffffffc0203310:	739c                	ld	a5,32(a5)
ffffffffc0203312:	9782                	jalr	a5
        intr_enable();
ffffffffc0203314:	e74fd0ef          	jal	ra,ffffffffc0200988 <intr_enable>
ffffffffc0203318:	bd99                	j	ffffffffc020316e <pmm_init+0x582>
        intr_disable();
ffffffffc020331a:	e74fd0ef          	jal	ra,ffffffffc020098e <intr_disable>
ffffffffc020331e:	000bb783          	ld	a5,0(s7)
ffffffffc0203322:	4585                	li	a1,1
ffffffffc0203324:	8552                	mv	a0,s4
ffffffffc0203326:	739c                	ld	a5,32(a5)
ffffffffc0203328:	9782                	jalr	a5
        intr_enable();
ffffffffc020332a:	e5efd0ef          	jal	ra,ffffffffc0200988 <intr_enable>
ffffffffc020332e:	bd09                	j	ffffffffc0203140 <pmm_init+0x554>
        assert((ptep = get_pte(boot_pgdir_va, (uintptr_t)KADDR(i), 0)) != NULL);
ffffffffc0203330:	86a2                	mv	a3,s0
ffffffffc0203332:	00003617          	auipc	a2,0x3
ffffffffc0203336:	69e60613          	addi	a2,a2,1694 # ffffffffc02069d0 <commands+0x678>
ffffffffc020333a:	26e00593          	li	a1,622
ffffffffc020333e:	00004517          	auipc	a0,0x4
ffffffffc0203342:	b7250513          	addi	a0,a0,-1166 # ffffffffc0206eb0 <default_pmm_manager+0xf8>
ffffffffc0203346:	908fd0ef          	jal	ra,ffffffffc020044e <__panic>
        assert(PTE_ADDR(*ptep) == i);
ffffffffc020334a:	00004697          	auipc	a3,0x4
ffffffffc020334e:	15668693          	addi	a3,a3,342 # ffffffffc02074a0 <default_pmm_manager+0x6e8>
ffffffffc0203352:	00003617          	auipc	a2,0x3
ffffffffc0203356:	6b660613          	addi	a2,a2,1718 # ffffffffc0206a08 <commands+0x6b0>
ffffffffc020335a:	26f00593          	li	a1,623
ffffffffc020335e:	00004517          	auipc	a0,0x4
ffffffffc0203362:	b5250513          	addi	a0,a0,-1198 # ffffffffc0206eb0 <default_pmm_manager+0xf8>
ffffffffc0203366:	8e8fd0ef          	jal	ra,ffffffffc020044e <__panic>
        assert((ptep = get_pte(boot_pgdir_va, (uintptr_t)KADDR(i), 0)) != NULL);
ffffffffc020336a:	00004697          	auipc	a3,0x4
ffffffffc020336e:	0f668693          	addi	a3,a3,246 # ffffffffc0207460 <default_pmm_manager+0x6a8>
ffffffffc0203372:	00003617          	auipc	a2,0x3
ffffffffc0203376:	69660613          	addi	a2,a2,1686 # ffffffffc0206a08 <commands+0x6b0>
ffffffffc020337a:	26e00593          	li	a1,622
ffffffffc020337e:	00004517          	auipc	a0,0x4
ffffffffc0203382:	b3250513          	addi	a0,a0,-1230 # ffffffffc0206eb0 <default_pmm_manager+0xf8>
ffffffffc0203386:	8c8fd0ef          	jal	ra,ffffffffc020044e <__panic>
ffffffffc020338a:	e55fe0ef          	jal	ra,ffffffffc02021de <pa2page.part.0>
ffffffffc020338e:	e6dfe0ef          	jal	ra,ffffffffc02021fa <pte2page.part.0>
    assert(page_ref(p) == 2);
ffffffffc0203392:	00004697          	auipc	a3,0x4
ffffffffc0203396:	1de68693          	addi	a3,a3,478 # ffffffffc0207570 <default_pmm_manager+0x7b8>
ffffffffc020339a:	00003617          	auipc	a2,0x3
ffffffffc020339e:	66e60613          	addi	a2,a2,1646 # ffffffffc0206a08 <commands+0x6b0>
ffffffffc02033a2:	27900593          	li	a1,633
ffffffffc02033a6:	00004517          	auipc	a0,0x4
ffffffffc02033aa:	b0a50513          	addi	a0,a0,-1270 # ffffffffc0206eb0 <default_pmm_manager+0xf8>
ffffffffc02033ae:	8a0fd0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(page_insert(boot_pgdir_va, p, 0x100 + PGSIZE, PTE_W | PTE_R) == 0);
ffffffffc02033b2:	00004697          	auipc	a3,0x4
ffffffffc02033b6:	17668693          	addi	a3,a3,374 # ffffffffc0207528 <default_pmm_manager+0x770>
ffffffffc02033ba:	00003617          	auipc	a2,0x3
ffffffffc02033be:	64e60613          	addi	a2,a2,1614 # ffffffffc0206a08 <commands+0x6b0>
ffffffffc02033c2:	27800593          	li	a1,632
ffffffffc02033c6:	00004517          	auipc	a0,0x4
ffffffffc02033ca:	aea50513          	addi	a0,a0,-1302 # ffffffffc0206eb0 <default_pmm_manager+0xf8>
ffffffffc02033ce:	880fd0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(page_ref(p) == 1);
ffffffffc02033d2:	00004697          	auipc	a3,0x4
ffffffffc02033d6:	13e68693          	addi	a3,a3,318 # ffffffffc0207510 <default_pmm_manager+0x758>
ffffffffc02033da:	00003617          	auipc	a2,0x3
ffffffffc02033de:	62e60613          	addi	a2,a2,1582 # ffffffffc0206a08 <commands+0x6b0>
ffffffffc02033e2:	27700593          	li	a1,631
ffffffffc02033e6:	00004517          	auipc	a0,0x4
ffffffffc02033ea:	aca50513          	addi	a0,a0,-1334 # ffffffffc0206eb0 <default_pmm_manager+0xf8>
ffffffffc02033ee:	860fd0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(page_insert(boot_pgdir_va, p, 0x100, PTE_W | PTE_R) == 0);
ffffffffc02033f2:	00004697          	auipc	a3,0x4
ffffffffc02033f6:	0de68693          	addi	a3,a3,222 # ffffffffc02074d0 <default_pmm_manager+0x718>
ffffffffc02033fa:	00003617          	auipc	a2,0x3
ffffffffc02033fe:	60e60613          	addi	a2,a2,1550 # ffffffffc0206a08 <commands+0x6b0>
ffffffffc0203402:	27600593          	li	a1,630
ffffffffc0203406:	00004517          	auipc	a0,0x4
ffffffffc020340a:	aaa50513          	addi	a0,a0,-1366 # ffffffffc0206eb0 <default_pmm_manager+0xf8>
ffffffffc020340e:	840fd0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(boot_pgdir_va[0] == 0);
ffffffffc0203412:	00004697          	auipc	a3,0x4
ffffffffc0203416:	0a668693          	addi	a3,a3,166 # ffffffffc02074b8 <default_pmm_manager+0x700>
ffffffffc020341a:	00003617          	auipc	a2,0x3
ffffffffc020341e:	5ee60613          	addi	a2,a2,1518 # ffffffffc0206a08 <commands+0x6b0>
ffffffffc0203422:	27200593          	li	a1,626
ffffffffc0203426:	00004517          	auipc	a0,0x4
ffffffffc020342a:	a8a50513          	addi	a0,a0,-1398 # ffffffffc0206eb0 <default_pmm_manager+0xf8>
ffffffffc020342e:	820fd0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(nr_free_store == nr_free_pages());
ffffffffc0203432:	00004697          	auipc	a3,0x4
ffffffffc0203436:	fe668693          	addi	a3,a3,-26 # ffffffffc0207418 <default_pmm_manager+0x660>
ffffffffc020343a:	00003617          	auipc	a2,0x3
ffffffffc020343e:	5ce60613          	addi	a2,a2,1486 # ffffffffc0206a08 <commands+0x6b0>
ffffffffc0203442:	25f00593          	li	a1,607
ffffffffc0203446:	00004517          	auipc	a0,0x4
ffffffffc020344a:	a6a50513          	addi	a0,a0,-1430 # ffffffffc0206eb0 <default_pmm_manager+0xf8>
ffffffffc020344e:	800fd0ef          	jal	ra,ffffffffc020044e <__panic>
    assert((ptep = get_pte(boot_pgdir_va, 0x0, 0)) != NULL);
ffffffffc0203452:	00004697          	auipc	a3,0x4
ffffffffc0203456:	da668693          	addi	a3,a3,-602 # ffffffffc02071f8 <default_pmm_manager+0x440>
ffffffffc020345a:	00003617          	auipc	a2,0x3
ffffffffc020345e:	5ae60613          	addi	a2,a2,1454 # ffffffffc0206a08 <commands+0x6b0>
ffffffffc0203462:	23800593          	li	a1,568
ffffffffc0203466:	00004517          	auipc	a0,0x4
ffffffffc020346a:	a4a50513          	addi	a0,a0,-1462 # ffffffffc0206eb0 <default_pmm_manager+0xf8>
ffffffffc020346e:	fe1fc0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(page_insert(boot_pgdir_va, p1, 0x0, 0) == 0);
ffffffffc0203472:	00004697          	auipc	a3,0x4
ffffffffc0203476:	d5668693          	addi	a3,a3,-682 # ffffffffc02071c8 <default_pmm_manager+0x410>
ffffffffc020347a:	00003617          	auipc	a2,0x3
ffffffffc020347e:	58e60613          	addi	a2,a2,1422 # ffffffffc0206a08 <commands+0x6b0>
ffffffffc0203482:	23500593          	li	a1,565
ffffffffc0203486:	00004517          	auipc	a0,0x4
ffffffffc020348a:	a2a50513          	addi	a0,a0,-1494 # ffffffffc0206eb0 <default_pmm_manager+0xf8>
ffffffffc020348e:	fc1fc0ef          	jal	ra,ffffffffc020044e <__panic>
        panic("page_init: incompatible memory layout (base=0x%lx, size=0x%lx)",
ffffffffc0203492:	8752                	mv	a4,s4
ffffffffc0203494:	86ca                	mv	a3,s2
ffffffffc0203496:	00004617          	auipc	a2,0x4
ffffffffc020349a:	aba60613          	addi	a2,a2,-1350 # ffffffffc0206f50 <default_pmm_manager+0x198>
ffffffffc020349e:	06a00593          	li	a1,106
ffffffffc02034a2:	00004517          	auipc	a0,0x4
ffffffffc02034a6:	a0e50513          	addi	a0,a0,-1522 # ffffffffc0206eb0 <default_pmm_manager+0xf8>
ffffffffc02034aa:	fa5fc0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(nr_free_store == nr_free_pages());
ffffffffc02034ae:	00004697          	auipc	a3,0x4
ffffffffc02034b2:	f6a68693          	addi	a3,a3,-150 # ffffffffc0207418 <default_pmm_manager+0x660>
ffffffffc02034b6:	00003617          	auipc	a2,0x3
ffffffffc02034ba:	55260613          	addi	a2,a2,1362 # ffffffffc0206a08 <commands+0x6b0>
ffffffffc02034be:	28900593          	li	a1,649
ffffffffc02034c2:	00004517          	auipc	a0,0x4
ffffffffc02034c6:	9ee50513          	addi	a0,a0,-1554 # ffffffffc0206eb0 <default_pmm_manager+0xf8>
ffffffffc02034ca:	f85fc0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(strlen((const char *)0x100) == 0);
ffffffffc02034ce:	00004697          	auipc	a3,0x4
ffffffffc02034d2:	10a68693          	addi	a3,a3,266 # ffffffffc02075d8 <default_pmm_manager+0x820>
ffffffffc02034d6:	00003617          	auipc	a2,0x3
ffffffffc02034da:	53260613          	addi	a2,a2,1330 # ffffffffc0206a08 <commands+0x6b0>
ffffffffc02034de:	28000593          	li	a1,640
ffffffffc02034e2:	00004517          	auipc	a0,0x4
ffffffffc02034e6:	9ce50513          	addi	a0,a0,-1586 # ffffffffc0206eb0 <default_pmm_manager+0xf8>
ffffffffc02034ea:	f65fc0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(strcmp((void *)0x100, (void *)(0x100 + PGSIZE)) == 0);
ffffffffc02034ee:	00004697          	auipc	a3,0x4
ffffffffc02034f2:	0b268693          	addi	a3,a3,178 # ffffffffc02075a0 <default_pmm_manager+0x7e8>
ffffffffc02034f6:	00003617          	auipc	a2,0x3
ffffffffc02034fa:	51260613          	addi	a2,a2,1298 # ffffffffc0206a08 <commands+0x6b0>
ffffffffc02034fe:	27d00593          	li	a1,637
ffffffffc0203502:	00004517          	auipc	a0,0x4
ffffffffc0203506:	9ae50513          	addi	a0,a0,-1618 # ffffffffc0206eb0 <default_pmm_manager+0xf8>
ffffffffc020350a:	f45fc0ef          	jal	ra,ffffffffc020044e <__panic>
    return KADDR(page2pa(page));
ffffffffc020350e:	00003617          	auipc	a2,0x3
ffffffffc0203512:	4c260613          	addi	a2,a2,1218 # ffffffffc02069d0 <commands+0x678>
ffffffffc0203516:	07100593          	li	a1,113
ffffffffc020351a:	00003517          	auipc	a0,0x3
ffffffffc020351e:	48650513          	addi	a0,a0,1158 # ffffffffc02069a0 <commands+0x648>
ffffffffc0203522:	f2dfc0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(page_ref(pde2page(boot_pgdir_va[0])) == 1);
ffffffffc0203526:	00004697          	auipc	a3,0x4
ffffffffc020352a:	ec268693          	addi	a3,a3,-318 # ffffffffc02073e8 <default_pmm_manager+0x630>
ffffffffc020352e:	00003617          	auipc	a2,0x3
ffffffffc0203532:	4da60613          	addi	a2,a2,1242 # ffffffffc0206a08 <commands+0x6b0>
ffffffffc0203536:	25700593          	li	a1,599
ffffffffc020353a:	00004517          	auipc	a0,0x4
ffffffffc020353e:	97650513          	addi	a0,a0,-1674 # ffffffffc0206eb0 <default_pmm_manager+0xf8>
ffffffffc0203542:	f0dfc0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(page_ref(p1) == 1);
ffffffffc0203546:	00004697          	auipc	a3,0x4
ffffffffc020354a:	cfa68693          	addi	a3,a3,-774 # ffffffffc0207240 <default_pmm_manager+0x488>
ffffffffc020354e:	00003617          	auipc	a2,0x3
ffffffffc0203552:	4ba60613          	addi	a2,a2,1210 # ffffffffc0206a08 <commands+0x6b0>
ffffffffc0203556:	23a00593          	li	a1,570
ffffffffc020355a:	00004517          	auipc	a0,0x4
ffffffffc020355e:	95650513          	addi	a0,a0,-1706 # ffffffffc0206eb0 <default_pmm_manager+0xf8>
ffffffffc0203562:	eedfc0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(pte2page(*ptep) == p1);
ffffffffc0203566:	00004697          	auipc	a3,0x4
ffffffffc020356a:	cc268693          	addi	a3,a3,-830 # ffffffffc0207228 <default_pmm_manager+0x470>
ffffffffc020356e:	00003617          	auipc	a2,0x3
ffffffffc0203572:	49a60613          	addi	a2,a2,1178 # ffffffffc0206a08 <commands+0x6b0>
ffffffffc0203576:	23900593          	li	a1,569
ffffffffc020357a:	00004517          	auipc	a0,0x4
ffffffffc020357e:	93650513          	addi	a0,a0,-1738 # ffffffffc0206eb0 <default_pmm_manager+0xf8>
ffffffffc0203582:	ecdfc0ef          	jal	ra,ffffffffc020044e <__panic>
        panic("page_init: memory range overflow");
ffffffffc0203586:	00004617          	auipc	a2,0x4
ffffffffc020358a:	a0a60613          	addi	a2,a2,-1526 # ffffffffc0206f90 <default_pmm_manager+0x1d8>
ffffffffc020358e:	06f00593          	li	a1,111
ffffffffc0203592:	00004517          	auipc	a0,0x4
ffffffffc0203596:	91e50513          	addi	a0,a0,-1762 # ffffffffc0206eb0 <default_pmm_manager+0xf8>
ffffffffc020359a:	eb5fc0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(get_pte(boot_pgdir_va, PGSIZE, 0) == ptep);
ffffffffc020359e:	00004697          	auipc	a3,0x4
ffffffffc02035a2:	cba68693          	addi	a3,a3,-838 # ffffffffc0207258 <default_pmm_manager+0x4a0>
ffffffffc02035a6:	00003617          	auipc	a2,0x3
ffffffffc02035aa:	46260613          	addi	a2,a2,1122 # ffffffffc0206a08 <commands+0x6b0>
ffffffffc02035ae:	23e00593          	li	a1,574
ffffffffc02035b2:	00004517          	auipc	a0,0x4
ffffffffc02035b6:	8fe50513          	addi	a0,a0,-1794 # ffffffffc0206eb0 <default_pmm_manager+0xf8>
ffffffffc02035ba:	e95fc0ef          	jal	ra,ffffffffc020044e <__panic>
    ptep = (pte_t *)KADDR(PDE_ADDR(ptep[0])) + 1;
ffffffffc02035be:	86d6                	mv	a3,s5
ffffffffc02035c0:	00003617          	auipc	a2,0x3
ffffffffc02035c4:	41060613          	addi	a2,a2,1040 # ffffffffc02069d0 <commands+0x678>
ffffffffc02035c8:	23d00593          	li	a1,573
ffffffffc02035cc:	00004517          	auipc	a0,0x4
ffffffffc02035d0:	8e450513          	addi	a0,a0,-1820 # ffffffffc0206eb0 <default_pmm_manager+0xf8>
ffffffffc02035d4:	e7bfc0ef          	jal	ra,ffffffffc020044e <__panic>
    ptep = (pte_t *)KADDR(PDE_ADDR(boot_pgdir_va[0]));
ffffffffc02035d8:	00003617          	auipc	a2,0x3
ffffffffc02035dc:	3f860613          	addi	a2,a2,1016 # ffffffffc02069d0 <commands+0x678>
ffffffffc02035e0:	23c00593          	li	a1,572
ffffffffc02035e4:	00004517          	auipc	a0,0x4
ffffffffc02035e8:	8cc50513          	addi	a0,a0,-1844 # ffffffffc0206eb0 <default_pmm_manager+0xf8>
ffffffffc02035ec:	e63fc0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(get_page(boot_pgdir_va, 0x0, NULL) == NULL);
ffffffffc02035f0:	00004697          	auipc	a3,0x4
ffffffffc02035f4:	ba868693          	addi	a3,a3,-1112 # ffffffffc0207198 <default_pmm_manager+0x3e0>
ffffffffc02035f8:	00003617          	auipc	a2,0x3
ffffffffc02035fc:	41060613          	addi	a2,a2,1040 # ffffffffc0206a08 <commands+0x6b0>
ffffffffc0203600:	23100593          	li	a1,561
ffffffffc0203604:	00004517          	auipc	a0,0x4
ffffffffc0203608:	8ac50513          	addi	a0,a0,-1876 # ffffffffc0206eb0 <default_pmm_manager+0xf8>
ffffffffc020360c:	e43fc0ef          	jal	ra,ffffffffc020044e <__panic>
    boot_pgdir_pa = PADDR(boot_pgdir_va);
ffffffffc0203610:	00004617          	auipc	a2,0x4
ffffffffc0203614:	85060613          	addi	a2,a2,-1968 # ffffffffc0206e60 <default_pmm_manager+0xa8>
ffffffffc0203618:	0ef00593          	li	a1,239
ffffffffc020361c:	00004517          	auipc	a0,0x4
ffffffffc0203620:	89450513          	addi	a0,a0,-1900 # ffffffffc0206eb0 <default_pmm_manager+0xf8>
ffffffffc0203624:	e2bfc0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(boot_pgdir_va != NULL && (uint32_t)PGOFF(boot_pgdir_va) == 0);
ffffffffc0203628:	00004697          	auipc	a3,0x4
ffffffffc020362c:	b3068693          	addi	a3,a3,-1232 # ffffffffc0207158 <default_pmm_manager+0x3a0>
ffffffffc0203630:	00003617          	auipc	a2,0x3
ffffffffc0203634:	3d860613          	addi	a2,a2,984 # ffffffffc0206a08 <commands+0x6b0>
ffffffffc0203638:	23000593          	li	a1,560
ffffffffc020363c:	00004517          	auipc	a0,0x4
ffffffffc0203640:	87450513          	addi	a0,a0,-1932 # ffffffffc0206eb0 <default_pmm_manager+0xf8>
ffffffffc0203644:	e0bfc0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(npage <= KERNTOP / PGSIZE);
ffffffffc0203648:	00004697          	auipc	a3,0x4
ffffffffc020364c:	af068693          	addi	a3,a3,-1296 # ffffffffc0207138 <default_pmm_manager+0x380>
ffffffffc0203650:	00003617          	auipc	a2,0x3
ffffffffc0203654:	3b860613          	addi	a2,a2,952 # ffffffffc0206a08 <commands+0x6b0>
ffffffffc0203658:	22f00593          	li	a1,559
ffffffffc020365c:	00004517          	auipc	a0,0x4
ffffffffc0203660:	85450513          	addi	a0,a0,-1964 # ffffffffc0206eb0 <default_pmm_manager+0xf8>
ffffffffc0203664:	debfc0ef          	jal	ra,ffffffffc020044e <__panic>
        panic("page_init: not enough memory for page descriptors");
ffffffffc0203668:	00004617          	auipc	a2,0x4
ffffffffc020366c:	a0860613          	addi	a2,a2,-1528 # ffffffffc0207070 <default_pmm_manager+0x2b8>
ffffffffc0203670:	08f00593          	li	a1,143
ffffffffc0203674:	00004517          	auipc	a0,0x4
ffffffffc0203678:	83c50513          	addi	a0,a0,-1988 # ffffffffc0206eb0 <default_pmm_manager+0xf8>
ffffffffc020367c:	dd3fc0ef          	jal	ra,ffffffffc020044e <__panic>
        PADDR((uintptr_t)pages + sizeof(struct Page) * (npage - nbase));
ffffffffc0203680:	86ae                	mv	a3,a1
ffffffffc0203682:	00003617          	auipc	a2,0x3
ffffffffc0203686:	7de60613          	addi	a2,a2,2014 # ffffffffc0206e60 <default_pmm_manager+0xa8>
ffffffffc020368a:	08d00593          	li	a1,141
ffffffffc020368e:	00004517          	auipc	a0,0x4
ffffffffc0203692:	82250513          	addi	a0,a0,-2014 # ffffffffc0206eb0 <default_pmm_manager+0xf8>
ffffffffc0203696:	db9fc0ef          	jal	ra,ffffffffc020044e <__panic>
        panic("page_init: no manageable physical memory");
ffffffffc020369a:	00004617          	auipc	a2,0x4
ffffffffc020369e:	9a660613          	addi	a2,a2,-1626 # ffffffffc0207040 <default_pmm_manager+0x288>
ffffffffc02036a2:	08400593          	li	a1,132
ffffffffc02036a6:	00004517          	auipc	a0,0x4
ffffffffc02036aa:	80a50513          	addi	a0,a0,-2038 # ffffffffc0206eb0 <default_pmm_manager+0xf8>
ffffffffc02036ae:	da1fc0ef          	jal	ra,ffffffffc020044e <__panic>
        panic("page_init: memory does not cover the kernel image (end=0x%lx)",
ffffffffc02036b2:	86ca                	mv	a3,s2
ffffffffc02036b4:	00004617          	auipc	a2,0x4
ffffffffc02036b8:	94c60613          	addi	a2,a2,-1716 # ffffffffc0207000 <default_pmm_manager+0x248>
ffffffffc02036bc:	07c00593          	li	a1,124
ffffffffc02036c0:	00003517          	auipc	a0,0x3
ffffffffc02036c4:	7f050513          	addi	a0,a0,2032 # ffffffffc0206eb0 <default_pmm_manager+0xf8>
ffffffffc02036c8:	d87fc0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(page_ref(p2) == 0);
ffffffffc02036cc:	00004697          	auipc	a3,0x4
ffffffffc02036d0:	cd468693          	addi	a3,a3,-812 # ffffffffc02073a0 <default_pmm_manager+0x5e8>
ffffffffc02036d4:	00003617          	auipc	a2,0x3
ffffffffc02036d8:	33460613          	addi	a2,a2,820 # ffffffffc0206a08 <commands+0x6b0>
ffffffffc02036dc:	25500593          	li	a1,597
ffffffffc02036e0:	00003517          	auipc	a0,0x3
ffffffffc02036e4:	7d050513          	addi	a0,a0,2000 # ffffffffc0206eb0 <default_pmm_manager+0xf8>
ffffffffc02036e8:	d67fc0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(page_ref(p1) == 0);
ffffffffc02036ec:	00004697          	auipc	a3,0x4
ffffffffc02036f0:	ce468693          	addi	a3,a3,-796 # ffffffffc02073d0 <default_pmm_manager+0x618>
ffffffffc02036f4:	00003617          	auipc	a2,0x3
ffffffffc02036f8:	31460613          	addi	a2,a2,788 # ffffffffc0206a08 <commands+0x6b0>
ffffffffc02036fc:	25400593          	li	a1,596
ffffffffc0203700:	00003517          	auipc	a0,0x3
ffffffffc0203704:	7b050513          	addi	a0,a0,1968 # ffffffffc0206eb0 <default_pmm_manager+0xf8>
ffffffffc0203708:	d47fc0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(page_ref(p2) == 0);
ffffffffc020370c:	00004697          	auipc	a3,0x4
ffffffffc0203710:	c9468693          	addi	a3,a3,-876 # ffffffffc02073a0 <default_pmm_manager+0x5e8>
ffffffffc0203714:	00003617          	auipc	a2,0x3
ffffffffc0203718:	2f460613          	addi	a2,a2,756 # ffffffffc0206a08 <commands+0x6b0>
ffffffffc020371c:	25100593          	li	a1,593
ffffffffc0203720:	00003517          	auipc	a0,0x3
ffffffffc0203724:	79050513          	addi	a0,a0,1936 # ffffffffc0206eb0 <default_pmm_manager+0xf8>
ffffffffc0203728:	d27fc0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(page_ref(p1) == 1);
ffffffffc020372c:	00004697          	auipc	a3,0x4
ffffffffc0203730:	b1468693          	addi	a3,a3,-1260 # ffffffffc0207240 <default_pmm_manager+0x488>
ffffffffc0203734:	00003617          	auipc	a2,0x3
ffffffffc0203738:	2d460613          	addi	a2,a2,724 # ffffffffc0206a08 <commands+0x6b0>
ffffffffc020373c:	25000593          	li	a1,592
ffffffffc0203740:	00003517          	auipc	a0,0x3
ffffffffc0203744:	77050513          	addi	a0,a0,1904 # ffffffffc0206eb0 <default_pmm_manager+0xf8>
ffffffffc0203748:	d07fc0ef          	jal	ra,ffffffffc020044e <__panic>
    assert((*ptep & PTE_U) == 0);
ffffffffc020374c:	00004697          	auipc	a3,0x4
ffffffffc0203750:	c6c68693          	addi	a3,a3,-916 # ffffffffc02073b8 <default_pmm_manager+0x600>
ffffffffc0203754:	00003617          	auipc	a2,0x3
ffffffffc0203758:	2b460613          	addi	a2,a2,692 # ffffffffc0206a08 <commands+0x6b0>
ffffffffc020375c:	24d00593          	li	a1,589
ffffffffc0203760:	00003517          	auipc	a0,0x3
ffffffffc0203764:	75050513          	addi	a0,a0,1872 # ffffffffc0206eb0 <default_pmm_manager+0xf8>
ffffffffc0203768:	ce7fc0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(pte2page(*ptep) == p1);
ffffffffc020376c:	00004697          	auipc	a3,0x4
ffffffffc0203770:	abc68693          	addi	a3,a3,-1348 # ffffffffc0207228 <default_pmm_manager+0x470>
ffffffffc0203774:	00003617          	auipc	a2,0x3
ffffffffc0203778:	29460613          	addi	a2,a2,660 # ffffffffc0206a08 <commands+0x6b0>
ffffffffc020377c:	24c00593          	li	a1,588
ffffffffc0203780:	00003517          	auipc	a0,0x3
ffffffffc0203784:	73050513          	addi	a0,a0,1840 # ffffffffc0206eb0 <default_pmm_manager+0xf8>
ffffffffc0203788:	cc7fc0ef          	jal	ra,ffffffffc020044e <__panic>
    assert((ptep = get_pte(boot_pgdir_va, PGSIZE, 0)) != NULL);
ffffffffc020378c:	00004697          	auipc	a3,0x4
ffffffffc0203790:	b3c68693          	addi	a3,a3,-1220 # ffffffffc02072c8 <default_pmm_manager+0x510>
ffffffffc0203794:	00003617          	auipc	a2,0x3
ffffffffc0203798:	27460613          	addi	a2,a2,628 # ffffffffc0206a08 <commands+0x6b0>
ffffffffc020379c:	24b00593          	li	a1,587
ffffffffc02037a0:	00003517          	auipc	a0,0x3
ffffffffc02037a4:	71050513          	addi	a0,a0,1808 # ffffffffc0206eb0 <default_pmm_manager+0xf8>
ffffffffc02037a8:	ca7fc0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(page_ref(p2) == 0);
ffffffffc02037ac:	00004697          	auipc	a3,0x4
ffffffffc02037b0:	bf468693          	addi	a3,a3,-1036 # ffffffffc02073a0 <default_pmm_manager+0x5e8>
ffffffffc02037b4:	00003617          	auipc	a2,0x3
ffffffffc02037b8:	25460613          	addi	a2,a2,596 # ffffffffc0206a08 <commands+0x6b0>
ffffffffc02037bc:	24a00593          	li	a1,586
ffffffffc02037c0:	00003517          	auipc	a0,0x3
ffffffffc02037c4:	6f050513          	addi	a0,a0,1776 # ffffffffc0206eb0 <default_pmm_manager+0xf8>
ffffffffc02037c8:	c87fc0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(page_ref(p1) == 2);
ffffffffc02037cc:	00004697          	auipc	a3,0x4
ffffffffc02037d0:	bbc68693          	addi	a3,a3,-1092 # ffffffffc0207388 <default_pmm_manager+0x5d0>
ffffffffc02037d4:	00003617          	auipc	a2,0x3
ffffffffc02037d8:	23460613          	addi	a2,a2,564 # ffffffffc0206a08 <commands+0x6b0>
ffffffffc02037dc:	24900593          	li	a1,585
ffffffffc02037e0:	00003517          	auipc	a0,0x3
ffffffffc02037e4:	6d050513          	addi	a0,a0,1744 # ffffffffc0206eb0 <default_pmm_manager+0xf8>
ffffffffc02037e8:	c67fc0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(page_insert(boot_pgdir_va, p1, PGSIZE, 0) == 0);
ffffffffc02037ec:	00004697          	auipc	a3,0x4
ffffffffc02037f0:	b6c68693          	addi	a3,a3,-1172 # ffffffffc0207358 <default_pmm_manager+0x5a0>
ffffffffc02037f4:	00003617          	auipc	a2,0x3
ffffffffc02037f8:	21460613          	addi	a2,a2,532 # ffffffffc0206a08 <commands+0x6b0>
ffffffffc02037fc:	24800593          	li	a1,584
ffffffffc0203800:	00003517          	auipc	a0,0x3
ffffffffc0203804:	6b050513          	addi	a0,a0,1712 # ffffffffc0206eb0 <default_pmm_manager+0xf8>
ffffffffc0203808:	c47fc0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(page_ref(p2) == 1);
ffffffffc020380c:	00004697          	auipc	a3,0x4
ffffffffc0203810:	b3468693          	addi	a3,a3,-1228 # ffffffffc0207340 <default_pmm_manager+0x588>
ffffffffc0203814:	00003617          	auipc	a2,0x3
ffffffffc0203818:	1f460613          	addi	a2,a2,500 # ffffffffc0206a08 <commands+0x6b0>
ffffffffc020381c:	24600593          	li	a1,582
ffffffffc0203820:	00003517          	auipc	a0,0x3
ffffffffc0203824:	69050513          	addi	a0,a0,1680 # ffffffffc0206eb0 <default_pmm_manager+0xf8>
ffffffffc0203828:	c27fc0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(boot_pgdir_va[0] & PTE_U);
ffffffffc020382c:	00004697          	auipc	a3,0x4
ffffffffc0203830:	af468693          	addi	a3,a3,-1292 # ffffffffc0207320 <default_pmm_manager+0x568>
ffffffffc0203834:	00003617          	auipc	a2,0x3
ffffffffc0203838:	1d460613          	addi	a2,a2,468 # ffffffffc0206a08 <commands+0x6b0>
ffffffffc020383c:	24500593          	li	a1,581
ffffffffc0203840:	00003517          	auipc	a0,0x3
ffffffffc0203844:	67050513          	addi	a0,a0,1648 # ffffffffc0206eb0 <default_pmm_manager+0xf8>
ffffffffc0203848:	c07fc0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(*ptep & PTE_W);
ffffffffc020384c:	00004697          	auipc	a3,0x4
ffffffffc0203850:	ac468693          	addi	a3,a3,-1340 # ffffffffc0207310 <default_pmm_manager+0x558>
ffffffffc0203854:	00003617          	auipc	a2,0x3
ffffffffc0203858:	1b460613          	addi	a2,a2,436 # ffffffffc0206a08 <commands+0x6b0>
ffffffffc020385c:	24400593          	li	a1,580
ffffffffc0203860:	00003517          	auipc	a0,0x3
ffffffffc0203864:	65050513          	addi	a0,a0,1616 # ffffffffc0206eb0 <default_pmm_manager+0xf8>
ffffffffc0203868:	be7fc0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(*ptep & PTE_U);
ffffffffc020386c:	00004697          	auipc	a3,0x4
ffffffffc0203870:	a9468693          	addi	a3,a3,-1388 # ffffffffc0207300 <default_pmm_manager+0x548>
ffffffffc0203874:	00003617          	auipc	a2,0x3
ffffffffc0203878:	19460613          	addi	a2,a2,404 # ffffffffc0206a08 <commands+0x6b0>
ffffffffc020387c:	24300593          	li	a1,579
ffffffffc0203880:	00003517          	auipc	a0,0x3
ffffffffc0203884:	63050513          	addi	a0,a0,1584 # ffffffffc0206eb0 <default_pmm_manager+0xf8>
ffffffffc0203888:	bc7fc0ef          	jal	ra,ffffffffc020044e <__panic>
    assert((ptep = get_pte(boot_pgdir_va, PGSIZE, 0)) != NULL);
ffffffffc020388c:	00004697          	auipc	a3,0x4
ffffffffc0203890:	a3c68693          	addi	a3,a3,-1476 # ffffffffc02072c8 <default_pmm_manager+0x510>
ffffffffc0203894:	00003617          	auipc	a2,0x3
ffffffffc0203898:	17460613          	addi	a2,a2,372 # ffffffffc0206a08 <commands+0x6b0>
ffffffffc020389c:	24200593          	li	a1,578
ffffffffc02038a0:	00003517          	auipc	a0,0x3
ffffffffc02038a4:	61050513          	addi	a0,a0,1552 # ffffffffc0206eb0 <default_pmm_manager+0xf8>
ffffffffc02038a8:	ba7fc0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(page_insert(boot_pgdir_va, p2, PGSIZE, PTE_U | PTE_W) == 0);
ffffffffc02038ac:	00004697          	auipc	a3,0x4
ffffffffc02038b0:	9dc68693          	addi	a3,a3,-1572 # ffffffffc0207288 <default_pmm_manager+0x4d0>
ffffffffc02038b4:	00003617          	auipc	a2,0x3
ffffffffc02038b8:	15460613          	addi	a2,a2,340 # ffffffffc0206a08 <commands+0x6b0>
ffffffffc02038bc:	24100593          	li	a1,577
ffffffffc02038c0:	00003517          	auipc	a0,0x3
ffffffffc02038c4:	5f050513          	addi	a0,a0,1520 # ffffffffc0206eb0 <default_pmm_manager+0xf8>
ffffffffc02038c8:	b87fc0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc02038cc <tlb_invalidate>:
    asm volatile("sfence.vma %0" : : "r"(la));
ffffffffc02038cc:	12058073          	sfence.vma	a1
}
ffffffffc02038d0:	8082                	ret

ffffffffc02038d2 <pgdir_alloc_page>:
{
ffffffffc02038d2:	7179                	addi	sp,sp,-48
ffffffffc02038d4:	ec26                	sd	s1,24(sp)
ffffffffc02038d6:	e84a                	sd	s2,16(sp)
ffffffffc02038d8:	e052                	sd	s4,0(sp)
ffffffffc02038da:	f406                	sd	ra,40(sp)
ffffffffc02038dc:	f022                	sd	s0,32(sp)
ffffffffc02038de:	e44e                	sd	s3,8(sp)
ffffffffc02038e0:	8a2a                	mv	s4,a0
ffffffffc02038e2:	84ae                	mv	s1,a1
ffffffffc02038e4:	8932                	mv	s2,a2
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc02038e6:	100027f3          	csrr	a5,sstatus
ffffffffc02038ea:	8b89                	andi	a5,a5,2
        page = pmm_manager->alloc_pages(n);
ffffffffc02038ec:	000af997          	auipc	s3,0xaf
ffffffffc02038f0:	d9c98993          	addi	s3,s3,-612 # ffffffffc02b2688 <pmm_manager>
ffffffffc02038f4:	ef8d                	bnez	a5,ffffffffc020392e <pgdir_alloc_page+0x5c>
ffffffffc02038f6:	0009b783          	ld	a5,0(s3)
ffffffffc02038fa:	4505                	li	a0,1
ffffffffc02038fc:	6f9c                	ld	a5,24(a5)
ffffffffc02038fe:	9782                	jalr	a5
ffffffffc0203900:	842a                	mv	s0,a0
    if (page != NULL)
ffffffffc0203902:	cc09                	beqz	s0,ffffffffc020391c <pgdir_alloc_page+0x4a>
        if (page_insert(pgdir, page, la, perm) != 0)
ffffffffc0203904:	86ca                	mv	a3,s2
ffffffffc0203906:	8626                	mv	a2,s1
ffffffffc0203908:	85a2                	mv	a1,s0
ffffffffc020390a:	8552                	mv	a0,s4
ffffffffc020390c:	816ff0ef          	jal	ra,ffffffffc0202922 <page_insert>
ffffffffc0203910:	e915                	bnez	a0,ffffffffc0203944 <pgdir_alloc_page+0x72>
        assert(page_ref(page) == 1);
ffffffffc0203912:	4018                	lw	a4,0(s0)
        page->pra_vaddr = la;
ffffffffc0203914:	fc04                	sd	s1,56(s0)
        assert(page_ref(page) == 1);
ffffffffc0203916:	4785                	li	a5,1
ffffffffc0203918:	04f71e63          	bne	a4,a5,ffffffffc0203974 <pgdir_alloc_page+0xa2>
}
ffffffffc020391c:	70a2                	ld	ra,40(sp)
ffffffffc020391e:	8522                	mv	a0,s0
ffffffffc0203920:	7402                	ld	s0,32(sp)
ffffffffc0203922:	64e2                	ld	s1,24(sp)
ffffffffc0203924:	6942                	ld	s2,16(sp)
ffffffffc0203926:	69a2                	ld	s3,8(sp)
ffffffffc0203928:	6a02                	ld	s4,0(sp)
ffffffffc020392a:	6145                	addi	sp,sp,48
ffffffffc020392c:	8082                	ret
        intr_disable();
ffffffffc020392e:	860fd0ef          	jal	ra,ffffffffc020098e <intr_disable>
        page = pmm_manager->alloc_pages(n);
ffffffffc0203932:	0009b783          	ld	a5,0(s3)
ffffffffc0203936:	4505                	li	a0,1
ffffffffc0203938:	6f9c                	ld	a5,24(a5)
ffffffffc020393a:	9782                	jalr	a5
ffffffffc020393c:	842a                	mv	s0,a0
        intr_enable();
ffffffffc020393e:	84afd0ef          	jal	ra,ffffffffc0200988 <intr_enable>
ffffffffc0203942:	b7c1                	j	ffffffffc0203902 <pgdir_alloc_page+0x30>
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0203944:	100027f3          	csrr	a5,sstatus
ffffffffc0203948:	8b89                	andi	a5,a5,2
ffffffffc020394a:	eb89                	bnez	a5,ffffffffc020395c <pgdir_alloc_page+0x8a>
        pmm_manager->free_pages(base, n);
ffffffffc020394c:	0009b783          	ld	a5,0(s3)
ffffffffc0203950:	8522                	mv	a0,s0
ffffffffc0203952:	4585                	li	a1,1
ffffffffc0203954:	739c                	ld	a5,32(a5)
            return NULL;
ffffffffc0203956:	4401                	li	s0,0
        pmm_manager->free_pages(base, n);
ffffffffc0203958:	9782                	jalr	a5
    if (flag)
ffffffffc020395a:	b7c9                	j	ffffffffc020391c <pgdir_alloc_page+0x4a>
        intr_disable();
ffffffffc020395c:	832fd0ef          	jal	ra,ffffffffc020098e <intr_disable>
ffffffffc0203960:	0009b783          	ld	a5,0(s3)
ffffffffc0203964:	8522                	mv	a0,s0
ffffffffc0203966:	4585                	li	a1,1
ffffffffc0203968:	739c                	ld	a5,32(a5)
            return NULL;
ffffffffc020396a:	4401                	li	s0,0
        pmm_manager->free_pages(base, n);
ffffffffc020396c:	9782                	jalr	a5
        intr_enable();
ffffffffc020396e:	81afd0ef          	jal	ra,ffffffffc0200988 <intr_enable>
ffffffffc0203972:	b76d                	j	ffffffffc020391c <pgdir_alloc_page+0x4a>
        assert(page_ref(page) == 1);
ffffffffc0203974:	00004697          	auipc	a3,0x4
ffffffffc0203978:	cac68693          	addi	a3,a3,-852 # ffffffffc0207620 <default_pmm_manager+0x868>
ffffffffc020397c:	00003617          	auipc	a2,0x3
ffffffffc0203980:	08c60613          	addi	a2,a2,140 # ffffffffc0206a08 <commands+0x6b0>
ffffffffc0203984:	21600593          	li	a1,534
ffffffffc0203988:	00003517          	auipc	a0,0x3
ffffffffc020398c:	52850513          	addi	a0,a0,1320 # ffffffffc0206eb0 <default_pmm_manager+0xf8>
ffffffffc0203990:	abffc0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc0203994 <print_pgdir>:

void print_pgdir(void)
{
ffffffffc0203994:	1141                	addi	sp,sp,-16
ffffffffc0203996:	e406                	sd	ra,8(sp)
ffffffffc0203998:	e022                	sd	s0,0(sp)
    uintptr_t pa = (read_csr(satp) & ((1UL << 44) - 1)) << PGSHIFT;
ffffffffc020399a:	18002473          	csrr	s0,satp
ffffffffc020399e:	fff006b7          	lui	a3,0xfff00
ffffffffc02039a2:	82a1                	srli	a3,a3,0x8
ffffffffc02039a4:	0432                	slli	s0,s0,0xc
ffffffffc02039a6:	8c75                	and	s0,s0,a3
    cprintf("Sv39 active page table at pa=%016lx\n", (unsigned long)pa);
ffffffffc02039a8:	85a2                	mv	a1,s0
ffffffffc02039aa:	00004517          	auipc	a0,0x4
ffffffffc02039ae:	c8e50513          	addi	a0,a0,-882 # ffffffffc0207638 <default_pmm_manager+0x880>
ffffffffc02039b2:	fe2fc0ef          	jal	ra,ffffffffc0200194 <cprintf>
    print_pgtable(KADDR(pa), 2, 0);
ffffffffc02039b6:	00c45793          	srli	a5,s0,0xc
ffffffffc02039ba:	000af717          	auipc	a4,0xaf
ffffffffc02039be:	cbe73703          	ld	a4,-834(a4) # ffffffffc02b2678 <npage>
ffffffffc02039c2:	00e7fe63          	bgeu	a5,a4,ffffffffc02039de <print_pgdir+0x4a>
ffffffffc02039c6:	000af517          	auipc	a0,0xaf
ffffffffc02039ca:	cca53503          	ld	a0,-822(a0) # ffffffffc02b2690 <va_pa_offset>
ffffffffc02039ce:	9522                	add	a0,a0,s0
}
ffffffffc02039d0:	6402                	ld	s0,0(sp)
ffffffffc02039d2:	60a2                	ld	ra,8(sp)
    print_pgtable(KADDR(pa), 2, 0);
ffffffffc02039d4:	4601                	li	a2,0
ffffffffc02039d6:	4589                	li	a1,2
}
ffffffffc02039d8:	0141                	addi	sp,sp,16
    print_pgtable(KADDR(pa), 2, 0);
ffffffffc02039da:	f14fe06f          	j	ffffffffc02020ee <print_pgtable>
ffffffffc02039de:	86a2                	mv	a3,s0
ffffffffc02039e0:	00003617          	auipc	a2,0x3
ffffffffc02039e4:	ff060613          	addi	a2,a2,-16 # ffffffffc02069d0 <commands+0x678>
ffffffffc02039e8:	2dc00593          	li	a1,732
ffffffffc02039ec:	00003517          	auipc	a0,0x3
ffffffffc02039f0:	4c450513          	addi	a0,a0,1220 # ffffffffc0206eb0 <default_pmm_manager+0xf8>
ffffffffc02039f4:	a5bfc0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc02039f8 <check_vma_overlap.part.0>:
    return vma;
}

// check_vma_overlap - check if vma1 overlaps vma2 ?
static inline void
check_vma_overlap(struct vma_struct *prev, struct vma_struct *next)
ffffffffc02039f8:	1141                	addi	sp,sp,-16
{
    assert(prev->vm_start < prev->vm_end);
    assert(prev->vm_end <= next->vm_start);
    assert(next->vm_start < next->vm_end);
ffffffffc02039fa:	00004697          	auipc	a3,0x4
ffffffffc02039fe:	c6668693          	addi	a3,a3,-922 # ffffffffc0207660 <default_pmm_manager+0x8a8>
ffffffffc0203a02:	00003617          	auipc	a2,0x3
ffffffffc0203a06:	00660613          	addi	a2,a2,6 # ffffffffc0206a08 <commands+0x6b0>
ffffffffc0203a0a:	07500593          	li	a1,117
ffffffffc0203a0e:	00004517          	auipc	a0,0x4
ffffffffc0203a12:	c7250513          	addi	a0,a0,-910 # ffffffffc0207680 <default_pmm_manager+0x8c8>
check_vma_overlap(struct vma_struct *prev, struct vma_struct *next)
ffffffffc0203a16:	e406                	sd	ra,8(sp)
    assert(next->vm_start < next->vm_end);
ffffffffc0203a18:	a37fc0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc0203a1c <mm_create>:
{
ffffffffc0203a1c:	1141                	addi	sp,sp,-16
    struct mm_struct *mm = kmalloc(sizeof(struct mm_struct));
ffffffffc0203a1e:	04000513          	li	a0,64
{
ffffffffc0203a22:	e406                	sd	ra,8(sp)
    struct mm_struct *mm = kmalloc(sizeof(struct mm_struct));
ffffffffc0203a24:	d24fe0ef          	jal	ra,ffffffffc0201f48 <kmalloc>
    if (mm != NULL)
ffffffffc0203a28:	cd19                	beqz	a0,ffffffffc0203a46 <mm_create+0x2a>
    elm->prev = elm->next = elm;
ffffffffc0203a2a:	e508                	sd	a0,8(a0)
ffffffffc0203a2c:	e108                	sd	a0,0(a0)
        mm->mmap_cache = NULL;
ffffffffc0203a2e:	00053823          	sd	zero,16(a0)
        mm->pgdir = NULL;
ffffffffc0203a32:	00053c23          	sd	zero,24(a0)
        mm->map_count = 0;
ffffffffc0203a36:	02052023          	sw	zero,32(a0)
        mm->sm_priv = NULL;
ffffffffc0203a3a:	02053423          	sd	zero,40(a0)
}

static inline void
set_mm_count(struct mm_struct *mm, int val)
{
    mm->mm_count = val;
ffffffffc0203a3e:	02052823          	sw	zero,48(a0)
typedef volatile bool lock_t;

static inline void
lock_init(lock_t *lock)
{
    *lock = 0;
ffffffffc0203a42:	02053c23          	sd	zero,56(a0)
}
ffffffffc0203a46:	60a2                	ld	ra,8(sp)
ffffffffc0203a48:	0141                	addi	sp,sp,16
ffffffffc0203a4a:	8082                	ret

ffffffffc0203a4c <find_vma>:
{
ffffffffc0203a4c:	86aa                	mv	a3,a0
    if (mm != NULL)
ffffffffc0203a4e:	c505                	beqz	a0,ffffffffc0203a76 <find_vma+0x2a>
        vma = mm->mmap_cache;
ffffffffc0203a50:	6908                	ld	a0,16(a0)
        if (!(vma != NULL && vma->vm_start <= addr && vma->vm_end > addr))
ffffffffc0203a52:	c501                	beqz	a0,ffffffffc0203a5a <find_vma+0xe>
ffffffffc0203a54:	651c                	ld	a5,8(a0)
ffffffffc0203a56:	02f5f263          	bgeu	a1,a5,ffffffffc0203a7a <find_vma+0x2e>
    return listelm->next;
ffffffffc0203a5a:	669c                	ld	a5,8(a3)
            while ((le = list_next(le)) != list)
ffffffffc0203a5c:	00f68d63          	beq	a3,a5,ffffffffc0203a76 <find_vma+0x2a>
                if (vma->vm_start <= addr && addr < vma->vm_end)
ffffffffc0203a60:	fe87b703          	ld	a4,-24(a5) # ffffffffc01fffe8 <_binary_obj___user_exit_out_size+0xffffffffc01f4750>
ffffffffc0203a64:	00e5e663          	bltu	a1,a4,ffffffffc0203a70 <find_vma+0x24>
ffffffffc0203a68:	ff07b703          	ld	a4,-16(a5)
ffffffffc0203a6c:	00e5ec63          	bltu	a1,a4,ffffffffc0203a84 <find_vma+0x38>
ffffffffc0203a70:	679c                	ld	a5,8(a5)
            while ((le = list_next(le)) != list)
ffffffffc0203a72:	fef697e3          	bne	a3,a5,ffffffffc0203a60 <find_vma+0x14>
    struct vma_struct *vma = NULL;
ffffffffc0203a76:	4501                	li	a0,0
}
ffffffffc0203a78:	8082                	ret
        if (!(vma != NULL && vma->vm_start <= addr && vma->vm_end > addr))
ffffffffc0203a7a:	691c                	ld	a5,16(a0)
ffffffffc0203a7c:	fcf5ffe3          	bgeu	a1,a5,ffffffffc0203a5a <find_vma+0xe>
            mm->mmap_cache = vma;
ffffffffc0203a80:	ea88                	sd	a0,16(a3)
ffffffffc0203a82:	8082                	ret
                vma = le2vma(le, list_link);
ffffffffc0203a84:	fe078513          	addi	a0,a5,-32
            mm->mmap_cache = vma;
ffffffffc0203a88:	ea88                	sd	a0,16(a3)
ffffffffc0203a8a:	8082                	ret

ffffffffc0203a8c <insert_vma_struct>:
}

// insert_vma_struct -insert vma in mm's list link
void insert_vma_struct(struct mm_struct *mm, struct vma_struct *vma)
{
    assert(vma->vm_start < vma->vm_end);
ffffffffc0203a8c:	6590                	ld	a2,8(a1)
ffffffffc0203a8e:	0105b803          	ld	a6,16(a1)
{
ffffffffc0203a92:	1141                	addi	sp,sp,-16
ffffffffc0203a94:	e406                	sd	ra,8(sp)
ffffffffc0203a96:	87aa                	mv	a5,a0
    assert(vma->vm_start < vma->vm_end);
ffffffffc0203a98:	01066763          	bltu	a2,a6,ffffffffc0203aa6 <insert_vma_struct+0x1a>
ffffffffc0203a9c:	a085                	j	ffffffffc0203afc <insert_vma_struct+0x70>

    list_entry_t *le = list;
    while ((le = list_next(le)) != list)
    {
        struct vma_struct *mmap_prev = le2vma(le, list_link);
        if (mmap_prev->vm_start > vma->vm_start)
ffffffffc0203a9e:	fe87b703          	ld	a4,-24(a5)
ffffffffc0203aa2:	04e66863          	bltu	a2,a4,ffffffffc0203af2 <insert_vma_struct+0x66>
ffffffffc0203aa6:	86be                	mv	a3,a5
ffffffffc0203aa8:	679c                	ld	a5,8(a5)
    while ((le = list_next(le)) != list)
ffffffffc0203aaa:	fef51ae3          	bne	a0,a5,ffffffffc0203a9e <insert_vma_struct+0x12>
    }

    le_next = list_next(le_prev);

    /* check overlap */
    if (le_prev != list)
ffffffffc0203aae:	02a68463          	beq	a3,a0,ffffffffc0203ad6 <insert_vma_struct+0x4a>
    {
        check_vma_overlap(le2vma(le_prev, list_link), vma);
ffffffffc0203ab2:	ff06b703          	ld	a4,-16(a3)
    assert(prev->vm_start < prev->vm_end);
ffffffffc0203ab6:	fe86b883          	ld	a7,-24(a3)
ffffffffc0203aba:	08e8f163          	bgeu	a7,a4,ffffffffc0203b3c <insert_vma_struct+0xb0>
    assert(prev->vm_end <= next->vm_start);
ffffffffc0203abe:	04e66f63          	bltu	a2,a4,ffffffffc0203b1c <insert_vma_struct+0x90>
    }
    if (le_next != list)
ffffffffc0203ac2:	00f50a63          	beq	a0,a5,ffffffffc0203ad6 <insert_vma_struct+0x4a>
        if (mmap_prev->vm_start > vma->vm_start)
ffffffffc0203ac6:	fe87b703          	ld	a4,-24(a5)
    assert(prev->vm_end <= next->vm_start);
ffffffffc0203aca:	05076963          	bltu	a4,a6,ffffffffc0203b1c <insert_vma_struct+0x90>
    assert(next->vm_start < next->vm_end);
ffffffffc0203ace:	ff07b603          	ld	a2,-16(a5)
ffffffffc0203ad2:	02c77363          	bgeu	a4,a2,ffffffffc0203af8 <insert_vma_struct+0x6c>
    }

    vma->vm_mm = mm;
    list_add_after(le_prev, &(vma->list_link));

    mm->map_count++;
ffffffffc0203ad6:	5118                	lw	a4,32(a0)
    vma->vm_mm = mm;
ffffffffc0203ad8:	e188                	sd	a0,0(a1)
    list_add_after(le_prev, &(vma->list_link));
ffffffffc0203ada:	02058613          	addi	a2,a1,32
    prev->next = next->prev = elm;
ffffffffc0203ade:	e390                	sd	a2,0(a5)
ffffffffc0203ae0:	e690                	sd	a2,8(a3)
}
ffffffffc0203ae2:	60a2                	ld	ra,8(sp)
    elm->next = next;
ffffffffc0203ae4:	f59c                	sd	a5,40(a1)
    elm->prev = prev;
ffffffffc0203ae6:	f194                	sd	a3,32(a1)
    mm->map_count++;
ffffffffc0203ae8:	0017079b          	addiw	a5,a4,1
ffffffffc0203aec:	d11c                	sw	a5,32(a0)
}
ffffffffc0203aee:	0141                	addi	sp,sp,16
ffffffffc0203af0:	8082                	ret
    if (le_prev != list)
ffffffffc0203af2:	fca690e3          	bne	a3,a0,ffffffffc0203ab2 <insert_vma_struct+0x26>
ffffffffc0203af6:	bfd1                	j	ffffffffc0203aca <insert_vma_struct+0x3e>
ffffffffc0203af8:	f01ff0ef          	jal	ra,ffffffffc02039f8 <check_vma_overlap.part.0>
    assert(vma->vm_start < vma->vm_end);
ffffffffc0203afc:	00004697          	auipc	a3,0x4
ffffffffc0203b00:	b9468693          	addi	a3,a3,-1132 # ffffffffc0207690 <default_pmm_manager+0x8d8>
ffffffffc0203b04:	00003617          	auipc	a2,0x3
ffffffffc0203b08:	f0460613          	addi	a2,a2,-252 # ffffffffc0206a08 <commands+0x6b0>
ffffffffc0203b0c:	07b00593          	li	a1,123
ffffffffc0203b10:	00004517          	auipc	a0,0x4
ffffffffc0203b14:	b7050513          	addi	a0,a0,-1168 # ffffffffc0207680 <default_pmm_manager+0x8c8>
ffffffffc0203b18:	937fc0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(prev->vm_end <= next->vm_start);
ffffffffc0203b1c:	00004697          	auipc	a3,0x4
ffffffffc0203b20:	bb468693          	addi	a3,a3,-1100 # ffffffffc02076d0 <default_pmm_manager+0x918>
ffffffffc0203b24:	00003617          	auipc	a2,0x3
ffffffffc0203b28:	ee460613          	addi	a2,a2,-284 # ffffffffc0206a08 <commands+0x6b0>
ffffffffc0203b2c:	07400593          	li	a1,116
ffffffffc0203b30:	00004517          	auipc	a0,0x4
ffffffffc0203b34:	b5050513          	addi	a0,a0,-1200 # ffffffffc0207680 <default_pmm_manager+0x8c8>
ffffffffc0203b38:	917fc0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(prev->vm_start < prev->vm_end);
ffffffffc0203b3c:	00004697          	auipc	a3,0x4
ffffffffc0203b40:	b7468693          	addi	a3,a3,-1164 # ffffffffc02076b0 <default_pmm_manager+0x8f8>
ffffffffc0203b44:	00003617          	auipc	a2,0x3
ffffffffc0203b48:	ec460613          	addi	a2,a2,-316 # ffffffffc0206a08 <commands+0x6b0>
ffffffffc0203b4c:	07300593          	li	a1,115
ffffffffc0203b50:	00004517          	auipc	a0,0x4
ffffffffc0203b54:	b3050513          	addi	a0,a0,-1232 # ffffffffc0207680 <default_pmm_manager+0x8c8>
ffffffffc0203b58:	8f7fc0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc0203b5c <mm_destroy>:

// mm_destroy - free mm and mm internal fields
void mm_destroy(struct mm_struct *mm)
{
    assert(mm_count(mm) == 0);
ffffffffc0203b5c:	591c                	lw	a5,48(a0)
{
ffffffffc0203b5e:	1141                	addi	sp,sp,-16
ffffffffc0203b60:	e406                	sd	ra,8(sp)
ffffffffc0203b62:	e022                	sd	s0,0(sp)
    assert(mm_count(mm) == 0);
ffffffffc0203b64:	e78d                	bnez	a5,ffffffffc0203b8e <mm_destroy+0x32>
ffffffffc0203b66:	842a                	mv	s0,a0
    return listelm->next;
ffffffffc0203b68:	6508                	ld	a0,8(a0)

    list_entry_t *list = &(mm->mmap_list), *le;
    while ((le = list_next(list)) != list)
ffffffffc0203b6a:	00a40c63          	beq	s0,a0,ffffffffc0203b82 <mm_destroy+0x26>
    __list_del(listelm->prev, listelm->next);
ffffffffc0203b6e:	6118                	ld	a4,0(a0)
ffffffffc0203b70:	651c                	ld	a5,8(a0)
    {
        list_del(le);
        kfree(le2vma(le, list_link)); // kfree vma
ffffffffc0203b72:	1501                	addi	a0,a0,-32
    prev->next = next;
ffffffffc0203b74:	e71c                	sd	a5,8(a4)
    next->prev = prev;
ffffffffc0203b76:	e398                	sd	a4,0(a5)
ffffffffc0203b78:	c80fe0ef          	jal	ra,ffffffffc0201ff8 <kfree>
    return listelm->next;
ffffffffc0203b7c:	6408                	ld	a0,8(s0)
    while ((le = list_next(list)) != list)
ffffffffc0203b7e:	fea418e3          	bne	s0,a0,ffffffffc0203b6e <mm_destroy+0x12>
    }
    kfree(mm); // kfree mm
ffffffffc0203b82:	8522                	mv	a0,s0
    mm = NULL;
}
ffffffffc0203b84:	6402                	ld	s0,0(sp)
ffffffffc0203b86:	60a2                	ld	ra,8(sp)
ffffffffc0203b88:	0141                	addi	sp,sp,16
    kfree(mm); // kfree mm
ffffffffc0203b8a:	c6efe06f          	j	ffffffffc0201ff8 <kfree>
    assert(mm_count(mm) == 0);
ffffffffc0203b8e:	00004697          	auipc	a3,0x4
ffffffffc0203b92:	b6268693          	addi	a3,a3,-1182 # ffffffffc02076f0 <default_pmm_manager+0x938>
ffffffffc0203b96:	00003617          	auipc	a2,0x3
ffffffffc0203b9a:	e7260613          	addi	a2,a2,-398 # ffffffffc0206a08 <commands+0x6b0>
ffffffffc0203b9e:	09f00593          	li	a1,159
ffffffffc0203ba2:	00004517          	auipc	a0,0x4
ffffffffc0203ba6:	ade50513          	addi	a0,a0,-1314 # ffffffffc0207680 <default_pmm_manager+0x8c8>
ffffffffc0203baa:	8a5fc0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc0203bae <mm_map>:

int mm_map(struct mm_struct *mm, uintptr_t addr, size_t len, uint32_t vm_flags,
           struct vma_struct **vma_store)
{
ffffffffc0203bae:	7139                	addi	sp,sp,-64
ffffffffc0203bb0:	f822                	sd	s0,48(sp)
    uintptr_t start = ROUNDDOWN(addr, PGSIZE), end = ROUNDUP(addr + len, PGSIZE);
ffffffffc0203bb2:	6405                	lui	s0,0x1
ffffffffc0203bb4:	147d                	addi	s0,s0,-1
ffffffffc0203bb6:	77fd                	lui	a5,0xfffff
ffffffffc0203bb8:	9622                	add	a2,a2,s0
ffffffffc0203bba:	962e                	add	a2,a2,a1
{
ffffffffc0203bbc:	f426                	sd	s1,40(sp)
ffffffffc0203bbe:	fc06                	sd	ra,56(sp)
    uintptr_t start = ROUNDDOWN(addr, PGSIZE), end = ROUNDUP(addr + len, PGSIZE);
ffffffffc0203bc0:	00f5f4b3          	and	s1,a1,a5
{
ffffffffc0203bc4:	f04a                	sd	s2,32(sp)
ffffffffc0203bc6:	ec4e                	sd	s3,24(sp)
ffffffffc0203bc8:	e852                	sd	s4,16(sp)
ffffffffc0203bca:	e456                	sd	s5,8(sp)
    if (!USER_ACCESS(start, end))
ffffffffc0203bcc:	002005b7          	lui	a1,0x200
ffffffffc0203bd0:	00f67433          	and	s0,a2,a5
ffffffffc0203bd4:	06b4e363          	bltu	s1,a1,ffffffffc0203c3a <mm_map+0x8c>
ffffffffc0203bd8:	0684f163          	bgeu	s1,s0,ffffffffc0203c3a <mm_map+0x8c>
ffffffffc0203bdc:	4785                	li	a5,1
ffffffffc0203bde:	07fe                	slli	a5,a5,0x1f
ffffffffc0203be0:	0487ed63          	bltu	a5,s0,ffffffffc0203c3a <mm_map+0x8c>
ffffffffc0203be4:	89aa                	mv	s3,a0
    {
        return -E_INVAL;
    }

    assert(mm != NULL);
ffffffffc0203be6:	cd21                	beqz	a0,ffffffffc0203c3e <mm_map+0x90>

    int ret = -E_INVAL;

    struct vma_struct *vma;
    if ((vma = find_vma(mm, start)) != NULL && end > vma->vm_start)
ffffffffc0203be8:	85a6                	mv	a1,s1
ffffffffc0203bea:	8ab6                	mv	s5,a3
ffffffffc0203bec:	8a3a                	mv	s4,a4
ffffffffc0203bee:	e5fff0ef          	jal	ra,ffffffffc0203a4c <find_vma>
ffffffffc0203bf2:	c501                	beqz	a0,ffffffffc0203bfa <mm_map+0x4c>
ffffffffc0203bf4:	651c                	ld	a5,8(a0)
ffffffffc0203bf6:	0487e263          	bltu	a5,s0,ffffffffc0203c3a <mm_map+0x8c>
    struct vma_struct *vma = kmalloc(sizeof(struct vma_struct));
ffffffffc0203bfa:	03000513          	li	a0,48
ffffffffc0203bfe:	b4afe0ef          	jal	ra,ffffffffc0201f48 <kmalloc>
ffffffffc0203c02:	892a                	mv	s2,a0
    {
        goto out;
    }
    ret = -E_NO_MEM;
ffffffffc0203c04:	5571                	li	a0,-4
    if (vma != NULL)
ffffffffc0203c06:	02090163          	beqz	s2,ffffffffc0203c28 <mm_map+0x7a>

    if ((vma = vma_create(start, end, vm_flags)) == NULL)
    {
        goto out;
    }
    insert_vma_struct(mm, vma);
ffffffffc0203c0a:	854e                	mv	a0,s3
        vma->vm_start = vm_start;
ffffffffc0203c0c:	00993423          	sd	s1,8(s2) # ffffffffc8000008 <end+0x7d4d954>
        vma->vm_end = vm_end;
ffffffffc0203c10:	00893823          	sd	s0,16(s2)
        vma->vm_flags = vm_flags;
ffffffffc0203c14:	01592c23          	sw	s5,24(s2)
    insert_vma_struct(mm, vma);
ffffffffc0203c18:	85ca                	mv	a1,s2
ffffffffc0203c1a:	e73ff0ef          	jal	ra,ffffffffc0203a8c <insert_vma_struct>
    if (vma_store != NULL)
    {
        *vma_store = vma;
    }
    ret = 0;
ffffffffc0203c1e:	4501                	li	a0,0
    if (vma_store != NULL)
ffffffffc0203c20:	000a0463          	beqz	s4,ffffffffc0203c28 <mm_map+0x7a>
        *vma_store = vma;
ffffffffc0203c24:	012a3023          	sd	s2,0(s4)

out:
    return ret;
}
ffffffffc0203c28:	70e2                	ld	ra,56(sp)
ffffffffc0203c2a:	7442                	ld	s0,48(sp)
ffffffffc0203c2c:	74a2                	ld	s1,40(sp)
ffffffffc0203c2e:	7902                	ld	s2,32(sp)
ffffffffc0203c30:	69e2                	ld	s3,24(sp)
ffffffffc0203c32:	6a42                	ld	s4,16(sp)
ffffffffc0203c34:	6aa2                	ld	s5,8(sp)
ffffffffc0203c36:	6121                	addi	sp,sp,64
ffffffffc0203c38:	8082                	ret
        return -E_INVAL;
ffffffffc0203c3a:	5575                	li	a0,-3
ffffffffc0203c3c:	b7f5                	j	ffffffffc0203c28 <mm_map+0x7a>
    assert(mm != NULL);
ffffffffc0203c3e:	00004697          	auipc	a3,0x4
ffffffffc0203c42:	aca68693          	addi	a3,a3,-1334 # ffffffffc0207708 <default_pmm_manager+0x950>
ffffffffc0203c46:	00003617          	auipc	a2,0x3
ffffffffc0203c4a:	dc260613          	addi	a2,a2,-574 # ffffffffc0206a08 <commands+0x6b0>
ffffffffc0203c4e:	0b400593          	li	a1,180
ffffffffc0203c52:	00004517          	auipc	a0,0x4
ffffffffc0203c56:	a2e50513          	addi	a0,a0,-1490 # ffffffffc0207680 <default_pmm_manager+0x8c8>
ffffffffc0203c5a:	ff4fc0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc0203c5e <dup_mmap>:

//lab5 function3 2513907 
int dup_mmap(struct mm_struct *to, struct mm_struct *from)
{
ffffffffc0203c5e:	7139                	addi	sp,sp,-64
ffffffffc0203c60:	fc06                	sd	ra,56(sp)
ffffffffc0203c62:	f822                	sd	s0,48(sp)
ffffffffc0203c64:	f426                	sd	s1,40(sp)
ffffffffc0203c66:	f04a                	sd	s2,32(sp)
ffffffffc0203c68:	ec4e                	sd	s3,24(sp)
ffffffffc0203c6a:	e852                	sd	s4,16(sp)
ffffffffc0203c6c:	e456                	sd	s5,8(sp)
    assert(to != NULL && from != NULL && to != from);
ffffffffc0203c6e:	cd51                	beqz	a0,ffffffffc0203d0a <dup_mmap+0xac>
ffffffffc0203c70:	892e                	mv	s2,a1
ffffffffc0203c72:	cdc1                	beqz	a1,ffffffffc0203d0a <dup_mmap+0xac>
ffffffffc0203c74:	84aa                	mv	s1,a0
ffffffffc0203c76:	08b50a63          	beq	a0,a1,ffffffffc0203d0a <dup_mmap+0xac>
    assert(to->pgdir != NULL && from->pgdir != NULL);
ffffffffc0203c7a:	6d1c                	ld	a5,24(a0)
ffffffffc0203c7c:	c7bd                	beqz	a5,ffffffffc0203cea <dup_mmap+0x8c>
ffffffffc0203c7e:	6d9c                	ld	a5,24(a1)
ffffffffc0203c80:	c7ad                	beqz	a5,ffffffffc0203cea <dup_mmap+0x8c>
    assert(list_empty(&(to->mmap_list)));
ffffffffc0203c82:	651c                	ld	a5,8(a0)

    // The caller holds from->mm_lock; to is private until fork succeeds.
    list_entry_t *list = &(from->mmap_list), *le = list;
ffffffffc0203c84:	842e                	mv	s0,a1
    assert(list_empty(&(to->mmap_list)));
ffffffffc0203c86:	02f50763          	beq	a0,a5,ffffffffc0203cb4 <dup_mmap+0x56>
ffffffffc0203c8a:	a045                	j	ffffffffc0203d2a <dup_mmap+0xcc>
        if (newvma == NULL)
        {
            return -E_NO_MEM;
        }
        // Register first so exit_mmap can reclaim even a partial copy.
        insert_vma_struct(to, newvma);
ffffffffc0203c8c:	8526                	mv	a0,s1
        vma->vm_start = vm_start;
ffffffffc0203c8e:	0155b423          	sd	s5,8(a1) # 200008 <_binary_obj___user_exit_out_size+0x1f4770>
        vma->vm_end = vm_end;
ffffffffc0203c92:	0145b823          	sd	s4,16(a1)
        vma->vm_flags = vm_flags;
ffffffffc0203c96:	0135ac23          	sw	s3,24(a1)
        insert_vma_struct(to, newvma);
ffffffffc0203c9a:	df3ff0ef          	jal	ra,ffffffffc0203a8c <insert_vma_struct>
        int ret = copy_range(to->pgdir, from->pgdir,
ffffffffc0203c9e:	ff043683          	ld	a3,-16(s0) # ff0 <_binary_obj___user_faultread_out_size-0x9318>
ffffffffc0203ca2:	fe843603          	ld	a2,-24(s0)
ffffffffc0203ca6:	01893583          	ld	a1,24(s2)
ffffffffc0203caa:	6c88                	ld	a0,24(s1)
ffffffffc0203cac:	4701                	li	a4,0
ffffffffc0203cae:	d5bfe0ef          	jal	ra,ffffffffc0202a08 <copy_range>
                             vma->vm_start, vma->vm_end, 0);
        if (ret != 0)
ffffffffc0203cb2:	e10d                	bnez	a0,ffffffffc0203cd4 <dup_mmap+0x76>
ffffffffc0203cb4:	6400                	ld	s0,8(s0)
    while ((le = list_next(le)) != list)
ffffffffc0203cb6:	02890863          	beq	s2,s0,ffffffffc0203ce6 <dup_mmap+0x88>
    struct vma_struct *vma = kmalloc(sizeof(struct vma_struct));
ffffffffc0203cba:	03000513          	li	a0,48
            vma_create(vma->vm_start, vma->vm_end, vma->vm_flags);
ffffffffc0203cbe:	fe843a83          	ld	s5,-24(s0)
ffffffffc0203cc2:	ff043a03          	ld	s4,-16(s0)
ffffffffc0203cc6:	ff842983          	lw	s3,-8(s0)
    struct vma_struct *vma = kmalloc(sizeof(struct vma_struct));
ffffffffc0203cca:	a7efe0ef          	jal	ra,ffffffffc0201f48 <kmalloc>
ffffffffc0203cce:	85aa                	mv	a1,a0
    if (vma != NULL)
ffffffffc0203cd0:	fd55                	bnez	a0,ffffffffc0203c8c <dup_mmap+0x2e>
            return -E_NO_MEM;
ffffffffc0203cd2:	5571                	li	a0,-4
        {
            return ret;
        }
    }
    return 0;
}
ffffffffc0203cd4:	70e2                	ld	ra,56(sp)
ffffffffc0203cd6:	7442                	ld	s0,48(sp)
ffffffffc0203cd8:	74a2                	ld	s1,40(sp)
ffffffffc0203cda:	7902                	ld	s2,32(sp)
ffffffffc0203cdc:	69e2                	ld	s3,24(sp)
ffffffffc0203cde:	6a42                	ld	s4,16(sp)
ffffffffc0203ce0:	6aa2                	ld	s5,8(sp)
ffffffffc0203ce2:	6121                	addi	sp,sp,64
ffffffffc0203ce4:	8082                	ret
    return 0;
ffffffffc0203ce6:	4501                	li	a0,0
ffffffffc0203ce8:	b7f5                	j	ffffffffc0203cd4 <dup_mmap+0x76>
    assert(to->pgdir != NULL && from->pgdir != NULL);
ffffffffc0203cea:	00004697          	auipc	a3,0x4
ffffffffc0203cee:	a2e68693          	addi	a3,a3,-1490 # ffffffffc0207718 <default_pmm_manager+0x960>
ffffffffc0203cf2:	00003617          	auipc	a2,0x3
ffffffffc0203cf6:	d1660613          	addi	a2,a2,-746 # ffffffffc0206a08 <commands+0x6b0>
ffffffffc0203cfa:	0d200593          	li	a1,210
ffffffffc0203cfe:	00004517          	auipc	a0,0x4
ffffffffc0203d02:	98250513          	addi	a0,a0,-1662 # ffffffffc0207680 <default_pmm_manager+0x8c8>
ffffffffc0203d06:	f48fc0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(to != NULL && from != NULL && to != from);
ffffffffc0203d0a:	00003697          	auipc	a3,0x3
ffffffffc0203d0e:	1fe68693          	addi	a3,a3,510 # ffffffffc0206f08 <default_pmm_manager+0x150>
ffffffffc0203d12:	00003617          	auipc	a2,0x3
ffffffffc0203d16:	cf660613          	addi	a2,a2,-778 # ffffffffc0206a08 <commands+0x6b0>
ffffffffc0203d1a:	0d100593          	li	a1,209
ffffffffc0203d1e:	00004517          	auipc	a0,0x4
ffffffffc0203d22:	96250513          	addi	a0,a0,-1694 # ffffffffc0207680 <default_pmm_manager+0x8c8>
ffffffffc0203d26:	f28fc0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(list_empty(&(to->mmap_list)));
ffffffffc0203d2a:	00004697          	auipc	a3,0x4
ffffffffc0203d2e:	a1e68693          	addi	a3,a3,-1506 # ffffffffc0207748 <default_pmm_manager+0x990>
ffffffffc0203d32:	00003617          	auipc	a2,0x3
ffffffffc0203d36:	cd660613          	addi	a2,a2,-810 # ffffffffc0206a08 <commands+0x6b0>
ffffffffc0203d3a:	0d300593          	li	a1,211
ffffffffc0203d3e:	00004517          	auipc	a0,0x4
ffffffffc0203d42:	94250513          	addi	a0,a0,-1726 # ffffffffc0207680 <default_pmm_manager+0x8c8>
ffffffffc0203d46:	f08fc0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc0203d4a <exit_mmap>:



void exit_mmap(struct mm_struct *mm)
{
ffffffffc0203d4a:	1101                	addi	sp,sp,-32
ffffffffc0203d4c:	ec06                	sd	ra,24(sp)
ffffffffc0203d4e:	e822                	sd	s0,16(sp)
ffffffffc0203d50:	e426                	sd	s1,8(sp)
ffffffffc0203d52:	e04a                	sd	s2,0(sp)
    assert(mm != NULL && mm_count(mm) == 0);
ffffffffc0203d54:	c531                	beqz	a0,ffffffffc0203da0 <exit_mmap+0x56>
ffffffffc0203d56:	591c                	lw	a5,48(a0)
ffffffffc0203d58:	84aa                	mv	s1,a0
ffffffffc0203d5a:	e3b9                	bnez	a5,ffffffffc0203da0 <exit_mmap+0x56>
ffffffffc0203d5c:	6500                	ld	s0,8(a0)
    pde_t *pgdir = mm->pgdir;
ffffffffc0203d5e:	01853903          	ld	s2,24(a0)
    list_entry_t *list = &(mm->mmap_list), *le = list;
    while ((le = list_next(le)) != list)
ffffffffc0203d62:	02850663          	beq	a0,s0,ffffffffc0203d8e <exit_mmap+0x44>
    {
        struct vma_struct *vma = le2vma(le, list_link);
        unmap_range(pgdir, vma->vm_start, vma->vm_end);
ffffffffc0203d66:	ff043603          	ld	a2,-16(s0)
ffffffffc0203d6a:	fe843583          	ld	a1,-24(s0)
ffffffffc0203d6e:	854a                	mv	a0,s2
ffffffffc0203d70:	fdafe0ef          	jal	ra,ffffffffc020254a <unmap_range>
ffffffffc0203d74:	6400                	ld	s0,8(s0)
    while ((le = list_next(le)) != list)
ffffffffc0203d76:	fe8498e3          	bne	s1,s0,ffffffffc0203d66 <exit_mmap+0x1c>
ffffffffc0203d7a:	6400                	ld	s0,8(s0)
    }
    while ((le = list_next(le)) != list)
ffffffffc0203d7c:	00848c63          	beq	s1,s0,ffffffffc0203d94 <exit_mmap+0x4a>
    {
        struct vma_struct *vma = le2vma(le, list_link);
        exit_range(pgdir, vma->vm_start, vma->vm_end);
ffffffffc0203d80:	ff043603          	ld	a2,-16(s0)
ffffffffc0203d84:	fe843583          	ld	a1,-24(s0)
ffffffffc0203d88:	854a                	mv	a0,s2
ffffffffc0203d8a:	907fe0ef          	jal	ra,ffffffffc0202690 <exit_range>
ffffffffc0203d8e:	6400                	ld	s0,8(s0)
    while ((le = list_next(le)) != list)
ffffffffc0203d90:	fe8498e3          	bne	s1,s0,ffffffffc0203d80 <exit_mmap+0x36>
    }
}
ffffffffc0203d94:	60e2                	ld	ra,24(sp)
ffffffffc0203d96:	6442                	ld	s0,16(sp)
ffffffffc0203d98:	64a2                	ld	s1,8(sp)
ffffffffc0203d9a:	6902                	ld	s2,0(sp)
ffffffffc0203d9c:	6105                	addi	sp,sp,32
ffffffffc0203d9e:	8082                	ret
    assert(mm != NULL && mm_count(mm) == 0);
ffffffffc0203da0:	00004697          	auipc	a3,0x4
ffffffffc0203da4:	9c868693          	addi	a3,a3,-1592 # ffffffffc0207768 <default_pmm_manager+0x9b0>
ffffffffc0203da8:	00003617          	auipc	a2,0x3
ffffffffc0203dac:	c6060613          	addi	a2,a2,-928 # ffffffffc0206a08 <commands+0x6b0>
ffffffffc0203db0:	0f000593          	li	a1,240
ffffffffc0203db4:	00004517          	auipc	a0,0x4
ffffffffc0203db8:	8cc50513          	addi	a0,a0,-1844 # ffffffffc0207680 <default_pmm_manager+0x8c8>
ffffffffc0203dbc:	e92fc0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc0203dc0 <vmm_init>:
}

// vmm_init - initialize virtual memory management
//          - now just call check_vmm to check correctness of vmm
void vmm_init(void)
{
ffffffffc0203dc0:	7139                	addi	sp,sp,-64
    struct mm_struct *mm = kmalloc(sizeof(struct mm_struct));
ffffffffc0203dc2:	04000513          	li	a0,64
{
ffffffffc0203dc6:	fc06                	sd	ra,56(sp)
ffffffffc0203dc8:	f822                	sd	s0,48(sp)
ffffffffc0203dca:	f426                	sd	s1,40(sp)
ffffffffc0203dcc:	f04a                	sd	s2,32(sp)
ffffffffc0203dce:	ec4e                	sd	s3,24(sp)
ffffffffc0203dd0:	e852                	sd	s4,16(sp)
ffffffffc0203dd2:	e456                	sd	s5,8(sp)
    struct mm_struct *mm = kmalloc(sizeof(struct mm_struct));
ffffffffc0203dd4:	974fe0ef          	jal	ra,ffffffffc0201f48 <kmalloc>
    if (mm != NULL)
ffffffffc0203dd8:	2e050663          	beqz	a0,ffffffffc02040c4 <vmm_init+0x304>
ffffffffc0203ddc:	84aa                	mv	s1,a0
    elm->prev = elm->next = elm;
ffffffffc0203dde:	e508                	sd	a0,8(a0)
ffffffffc0203de0:	e108                	sd	a0,0(a0)
        mm->mmap_cache = NULL;
ffffffffc0203de2:	00053823          	sd	zero,16(a0)
        mm->pgdir = NULL;
ffffffffc0203de6:	00053c23          	sd	zero,24(a0)
        mm->map_count = 0;
ffffffffc0203dea:	02052023          	sw	zero,32(a0)
        mm->sm_priv = NULL;
ffffffffc0203dee:	02053423          	sd	zero,40(a0)
ffffffffc0203df2:	02052823          	sw	zero,48(a0)
ffffffffc0203df6:	02053c23          	sd	zero,56(a0)
ffffffffc0203dfa:	03200413          	li	s0,50
ffffffffc0203dfe:	a811                	j	ffffffffc0203e12 <vmm_init+0x52>
        vma->vm_start = vm_start;
ffffffffc0203e00:	e500                	sd	s0,8(a0)
        vma->vm_end = vm_end;
ffffffffc0203e02:	e91c                	sd	a5,16(a0)
        vma->vm_flags = vm_flags;
ffffffffc0203e04:	00052c23          	sw	zero,24(a0)
    assert(mm != NULL);

    int step1 = 10, step2 = step1 * 10;

    int i;
    for (i = step1; i >= 1; i--)
ffffffffc0203e08:	146d                	addi	s0,s0,-5
    {
        struct vma_struct *vma = vma_create(i * 5, i * 5 + 2, 0);
        assert(vma != NULL);
        insert_vma_struct(mm, vma);
ffffffffc0203e0a:	8526                	mv	a0,s1
ffffffffc0203e0c:	c81ff0ef          	jal	ra,ffffffffc0203a8c <insert_vma_struct>
    for (i = step1; i >= 1; i--)
ffffffffc0203e10:	c80d                	beqz	s0,ffffffffc0203e42 <vmm_init+0x82>
    struct vma_struct *vma = kmalloc(sizeof(struct vma_struct));
ffffffffc0203e12:	03000513          	li	a0,48
ffffffffc0203e16:	932fe0ef          	jal	ra,ffffffffc0201f48 <kmalloc>
ffffffffc0203e1a:	85aa                	mv	a1,a0
ffffffffc0203e1c:	00240793          	addi	a5,s0,2
    if (vma != NULL)
ffffffffc0203e20:	f165                	bnez	a0,ffffffffc0203e00 <vmm_init+0x40>
        assert(vma != NULL);
ffffffffc0203e22:	00004697          	auipc	a3,0x4
ffffffffc0203e26:	ade68693          	addi	a3,a3,-1314 # ffffffffc0207900 <default_pmm_manager+0xb48>
ffffffffc0203e2a:	00003617          	auipc	a2,0x3
ffffffffc0203e2e:	bde60613          	addi	a2,a2,-1058 # ffffffffc0206a08 <commands+0x6b0>
ffffffffc0203e32:	16600593          	li	a1,358
ffffffffc0203e36:	00004517          	auipc	a0,0x4
ffffffffc0203e3a:	84a50513          	addi	a0,a0,-1974 # ffffffffc0207680 <default_pmm_manager+0x8c8>
ffffffffc0203e3e:	e10fc0ef          	jal	ra,ffffffffc020044e <__panic>
ffffffffc0203e42:	03700413          	li	s0,55
    }

    for (i = step1 + 1; i <= step2; i++)
ffffffffc0203e46:	1f900913          	li	s2,505
ffffffffc0203e4a:	a819                	j	ffffffffc0203e60 <vmm_init+0xa0>
        vma->vm_start = vm_start;
ffffffffc0203e4c:	e500                	sd	s0,8(a0)
        vma->vm_end = vm_end;
ffffffffc0203e4e:	e91c                	sd	a5,16(a0)
        vma->vm_flags = vm_flags;
ffffffffc0203e50:	00052c23          	sw	zero,24(a0)
    for (i = step1 + 1; i <= step2; i++)
ffffffffc0203e54:	0415                	addi	s0,s0,5
    {
        struct vma_struct *vma = vma_create(i * 5, i * 5 + 2, 0);
        assert(vma != NULL);
        insert_vma_struct(mm, vma);
ffffffffc0203e56:	8526                	mv	a0,s1
ffffffffc0203e58:	c35ff0ef          	jal	ra,ffffffffc0203a8c <insert_vma_struct>
    for (i = step1 + 1; i <= step2; i++)
ffffffffc0203e5c:	03240a63          	beq	s0,s2,ffffffffc0203e90 <vmm_init+0xd0>
    struct vma_struct *vma = kmalloc(sizeof(struct vma_struct));
ffffffffc0203e60:	03000513          	li	a0,48
ffffffffc0203e64:	8e4fe0ef          	jal	ra,ffffffffc0201f48 <kmalloc>
ffffffffc0203e68:	85aa                	mv	a1,a0
ffffffffc0203e6a:	00240793          	addi	a5,s0,2
    if (vma != NULL)
ffffffffc0203e6e:	fd79                	bnez	a0,ffffffffc0203e4c <vmm_init+0x8c>
        assert(vma != NULL);
ffffffffc0203e70:	00004697          	auipc	a3,0x4
ffffffffc0203e74:	a9068693          	addi	a3,a3,-1392 # ffffffffc0207900 <default_pmm_manager+0xb48>
ffffffffc0203e78:	00003617          	auipc	a2,0x3
ffffffffc0203e7c:	b9060613          	addi	a2,a2,-1136 # ffffffffc0206a08 <commands+0x6b0>
ffffffffc0203e80:	16d00593          	li	a1,365
ffffffffc0203e84:	00003517          	auipc	a0,0x3
ffffffffc0203e88:	7fc50513          	addi	a0,a0,2044 # ffffffffc0207680 <default_pmm_manager+0x8c8>
ffffffffc0203e8c:	dc2fc0ef          	jal	ra,ffffffffc020044e <__panic>
    return listelm->next;
ffffffffc0203e90:	649c                	ld	a5,8(s1)
ffffffffc0203e92:	471d                	li	a4,7
    }

    list_entry_t *le = list_next(&(mm->mmap_list));

    for (i = 1; i <= step2; i++)
ffffffffc0203e94:	1fb00593          	li	a1,507
    {
        assert(le != &(mm->mmap_list));
ffffffffc0203e98:	16f48663          	beq	s1,a5,ffffffffc0204004 <vmm_init+0x244>
        struct vma_struct *mmap = le2vma(le, list_link);
        assert(mmap->vm_start == i * 5 && mmap->vm_end == i * 5 + 2);
ffffffffc0203e9c:	fe87b603          	ld	a2,-24(a5) # ffffffffffffefe8 <end+0x3fd4c934>
ffffffffc0203ea0:	ffe70693          	addi	a3,a4,-2
ffffffffc0203ea4:	10d61063          	bne	a2,a3,ffffffffc0203fa4 <vmm_init+0x1e4>
ffffffffc0203ea8:	ff07b683          	ld	a3,-16(a5)
ffffffffc0203eac:	0ed71c63          	bne	a4,a3,ffffffffc0203fa4 <vmm_init+0x1e4>
    for (i = 1; i <= step2; i++)
ffffffffc0203eb0:	0715                	addi	a4,a4,5
ffffffffc0203eb2:	679c                	ld	a5,8(a5)
ffffffffc0203eb4:	feb712e3          	bne	a4,a1,ffffffffc0203e98 <vmm_init+0xd8>
ffffffffc0203eb8:	4a1d                	li	s4,7
ffffffffc0203eba:	4415                	li	s0,5
        le = list_next(le);
    }

    for (i = 5; i <= 5 * step2; i += 5)
ffffffffc0203ebc:	1f900a93          	li	s5,505
    {
        struct vma_struct *vma1 = find_vma(mm, i);
ffffffffc0203ec0:	85a2                	mv	a1,s0
ffffffffc0203ec2:	8526                	mv	a0,s1
ffffffffc0203ec4:	b89ff0ef          	jal	ra,ffffffffc0203a4c <find_vma>
ffffffffc0203ec8:	892a                	mv	s2,a0
        assert(vma1 != NULL);
ffffffffc0203eca:	16050d63          	beqz	a0,ffffffffc0204044 <vmm_init+0x284>
        struct vma_struct *vma2 = find_vma(mm, i + 1);
ffffffffc0203ece:	00140593          	addi	a1,s0,1
ffffffffc0203ed2:	8526                	mv	a0,s1
ffffffffc0203ed4:	b79ff0ef          	jal	ra,ffffffffc0203a4c <find_vma>
ffffffffc0203ed8:	89aa                	mv	s3,a0
        assert(vma2 != NULL);
ffffffffc0203eda:	14050563          	beqz	a0,ffffffffc0204024 <vmm_init+0x264>
        struct vma_struct *vma3 = find_vma(mm, i + 2);
ffffffffc0203ede:	85d2                	mv	a1,s4
ffffffffc0203ee0:	8526                	mv	a0,s1
ffffffffc0203ee2:	b6bff0ef          	jal	ra,ffffffffc0203a4c <find_vma>
        assert(vma3 == NULL);
ffffffffc0203ee6:	16051f63          	bnez	a0,ffffffffc0204064 <vmm_init+0x2a4>
        struct vma_struct *vma4 = find_vma(mm, i + 3);
ffffffffc0203eea:	00340593          	addi	a1,s0,3
ffffffffc0203eee:	8526                	mv	a0,s1
ffffffffc0203ef0:	b5dff0ef          	jal	ra,ffffffffc0203a4c <find_vma>
        assert(vma4 == NULL);
ffffffffc0203ef4:	1a051863          	bnez	a0,ffffffffc02040a4 <vmm_init+0x2e4>
        struct vma_struct *vma5 = find_vma(mm, i + 4);
ffffffffc0203ef8:	00440593          	addi	a1,s0,4
ffffffffc0203efc:	8526                	mv	a0,s1
ffffffffc0203efe:	b4fff0ef          	jal	ra,ffffffffc0203a4c <find_vma>
        assert(vma5 == NULL);
ffffffffc0203f02:	18051163          	bnez	a0,ffffffffc0204084 <vmm_init+0x2c4>

        assert(vma1->vm_start == i && vma1->vm_end == i + 2);
ffffffffc0203f06:	00893783          	ld	a5,8(s2)
ffffffffc0203f0a:	0a879d63          	bne	a5,s0,ffffffffc0203fc4 <vmm_init+0x204>
ffffffffc0203f0e:	01093783          	ld	a5,16(s2)
ffffffffc0203f12:	0b479963          	bne	a5,s4,ffffffffc0203fc4 <vmm_init+0x204>
        assert(vma2->vm_start == i && vma2->vm_end == i + 2);
ffffffffc0203f16:	0089b783          	ld	a5,8(s3)
ffffffffc0203f1a:	0c879563          	bne	a5,s0,ffffffffc0203fe4 <vmm_init+0x224>
ffffffffc0203f1e:	0109b783          	ld	a5,16(s3)
ffffffffc0203f22:	0d479163          	bne	a5,s4,ffffffffc0203fe4 <vmm_init+0x224>
    for (i = 5; i <= 5 * step2; i += 5)
ffffffffc0203f26:	0415                	addi	s0,s0,5
ffffffffc0203f28:	0a15                	addi	s4,s4,5
ffffffffc0203f2a:	f9541be3          	bne	s0,s5,ffffffffc0203ec0 <vmm_init+0x100>
ffffffffc0203f2e:	4411                	li	s0,4
    }

    for (i = 4; i >= 0; i--)
ffffffffc0203f30:	597d                	li	s2,-1
    {
        struct vma_struct *vma_below_5 = find_vma(mm, i);
ffffffffc0203f32:	85a2                	mv	a1,s0
ffffffffc0203f34:	8526                	mv	a0,s1
ffffffffc0203f36:	b17ff0ef          	jal	ra,ffffffffc0203a4c <find_vma>
ffffffffc0203f3a:	0004059b          	sext.w	a1,s0
        if (vma_below_5 != NULL)
ffffffffc0203f3e:	c90d                	beqz	a0,ffffffffc0203f70 <vmm_init+0x1b0>
        {
            cprintf("vma_below_5: i %x, start %x, end %x\n", i, vma_below_5->vm_start, vma_below_5->vm_end);
ffffffffc0203f40:	6914                	ld	a3,16(a0)
ffffffffc0203f42:	6510                	ld	a2,8(a0)
ffffffffc0203f44:	00004517          	auipc	a0,0x4
ffffffffc0203f48:	94450513          	addi	a0,a0,-1724 # ffffffffc0207888 <default_pmm_manager+0xad0>
ffffffffc0203f4c:	a48fc0ef          	jal	ra,ffffffffc0200194 <cprintf>
        }
        assert(vma_below_5 == NULL);
ffffffffc0203f50:	00004697          	auipc	a3,0x4
ffffffffc0203f54:	96068693          	addi	a3,a3,-1696 # ffffffffc02078b0 <default_pmm_manager+0xaf8>
ffffffffc0203f58:	00003617          	auipc	a2,0x3
ffffffffc0203f5c:	ab060613          	addi	a2,a2,-1360 # ffffffffc0206a08 <commands+0x6b0>
ffffffffc0203f60:	19300593          	li	a1,403
ffffffffc0203f64:	00003517          	auipc	a0,0x3
ffffffffc0203f68:	71c50513          	addi	a0,a0,1820 # ffffffffc0207680 <default_pmm_manager+0x8c8>
ffffffffc0203f6c:	ce2fc0ef          	jal	ra,ffffffffc020044e <__panic>
    for (i = 4; i >= 0; i--)
ffffffffc0203f70:	147d                	addi	s0,s0,-1
ffffffffc0203f72:	fd2410e3          	bne	s0,s2,ffffffffc0203f32 <vmm_init+0x172>
    }

    mm_destroy(mm);
ffffffffc0203f76:	8526                	mv	a0,s1
ffffffffc0203f78:	be5ff0ef          	jal	ra,ffffffffc0203b5c <mm_destroy>

    cprintf("check_vma_struct() succeeded!\n");
ffffffffc0203f7c:	00004517          	auipc	a0,0x4
ffffffffc0203f80:	94c50513          	addi	a0,a0,-1716 # ffffffffc02078c8 <default_pmm_manager+0xb10>
ffffffffc0203f84:	a10fc0ef          	jal	ra,ffffffffc0200194 <cprintf>
}
ffffffffc0203f88:	7442                	ld	s0,48(sp)
ffffffffc0203f8a:	70e2                	ld	ra,56(sp)
ffffffffc0203f8c:	74a2                	ld	s1,40(sp)
ffffffffc0203f8e:	7902                	ld	s2,32(sp)
ffffffffc0203f90:	69e2                	ld	s3,24(sp)
ffffffffc0203f92:	6a42                	ld	s4,16(sp)
ffffffffc0203f94:	6aa2                	ld	s5,8(sp)
    cprintf("check_vmm() succeeded.\n");
ffffffffc0203f96:	00004517          	auipc	a0,0x4
ffffffffc0203f9a:	95250513          	addi	a0,a0,-1710 # ffffffffc02078e8 <default_pmm_manager+0xb30>
}
ffffffffc0203f9e:	6121                	addi	sp,sp,64
    cprintf("check_vmm() succeeded.\n");
ffffffffc0203fa0:	9f4fc06f          	j	ffffffffc0200194 <cprintf>
        assert(mmap->vm_start == i * 5 && mmap->vm_end == i * 5 + 2);
ffffffffc0203fa4:	00003697          	auipc	a3,0x3
ffffffffc0203fa8:	7fc68693          	addi	a3,a3,2044 # ffffffffc02077a0 <default_pmm_manager+0x9e8>
ffffffffc0203fac:	00003617          	auipc	a2,0x3
ffffffffc0203fb0:	a5c60613          	addi	a2,a2,-1444 # ffffffffc0206a08 <commands+0x6b0>
ffffffffc0203fb4:	17700593          	li	a1,375
ffffffffc0203fb8:	00003517          	auipc	a0,0x3
ffffffffc0203fbc:	6c850513          	addi	a0,a0,1736 # ffffffffc0207680 <default_pmm_manager+0x8c8>
ffffffffc0203fc0:	c8efc0ef          	jal	ra,ffffffffc020044e <__panic>
        assert(vma1->vm_start == i && vma1->vm_end == i + 2);
ffffffffc0203fc4:	00004697          	auipc	a3,0x4
ffffffffc0203fc8:	86468693          	addi	a3,a3,-1948 # ffffffffc0207828 <default_pmm_manager+0xa70>
ffffffffc0203fcc:	00003617          	auipc	a2,0x3
ffffffffc0203fd0:	a3c60613          	addi	a2,a2,-1476 # ffffffffc0206a08 <commands+0x6b0>
ffffffffc0203fd4:	18800593          	li	a1,392
ffffffffc0203fd8:	00003517          	auipc	a0,0x3
ffffffffc0203fdc:	6a850513          	addi	a0,a0,1704 # ffffffffc0207680 <default_pmm_manager+0x8c8>
ffffffffc0203fe0:	c6efc0ef          	jal	ra,ffffffffc020044e <__panic>
        assert(vma2->vm_start == i && vma2->vm_end == i + 2);
ffffffffc0203fe4:	00004697          	auipc	a3,0x4
ffffffffc0203fe8:	87468693          	addi	a3,a3,-1932 # ffffffffc0207858 <default_pmm_manager+0xaa0>
ffffffffc0203fec:	00003617          	auipc	a2,0x3
ffffffffc0203ff0:	a1c60613          	addi	a2,a2,-1508 # ffffffffc0206a08 <commands+0x6b0>
ffffffffc0203ff4:	18900593          	li	a1,393
ffffffffc0203ff8:	00003517          	auipc	a0,0x3
ffffffffc0203ffc:	68850513          	addi	a0,a0,1672 # ffffffffc0207680 <default_pmm_manager+0x8c8>
ffffffffc0204000:	c4efc0ef          	jal	ra,ffffffffc020044e <__panic>
        assert(le != &(mm->mmap_list));
ffffffffc0204004:	00003697          	auipc	a3,0x3
ffffffffc0204008:	78468693          	addi	a3,a3,1924 # ffffffffc0207788 <default_pmm_manager+0x9d0>
ffffffffc020400c:	00003617          	auipc	a2,0x3
ffffffffc0204010:	9fc60613          	addi	a2,a2,-1540 # ffffffffc0206a08 <commands+0x6b0>
ffffffffc0204014:	17500593          	li	a1,373
ffffffffc0204018:	00003517          	auipc	a0,0x3
ffffffffc020401c:	66850513          	addi	a0,a0,1640 # ffffffffc0207680 <default_pmm_manager+0x8c8>
ffffffffc0204020:	c2efc0ef          	jal	ra,ffffffffc020044e <__panic>
        assert(vma2 != NULL);
ffffffffc0204024:	00003697          	auipc	a3,0x3
ffffffffc0204028:	7c468693          	addi	a3,a3,1988 # ffffffffc02077e8 <default_pmm_manager+0xa30>
ffffffffc020402c:	00003617          	auipc	a2,0x3
ffffffffc0204030:	9dc60613          	addi	a2,a2,-1572 # ffffffffc0206a08 <commands+0x6b0>
ffffffffc0204034:	18000593          	li	a1,384
ffffffffc0204038:	00003517          	auipc	a0,0x3
ffffffffc020403c:	64850513          	addi	a0,a0,1608 # ffffffffc0207680 <default_pmm_manager+0x8c8>
ffffffffc0204040:	c0efc0ef          	jal	ra,ffffffffc020044e <__panic>
        assert(vma1 != NULL);
ffffffffc0204044:	00003697          	auipc	a3,0x3
ffffffffc0204048:	79468693          	addi	a3,a3,1940 # ffffffffc02077d8 <default_pmm_manager+0xa20>
ffffffffc020404c:	00003617          	auipc	a2,0x3
ffffffffc0204050:	9bc60613          	addi	a2,a2,-1604 # ffffffffc0206a08 <commands+0x6b0>
ffffffffc0204054:	17e00593          	li	a1,382
ffffffffc0204058:	00003517          	auipc	a0,0x3
ffffffffc020405c:	62850513          	addi	a0,a0,1576 # ffffffffc0207680 <default_pmm_manager+0x8c8>
ffffffffc0204060:	beefc0ef          	jal	ra,ffffffffc020044e <__panic>
        assert(vma3 == NULL);
ffffffffc0204064:	00003697          	auipc	a3,0x3
ffffffffc0204068:	79468693          	addi	a3,a3,1940 # ffffffffc02077f8 <default_pmm_manager+0xa40>
ffffffffc020406c:	00003617          	auipc	a2,0x3
ffffffffc0204070:	99c60613          	addi	a2,a2,-1636 # ffffffffc0206a08 <commands+0x6b0>
ffffffffc0204074:	18200593          	li	a1,386
ffffffffc0204078:	00003517          	auipc	a0,0x3
ffffffffc020407c:	60850513          	addi	a0,a0,1544 # ffffffffc0207680 <default_pmm_manager+0x8c8>
ffffffffc0204080:	bcefc0ef          	jal	ra,ffffffffc020044e <__panic>
        assert(vma5 == NULL);
ffffffffc0204084:	00003697          	auipc	a3,0x3
ffffffffc0204088:	79468693          	addi	a3,a3,1940 # ffffffffc0207818 <default_pmm_manager+0xa60>
ffffffffc020408c:	00003617          	auipc	a2,0x3
ffffffffc0204090:	97c60613          	addi	a2,a2,-1668 # ffffffffc0206a08 <commands+0x6b0>
ffffffffc0204094:	18600593          	li	a1,390
ffffffffc0204098:	00003517          	auipc	a0,0x3
ffffffffc020409c:	5e850513          	addi	a0,a0,1512 # ffffffffc0207680 <default_pmm_manager+0x8c8>
ffffffffc02040a0:	baefc0ef          	jal	ra,ffffffffc020044e <__panic>
        assert(vma4 == NULL);
ffffffffc02040a4:	00003697          	auipc	a3,0x3
ffffffffc02040a8:	76468693          	addi	a3,a3,1892 # ffffffffc0207808 <default_pmm_manager+0xa50>
ffffffffc02040ac:	00003617          	auipc	a2,0x3
ffffffffc02040b0:	95c60613          	addi	a2,a2,-1700 # ffffffffc0206a08 <commands+0x6b0>
ffffffffc02040b4:	18400593          	li	a1,388
ffffffffc02040b8:	00003517          	auipc	a0,0x3
ffffffffc02040bc:	5c850513          	addi	a0,a0,1480 # ffffffffc0207680 <default_pmm_manager+0x8c8>
ffffffffc02040c0:	b8efc0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(mm != NULL);
ffffffffc02040c4:	00003697          	auipc	a3,0x3
ffffffffc02040c8:	64468693          	addi	a3,a3,1604 # ffffffffc0207708 <default_pmm_manager+0x950>
ffffffffc02040cc:	00003617          	auipc	a2,0x3
ffffffffc02040d0:	93c60613          	addi	a2,a2,-1732 # ffffffffc0206a08 <commands+0x6b0>
ffffffffc02040d4:	15e00593          	li	a1,350
ffffffffc02040d8:	00003517          	auipc	a0,0x3
ffffffffc02040dc:	5a850513          	addi	a0,a0,1448 # ffffffffc0207680 <default_pmm_manager+0x8c8>
ffffffffc02040e0:	b6efc0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc02040e4 <user_mem_check>:
}
bool user_mem_check(struct mm_struct *mm, uintptr_t addr, size_t len, bool write)
{
ffffffffc02040e4:	7179                	addi	sp,sp,-48
ffffffffc02040e6:	f022                	sd	s0,32(sp)
ffffffffc02040e8:	f406                	sd	ra,40(sp)
ffffffffc02040ea:	ec26                	sd	s1,24(sp)
ffffffffc02040ec:	e84a                	sd	s2,16(sp)
ffffffffc02040ee:	e44e                	sd	s3,8(sp)
ffffffffc02040f0:	e052                	sd	s4,0(sp)
ffffffffc02040f2:	842e                	mv	s0,a1
    if (mm != NULL)
ffffffffc02040f4:	c135                	beqz	a0,ffffffffc0204158 <user_mem_check+0x74>
    {
        if (!USER_ACCESS(addr, addr + len))
ffffffffc02040f6:	002007b7          	lui	a5,0x200
ffffffffc02040fa:	04f5e663          	bltu	a1,a5,ffffffffc0204146 <user_mem_check+0x62>
ffffffffc02040fe:	00c584b3          	add	s1,a1,a2
ffffffffc0204102:	0495f263          	bgeu	a1,s1,ffffffffc0204146 <user_mem_check+0x62>
ffffffffc0204106:	4785                	li	a5,1
ffffffffc0204108:	07fe                	slli	a5,a5,0x1f
ffffffffc020410a:	0297ee63          	bltu	a5,s1,ffffffffc0204146 <user_mem_check+0x62>
ffffffffc020410e:	892a                	mv	s2,a0
ffffffffc0204110:	89b6                	mv	s3,a3
            {
                return 0;
            }
            if (write && (vma->vm_flags & VM_STACK))
            {
                if (start < vma->vm_start + PGSIZE)
ffffffffc0204112:	6a05                	lui	s4,0x1
ffffffffc0204114:	a821                	j	ffffffffc020412c <user_mem_check+0x48>
            if (!(vma->vm_flags & ((write) ? VM_WRITE : VM_READ)))
ffffffffc0204116:	0027f693          	andi	a3,a5,2
                if (start < vma->vm_start + PGSIZE)
ffffffffc020411a:	9752                	add	a4,a4,s4
            if (write && (vma->vm_flags & VM_STACK))
ffffffffc020411c:	8ba1                	andi	a5,a5,8
            if (!(vma->vm_flags & ((write) ? VM_WRITE : VM_READ)))
ffffffffc020411e:	c685                	beqz	a3,ffffffffc0204146 <user_mem_check+0x62>
            if (write && (vma->vm_flags & VM_STACK))
ffffffffc0204120:	c399                	beqz	a5,ffffffffc0204126 <user_mem_check+0x42>
                if (start < vma->vm_start + PGSIZE)
ffffffffc0204122:	02e46263          	bltu	s0,a4,ffffffffc0204146 <user_mem_check+0x62>
                { // check stack start & size
                    return 0;
                }
            }
            start = vma->vm_end;
ffffffffc0204126:	6900                	ld	s0,16(a0)
        while (start < end)
ffffffffc0204128:	04947663          	bgeu	s0,s1,ffffffffc0204174 <user_mem_check+0x90>
            if ((vma = find_vma(mm, start)) == NULL || start < vma->vm_start)
ffffffffc020412c:	85a2                	mv	a1,s0
ffffffffc020412e:	854a                	mv	a0,s2
ffffffffc0204130:	91dff0ef          	jal	ra,ffffffffc0203a4c <find_vma>
ffffffffc0204134:	c909                	beqz	a0,ffffffffc0204146 <user_mem_check+0x62>
ffffffffc0204136:	6518                	ld	a4,8(a0)
ffffffffc0204138:	00e46763          	bltu	s0,a4,ffffffffc0204146 <user_mem_check+0x62>
            if (!(vma->vm_flags & ((write) ? VM_WRITE : VM_READ)))
ffffffffc020413c:	4d1c                	lw	a5,24(a0)
ffffffffc020413e:	fc099ce3          	bnez	s3,ffffffffc0204116 <user_mem_check+0x32>
ffffffffc0204142:	8b85                	andi	a5,a5,1
ffffffffc0204144:	f3ed                	bnez	a5,ffffffffc0204126 <user_mem_check+0x42>
            return 0;
ffffffffc0204146:	4501                	li	a0,0
        }
        return 1;
    }
    return KERN_ACCESS(addr, addr + len);
}
ffffffffc0204148:	70a2                	ld	ra,40(sp)
ffffffffc020414a:	7402                	ld	s0,32(sp)
ffffffffc020414c:	64e2                	ld	s1,24(sp)
ffffffffc020414e:	6942                	ld	s2,16(sp)
ffffffffc0204150:	69a2                	ld	s3,8(sp)
ffffffffc0204152:	6a02                	ld	s4,0(sp)
ffffffffc0204154:	6145                	addi	sp,sp,48
ffffffffc0204156:	8082                	ret
    return KERN_ACCESS(addr, addr + len);
ffffffffc0204158:	c02007b7          	lui	a5,0xc0200
ffffffffc020415c:	4501                	li	a0,0
ffffffffc020415e:	fef5e5e3          	bltu	a1,a5,ffffffffc0204148 <user_mem_check+0x64>
ffffffffc0204162:	962e                	add	a2,a2,a1
ffffffffc0204164:	fec5f2e3          	bgeu	a1,a2,ffffffffc0204148 <user_mem_check+0x64>
ffffffffc0204168:	c8000537          	lui	a0,0xc8000
ffffffffc020416c:	0505                	addi	a0,a0,1
ffffffffc020416e:	00a63533          	sltu	a0,a2,a0
ffffffffc0204172:	bfd9                	j	ffffffffc0204148 <user_mem_check+0x64>
        return 1;
ffffffffc0204174:	4505                	li	a0,1
ffffffffc0204176:	bfc9                	j	ffffffffc0204148 <user_mem_check+0x64>

ffffffffc0204178 <cow_handle_fault_locked>:
    if (mm == NULL || mm->pgdir == NULL || addr < USERBASE || addr >= USERTOP)
ffffffffc0204178:	c52d                	beqz	a0,ffffffffc02041e2 <cow_handle_fault_locked+0x6a>
ffffffffc020417a:	6d1c                	ld	a5,24(a0)
{
ffffffffc020417c:	1101                	addi	sp,sp,-32
ffffffffc020417e:	e822                	sd	s0,16(sp)
ffffffffc0204180:	ec06                	sd	ra,24(sp)
ffffffffc0204182:	e426                	sd	s1,8(sp)
ffffffffc0204184:	842a                	mv	s0,a0
    if (mm == NULL || mm->pgdir == NULL || addr < USERBASE || addr >= USERTOP)
ffffffffc0204186:	cb85                	beqz	a5,ffffffffc02041b6 <cow_handle_fault_locked+0x3e>
ffffffffc0204188:	ffe007b7          	lui	a5,0xffe00
ffffffffc020418c:	97ae                	add	a5,a5,a1
ffffffffc020418e:	7fe00737          	lui	a4,0x7fe00
ffffffffc0204192:	84ae                	mv	s1,a1
ffffffffc0204194:	02e7f163          	bgeu	a5,a4,ffffffffc02041b6 <cow_handle_fault_locked+0x3e>
    assert(mm->mm_lock);
ffffffffc0204198:	7d1c                	ld	a5,56(a0)
ffffffffc020419a:	c785                	beqz	a5,ffffffffc02041c2 <cow_handle_fault_locked+0x4a>
    if (!user_mem_check(mm, addr, 1, 1)) return -E_INVAL;
ffffffffc020419c:	4685                	li	a3,1
ffffffffc020419e:	4605                	li	a2,1
ffffffffc02041a0:	f45ff0ef          	jal	ra,ffffffffc02040e4 <user_mem_check>
ffffffffc02041a4:	c909                	beqz	a0,ffffffffc02041b6 <cow_handle_fault_locked+0x3e>
    return cow_resolve(mm->pgdir, addr);
ffffffffc02041a6:	6c08                	ld	a0,24(s0)
}
ffffffffc02041a8:	6442                	ld	s0,16(sp)
ffffffffc02041aa:	60e2                	ld	ra,24(sp)
    return cow_resolve(mm->pgdir, addr);
ffffffffc02041ac:	85a6                	mv	a1,s1
}
ffffffffc02041ae:	64a2                	ld	s1,8(sp)
ffffffffc02041b0:	6105                	addi	sp,sp,32
    return cow_resolve(mm->pgdir, addr);
ffffffffc02041b2:	ea7fc06f          	j	ffffffffc0201058 <cow_resolve>
}
ffffffffc02041b6:	60e2                	ld	ra,24(sp)
ffffffffc02041b8:	6442                	ld	s0,16(sp)
ffffffffc02041ba:	64a2                	ld	s1,8(sp)
ffffffffc02041bc:	5575                	li	a0,-3
ffffffffc02041be:	6105                	addi	sp,sp,32
ffffffffc02041c0:	8082                	ret
    assert(mm->mm_lock);
ffffffffc02041c2:	00003697          	auipc	a3,0x3
ffffffffc02041c6:	74e68693          	addi	a3,a3,1870 # ffffffffc0207910 <default_pmm_manager+0xb58>
ffffffffc02041ca:	00003617          	auipc	a2,0x3
ffffffffc02041ce:	83e60613          	addi	a2,a2,-1986 # ffffffffc0206a08 <commands+0x6b0>
ffffffffc02041d2:	10600593          	li	a1,262
ffffffffc02041d6:	00003517          	auipc	a0,0x3
ffffffffc02041da:	4aa50513          	addi	a0,a0,1194 # ffffffffc0207680 <default_pmm_manager+0x8c8>
ffffffffc02041de:	a70fc0ef          	jal	ra,ffffffffc020044e <__panic>
}
ffffffffc02041e2:	5575                	li	a0,-3
ffffffffc02041e4:	8082                	ret

ffffffffc02041e6 <cow_handle_fault>:
    if (mm == NULL)
ffffffffc02041e6:	c929                	beqz	a0,ffffffffc0204238 <cow_handle_fault+0x52>
{
ffffffffc02041e8:	7179                	addi	sp,sp,-48
ffffffffc02041ea:	f022                	sd	s0,32(sp)
ffffffffc02041ec:	e84a                	sd	s2,16(sp)
ffffffffc02041ee:	e44e                	sd	s3,8(sp)
ffffffffc02041f0:	f406                	sd	ra,40(sp)
ffffffffc02041f2:	ec26                	sd	s1,24(sp)
ffffffffc02041f4:	892a                	mv	s2,a0
ffffffffc02041f6:	89ae                	mv	s3,a1
static inline void
lock_mm(struct mm_struct *mm)
{
    if (mm != NULL)
    {
        lock(&(mm->mm_lock));
ffffffffc02041f8:	03850413          	addi	s0,a0,56
 * test_and_set_bit - Atomically set a bit and return its old value
 * @nr:     the bit to set
 * @addr:   the address to count from
 * */
static inline bool test_and_set_bit(int nr, volatile void *addr) {
    return __test_and_op_bit(or, __NOP, nr, ((volatile unsigned long *)addr));
ffffffffc02041fc:	4785                	li	a5,1
ffffffffc02041fe:	40f437af          	amoor.d	a5,a5,(s0)
}

static inline void
lock(lock_t *lock)
{
    while (!try_lock(lock))
ffffffffc0204202:	8b85                	andi	a5,a5,1
ffffffffc0204204:	cb81                	beqz	a5,ffffffffc0204214 <cow_handle_fault+0x2e>
ffffffffc0204206:	4485                	li	s1,1
    {
        schedule();
ffffffffc0204208:	7a0010ef          	jal	ra,ffffffffc02059a8 <schedule>
ffffffffc020420c:	409437af          	amoor.d	a5,s1,(s0)
    while (!try_lock(lock))
ffffffffc0204210:	8b85                	andi	a5,a5,1
ffffffffc0204212:	fbfd                	bnez	a5,ffffffffc0204208 <cow_handle_fault+0x22>
    int ret = cow_handle_fault_locked(mm, addr);
ffffffffc0204214:	85ce                	mv	a1,s3
ffffffffc0204216:	854a                	mv	a0,s2
ffffffffc0204218:	f61ff0ef          	jal	ra,ffffffffc0204178 <cow_handle_fault_locked>
 * test_and_clear_bit - Atomically clear a bit and return its old value
 * @nr:     the bit to clear
 * @addr:   the address to count from
 * */
static inline bool test_and_clear_bit(int nr, volatile void *addr) {
    return __test_and_op_bit(and, __NOT, nr, ((volatile unsigned long *)addr));
ffffffffc020421c:	57f9                	li	a5,-2
ffffffffc020421e:	03890713          	addi	a4,s2,56
ffffffffc0204222:	60f737af          	amoand.d	a5,a5,(a4)
ffffffffc0204226:	8b85                	andi	a5,a5,1
}

static inline void
unlock(lock_t *lock)
{
    if (!test_and_clear_bit(0, lock))
ffffffffc0204228:	cb91                	beqz	a5,ffffffffc020423c <cow_handle_fault+0x56>
}
ffffffffc020422a:	70a2                	ld	ra,40(sp)
ffffffffc020422c:	7402                	ld	s0,32(sp)
ffffffffc020422e:	64e2                	ld	s1,24(sp)
ffffffffc0204230:	6942                	ld	s2,16(sp)
ffffffffc0204232:	69a2                	ld	s3,8(sp)
ffffffffc0204234:	6145                	addi	sp,sp,48
ffffffffc0204236:	8082                	ret
        return -E_INVAL;
ffffffffc0204238:	5575                	li	a0,-3
}
ffffffffc020423a:	8082                	ret
    {
        panic("Unlock failed.\n");
ffffffffc020423c:	00003617          	auipc	a2,0x3
ffffffffc0204240:	6e460613          	addi	a2,a2,1764 # ffffffffc0207920 <default_pmm_manager+0xb68>
ffffffffc0204244:	03f00593          	li	a1,63
ffffffffc0204248:	00003517          	auipc	a0,0x3
ffffffffc020424c:	6e850513          	addi	a0,a0,1768 # ffffffffc0207930 <default_pmm_manager+0xb78>
ffffffffc0204250:	9fefc0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc0204254 <copy_from_user>:
{
ffffffffc0204254:	1101                	addi	sp,sp,-32
ffffffffc0204256:	e822                	sd	s0,16(sp)
ffffffffc0204258:	e426                	sd	s1,8(sp)
ffffffffc020425a:	8432                	mv	s0,a2
ffffffffc020425c:	84b6                	mv	s1,a3
ffffffffc020425e:	e04a                	sd	s2,0(sp)
    if (!user_mem_check(mm, (uintptr_t)src, len, writable))
ffffffffc0204260:	86ba                	mv	a3,a4
{
ffffffffc0204262:	892e                	mv	s2,a1
    if (!user_mem_check(mm, (uintptr_t)src, len, writable))
ffffffffc0204264:	8626                	mv	a2,s1
ffffffffc0204266:	85a2                	mv	a1,s0
{
ffffffffc0204268:	ec06                	sd	ra,24(sp)
    if (!user_mem_check(mm, (uintptr_t)src, len, writable))
ffffffffc020426a:	e7bff0ef          	jal	ra,ffffffffc02040e4 <user_mem_check>
ffffffffc020426e:	c519                	beqz	a0,ffffffffc020427c <copy_from_user+0x28>
    memcpy(dst, src, len);
ffffffffc0204270:	8626                	mv	a2,s1
ffffffffc0204272:	85a2                	mv	a1,s0
ffffffffc0204274:	854a                	mv	a0,s2
ffffffffc0204276:	65f010ef          	jal	ra,ffffffffc02060d4 <memcpy>
    return 1;
ffffffffc020427a:	4505                	li	a0,1
}
ffffffffc020427c:	60e2                	ld	ra,24(sp)
ffffffffc020427e:	6442                	ld	s0,16(sp)
ffffffffc0204280:	64a2                	ld	s1,8(sp)
ffffffffc0204282:	6902                	ld	s2,0(sp)
ffffffffc0204284:	6105                	addi	sp,sp,32
ffffffffc0204286:	8082                	ret

ffffffffc0204288 <copy_to_user>:
{
ffffffffc0204288:	711d                	addi	sp,sp,-96
ffffffffc020428a:	f852                	sd	s4,48(sp)
ffffffffc020428c:	f456                	sd	s5,40(sp)
ffffffffc020428e:	e466                	sd	s9,8(sp)
ffffffffc0204290:	ec86                	sd	ra,88(sp)
ffffffffc0204292:	e8a2                	sd	s0,80(sp)
ffffffffc0204294:	e4a6                	sd	s1,72(sp)
ffffffffc0204296:	e0ca                	sd	s2,64(sp)
ffffffffc0204298:	fc4e                	sd	s3,56(sp)
ffffffffc020429a:	f05a                	sd	s6,32(sp)
ffffffffc020429c:	ec5e                	sd	s7,24(sp)
ffffffffc020429e:	e862                	sd	s8,16(sp)
ffffffffc02042a0:	e06a                	sd	s10,0(sp)
ffffffffc02042a2:	8aae                	mv	s5,a1
ffffffffc02042a4:	8cb2                	mv	s9,a2
ffffffffc02042a6:	8a36                	mv	s4,a3
    if (mm != NULL)
ffffffffc02042a8:	c545                	beqz	a0,ffffffffc0204350 <copy_to_user+0xc8>
        lock(&(mm->mm_lock));
ffffffffc02042aa:	892a                	mv	s2,a0
ffffffffc02042ac:	03850493          	addi	s1,a0,56
    return __test_and_op_bit(or, __NOP, nr, ((volatile unsigned long *)addr));
ffffffffc02042b0:	4785                	li	a5,1
ffffffffc02042b2:	40f4b7af          	amoor.d	a5,a5,(s1)
    while (!try_lock(lock))
ffffffffc02042b6:	8b85                	andi	a5,a5,1
ffffffffc02042b8:	cb81                	beqz	a5,ffffffffc02042c8 <copy_to_user+0x40>
ffffffffc02042ba:	4405                	li	s0,1
        schedule();
ffffffffc02042bc:	6ec010ef          	jal	ra,ffffffffc02059a8 <schedule>
ffffffffc02042c0:	4084b7af          	amoor.d	a5,s0,(s1)
    while (!try_lock(lock))
ffffffffc02042c4:	8b85                	andi	a5,a5,1
ffffffffc02042c6:	fbfd                	bnez	a5,ffffffffc02042bc <copy_to_user+0x34>
    bool ok = user_mem_check(mm, (uintptr_t)dst, len, 1);
ffffffffc02042c8:	4685                	li	a3,1
ffffffffc02042ca:	8652                	mv	a2,s4
ffffffffc02042cc:	85d6                	mv	a1,s5
ffffffffc02042ce:	854a                	mv	a0,s2
ffffffffc02042d0:	e15ff0ef          	jal	ra,ffffffffc02040e4 <user_mem_check>
ffffffffc02042d4:	89aa                	mv	s3,a0
    if (ok && mm != NULL)
ffffffffc02042d6:	c921                	beqz	a0,ffffffffc0204326 <copy_to_user+0x9e>
        for (uintptr_t addr = ROUNDDOWN((uintptr_t)dst, PGSIZE);
ffffffffc02042d8:	7d7d                	lui	s10,0xfffff
        uintptr_t end = (uintptr_t)dst + len;
ffffffffc02042da:	014a8b33          	add	s6,s5,s4
        for (uintptr_t addr = ROUNDDOWN((uintptr_t)dst, PGSIZE);
ffffffffc02042de:	01aafd33          	and	s10,s5,s10
ffffffffc02042e2:	096d7363          	bgeu	s10,s6,ffffffffc0204368 <copy_to_user+0xe0>
            if (pte == NULL || (*pte & (PTE_V | PTE_U | PTE_R)) !=
ffffffffc02042e6:	4bcd                	li	s7,19
             addr < end; addr += PGSIZE)
ffffffffc02042e8:	6c05                	lui	s8,0x1
ffffffffc02042ea:	a031                	j	ffffffffc02042f6 <copy_to_user+0x6e>
            if (!(*pte & PTE_W))
ffffffffc02042ec:	8b91                	andi	a5,a5,4
ffffffffc02042ee:	cf85                	beqz	a5,ffffffffc0204326 <copy_to_user+0x9e>
             addr < end; addr += PGSIZE)
ffffffffc02042f0:	9d62                	add	s10,s10,s8
        for (uintptr_t addr = ROUNDDOWN((uintptr_t)dst, PGSIZE);
ffffffffc02042f2:	076d7b63          	bgeu	s10,s6,ffffffffc0204368 <copy_to_user+0xe0>
            pte_t *pte = get_pte(mm->pgdir, addr, 0);
ffffffffc02042f6:	01893503          	ld	a0,24(s2)
ffffffffc02042fa:	4601                	li	a2,0
ffffffffc02042fc:	85ea                	mv	a1,s10
ffffffffc02042fe:	fd1fd0ef          	jal	ra,ffffffffc02022ce <get_pte>
ffffffffc0204302:	842a                	mv	s0,a0
            if (pte == NULL || (*pte & (PTE_V | PTE_U | PTE_R)) !=
ffffffffc0204304:	c10d                	beqz	a0,ffffffffc0204326 <copy_to_user+0x9e>
ffffffffc0204306:	611c                	ld	a5,0(a0)
ffffffffc0204308:	0137f713          	andi	a4,a5,19
ffffffffc020430c:	01771d63          	bne	a4,s7,ffffffffc0204326 <copy_to_user+0x9e>
            if ((*pte & PTE_COW) && cow_resolve(mm->pgdir, addr) != 0)
ffffffffc0204310:	1007f713          	andi	a4,a5,256
ffffffffc0204314:	df61                	beqz	a4,ffffffffc02042ec <copy_to_user+0x64>
ffffffffc0204316:	01893503          	ld	a0,24(s2)
ffffffffc020431a:	85ea                	mv	a1,s10
ffffffffc020431c:	d3dfc0ef          	jal	ra,ffffffffc0201058 <cow_resolve>
ffffffffc0204320:	e119                	bnez	a0,ffffffffc0204326 <copy_to_user+0x9e>
            if (!(*pte & PTE_W))
ffffffffc0204322:	601c                	ld	a5,0(s0)
ffffffffc0204324:	b7e1                	j	ffffffffc02042ec <copy_to_user+0x64>
{
ffffffffc0204326:	4981                	li	s3,0
    return __test_and_op_bit(and, __NOT, nr, ((volatile unsigned long *)addr));
ffffffffc0204328:	57f9                	li	a5,-2
ffffffffc020432a:	60f4b7af          	amoand.d	a5,a5,(s1)
ffffffffc020432e:	8b85                	andi	a5,a5,1
    if (!test_and_clear_bit(0, lock))
ffffffffc0204330:	c3b1                	beqz	a5,ffffffffc0204374 <copy_to_user+0xec>
}
ffffffffc0204332:	60e6                	ld	ra,88(sp)
ffffffffc0204334:	6446                	ld	s0,80(sp)
ffffffffc0204336:	64a6                	ld	s1,72(sp)
ffffffffc0204338:	6906                	ld	s2,64(sp)
ffffffffc020433a:	7a42                	ld	s4,48(sp)
ffffffffc020433c:	7aa2                	ld	s5,40(sp)
ffffffffc020433e:	7b02                	ld	s6,32(sp)
ffffffffc0204340:	6be2                	ld	s7,24(sp)
ffffffffc0204342:	6c42                	ld	s8,16(sp)
ffffffffc0204344:	6ca2                	ld	s9,8(sp)
ffffffffc0204346:	6d02                	ld	s10,0(sp)
ffffffffc0204348:	854e                	mv	a0,s3
ffffffffc020434a:	79e2                	ld	s3,56(sp)
ffffffffc020434c:	6125                	addi	sp,sp,96
ffffffffc020434e:	8082                	ret
    bool ok = user_mem_check(mm, (uintptr_t)dst, len, 1);
ffffffffc0204350:	4685                	li	a3,1
ffffffffc0204352:	8652                	mv	a2,s4
ffffffffc0204354:	d91ff0ef          	jal	ra,ffffffffc02040e4 <user_mem_check>
ffffffffc0204358:	89aa                	mv	s3,a0
    if (ok && mm != NULL)
ffffffffc020435a:	dd61                	beqz	a0,ffffffffc0204332 <copy_to_user+0xaa>
    if (ok) memcpy(dst, src, len);
ffffffffc020435c:	8652                	mv	a2,s4
ffffffffc020435e:	85e6                	mv	a1,s9
ffffffffc0204360:	8556                	mv	a0,s5
ffffffffc0204362:	573010ef          	jal	ra,ffffffffc02060d4 <memcpy>
}

static inline void
unlock_mm(struct mm_struct *mm)
{
    if (mm != NULL)
ffffffffc0204366:	b7f1                	j	ffffffffc0204332 <copy_to_user+0xaa>
ffffffffc0204368:	8652                	mv	a2,s4
ffffffffc020436a:	85e6                	mv	a1,s9
ffffffffc020436c:	8556                	mv	a0,s5
ffffffffc020436e:	567010ef          	jal	ra,ffffffffc02060d4 <memcpy>
ffffffffc0204372:	bf5d                	j	ffffffffc0204328 <copy_to_user+0xa0>
        panic("Unlock failed.\n");
ffffffffc0204374:	00003617          	auipc	a2,0x3
ffffffffc0204378:	5ac60613          	addi	a2,a2,1452 # ffffffffc0207920 <default_pmm_manager+0xb68>
ffffffffc020437c:	03f00593          	li	a1,63
ffffffffc0204380:	00003517          	auipc	a0,0x3
ffffffffc0204384:	5b050513          	addi	a0,a0,1456 # ffffffffc0207930 <default_pmm_manager+0xb78>
ffffffffc0204388:	8c6fc0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc020438c <kernel_thread_entry>:
.text
.globl kernel_thread_entry
kernel_thread_entry:        # void kernel_thread(void)
	move a0, s1
ffffffffc020438c:	8526                	mv	a0,s1
	jalr s0
ffffffffc020438e:	9402                	jalr	s0

	jal do_exit
ffffffffc0204390:	54c000ef          	jal	ra,ffffffffc02048dc <do_exit>

ffffffffc0204394 <alloc_proc>:


//lab5 function2 2510943 - member B integration
static struct proc_struct *
alloc_proc(void)
{
ffffffffc0204394:	1141                	addi	sp,sp,-16
    struct proc_struct *proc = kmalloc(sizeof(struct proc_struct));
ffffffffc0204396:	10800513          	li	a0,264
{
ffffffffc020439a:	e022                	sd	s0,0(sp)
ffffffffc020439c:	e406                	sd	ra,8(sp)
    struct proc_struct *proc = kmalloc(sizeof(struct proc_struct));
ffffffffc020439e:	babfd0ef          	jal	ra,ffffffffc0201f48 <kmalloc>
ffffffffc02043a2:	842a                	mv	s0,a0
    if (proc == NULL) {
ffffffffc02043a4:	c515                	beqz	a0,ffffffffc02043d0 <alloc_proc+0x3c>
        return NULL;
    }

    memset(proc, 0, sizeof(struct proc_struct));
ffffffffc02043a6:	10800613          	li	a2,264
ffffffffc02043aa:	4581                	li	a1,0
ffffffffc02043ac:	517010ef          	jal	ra,ffffffffc02060c2 <memset>
    proc->state = PROC_UNINIT;
ffffffffc02043b0:	57fd                	li	a5,-1
ffffffffc02043b2:	1782                	slli	a5,a5,0x20
ffffffffc02043b4:	e01c                	sd	a5,0(s0)
    proc->pid = -1;
    proc->pgdir = boot_pgdir_pa;
    list_init(&(proc->list_link));
ffffffffc02043b6:	0c840713          	addi	a4,s0,200
    list_init(&(proc->hash_link));
ffffffffc02043ba:	0d840793          	addi	a5,s0,216
    proc->pgdir = boot_pgdir_pa;
ffffffffc02043be:	000ae697          	auipc	a3,0xae
ffffffffc02043c2:	2aa6b683          	ld	a3,682(a3) # ffffffffc02b2668 <boot_pgdir_pa>
ffffffffc02043c6:	f454                	sd	a3,168(s0)
 * list_init - initialize a new entry
 * @elm:        new entry to be initialized
 * */
static inline void
list_init(list_entry_t *elm) {
    elm->prev = elm->next = elm;
ffffffffc02043c8:	e878                	sd	a4,208(s0)
ffffffffc02043ca:	e478                	sd	a4,200(s0)
ffffffffc02043cc:	f07c                	sd	a5,224(s0)
ffffffffc02043ce:	ec7c                	sd	a5,216(s0)
    return proc;
}
ffffffffc02043d0:	60a2                	ld	ra,8(sp)
ffffffffc02043d2:	8522                	mv	a0,s0
ffffffffc02043d4:	6402                	ld	s0,0(sp)
ffffffffc02043d6:	0141                	addi	sp,sp,16
ffffffffc02043d8:	8082                	ret

ffffffffc02043da <forkret>:
    forkrets(current->tf);
ffffffffc02043da:	000ae797          	auipc	a5,0xae
ffffffffc02043de:	2be7b783          	ld	a5,702(a5) # ffffffffc02b2698 <current>
ffffffffc02043e2:	73c8                	ld	a0,160(a5)
ffffffffc02043e4:	b1bfc06f          	j	ffffffffc0200efe <forkrets>

ffffffffc02043e8 <put_pgdir>:
    return pa2page(PADDR(kva));
ffffffffc02043e8:	6d14                	ld	a3,24(a0)
{
ffffffffc02043ea:	1141                	addi	sp,sp,-16
ffffffffc02043ec:	e406                	sd	ra,8(sp)
ffffffffc02043ee:	c02007b7          	lui	a5,0xc0200
ffffffffc02043f2:	02f6ee63          	bltu	a3,a5,ffffffffc020442e <put_pgdir+0x46>
ffffffffc02043f6:	000ae517          	auipc	a0,0xae
ffffffffc02043fa:	29a53503          	ld	a0,666(a0) # ffffffffc02b2690 <va_pa_offset>
ffffffffc02043fe:	8e89                	sub	a3,a3,a0
    if (PPN(pa) >= npage)
ffffffffc0204400:	82b1                	srli	a3,a3,0xc
ffffffffc0204402:	000ae797          	auipc	a5,0xae
ffffffffc0204406:	2767b783          	ld	a5,630(a5) # ffffffffc02b2678 <npage>
ffffffffc020440a:	02f6fe63          	bgeu	a3,a5,ffffffffc0204446 <put_pgdir+0x5e>
    return &pages[PPN(pa) - nbase];
ffffffffc020440e:	00004517          	auipc	a0,0x4
ffffffffc0204412:	dc253503          	ld	a0,-574(a0) # ffffffffc02081d0 <nbase>
}
ffffffffc0204416:	60a2                	ld	ra,8(sp)
ffffffffc0204418:	8e89                	sub	a3,a3,a0
ffffffffc020441a:	069a                	slli	a3,a3,0x6
    free_page(kva2page(mm->pgdir));
ffffffffc020441c:	000ae517          	auipc	a0,0xae
ffffffffc0204420:	26453503          	ld	a0,612(a0) # ffffffffc02b2680 <pages>
ffffffffc0204424:	4585                	li	a1,1
ffffffffc0204426:	9536                	add	a0,a0,a3
}
ffffffffc0204428:	0141                	addi	sp,sp,16
    free_page(kva2page(mm->pgdir));
ffffffffc020442a:	e2bfd06f          	j	ffffffffc0202254 <free_pages>
    return pa2page(PADDR(kva));
ffffffffc020442e:	00003617          	auipc	a2,0x3
ffffffffc0204432:	a3260613          	addi	a2,a2,-1486 # ffffffffc0206e60 <default_pmm_manager+0xa8>
ffffffffc0204436:	07700593          	li	a1,119
ffffffffc020443a:	00002517          	auipc	a0,0x2
ffffffffc020443e:	56650513          	addi	a0,a0,1382 # ffffffffc02069a0 <commands+0x648>
ffffffffc0204442:	80cfc0ef          	jal	ra,ffffffffc020044e <__panic>
        panic("pa2page called with invalid pa");
ffffffffc0204446:	00002617          	auipc	a2,0x2
ffffffffc020444a:	56a60613          	addi	a2,a2,1386 # ffffffffc02069b0 <commands+0x658>
ffffffffc020444e:	06900593          	li	a1,105
ffffffffc0204452:	00002517          	auipc	a0,0x2
ffffffffc0204456:	54e50513          	addi	a0,a0,1358 # ffffffffc02069a0 <commands+0x648>
ffffffffc020445a:	ff5fb0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc020445e <do_fork>:
{
ffffffffc020445e:	7119                	addi	sp,sp,-128
ffffffffc0204460:	ecce                	sd	s3,88(sp)
    if (nr_process >= MAX_PROCESS)
ffffffffc0204462:	000ae997          	auipc	s3,0xae
ffffffffc0204466:	24e98993          	addi	s3,s3,590 # ffffffffc02b26b0 <nr_process>
ffffffffc020446a:	0009a703          	lw	a4,0(s3)
{
ffffffffc020446e:	fc86                	sd	ra,120(sp)
ffffffffc0204470:	f8a2                	sd	s0,112(sp)
ffffffffc0204472:	f4a6                	sd	s1,104(sp)
ffffffffc0204474:	f0ca                	sd	s2,96(sp)
ffffffffc0204476:	e8d2                	sd	s4,80(sp)
ffffffffc0204478:	e4d6                	sd	s5,72(sp)
ffffffffc020447a:	e0da                	sd	s6,64(sp)
ffffffffc020447c:	fc5e                	sd	s7,56(sp)
ffffffffc020447e:	f862                	sd	s8,48(sp)
ffffffffc0204480:	f466                	sd	s9,40(sp)
ffffffffc0204482:	f06a                	sd	s10,32(sp)
ffffffffc0204484:	ec6e                	sd	s11,24(sp)
    if (nr_process >= MAX_PROCESS)
ffffffffc0204486:	6785                	lui	a5,0x1
ffffffffc0204488:	38f75a63          	bge	a4,a5,ffffffffc020481c <do_fork+0x3be>
ffffffffc020448c:	842a                	mv	s0,a0
ffffffffc020448e:	892e                	mv	s2,a1
ffffffffc0204490:	84b2                	mv	s1,a2
    if ((proc = alloc_proc()) == NULL)
ffffffffc0204492:	f03ff0ef          	jal	ra,ffffffffc0204394 <alloc_proc>
ffffffffc0204496:	8aaa                	mv	s5,a0
ffffffffc0204498:	38050963          	beqz	a0,ffffffffc020482a <do_fork+0x3cc>
    proc->parent = current;
ffffffffc020449c:	000aeb97          	auipc	s7,0xae
ffffffffc02044a0:	1fcb8b93          	addi	s7,s7,508 # ffffffffc02b2698 <current>
ffffffffc02044a4:	000bb783          	ld	a5,0(s7)
    assert(current->wait_state == 0);
ffffffffc02044a8:	0ec7a703          	lw	a4,236(a5) # 10ec <_binary_obj___user_faultread_out_size-0x921c>
    proc->parent = current;
ffffffffc02044ac:	f11c                	sd	a5,32(a0)
    assert(current->wait_state == 0);
ffffffffc02044ae:	3a071663          	bnez	a4,ffffffffc020485a <do_fork+0x3fc>
    struct Page *page = alloc_pages(KSTACKPAGE);
ffffffffc02044b2:	4509                	li	a0,2
ffffffffc02044b4:	d63fd0ef          	jal	ra,ffffffffc0202216 <alloc_pages>
    if (page != NULL)
ffffffffc02044b8:	34050b63          	beqz	a0,ffffffffc020480e <do_fork+0x3b0>
    return page - pages + nbase;
ffffffffc02044bc:	000aec17          	auipc	s8,0xae
ffffffffc02044c0:	1c4c0c13          	addi	s8,s8,452 # ffffffffc02b2680 <pages>
ffffffffc02044c4:	000c3683          	ld	a3,0(s8)
ffffffffc02044c8:	00004a17          	auipc	s4,0x4
ffffffffc02044cc:	d08a0a13          	addi	s4,s4,-760 # ffffffffc02081d0 <nbase>
ffffffffc02044d0:	000a3703          	ld	a4,0(s4)
ffffffffc02044d4:	40d506b3          	sub	a3,a0,a3
    return KADDR(page2pa(page));
ffffffffc02044d8:	000aec97          	auipc	s9,0xae
ffffffffc02044dc:	1a0c8c93          	addi	s9,s9,416 # ffffffffc02b2678 <npage>
    return page - pages + nbase;
ffffffffc02044e0:	8699                	srai	a3,a3,0x6
    return KADDR(page2pa(page));
ffffffffc02044e2:	5b7d                	li	s6,-1
ffffffffc02044e4:	000cb783          	ld	a5,0(s9)
    return page - pages + nbase;
ffffffffc02044e8:	96ba                	add	a3,a3,a4
    return KADDR(page2pa(page));
ffffffffc02044ea:	00cb5b13          	srli	s6,s6,0xc
ffffffffc02044ee:	0166f633          	and	a2,a3,s6
    return page2ppn(page) << PGSHIFT;
ffffffffc02044f2:	06b2                	slli	a3,a3,0xc
    return KADDR(page2pa(page));
ffffffffc02044f4:	34f67763          	bgeu	a2,a5,ffffffffc0204842 <do_fork+0x3e4>
    struct mm_struct *mm, *oldmm = current->mm;
ffffffffc02044f8:	000bb603          	ld	a2,0(s7)
ffffffffc02044fc:	000aed97          	auipc	s11,0xae
ffffffffc0204500:	194d8d93          	addi	s11,s11,404 # ffffffffc02b2690 <va_pa_offset>
ffffffffc0204504:	000db783          	ld	a5,0(s11)
ffffffffc0204508:	02863d03          	ld	s10,40(a2)
ffffffffc020450c:	96be                	add	a3,a3,a5
        proc->kstack = (uintptr_t)page2kva(page);
ffffffffc020450e:	00dab823          	sd	a3,16(s5)
    if (oldmm == NULL)
ffffffffc0204512:	2a0d0d63          	beqz	s10,ffffffffc02047cc <do_fork+0x36e>
    if (clone_flags & CLONE_VM)
ffffffffc0204516:	10047413          	andi	s0,s0,256
ffffffffc020451a:	14040f63          	beqz	s0,ffffffffc0204678 <do_fork+0x21a>
}

static inline int
mm_count_inc(struct mm_struct *mm)
{
    mm->mm_count += 1;
ffffffffc020451e:	030d2703          	lw	a4,48(s10) # fffffffffffff030 <end+0x3fd4c97c>
    proc->pgdir = PADDR(mm->pgdir);
ffffffffc0204522:	018d3783          	ld	a5,24(s10)
ffffffffc0204526:	c02006b7          	lui	a3,0xc0200
ffffffffc020452a:	2705                	addiw	a4,a4,1
ffffffffc020452c:	02ed2823          	sw	a4,48(s10)
    proc->mm = mm;
ffffffffc0204530:	03aab423          	sd	s10,40(s5)
    proc->pgdir = PADDR(mm->pgdir);
ffffffffc0204534:	34d7e363          	bltu	a5,a3,ffffffffc020487a <do_fork+0x41c>
ffffffffc0204538:	000db703          	ld	a4,0(s11)
}

static void
copy_thread(struct proc_struct *proc, uintptr_t esp, struct trapframe *tf)
{
    proc->tf = (struct trapframe *)(proc->kstack + KSTACKSIZE) - 1;
ffffffffc020453c:	010ab683          	ld	a3,16(s5)
    proc->pgdir = PADDR(mm->pgdir);
ffffffffc0204540:	8f99                	sub	a5,a5,a4
ffffffffc0204542:	0afab423          	sd	a5,168(s5)
    proc->tf = (struct trapframe *)(proc->kstack + KSTACKSIZE) - 1;
ffffffffc0204546:	6789                	lui	a5,0x2
ffffffffc0204548:	ee078793          	addi	a5,a5,-288 # 1ee0 <_binary_obj___user_faultread_out_size-0x8428>
ffffffffc020454c:	96be                	add	a3,a3,a5
ffffffffc020454e:	0adab023          	sd	a3,160(s5)
    *(proc->tf) = *tf;
ffffffffc0204552:	87a6                	mv	a5,s1
ffffffffc0204554:	8736                	mv	a4,a3
ffffffffc0204556:	12048893          	addi	a7,s1,288
ffffffffc020455a:	0007b803          	ld	a6,0(a5)
ffffffffc020455e:	6788                	ld	a0,8(a5)
ffffffffc0204560:	6b8c                	ld	a1,16(a5)
ffffffffc0204562:	6f90                	ld	a2,24(a5)
ffffffffc0204564:	01073023          	sd	a6,0(a4) # 7fe00000 <_binary_obj___user_exit_out_size+0x7fdf4768>
ffffffffc0204568:	e708                	sd	a0,8(a4)
ffffffffc020456a:	eb0c                	sd	a1,16(a4)
ffffffffc020456c:	ef10                	sd	a2,24(a4)
ffffffffc020456e:	02078793          	addi	a5,a5,32
ffffffffc0204572:	02070713          	addi	a4,a4,32
ffffffffc0204576:	ff1792e3          	bne	a5,a7,ffffffffc020455a <do_fork+0xfc>
    proc->tf->gpr.a0 = 0;
ffffffffc020457a:	0406b823          	sd	zero,80(a3) # ffffffffc0200050 <kern_init+0x6>

    if (esp != 0)
ffffffffc020457e:	18091963          	bnez	s2,ffffffffc0204710 <do_fork+0x2b2>
    {
        // An explicit stack was requested.
        proc->tf->gpr.sp = esp;
    }
    else if (tf->status & SSTATUS_SPP)
ffffffffc0204582:	1004b783          	ld	a5,256(s1)
ffffffffc0204586:	1007f793          	andi	a5,a5,256
ffffffffc020458a:	c391                	beqz	a5,ffffffffc020458e <do_fork+0x130>
    {
        // A new kernel thread: reserve the whole trapframe at the top of the
        // kernel stack and let its C calls use the space below the frame.
        proc->tf->gpr.sp = (uintptr_t)proc->tf;
ffffffffc020458c:	ea94                	sd	a3,16(a3)
    }
    // Otherwise this is a user fork: keep the copied user sp so that the
    // child resumes on its duplicated user stack.

    proc->context.ra = (uintptr_t)forkret;
ffffffffc020458e:	00000797          	auipc	a5,0x0
ffffffffc0204592:	e4c78793          	addi	a5,a5,-436 # ffffffffc02043da <forkret>
ffffffffc0204596:	02fab823          	sd	a5,48(s5)
    proc->context.sp = (uintptr_t)(proc->tf);
ffffffffc020459a:	02dabc23          	sd	a3,56(s5)
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc020459e:	100027f3          	csrr	a5,sstatus
ffffffffc02045a2:	8b89                	andi	a5,a5,2
ffffffffc02045a4:	1c079563          	bnez	a5,ffffffffc020476e <do_fork+0x310>
        if (nr_process >= MAX_PROCESS)
ffffffffc02045a8:	0009a703          	lw	a4,0(s3)
ffffffffc02045ac:	6785                	lui	a5,0x1
    return 0;
ffffffffc02045ae:	4481                	li	s1,0
ffffffffc02045b0:	1cf75963          	bge	a4,a5,ffffffffc0204782 <do_fork+0x324>
    if (++last_pid >= MAX_PID)
ffffffffc02045b4:	000aa817          	auipc	a6,0xaa
ffffffffc02045b8:	c4480813          	addi	a6,a6,-956 # ffffffffc02ae1f8 <last_pid.1>
ffffffffc02045bc:	00082783          	lw	a5,0(a6)
ffffffffc02045c0:	6709                	lui	a4,0x2
ffffffffc02045c2:	0017851b          	addiw	a0,a5,1
ffffffffc02045c6:	00a82023          	sw	a0,0(a6)
ffffffffc02045ca:	14e55663          	bge	a0,a4,ffffffffc0204716 <do_fork+0x2b8>
    if (last_pid >= next_safe)
ffffffffc02045ce:	000aa317          	auipc	t1,0xaa
ffffffffc02045d2:	c2e30313          	addi	t1,t1,-978 # ffffffffc02ae1fc <next_safe.0>
ffffffffc02045d6:	00032783          	lw	a5,0(t1)
ffffffffc02045da:	000ae417          	auipc	s0,0xae
ffffffffc02045de:	04e40413          	addi	s0,s0,78 # ffffffffc02b2628 <proc_list>
ffffffffc02045e2:	14f55263          	bge	a0,a5,ffffffffc0204726 <do_fork+0x2c8>
        proc->pid = get_pid();
ffffffffc02045e6:	00aaa223          	sw	a0,4(s5)
    list_add(hash_list + pid_hashfn(proc->pid), &(proc->hash_link));
ffffffffc02045ea:	45a9                	li	a1,10
ffffffffc02045ec:	2501                	sext.w	a0,a0
ffffffffc02045ee:	62e010ef          	jal	ra,ffffffffc0205c1c <hash32>
ffffffffc02045f2:	02051793          	slli	a5,a0,0x20
ffffffffc02045f6:	01c7d513          	srli	a0,a5,0x1c
ffffffffc02045fa:	000aa797          	auipc	a5,0xaa
ffffffffc02045fe:	01e78793          	addi	a5,a5,30 # ffffffffc02ae618 <hash_list>
ffffffffc0204602:	953e                	add	a0,a0,a5
 * Insert the new element @elm *after* the element @listelm which
 * is already in the list.
 * */
static inline void
list_add_after(list_entry_t *listelm, list_entry_t *elm) {
    __list_add(elm, listelm, listelm->next);
ffffffffc0204604:	650c                	ld	a1,8(a0)
    if ((proc->optr = proc->parent->cptr) != NULL)
ffffffffc0204606:	020ab683          	ld	a3,32(s5)
    list_add(hash_list + pid_hashfn(proc->pid), &(proc->hash_link));
ffffffffc020460a:	0d8a8793          	addi	a5,s5,216
 * This is only for internal list manipulation where we know
 * the prev/next entries already!
 * */
static inline void
__list_add(list_entry_t *elm, list_entry_t *prev, list_entry_t *next) {
    prev->next = next->prev = elm;
ffffffffc020460e:	e19c                	sd	a5,0(a1)
    __list_add(elm, listelm, listelm->next);
ffffffffc0204610:	6410                	ld	a2,8(s0)
    prev->next = next->prev = elm;
ffffffffc0204612:	e51c                	sd	a5,8(a0)
    if ((proc->optr = proc->parent->cptr) != NULL)
ffffffffc0204614:	7af8                	ld	a4,240(a3)
    list_add(&proc_list, &(proc->list_link));
ffffffffc0204616:	0c8a8793          	addi	a5,s5,200
    elm->next = next;
ffffffffc020461a:	0ebab023          	sd	a1,224(s5)
    elm->prev = prev;
ffffffffc020461e:	0caabc23          	sd	a0,216(s5)
    prev->next = next->prev = elm;
ffffffffc0204622:	e21c                	sd	a5,0(a2)
ffffffffc0204624:	e41c                	sd	a5,8(s0)
    elm->next = next;
ffffffffc0204626:	0ccab823          	sd	a2,208(s5)
    elm->prev = prev;
ffffffffc020462a:	0c8ab423          	sd	s0,200(s5)
    proc->yptr = NULL;
ffffffffc020462e:	0e0abc23          	sd	zero,248(s5)
    if ((proc->optr = proc->parent->cptr) != NULL)
ffffffffc0204632:	10eab023          	sd	a4,256(s5)
ffffffffc0204636:	c319                	beqz	a4,ffffffffc020463c <do_fork+0x1de>
        proc->optr->yptr = proc;
ffffffffc0204638:	0f573c23          	sd	s5,248(a4) # 20f8 <_binary_obj___user_faultread_out_size-0x8210>
    nr_process++;
ffffffffc020463c:	0009a783          	lw	a5,0(s3)
    proc->parent->cptr = proc;
ffffffffc0204640:	0f56b823          	sd	s5,240(a3)
        ret = proc->pid;
ffffffffc0204644:	004aa403          	lw	s0,4(s5)
    nr_process++;
ffffffffc0204648:	2785                	addiw	a5,a5,1
ffffffffc020464a:	00f9a023          	sw	a5,0(s3)
    if (flag)
ffffffffc020464e:	1a049d63          	bnez	s1,ffffffffc0204808 <do_fork+0x3aa>
    wakeup_proc(proc);
ffffffffc0204652:	8556                	mv	a0,s5
ffffffffc0204654:	2d4010ef          	jal	ra,ffffffffc0205928 <wakeup_proc>
}
ffffffffc0204658:	70e6                	ld	ra,120(sp)
ffffffffc020465a:	8522                	mv	a0,s0
ffffffffc020465c:	7446                	ld	s0,112(sp)
ffffffffc020465e:	74a6                	ld	s1,104(sp)
ffffffffc0204660:	7906                	ld	s2,96(sp)
ffffffffc0204662:	69e6                	ld	s3,88(sp)
ffffffffc0204664:	6a46                	ld	s4,80(sp)
ffffffffc0204666:	6aa6                	ld	s5,72(sp)
ffffffffc0204668:	6b06                	ld	s6,64(sp)
ffffffffc020466a:	7be2                	ld	s7,56(sp)
ffffffffc020466c:	7c42                	ld	s8,48(sp)
ffffffffc020466e:	7ca2                	ld	s9,40(sp)
ffffffffc0204670:	7d02                	ld	s10,32(sp)
ffffffffc0204672:	6de2                	ld	s11,24(sp)
ffffffffc0204674:	6109                	addi	sp,sp,128
ffffffffc0204676:	8082                	ret
ffffffffc0204678:	e43a                	sd	a4,8(sp)
        if ((mm = mm_create()) == NULL)
ffffffffc020467a:	ba2ff0ef          	jal	ra,ffffffffc0203a1c <mm_create>
ffffffffc020467e:	8baa                	mv	s7,a0
ffffffffc0204680:	1a050f63          	beqz	a0,ffffffffc020483e <do_fork+0x3e0>
    if ((page = alloc_page()) == NULL)
ffffffffc0204684:	4505                	li	a0,1
ffffffffc0204686:	b91fd0ef          	jal	ra,ffffffffc0202216 <alloc_pages>
ffffffffc020468a:	1a050563          	beqz	a0,ffffffffc0204834 <do_fork+0x3d6>
    return page - pages + nbase;
ffffffffc020468e:	000c3683          	ld	a3,0(s8)
ffffffffc0204692:	6722                	ld	a4,8(sp)
    return KADDR(page2pa(page));
ffffffffc0204694:	000cb783          	ld	a5,0(s9)
    return page - pages + nbase;
ffffffffc0204698:	40d506b3          	sub	a3,a0,a3
ffffffffc020469c:	8699                	srai	a3,a3,0x6
ffffffffc020469e:	96ba                	add	a3,a3,a4
    return KADDR(page2pa(page));
ffffffffc02046a0:	0166fb33          	and	s6,a3,s6
    return page2ppn(page) << PGSHIFT;
ffffffffc02046a4:	06b2                	slli	a3,a3,0xc
    return KADDR(page2pa(page));
ffffffffc02046a6:	18fb7e63          	bgeu	s6,a5,ffffffffc0204842 <do_fork+0x3e4>
ffffffffc02046aa:	000db403          	ld	s0,0(s11)
    memcpy(pgdir, boot_pgdir_va, PGSIZE);
ffffffffc02046ae:	6605                	lui	a2,0x1
ffffffffc02046b0:	000ae597          	auipc	a1,0xae
ffffffffc02046b4:	fc05b583          	ld	a1,-64(a1) # ffffffffc02b2670 <boot_pgdir_va>
ffffffffc02046b8:	9436                	add	s0,s0,a3
ffffffffc02046ba:	8522                	mv	a0,s0
ffffffffc02046bc:	219010ef          	jal	ra,ffffffffc02060d4 <memcpy>
static inline void
lock_mm(struct mm_struct *mm)
{
    if (mm != NULL)
    {
        lock(&(mm->mm_lock));
ffffffffc02046c0:	038d0b13          	addi	s6,s10,56
    mm->pgdir = pgdir;
ffffffffc02046c4:	008bbc23          	sd	s0,24(s7)
 * test_and_set_bit - Atomically set a bit and return its old value
 * @nr:     the bit to set
 * @addr:   the address to count from
 * */
static inline bool test_and_set_bit(int nr, volatile void *addr) {
    return __test_and_op_bit(or, __NOP, nr, ((volatile unsigned long *)addr));
ffffffffc02046c8:	4785                	li	a5,1
ffffffffc02046ca:	40fb37af          	amoor.d	a5,a5,(s6)
}

static inline void
lock(lock_t *lock)
{
    while (!try_lock(lock))
ffffffffc02046ce:	8b85                	andi	a5,a5,1
ffffffffc02046d0:	4405                	li	s0,1
ffffffffc02046d2:	c799                	beqz	a5,ffffffffc02046e0 <do_fork+0x282>
    {
        schedule();
ffffffffc02046d4:	2d4010ef          	jal	ra,ffffffffc02059a8 <schedule>
ffffffffc02046d8:	408b37af          	amoor.d	a5,s0,(s6)
    while (!try_lock(lock))
ffffffffc02046dc:	8b85                	andi	a5,a5,1
ffffffffc02046de:	fbfd                	bnez	a5,ffffffffc02046d4 <do_fork+0x276>
        ret = dup_mmap(mm, oldmm);
ffffffffc02046e0:	85ea                	mv	a1,s10
ffffffffc02046e2:	855e                	mv	a0,s7
ffffffffc02046e4:	d7aff0ef          	jal	ra,ffffffffc0203c5e <dup_mmap>
ffffffffc02046e8:	842a                	mv	s0,a0
 * test_and_clear_bit - Atomically clear a bit and return its old value
 * @nr:     the bit to clear
 * @addr:   the address to count from
 * */
static inline bool test_and_clear_bit(int nr, volatile void *addr) {
    return __test_and_op_bit(and, __NOT, nr, ((volatile unsigned long *)addr));
ffffffffc02046ea:	57f9                	li	a5,-2
ffffffffc02046ec:	60fb37af          	amoand.d	a5,a5,(s6)
ffffffffc02046f0:	8b85                	andi	a5,a5,1
}

static inline void
unlock(lock_t *lock)
{
    if (!test_and_clear_bit(0, lock))
ffffffffc02046f2:	1c078963          	beqz	a5,ffffffffc02048c4 <do_fork+0x466>
        if (ret != 0)
ffffffffc02046f6:	8d5e                	mv	s10,s7
ffffffffc02046f8:	e20503e3          	beqz	a0,ffffffffc020451e <do_fork+0xc0>
            exit_mmap(mm);
ffffffffc02046fc:	855e                	mv	a0,s7
ffffffffc02046fe:	e4cff0ef          	jal	ra,ffffffffc0203d4a <exit_mmap>
            put_pgdir(mm);
ffffffffc0204702:	855e                	mv	a0,s7
ffffffffc0204704:	ce5ff0ef          	jal	ra,ffffffffc02043e8 <put_pgdir>
            mm_destroy(mm);
ffffffffc0204708:	855e                	mv	a0,s7
ffffffffc020470a:	c52ff0ef          	jal	ra,ffffffffc0203b5c <mm_destroy>
            return ret;
ffffffffc020470e:	a059                	j	ffffffffc0204794 <do_fork+0x336>
        proc->tf->gpr.sp = esp;
ffffffffc0204710:	0126b823          	sd	s2,16(a3)
ffffffffc0204714:	bdad                	j	ffffffffc020458e <do_fork+0x130>
        last_pid = 1;
ffffffffc0204716:	4785                	li	a5,1
ffffffffc0204718:	00f82023          	sw	a5,0(a6)
        goto inside;
ffffffffc020471c:	4505                	li	a0,1
ffffffffc020471e:	000aa317          	auipc	t1,0xaa
ffffffffc0204722:	ade30313          	addi	t1,t1,-1314 # ffffffffc02ae1fc <next_safe.0>
    return listelm->next;
ffffffffc0204726:	000ae417          	auipc	s0,0xae
ffffffffc020472a:	f0240413          	addi	s0,s0,-254 # ffffffffc02b2628 <proc_list>
ffffffffc020472e:	00843e03          	ld	t3,8(s0)
        next_safe = MAX_PID;
ffffffffc0204732:	6789                	lui	a5,0x2
ffffffffc0204734:	00f32023          	sw	a5,0(t1)
ffffffffc0204738:	86aa                	mv	a3,a0
ffffffffc020473a:	4581                	li	a1,0
        while ((le = list_next(le)) != list)
ffffffffc020473c:	6e89                	lui	t4,0x2
ffffffffc020473e:	0e8e0163          	beq	t3,s0,ffffffffc0204820 <do_fork+0x3c2>
ffffffffc0204742:	88ae                	mv	a7,a1
ffffffffc0204744:	87f2                	mv	a5,t3
ffffffffc0204746:	6609                	lui	a2,0x2
ffffffffc0204748:	a811                	j	ffffffffc020475c <do_fork+0x2fe>
            else if (proc->pid > last_pid && next_safe > proc->pid)
ffffffffc020474a:	00e6d663          	bge	a3,a4,ffffffffc0204756 <do_fork+0x2f8>
ffffffffc020474e:	00c75463          	bge	a4,a2,ffffffffc0204756 <do_fork+0x2f8>
ffffffffc0204752:	863a                	mv	a2,a4
ffffffffc0204754:	4885                	li	a7,1
ffffffffc0204756:	679c                	ld	a5,8(a5)
        while ((le = list_next(le)) != list)
ffffffffc0204758:	08878363          	beq	a5,s0,ffffffffc02047de <do_fork+0x380>
            if (proc->pid == last_pid)
ffffffffc020475c:	f3c7a703          	lw	a4,-196(a5) # 1f3c <_binary_obj___user_faultread_out_size-0x83cc>
ffffffffc0204760:	fed715e3          	bne	a4,a3,ffffffffc020474a <do_fork+0x2ec>
                if (++last_pid >= next_safe)
ffffffffc0204764:	2685                	addiw	a3,a3,1
ffffffffc0204766:	0ac6d663          	bge	a3,a2,ffffffffc0204812 <do_fork+0x3b4>
ffffffffc020476a:	4585                	li	a1,1
ffffffffc020476c:	b7ed                	j	ffffffffc0204756 <do_fork+0x2f8>
        intr_disable();
ffffffffc020476e:	a20fc0ef          	jal	ra,ffffffffc020098e <intr_disable>
        if (nr_process >= MAX_PROCESS)
ffffffffc0204772:	0009a703          	lw	a4,0(s3)
ffffffffc0204776:	6785                	lui	a5,0x1
        return 1;
ffffffffc0204778:	4485                	li	s1,1
ffffffffc020477a:	e2f74de3          	blt	a4,a5,ffffffffc02045b4 <do_fork+0x156>
        intr_enable();
ffffffffc020477e:	a0afc0ef          	jal	ra,ffffffffc0200988 <intr_enable>
    if (proc->mm != NULL && mm_count_dec(proc->mm) == 0)
ffffffffc0204782:	028ab503          	ld	a0,40(s5)
ffffffffc0204786:	c511                	beqz	a0,ffffffffc0204792 <do_fork+0x334>
    mm->mm_count -= 1;
ffffffffc0204788:	591c                	lw	a5,48(a0)
ffffffffc020478a:	fff7871b          	addiw	a4,a5,-1
ffffffffc020478e:	d918                	sw	a4,48(a0)
ffffffffc0204790:	c325                	beqz	a4,ffffffffc02047f0 <do_fork+0x392>
            ret = -E_NO_FREE_PROC;
ffffffffc0204792:	546d                	li	s0,-5
    free_pages(kva2page((void *)(proc->kstack)), KSTACKPAGE);
ffffffffc0204794:	010ab683          	ld	a3,16(s5)
    return pa2page(PADDR(kva));
ffffffffc0204798:	c02007b7          	lui	a5,0xc0200
ffffffffc020479c:	10f6e863          	bltu	a3,a5,ffffffffc02048ac <do_fork+0x44e>
ffffffffc02047a0:	000db503          	ld	a0,0(s11)
    if (PPN(pa) >= npage)
ffffffffc02047a4:	000cb783          	ld	a5,0(s9)
    return pa2page(PADDR(kva));
ffffffffc02047a8:	8e89                	sub	a3,a3,a0
    if (PPN(pa) >= npage)
ffffffffc02047aa:	82b1                	srli	a3,a3,0xc
ffffffffc02047ac:	0ef6f463          	bgeu	a3,a5,ffffffffc0204894 <do_fork+0x436>
    return &pages[PPN(pa) - nbase];
ffffffffc02047b0:	000a3783          	ld	a5,0(s4)
ffffffffc02047b4:	000c3503          	ld	a0,0(s8)
ffffffffc02047b8:	4589                	li	a1,2
ffffffffc02047ba:	8e9d                	sub	a3,a3,a5
ffffffffc02047bc:	069a                	slli	a3,a3,0x6
ffffffffc02047be:	9536                	add	a0,a0,a3
ffffffffc02047c0:	a95fd0ef          	jal	ra,ffffffffc0202254 <free_pages>
    kfree(proc);
ffffffffc02047c4:	8556                	mv	a0,s5
ffffffffc02047c6:	833fd0ef          	jal	ra,ffffffffc0201ff8 <kfree>
    return ret;
ffffffffc02047ca:	b579                	j	ffffffffc0204658 <do_fork+0x1fa>
        proc->pgdir = boot_pgdir_pa;
ffffffffc02047cc:	000ae797          	auipc	a5,0xae
ffffffffc02047d0:	e9c7b783          	ld	a5,-356(a5) # ffffffffc02b2668 <boot_pgdir_pa>
        proc->mm = NULL;
ffffffffc02047d4:	020ab423          	sd	zero,40(s5)
        proc->pgdir = boot_pgdir_pa;
ffffffffc02047d8:	0afab423          	sd	a5,168(s5)
        return 0;
ffffffffc02047dc:	b3ad                	j	ffffffffc0204546 <do_fork+0xe8>
ffffffffc02047de:	c581                	beqz	a1,ffffffffc02047e6 <do_fork+0x388>
ffffffffc02047e0:	00d82023          	sw	a3,0(a6)
        while ((le = list_next(le)) != list)
ffffffffc02047e4:	8536                	mv	a0,a3
ffffffffc02047e6:	e00880e3          	beqz	a7,ffffffffc02045e6 <do_fork+0x188>
ffffffffc02047ea:	00c32023          	sw	a2,0(t1)
ffffffffc02047ee:	bbe5                	j	ffffffffc02045e6 <do_fork+0x188>
        exit_mmap(proc->mm);
ffffffffc02047f0:	d5aff0ef          	jal	ra,ffffffffc0203d4a <exit_mmap>
        put_pgdir(proc->mm);
ffffffffc02047f4:	028ab503          	ld	a0,40(s5)
            ret = -E_NO_FREE_PROC;
ffffffffc02047f8:	546d                	li	s0,-5
        put_pgdir(proc->mm);
ffffffffc02047fa:	befff0ef          	jal	ra,ffffffffc02043e8 <put_pgdir>
        mm_destroy(proc->mm);
ffffffffc02047fe:	028ab503          	ld	a0,40(s5)
ffffffffc0204802:	b5aff0ef          	jal	ra,ffffffffc0203b5c <mm_destroy>
ffffffffc0204806:	b779                	j	ffffffffc0204794 <do_fork+0x336>
ffffffffc0204808:	980fc0ef          	jal	ra,ffffffffc0200988 <intr_enable>
ffffffffc020480c:	b599                	j	ffffffffc0204652 <do_fork+0x1f4>
    return -E_NO_MEM;
ffffffffc020480e:	5471                	li	s0,-4
ffffffffc0204810:	bf55                	j	ffffffffc02047c4 <do_fork+0x366>
                    if (last_pid >= MAX_PID)
ffffffffc0204812:	01d6c363          	blt	a3,t4,ffffffffc0204818 <do_fork+0x3ba>
                        last_pid = 1;
ffffffffc0204816:	4685                	li	a3,1
                    goto repeat;
ffffffffc0204818:	4585                	li	a1,1
ffffffffc020481a:	b715                	j	ffffffffc020473e <do_fork+0x2e0>
        return ret;
ffffffffc020481c:	546d                	li	s0,-5
ffffffffc020481e:	bd2d                	j	ffffffffc0204658 <do_fork+0x1fa>
ffffffffc0204820:	c599                	beqz	a1,ffffffffc020482e <do_fork+0x3d0>
ffffffffc0204822:	00d82023          	sw	a3,0(a6)
    return last_pid;
ffffffffc0204826:	8536                	mv	a0,a3
ffffffffc0204828:	bb7d                	j	ffffffffc02045e6 <do_fork+0x188>
        return -E_NO_MEM;
ffffffffc020482a:	5471                	li	s0,-4
ffffffffc020482c:	b535                	j	ffffffffc0204658 <do_fork+0x1fa>
    return last_pid;
ffffffffc020482e:	00082503          	lw	a0,0(a6)
ffffffffc0204832:	bb55                	j	ffffffffc02045e6 <do_fork+0x188>
            mm_destroy(mm);
ffffffffc0204834:	855e                	mv	a0,s7
ffffffffc0204836:	b26ff0ef          	jal	ra,ffffffffc0203b5c <mm_destroy>
ffffffffc020483a:	5471                	li	s0,-4
ffffffffc020483c:	bfa1                	j	ffffffffc0204794 <do_fork+0x336>
            return -E_NO_MEM;
ffffffffc020483e:	5471                	li	s0,-4
ffffffffc0204840:	bf91                	j	ffffffffc0204794 <do_fork+0x336>
    return KADDR(page2pa(page));
ffffffffc0204842:	00002617          	auipc	a2,0x2
ffffffffc0204846:	18e60613          	addi	a2,a2,398 # ffffffffc02069d0 <commands+0x678>
ffffffffc020484a:	07100593          	li	a1,113
ffffffffc020484e:	00002517          	auipc	a0,0x2
ffffffffc0204852:	15250513          	addi	a0,a0,338 # ffffffffc02069a0 <commands+0x648>
ffffffffc0204856:	bf9fb0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(current->wait_state == 0);
ffffffffc020485a:	00003697          	auipc	a3,0x3
ffffffffc020485e:	0ee68693          	addi	a3,a3,238 # ffffffffc0207948 <default_pmm_manager+0xb90>
ffffffffc0204862:	00002617          	auipc	a2,0x2
ffffffffc0204866:	1a660613          	addi	a2,a2,422 # ffffffffc0206a08 <commands+0x6b0>
ffffffffc020486a:	16100593          	li	a1,353
ffffffffc020486e:	00003517          	auipc	a0,0x3
ffffffffc0204872:	0fa50513          	addi	a0,a0,250 # ffffffffc0207968 <default_pmm_manager+0xbb0>
ffffffffc0204876:	bd9fb0ef          	jal	ra,ffffffffc020044e <__panic>
    proc->pgdir = PADDR(mm->pgdir);
ffffffffc020487a:	86be                	mv	a3,a5
ffffffffc020487c:	00002617          	auipc	a2,0x2
ffffffffc0204880:	5e460613          	addi	a2,a2,1508 # ffffffffc0206e60 <default_pmm_manager+0xa8>
ffffffffc0204884:	14700593          	li	a1,327
ffffffffc0204888:	00003517          	auipc	a0,0x3
ffffffffc020488c:	0e050513          	addi	a0,a0,224 # ffffffffc0207968 <default_pmm_manager+0xbb0>
ffffffffc0204890:	bbffb0ef          	jal	ra,ffffffffc020044e <__panic>
        panic("pa2page called with invalid pa");
ffffffffc0204894:	00002617          	auipc	a2,0x2
ffffffffc0204898:	11c60613          	addi	a2,a2,284 # ffffffffc02069b0 <commands+0x658>
ffffffffc020489c:	06900593          	li	a1,105
ffffffffc02048a0:	00002517          	auipc	a0,0x2
ffffffffc02048a4:	10050513          	addi	a0,a0,256 # ffffffffc02069a0 <commands+0x648>
ffffffffc02048a8:	ba7fb0ef          	jal	ra,ffffffffc020044e <__panic>
    return pa2page(PADDR(kva));
ffffffffc02048ac:	00002617          	auipc	a2,0x2
ffffffffc02048b0:	5b460613          	addi	a2,a2,1460 # ffffffffc0206e60 <default_pmm_manager+0xa8>
ffffffffc02048b4:	07700593          	li	a1,119
ffffffffc02048b8:	00002517          	auipc	a0,0x2
ffffffffc02048bc:	0e850513          	addi	a0,a0,232 # ffffffffc02069a0 <commands+0x648>
ffffffffc02048c0:	b8ffb0ef          	jal	ra,ffffffffc020044e <__panic>
    {
        panic("Unlock failed.\n");
ffffffffc02048c4:	00003617          	auipc	a2,0x3
ffffffffc02048c8:	05c60613          	addi	a2,a2,92 # ffffffffc0207920 <default_pmm_manager+0xb68>
ffffffffc02048cc:	03f00593          	li	a1,63
ffffffffc02048d0:	00003517          	auipc	a0,0x3
ffffffffc02048d4:	06050513          	addi	a0,a0,96 # ffffffffc0207930 <default_pmm_manager+0xb78>
ffffffffc02048d8:	b77fb0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc02048dc <do_exit>:
{
ffffffffc02048dc:	7139                	addi	sp,sp,-64
ffffffffc02048de:	f822                	sd	s0,48(sp)
    if (current == idleproc || current == initproc)
ffffffffc02048e0:	000ae417          	auipc	s0,0xae
ffffffffc02048e4:	db840413          	addi	s0,s0,-584 # ffffffffc02b2698 <current>
ffffffffc02048e8:	601c                	ld	a5,0(s0)
{
ffffffffc02048ea:	fc06                	sd	ra,56(sp)
ffffffffc02048ec:	f426                	sd	s1,40(sp)
ffffffffc02048ee:	f04a                	sd	s2,32(sp)
ffffffffc02048f0:	ec4e                	sd	s3,24(sp)
ffffffffc02048f2:	e852                	sd	s4,16(sp)
ffffffffc02048f4:	e456                	sd	s5,8(sp)
    if (current == idleproc || current == initproc)
ffffffffc02048f6:	000ae717          	auipc	a4,0xae
ffffffffc02048fa:	daa73703          	ld	a4,-598(a4) # ffffffffc02b26a0 <idleproc>
ffffffffc02048fe:	0ce78e63          	beq	a5,a4,ffffffffc02049da <do_exit+0xfe>
ffffffffc0204902:	000ae497          	auipc	s1,0xae
ffffffffc0204906:	da648493          	addi	s1,s1,-602 # ffffffffc02b26a8 <initproc>
ffffffffc020490a:	6098                	ld	a4,0(s1)
ffffffffc020490c:	0ce78763          	beq	a5,a4,ffffffffc02049da <do_exit+0xfe>
ffffffffc0204910:	892a                	mv	s2,a0
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0204912:	100027f3          	csrr	a5,sstatus
ffffffffc0204916:	8b89                	andi	a5,a5,2
    return 0;
ffffffffc0204918:	4a01                	li	s4,0
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc020491a:	0e079e63          	bnez	a5,ffffffffc0204a16 <do_exit+0x13a>
        struct mm_struct *mm = current->mm;
ffffffffc020491e:	601c                	ld	a5,0(s0)
ffffffffc0204920:	0287b983          	ld	s3,40(a5)
        if (mm != NULL)
ffffffffc0204924:	02098e63          	beqz	s3,ffffffffc0204960 <do_exit+0x84>
            lsatp(boot_pgdir_pa);
ffffffffc0204928:	000ae697          	auipc	a3,0xae
ffffffffc020492c:	d4068693          	addi	a3,a3,-704 # ffffffffc02b2668 <boot_pgdir_pa>
#define barrier() __asm__ __volatile__("fence" ::: "memory")

static inline void
lsatp(unsigned long pgdir)
{
  write_csr(satp, 0x8000000000000000 | (pgdir >> RISCV_PGSHIFT));
ffffffffc0204930:	629c                	ld	a5,0(a3)
ffffffffc0204932:	577d                	li	a4,-1
ffffffffc0204934:	177e                	slli	a4,a4,0x3f
ffffffffc0204936:	83b1                	srli	a5,a5,0xc
ffffffffc0204938:	8fd9                	or	a5,a5,a4
ffffffffc020493a:	18079073          	csrw	satp,a5
    asm volatile("sfence.vma");
ffffffffc020493e:	12000073          	sfence.vma
            current->pgdir = boot_pgdir_pa;
ffffffffc0204942:	6018                	ld	a4,0(s0)
ffffffffc0204944:	6294                	ld	a3,0(a3)
    return mm->mm_count;
ffffffffc0204946:	0309a783          	lw	a5,48(s3)
            current->mm = NULL;
ffffffffc020494a:	02073423          	sd	zero,40(a4)
            current->pgdir = boot_pgdir_pa;
ffffffffc020494e:	f754                	sd	a3,168(a4)
            assert(mm_count(mm) > 0);
ffffffffc0204950:	0ef05463          	blez	a5,ffffffffc0204a38 <do_exit+0x15c>
    mm->mm_count -= 1;
ffffffffc0204954:	fff7871b          	addiw	a4,a5,-1
ffffffffc0204958:	02e9a823          	sw	a4,48(s3)
            if (mm_count_dec(mm) == 0)
ffffffffc020495c:	0e070e63          	beqz	a4,ffffffffc0204a58 <do_exit+0x17c>
        current->exit_code = error_code;
ffffffffc0204960:	601c                	ld	a5,0(s0)
        current->flags |= PF_EXITING;
ffffffffc0204962:	0b07a703          	lw	a4,176(a5)
        struct proc_struct *parent = current->parent;
ffffffffc0204966:	7388                	ld	a0,32(a5)
        current->exit_code = error_code;
ffffffffc0204968:	0f27a423          	sw	s2,232(a5)
        current->flags |= PF_EXITING;
ffffffffc020496c:	00176713          	ori	a4,a4,1
ffffffffc0204970:	0ae7a823          	sw	a4,176(a5)
        current->state = PROC_ZOMBIE;
ffffffffc0204974:	470d                	li	a4,3
ffffffffc0204976:	c398                	sw	a4,0(a5)
        current->wait_state = 0;
ffffffffc0204978:	0e07a623          	sw	zero,236(a5)
        assert(parent != NULL);
ffffffffc020497c:	0e050863          	beqz	a0,ffffffffc0204a6c <do_exit+0x190>
        if (parent->state == PROC_SLEEPING && parent->wait_state == WT_CHILD)
ffffffffc0204980:	4118                	lw	a4,0(a0)
ffffffffc0204982:	4785                	li	a5,1
ffffffffc0204984:	08f70d63          	beq	a4,a5,ffffffffc0204a1e <do_exit+0x142>
        while ((child = current->cptr) != NULL)
ffffffffc0204988:	6014                	ld	a3,0(s0)
ffffffffc020498a:	7afc                	ld	a5,240(a3)
ffffffffc020498c:	c3bd                	beqz	a5,ffffffffc02049f2 <do_exit+0x116>
            if (child->state == PROC_ZOMBIE && initproc->state == PROC_SLEEPING &&
ffffffffc020498e:	80000ab7          	lui	s5,0x80000
ffffffffc0204992:	490d                	li	s2,3
ffffffffc0204994:	4985                	li	s3,1
ffffffffc0204996:	0a85                	addi	s5,s5,1
ffffffffc0204998:	a021                	j	ffffffffc02049a0 <do_exit+0xc4>
        while ((child = current->cptr) != NULL)
ffffffffc020499a:	6014                	ld	a3,0(s0)
ffffffffc020499c:	7afc                	ld	a5,240(a3)
ffffffffc020499e:	cbb1                	beqz	a5,ffffffffc02049f2 <do_exit+0x116>
            current->cptr = child->optr;
ffffffffc02049a0:	1007b703          	ld	a4,256(a5)
ffffffffc02049a4:	faf8                	sd	a4,240(a3)
            if (child->optr != NULL)
ffffffffc02049a6:	c319                	beqz	a4,ffffffffc02049ac <do_exit+0xd0>
                child->optr->yptr = NULL;
ffffffffc02049a8:	0e073c23          	sd	zero,248(a4)
            child->parent = initproc;
ffffffffc02049ac:	6088                	ld	a0,0(s1)
            child->yptr = NULL;
ffffffffc02049ae:	0e07bc23          	sd	zero,248(a5)
            child->optr = initproc->cptr;
ffffffffc02049b2:	7978                	ld	a4,240(a0)
            child->parent = initproc;
ffffffffc02049b4:	f388                	sd	a0,32(a5)
            child->optr = initproc->cptr;
ffffffffc02049b6:	10e7b023          	sd	a4,256(a5)
            if (initproc->cptr != NULL)
ffffffffc02049ba:	c311                	beqz	a4,ffffffffc02049be <do_exit+0xe2>
                initproc->cptr->yptr = child;
ffffffffc02049bc:	ff7c                	sd	a5,248(a4)
            if (child->state == PROC_ZOMBIE && initproc->state == PROC_SLEEPING &&
ffffffffc02049be:	4398                	lw	a4,0(a5)
            initproc->cptr = child;
ffffffffc02049c0:	f97c                	sd	a5,240(a0)
            if (child->state == PROC_ZOMBIE && initproc->state == PROC_SLEEPING &&
ffffffffc02049c2:	fd271ce3          	bne	a4,s2,ffffffffc020499a <do_exit+0xbe>
ffffffffc02049c6:	411c                	lw	a5,0(a0)
ffffffffc02049c8:	fd3799e3          	bne	a5,s3,ffffffffc020499a <do_exit+0xbe>
ffffffffc02049cc:	0ec52783          	lw	a5,236(a0)
ffffffffc02049d0:	fd5795e3          	bne	a5,s5,ffffffffc020499a <do_exit+0xbe>
                wakeup_proc(initproc);
ffffffffc02049d4:	755000ef          	jal	ra,ffffffffc0205928 <wakeup_proc>
ffffffffc02049d8:	b7c9                	j	ffffffffc020499a <do_exit+0xbe>
        panic("idleproc/initproc cannot exit");
ffffffffc02049da:	00003617          	auipc	a2,0x3
ffffffffc02049de:	fa660613          	addi	a2,a2,-90 # ffffffffc0207980 <default_pmm_manager+0xbc8>
ffffffffc02049e2:	19300593          	li	a1,403
ffffffffc02049e6:	00003517          	auipc	a0,0x3
ffffffffc02049ea:	f8250513          	addi	a0,a0,-126 # ffffffffc0207968 <default_pmm_manager+0xbb0>
ffffffffc02049ee:	a61fb0ef          	jal	ra,ffffffffc020044e <__panic>
        current->need_resched = 1;
ffffffffc02049f2:	4785                	li	a5,1
ffffffffc02049f4:	ee9c                	sd	a5,24(a3)
    if (flag)
ffffffffc02049f6:	020a1e63          	bnez	s4,ffffffffc0204a32 <do_exit+0x156>
    schedule();
ffffffffc02049fa:	7af000ef          	jal	ra,ffffffffc02059a8 <schedule>
    panic("do_exit: zombie process resumed");
ffffffffc02049fe:	00003617          	auipc	a2,0x3
ffffffffc0204a02:	fca60613          	addi	a2,a2,-54 # ffffffffc02079c8 <default_pmm_manager+0xc10>
ffffffffc0204a06:	1ce00593          	li	a1,462
ffffffffc0204a0a:	00003517          	auipc	a0,0x3
ffffffffc0204a0e:	f5e50513          	addi	a0,a0,-162 # ffffffffc0207968 <default_pmm_manager+0xbb0>
ffffffffc0204a12:	a3dfb0ef          	jal	ra,ffffffffc020044e <__panic>
        intr_disable();
ffffffffc0204a16:	f79fb0ef          	jal	ra,ffffffffc020098e <intr_disable>
        return 1;
ffffffffc0204a1a:	4a05                	li	s4,1
ffffffffc0204a1c:	b709                	j	ffffffffc020491e <do_exit+0x42>
        if (parent->state == PROC_SLEEPING && parent->wait_state == WT_CHILD)
ffffffffc0204a1e:	0ec52703          	lw	a4,236(a0)
ffffffffc0204a22:	800007b7          	lui	a5,0x80000
ffffffffc0204a26:	0785                	addi	a5,a5,1
ffffffffc0204a28:	f6f710e3          	bne	a4,a5,ffffffffc0204988 <do_exit+0xac>
            wakeup_proc(parent);
ffffffffc0204a2c:	6fd000ef          	jal	ra,ffffffffc0205928 <wakeup_proc>
ffffffffc0204a30:	bfa1                	j	ffffffffc0204988 <do_exit+0xac>
        intr_enable();
ffffffffc0204a32:	f57fb0ef          	jal	ra,ffffffffc0200988 <intr_enable>
ffffffffc0204a36:	b7d1                	j	ffffffffc02049fa <do_exit+0x11e>
            assert(mm_count(mm) > 0);
ffffffffc0204a38:	00003697          	auipc	a3,0x3
ffffffffc0204a3c:	f6868693          	addi	a3,a3,-152 # ffffffffc02079a0 <default_pmm_manager+0xbe8>
ffffffffc0204a40:	00002617          	auipc	a2,0x2
ffffffffc0204a44:	fc860613          	addi	a2,a2,-56 # ffffffffc0206a08 <commands+0x6b0>
ffffffffc0204a48:	1a000593          	li	a1,416
ffffffffc0204a4c:	00003517          	auipc	a0,0x3
ffffffffc0204a50:	f1c50513          	addi	a0,a0,-228 # ffffffffc0207968 <default_pmm_manager+0xbb0>
ffffffffc0204a54:	9fbfb0ef          	jal	ra,ffffffffc020044e <__panic>
                exit_mmap(mm);
ffffffffc0204a58:	854e                	mv	a0,s3
ffffffffc0204a5a:	af0ff0ef          	jal	ra,ffffffffc0203d4a <exit_mmap>
                put_pgdir(mm);
ffffffffc0204a5e:	854e                	mv	a0,s3
ffffffffc0204a60:	989ff0ef          	jal	ra,ffffffffc02043e8 <put_pgdir>
                mm_destroy(mm);
ffffffffc0204a64:	854e                	mv	a0,s3
ffffffffc0204a66:	8f6ff0ef          	jal	ra,ffffffffc0203b5c <mm_destroy>
ffffffffc0204a6a:	bddd                	j	ffffffffc0204960 <do_exit+0x84>
        assert(parent != NULL);
ffffffffc0204a6c:	00003697          	auipc	a3,0x3
ffffffffc0204a70:	f4c68693          	addi	a3,a3,-180 # ffffffffc02079b8 <default_pmm_manager+0xc00>
ffffffffc0204a74:	00002617          	auipc	a2,0x2
ffffffffc0204a78:	f9460613          	addi	a2,a2,-108 # ffffffffc0206a08 <commands+0x6b0>
ffffffffc0204a7c:	1ad00593          	li	a1,429
ffffffffc0204a80:	00003517          	auipc	a0,0x3
ffffffffc0204a84:	ee850513          	addi	a0,a0,-280 # ffffffffc0207968 <default_pmm_manager+0xbb0>
ffffffffc0204a88:	9c7fb0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc0204a8c <do_wait.part.0>:
    set_proc_name(current, local_name);
    return 0;
}

int
do_wait(int pid, int *code_store)
ffffffffc0204a8c:	711d                	addi	sp,sp,-96
ffffffffc0204a8e:	f852                	sd	s4,48(sp)
                local_intr_restore(intr_flag);
                return -E_BAD_PROC;
            }

            current->state = PROC_SLEEPING;
            current->wait_state = WT_CHILD;
ffffffffc0204a90:	80000a37          	lui	s4,0x80000
do_wait(int pid, int *code_store)
ffffffffc0204a94:	e4a6                	sd	s1,72(sp)
ffffffffc0204a96:	e0ca                	sd	s2,64(sp)
ffffffffc0204a98:	fc4e                	sd	s3,56(sp)
ffffffffc0204a9a:	f456                	sd	s5,40(sp)
ffffffffc0204a9c:	f05a                	sd	s6,32(sp)
ffffffffc0204a9e:	ec86                	sd	ra,88(sp)
ffffffffc0204aa0:	e8a2                	sd	s0,80(sp)
ffffffffc0204aa2:	ec5e                	sd	s7,24(sp)
ffffffffc0204aa4:	84aa                	mv	s1,a0
ffffffffc0204aa6:	8b2e                	mv	s6,a1
ffffffffc0204aa8:	000ae997          	auipc	s3,0xae
ffffffffc0204aac:	bf098993          	addi	s3,s3,-1040 # ffffffffc02b2698 <current>
        return 1;
ffffffffc0204ab0:	4a85                	li	s5,1
                if (p->state == PROC_ZOMBIE)
ffffffffc0204ab2:	490d                	li	s2,3
            current->wait_state = WT_CHILD;
ffffffffc0204ab4:	0a05                	addi	s4,s4,1
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0204ab6:	100027f3          	csrr	a5,sstatus
ffffffffc0204aba:	8b89                	andi	a5,a5,2
    return 0;
ffffffffc0204abc:	4b81                	li	s7,0
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0204abe:	efb1                	bnez	a5,ffffffffc0204b1a <do_wait.part.0+0x8e>
            if (current->flags & PF_EXITING)
ffffffffc0204ac0:	0009b683          	ld	a3,0(s3)
ffffffffc0204ac4:	0b06a783          	lw	a5,176(a3)
ffffffffc0204ac8:	8b85                	andi	a5,a5,1
ffffffffc0204aca:	12079163          	bnez	a5,ffffffffc0204bec <do_wait.part.0+0x160>
            for (struct proc_struct *p = current->cptr; p != NULL; p = p->optr)
ffffffffc0204ace:	7ae0                	ld	s0,240(a3)
ffffffffc0204ad0:	10040063          	beqz	s0,ffffffffc0204bd0 <do_wait.part.0+0x144>
            bool has_child = 0;
ffffffffc0204ad4:	4701                	li	a4,0
                if (pid != 0 && p->pid != pid)
ffffffffc0204ad6:	c481                	beqz	s1,ffffffffc0204ade <do_wait.part.0+0x52>
ffffffffc0204ad8:	405c                	lw	a5,4(s0)
ffffffffc0204ada:	00979663          	bne	a5,s1,ffffffffc0204ae6 <do_wait.part.0+0x5a>
                if (p->state == PROC_ZOMBIE)
ffffffffc0204ade:	401c                	lw	a5,0(s0)
ffffffffc0204ae0:	05278463          	beq	a5,s2,ffffffffc0204b28 <do_wait.part.0+0x9c>
                has_child = 1;
ffffffffc0204ae4:	4705                	li	a4,1
            for (struct proc_struct *p = current->cptr; p != NULL; p = p->optr)
ffffffffc0204ae6:	10043403          	ld	s0,256(s0)
ffffffffc0204aea:	f475                	bnez	s0,ffffffffc0204ad6 <do_wait.part.0+0x4a>
            if (!has_child)
ffffffffc0204aec:	c375                	beqz	a4,ffffffffc0204bd0 <do_wait.part.0+0x144>
            current->state = PROC_SLEEPING;
ffffffffc0204aee:	0156a023          	sw	s5,0(a3)
            current->wait_state = WT_CHILD;
ffffffffc0204af2:	0f46a623          	sw	s4,236(a3)
    if (flag)
ffffffffc0204af6:	020b9663          	bnez	s7,ffffffffc0204b22 <do_wait.part.0+0x96>
        }
        local_intr_restore(intr_flag);

        schedule();
ffffffffc0204afa:	6af000ef          	jal	ra,ffffffffc02059a8 <schedule>

        if (current->flags & PF_EXITING)
ffffffffc0204afe:	0009b703          	ld	a4,0(s3)
ffffffffc0204b02:	0b072783          	lw	a5,176(a4)
ffffffffc0204b06:	8b85                	andi	a5,a5,1
ffffffffc0204b08:	0e079663          	bnez	a5,ffffffffc0204bf4 <do_wait.part.0+0x168>
        {
            do_exit(-E_KILLED);
        }
        current->wait_state = 0;
ffffffffc0204b0c:	0e072623          	sw	zero,236(a4)
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0204b10:	100027f3          	csrr	a5,sstatus
ffffffffc0204b14:	8b89                	andi	a5,a5,2
    return 0;
ffffffffc0204b16:	4b81                	li	s7,0
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0204b18:	d7c5                	beqz	a5,ffffffffc0204ac0 <do_wait.part.0+0x34>
        intr_disable();
ffffffffc0204b1a:	e75fb0ef          	jal	ra,ffffffffc020098e <intr_disable>
        return 1;
ffffffffc0204b1e:	4b85                	li	s7,1
ffffffffc0204b20:	b745                	j	ffffffffc0204ac0 <do_wait.part.0+0x34>
        intr_enable();
ffffffffc0204b22:	e67fb0ef          	jal	ra,ffffffffc0200988 <intr_enable>
ffffffffc0204b26:	bfd1                	j	ffffffffc0204afa <do_wait.part.0+0x6e>
                if (code_store != NULL &&
ffffffffc0204b28:	000b0b63          	beqz	s6,ffffffffc0204b3e <do_wait.part.0+0xb2>
                    !copy_to_user(current->mm, code_store,
ffffffffc0204b2c:	7688                	ld	a0,40(a3)
ffffffffc0204b2e:	0e840613          	addi	a2,s0,232
ffffffffc0204b32:	4691                	li	a3,4
ffffffffc0204b34:	85da                	mv	a1,s6
ffffffffc0204b36:	f52ff0ef          	jal	ra,ffffffffc0204288 <copy_to_user>
                if (code_store != NULL &&
ffffffffc0204b3a:	0e050863          	beqz	a0,ffffffffc0204c2a <do_wait.part.0+0x19e>
    __list_del(listelm->prev, listelm->next);
ffffffffc0204b3e:	6c70                	ld	a2,216(s0)
ffffffffc0204b40:	7074                	ld	a3,224(s0)
    if (proc->optr != NULL)
ffffffffc0204b42:	10043783          	ld	a5,256(s0)
        proc->optr->yptr = proc->yptr;
ffffffffc0204b46:	7c78                	ld	a4,248(s0)
 * This is only for internal list manipulation where we know
 * the prev/next entries already!
 * */
static inline void
__list_del(list_entry_t *prev, list_entry_t *next) {
    prev->next = next;
ffffffffc0204b48:	e614                	sd	a3,8(a2)
    next->prev = prev;
ffffffffc0204b4a:	e290                	sd	a2,0(a3)
    __list_del(listelm->prev, listelm->next);
ffffffffc0204b4c:	6470                	ld	a2,200(s0)
ffffffffc0204b4e:	6874                	ld	a3,208(s0)
    prev->next = next;
ffffffffc0204b50:	e614                	sd	a3,8(a2)
    next->prev = prev;
ffffffffc0204b52:	e290                	sd	a2,0(a3)
    if (proc->optr != NULL)
ffffffffc0204b54:	c399                	beqz	a5,ffffffffc0204b5a <do_wait.part.0+0xce>
        proc->optr->yptr = proc->yptr;
ffffffffc0204b56:	fff8                	sd	a4,248(a5)
    if (proc->yptr != NULL)
ffffffffc0204b58:	7c78                	ld	a4,248(s0)
ffffffffc0204b5a:	c751                	beqz	a4,ffffffffc0204be6 <do_wait.part.0+0x15a>
        proc->yptr->optr = proc->optr;
ffffffffc0204b5c:	10f73023          	sd	a5,256(a4)
    nr_process--;
ffffffffc0204b60:	000ae717          	auipc	a4,0xae
ffffffffc0204b64:	b5070713          	addi	a4,a4,-1200 # ffffffffc02b26b0 <nr_process>
ffffffffc0204b68:	431c                	lw	a5,0(a4)
ffffffffc0204b6a:	37fd                	addiw	a5,a5,-1
ffffffffc0204b6c:	c31c                	sw	a5,0(a4)
    if (flag)
ffffffffc0204b6e:	060b9963          	bnez	s7,ffffffffc0204be0 <do_wait.part.0+0x154>
    free_pages(kva2page((void *)(proc->kstack)), KSTACKPAGE);
ffffffffc0204b72:	6814                	ld	a3,16(s0)
    return pa2page(PADDR(kva));
ffffffffc0204b74:	c02007b7          	lui	a5,0xc0200
ffffffffc0204b78:	08f6e163          	bltu	a3,a5,ffffffffc0204bfa <do_wait.part.0+0x16e>
ffffffffc0204b7c:	000ae797          	auipc	a5,0xae
ffffffffc0204b80:	b147b783          	ld	a5,-1260(a5) # ffffffffc02b2690 <va_pa_offset>
ffffffffc0204b84:	40f687b3          	sub	a5,a3,a5
    if (PPN(pa) >= npage)
ffffffffc0204b88:	83b1                	srli	a5,a5,0xc
ffffffffc0204b8a:	000ae717          	auipc	a4,0xae
ffffffffc0204b8e:	aee73703          	ld	a4,-1298(a4) # ffffffffc02b2678 <npage>
ffffffffc0204b92:	08e7f063          	bgeu	a5,a4,ffffffffc0204c12 <do_wait.part.0+0x186>
    return &pages[PPN(pa) - nbase];
ffffffffc0204b96:	00003717          	auipc	a4,0x3
ffffffffc0204b9a:	63a73703          	ld	a4,1594(a4) # ffffffffc02081d0 <nbase>
ffffffffc0204b9e:	8f99                	sub	a5,a5,a4
ffffffffc0204ba0:	079a                	slli	a5,a5,0x6
ffffffffc0204ba2:	000ae517          	auipc	a0,0xae
ffffffffc0204ba6:	ade53503          	ld	a0,-1314(a0) # ffffffffc02b2680 <pages>
ffffffffc0204baa:	953e                	add	a0,a0,a5
ffffffffc0204bac:	4589                	li	a1,2
ffffffffc0204bae:	ea6fd0ef          	jal	ra,ffffffffc0202254 <free_pages>
                kfree(proc);
ffffffffc0204bb2:	8522                	mv	a0,s0
ffffffffc0204bb4:	c44fd0ef          	jal	ra,ffffffffc0201ff8 <kfree>
                return 0;
ffffffffc0204bb8:	4501                	li	a0,0
    }
}
ffffffffc0204bba:	60e6                	ld	ra,88(sp)
ffffffffc0204bbc:	6446                	ld	s0,80(sp)
ffffffffc0204bbe:	64a6                	ld	s1,72(sp)
ffffffffc0204bc0:	6906                	ld	s2,64(sp)
ffffffffc0204bc2:	79e2                	ld	s3,56(sp)
ffffffffc0204bc4:	7a42                	ld	s4,48(sp)
ffffffffc0204bc6:	7aa2                	ld	s5,40(sp)
ffffffffc0204bc8:	7b02                	ld	s6,32(sp)
ffffffffc0204bca:	6be2                	ld	s7,24(sp)
ffffffffc0204bcc:	6125                	addi	sp,sp,96
ffffffffc0204bce:	8082                	ret
                return -E_BAD_PROC;
ffffffffc0204bd0:	5579                	li	a0,-2
ffffffffc0204bd2:	fe0b84e3          	beqz	s7,ffffffffc0204bba <do_wait.part.0+0x12e>
ffffffffc0204bd6:	e42a                	sd	a0,8(sp)
        intr_enable();
ffffffffc0204bd8:	db1fb0ef          	jal	ra,ffffffffc0200988 <intr_enable>
ffffffffc0204bdc:	6522                	ld	a0,8(sp)
ffffffffc0204bde:	bff1                	j	ffffffffc0204bba <do_wait.part.0+0x12e>
ffffffffc0204be0:	da9fb0ef          	jal	ra,ffffffffc0200988 <intr_enable>
ffffffffc0204be4:	b779                	j	ffffffffc0204b72 <do_wait.part.0+0xe6>
        proc->parent->cptr = proc->optr;
ffffffffc0204be6:	7018                	ld	a4,32(s0)
ffffffffc0204be8:	fb7c                	sd	a5,240(a4)
ffffffffc0204bea:	bf9d                	j	ffffffffc0204b60 <do_wait.part.0+0xd4>
    if (flag)
ffffffffc0204bec:	000b8463          	beqz	s7,ffffffffc0204bf4 <do_wait.part.0+0x168>
        intr_enable();
ffffffffc0204bf0:	d99fb0ef          	jal	ra,ffffffffc0200988 <intr_enable>
                do_exit(-E_KILLED);
ffffffffc0204bf4:	555d                	li	a0,-9
ffffffffc0204bf6:	ce7ff0ef          	jal	ra,ffffffffc02048dc <do_exit>
    return pa2page(PADDR(kva));
ffffffffc0204bfa:	00002617          	auipc	a2,0x2
ffffffffc0204bfe:	26660613          	addi	a2,a2,614 # ffffffffc0206e60 <default_pmm_manager+0xa8>
ffffffffc0204c02:	07700593          	li	a1,119
ffffffffc0204c06:	00002517          	auipc	a0,0x2
ffffffffc0204c0a:	d9a50513          	addi	a0,a0,-614 # ffffffffc02069a0 <commands+0x648>
ffffffffc0204c0e:	841fb0ef          	jal	ra,ffffffffc020044e <__panic>
        panic("pa2page called with invalid pa");
ffffffffc0204c12:	00002617          	auipc	a2,0x2
ffffffffc0204c16:	d9e60613          	addi	a2,a2,-610 # ffffffffc02069b0 <commands+0x658>
ffffffffc0204c1a:	06900593          	li	a1,105
ffffffffc0204c1e:	00002517          	auipc	a0,0x2
ffffffffc0204c22:	d8250513          	addi	a0,a0,-638 # ffffffffc02069a0 <commands+0x648>
ffffffffc0204c26:	829fb0ef          	jal	ra,ffffffffc020044e <__panic>
                    return -E_INVAL;
ffffffffc0204c2a:	5575                	li	a0,-3
    if (flag)
ffffffffc0204c2c:	f80b87e3          	beqz	s7,ffffffffc0204bba <do_wait.part.0+0x12e>
ffffffffc0204c30:	b75d                	j	ffffffffc0204bd6 <do_wait.part.0+0x14a>

ffffffffc0204c32 <do_yield>:
    current->need_resched = 1;
ffffffffc0204c32:	000ae797          	auipc	a5,0xae
ffffffffc0204c36:	a667b783          	ld	a5,-1434(a5) # ffffffffc02b2698 <current>
ffffffffc0204c3a:	4705                	li	a4,1
ffffffffc0204c3c:	ef98                	sd	a4,24(a5)
}
ffffffffc0204c3e:	4501                	li	a0,0
ffffffffc0204c40:	8082                	ret

ffffffffc0204c42 <do_kill>:
{
ffffffffc0204c42:	7179                	addi	sp,sp,-48
    if (pid <= 0 || pid >= MAX_PID)
ffffffffc0204c44:	6789                	lui	a5,0x2
{
ffffffffc0204c46:	f406                	sd	ra,40(sp)
ffffffffc0204c48:	f022                	sd	s0,32(sp)
ffffffffc0204c4a:	ec26                	sd	s1,24(sp)
    if (pid <= 0 || pid >= MAX_PID)
ffffffffc0204c4c:	fff5071b          	addiw	a4,a0,-1
ffffffffc0204c50:	17f9                	addi	a5,a5,-2
ffffffffc0204c52:	0ae7ec63          	bltu	a5,a4,ffffffffc0204d0a <do_kill+0xc8>
ffffffffc0204c56:	842a                	mv	s0,a0
ffffffffc0204c58:	2501                	sext.w	a0,a0
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0204c5a:	100027f3          	csrr	a5,sstatus
ffffffffc0204c5e:	8b89                	andi	a5,a5,2
    return 0;
ffffffffc0204c60:	4481                	li	s1,0
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0204c62:	efd1                	bnez	a5,ffffffffc0204cfe <do_kill+0xbc>
        list_entry_t *list = hash_list + pid_hashfn(pid), *le = list;
ffffffffc0204c64:	45a9                	li	a1,10
ffffffffc0204c66:	7b7000ef          	jal	ra,ffffffffc0205c1c <hash32>
ffffffffc0204c6a:	02051793          	slli	a5,a0,0x20
ffffffffc0204c6e:	01c7d713          	srli	a4,a5,0x1c
ffffffffc0204c72:	000aa517          	auipc	a0,0xaa
ffffffffc0204c76:	9a650513          	addi	a0,a0,-1626 # ffffffffc02ae618 <hash_list>
ffffffffc0204c7a:	972a                	add	a4,a4,a0
ffffffffc0204c7c:	87ba                	mv	a5,a4
        while ((le = list_next(le)) != list)
ffffffffc0204c7e:	a029                	j	ffffffffc0204c88 <do_kill+0x46>
            if (proc->pid == pid)
ffffffffc0204c80:	f2c7a683          	lw	a3,-212(a5) # 1f2c <_binary_obj___user_faultread_out_size-0x83dc>
ffffffffc0204c84:	00868d63          	beq	a3,s0,ffffffffc0204c9e <do_kill+0x5c>
    return listelm->next;
ffffffffc0204c88:	679c                	ld	a5,8(a5)
        while ((le = list_next(le)) != list)
ffffffffc0204c8a:	fef71be3          	bne	a4,a5,ffffffffc0204c80 <do_kill+0x3e>
    int ret = -E_INVAL;
ffffffffc0204c8e:	5475                	li	s0,-3
    if (flag)
ffffffffc0204c90:	ecb9                	bnez	s1,ffffffffc0204cee <do_kill+0xac>
}
ffffffffc0204c92:	70a2                	ld	ra,40(sp)
ffffffffc0204c94:	8522                	mv	a0,s0
ffffffffc0204c96:	7402                	ld	s0,32(sp)
ffffffffc0204c98:	64e2                	ld	s1,24(sp)
ffffffffc0204c9a:	6145                	addi	sp,sp,48
ffffffffc0204c9c:	8082                	ret
            struct proc_struct *proc = le2proc(le, hash_link);
ffffffffc0204c9e:	f2878513          	addi	a0,a5,-216
        if (proc != NULL && proc != idleproc && proc != initproc)
ffffffffc0204ca2:	000ae717          	auipc	a4,0xae
ffffffffc0204ca6:	9fe73703          	ld	a4,-1538(a4) # ffffffffc02b26a0 <idleproc>
ffffffffc0204caa:	fea702e3          	beq	a4,a0,ffffffffc0204c8e <do_kill+0x4c>
ffffffffc0204cae:	000ae717          	auipc	a4,0xae
ffffffffc0204cb2:	9fa73703          	ld	a4,-1542(a4) # ffffffffc02b26a8 <initproc>
    int ret = -E_INVAL;
ffffffffc0204cb6:	5475                	li	s0,-3
        if (proc != NULL && proc != idleproc && proc != initproc)
ffffffffc0204cb8:	fca70ce3          	beq	a4,a0,ffffffffc0204c90 <do_kill+0x4e>
            if (proc->state == PROC_ZOMBIE || (proc->flags & PF_EXITING))
ffffffffc0204cbc:	f287a703          	lw	a4,-216(a5)
ffffffffc0204cc0:	468d                	li	a3,3
                ret = -E_KILLED;
ffffffffc0204cc2:	545d                	li	s0,-9
            if (proc->state == PROC_ZOMBIE || (proc->flags & PF_EXITING))
ffffffffc0204cc4:	fcd706e3          	beq	a4,a3,ffffffffc0204c90 <do_kill+0x4e>
ffffffffc0204cc8:	fd87a683          	lw	a3,-40(a5)
ffffffffc0204ccc:	0016f613          	andi	a2,a3,1
ffffffffc0204cd0:	f261                	bnez	a2,ffffffffc0204c90 <do_kill+0x4e>
                proc->flags |= PF_EXITING;
ffffffffc0204cd2:	0016e693          	ori	a3,a3,1
ffffffffc0204cd6:	fcd7ac23          	sw	a3,-40(a5)
                if (proc->state == PROC_SLEEPING && (proc->wait_state & WT_INTERRUPTED))
ffffffffc0204cda:	4685                	li	a3,1
                ret = 0;
ffffffffc0204cdc:	4401                	li	s0,0
                if (proc->state == PROC_SLEEPING && (proc->wait_state & WT_INTERRUPTED))
ffffffffc0204cde:	fad719e3          	bne	a4,a3,ffffffffc0204c90 <do_kill+0x4e>
ffffffffc0204ce2:	4bdc                	lw	a5,20(a5)
ffffffffc0204ce4:	fa07d6e3          	bgez	a5,ffffffffc0204c90 <do_kill+0x4e>
                    wakeup_proc(proc);
ffffffffc0204ce8:	441000ef          	jal	ra,ffffffffc0205928 <wakeup_proc>
ffffffffc0204cec:	d0dd                	beqz	s1,ffffffffc0204c92 <do_kill+0x50>
        intr_enable();
ffffffffc0204cee:	c9bfb0ef          	jal	ra,ffffffffc0200988 <intr_enable>
}
ffffffffc0204cf2:	70a2                	ld	ra,40(sp)
ffffffffc0204cf4:	8522                	mv	a0,s0
ffffffffc0204cf6:	7402                	ld	s0,32(sp)
ffffffffc0204cf8:	64e2                	ld	s1,24(sp)
ffffffffc0204cfa:	6145                	addi	sp,sp,48
ffffffffc0204cfc:	8082                	ret
ffffffffc0204cfe:	e42a                	sd	a0,8(sp)
        intr_disable();
ffffffffc0204d00:	c8ffb0ef          	jal	ra,ffffffffc020098e <intr_disable>
        return 1;
ffffffffc0204d04:	6522                	ld	a0,8(sp)
ffffffffc0204d06:	4485                	li	s1,1
ffffffffc0204d08:	bfb1                	j	ffffffffc0204c64 <do_kill+0x22>
        return -E_INVAL;
ffffffffc0204d0a:	5475                	li	s0,-3
ffffffffc0204d0c:	b759                	j	ffffffffc0204c92 <do_kill+0x50>

ffffffffc0204d0e <kernel_thread>:
{
ffffffffc0204d0e:	7129                	addi	sp,sp,-320
ffffffffc0204d10:	fa22                	sd	s0,304(sp)
ffffffffc0204d12:	f626                	sd	s1,296(sp)
ffffffffc0204d14:	f24a                	sd	s2,288(sp)
ffffffffc0204d16:	84ae                	mv	s1,a1
ffffffffc0204d18:	892a                	mv	s2,a0
ffffffffc0204d1a:	8432                	mv	s0,a2
    memset(&tf, 0, sizeof(tf));
ffffffffc0204d1c:	4581                	li	a1,0
ffffffffc0204d1e:	12000613          	li	a2,288
ffffffffc0204d22:	850a                	mv	a0,sp
{
ffffffffc0204d24:	fe06                	sd	ra,312(sp)
    memset(&tf, 0, sizeof(tf));
ffffffffc0204d26:	39c010ef          	jal	ra,ffffffffc02060c2 <memset>
    tf.epc = (uintptr_t)kernel_thread_entry;
ffffffffc0204d2a:	fffff797          	auipc	a5,0xfffff
ffffffffc0204d2e:	66278793          	addi	a5,a5,1634 # ffffffffc020438c <kernel_thread_entry>
    tf.gpr.s0 = (uintptr_t)fn;
ffffffffc0204d32:	e0ca                	sd	s2,64(sp)
    tf.gpr.s1 = (uintptr_t)arg;
ffffffffc0204d34:	e4a6                	sd	s1,72(sp)
    tf.epc = (uintptr_t)kernel_thread_entry;
ffffffffc0204d36:	e63e                	sd	a5,264(sp)
    tf.status = (read_csr(sstatus) | SSTATUS_SPP | SSTATUS_SPIE) & ~SSTATUS_SIE;
ffffffffc0204d38:	100027f3          	csrr	a5,sstatus
ffffffffc0204d3c:	edd7f793          	andi	a5,a5,-291
ffffffffc0204d40:	1207e793          	ori	a5,a5,288
    return do_fork(clone_flags | CLONE_VM, 0, &tf);
ffffffffc0204d44:	860a                	mv	a2,sp
ffffffffc0204d46:	10046513          	ori	a0,s0,256
ffffffffc0204d4a:	4581                	li	a1,0
    tf.status = (read_csr(sstatus) | SSTATUS_SPP | SSTATUS_SPIE) & ~SSTATUS_SIE;
ffffffffc0204d4c:	e23e                	sd	a5,256(sp)
    return do_fork(clone_flags | CLONE_VM, 0, &tf);
ffffffffc0204d4e:	f10ff0ef          	jal	ra,ffffffffc020445e <do_fork>
}
ffffffffc0204d52:	70f2                	ld	ra,312(sp)
ffffffffc0204d54:	7452                	ld	s0,304(sp)
ffffffffc0204d56:	74b2                	ld	s1,296(sp)
ffffffffc0204d58:	7912                	ld	s2,288(sp)
ffffffffc0204d5a:	6131                	addi	sp,sp,320
ffffffffc0204d5c:	8082                	ret

ffffffffc0204d5e <init_main>:
{
ffffffffc0204d5e:	7179                	addi	sp,sp,-48
ffffffffc0204d60:	f406                	sd	ra,40(sp)
ffffffffc0204d62:	f022                	sd	s0,32(sp)
ffffffffc0204d64:	ec26                	sd	s1,24(sp)
ffffffffc0204d66:	e84a                	sd	s2,16(sp)
ffffffffc0204d68:	e44e                	sd	s3,8(sp)
ffffffffc0204d6a:	e052                	sd	s4,0(sp)
ffffffffc0204d6c:	84aa                	mv	s1,a0
    size_t nr_free_pages_store = nr_free_pages();
ffffffffc0204d6e:	d26fd0ef          	jal	ra,ffffffffc0202294 <nr_free_pages>
ffffffffc0204d72:	842a                	mv	s0,a0
    size_t heap_free_store = kmalloc_free_bytes();
ffffffffc0204d74:	984fd0ef          	jal	ra,ffffffffc0201ef8 <kmalloc_free_bytes>
    memset(name, 0, sizeof(name));
ffffffffc0204d78:	4641                	li	a2,16
    cprintf("this initproc, pid = %d, name = \"%s\"\n", current->pid,
ffffffffc0204d7a:	000ae997          	auipc	s3,0xae
ffffffffc0204d7e:	91e9b983          	ld	s3,-1762(s3) # ffffffffc02b2698 <current>
    memset(name, 0, sizeof(name));
ffffffffc0204d82:	4581                	li	a1,0
    size_t heap_free_store = kmalloc_free_bytes();
ffffffffc0204d84:	892a                	mv	s2,a0
    memset(name, 0, sizeof(name));
ffffffffc0204d86:	000ae517          	auipc	a0,0xae
ffffffffc0204d8a:	89250513          	addi	a0,a0,-1902 # ffffffffc02b2618 <name.2>
    cprintf("this initproc, pid = %d, name = \"%s\"\n", current->pid,
ffffffffc0204d8e:	0049aa03          	lw	s4,4(s3)
    memset(name, 0, sizeof(name));
ffffffffc0204d92:	330010ef          	jal	ra,ffffffffc02060c2 <memset>
    return memcpy(name, proc->name, PROC_NAME_LEN);
ffffffffc0204d96:	463d                	li	a2,15
ffffffffc0204d98:	0b498593          	addi	a1,s3,180
ffffffffc0204d9c:	000ae517          	auipc	a0,0xae
ffffffffc0204da0:	87c50513          	addi	a0,a0,-1924 # ffffffffc02b2618 <name.2>
ffffffffc0204da4:	330010ef          	jal	ra,ffffffffc02060d4 <memcpy>
ffffffffc0204da8:	862a                	mv	a2,a0
    cprintf("this initproc, pid = %d, name = \"%s\"\n", current->pid,
ffffffffc0204daa:	85d2                	mv	a1,s4
ffffffffc0204dac:	00003517          	auipc	a0,0x3
ffffffffc0204db0:	c3c50513          	addi	a0,a0,-964 # ffffffffc02079e8 <default_pmm_manager+0xc30>
ffffffffc0204db4:	be0fb0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("To U: \"%s\".\n", (const char *)arg);
ffffffffc0204db8:	85a6                	mv	a1,s1
ffffffffc0204dba:	00003517          	auipc	a0,0x3
ffffffffc0204dbe:	c5650513          	addi	a0,a0,-938 # ffffffffc0207a10 <default_pmm_manager+0xc58>
ffffffffc0204dc2:	bd2fb0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("To U: \"en.., Bye, Bye. :)\"\n");
ffffffffc0204dc6:	00003517          	auipc	a0,0x3
ffffffffc0204dca:	c5a50513          	addi	a0,a0,-934 # ffffffffc0207a20 <default_pmm_manager+0xc68>
ffffffffc0204dce:	bc6fb0ef          	jal	ra,ffffffffc0200194 <cprintf>
    int ret = kernel_thread(user_main, NULL, 0);
ffffffffc0204dd2:	4601                	li	a2,0
ffffffffc0204dd4:	4581                	li	a1,0
ffffffffc0204dd6:	00001517          	auipc	a0,0x1
ffffffffc0204dda:	a1250513          	addi	a0,a0,-1518 # ffffffffc02057e8 <user_main>
ffffffffc0204dde:	f31ff0ef          	jal	ra,ffffffffc0204d0e <kernel_thread>
    if (ret <= 0)
ffffffffc0204de2:	16a05663          	blez	a0,ffffffffc0204f4e <init_main+0x1f0>
    if (code_store != NULL &&
ffffffffc0204de6:	4581                	li	a1,0
ffffffffc0204de8:	4501                	li	a0,0
ffffffffc0204dea:	ca3ff0ef          	jal	ra,ffffffffc0204a8c <do_wait.part.0>
    while ((ret = do_wait(0, NULL)) == 0)
ffffffffc0204dee:	dd65                	beqz	a0,ffffffffc0204de6 <init_main+0x88>
    if (ret != -E_BAD_PROC)
ffffffffc0204df0:	57f9                	li	a5,-2
ffffffffc0204df2:	14f51163          	bne	a0,a5,ffffffffc0204f34 <init_main+0x1d6>
    cprintf("all user-mode processes have quit.\n");
ffffffffc0204df6:	00003517          	auipc	a0,0x3
ffffffffc0204dfa:	ca250513          	addi	a0,a0,-862 # ffffffffc0207a98 <default_pmm_manager+0xce0>
ffffffffc0204dfe:	b96fb0ef          	jal	ra,ffffffffc0200194 <cprintf>
    assert(initproc->cptr == NULL);
ffffffffc0204e02:	000ae797          	auipc	a5,0xae
ffffffffc0204e06:	8a67b783          	ld	a5,-1882(a5) # ffffffffc02b26a8 <initproc>
ffffffffc0204e0a:	7bf8                	ld	a4,240(a5)
ffffffffc0204e0c:	e761                	bnez	a4,ffffffffc0204ed4 <init_main+0x176>
    assert(initproc->yptr == NULL && initproc->optr == NULL);
ffffffffc0204e0e:	7ff8                	ld	a4,248(a5)
ffffffffc0204e10:	e355                	bnez	a4,ffffffffc0204eb4 <init_main+0x156>
ffffffffc0204e12:	1007b703          	ld	a4,256(a5)
ffffffffc0204e16:	ef59                	bnez	a4,ffffffffc0204eb4 <init_main+0x156>
    assert(nr_process == 2);
ffffffffc0204e18:	000ae697          	auipc	a3,0xae
ffffffffc0204e1c:	8986a683          	lw	a3,-1896(a3) # ffffffffc02b26b0 <nr_process>
ffffffffc0204e20:	4709                	li	a4,2
ffffffffc0204e22:	1ae69263          	bne	a3,a4,ffffffffc0204fc6 <init_main+0x268>
    return list->next == list;
ffffffffc0204e26:	000ae717          	auipc	a4,0xae
ffffffffc0204e2a:	80270713          	addi	a4,a4,-2046 # ffffffffc02b2628 <proc_list>
ffffffffc0204e2e:	6714                	ld	a3,8(a4)
    assert(!list_empty(&proc_list));
ffffffffc0204e30:	16e68b63          	beq	a3,a4,ffffffffc0204fa6 <init_main+0x248>
    assert(list_next(&proc_list) == &(initproc->list_link));
ffffffffc0204e34:	0c878613          	addi	a2,a5,200
ffffffffc0204e38:	14c69763          	bne	a3,a2,ffffffffc0204f86 <init_main+0x228>
    assert(list_prev(&proc_list) == &(initproc->list_link));
ffffffffc0204e3c:	6310                	ld	a2,0(a4)
ffffffffc0204e3e:	12d61463          	bne	a2,a3,ffffffffc0204f66 <init_main+0x208>
    assert(list_next(&(initproc->list_link)) == &proc_list);
ffffffffc0204e42:	6bf4                	ld	a3,208(a5)
ffffffffc0204e44:	0ce69863          	bne	a3,a4,ffffffffc0204f14 <init_main+0x1b6>
    assert(list_prev(&(initproc->list_link)) == &proc_list);
ffffffffc0204e48:	67fc                	ld	a5,200(a5)
ffffffffc0204e4a:	0ae79563          	bne	a5,a4,ffffffffc0204ef4 <init_main+0x196>
    size_t free_now = nr_free_pages();
ffffffffc0204e4e:	c46fd0ef          	jal	ra,ffffffffc0202294 <nr_free_pages>
ffffffffc0204e52:	84aa                	mv	s1,a0
    size_t heap_free_now = kmalloc_free_bytes();
ffffffffc0204e54:	8a4fd0ef          	jal	ra,ffffffffc0201ef8 <kmalloc_free_bytes>
ffffffffc0204e58:	89aa                	mv	s3,a0
    cprintf("init memory accounting: pmm=%lu->%lu heap_free=%lu->%lu\n",
ffffffffc0204e5a:	872a                	mv	a4,a0
ffffffffc0204e5c:	86ca                	mv	a3,s2
ffffffffc0204e5e:	8626                	mv	a2,s1
ffffffffc0204e60:	85a2                	mv	a1,s0
ffffffffc0204e62:	00003517          	auipc	a0,0x3
ffffffffc0204e66:	d9650513          	addi	a0,a0,-618 # ffffffffc0207bf8 <default_pmm_manager+0xe40>
ffffffffc0204e6a:	b2afb0ef          	jal	ra,ffffffffc0200194 <cprintf>
    if (nr_free_pages_store * PGSIZE + heap_free_store ==
ffffffffc0204e6e:	00c41693          	slli	a3,s0,0xc
        free_now * PGSIZE + heap_free_now)
ffffffffc0204e72:	00c49793          	slli	a5,s1,0xc
    if (nr_free_pages_store * PGSIZE + heap_free_store ==
ffffffffc0204e76:	96ca                	add	a3,a3,s2
        free_now * PGSIZE + heap_free_now)
ffffffffc0204e78:	97ce                	add	a5,a5,s3
    if (nr_free_pages_store * PGSIZE + heap_free_store ==
ffffffffc0204e7a:	02f68663          	beq	a3,a5,ffffffffc0204ea6 <init_main+0x148>
        cprintf("init memory mismatch: before=%lu after=%lu\n",
ffffffffc0204e7e:	8626                	mv	a2,s1
ffffffffc0204e80:	85a2                	mv	a1,s0
ffffffffc0204e82:	00003517          	auipc	a0,0x3
ffffffffc0204e86:	dd650513          	addi	a0,a0,-554 # ffffffffc0207c58 <default_pmm_manager+0xea0>
ffffffffc0204e8a:	b0afb0ef          	jal	ra,ffffffffc0200194 <cprintf>
    kmonitor(NULL);
ffffffffc0204e8e:	4501                	li	a0,0
ffffffffc0204e90:	c76fb0ef          	jal	ra,ffffffffc0200306 <kmonitor>
}
ffffffffc0204e94:	70a2                	ld	ra,40(sp)
ffffffffc0204e96:	7402                	ld	s0,32(sp)
ffffffffc0204e98:	64e2                	ld	s1,24(sp)
ffffffffc0204e9a:	6942                	ld	s2,16(sp)
ffffffffc0204e9c:	69a2                	ld	s3,8(sp)
ffffffffc0204e9e:	6a02                	ld	s4,0(sp)
ffffffffc0204ea0:	4501                	li	a0,0
ffffffffc0204ea2:	6145                	addi	sp,sp,48
ffffffffc0204ea4:	8082                	ret
        cprintf("init check memory pass.\n");
ffffffffc0204ea6:	00003517          	auipc	a0,0x3
ffffffffc0204eaa:	d9250513          	addi	a0,a0,-622 # ffffffffc0207c38 <default_pmm_manager+0xe80>
ffffffffc0204eae:	ae6fb0ef          	jal	ra,ffffffffc0200194 <cprintf>
ffffffffc0204eb2:	bff1                	j	ffffffffc0204e8e <init_main+0x130>
    assert(initproc->yptr == NULL && initproc->optr == NULL);
ffffffffc0204eb4:	00003697          	auipc	a3,0x3
ffffffffc0204eb8:	c2468693          	addi	a3,a3,-988 # ffffffffc0207ad8 <default_pmm_manager+0xd20>
ffffffffc0204ebc:	00002617          	auipc	a2,0x2
ffffffffc0204ec0:	b4c60613          	addi	a2,a2,-1204 # ffffffffc0206a08 <commands+0x6b0>
ffffffffc0204ec4:	2a100593          	li	a1,673
ffffffffc0204ec8:	00003517          	auipc	a0,0x3
ffffffffc0204ecc:	aa050513          	addi	a0,a0,-1376 # ffffffffc0207968 <default_pmm_manager+0xbb0>
ffffffffc0204ed0:	d7efb0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(initproc->cptr == NULL);
ffffffffc0204ed4:	00003697          	auipc	a3,0x3
ffffffffc0204ed8:	bec68693          	addi	a3,a3,-1044 # ffffffffc0207ac0 <default_pmm_manager+0xd08>
ffffffffc0204edc:	00002617          	auipc	a2,0x2
ffffffffc0204ee0:	b2c60613          	addi	a2,a2,-1236 # ffffffffc0206a08 <commands+0x6b0>
ffffffffc0204ee4:	2a000593          	li	a1,672
ffffffffc0204ee8:	00003517          	auipc	a0,0x3
ffffffffc0204eec:	a8050513          	addi	a0,a0,-1408 # ffffffffc0207968 <default_pmm_manager+0xbb0>
ffffffffc0204ef0:	d5efb0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(list_prev(&(initproc->list_link)) == &proc_list);
ffffffffc0204ef4:	00003697          	auipc	a3,0x3
ffffffffc0204ef8:	cd468693          	addi	a3,a3,-812 # ffffffffc0207bc8 <default_pmm_manager+0xe10>
ffffffffc0204efc:	00002617          	auipc	a2,0x2
ffffffffc0204f00:	b0c60613          	addi	a2,a2,-1268 # ffffffffc0206a08 <commands+0x6b0>
ffffffffc0204f04:	2a800593          	li	a1,680
ffffffffc0204f08:	00003517          	auipc	a0,0x3
ffffffffc0204f0c:	a6050513          	addi	a0,a0,-1440 # ffffffffc0207968 <default_pmm_manager+0xbb0>
ffffffffc0204f10:	d3efb0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(list_next(&(initproc->list_link)) == &proc_list);
ffffffffc0204f14:	00003697          	auipc	a3,0x3
ffffffffc0204f18:	c8468693          	addi	a3,a3,-892 # ffffffffc0207b98 <default_pmm_manager+0xde0>
ffffffffc0204f1c:	00002617          	auipc	a2,0x2
ffffffffc0204f20:	aec60613          	addi	a2,a2,-1300 # ffffffffc0206a08 <commands+0x6b0>
ffffffffc0204f24:	2a700593          	li	a1,679
ffffffffc0204f28:	00003517          	auipc	a0,0x3
ffffffffc0204f2c:	a4050513          	addi	a0,a0,-1472 # ffffffffc0207968 <default_pmm_manager+0xbb0>
ffffffffc0204f30:	d1efb0ef          	jal	ra,ffffffffc020044e <__panic>
        panic("init_main: do_wait failed with error %d.\n", ret);
ffffffffc0204f34:	86aa                	mv	a3,a0
ffffffffc0204f36:	00003617          	auipc	a2,0x3
ffffffffc0204f3a:	b3260613          	addi	a2,a2,-1230 # ffffffffc0207a68 <default_pmm_manager+0xcb0>
ffffffffc0204f3e:	29c00593          	li	a1,668
ffffffffc0204f42:	00003517          	auipc	a0,0x3
ffffffffc0204f46:	a2650513          	addi	a0,a0,-1498 # ffffffffc0207968 <default_pmm_manager+0xbb0>
ffffffffc0204f4a:	d04fb0ef          	jal	ra,ffffffffc020044e <__panic>
        panic("init_main: failed to create user_main.\n");
ffffffffc0204f4e:	00003617          	auipc	a2,0x3
ffffffffc0204f52:	af260613          	addi	a2,a2,-1294 # ffffffffc0207a40 <default_pmm_manager+0xc88>
ffffffffc0204f56:	29200593          	li	a1,658
ffffffffc0204f5a:	00003517          	auipc	a0,0x3
ffffffffc0204f5e:	a0e50513          	addi	a0,a0,-1522 # ffffffffc0207968 <default_pmm_manager+0xbb0>
ffffffffc0204f62:	cecfb0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(list_prev(&proc_list) == &(initproc->list_link));
ffffffffc0204f66:	00003697          	auipc	a3,0x3
ffffffffc0204f6a:	c0268693          	addi	a3,a3,-1022 # ffffffffc0207b68 <default_pmm_manager+0xdb0>
ffffffffc0204f6e:	00002617          	auipc	a2,0x2
ffffffffc0204f72:	a9a60613          	addi	a2,a2,-1382 # ffffffffc0206a08 <commands+0x6b0>
ffffffffc0204f76:	2a600593          	li	a1,678
ffffffffc0204f7a:	00003517          	auipc	a0,0x3
ffffffffc0204f7e:	9ee50513          	addi	a0,a0,-1554 # ffffffffc0207968 <default_pmm_manager+0xbb0>
ffffffffc0204f82:	cccfb0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(list_next(&proc_list) == &(initproc->list_link));
ffffffffc0204f86:	00003697          	auipc	a3,0x3
ffffffffc0204f8a:	bb268693          	addi	a3,a3,-1102 # ffffffffc0207b38 <default_pmm_manager+0xd80>
ffffffffc0204f8e:	00002617          	auipc	a2,0x2
ffffffffc0204f92:	a7a60613          	addi	a2,a2,-1414 # ffffffffc0206a08 <commands+0x6b0>
ffffffffc0204f96:	2a500593          	li	a1,677
ffffffffc0204f9a:	00003517          	auipc	a0,0x3
ffffffffc0204f9e:	9ce50513          	addi	a0,a0,-1586 # ffffffffc0207968 <default_pmm_manager+0xbb0>
ffffffffc0204fa2:	cacfb0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(!list_empty(&proc_list));
ffffffffc0204fa6:	00003697          	auipc	a3,0x3
ffffffffc0204faa:	b7a68693          	addi	a3,a3,-1158 # ffffffffc0207b20 <default_pmm_manager+0xd68>
ffffffffc0204fae:	00002617          	auipc	a2,0x2
ffffffffc0204fb2:	a5a60613          	addi	a2,a2,-1446 # ffffffffc0206a08 <commands+0x6b0>
ffffffffc0204fb6:	2a400593          	li	a1,676
ffffffffc0204fba:	00003517          	auipc	a0,0x3
ffffffffc0204fbe:	9ae50513          	addi	a0,a0,-1618 # ffffffffc0207968 <default_pmm_manager+0xbb0>
ffffffffc0204fc2:	c8cfb0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(nr_process == 2);
ffffffffc0204fc6:	00003697          	auipc	a3,0x3
ffffffffc0204fca:	b4a68693          	addi	a3,a3,-1206 # ffffffffc0207b10 <default_pmm_manager+0xd58>
ffffffffc0204fce:	00002617          	auipc	a2,0x2
ffffffffc0204fd2:	a3a60613          	addi	a2,a2,-1478 # ffffffffc0206a08 <commands+0x6b0>
ffffffffc0204fd6:	2a200593          	li	a1,674
ffffffffc0204fda:	00003517          	auipc	a0,0x3
ffffffffc0204fde:	98e50513          	addi	a0,a0,-1650 # ffffffffc0207968 <default_pmm_manager+0xbb0>
ffffffffc0204fe2:	c6cfb0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc0204fe6 <proc_init>:
{
ffffffffc0204fe6:	7179                	addi	sp,sp,-48
ffffffffc0204fe8:	ec26                	sd	s1,24(sp)
    elm->prev = elm->next = elm;
ffffffffc0204fea:	000ad797          	auipc	a5,0xad
ffffffffc0204fee:	63e78793          	addi	a5,a5,1598 # ffffffffc02b2628 <proc_list>
ffffffffc0204ff2:	f406                	sd	ra,40(sp)
ffffffffc0204ff4:	f022                	sd	s0,32(sp)
ffffffffc0204ff6:	e84a                	sd	s2,16(sp)
ffffffffc0204ff8:	e44e                	sd	s3,8(sp)
ffffffffc0204ffa:	000a9497          	auipc	s1,0xa9
ffffffffc0204ffe:	61e48493          	addi	s1,s1,1566 # ffffffffc02ae618 <hash_list>
ffffffffc0205002:	e79c                	sd	a5,8(a5)
ffffffffc0205004:	e39c                	sd	a5,0(a5)
    for (int i = 0; i < HASH_LIST_SIZE; i++) {
ffffffffc0205006:	000ad717          	auipc	a4,0xad
ffffffffc020500a:	61270713          	addi	a4,a4,1554 # ffffffffc02b2618 <name.2>
ffffffffc020500e:	87a6                	mv	a5,s1
ffffffffc0205010:	e79c                	sd	a5,8(a5)
ffffffffc0205012:	e39c                	sd	a5,0(a5)
ffffffffc0205014:	07c1                	addi	a5,a5,16
ffffffffc0205016:	fee79de3          	bne	a5,a4,ffffffffc0205010 <proc_init+0x2a>
    if ((idleproc = alloc_proc()) == NULL) {
ffffffffc020501a:	b7aff0ef          	jal	ra,ffffffffc0204394 <alloc_proc>
ffffffffc020501e:	000ad917          	auipc	s2,0xad
ffffffffc0205022:	68290913          	addi	s2,s2,1666 # ffffffffc02b26a0 <idleproc>
ffffffffc0205026:	00a93023          	sd	a0,0(s2)
ffffffffc020502a:	10050363          	beqz	a0,ffffffffc0205130 <proc_init+0x14a>
    idleproc->state = PROC_RUNNABLE;
ffffffffc020502e:	4789                	li	a5,2
ffffffffc0205030:	e11c                	sd	a5,0(a0)
    idleproc->kstack = (uintptr_t)bootstack;
ffffffffc0205032:	00004797          	auipc	a5,0x4
ffffffffc0205036:	fce78793          	addi	a5,a5,-50 # ffffffffc0209000 <bootstack>
    idleproc->need_resched = 1;
ffffffffc020503a:	4405                	li	s0,1
    idleproc->kstack = (uintptr_t)bootstack;
ffffffffc020503c:	e91c                	sd	a5,16(a0)
    memset(proc->name, 0, sizeof(proc->name));
ffffffffc020503e:	0b450993          	addi	s3,a0,180
    idleproc->pgdir = boot_pgdir_pa;
ffffffffc0205042:	000ad797          	auipc	a5,0xad
ffffffffc0205046:	6267b783          	ld	a5,1574(a5) # ffffffffc02b2668 <boot_pgdir_pa>
ffffffffc020504a:	f55c                	sd	a5,168(a0)
    idleproc->need_resched = 1;
ffffffffc020504c:	ed00                	sd	s0,24(a0)
    memset(proc->name, 0, sizeof(proc->name));
ffffffffc020504e:	4641                	li	a2,16
ffffffffc0205050:	4581                	li	a1,0
    idleproc->runs = 0;
ffffffffc0205052:	00052423          	sw	zero,8(a0)
    memset(proc->name, 0, sizeof(proc->name));
ffffffffc0205056:	854e                	mv	a0,s3
ffffffffc0205058:	06a010ef          	jal	ra,ffffffffc02060c2 <memset>
    return memcpy(proc->name, name, PROC_NAME_LEN);
ffffffffc020505c:	463d                	li	a2,15
ffffffffc020505e:	00003597          	auipc	a1,0x3
ffffffffc0205062:	c4a58593          	addi	a1,a1,-950 # ffffffffc0207ca8 <default_pmm_manager+0xef0>
ffffffffc0205066:	854e                	mv	a0,s3
ffffffffc0205068:	06c010ef          	jal	ra,ffffffffc02060d4 <memcpy>
    current = idleproc;
ffffffffc020506c:	00093783          	ld	a5,0(s2)
    int pid = kernel_thread(init_main, "Hello world!!", 0);
ffffffffc0205070:	4601                	li	a2,0
ffffffffc0205072:	00003597          	auipc	a1,0x3
ffffffffc0205076:	c3e58593          	addi	a1,a1,-962 # ffffffffc0207cb0 <default_pmm_manager+0xef8>
ffffffffc020507a:	00000517          	auipc	a0,0x0
ffffffffc020507e:	ce450513          	addi	a0,a0,-796 # ffffffffc0204d5e <init_main>
    current = idleproc;
ffffffffc0205082:	000ad717          	auipc	a4,0xad
ffffffffc0205086:	60f73b23          	sd	a5,1558(a4) # ffffffffc02b2698 <current>
    nr_process = 1;
ffffffffc020508a:	000ad797          	auipc	a5,0xad
ffffffffc020508e:	6287a323          	sw	s0,1574(a5) # ffffffffc02b26b0 <nr_process>
    int pid = kernel_thread(init_main, "Hello world!!", 0);
ffffffffc0205092:	c7dff0ef          	jal	ra,ffffffffc0204d0e <kernel_thread>
ffffffffc0205096:	842a                	mv	s0,a0
    if (pid <= 0) {
ffffffffc0205098:	0aa05863          	blez	a0,ffffffffc0205148 <proc_init+0x162>
    if (0 < pid && pid < MAX_PID)
ffffffffc020509c:	6789                	lui	a5,0x2
ffffffffc020509e:	fff5071b          	addiw	a4,a0,-1
ffffffffc02050a2:	17f9                	addi	a5,a5,-2
ffffffffc02050a4:	2501                	sext.w	a0,a0
ffffffffc02050a6:	02e7e363          	bltu	a5,a4,ffffffffc02050cc <proc_init+0xe6>
        list_entry_t *list = hash_list + pid_hashfn(pid), *le = list;
ffffffffc02050aa:	45a9                	li	a1,10
ffffffffc02050ac:	371000ef          	jal	ra,ffffffffc0205c1c <hash32>
ffffffffc02050b0:	02051793          	slli	a5,a0,0x20
ffffffffc02050b4:	01c7d693          	srli	a3,a5,0x1c
ffffffffc02050b8:	96a6                	add	a3,a3,s1
ffffffffc02050ba:	87b6                	mv	a5,a3
        while ((le = list_next(le)) != list)
ffffffffc02050bc:	a029                	j	ffffffffc02050c6 <proc_init+0xe0>
            if (proc->pid == pid)
ffffffffc02050be:	f2c7a703          	lw	a4,-212(a5) # 1f2c <_binary_obj___user_faultread_out_size-0x83dc>
ffffffffc02050c2:	02e40963          	beq	s0,a4,ffffffffc02050f4 <proc_init+0x10e>
    return listelm->next;
ffffffffc02050c6:	679c                	ld	a5,8(a5)
        while ((le = list_next(le)) != list)
ffffffffc02050c8:	fef69be3          	bne	a3,a5,ffffffffc02050be <proc_init+0xd8>
    initproc = find_proc(pid);
ffffffffc02050cc:	000ad797          	auipc	a5,0xad
ffffffffc02050d0:	5c07be23          	sd	zero,1500(a5) # ffffffffc02b26a8 <initproc>
    assert(initproc != NULL && initproc->pid == 1);
ffffffffc02050d4:	00003697          	auipc	a3,0x3
ffffffffc02050d8:	c0c68693          	addi	a3,a3,-1012 # ffffffffc0207ce0 <default_pmm_manager+0xf28>
ffffffffc02050dc:	00002617          	auipc	a2,0x2
ffffffffc02050e0:	92c60613          	addi	a2,a2,-1748 # ffffffffc0206a08 <commands+0x6b0>
ffffffffc02050e4:	24a00593          	li	a1,586
ffffffffc02050e8:	00003517          	auipc	a0,0x3
ffffffffc02050ec:	88050513          	addi	a0,a0,-1920 # ffffffffc0207968 <default_pmm_manager+0xbb0>
ffffffffc02050f0:	b5efb0ef          	jal	ra,ffffffffc020044e <__panic>
            struct proc_struct *proc = le2proc(le, hash_link);
ffffffffc02050f4:	f2878713          	addi	a4,a5,-216
    initproc = find_proc(pid);
ffffffffc02050f8:	000ad697          	auipc	a3,0xad
ffffffffc02050fc:	5ae6b823          	sd	a4,1456(a3) # ffffffffc02b26a8 <initproc>
    assert(initproc != NULL && initproc->pid == 1);
ffffffffc0205100:	4705                	li	a4,1
ffffffffc0205102:	fce419e3          	bne	s0,a4,ffffffffc02050d4 <proc_init+0xee>
    memset(proc->name, 0, sizeof(proc->name));
ffffffffc0205106:	fdc78413          	addi	s0,a5,-36
ffffffffc020510a:	4641                	li	a2,16
ffffffffc020510c:	4581                	li	a1,0
ffffffffc020510e:	8522                	mv	a0,s0
ffffffffc0205110:	7b3000ef          	jal	ra,ffffffffc02060c2 <memset>
    return memcpy(proc->name, name, PROC_NAME_LEN);
ffffffffc0205114:	8522                	mv	a0,s0
}
ffffffffc0205116:	7402                	ld	s0,32(sp)
ffffffffc0205118:	70a2                	ld	ra,40(sp)
ffffffffc020511a:	64e2                	ld	s1,24(sp)
ffffffffc020511c:	6942                	ld	s2,16(sp)
ffffffffc020511e:	69a2                	ld	s3,8(sp)
    return memcpy(proc->name, name, PROC_NAME_LEN);
ffffffffc0205120:	463d                	li	a2,15
ffffffffc0205122:	00003597          	auipc	a1,0x3
ffffffffc0205126:	be658593          	addi	a1,a1,-1050 # ffffffffc0207d08 <default_pmm_manager+0xf50>
}
ffffffffc020512a:	6145                	addi	sp,sp,48
    return memcpy(proc->name, name, PROC_NAME_LEN);
ffffffffc020512c:	7a90006f          	j	ffffffffc02060d4 <memcpy>
        panic("cannot allocate idleproc.\n");
ffffffffc0205130:	00003617          	auipc	a2,0x3
ffffffffc0205134:	b5860613          	addi	a2,a2,-1192 # ffffffffc0207c88 <default_pmm_manager+0xed0>
ffffffffc0205138:	23900593          	li	a1,569
ffffffffc020513c:	00003517          	auipc	a0,0x3
ffffffffc0205140:	82c50513          	addi	a0,a0,-2004 # ffffffffc0207968 <default_pmm_manager+0xbb0>
ffffffffc0205144:	b0afb0ef          	jal	ra,ffffffffc020044e <__panic>
        panic("cannot create initproc.\n");
ffffffffc0205148:	00003617          	auipc	a2,0x3
ffffffffc020514c:	b7860613          	addi	a2,a2,-1160 # ffffffffc0207cc0 <default_pmm_manager+0xf08>
ffffffffc0205150:	24700593          	li	a1,583
ffffffffc0205154:	00003517          	auipc	a0,0x3
ffffffffc0205158:	81450513          	addi	a0,a0,-2028 # ffffffffc0207968 <default_pmm_manager+0xbb0>
ffffffffc020515c:	af2fb0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc0205160 <cpu_idle>:
cpu_idle(void) {
ffffffffc0205160:	1141                	addi	sp,sp,-16
ffffffffc0205162:	e022                	sd	s0,0(sp)
ffffffffc0205164:	e406                	sd	ra,8(sp)
ffffffffc0205166:	000ad417          	auipc	s0,0xad
ffffffffc020516a:	53240413          	addi	s0,s0,1330 # ffffffffc02b2698 <current>
        if (current->need_resched) {
ffffffffc020516e:	6018                	ld	a4,0(s0)
ffffffffc0205170:	6f1c                	ld	a5,24(a4)
ffffffffc0205172:	dffd                	beqz	a5,ffffffffc0205170 <cpu_idle+0x10>
            schedule();
ffffffffc0205174:	035000ef          	jal	ra,ffffffffc02059a8 <schedule>
ffffffffc0205178:	bfdd                	j	ffffffffc020516e <cpu_idle+0xe>

ffffffffc020517a <proc_run>:
proc_run(struct proc_struct *proc) {
ffffffffc020517a:	7179                	addi	sp,sp,-48
ffffffffc020517c:	ec4a                	sd	s2,24(sp)
    if (proc != current) {
ffffffffc020517e:	000ad917          	auipc	s2,0xad
ffffffffc0205182:	51a90913          	addi	s2,s2,1306 # ffffffffc02b2698 <current>
proc_run(struct proc_struct *proc) {
ffffffffc0205186:	f026                	sd	s1,32(sp)
    if (proc != current) {
ffffffffc0205188:	00093483          	ld	s1,0(s2)
proc_run(struct proc_struct *proc) {
ffffffffc020518c:	f406                	sd	ra,40(sp)
ffffffffc020518e:	e84e                	sd	s3,16(sp)
    if (proc != current) {
ffffffffc0205190:	02a48a63          	beq	s1,a0,ffffffffc02051c4 <proc_run+0x4a>
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0205194:	100027f3          	csrr	a5,sstatus
ffffffffc0205198:	8b89                	andi	a5,a5,2
    return 0;
ffffffffc020519a:	4981                	li	s3,0
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc020519c:	e3a9                	bnez	a5,ffffffffc02051de <proc_run+0x64>
            write_csr(satp, ((uintptr_t)SATP_MODE_SV39 << 60) |
ffffffffc020519e:	755c                	ld	a5,168(a0)
ffffffffc02051a0:	577d                	li	a4,-1
ffffffffc02051a2:	177e                	slli	a4,a4,0x3f
ffffffffc02051a4:	83b1                	srli	a5,a5,0xc
            current = proc;
ffffffffc02051a6:	00a93023          	sd	a0,0(s2)
            write_csr(satp, ((uintptr_t)SATP_MODE_SV39 << 60) |
ffffffffc02051aa:	8fd9                	or	a5,a5,a4
ffffffffc02051ac:	18079073          	csrw	satp,a5
    asm volatile("sfence.vma");
ffffffffc02051b0:	12000073          	sfence.vma
            switch_to(&(prev->context), &(next->context));
ffffffffc02051b4:	03050593          	addi	a1,a0,48
ffffffffc02051b8:	03048513          	addi	a0,s1,48
ffffffffc02051bc:	702000ef          	jal	ra,ffffffffc02058be <switch_to>
    if (flag)
ffffffffc02051c0:	00099863          	bnez	s3,ffffffffc02051d0 <proc_run+0x56>
}
ffffffffc02051c4:	70a2                	ld	ra,40(sp)
ffffffffc02051c6:	7482                	ld	s1,32(sp)
ffffffffc02051c8:	6962                	ld	s2,24(sp)
ffffffffc02051ca:	69c2                	ld	s3,16(sp)
ffffffffc02051cc:	6145                	addi	sp,sp,48
ffffffffc02051ce:	8082                	ret
ffffffffc02051d0:	70a2                	ld	ra,40(sp)
ffffffffc02051d2:	7482                	ld	s1,32(sp)
ffffffffc02051d4:	6962                	ld	s2,24(sp)
ffffffffc02051d6:	69c2                	ld	s3,16(sp)
ffffffffc02051d8:	6145                	addi	sp,sp,48
        intr_enable();
ffffffffc02051da:	faefb06f          	j	ffffffffc0200988 <intr_enable>
ffffffffc02051de:	e42a                	sd	a0,8(sp)
        intr_disable();
ffffffffc02051e0:	faefb0ef          	jal	ra,ffffffffc020098e <intr_disable>
        return 1;
ffffffffc02051e4:	6522                	ld	a0,8(sp)
ffffffffc02051e6:	4985                	li	s3,1
ffffffffc02051e8:	bf5d                	j	ffffffffc020519e <proc_run+0x24>

ffffffffc02051ea <do_execve>:
    struct mm_struct *mm = current->mm;
ffffffffc02051ea:	000ad797          	auipc	a5,0xad
ffffffffc02051ee:	4ae78793          	addi	a5,a5,1198 # ffffffffc02b2698 <current>
ffffffffc02051f2:	639c                	ld	a5,0(a5)
{
ffffffffc02051f4:	7169                	addi	sp,sp,-304
ffffffffc02051f6:	fdd6                	sd	s5,248(sp)
ffffffffc02051f8:	f606                	sd	ra,296(sp)
ffffffffc02051fa:	f222                	sd	s0,288(sp)
ffffffffc02051fc:	ee26                	sd	s1,280(sp)
ffffffffc02051fe:	ea4a                	sd	s2,272(sp)
ffffffffc0205200:	e64e                	sd	s3,264(sp)
ffffffffc0205202:	e252                	sd	s4,256(sp)
ffffffffc0205204:	f9da                	sd	s6,240(sp)
ffffffffc0205206:	f5de                	sd	s7,232(sp)
ffffffffc0205208:	f1e2                	sd	s8,224(sp)
ffffffffc020520a:	ede6                	sd	s9,216(sp)
ffffffffc020520c:	e9ea                	sd	s10,208(sp)
ffffffffc020520e:	e5ee                	sd	s11,200(sp)
    struct mm_struct *mm = current->mm;
ffffffffc0205210:	0287ba83          	ld	s5,40(a5)
    if (name == NULL || binary == NULL || size == 0 || len == 0)
ffffffffc0205214:	4c050863          	beqz	a0,ffffffffc02056e4 <do_execve+0x4fa>
ffffffffc0205218:	84b2                	mv	s1,a2
ffffffffc020521a:	4c060563          	beqz	a2,ffffffffc02056e4 <do_execve+0x4fa>
ffffffffc020521e:	89b6                	mv	s3,a3
ffffffffc0205220:	4c068263          	beqz	a3,ffffffffc02056e4 <do_execve+0x4fa>
ffffffffc0205224:	842e                	mv	s0,a1
ffffffffc0205226:	4a058f63          	beqz	a1,ffffffffc02056e4 <do_execve+0x4fa>
ffffffffc020522a:	892a                	mv	s2,a0
    memset(local_name, 0, sizeof(local_name));
ffffffffc020522c:	4641                	li	a2,16
ffffffffc020522e:	4581                	li	a1,0
ffffffffc0205230:	1828                	addi	a0,sp,56
ffffffffc0205232:	691000ef          	jal	ra,ffffffffc02060c2 <memset>
    size_t name_len = len > PROC_NAME_LEN ? PROC_NAME_LEN : len;
ffffffffc0205236:	47bd                	li	a5,15
ffffffffc0205238:	86a2                	mv	a3,s0
ffffffffc020523a:	4287e863          	bltu	a5,s0,ffffffffc020566a <do_execve+0x480>
    if (!copy_from_user(mm, local_name, name, name_len, 0))
ffffffffc020523e:	4701                	li	a4,0
ffffffffc0205240:	864a                	mv	a2,s2
ffffffffc0205242:	182c                	addi	a1,sp,56
ffffffffc0205244:	8556                	mv	a0,s5
ffffffffc0205246:	80eff0ef          	jal	ra,ffffffffc0204254 <copy_from_user>
ffffffffc020524a:	48050d63          	beqz	a0,ffffffffc02056e4 <do_execve+0x4fa>
        if (!user_mem_check(mm, (uintptr_t)binary, size, 0))
ffffffffc020524e:	4681                	li	a3,0
ffffffffc0205250:	864e                	mv	a2,s3
ffffffffc0205252:	85a6                	mv	a1,s1
    if (mm != NULL)
ffffffffc0205254:	420a8c63          	beqz	s5,ffffffffc020568c <do_execve+0x4a2>
        if (!user_mem_check(mm, (uintptr_t)binary, size, 0))
ffffffffc0205258:	8556                	mv	a0,s5
ffffffffc020525a:	e8bfe0ef          	jal	ra,ffffffffc02040e4 <user_mem_check>
ffffffffc020525e:	48050363          	beqz	a0,ffffffffc02056e4 <do_execve+0x4fa>
        npages = (size - 1) / PGSIZE + 1;
ffffffffc0205262:	fff98793          	addi	a5,s3,-1
ffffffffc0205266:	83b1                	srli	a5,a5,0xc
ffffffffc0205268:	0785                	addi	a5,a5,1
        staged = alloc_pages(npages);
ffffffffc020526a:	853e                	mv	a0,a5
        npages = (size - 1) / PGSIZE + 1;
ffffffffc020526c:	f03e                	sd	a5,32(sp)
        staged = alloc_pages(npages);
ffffffffc020526e:	fa9fc0ef          	jal	ra,ffffffffc0202216 <alloc_pages>
ffffffffc0205272:	ec2a                	sd	a0,24(sp)
        if (staged == NULL)
ffffffffc0205274:	48050763          	beqz	a0,ffffffffc0205702 <do_execve+0x518>
    return page - pages + nbase;
ffffffffc0205278:	000ad697          	auipc	a3,0xad
ffffffffc020527c:	4086b683          	ld	a3,1032(a3) # ffffffffc02b2680 <pages>
ffffffffc0205280:	40d506b3          	sub	a3,a0,a3
ffffffffc0205284:	8699                	srai	a3,a3,0x6
    return KADDR(page2pa(page));
ffffffffc0205286:	597d                	li	s2,-1
    return page - pages + nbase;
ffffffffc0205288:	00003417          	auipc	s0,0x3
ffffffffc020528c:	f4843403          	ld	s0,-184(s0) # ffffffffc02081d0 <nbase>
ffffffffc0205290:	96a2                	add	a3,a3,s0
    return KADDR(page2pa(page));
ffffffffc0205292:	00c95793          	srli	a5,s2,0xc
ffffffffc0205296:	8ff5                	and	a5,a5,a3
ffffffffc0205298:	000ad717          	auipc	a4,0xad
ffffffffc020529c:	3e073703          	ld	a4,992(a4) # ffffffffc02b2678 <npage>
    return page2ppn(page) << PGSHIFT;
ffffffffc02052a0:	06b2                	slli	a3,a3,0xc
    return KADDR(page2pa(page));
ffffffffc02052a2:	46e7f463          	bgeu	a5,a4,ffffffffc020570a <do_execve+0x520>
ffffffffc02052a6:	000ad417          	auipc	s0,0xad
ffffffffc02052aa:	3ea43403          	ld	s0,1002(s0) # ffffffffc02b2690 <va_pa_offset>
ffffffffc02052ae:	9436                	add	s0,s0,a3
        if (!copy_from_user(mm, image, binary, size, 0))
ffffffffc02052b0:	4701                	li	a4,0
ffffffffc02052b2:	86ce                	mv	a3,s3
ffffffffc02052b4:	8626                	mv	a2,s1
ffffffffc02052b6:	85a2                	mv	a1,s0
ffffffffc02052b8:	8556                	mv	a0,s5
ffffffffc02052ba:	f9bfe0ef          	jal	ra,ffffffffc0204254 <copy_from_user>
ffffffffc02052be:	e022                	sd	s0,0(sp)
ffffffffc02052c0:	40050e63          	beqz	a0,ffffffffc02056dc <do_execve+0x4f2>
        current->mm = NULL;
ffffffffc02052c4:	000ad797          	auipc	a5,0xad
ffffffffc02052c8:	3d478793          	addi	a5,a5,980 # ffffffffc02b2698 <current>
ffffffffc02052cc:	6398                	ld	a4,0(a5)
        current->pgdir = boot_pgdir_pa;
ffffffffc02052ce:	000ad697          	auipc	a3,0xad
ffffffffc02052d2:	39a6b683          	ld	a3,922(a3) # ffffffffc02b2668 <boot_pgdir_pa>
        write_csr(satp, ((uintptr_t)SATP_MODE_SV39 << 60) |
ffffffffc02052d6:	00c6d793          	srli	a5,a3,0xc
ffffffffc02052da:	197e                	slli	s2,s2,0x3f
        current->mm = NULL;
ffffffffc02052dc:	02073423          	sd	zero,40(a4)
        current->pgdir = boot_pgdir_pa;
ffffffffc02052e0:	f754                	sd	a3,168(a4)
        write_csr(satp, ((uintptr_t)SATP_MODE_SV39 << 60) |
ffffffffc02052e2:	0127e933          	or	s2,a5,s2
ffffffffc02052e6:	18091073          	csrw	satp,s2
    asm volatile("sfence.vma");
ffffffffc02052ea:	12000073          	sfence.vma
ffffffffc02052ee:	030aa783          	lw	a5,48(s5) # ffffffff80000030 <_binary_obj___user_exit_out_size+0xffffffff7fff4798>
ffffffffc02052f2:	fff7871b          	addiw	a4,a5,-1
ffffffffc02052f6:	02eaa823          	sw	a4,48(s5)
        if (mm_count_dec(mm) == 0)
ffffffffc02052fa:	36070f63          	beqz	a4,ffffffffc0205678 <do_execve+0x48e>
    if (binary == NULL || size < sizeof(struct elfhdr))
ffffffffc02052fe:	3e040963          	beqz	s0,ffffffffc02056f0 <do_execve+0x506>
ffffffffc0205302:	03f00793          	li	a5,63
ffffffffc0205306:	3f37f563          	bgeu	a5,s3,ffffffffc02056f0 <do_execve+0x506>
    memcpy(&elf, binary, sizeof(struct elfhdr));
ffffffffc020530a:	04000613          	li	a2,64
ffffffffc020530e:	85a2                	mv	a1,s0
ffffffffc0205310:	0108                	addi	a0,sp,128
ffffffffc0205312:	5c3000ef          	jal	ra,ffffffffc02060d4 <memcpy>
        elf.e_elf[1] != 1 ||  // ELFDATA2LSB
ffffffffc0205316:	678a                	ld	a5,128(sp)
    if (elf.e_magic != ELF_MAGIC ||
ffffffffc0205318:	00003717          	auipc	a4,0x3
ffffffffc020531c:	ec073703          	ld	a4,-320(a4) # ffffffffc02081d8 <nbase+0x8>
        elf.e_elf[1] != 1 ||  // ELFDATA2LSB
ffffffffc0205320:	07a2                	slli	a5,a5,0x8
ffffffffc0205322:	83a1                	srli	a5,a5,0x8
    if (elf.e_magic != ELF_MAGIC ||
ffffffffc0205324:	3ce79663          	bne	a5,a4,ffffffffc02056f0 <do_execve+0x506>
        elf.e_machine != 243 ||  // EM_RISCV
ffffffffc0205328:	100f37b7          	lui	a5,0x100f3
ffffffffc020532c:	674a                	ld	a4,144(sp)
ffffffffc020532e:	0792                	slli	a5,a5,0x4
ffffffffc0205330:	0789                	addi	a5,a5,2
ffffffffc0205332:	3af71f63          	bne	a4,a5,ffffffffc02056f0 <do_execve+0x506>
        elf.e_ehsize != sizeof(struct elfhdr) ||
ffffffffc0205336:	774a                	ld	a4,176(sp)
ffffffffc0205338:	5a7d                	li	s4,-1
ffffffffc020533a:	020a1793          	slli	a5,s4,0x20
ffffffffc020533e:	8f7d                	and	a4,a4,a5
ffffffffc0205340:	0e0017b7          	lui	a5,0xe001
ffffffffc0205344:	07ea                	slli	a5,a5,0x1a
ffffffffc0205346:	3af71263          	bne	a4,a5,ffffffffc02056ea <do_execve+0x500>
        elf.e_phnum == 0 ||
ffffffffc020534a:	0b815703          	lhu	a4,184(sp)
        elf.e_phentsize != sizeof(struct proghdr) ||
ffffffffc020534e:	38070e63          	beqz	a4,ffffffffc02056ea <do_execve+0x500>
        elf.e_phoff > size ||
ffffffffc0205352:	778a                	ld	a5,160(sp)
        elf.e_phnum == 0 ||
ffffffffc0205354:	38f9eb63          	bltu	s3,a5,ffffffffc02056ea <do_execve+0x500>
        elf.e_phnum > (size - elf.e_phoff) / sizeof(struct proghdr))
ffffffffc0205358:	40f987b3          	sub	a5,s3,a5
ffffffffc020535c:	03800693          	li	a3,56
ffffffffc0205360:	02d7d7b3          	divu	a5,a5,a3
        elf.e_phoff > size ||
ffffffffc0205364:	38e7e363          	bltu	a5,a4,ffffffffc02056ea <do_execve+0x500>
    if ((mm = mm_create()) == NULL)
ffffffffc0205368:	eb4fe0ef          	jal	ra,ffffffffc0203a1c <mm_create>
ffffffffc020536c:	842a                	mv	s0,a0
ffffffffc020536e:	38050763          	beqz	a0,ffffffffc02056fc <do_execve+0x512>
    if ((page = alloc_page()) == NULL)
ffffffffc0205372:	4505                	li	a0,1
ffffffffc0205374:	ea3fc0ef          	jal	ra,ffffffffc0202216 <alloc_pages>
ffffffffc0205378:	34050c63          	beqz	a0,ffffffffc02056d0 <do_execve+0x4e6>
    return page - pages + nbase;
ffffffffc020537c:	000adc17          	auipc	s8,0xad
ffffffffc0205380:	304c0c13          	addi	s8,s8,772 # ffffffffc02b2680 <pages>
ffffffffc0205384:	000c3683          	ld	a3,0(s8)
    return KADDR(page2pa(page));
ffffffffc0205388:	000adb97          	auipc	s7,0xad
ffffffffc020538c:	2f0b8b93          	addi	s7,s7,752 # ffffffffc02b2678 <npage>
    return page - pages + nbase;
ffffffffc0205390:	00003b17          	auipc	s6,0x3
ffffffffc0205394:	e40b3b03          	ld	s6,-448(s6) # ffffffffc02081d0 <nbase>
ffffffffc0205398:	40d506b3          	sub	a3,a0,a3
ffffffffc020539c:	8699                	srai	a3,a3,0x6
    return KADDR(page2pa(page));
ffffffffc020539e:	000bb783          	ld	a5,0(s7)
    return page - pages + nbase;
ffffffffc02053a2:	96da                	add	a3,a3,s6
    return KADDR(page2pa(page));
ffffffffc02053a4:	00ca5a13          	srli	s4,s4,0xc
ffffffffc02053a8:	0146f733          	and	a4,a3,s4
    return page2ppn(page) << PGSHIFT;
ffffffffc02053ac:	06b2                	slli	a3,a3,0xc
    return KADDR(page2pa(page));
ffffffffc02053ae:	34f77e63          	bgeu	a4,a5,ffffffffc020570a <do_execve+0x520>
ffffffffc02053b2:	000adc97          	auipc	s9,0xad
ffffffffc02053b6:	2dec8c93          	addi	s9,s9,734 # ffffffffc02b2690 <va_pa_offset>
ffffffffc02053ba:	000cb483          	ld	s1,0(s9)
    memcpy(pgdir, boot_pgdir_va, PGSIZE);
ffffffffc02053be:	6605                	lui	a2,0x1
ffffffffc02053c0:	000ad597          	auipc	a1,0xad
ffffffffc02053c4:	2b05b583          	ld	a1,688(a1) # ffffffffc02b2670 <boot_pgdir_va>
ffffffffc02053c8:	94b6                	add	s1,s1,a3
ffffffffc02053ca:	8526                	mv	a0,s1
ffffffffc02053cc:	509000ef          	jal	ra,ffffffffc02060d4 <memcpy>
    for (uint16_t i = 0; i < elf.e_phnum; i++)
ffffffffc02053d0:	0b815783          	lhu	a5,184(sp)
    mm->pgdir = pgdir;
ffffffffc02053d4:	ec04                	sd	s1,24(s0)
    for (uint16_t i = 0; i < elf.e_phnum; i++)
ffffffffc02053d6:	1a078663          	beqz	a5,ffffffffc0205582 <do_execve+0x398>
    bool entry_found = 0;
ffffffffc02053da:	f402                	sd	zero,40(sp)
    for (uint16_t i = 0; i < elf.e_phnum; i++)
ffffffffc02053dc:	4481                	li	s1,0
        size_t ph_off = elf.e_phoff + (size_t)i * sizeof(struct proghdr);
ffffffffc02053de:	778a                	ld	a5,160(sp)
ffffffffc02053e0:	00349593          	slli	a1,s1,0x3
ffffffffc02053e4:	8d85                	sub	a1,a1,s1
ffffffffc02053e6:	058e                	slli	a1,a1,0x3
ffffffffc02053e8:	95be                	add	a1,a1,a5
        memcpy(&ph, binary + ph_off, sizeof(struct proghdr));
ffffffffc02053ea:	6782                	ld	a5,0(sp)
ffffffffc02053ec:	03800613          	li	a2,56
ffffffffc02053f0:	00a8                	addi	a0,sp,72
ffffffffc02053f2:	95be                	add	a1,a1,a5
ffffffffc02053f4:	4e1000ef          	jal	ra,ffffffffc02060d4 <memcpy>
        if (ph.p_type != ELF_PT_LOAD)
ffffffffc02053f8:	4626                	lw	a2,72(sp)
ffffffffc02053fa:	4505                	li	a0,1
ffffffffc02053fc:	1ca61663          	bne	a2,a0,ffffffffc02055c8 <do_execve+0x3de>
        if (ph.p_filesz > ph.p_memsz)
ffffffffc0205400:	75a6                	ld	a1,104(sp)
ffffffffc0205402:	77c6                	ld	a5,112(sp)
ffffffffc0205404:	16b7ef63          	bltu	a5,a1,ffffffffc0205582 <do_execve+0x398>
        if (ph.p_memsz == 0)
ffffffffc0205408:	1c078063          	beqz	a5,ffffffffc02055c8 <do_execve+0x3de>
        if (ph.p_offset > size || ph.p_filesz > size - ph.p_offset)
ffffffffc020540c:	6746                	ld	a4,80(sp)
ffffffffc020540e:	16e9ea63          	bltu	s3,a4,ffffffffc0205582 <do_execve+0x398>
ffffffffc0205412:	40e986b3          	sub	a3,s3,a4
ffffffffc0205416:	16b6e663          	bltu	a3,a1,ffffffffc0205582 <do_execve+0x398>
        if (ph.p_align > 1)
ffffffffc020541a:	76e6                	ld	a3,120(sp)
ffffffffc020541c:	00d57e63          	bgeu	a0,a3,ffffffffc0205438 <do_execve+0x24e>
            if ((ph.p_align & (ph.p_align - 1)) != 0 ||
ffffffffc0205420:	fff68513          	addi	a0,a3,-1
ffffffffc0205424:	8d75                	and	a0,a0,a3
ffffffffc0205426:	14051e63          	bnez	a0,ffffffffc0205582 <do_execve+0x398>
                (ph.p_va % ph.p_align) != (ph.p_offset % ph.p_align))
ffffffffc020542a:	6566                	ld	a0,88(sp)
ffffffffc020542c:	02d77733          	remu	a4,a4,a3
ffffffffc0205430:	02d576b3          	remu	a3,a0,a3
            if ((ph.p_align & (ph.p_align - 1)) != 0 ||
ffffffffc0205434:	14e69763          	bne	a3,a4,ffffffffc0205582 <do_execve+0x398>
        if ((ph.p_flags & (ELF_PF_R | ELF_PF_W | ELF_PF_X)) == 0)
ffffffffc0205438:	4736                	lw	a4,76(sp)
ffffffffc020543a:	00777693          	andi	a3,a4,7
ffffffffc020543e:	14068263          	beqz	a3,ffffffffc0205582 <do_execve+0x398>
        if (ph.p_flags & ELF_PF_R)
ffffffffc0205442:	00477693          	andi	a3,a4,4
        uint32_t perm = PTE_U;
ffffffffc0205446:	4dc1                	li	s11,16
        if (ph.p_flags & ELF_PF_R)
ffffffffc0205448:	c299                	beqz	a3,ffffffffc020544e <do_execve+0x264>
            vm_flags |= VM_READ;
ffffffffc020544a:	86b2                	mv	a3,a2
            perm |= PTE_R;
ffffffffc020544c:	4dc9                	li	s11,18
        if (ph.p_flags & ELF_PF_W)
ffffffffc020544e:	00277613          	andi	a2,a4,2
ffffffffc0205452:	c219                	beqz	a2,ffffffffc0205458 <do_execve+0x26e>
            perm |= PTE_W | PTE_R;
ffffffffc0205454:	4dd9                	li	s11,22
            vm_flags |= VM_WRITE | VM_READ;
ffffffffc0205456:	468d                	li	a3,3
        if (ph.p_flags & ELF_PF_X)
ffffffffc0205458:	00177613          	andi	a2,a4,1
ffffffffc020545c:	20061963          	bnez	a2,ffffffffc020566e <do_execve+0x484>
        uintptr_t va = ph.p_va;
ffffffffc0205460:	6566                	ld	a0,88(sp)
ffffffffc0205462:	e42a                	sd	a0,8(sp)
        if (ph.p_memsz > ~(uintptr_t)0 - va)
ffffffffc0205464:	fff54713          	not	a4,a0
ffffffffc0205468:	10f76d63          	bltu	a4,a5,ffffffffc0205582 <do_execve+0x398>
        uintptr_t va_end = va + ph.p_memsz;
ffffffffc020546c:	872a                	mv	a4,a0
ffffffffc020546e:	97aa                	add	a5,a5,a0
        uintptr_t end = ROUNDUP(va_end, PGSIZE);
ffffffffc0205470:	6505                	lui	a0,0x1
ffffffffc0205472:	157d                	addi	a0,a0,-1
        uintptr_t start = ROUNDDOWN(va, PGSIZE);
ffffffffc0205474:	787d                	lui	a6,0xfffff
        uintptr_t end = ROUNDUP(va_end, PGSIZE);
ffffffffc0205476:	00a78933          	add	s2,a5,a0
ffffffffc020547a:	01097933          	and	s2,s2,a6
        uintptr_t start = ROUNDDOWN(va, PGSIZE);
ffffffffc020547e:	01077d33          	and	s10,a4,a6
        if (end < va_end)  // overflow while rounding up
ffffffffc0205482:	10f96063          	bltu	s2,a5,ffffffffc0205582 <do_execve+0x398>
        if (start < USERBASE || end > USTACKTOP - USTACKSIZE)
ffffffffc0205486:	002007b7          	lui	a5,0x200
ffffffffc020548a:	0efd6c63          	bltu	s10,a5,ffffffffc0205582 <do_execve+0x398>
ffffffffc020548e:	7ff007b7          	lui	a5,0x7ff00
ffffffffc0205492:	0f27e863          	bltu	a5,s2,ffffffffc0205582 <do_execve+0x398>
ffffffffc0205496:	641c                	ld	a5,8(s0)
        while ((le = list_next(le)) != &mm->mmap_list)
ffffffffc0205498:	00f40d63          	beq	s0,a5,ffffffffc02054b2 <do_execve+0x2c8>
            if (start < vma->vm_end && vma->vm_start < end)
ffffffffc020549c:	ff07b703          	ld	a4,-16(a5) # 7feffff0 <_binary_obj___user_exit_out_size+0x7fef4758>
ffffffffc02054a0:	00ed7663          	bgeu	s10,a4,ffffffffc02054ac <do_execve+0x2c2>
ffffffffc02054a4:	fe87b703          	ld	a4,-24(a5)
ffffffffc02054a8:	0d276d63          	bltu	a4,s2,ffffffffc0205582 <do_execve+0x398>
ffffffffc02054ac:	679c                	ld	a5,8(a5)
        while ((le = list_next(le)) != &mm->mmap_list)
ffffffffc02054ae:	fef417e3          	bne	s0,a5,ffffffffc020549c <do_execve+0x2b2>
        if ((ph.p_flags & ELF_PF_X) &&
ffffffffc02054b2:	ca11                	beqz	a2,ffffffffc02054c6 <do_execve+0x2dc>
            elf.e_entry >= va && elf.e_entry < va + ph.p_filesz)
ffffffffc02054b4:	67ea                	ld	a5,152(sp)
        if ((ph.p_flags & ELF_PF_X) &&
ffffffffc02054b6:	6722                	ld	a4,8(sp)
ffffffffc02054b8:	00e7e763          	bltu	a5,a4,ffffffffc02054c6 <do_execve+0x2dc>
            elf.e_entry >= va && elf.e_entry < va + ph.p_filesz)
ffffffffc02054bc:	95ba                	add	a1,a1,a4
ffffffffc02054be:	00b7f463          	bgeu	a5,a1,ffffffffc02054c6 <do_execve+0x2dc>
            entry_found = 1;
ffffffffc02054c2:	4785                	li	a5,1
ffffffffc02054c4:	f43e                	sd	a5,40(sp)
        if ((ret = mm_map(mm, start, end - start, vm_flags, NULL)) != 0)
ffffffffc02054c6:	4701                	li	a4,0
ffffffffc02054c8:	41a90633          	sub	a2,s2,s10
ffffffffc02054cc:	85ea                	mv	a1,s10
ffffffffc02054ce:	8522                	mv	a0,s0
ffffffffc02054d0:	edefe0ef          	jal	ra,ffffffffc0203bae <mm_map>
ffffffffc02054d4:	e82a                	sd	a0,16(sp)
ffffffffc02054d6:	e945                	bnez	a0,ffffffffc0205586 <do_execve+0x39c>
        for (uintptr_t addr = start; addr < end; addr += PGSIZE)
ffffffffc02054d8:	052d7063          	bgeu	s10,s2,ffffffffc0205518 <do_execve+0x32e>
            struct Page *page = pgdir_alloc_page(mm->pgdir, addr, perm);
ffffffffc02054dc:	6c08                	ld	a0,24(s0)
ffffffffc02054de:	866e                	mv	a2,s11
ffffffffc02054e0:	85ea                	mv	a1,s10
ffffffffc02054e2:	bf0fe0ef          	jal	ra,ffffffffc02038d2 <pgdir_alloc_page>
            if (page == NULL)
ffffffffc02054e6:	16050f63          	beqz	a0,ffffffffc0205664 <do_execve+0x47a>
    return page - pages + nbase;
ffffffffc02054ea:	000c3703          	ld	a4,0(s8)
    return KADDR(page2pa(page));
ffffffffc02054ee:	000bb783          	ld	a5,0(s7)
    return page - pages + nbase;
ffffffffc02054f2:	8d19                	sub	a0,a0,a4
ffffffffc02054f4:	8519                	srai	a0,a0,0x6
ffffffffc02054f6:	955a                	add	a0,a0,s6
    return KADDR(page2pa(page));
ffffffffc02054f8:	01457733          	and	a4,a0,s4
    return page2ppn(page) << PGSHIFT;
ffffffffc02054fc:	0532                	slli	a0,a0,0xc
    return KADDR(page2pa(page));
ffffffffc02054fe:	20f77563          	bgeu	a4,a5,ffffffffc0205708 <do_execve+0x51e>
ffffffffc0205502:	000cb783          	ld	a5,0(s9)
            memset(page2kva(page), 0, PGSIZE);
ffffffffc0205506:	6605                	lui	a2,0x1
ffffffffc0205508:	4581                	li	a1,0
ffffffffc020550a:	953e                	add	a0,a0,a5
        for (uintptr_t addr = start; addr < end; addr += PGSIZE)
ffffffffc020550c:	6785                	lui	a5,0x1
ffffffffc020550e:	9d3e                	add	s10,s10,a5
            memset(page2kva(page), 0, PGSIZE);
ffffffffc0205510:	3b3000ef          	jal	ra,ffffffffc02060c2 <memset>
        for (uintptr_t addr = start; addr < end; addr += PGSIZE)
ffffffffc0205514:	fd2d64e3          	bltu	s10,s2,ffffffffc02054dc <do_execve+0x2f2>
        while (copied < ph.p_filesz)
ffffffffc0205518:	77a6                	ld	a5,104(sp)
        size_t copied = 0;
ffffffffc020551a:	4d81                	li	s11,0
        while (copied < ph.p_filesz)
ffffffffc020551c:	ebb1                	bnez	a5,ffffffffc0205570 <do_execve+0x386>
ffffffffc020551e:	a06d                	j	ffffffffc02055c8 <do_execve+0x3de>
            size_t page_off = PGOFF(addr);
ffffffffc0205520:	6705                	lui	a4,0x1
ffffffffc0205522:	fff70793          	addi	a5,a4,-1 # fff <_binary_obj___user_faultread_out_size-0x9309>
ffffffffc0205526:	00f977b3          	and	a5,s2,a5
            if (n > ph.p_filesz - copied)
ffffffffc020552a:	7926                	ld	s2,104(sp)
            size_t n = PGSIZE - page_off;
ffffffffc020552c:	8f1d                	sub	a4,a4,a5
            if (n > ph.p_filesz - copied)
ffffffffc020552e:	41b90933          	sub	s2,s2,s11
ffffffffc0205532:	01277363          	bgeu	a4,s2,ffffffffc0205538 <do_execve+0x34e>
ffffffffc0205536:	893a                	mv	s2,a4
    return page - pages + nbase;
ffffffffc0205538:	000c3683          	ld	a3,0(s8)
    return KADDR(page2pa(page));
ffffffffc020553c:	000bb703          	ld	a4,0(s7)
    return page - pages + nbase;
ffffffffc0205540:	40d506b3          	sub	a3,a0,a3
ffffffffc0205544:	8699                	srai	a3,a3,0x6
ffffffffc0205546:	96da                	add	a3,a3,s6
    return KADDR(page2pa(page));
ffffffffc0205548:	0146f633          	and	a2,a3,s4
    return page2ppn(page) << PGSHIFT;
ffffffffc020554c:	06b2                	slli	a3,a3,0xc
    return KADDR(page2pa(page));
ffffffffc020554e:	1ae67e63          	bgeu	a2,a4,ffffffffc020570a <do_execve+0x520>
ffffffffc0205552:	000cb503          	ld	a0,0(s9)
                   (const char *)binary + ph.p_offset + copied, n);
ffffffffc0205556:	65c6                	ld	a1,80(sp)
            memcpy((char *)page2kva(page) + page_off,
ffffffffc0205558:	6702                	ld	a4,0(sp)
ffffffffc020555a:	9536                	add	a0,a0,a3
                   (const char *)binary + ph.p_offset + copied, n);
ffffffffc020555c:	95ee                	add	a1,a1,s11
            memcpy((char *)page2kva(page) + page_off,
ffffffffc020555e:	953e                	add	a0,a0,a5
ffffffffc0205560:	864a                	mv	a2,s2
ffffffffc0205562:	95ba                	add	a1,a1,a4
ffffffffc0205564:	371000ef          	jal	ra,ffffffffc02060d4 <memcpy>
        while (copied < ph.p_filesz)
ffffffffc0205568:	77a6                	ld	a5,104(sp)
            copied += n;
ffffffffc020556a:	9dca                	add	s11,s11,s2
        while (copied < ph.p_filesz)
ffffffffc020556c:	04fdfe63          	bgeu	s11,a5,ffffffffc02055c8 <do_execve+0x3de>
            uintptr_t addr = va + copied;
ffffffffc0205570:	67a2                	ld	a5,8(sp)
            struct Page *page = get_page(mm->pgdir, addr, NULL);
ffffffffc0205572:	6c08                	ld	a0,24(s0)
ffffffffc0205574:	4601                	li	a2,0
            uintptr_t addr = va + copied;
ffffffffc0205576:	01b78933          	add	s2,a5,s11
            struct Page *page = get_page(mm->pgdir, addr, NULL);
ffffffffc020557a:	85ca                	mv	a1,s2
ffffffffc020557c:	f7bfc0ef          	jal	ra,ffffffffc02024f6 <get_page>
            if (page == NULL)
ffffffffc0205580:	f145                	bnez	a0,ffffffffc0205520 <do_execve+0x336>
        ret = -E_INVAL_ELF;
ffffffffc0205582:	57e1                	li	a5,-8
ffffffffc0205584:	e83e                	sd	a5,16(sp)
    exit_mmap(mm);
ffffffffc0205586:	8522                	mv	a0,s0
ffffffffc0205588:	fc2fe0ef          	jal	ra,ffffffffc0203d4a <exit_mmap>
    put_pgdir(mm);
ffffffffc020558c:	8522                	mv	a0,s0
ffffffffc020558e:	e5bfe0ef          	jal	ra,ffffffffc02043e8 <put_pgdir>
    mm_destroy(mm);
ffffffffc0205592:	8522                	mv	a0,s0
ffffffffc0205594:	dc8fe0ef          	jal	ra,ffffffffc0203b5c <mm_destroy>
    if (staged != NULL)
ffffffffc0205598:	67e2                	ld	a5,24(sp)
ffffffffc020559a:	c789                	beqz	a5,ffffffffc02055a4 <do_execve+0x3ba>
        free_pages(staged, npages);
ffffffffc020559c:	7582                	ld	a1,32(sp)
ffffffffc020559e:	6562                	ld	a0,24(sp)
ffffffffc02055a0:	cb5fc0ef          	jal	ra,ffffffffc0202254 <free_pages>
        if (mm != NULL)
ffffffffc02055a4:	220a9063          	bnez	s5,ffffffffc02057c4 <do_execve+0x5da>
}
ffffffffc02055a8:	70b2                	ld	ra,296(sp)
ffffffffc02055aa:	7412                	ld	s0,288(sp)
ffffffffc02055ac:	6542                	ld	a0,16(sp)
ffffffffc02055ae:	64f2                	ld	s1,280(sp)
ffffffffc02055b0:	6952                	ld	s2,272(sp)
ffffffffc02055b2:	69b2                	ld	s3,264(sp)
ffffffffc02055b4:	6a12                	ld	s4,256(sp)
ffffffffc02055b6:	7aee                	ld	s5,248(sp)
ffffffffc02055b8:	7b4e                	ld	s6,240(sp)
ffffffffc02055ba:	7bae                	ld	s7,232(sp)
ffffffffc02055bc:	7c0e                	ld	s8,224(sp)
ffffffffc02055be:	6cee                	ld	s9,216(sp)
ffffffffc02055c0:	6d4e                	ld	s10,208(sp)
ffffffffc02055c2:	6dae                	ld	s11,200(sp)
ffffffffc02055c4:	6155                	addi	sp,sp,304
ffffffffc02055c6:	8082                	ret
    for (uint16_t i = 0; i < elf.e_phnum; i++)
ffffffffc02055c8:	2485                	addiw	s1,s1,1
ffffffffc02055ca:	0b815783          	lhu	a5,184(sp)
ffffffffc02055ce:	14c2                	slli	s1,s1,0x30
ffffffffc02055d0:	90c1                	srli	s1,s1,0x30
ffffffffc02055d2:	e0f4e6e3          	bltu	s1,a5,ffffffffc02053de <do_execve+0x1f4>
    if (!entry_found)
ffffffffc02055d6:	77a2                	ld	a5,40(sp)
ffffffffc02055d8:	d7cd                	beqz	a5,ffffffffc0205582 <do_execve+0x398>
ffffffffc02055da:	641c                	ld	a5,8(s0)
    while ((le = list_next(le)) != &mm->mmap_list)
ffffffffc02055dc:	02878363          	beq	a5,s0,ffffffffc0205602 <do_execve+0x418>
        if (vma->vm_start < USTACKTOP && stack_bottom < vma->vm_end)
ffffffffc02055e0:	800006b7          	lui	a3,0x80000
ffffffffc02055e4:	fff6c693          	not	a3,a3
ffffffffc02055e8:	7ff00637          	lui	a2,0x7ff00
ffffffffc02055ec:	fe87b703          	ld	a4,-24(a5) # fe8 <_binary_obj___user_faultread_out_size-0x9320>
ffffffffc02055f0:	00e6e663          	bltu	a3,a4,ffffffffc02055fc <do_execve+0x412>
ffffffffc02055f4:	ff07b703          	ld	a4,-16(a5)
ffffffffc02055f8:	f8e665e3          	bltu	a2,a4,ffffffffc0205582 <do_execve+0x398>
ffffffffc02055fc:	679c                	ld	a5,8(a5)
    while ((le = list_next(le)) != &mm->mmap_list)
ffffffffc02055fe:	fef417e3          	bne	s0,a5,ffffffffc02055ec <do_execve+0x402>
    if ((ret = mm_map(mm, stack_bottom, USTACKSIZE,
ffffffffc0205602:	4701                	li	a4,0
ffffffffc0205604:	46ad                	li	a3,11
ffffffffc0205606:	00100637          	lui	a2,0x100
ffffffffc020560a:	7ff005b7          	lui	a1,0x7ff00
ffffffffc020560e:	8522                	mv	a0,s0
ffffffffc0205610:	d9efe0ef          	jal	ra,ffffffffc0203bae <mm_map>
ffffffffc0205614:	e82a                	sd	a0,16(sp)
ffffffffc0205616:	f925                	bnez	a0,ffffffffc0205586 <do_execve+0x39c>
ffffffffc0205618:	59fd                	li	s3,-1
    for (uintptr_t addr = stack_bottom + PGSIZE; addr < USTACKTOP; addr += PGSIZE)
ffffffffc020561a:	4485                	li	s1,1
ffffffffc020561c:	7ff01a37          	lui	s4,0x7ff01
ffffffffc0205620:	00c9d913          	srli	s2,s3,0xc
ffffffffc0205624:	04fe                	slli	s1,s1,0x1f
ffffffffc0205626:	a80d                	j	ffffffffc0205658 <do_execve+0x46e>
    return page - pages + nbase;
ffffffffc0205628:	000c3683          	ld	a3,0(s8)
    return KADDR(page2pa(page));
ffffffffc020562c:	000bb783          	ld	a5,0(s7)
    return page - pages + nbase;
ffffffffc0205630:	40d506b3          	sub	a3,a0,a3
ffffffffc0205634:	8699                	srai	a3,a3,0x6
ffffffffc0205636:	96da                	add	a3,a3,s6
    return KADDR(page2pa(page));
ffffffffc0205638:	0126f733          	and	a4,a3,s2
    return page2ppn(page) << PGSHIFT;
ffffffffc020563c:	06b2                	slli	a3,a3,0xc
    return KADDR(page2pa(page));
ffffffffc020563e:	0cf77663          	bgeu	a4,a5,ffffffffc020570a <do_execve+0x520>
ffffffffc0205642:	000cb503          	ld	a0,0(s9)
        memset(page2kva(stack_page), 0, PGSIZE);
ffffffffc0205646:	6605                	lui	a2,0x1
ffffffffc0205648:	4581                	li	a1,0
ffffffffc020564a:	9536                	add	a0,a0,a3
ffffffffc020564c:	277000ef          	jal	ra,ffffffffc02060c2 <memset>
    for (uintptr_t addr = stack_bottom + PGSIZE; addr < USTACKTOP; addr += PGSIZE)
ffffffffc0205650:	6785                	lui	a5,0x1
ffffffffc0205652:	9a3e                	add	s4,s4,a5
ffffffffc0205654:	0c9a0763          	beq	s4,s1,ffffffffc0205722 <do_execve+0x538>
        struct Page *stack_page = pgdir_alloc_page(mm->pgdir, addr, PTE_U | PTE_R | PTE_W);
ffffffffc0205658:	6c08                	ld	a0,24(s0)
ffffffffc020565a:	4659                	li	a2,22
ffffffffc020565c:	85d2                	mv	a1,s4
ffffffffc020565e:	a74fe0ef          	jal	ra,ffffffffc02038d2 <pgdir_alloc_page>
        if (stack_page == NULL)
ffffffffc0205662:	f179                	bnez	a0,ffffffffc0205628 <do_execve+0x43e>
                ret = -E_NO_MEM;
ffffffffc0205664:	57f1                	li	a5,-4
ffffffffc0205666:	e83e                	sd	a5,16(sp)
ffffffffc0205668:	bf39                	j	ffffffffc0205586 <do_execve+0x39c>
    size_t name_len = len > PROC_NAME_LEN ? PROC_NAME_LEN : len;
ffffffffc020566a:	46bd                	li	a3,15
ffffffffc020566c:	bec9                	j	ffffffffc020523e <do_execve+0x54>
            vm_flags |= VM_EXEC;
ffffffffc020566e:	0046e693          	ori	a3,a3,4
            perm |= PTE_X;
ffffffffc0205672:	008ded93          	ori	s11,s11,8
ffffffffc0205676:	b3ed                	j	ffffffffc0205460 <do_execve+0x276>
            exit_mmap(mm);
ffffffffc0205678:	8556                	mv	a0,s5
ffffffffc020567a:	ed0fe0ef          	jal	ra,ffffffffc0203d4a <exit_mmap>
            put_pgdir(mm);
ffffffffc020567e:	8556                	mv	a0,s5
ffffffffc0205680:	d69fe0ef          	jal	ra,ffffffffc02043e8 <put_pgdir>
            mm_destroy(mm);
ffffffffc0205684:	8556                	mv	a0,s5
ffffffffc0205686:	cd6fe0ef          	jal	ra,ffffffffc0203b5c <mm_destroy>
ffffffffc020568a:	b995                	j	ffffffffc02052fe <do_execve+0x114>
    else if (!user_mem_check(NULL, (uintptr_t)binary, size, 0))
ffffffffc020568c:	4501                	li	a0,0
ffffffffc020568e:	a57fe0ef          	jal	ra,ffffffffc02040e4 <user_mem_check>
ffffffffc0205692:	c929                	beqz	a0,ffffffffc02056e4 <do_execve+0x4fa>
    if (binary == NULL || size < sizeof(struct elfhdr))
ffffffffc0205694:	03f00793          	li	a5,63
ffffffffc0205698:	0537ff63          	bgeu	a5,s3,ffffffffc02056f6 <do_execve+0x50c>
    memcpy(&elf, binary, sizeof(struct elfhdr));
ffffffffc020569c:	04000613          	li	a2,64
ffffffffc02056a0:	85a6                	mv	a1,s1
ffffffffc02056a2:	0108                	addi	a0,sp,128
ffffffffc02056a4:	231000ef          	jal	ra,ffffffffc02060d4 <memcpy>
        elf.e_elf[1] != 1 ||  // ELFDATA2LSB
ffffffffc02056a8:	678a                	ld	a5,128(sp)
    if (elf.e_magic != ELF_MAGIC ||
ffffffffc02056aa:	00003717          	auipc	a4,0x3
ffffffffc02056ae:	b2e73703          	ld	a4,-1234(a4) # ffffffffc02081d8 <nbase+0x8>
        elf.e_elf[1] != 1 ||  // ELFDATA2LSB
ffffffffc02056b2:	07a2                	slli	a5,a5,0x8
ffffffffc02056b4:	83a1                	srli	a5,a5,0x8
    if (elf.e_magic != ELF_MAGIC ||
ffffffffc02056b6:	04e79063          	bne	a5,a4,ffffffffc02056f6 <do_execve+0x50c>
        elf.e_machine != 243 ||  // EM_RISCV
ffffffffc02056ba:	100f37b7          	lui	a5,0x100f3
ffffffffc02056be:	674a                	ld	a4,144(sp)
ffffffffc02056c0:	0792                	slli	a5,a5,0x4
ffffffffc02056c2:	0789                	addi	a5,a5,2
ffffffffc02056c4:	02f71963          	bne	a4,a5,ffffffffc02056f6 <do_execve+0x50c>
    struct Page *staged = NULL;
ffffffffc02056c8:	ec02                	sd	zero,24(sp)
        elf.e_machine != 243 ||  // EM_RISCV
ffffffffc02056ca:	e026                	sd	s1,0(sp)
    size_t npages = 0;
ffffffffc02056cc:	f002                	sd	zero,32(sp)
ffffffffc02056ce:	b1a5                	j	ffffffffc0205336 <do_execve+0x14c>
        mm_destroy(mm);
ffffffffc02056d0:	8522                	mv	a0,s0
ffffffffc02056d2:	c8afe0ef          	jal	ra,ffffffffc0203b5c <mm_destroy>
        return -E_NO_MEM;
ffffffffc02056d6:	57f1                	li	a5,-4
ffffffffc02056d8:	e83e                	sd	a5,16(sp)
        return ret;
ffffffffc02056da:	bd7d                	j	ffffffffc0205598 <do_execve+0x3ae>
            free_pages(staged, npages);
ffffffffc02056dc:	7582                	ld	a1,32(sp)
ffffffffc02056de:	6562                	ld	a0,24(sp)
ffffffffc02056e0:	b75fc0ef          	jal	ra,ffffffffc0202254 <free_pages>
            return -E_INVAL;
ffffffffc02056e4:	57f5                	li	a5,-3
ffffffffc02056e6:	e83e                	sd	a5,16(sp)
ffffffffc02056e8:	b5c1                	j	ffffffffc02055a8 <do_execve+0x3be>
        return -E_INVAL_ELF;
ffffffffc02056ea:	57e1                	li	a5,-8
ffffffffc02056ec:	e83e                	sd	a5,16(sp)
ffffffffc02056ee:	b56d                	j	ffffffffc0205598 <do_execve+0x3ae>
ffffffffc02056f0:	57e1                	li	a5,-8
ffffffffc02056f2:	e83e                	sd	a5,16(sp)
ffffffffc02056f4:	b565                	j	ffffffffc020559c <do_execve+0x3b2>
ffffffffc02056f6:	57e1                	li	a5,-8
ffffffffc02056f8:	e83e                	sd	a5,16(sp)
ffffffffc02056fa:	b57d                	j	ffffffffc02055a8 <do_execve+0x3be>
        return -E_NO_MEM;
ffffffffc02056fc:	57f1                	li	a5,-4
ffffffffc02056fe:	e83e                	sd	a5,16(sp)
ffffffffc0205700:	bd61                	j	ffffffffc0205598 <do_execve+0x3ae>
            return -E_NO_MEM;
ffffffffc0205702:	57f1                	li	a5,-4
ffffffffc0205704:	e83e                	sd	a5,16(sp)
ffffffffc0205706:	b54d                	j	ffffffffc02055a8 <do_execve+0x3be>
ffffffffc0205708:	86aa                	mv	a3,a0
ffffffffc020570a:	00001617          	auipc	a2,0x1
ffffffffc020570e:	2c660613          	addi	a2,a2,710 # ffffffffc02069d0 <commands+0x678>
ffffffffc0205712:	07100593          	li	a1,113
ffffffffc0205716:	00001517          	auipc	a0,0x1
ffffffffc020571a:	28a50513          	addi	a0,a0,650 # ffffffffc02069a0 <commands+0x648>
ffffffffc020571e:	d31fa0ef          	jal	ra,ffffffffc020044e <__panic>
    if (current->tf == NULL)
ffffffffc0205722:	000ad797          	auipc	a5,0xad
ffffffffc0205726:	f7678793          	addi	a5,a5,-138 # ffffffffc02b2698 <current>
ffffffffc020572a:	6398                	ld	a4,0(a5)
ffffffffc020572c:	735c                	ld	a5,160(a4)
ffffffffc020572e:	cbd5                	beqz	a5,ffffffffc02057e2 <do_execve+0x5f8>
    mm->mm_count += 1;
ffffffffc0205730:	581c                	lw	a5,48(s0)
    current->pgdir = PADDR(mm->pgdir);
ffffffffc0205732:	6c14                	ld	a3,24(s0)
    current->mm = mm;
ffffffffc0205734:	f700                	sd	s0,40(a4)
ffffffffc0205736:	2785                	addiw	a5,a5,1
ffffffffc0205738:	d81c                	sw	a5,48(s0)
    current->pgdir = PADDR(mm->pgdir);
ffffffffc020573a:	c02007b7          	lui	a5,0xc0200
ffffffffc020573e:	08f6e663          	bltu	a3,a5,ffffffffc02057ca <do_execve+0x5e0>
ffffffffc0205742:	000cb783          	ld	a5,0(s9)
    write_csr(satp, ((uintptr_t)SATP_MODE_SV39 << 60) |
ffffffffc0205746:	19fe                	slli	s3,s3,0x3f
    current->pgdir = PADDR(mm->pgdir);
ffffffffc0205748:	8e9d                	sub	a3,a3,a5
    write_csr(satp, ((uintptr_t)SATP_MODE_SV39 << 60) |
ffffffffc020574a:	00c6d793          	srli	a5,a3,0xc
    current->pgdir = PADDR(mm->pgdir);
ffffffffc020574e:	f754                	sd	a3,168(a4)
    write_csr(satp, ((uintptr_t)SATP_MODE_SV39 << 60) |
ffffffffc0205750:	0137e9b3          	or	s3,a5,s3
ffffffffc0205754:	18099073          	csrw	satp,s3
    asm volatile("sfence.vma");
ffffffffc0205758:	12000073          	sfence.vma
    asm volatile("fence.i" ::: "memory");
ffffffffc020575c:	0000100f          	fence.i
    memset(current->tf, 0, sizeof(struct trapframe));
ffffffffc0205760:	000ad417          	auipc	s0,0xad
ffffffffc0205764:	f3840413          	addi	s0,s0,-200 # ffffffffc02b2698 <current>
ffffffffc0205768:	601c                	ld	a5,0(s0)
ffffffffc020576a:	12000613          	li	a2,288
ffffffffc020576e:	4581                	li	a1,0
ffffffffc0205770:	73c8                	ld	a0,160(a5)
ffffffffc0205772:	151000ef          	jal	ra,ffffffffc02060c2 <memset>
    current->tf->epc = elf.e_entry;
ffffffffc0205776:	601c                	ld	a5,0(s0)
ffffffffc0205778:	73d8                	ld	a4,160(a5)
ffffffffc020577a:	67ea                	ld	a5,152(sp)
    current->tf->gpr.sp = USTACKTOP;
ffffffffc020577c:	01473823          	sd	s4,16(a4)
    current->tf->epc = elf.e_entry;
ffffffffc0205780:	10f73423          	sd	a5,264(a4)
    uintptr_t status = read_csr(sstatus);
ffffffffc0205784:	100027f3          	csrr	a5,sstatus
    status &= ~(SSTATUS_SPP | SSTATUS_SIE);
ffffffffc0205788:	efd7f793          	andi	a5,a5,-259
    status |= SSTATUS_SPIE;
ffffffffc020578c:	0207e793          	ori	a5,a5,32
    current->tf->status = status;
ffffffffc0205790:	10f73023          	sd	a5,256(a4)
    if (staged != NULL)
ffffffffc0205794:	67e2                	ld	a5,24(sp)
ffffffffc0205796:	c789                	beqz	a5,ffffffffc02057a0 <do_execve+0x5b6>
        free_pages(staged, npages);
ffffffffc0205798:	7582                	ld	a1,32(sp)
ffffffffc020579a:	6562                	ld	a0,24(sp)
ffffffffc020579c:	ab9fc0ef          	jal	ra,ffffffffc0202254 <free_pages>
    memset(proc->name, 0, sizeof(proc->name));
ffffffffc02057a0:	000ad797          	auipc	a5,0xad
ffffffffc02057a4:	ef878793          	addi	a5,a5,-264 # ffffffffc02b2698 <current>
ffffffffc02057a8:	6380                	ld	s0,0(a5)
ffffffffc02057aa:	4641                	li	a2,16
ffffffffc02057ac:	4581                	li	a1,0
ffffffffc02057ae:	0b440413          	addi	s0,s0,180
ffffffffc02057b2:	8522                	mv	a0,s0
ffffffffc02057b4:	10f000ef          	jal	ra,ffffffffc02060c2 <memset>
    return memcpy(proc->name, name, PROC_NAME_LEN);
ffffffffc02057b8:	463d                	li	a2,15
ffffffffc02057ba:	182c                	addi	a1,sp,56
ffffffffc02057bc:	8522                	mv	a0,s0
ffffffffc02057be:	117000ef          	jal	ra,ffffffffc02060d4 <memcpy>
ffffffffc02057c2:	b3dd                	j	ffffffffc02055a8 <do_execve+0x3be>
            do_exit(ret);
ffffffffc02057c4:	6542                	ld	a0,16(sp)
ffffffffc02057c6:	916ff0ef          	jal	ra,ffffffffc02048dc <do_exit>
    current->pgdir = PADDR(mm->pgdir);
ffffffffc02057ca:	00001617          	auipc	a2,0x1
ffffffffc02057ce:	69660613          	addi	a2,a2,1686 # ffffffffc0206e60 <default_pmm_manager+0xa8>
ffffffffc02057d2:	3c400593          	li	a1,964
ffffffffc02057d6:	00002517          	auipc	a0,0x2
ffffffffc02057da:	19250513          	addi	a0,a0,402 # ffffffffc0207968 <default_pmm_manager+0xbb0>
ffffffffc02057de:	c71fa0ef          	jal	ra,ffffffffc020044e <__panic>
        ret = -E_INVAL;
ffffffffc02057e2:	57f5                	li	a5,-3
ffffffffc02057e4:	e83e                	sd	a5,16(sp)
ffffffffc02057e6:	b345                	j	ffffffffc0205586 <do_execve+0x39c>

ffffffffc02057e8 <user_main>:
{
ffffffffc02057e8:	1141                	addi	sp,sp,-16
ffffffffc02057ea:	e022                	sd	s0,0(sp)
    int ret = KERNEL_EXECVE(exit);
ffffffffc02057ec:	000ad417          	auipc	s0,0xad
ffffffffc02057f0:	eac40413          	addi	s0,s0,-340 # ffffffffc02b2698 <current>
ffffffffc02057f4:	601c                	ld	a5,0(s0)
ffffffffc02057f6:	00002617          	auipc	a2,0x2
ffffffffc02057fa:	51a60613          	addi	a2,a2,1306 # ffffffffc0207d10 <default_pmm_manager+0xf58>
ffffffffc02057fe:	00002517          	auipc	a0,0x2
ffffffffc0205802:	51a50513          	addi	a0,a0,1306 # ffffffffc0207d18 <default_pmm_manager+0xf60>
ffffffffc0205806:	43cc                	lw	a1,4(a5)
{
ffffffffc0205808:	e406                	sd	ra,8(sp)
    int ret = KERNEL_EXECVE(exit);
ffffffffc020580a:	98bfa0ef          	jal	ra,ffffffffc0200194 <cprintf>
    int ret = do_execve(name, strlen(name) + 1, binary, size);
ffffffffc020580e:	00002517          	auipc	a0,0x2
ffffffffc0205812:	50250513          	addi	a0,a0,1282 # ffffffffc0207d10 <default_pmm_manager+0xf58>
ffffffffc0205816:	00b000ef          	jal	ra,ffffffffc0206020 <strlen>
ffffffffc020581a:	00150593          	addi	a1,a0,1
ffffffffc020581e:	3fe06697          	auipc	a3,0x3fe06
ffffffffc0205822:	07a68693          	addi	a3,a3,122 # b898 <_binary_obj___user_exit_out_size>
ffffffffc0205826:	00027617          	auipc	a2,0x27
ffffffffc020582a:	31a60613          	addi	a2,a2,794 # ffffffffc022cb40 <_binary_obj___user_exit_out_start>
ffffffffc020582e:	00002517          	auipc	a0,0x2
ffffffffc0205832:	4e250513          	addi	a0,a0,1250 # ffffffffc0207d10 <default_pmm_manager+0xf58>
ffffffffc0205836:	9b5ff0ef          	jal	ra,ffffffffc02051ea <do_execve>
    if (ret == 0 && current->tf != NULL)
ffffffffc020583a:	e911                	bnez	a0,ffffffffc020584e <user_main+0x66>
ffffffffc020583c:	601c                	ld	a5,0(s0)
ffffffffc020583e:	73c8                	ld	a0,160(a5)
ffffffffc0205840:	c519                	beqz	a0,ffffffffc020584e <user_main+0x66>
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0205842:	100027f3          	csrr	a5,sstatus
ffffffffc0205846:	8b89                	andi	a5,a5,2
ffffffffc0205848:	ef99                	bnez	a5,ffffffffc0205866 <user_main+0x7e>
        forkrets(current->tf);
ffffffffc020584a:	eb4fb0ef          	jal	ra,ffffffffc0200efe <forkrets>
    panic("user_main: kernel_execve failed.\n");
ffffffffc020584e:	00002617          	auipc	a2,0x2
ffffffffc0205852:	4f260613          	addi	a2,a2,1266 # ffffffffc0207d40 <default_pmm_manager+0xf88>
ffffffffc0205856:	2c900593          	li	a1,713
ffffffffc020585a:	00002517          	auipc	a0,0x2
ffffffffc020585e:	10e50513          	addi	a0,a0,270 # ffffffffc0207968 <default_pmm_manager+0xbb0>
ffffffffc0205862:	bedfa0ef          	jal	ra,ffffffffc020044e <__panic>
        intr_disable();
ffffffffc0205866:	928fb0ef          	jal	ra,ffffffffc020098e <intr_disable>
        forkrets(current->tf);
ffffffffc020586a:	601c                	ld	a5,0(s0)
ffffffffc020586c:	73c8                	ld	a0,160(a5)
ffffffffc020586e:	e90fb0ef          	jal	ra,ffffffffc0200efe <forkrets>
        intr_enable();
ffffffffc0205872:	916fb0ef          	jal	ra,ffffffffc0200988 <intr_enable>
ffffffffc0205876:	bfe1                	j	ffffffffc020584e <user_main+0x66>

ffffffffc0205878 <do_wait>:
    if (pid < 0)
ffffffffc0205878:	02054b63          	bltz	a0,ffffffffc02058ae <do_wait+0x36>
{
ffffffffc020587c:	1101                	addi	sp,sp,-32
ffffffffc020587e:	e822                	sd	s0,16(sp)
ffffffffc0205880:	e426                	sd	s1,8(sp)
ffffffffc0205882:	ec06                	sd	ra,24(sp)
ffffffffc0205884:	842a                	mv	s0,a0
ffffffffc0205886:	84ae                	mv	s1,a1
    if (code_store != NULL &&
ffffffffc0205888:	c999                	beqz	a1,ffffffffc020589e <do_wait+0x26>
        !user_mem_check(current->mm, (uintptr_t)code_store, sizeof(int), 1))
ffffffffc020588a:	000ad797          	auipc	a5,0xad
ffffffffc020588e:	e0e7b783          	ld	a5,-498(a5) # ffffffffc02b2698 <current>
ffffffffc0205892:	7788                	ld	a0,40(a5)
ffffffffc0205894:	4685                	li	a3,1
ffffffffc0205896:	4611                	li	a2,4
ffffffffc0205898:	84dfe0ef          	jal	ra,ffffffffc02040e4 <user_mem_check>
    if (code_store != NULL &&
ffffffffc020589c:	c919                	beqz	a0,ffffffffc02058b2 <do_wait+0x3a>
ffffffffc020589e:	8522                	mv	a0,s0
}
ffffffffc02058a0:	6442                	ld	s0,16(sp)
ffffffffc02058a2:	60e2                	ld	ra,24(sp)
ffffffffc02058a4:	85a6                	mv	a1,s1
ffffffffc02058a6:	64a2                	ld	s1,8(sp)
ffffffffc02058a8:	6105                	addi	sp,sp,32
ffffffffc02058aa:	9e2ff06f          	j	ffffffffc0204a8c <do_wait.part.0>
        return -E_BAD_PROC;
ffffffffc02058ae:	5579                	li	a0,-2
}
ffffffffc02058b0:	8082                	ret
ffffffffc02058b2:	60e2                	ld	ra,24(sp)
ffffffffc02058b4:	6442                	ld	s0,16(sp)
ffffffffc02058b6:	64a2                	ld	s1,8(sp)
        return -E_INVAL;
ffffffffc02058b8:	5575                	li	a0,-3
}
ffffffffc02058ba:	6105                	addi	sp,sp,32
ffffffffc02058bc:	8082                	ret

ffffffffc02058be <switch_to>:
    .globl switch_to
switch_to:              # void switch_to(struct context *from, struct context *to)
                        # a0 = from, a1 = to

    # save the callee-saved registers of the outgoing context into *from
    sd ra, 0(a0)
ffffffffc02058be:	00153023          	sd	ra,0(a0)
    sd sp, 8(a0)
ffffffffc02058c2:	00253423          	sd	sp,8(a0)
    sd s0, 16(a0)
ffffffffc02058c6:	e900                	sd	s0,16(a0)
    sd s1, 24(a0)
ffffffffc02058c8:	ed04                	sd	s1,24(a0)
    sd s2, 32(a0)
ffffffffc02058ca:	03253023          	sd	s2,32(a0)
    sd s3, 40(a0)
ffffffffc02058ce:	03353423          	sd	s3,40(a0)
    sd s4, 48(a0)
ffffffffc02058d2:	03453823          	sd	s4,48(a0)
    sd s5, 56(a0)
ffffffffc02058d6:	03553c23          	sd	s5,56(a0)
    sd s6, 64(a0)
ffffffffc02058da:	05653023          	sd	s6,64(a0)
    sd s7, 72(a0)
ffffffffc02058de:	05753423          	sd	s7,72(a0)
    sd s8, 80(a0)
ffffffffc02058e2:	05853823          	sd	s8,80(a0)
    sd s9, 88(a0)
ffffffffc02058e6:	05953c23          	sd	s9,88(a0)
    sd s10, 96(a0)
ffffffffc02058ea:	07a53023          	sd	s10,96(a0)
    sd s11, 104(a0)
ffffffffc02058ee:	07b53423          	sd	s11,104(a0)

    # restore the callee-saved registers of the incoming context from *to
    ld ra, 0(a1)
ffffffffc02058f2:	0005b083          	ld	ra,0(a1) # 7ff00000 <_binary_obj___user_exit_out_size+0x7fef4768>
    ld sp, 8(a1)
ffffffffc02058f6:	0085b103          	ld	sp,8(a1)
    ld s0, 16(a1)
ffffffffc02058fa:	6980                	ld	s0,16(a1)
    ld s1, 24(a1)
ffffffffc02058fc:	6d84                	ld	s1,24(a1)
    ld s2, 32(a1)
ffffffffc02058fe:	0205b903          	ld	s2,32(a1)
    ld s3, 40(a1)
ffffffffc0205902:	0285b983          	ld	s3,40(a1)
    ld s4, 48(a1)
ffffffffc0205906:	0305ba03          	ld	s4,48(a1)
    ld s5, 56(a1)
ffffffffc020590a:	0385ba83          	ld	s5,56(a1)
    ld s6, 64(a1)
ffffffffc020590e:	0405bb03          	ld	s6,64(a1)
    ld s7, 72(a1)
ffffffffc0205912:	0485bb83          	ld	s7,72(a1)
    ld s8, 80(a1)
ffffffffc0205916:	0505bc03          	ld	s8,80(a1)
    ld s9, 88(a1)
ffffffffc020591a:	0585bc83          	ld	s9,88(a1)
    ld s10, 96(a1)
ffffffffc020591e:	0605bd03          	ld	s10,96(a1)
    ld s11, 104(a1)
ffffffffc0205922:	0685bd83          	ld	s11,104(a1)

    ret
ffffffffc0205926:	8082                	ret

ffffffffc0205928 <wakeup_proc>:
#include <sched.h>
#include <assert.h>

void wakeup_proc(struct proc_struct *proc)
{
    assert(proc->state != PROC_ZOMBIE);
ffffffffc0205928:	4118                	lw	a4,0(a0)
{
ffffffffc020592a:	1101                	addi	sp,sp,-32
ffffffffc020592c:	ec06                	sd	ra,24(sp)
ffffffffc020592e:	e822                	sd	s0,16(sp)
ffffffffc0205930:	e426                	sd	s1,8(sp)
    assert(proc->state != PROC_ZOMBIE);
ffffffffc0205932:	478d                	li	a5,3
ffffffffc0205934:	04f70b63          	beq	a4,a5,ffffffffc020598a <wakeup_proc+0x62>
ffffffffc0205938:	842a                	mv	s0,a0
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc020593a:	100027f3          	csrr	a5,sstatus
ffffffffc020593e:	8b89                	andi	a5,a5,2
    return 0;
ffffffffc0205940:	4481                	li	s1,0
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0205942:	ef9d                	bnez	a5,ffffffffc0205980 <wakeup_proc+0x58>
    bool intr_flag;
    local_intr_save(intr_flag);
    {
        if (proc->state != PROC_RUNNABLE)
ffffffffc0205944:	4789                	li	a5,2
ffffffffc0205946:	02f70163          	beq	a4,a5,ffffffffc0205968 <wakeup_proc+0x40>
        {
            proc->state = PROC_RUNNABLE;
ffffffffc020594a:	c01c                	sw	a5,0(s0)
            proc->wait_state = 0;
ffffffffc020594c:	0e042623          	sw	zero,236(s0)
    if (flag)
ffffffffc0205950:	e491                	bnez	s1,ffffffffc020595c <wakeup_proc+0x34>
        {
            warn("wakeup runnable process.\n");
        }
    }
    local_intr_restore(intr_flag);
}
ffffffffc0205952:	60e2                	ld	ra,24(sp)
ffffffffc0205954:	6442                	ld	s0,16(sp)
ffffffffc0205956:	64a2                	ld	s1,8(sp)
ffffffffc0205958:	6105                	addi	sp,sp,32
ffffffffc020595a:	8082                	ret
ffffffffc020595c:	6442                	ld	s0,16(sp)
ffffffffc020595e:	60e2                	ld	ra,24(sp)
ffffffffc0205960:	64a2                	ld	s1,8(sp)
ffffffffc0205962:	6105                	addi	sp,sp,32
        intr_enable();
ffffffffc0205964:	824fb06f          	j	ffffffffc0200988 <intr_enable>
            warn("wakeup runnable process.\n");
ffffffffc0205968:	00002617          	auipc	a2,0x2
ffffffffc020596c:	43860613          	addi	a2,a2,1080 # ffffffffc0207da0 <default_pmm_manager+0xfe8>
ffffffffc0205970:	45d1                	li	a1,20
ffffffffc0205972:	00002517          	auipc	a0,0x2
ffffffffc0205976:	41650513          	addi	a0,a0,1046 # ffffffffc0207d88 <default_pmm_manager+0xfd0>
ffffffffc020597a:	b3dfa0ef          	jal	ra,ffffffffc02004b6 <__warn>
ffffffffc020597e:	bfc9                	j	ffffffffc0205950 <wakeup_proc+0x28>
        intr_disable();
ffffffffc0205980:	80efb0ef          	jal	ra,ffffffffc020098e <intr_disable>
        if (proc->state != PROC_RUNNABLE)
ffffffffc0205984:	4018                	lw	a4,0(s0)
        return 1;
ffffffffc0205986:	4485                	li	s1,1
ffffffffc0205988:	bf75                	j	ffffffffc0205944 <wakeup_proc+0x1c>
    assert(proc->state != PROC_ZOMBIE);
ffffffffc020598a:	00002697          	auipc	a3,0x2
ffffffffc020598e:	3de68693          	addi	a3,a3,990 # ffffffffc0207d68 <default_pmm_manager+0xfb0>
ffffffffc0205992:	00001617          	auipc	a2,0x1
ffffffffc0205996:	07660613          	addi	a2,a2,118 # ffffffffc0206a08 <commands+0x6b0>
ffffffffc020599a:	45a5                	li	a1,9
ffffffffc020599c:	00002517          	auipc	a0,0x2
ffffffffc02059a0:	3ec50513          	addi	a0,a0,1004 # ffffffffc0207d88 <default_pmm_manager+0xfd0>
ffffffffc02059a4:	aabfa0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc02059a8 <schedule>:

//lab4 请补充你在lab4中的代码 2513447
//LAB4 function3 2610943; Lab5 adaptation 2513447
void schedule(void)
{
ffffffffc02059a8:	1141                	addi	sp,sp,-16
ffffffffc02059aa:	e406                	sd	ra,8(sp)
ffffffffc02059ac:	e022                	sd	s0,0(sp)
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc02059ae:	100027f3          	csrr	a5,sstatus
ffffffffc02059b2:	8b89                	andi	a5,a5,2
ffffffffc02059b4:	4401                	li	s0,0
ffffffffc02059b6:	eba5                	bnez	a5,ffffffffc0205a26 <schedule+0x7e>
    bool intr_flag;
    local_intr_save(intr_flag);
    {
        current->need_resched = 0;
ffffffffc02059b8:	000ad817          	auipc	a6,0xad
ffffffffc02059bc:	ce083803          	ld	a6,-800(a6) # ffffffffc02b2698 <current>
ffffffffc02059c0:	00083c23          	sd	zero,24(a6)
        struct proc_struct *next = NULL;
        list_entry_t *last = (current == idleproc) ? &proc_list : &current->list_link;
ffffffffc02059c4:	000ad517          	auipc	a0,0xad
ffffffffc02059c8:	cdc53503          	ld	a0,-804(a0) # ffffffffc02b26a0 <idleproc>
ffffffffc02059cc:	04a80763          	beq	a6,a0,ffffffffc0205a1a <schedule+0x72>
ffffffffc02059d0:	0c880693          	addi	a3,a6,200
ffffffffc02059d4:	000ad617          	auipc	a2,0xad
ffffffffc02059d8:	c5460613          	addi	a2,a2,-940 # ffffffffc02b2628 <proc_list>
        list_entry_t *le = last;
ffffffffc02059dc:	87b6                	mv	a5,a3
        {
            le = list_next(le);
            if (le != &proc_list)
            {
                struct proc_struct *candidate = le2proc(le, list_link);
                if (candidate->state == PROC_RUNNABLE)
ffffffffc02059de:	4589                	li	a1,2
ffffffffc02059e0:	679c                	ld	a5,8(a5)
            if (le != &proc_list)
ffffffffc02059e2:	00c78663          	beq	a5,a2,ffffffffc02059ee <schedule+0x46>
                if (candidate->state == PROC_RUNNABLE)
ffffffffc02059e6:	f387a703          	lw	a4,-200(a5)
ffffffffc02059ea:	02b70063          	beq	a4,a1,ffffffffc0205a0a <schedule+0x62>
                {
                    next = candidate;
                    break;
                }
            }
        } while (le != last);
ffffffffc02059ee:	fef699e3          	bne	a3,a5,ffffffffc02059e0 <schedule+0x38>
        if (next == NULL)
        {
            next = idleproc;
        }
        next->runs++;
ffffffffc02059f2:	451c                	lw	a5,8(a0)
ffffffffc02059f4:	2785                	addiw	a5,a5,1
ffffffffc02059f6:	c51c                	sw	a5,8(a0)
        if (next != current)
ffffffffc02059f8:	00a80463          	beq	a6,a0,ffffffffc0205a00 <schedule+0x58>
        {
            proc_run(next);
ffffffffc02059fc:	f7eff0ef          	jal	ra,ffffffffc020517a <proc_run>
    if (flag)
ffffffffc0205a00:	e801                	bnez	s0,ffffffffc0205a10 <schedule+0x68>
        }
    }
    local_intr_restore(intr_flag);
}
ffffffffc0205a02:	60a2                	ld	ra,8(sp)
ffffffffc0205a04:	6402                	ld	s0,0(sp)
ffffffffc0205a06:	0141                	addi	sp,sp,16
ffffffffc0205a08:	8082                	ret
                struct proc_struct *candidate = le2proc(le, list_link);
ffffffffc0205a0a:	f3878513          	addi	a0,a5,-200
ffffffffc0205a0e:	b7d5                	j	ffffffffc02059f2 <schedule+0x4a>
}
ffffffffc0205a10:	6402                	ld	s0,0(sp)
ffffffffc0205a12:	60a2                	ld	ra,8(sp)
ffffffffc0205a14:	0141                	addi	sp,sp,16
        intr_enable();
ffffffffc0205a16:	f73fa06f          	j	ffffffffc0200988 <intr_enable>
        list_entry_t *last = (current == idleproc) ? &proc_list : &current->list_link;
ffffffffc0205a1a:	000ad617          	auipc	a2,0xad
ffffffffc0205a1e:	c0e60613          	addi	a2,a2,-1010 # ffffffffc02b2628 <proc_list>
ffffffffc0205a22:	86b2                	mv	a3,a2
ffffffffc0205a24:	bf65                	j	ffffffffc02059dc <schedule+0x34>
        intr_disable();
ffffffffc0205a26:	f69fa0ef          	jal	ra,ffffffffc020098e <intr_disable>
        return 1;
ffffffffc0205a2a:	4405                	li	s0,1
ffffffffc0205a2c:	b771                	j	ffffffffc02059b8 <schedule+0x10>

ffffffffc0205a2e <sys_getpid>:
    return do_kill(pid);
}

static int sys_getpid(uint64_t arg[])
{
    return current->pid;
ffffffffc0205a2e:	000ad797          	auipc	a5,0xad
ffffffffc0205a32:	c6a7b783          	ld	a5,-918(a5) # ffffffffc02b2698 <current>
}
ffffffffc0205a36:	43c8                	lw	a0,4(a5)
ffffffffc0205a38:	8082                	ret

ffffffffc0205a3a <sys_pgdir>:
    cputchar((int)arg[0]);
    return 0;
}

static int sys_pgdir(uint64_t arg[])
{
ffffffffc0205a3a:	1141                	addi	sp,sp,-16
ffffffffc0205a3c:	e406                	sd	ra,8(sp)
    print_pgdir();
ffffffffc0205a3e:	f57fd0ef          	jal	ra,ffffffffc0203994 <print_pgdir>
    return 0;
}
ffffffffc0205a42:	60a2                	ld	ra,8(sp)
ffffffffc0205a44:	4501                	li	a0,0
ffffffffc0205a46:	0141                	addi	sp,sp,16
ffffffffc0205a48:	8082                	ret

ffffffffc0205a4a <sys_putc>:
    cputchar((int)arg[0]);
ffffffffc0205a4a:	4108                	lw	a0,0(a0)
{
ffffffffc0205a4c:	1141                	addi	sp,sp,-16
ffffffffc0205a4e:	e406                	sd	ra,8(sp)
    cputchar((int)arg[0]);
ffffffffc0205a50:	f7afa0ef          	jal	ra,ffffffffc02001ca <cputchar>
}
ffffffffc0205a54:	60a2                	ld	ra,8(sp)
ffffffffc0205a56:	4501                	li	a0,0
ffffffffc0205a58:	0141                	addi	sp,sp,16
ffffffffc0205a5a:	8082                	ret

ffffffffc0205a5c <sys_kill>:
    int pid = (int)arg[0];
ffffffffc0205a5c:	6108                	ld	a0,0(a0)
ffffffffc0205a5e:	0005079b          	sext.w	a5,a0
    if ((int64_t)arg[0] != (int64_t)pid)
ffffffffc0205a62:	00f51463          	bne	a0,a5,ffffffffc0205a6a <sys_kill+0xe>
    return do_kill(pid);
ffffffffc0205a66:	9dcff06f          	j	ffffffffc0204c42 <do_kill>
}
ffffffffc0205a6a:	5575                	li	a0,-3
ffffffffc0205a6c:	8082                	ret

ffffffffc0205a6e <sys_yield>:
    return do_yield();
ffffffffc0205a6e:	9c4ff06f          	j	ffffffffc0204c32 <do_yield>

ffffffffc0205a72 <syscall_buffer_ok>:
{
ffffffffc0205a72:	7139                	addi	sp,sp,-64
    struct mm_struct *mm = current->mm;
ffffffffc0205a74:	000ad797          	auipc	a5,0xad
ffffffffc0205a78:	c247b783          	ld	a5,-988(a5) # ffffffffc02b2698 <current>
{
ffffffffc0205a7c:	f04a                	sd	s2,32(sp)
    struct mm_struct *mm = current->mm;
ffffffffc0205a7e:	0287b903          	ld	s2,40(a5)
{
ffffffffc0205a82:	f822                	sd	s0,48(sp)
ffffffffc0205a84:	f426                	sd	s1,40(sp)
ffffffffc0205a86:	ec4e                	sd	s3,24(sp)
ffffffffc0205a88:	fc06                	sd	ra,56(sp)
ffffffffc0205a8a:	e852                	sd	s4,16(sp)
ffffffffc0205a8c:	e456                	sd	s5,8(sp)
ffffffffc0205a8e:	842a                	mv	s0,a0
ffffffffc0205a90:	84ae                	mv	s1,a1
ffffffffc0205a92:	89b2                	mv	s3,a2
    if (mm == NULL && !trap_in_kernel(current->tf))
ffffffffc0205a94:	04090863          	beqz	s2,ffffffffc0205ae4 <syscall_buffer_ok+0x72>
    if (!user_mem_check(mm, addr, len, write))
ffffffffc0205a98:	86b2                	mv	a3,a2
ffffffffc0205a9a:	862e                	mv	a2,a1
ffffffffc0205a9c:	85aa                	mv	a1,a0
ffffffffc0205a9e:	854a                	mv	a0,s2
ffffffffc0205aa0:	e44fe0ef          	jal	ra,ffffffffc02040e4 <user_mem_check>
ffffffffc0205aa4:	c521                	beqz	a0,ffffffffc0205aec <syscall_buffer_ok+0x7a>
        if (mm->pgdir == NULL)
ffffffffc0205aa6:	01893503          	ld	a0,24(s2)
ffffffffc0205aaa:	c129                	beqz	a0,ffffffffc0205aec <syscall_buffer_ok+0x7a>
        for (uintptr_t la = ROUNDDOWN(addr, PGSIZE); la < end; la += PGSIZE)
ffffffffc0205aac:	75fd                	lui	a1,0xfffff
        uintptr_t end = addr + len;
ffffffffc0205aae:	94a2                	add	s1,s1,s0
        for (uintptr_t la = ROUNDDOWN(addr, PGSIZE); la < end; la += PGSIZE)
ffffffffc0205ab0:	8c6d                	and	s0,s0,a1
            if (ptep == NULL || (*ptep & (PTE_V | PTE_U | PTE_R)) !=
ffffffffc0205ab2:	4acd                	li	s5,19
        for (uintptr_t la = ROUNDDOWN(addr, PGSIZE); la < end; la += PGSIZE)
ffffffffc0205ab4:	6a05                	lui	s4,0x1
ffffffffc0205ab6:	04947e63          	bgeu	s0,s1,ffffffffc0205b12 <syscall_buffer_ok+0xa0>
            pte_t *ptep = get_pte(mm->pgdir, la, 0);
ffffffffc0205aba:	85a2                	mv	a1,s0
ffffffffc0205abc:	4601                	li	a2,0
ffffffffc0205abe:	811fc0ef          	jal	ra,ffffffffc02022ce <get_pte>
        for (uintptr_t la = ROUNDDOWN(addr, PGSIZE); la < end; la += PGSIZE)
ffffffffc0205ac2:	9452                	add	s0,s0,s4
            if (ptep == NULL || (*ptep & (PTE_V | PTE_U | PTE_R)) !=
ffffffffc0205ac4:	c505                	beqz	a0,ffffffffc0205aec <syscall_buffer_ok+0x7a>
ffffffffc0205ac6:	611c                	ld	a5,0(a0)
ffffffffc0205ac8:	0137f713          	andi	a4,a5,19
            if (write && !(*ptep & (PTE_W | PTE_COW)))
ffffffffc0205acc:	1047f793          	andi	a5,a5,260
            if (ptep == NULL || (*ptep & (PTE_V | PTE_U | PTE_R)) !=
ffffffffc0205ad0:	01571e63          	bne	a4,s5,ffffffffc0205aec <syscall_buffer_ok+0x7a>
            if (write && !(*ptep & (PTE_W | PTE_COW)))
ffffffffc0205ad4:	00098363          	beqz	s3,ffffffffc0205ada <syscall_buffer_ok+0x68>
ffffffffc0205ad8:	cb91                	beqz	a5,ffffffffc0205aec <syscall_buffer_ok+0x7a>
        for (uintptr_t la = ROUNDDOWN(addr, PGSIZE); la < end; la += PGSIZE)
ffffffffc0205ada:	02947c63          	bgeu	s0,s1,ffffffffc0205b12 <syscall_buffer_ok+0xa0>
            pte_t *ptep = get_pte(mm->pgdir, la, 0);
ffffffffc0205ade:	01893503          	ld	a0,24(s2)
ffffffffc0205ae2:	bfe1                	j	ffffffffc0205aba <syscall_buffer_ok+0x48>
    if (mm == NULL && !trap_in_kernel(current->tf))
ffffffffc0205ae4:	73c8                	ld	a0,160(a5)
ffffffffc0205ae6:	ecbfa0ef          	jal	ra,ffffffffc02009b0 <trap_in_kernel>
ffffffffc0205aea:	e919                	bnez	a0,ffffffffc0205b00 <syscall_buffer_ok+0x8e>
        return 0;
ffffffffc0205aec:	4501                	li	a0,0
}
ffffffffc0205aee:	70e2                	ld	ra,56(sp)
ffffffffc0205af0:	7442                	ld	s0,48(sp)
ffffffffc0205af2:	74a2                	ld	s1,40(sp)
ffffffffc0205af4:	7902                	ld	s2,32(sp)
ffffffffc0205af6:	69e2                	ld	s3,24(sp)
ffffffffc0205af8:	6a42                	ld	s4,16(sp)
ffffffffc0205afa:	6aa2                	ld	s5,8(sp)
ffffffffc0205afc:	6121                	addi	sp,sp,64
ffffffffc0205afe:	8082                	ret
    if (!user_mem_check(mm, addr, len, write))
ffffffffc0205b00:	86ce                	mv	a3,s3
ffffffffc0205b02:	8626                	mv	a2,s1
ffffffffc0205b04:	85a2                	mv	a1,s0
ffffffffc0205b06:	4501                	li	a0,0
ffffffffc0205b08:	ddcfe0ef          	jal	ra,ffffffffc02040e4 <user_mem_check>
ffffffffc0205b0c:	00a03533          	snez	a0,a0
ffffffffc0205b10:	bff9                	j	ffffffffc0205aee <syscall_buffer_ok+0x7c>
    return 1;
ffffffffc0205b12:	4505                	li	a0,1
ffffffffc0205b14:	bfe9                	j	ffffffffc0205aee <syscall_buffer_ok+0x7c>

ffffffffc0205b16 <sys_exec>:
{
ffffffffc0205b16:	7179                	addi	sp,sp,-48
ffffffffc0205b18:	ec26                	sd	s1,24(sp)
    const char *name = (const char *)(uintptr_t)arg[0];
ffffffffc0205b1a:	6104                	ld	s1,0(a0)
{
ffffffffc0205b1c:	f022                	sd	s0,32(sp)
ffffffffc0205b1e:	e84a                	sd	s2,16(sp)
ffffffffc0205b20:	e44e                	sd	s3,8(sp)
ffffffffc0205b22:	f406                	sd	ra,40(sp)
    size_t len = (size_t)arg[1];
ffffffffc0205b24:	00853983          	ld	s3,8(a0)
    unsigned char *binary = (unsigned char *)(uintptr_t)arg[2];
ffffffffc0205b28:	01053903          	ld	s2,16(a0)
    size_t size = (size_t)arg[3];
ffffffffc0205b2c:	6d00                	ld	s0,24(a0)
    if ((name != NULL && len != 0 &&
ffffffffc0205b2e:	c099                	beqz	s1,ffffffffc0205b34 <sys_exec+0x1e>
ffffffffc0205b30:	02099563          	bnez	s3,ffffffffc0205b5a <sys_exec+0x44>
         !syscall_buffer_ok((uintptr_t)name, len, 0)) ||
ffffffffc0205b34:	c80d                	beqz	s0,ffffffffc0205b66 <sys_exec+0x50>
        size == 0 || !syscall_buffer_ok((uintptr_t)binary, size, 0))
ffffffffc0205b36:	4601                	li	a2,0
ffffffffc0205b38:	85a2                	mv	a1,s0
ffffffffc0205b3a:	854a                	mv	a0,s2
ffffffffc0205b3c:	f37ff0ef          	jal	ra,ffffffffc0205a72 <syscall_buffer_ok>
ffffffffc0205b40:	c11d                	beqz	a0,ffffffffc0205b66 <sys_exec+0x50>
    return do_execve(name, len, binary, size);
ffffffffc0205b42:	86a2                	mv	a3,s0
}
ffffffffc0205b44:	7402                	ld	s0,32(sp)
ffffffffc0205b46:	70a2                	ld	ra,40(sp)
    return do_execve(name, len, binary, size);
ffffffffc0205b48:	864a                	mv	a2,s2
ffffffffc0205b4a:	85ce                	mv	a1,s3
}
ffffffffc0205b4c:	6942                	ld	s2,16(sp)
ffffffffc0205b4e:	69a2                	ld	s3,8(sp)
    return do_execve(name, len, binary, size);
ffffffffc0205b50:	8526                	mv	a0,s1
}
ffffffffc0205b52:	64e2                	ld	s1,24(sp)
ffffffffc0205b54:	6145                	addi	sp,sp,48
    return do_execve(name, len, binary, size);
ffffffffc0205b56:	e94ff06f          	j	ffffffffc02051ea <do_execve>
         !syscall_buffer_ok((uintptr_t)name, len, 0)) ||
ffffffffc0205b5a:	4601                	li	a2,0
ffffffffc0205b5c:	85ce                	mv	a1,s3
ffffffffc0205b5e:	8526                	mv	a0,s1
ffffffffc0205b60:	f13ff0ef          	jal	ra,ffffffffc0205a72 <syscall_buffer_ok>
    if ((name != NULL && len != 0 &&
ffffffffc0205b64:	f961                	bnez	a0,ffffffffc0205b34 <sys_exec+0x1e>
}
ffffffffc0205b66:	70a2                	ld	ra,40(sp)
ffffffffc0205b68:	7402                	ld	s0,32(sp)
ffffffffc0205b6a:	64e2                	ld	s1,24(sp)
ffffffffc0205b6c:	6942                	ld	s2,16(sp)
ffffffffc0205b6e:	69a2                	ld	s3,8(sp)
ffffffffc0205b70:	5575                	li	a0,-3
ffffffffc0205b72:	6145                	addi	sp,sp,48
ffffffffc0205b74:	8082                	ret

ffffffffc0205b76 <sys_wait>:
    int pid = (int)arg[0];
ffffffffc0205b76:	611c                	ld	a5,0(a0)
{
ffffffffc0205b78:	1101                	addi	sp,sp,-32
ffffffffc0205b7a:	e426                	sd	s1,8(sp)
ffffffffc0205b7c:	ec06                	sd	ra,24(sp)
ffffffffc0205b7e:	e822                	sd	s0,16(sp)
    int pid = (int)arg[0];
ffffffffc0205b80:	0007849b          	sext.w	s1,a5
    if ((int64_t)arg[0] != (int64_t)pid)
ffffffffc0205b84:	02979263          	bne	a5,s1,ffffffffc0205ba8 <sys_wait+0x32>
    int *code_store = (int *)(uintptr_t)arg[1];
ffffffffc0205b88:	6500                	ld	s0,8(a0)
    if (code_store != NULL &&
ffffffffc0205b8a:	c419                	beqz	s0,ffffffffc0205b98 <sys_wait+0x22>
        !syscall_buffer_ok((uintptr_t)code_store, sizeof(*code_store), 1))
ffffffffc0205b8c:	4605                	li	a2,1
ffffffffc0205b8e:	4591                	li	a1,4
ffffffffc0205b90:	8522                	mv	a0,s0
ffffffffc0205b92:	ee1ff0ef          	jal	ra,ffffffffc0205a72 <syscall_buffer_ok>
    if (code_store != NULL &&
ffffffffc0205b96:	c909                	beqz	a0,ffffffffc0205ba8 <sys_wait+0x32>
    return do_wait(pid, code_store);
ffffffffc0205b98:	85a2                	mv	a1,s0
}
ffffffffc0205b9a:	6442                	ld	s0,16(sp)
ffffffffc0205b9c:	60e2                	ld	ra,24(sp)
    return do_wait(pid, code_store);
ffffffffc0205b9e:	8526                	mv	a0,s1
}
ffffffffc0205ba0:	64a2                	ld	s1,8(sp)
ffffffffc0205ba2:	6105                	addi	sp,sp,32
    return do_wait(pid, code_store);
ffffffffc0205ba4:	cd5ff06f          	j	ffffffffc0205878 <do_wait>
}
ffffffffc0205ba8:	60e2                	ld	ra,24(sp)
ffffffffc0205baa:	6442                	ld	s0,16(sp)
ffffffffc0205bac:	64a2                	ld	s1,8(sp)
ffffffffc0205bae:	5575                	li	a0,-3
ffffffffc0205bb0:	6105                	addi	sp,sp,32
ffffffffc0205bb2:	8082                	ret

ffffffffc0205bb4 <sys_fork>:
    struct trapframe *tf = current->tf;
ffffffffc0205bb4:	000ad797          	auipc	a5,0xad
ffffffffc0205bb8:	ae47b783          	ld	a5,-1308(a5) # ffffffffc02b2698 <current>
ffffffffc0205bbc:	73d0                	ld	a2,160(a5)
    return do_fork(0, tf->gpr.sp, tf);
ffffffffc0205bbe:	4501                	li	a0,0
ffffffffc0205bc0:	6a0c                	ld	a1,16(a2)
ffffffffc0205bc2:	89dfe06f          	j	ffffffffc020445e <do_fork>

ffffffffc0205bc6 <sys_exit>:
    return do_exit((int)arg[0]);
ffffffffc0205bc6:	4108                	lw	a0,0(a0)
ffffffffc0205bc8:	d15fe06f          	j	ffffffffc02048dc <do_exit>

ffffffffc0205bcc <syscall>:

void syscall(void)
{
ffffffffc0205bcc:	7139                	addi	sp,sp,-64
    struct trapframe *tf = current->tf;
ffffffffc0205bce:	000ad797          	auipc	a5,0xad
ffffffffc0205bd2:	aca7b783          	ld	a5,-1334(a5) # ffffffffc02b2698 <current>
{
ffffffffc0205bd6:	f822                	sd	s0,48(sp)
    struct trapframe *tf = current->tf;
ffffffffc0205bd8:	73c0                	ld	s0,160(a5)
{
ffffffffc0205bda:	fc06                	sd	ra,56(sp)
    // Keep all 64 bits until after the bounds check: 2^32+SYS_* is invalid.
    uint64_t num = tf->gpr.a0;
    uint64_t arg[5] = {tf->gpr.a1, tf->gpr.a2, tf->gpr.a3,
                       tf->gpr.a4, tf->gpr.a5};
    int ret = -E_INVAL;
    if (num < NUM_SYSCALLS && syscalls[num] != NULL)
ffffffffc0205bdc:	477d                	li	a4,31
    uint64_t arg[5] = {tf->gpr.a1, tf->gpr.a2, tf->gpr.a3,
ffffffffc0205bde:	05843883          	ld	a7,88(s0)
ffffffffc0205be2:	06043803          	ld	a6,96(s0)
ffffffffc0205be6:	742c                	ld	a1,104(s0)
ffffffffc0205be8:	7830                	ld	a2,112(s0)
ffffffffc0205bea:	7c34                	ld	a3,120(s0)
    uint64_t num = tf->gpr.a0;
ffffffffc0205bec:	683c                	ld	a5,80(s0)
    uint64_t arg[5] = {tf->gpr.a1, tf->gpr.a2, tf->gpr.a3,
ffffffffc0205bee:	e446                	sd	a7,8(sp)
ffffffffc0205bf0:	e842                	sd	a6,16(sp)
ffffffffc0205bf2:	ec2e                	sd	a1,24(sp)
ffffffffc0205bf4:	f032                	sd	a2,32(sp)
ffffffffc0205bf6:	f436                	sd	a3,40(sp)
    if (num < NUM_SYSCALLS && syscalls[num] != NULL)
ffffffffc0205bf8:	5575                	li	a0,-3
ffffffffc0205bfa:	00f76c63          	bltu	a4,a5,ffffffffc0205c12 <syscall+0x46>
ffffffffc0205bfe:	078e                	slli	a5,a5,0x3
ffffffffc0205c00:	00002717          	auipc	a4,0x2
ffffffffc0205c04:	1c070713          	addi	a4,a4,448 # ffffffffc0207dc0 <syscalls>
ffffffffc0205c08:	97ba                	add	a5,a5,a4
ffffffffc0205c0a:	639c                	ld	a5,0(a5)
ffffffffc0205c0c:	c399                	beqz	a5,ffffffffc0205c12 <syscall+0x46>
    {
        ret = syscalls[num](arg);
ffffffffc0205c0e:	0028                	addi	a0,sp,8
ffffffffc0205c10:	9782                	jalr	a5
    }
    // do_execve can replace the contents of this frame. Do not restore a copy.
    tf->gpr.a0 = (intptr_t)ret;
}
ffffffffc0205c12:	70e2                	ld	ra,56(sp)
    tf->gpr.a0 = (intptr_t)ret;
ffffffffc0205c14:	e828                	sd	a0,80(s0)
}
ffffffffc0205c16:	7442                	ld	s0,48(sp)
ffffffffc0205c18:	6121                	addi	sp,sp,64
ffffffffc0205c1a:	8082                	ret

ffffffffc0205c1c <hash32>:
 *
 * High bits are more random, so we use them.
 * */
uint32_t
hash32(uint32_t val, unsigned int bits) {
    uint32_t hash = val * GOLDEN_RATIO_PRIME_32;
ffffffffc0205c1c:	9e3707b7          	lui	a5,0x9e370
ffffffffc0205c20:	2785                	addiw	a5,a5,1
ffffffffc0205c22:	02a7853b          	mulw	a0,a5,a0
    return (hash >> (32 - bits));
ffffffffc0205c26:	02000793          	li	a5,32
ffffffffc0205c2a:	9f8d                	subw	a5,a5,a1
}
ffffffffc0205c2c:	00f5553b          	srlw	a0,a0,a5
ffffffffc0205c30:	8082                	ret

ffffffffc0205c32 <printnum>:
 * */
static void
printnum(void (*putch)(int, void*), void *putdat,
        unsigned long long num, unsigned base, int width, int padc) {
    unsigned long long result = num;
    unsigned mod = do_div(result, base);
ffffffffc0205c32:	02069813          	slli	a6,a3,0x20
        unsigned long long num, unsigned base, int width, int padc) {
ffffffffc0205c36:	7179                	addi	sp,sp,-48
    unsigned mod = do_div(result, base);
ffffffffc0205c38:	02085813          	srli	a6,a6,0x20
        unsigned long long num, unsigned base, int width, int padc) {
ffffffffc0205c3c:	e052                	sd	s4,0(sp)
    unsigned mod = do_div(result, base);
ffffffffc0205c3e:	03067a33          	remu	s4,a2,a6
        unsigned long long num, unsigned base, int width, int padc) {
ffffffffc0205c42:	f022                	sd	s0,32(sp)
ffffffffc0205c44:	ec26                	sd	s1,24(sp)
ffffffffc0205c46:	e84a                	sd	s2,16(sp)
ffffffffc0205c48:	f406                	sd	ra,40(sp)
ffffffffc0205c4a:	e44e                	sd	s3,8(sp)
ffffffffc0205c4c:	84aa                	mv	s1,a0
ffffffffc0205c4e:	892e                	mv	s2,a1
    // first recursively print all preceding (more significant) digits
    if (num >= base) {
        printnum(putch, putdat, result, base, width - 1, padc);
    } else {
        // print any needed pad characters before first digit
        while (-- width > 0)
ffffffffc0205c50:	fff7041b          	addiw	s0,a4,-1
    unsigned mod = do_div(result, base);
ffffffffc0205c54:	2a01                	sext.w	s4,s4
    if (num >= base) {
ffffffffc0205c56:	03067e63          	bgeu	a2,a6,ffffffffc0205c92 <printnum+0x60>
ffffffffc0205c5a:	89be                	mv	s3,a5
        while (-- width > 0)
ffffffffc0205c5c:	00805763          	blez	s0,ffffffffc0205c6a <printnum+0x38>
ffffffffc0205c60:	347d                	addiw	s0,s0,-1
            putch(padc, putdat);
ffffffffc0205c62:	85ca                	mv	a1,s2
ffffffffc0205c64:	854e                	mv	a0,s3
ffffffffc0205c66:	9482                	jalr	s1
        while (-- width > 0)
ffffffffc0205c68:	fc65                	bnez	s0,ffffffffc0205c60 <printnum+0x2e>
    }
    // then print this (the least significant) digit
    putch("0123456789abcdef"[mod], putdat);
ffffffffc0205c6a:	1a02                	slli	s4,s4,0x20
ffffffffc0205c6c:	00002797          	auipc	a5,0x2
ffffffffc0205c70:	25478793          	addi	a5,a5,596 # ffffffffc0207ec0 <syscalls+0x100>
ffffffffc0205c74:	020a5a13          	srli	s4,s4,0x20
ffffffffc0205c78:	9a3e                	add	s4,s4,a5
    // Crashes if num >= base. No idea what going on here
    // Here is a quick fix
    // update: Stack grows downward and destory the SBI
    // sbi_console_putchar("0123456789abcdef"[mod]);
    // (*(int *)putdat)++;
}
ffffffffc0205c7a:	7402                	ld	s0,32(sp)
    putch("0123456789abcdef"[mod], putdat);
ffffffffc0205c7c:	000a4503          	lbu	a0,0(s4) # 1000 <_binary_obj___user_faultread_out_size-0x9308>
}
ffffffffc0205c80:	70a2                	ld	ra,40(sp)
ffffffffc0205c82:	69a2                	ld	s3,8(sp)
ffffffffc0205c84:	6a02                	ld	s4,0(sp)
    putch("0123456789abcdef"[mod], putdat);
ffffffffc0205c86:	85ca                	mv	a1,s2
ffffffffc0205c88:	87a6                	mv	a5,s1
}
ffffffffc0205c8a:	6942                	ld	s2,16(sp)
ffffffffc0205c8c:	64e2                	ld	s1,24(sp)
ffffffffc0205c8e:	6145                	addi	sp,sp,48
    putch("0123456789abcdef"[mod], putdat);
ffffffffc0205c90:	8782                	jr	a5
        printnum(putch, putdat, result, base, width - 1, padc);
ffffffffc0205c92:	03065633          	divu	a2,a2,a6
ffffffffc0205c96:	8722                	mv	a4,s0
ffffffffc0205c98:	f9bff0ef          	jal	ra,ffffffffc0205c32 <printnum>
ffffffffc0205c9c:	b7f9                	j	ffffffffc0205c6a <printnum+0x38>

ffffffffc0205c9e <vprintfmt>:
 *
 * Call this function if you are already dealing with a va_list.
 * Or you probably want printfmt() instead.
 * */
void
vprintfmt(void (*putch)(int, void*), void *putdat, const char *fmt, va_list ap) {
ffffffffc0205c9e:	7119                	addi	sp,sp,-128
ffffffffc0205ca0:	f4a6                	sd	s1,104(sp)
ffffffffc0205ca2:	f0ca                	sd	s2,96(sp)
ffffffffc0205ca4:	ecce                	sd	s3,88(sp)
ffffffffc0205ca6:	e8d2                	sd	s4,80(sp)
ffffffffc0205ca8:	e4d6                	sd	s5,72(sp)
ffffffffc0205caa:	e0da                	sd	s6,64(sp)
ffffffffc0205cac:	fc5e                	sd	s7,56(sp)
ffffffffc0205cae:	f06a                	sd	s10,32(sp)
ffffffffc0205cb0:	fc86                	sd	ra,120(sp)
ffffffffc0205cb2:	f8a2                	sd	s0,112(sp)
ffffffffc0205cb4:	f862                	sd	s8,48(sp)
ffffffffc0205cb6:	f466                	sd	s9,40(sp)
ffffffffc0205cb8:	ec6e                	sd	s11,24(sp)
ffffffffc0205cba:	892a                	mv	s2,a0
ffffffffc0205cbc:	84ae                	mv	s1,a1
ffffffffc0205cbe:	8d32                	mv	s10,a2
ffffffffc0205cc0:	8a36                	mv	s4,a3
    register int ch, err;
    unsigned long long num;
    int base, width, precision, lflag, altflag;

    while (1) {
        while ((ch = *(unsigned char *)fmt ++) != '%') {
ffffffffc0205cc2:	02500993          	li	s3,37
            putch(ch, putdat);
        }

        // Process a %-escape sequence
        char padc = ' ';
        width = precision = -1;
ffffffffc0205cc6:	5b7d                	li	s6,-1
ffffffffc0205cc8:	00002a97          	auipc	s5,0x2
ffffffffc0205ccc:	224a8a93          	addi	s5,s5,548 # ffffffffc0207eec <syscalls+0x12c>
        case 'e':
            err = va_arg(ap, int);
            if (err < 0) {
                err = -err;
            }
            if (err > MAXERROR || (p = error_string[err]) == NULL) {
ffffffffc0205cd0:	00002b97          	auipc	s7,0x2
ffffffffc0205cd4:	438b8b93          	addi	s7,s7,1080 # ffffffffc0208108 <error_string>
        while ((ch = *(unsigned char *)fmt ++) != '%') {
ffffffffc0205cd8:	000d4503          	lbu	a0,0(s10)
ffffffffc0205cdc:	001d0413          	addi	s0,s10,1
ffffffffc0205ce0:	01350a63          	beq	a0,s3,ffffffffc0205cf4 <vprintfmt+0x56>
            if (ch == '\0') {
ffffffffc0205ce4:	c121                	beqz	a0,ffffffffc0205d24 <vprintfmt+0x86>
            putch(ch, putdat);
ffffffffc0205ce6:	85a6                	mv	a1,s1
        while ((ch = *(unsigned char *)fmt ++) != '%') {
ffffffffc0205ce8:	0405                	addi	s0,s0,1
            putch(ch, putdat);
ffffffffc0205cea:	9902                	jalr	s2
        while ((ch = *(unsigned char *)fmt ++) != '%') {
ffffffffc0205cec:	fff44503          	lbu	a0,-1(s0)
ffffffffc0205cf0:	ff351ae3          	bne	a0,s3,ffffffffc0205ce4 <vprintfmt+0x46>
        switch (ch = *(unsigned char *)fmt ++) {
ffffffffc0205cf4:	00044603          	lbu	a2,0(s0)
        char padc = ' ';
ffffffffc0205cf8:	02000793          	li	a5,32
        lflag = altflag = 0;
ffffffffc0205cfc:	4c81                	li	s9,0
ffffffffc0205cfe:	4881                	li	a7,0
        width = precision = -1;
ffffffffc0205d00:	5c7d                	li	s8,-1
ffffffffc0205d02:	5dfd                	li	s11,-1
ffffffffc0205d04:	05500513          	li	a0,85
                if (ch < '0' || ch > '9') {
ffffffffc0205d08:	4825                	li	a6,9
        switch (ch = *(unsigned char *)fmt ++) {
ffffffffc0205d0a:	fdd6059b          	addiw	a1,a2,-35
ffffffffc0205d0e:	0ff5f593          	zext.b	a1,a1
ffffffffc0205d12:	00140d13          	addi	s10,s0,1
ffffffffc0205d16:	04b56263          	bltu	a0,a1,ffffffffc0205d5a <vprintfmt+0xbc>
ffffffffc0205d1a:	058a                	slli	a1,a1,0x2
ffffffffc0205d1c:	95d6                	add	a1,a1,s5
ffffffffc0205d1e:	4194                	lw	a3,0(a1)
ffffffffc0205d20:	96d6                	add	a3,a3,s5
ffffffffc0205d22:	8682                	jr	a3
            for (fmt --; fmt[-1] != '%'; fmt --)
                /* do nothing */;
            break;
        }
    }
}
ffffffffc0205d24:	70e6                	ld	ra,120(sp)
ffffffffc0205d26:	7446                	ld	s0,112(sp)
ffffffffc0205d28:	74a6                	ld	s1,104(sp)
ffffffffc0205d2a:	7906                	ld	s2,96(sp)
ffffffffc0205d2c:	69e6                	ld	s3,88(sp)
ffffffffc0205d2e:	6a46                	ld	s4,80(sp)
ffffffffc0205d30:	6aa6                	ld	s5,72(sp)
ffffffffc0205d32:	6b06                	ld	s6,64(sp)
ffffffffc0205d34:	7be2                	ld	s7,56(sp)
ffffffffc0205d36:	7c42                	ld	s8,48(sp)
ffffffffc0205d38:	7ca2                	ld	s9,40(sp)
ffffffffc0205d3a:	7d02                	ld	s10,32(sp)
ffffffffc0205d3c:	6de2                	ld	s11,24(sp)
ffffffffc0205d3e:	6109                	addi	sp,sp,128
ffffffffc0205d40:	8082                	ret
            padc = '0';
ffffffffc0205d42:	87b2                	mv	a5,a2
            goto reswitch;
ffffffffc0205d44:	00144603          	lbu	a2,1(s0)
        switch (ch = *(unsigned char *)fmt ++) {
ffffffffc0205d48:	846a                	mv	s0,s10
ffffffffc0205d4a:	00140d13          	addi	s10,s0,1
ffffffffc0205d4e:	fdd6059b          	addiw	a1,a2,-35
ffffffffc0205d52:	0ff5f593          	zext.b	a1,a1
ffffffffc0205d56:	fcb572e3          	bgeu	a0,a1,ffffffffc0205d1a <vprintfmt+0x7c>
            putch('%', putdat);
ffffffffc0205d5a:	85a6                	mv	a1,s1
ffffffffc0205d5c:	02500513          	li	a0,37
ffffffffc0205d60:	9902                	jalr	s2
            for (fmt --; fmt[-1] != '%'; fmt --)
ffffffffc0205d62:	fff44783          	lbu	a5,-1(s0)
ffffffffc0205d66:	8d22                	mv	s10,s0
ffffffffc0205d68:	f73788e3          	beq	a5,s3,ffffffffc0205cd8 <vprintfmt+0x3a>
ffffffffc0205d6c:	ffed4783          	lbu	a5,-2(s10)
ffffffffc0205d70:	1d7d                	addi	s10,s10,-1
ffffffffc0205d72:	ff379de3          	bne	a5,s3,ffffffffc0205d6c <vprintfmt+0xce>
ffffffffc0205d76:	b78d                	j	ffffffffc0205cd8 <vprintfmt+0x3a>
                precision = precision * 10 + ch - '0';
ffffffffc0205d78:	fd060c1b          	addiw	s8,a2,-48
                ch = *fmt;
ffffffffc0205d7c:	00144603          	lbu	a2,1(s0)
        switch (ch = *(unsigned char *)fmt ++) {
ffffffffc0205d80:	846a                	mv	s0,s10
                if (ch < '0' || ch > '9') {
ffffffffc0205d82:	fd06069b          	addiw	a3,a2,-48
                ch = *fmt;
ffffffffc0205d86:	0006059b          	sext.w	a1,a2
                if (ch < '0' || ch > '9') {
ffffffffc0205d8a:	02d86463          	bltu	a6,a3,ffffffffc0205db2 <vprintfmt+0x114>
                ch = *fmt;
ffffffffc0205d8e:	00144603          	lbu	a2,1(s0)
                precision = precision * 10 + ch - '0';
ffffffffc0205d92:	002c169b          	slliw	a3,s8,0x2
ffffffffc0205d96:	0186873b          	addw	a4,a3,s8
ffffffffc0205d9a:	0017171b          	slliw	a4,a4,0x1
ffffffffc0205d9e:	9f2d                	addw	a4,a4,a1
                if (ch < '0' || ch > '9') {
ffffffffc0205da0:	fd06069b          	addiw	a3,a2,-48
            for (precision = 0; ; ++ fmt) {
ffffffffc0205da4:	0405                	addi	s0,s0,1
                precision = precision * 10 + ch - '0';
ffffffffc0205da6:	fd070c1b          	addiw	s8,a4,-48
                ch = *fmt;
ffffffffc0205daa:	0006059b          	sext.w	a1,a2
                if (ch < '0' || ch > '9') {
ffffffffc0205dae:	fed870e3          	bgeu	a6,a3,ffffffffc0205d8e <vprintfmt+0xf0>
            if (width < 0)
ffffffffc0205db2:	f40ddce3          	bgez	s11,ffffffffc0205d0a <vprintfmt+0x6c>
                width = precision, precision = -1;
ffffffffc0205db6:	8de2                	mv	s11,s8
ffffffffc0205db8:	5c7d                	li	s8,-1
ffffffffc0205dba:	bf81                	j	ffffffffc0205d0a <vprintfmt+0x6c>
            if (width < 0)
ffffffffc0205dbc:	fffdc693          	not	a3,s11
ffffffffc0205dc0:	96fd                	srai	a3,a3,0x3f
ffffffffc0205dc2:	00ddfdb3          	and	s11,s11,a3
        switch (ch = *(unsigned char *)fmt ++) {
ffffffffc0205dc6:	00144603          	lbu	a2,1(s0)
ffffffffc0205dca:	2d81                	sext.w	s11,s11
ffffffffc0205dcc:	846a                	mv	s0,s10
            goto reswitch;
ffffffffc0205dce:	bf35                	j	ffffffffc0205d0a <vprintfmt+0x6c>
            precision = va_arg(ap, int);
ffffffffc0205dd0:	000a2c03          	lw	s8,0(s4)
        switch (ch = *(unsigned char *)fmt ++) {
ffffffffc0205dd4:	00144603          	lbu	a2,1(s0)
            precision = va_arg(ap, int);
ffffffffc0205dd8:	0a21                	addi	s4,s4,8
        switch (ch = *(unsigned char *)fmt ++) {
ffffffffc0205dda:	846a                	mv	s0,s10
            goto process_precision;
ffffffffc0205ddc:	bfd9                	j	ffffffffc0205db2 <vprintfmt+0x114>
    if (lflag >= 2) {
ffffffffc0205dde:	4705                	li	a4,1
            precision = va_arg(ap, int);
ffffffffc0205de0:	008a0593          	addi	a1,s4,8
    if (lflag >= 2) {
ffffffffc0205de4:	01174463          	blt	a4,a7,ffffffffc0205dec <vprintfmt+0x14e>
    else if (lflag) {
ffffffffc0205de8:	1a088e63          	beqz	a7,ffffffffc0205fa4 <vprintfmt+0x306>
        return va_arg(*ap, unsigned long);
ffffffffc0205dec:	000a3603          	ld	a2,0(s4)
ffffffffc0205df0:	46c1                	li	a3,16
ffffffffc0205df2:	8a2e                	mv	s4,a1
            printnum(putch, putdat, num, base, width, padc);
ffffffffc0205df4:	2781                	sext.w	a5,a5
ffffffffc0205df6:	876e                	mv	a4,s11
ffffffffc0205df8:	85a6                	mv	a1,s1
ffffffffc0205dfa:	854a                	mv	a0,s2
ffffffffc0205dfc:	e37ff0ef          	jal	ra,ffffffffc0205c32 <printnum>
            break;
ffffffffc0205e00:	bde1                	j	ffffffffc0205cd8 <vprintfmt+0x3a>
            putch(va_arg(ap, int), putdat);
ffffffffc0205e02:	000a2503          	lw	a0,0(s4)
ffffffffc0205e06:	85a6                	mv	a1,s1
ffffffffc0205e08:	0a21                	addi	s4,s4,8
ffffffffc0205e0a:	9902                	jalr	s2
            break;
ffffffffc0205e0c:	b5f1                	j	ffffffffc0205cd8 <vprintfmt+0x3a>
    if (lflag >= 2) {
ffffffffc0205e0e:	4705                	li	a4,1
            precision = va_arg(ap, int);
ffffffffc0205e10:	008a0593          	addi	a1,s4,8
    if (lflag >= 2) {
ffffffffc0205e14:	01174463          	blt	a4,a7,ffffffffc0205e1c <vprintfmt+0x17e>
    else if (lflag) {
ffffffffc0205e18:	18088163          	beqz	a7,ffffffffc0205f9a <vprintfmt+0x2fc>
        return va_arg(*ap, unsigned long);
ffffffffc0205e1c:	000a3603          	ld	a2,0(s4)
ffffffffc0205e20:	46a9                	li	a3,10
ffffffffc0205e22:	8a2e                	mv	s4,a1
ffffffffc0205e24:	bfc1                	j	ffffffffc0205df4 <vprintfmt+0x156>
        switch (ch = *(unsigned char *)fmt ++) {
ffffffffc0205e26:	00144603          	lbu	a2,1(s0)
            altflag = 1;
ffffffffc0205e2a:	4c85                	li	s9,1
        switch (ch = *(unsigned char *)fmt ++) {
ffffffffc0205e2c:	846a                	mv	s0,s10
            goto reswitch;
ffffffffc0205e2e:	bdf1                	j	ffffffffc0205d0a <vprintfmt+0x6c>
            putch(ch, putdat);
ffffffffc0205e30:	85a6                	mv	a1,s1
ffffffffc0205e32:	02500513          	li	a0,37
ffffffffc0205e36:	9902                	jalr	s2
            break;
ffffffffc0205e38:	b545                	j	ffffffffc0205cd8 <vprintfmt+0x3a>
        switch (ch = *(unsigned char *)fmt ++) {
ffffffffc0205e3a:	00144603          	lbu	a2,1(s0)
            lflag ++;
ffffffffc0205e3e:	2885                	addiw	a7,a7,1
        switch (ch = *(unsigned char *)fmt ++) {
ffffffffc0205e40:	846a                	mv	s0,s10
            goto reswitch;
ffffffffc0205e42:	b5e1                	j	ffffffffc0205d0a <vprintfmt+0x6c>
    if (lflag >= 2) {
ffffffffc0205e44:	4705                	li	a4,1
            precision = va_arg(ap, int);
ffffffffc0205e46:	008a0593          	addi	a1,s4,8
    if (lflag >= 2) {
ffffffffc0205e4a:	01174463          	blt	a4,a7,ffffffffc0205e52 <vprintfmt+0x1b4>
    else if (lflag) {
ffffffffc0205e4e:	14088163          	beqz	a7,ffffffffc0205f90 <vprintfmt+0x2f2>
        return va_arg(*ap, unsigned long);
ffffffffc0205e52:	000a3603          	ld	a2,0(s4)
ffffffffc0205e56:	46a1                	li	a3,8
ffffffffc0205e58:	8a2e                	mv	s4,a1
ffffffffc0205e5a:	bf69                	j	ffffffffc0205df4 <vprintfmt+0x156>
            putch('0', putdat);
ffffffffc0205e5c:	03000513          	li	a0,48
ffffffffc0205e60:	85a6                	mv	a1,s1
ffffffffc0205e62:	e03e                	sd	a5,0(sp)
ffffffffc0205e64:	9902                	jalr	s2
            putch('x', putdat);
ffffffffc0205e66:	85a6                	mv	a1,s1
ffffffffc0205e68:	07800513          	li	a0,120
ffffffffc0205e6c:	9902                	jalr	s2
            num = (unsigned long long)(uintptr_t)va_arg(ap, void *);
ffffffffc0205e6e:	0a21                	addi	s4,s4,8
            goto number;
ffffffffc0205e70:	6782                	ld	a5,0(sp)
ffffffffc0205e72:	46c1                	li	a3,16
            num = (unsigned long long)(uintptr_t)va_arg(ap, void *);
ffffffffc0205e74:	ff8a3603          	ld	a2,-8(s4)
            goto number;
ffffffffc0205e78:	bfb5                	j	ffffffffc0205df4 <vprintfmt+0x156>
            if ((p = va_arg(ap, char *)) == NULL) {
ffffffffc0205e7a:	000a3403          	ld	s0,0(s4)
ffffffffc0205e7e:	008a0713          	addi	a4,s4,8
ffffffffc0205e82:	e03a                	sd	a4,0(sp)
ffffffffc0205e84:	14040263          	beqz	s0,ffffffffc0205fc8 <vprintfmt+0x32a>
            if (width > 0 && padc != '-') {
ffffffffc0205e88:	0fb05763          	blez	s11,ffffffffc0205f76 <vprintfmt+0x2d8>
ffffffffc0205e8c:	02d00693          	li	a3,45
ffffffffc0205e90:	0cd79163          	bne	a5,a3,ffffffffc0205f52 <vprintfmt+0x2b4>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
ffffffffc0205e94:	00044783          	lbu	a5,0(s0)
ffffffffc0205e98:	0007851b          	sext.w	a0,a5
ffffffffc0205e9c:	cf85                	beqz	a5,ffffffffc0205ed4 <vprintfmt+0x236>
ffffffffc0205e9e:	00140a13          	addi	s4,s0,1
                if (altflag && (ch < ' ' || ch > '~')) {
ffffffffc0205ea2:	05e00413          	li	s0,94
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
ffffffffc0205ea6:	000c4563          	bltz	s8,ffffffffc0205eb0 <vprintfmt+0x212>
ffffffffc0205eaa:	3c7d                	addiw	s8,s8,-1
ffffffffc0205eac:	036c0263          	beq	s8,s6,ffffffffc0205ed0 <vprintfmt+0x232>
                    putch('?', putdat);
ffffffffc0205eb0:	85a6                	mv	a1,s1
                if (altflag && (ch < ' ' || ch > '~')) {
ffffffffc0205eb2:	0e0c8e63          	beqz	s9,ffffffffc0205fae <vprintfmt+0x310>
ffffffffc0205eb6:	3781                	addiw	a5,a5,-32
ffffffffc0205eb8:	0ef47b63          	bgeu	s0,a5,ffffffffc0205fae <vprintfmt+0x310>
                    putch('?', putdat);
ffffffffc0205ebc:	03f00513          	li	a0,63
ffffffffc0205ec0:	9902                	jalr	s2
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
ffffffffc0205ec2:	000a4783          	lbu	a5,0(s4)
ffffffffc0205ec6:	3dfd                	addiw	s11,s11,-1
ffffffffc0205ec8:	0a05                	addi	s4,s4,1
ffffffffc0205eca:	0007851b          	sext.w	a0,a5
ffffffffc0205ece:	ffe1                	bnez	a5,ffffffffc0205ea6 <vprintfmt+0x208>
            for (; width > 0; width --) {
ffffffffc0205ed0:	01b05963          	blez	s11,ffffffffc0205ee2 <vprintfmt+0x244>
ffffffffc0205ed4:	3dfd                	addiw	s11,s11,-1
                putch(' ', putdat);
ffffffffc0205ed6:	85a6                	mv	a1,s1
ffffffffc0205ed8:	02000513          	li	a0,32
ffffffffc0205edc:	9902                	jalr	s2
            for (; width > 0; width --) {
ffffffffc0205ede:	fe0d9be3          	bnez	s11,ffffffffc0205ed4 <vprintfmt+0x236>
            if ((p = va_arg(ap, char *)) == NULL) {
ffffffffc0205ee2:	6a02                	ld	s4,0(sp)
ffffffffc0205ee4:	bbd5                	j	ffffffffc0205cd8 <vprintfmt+0x3a>
    if (lflag >= 2) {
ffffffffc0205ee6:	4705                	li	a4,1
            precision = va_arg(ap, int);
ffffffffc0205ee8:	008a0c93          	addi	s9,s4,8
    if (lflag >= 2) {
ffffffffc0205eec:	01174463          	blt	a4,a7,ffffffffc0205ef4 <vprintfmt+0x256>
    else if (lflag) {
ffffffffc0205ef0:	08088d63          	beqz	a7,ffffffffc0205f8a <vprintfmt+0x2ec>
        return va_arg(*ap, long);
ffffffffc0205ef4:	000a3403          	ld	s0,0(s4)
            if ((long long)num < 0) {
ffffffffc0205ef8:	0a044d63          	bltz	s0,ffffffffc0205fb2 <vprintfmt+0x314>
            num = getint(&ap, lflag);
ffffffffc0205efc:	8622                	mv	a2,s0
ffffffffc0205efe:	8a66                	mv	s4,s9
ffffffffc0205f00:	46a9                	li	a3,10
ffffffffc0205f02:	bdcd                	j	ffffffffc0205df4 <vprintfmt+0x156>
            err = va_arg(ap, int);
ffffffffc0205f04:	000a2783          	lw	a5,0(s4)
            if (err > MAXERROR || (p = error_string[err]) == NULL) {
ffffffffc0205f08:	4761                	li	a4,24
            err = va_arg(ap, int);
ffffffffc0205f0a:	0a21                	addi	s4,s4,8
            if (err < 0) {
ffffffffc0205f0c:	41f7d69b          	sraiw	a3,a5,0x1f
ffffffffc0205f10:	8fb5                	xor	a5,a5,a3
ffffffffc0205f12:	40d786bb          	subw	a3,a5,a3
            if (err > MAXERROR || (p = error_string[err]) == NULL) {
ffffffffc0205f16:	02d74163          	blt	a4,a3,ffffffffc0205f38 <vprintfmt+0x29a>
ffffffffc0205f1a:	00369793          	slli	a5,a3,0x3
ffffffffc0205f1e:	97de                	add	a5,a5,s7
ffffffffc0205f20:	639c                	ld	a5,0(a5)
ffffffffc0205f22:	cb99                	beqz	a5,ffffffffc0205f38 <vprintfmt+0x29a>
                printfmt(putch, putdat, "%s", p);
ffffffffc0205f24:	86be                	mv	a3,a5
ffffffffc0205f26:	00000617          	auipc	a2,0x0
ffffffffc0205f2a:	1f260613          	addi	a2,a2,498 # ffffffffc0206118 <etext+0x2c>
ffffffffc0205f2e:	85a6                	mv	a1,s1
ffffffffc0205f30:	854a                	mv	a0,s2
ffffffffc0205f32:	0ce000ef          	jal	ra,ffffffffc0206000 <printfmt>
ffffffffc0205f36:	b34d                	j	ffffffffc0205cd8 <vprintfmt+0x3a>
                printfmt(putch, putdat, "error %d", err);
ffffffffc0205f38:	00002617          	auipc	a2,0x2
ffffffffc0205f3c:	fa860613          	addi	a2,a2,-88 # ffffffffc0207ee0 <syscalls+0x120>
ffffffffc0205f40:	85a6                	mv	a1,s1
ffffffffc0205f42:	854a                	mv	a0,s2
ffffffffc0205f44:	0bc000ef          	jal	ra,ffffffffc0206000 <printfmt>
ffffffffc0205f48:	bb41                	j	ffffffffc0205cd8 <vprintfmt+0x3a>
                p = "(null)";
ffffffffc0205f4a:	00002417          	auipc	s0,0x2
ffffffffc0205f4e:	f8e40413          	addi	s0,s0,-114 # ffffffffc0207ed8 <syscalls+0x118>
                for (width -= strnlen(p, precision); width > 0; width --) {
ffffffffc0205f52:	85e2                	mv	a1,s8
ffffffffc0205f54:	8522                	mv	a0,s0
ffffffffc0205f56:	e43e                	sd	a5,8(sp)
ffffffffc0205f58:	0e2000ef          	jal	ra,ffffffffc020603a <strnlen>
ffffffffc0205f5c:	40ad8dbb          	subw	s11,s11,a0
ffffffffc0205f60:	01b05b63          	blez	s11,ffffffffc0205f76 <vprintfmt+0x2d8>
                    putch(padc, putdat);
ffffffffc0205f64:	67a2                	ld	a5,8(sp)
ffffffffc0205f66:	00078a1b          	sext.w	s4,a5
                for (width -= strnlen(p, precision); width > 0; width --) {
ffffffffc0205f6a:	3dfd                	addiw	s11,s11,-1
                    putch(padc, putdat);
ffffffffc0205f6c:	85a6                	mv	a1,s1
ffffffffc0205f6e:	8552                	mv	a0,s4
ffffffffc0205f70:	9902                	jalr	s2
                for (width -= strnlen(p, precision); width > 0; width --) {
ffffffffc0205f72:	fe0d9ce3          	bnez	s11,ffffffffc0205f6a <vprintfmt+0x2cc>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
ffffffffc0205f76:	00044783          	lbu	a5,0(s0)
ffffffffc0205f7a:	00140a13          	addi	s4,s0,1
ffffffffc0205f7e:	0007851b          	sext.w	a0,a5
ffffffffc0205f82:	d3a5                	beqz	a5,ffffffffc0205ee2 <vprintfmt+0x244>
                if (altflag && (ch < ' ' || ch > '~')) {
ffffffffc0205f84:	05e00413          	li	s0,94
ffffffffc0205f88:	bf39                	j	ffffffffc0205ea6 <vprintfmt+0x208>
        return va_arg(*ap, int);
ffffffffc0205f8a:	000a2403          	lw	s0,0(s4)
ffffffffc0205f8e:	b7ad                	j	ffffffffc0205ef8 <vprintfmt+0x25a>
        return va_arg(*ap, unsigned int);
ffffffffc0205f90:	000a6603          	lwu	a2,0(s4)
ffffffffc0205f94:	46a1                	li	a3,8
ffffffffc0205f96:	8a2e                	mv	s4,a1
ffffffffc0205f98:	bdb1                	j	ffffffffc0205df4 <vprintfmt+0x156>
ffffffffc0205f9a:	000a6603          	lwu	a2,0(s4)
ffffffffc0205f9e:	46a9                	li	a3,10
ffffffffc0205fa0:	8a2e                	mv	s4,a1
ffffffffc0205fa2:	bd89                	j	ffffffffc0205df4 <vprintfmt+0x156>
ffffffffc0205fa4:	000a6603          	lwu	a2,0(s4)
ffffffffc0205fa8:	46c1                	li	a3,16
ffffffffc0205faa:	8a2e                	mv	s4,a1
ffffffffc0205fac:	b5a1                	j	ffffffffc0205df4 <vprintfmt+0x156>
                    putch(ch, putdat);
ffffffffc0205fae:	9902                	jalr	s2
ffffffffc0205fb0:	bf09                	j	ffffffffc0205ec2 <vprintfmt+0x224>
                putch('-', putdat);
ffffffffc0205fb2:	85a6                	mv	a1,s1
ffffffffc0205fb4:	02d00513          	li	a0,45
ffffffffc0205fb8:	e03e                	sd	a5,0(sp)
ffffffffc0205fba:	9902                	jalr	s2
                num = -(long long)num;
ffffffffc0205fbc:	6782                	ld	a5,0(sp)
ffffffffc0205fbe:	8a66                	mv	s4,s9
ffffffffc0205fc0:	40800633          	neg	a2,s0
ffffffffc0205fc4:	46a9                	li	a3,10
ffffffffc0205fc6:	b53d                	j	ffffffffc0205df4 <vprintfmt+0x156>
            if (width > 0 && padc != '-') {
ffffffffc0205fc8:	03b05163          	blez	s11,ffffffffc0205fea <vprintfmt+0x34c>
ffffffffc0205fcc:	02d00693          	li	a3,45
ffffffffc0205fd0:	f6d79de3          	bne	a5,a3,ffffffffc0205f4a <vprintfmt+0x2ac>
                p = "(null)";
ffffffffc0205fd4:	00002417          	auipc	s0,0x2
ffffffffc0205fd8:	f0440413          	addi	s0,s0,-252 # ffffffffc0207ed8 <syscalls+0x118>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
ffffffffc0205fdc:	02800793          	li	a5,40
ffffffffc0205fe0:	02800513          	li	a0,40
ffffffffc0205fe4:	00140a13          	addi	s4,s0,1
ffffffffc0205fe8:	bd6d                	j	ffffffffc0205ea2 <vprintfmt+0x204>
ffffffffc0205fea:	00002a17          	auipc	s4,0x2
ffffffffc0205fee:	eefa0a13          	addi	s4,s4,-273 # ffffffffc0207ed9 <syscalls+0x119>
ffffffffc0205ff2:	02800513          	li	a0,40
ffffffffc0205ff6:	02800793          	li	a5,40
                if (altflag && (ch < ' ' || ch > '~')) {
ffffffffc0205ffa:	05e00413          	li	s0,94
ffffffffc0205ffe:	b565                	j	ffffffffc0205ea6 <vprintfmt+0x208>

ffffffffc0206000 <printfmt>:
printfmt(void (*putch)(int, void*), void *putdat, const char *fmt, ...) {
ffffffffc0206000:	715d                	addi	sp,sp,-80
    va_start(ap, fmt);
ffffffffc0206002:	02810313          	addi	t1,sp,40
printfmt(void (*putch)(int, void*), void *putdat, const char *fmt, ...) {
ffffffffc0206006:	f436                	sd	a3,40(sp)
    vprintfmt(putch, putdat, fmt, ap);
ffffffffc0206008:	869a                	mv	a3,t1
printfmt(void (*putch)(int, void*), void *putdat, const char *fmt, ...) {
ffffffffc020600a:	ec06                	sd	ra,24(sp)
ffffffffc020600c:	f83a                	sd	a4,48(sp)
ffffffffc020600e:	fc3e                	sd	a5,56(sp)
ffffffffc0206010:	e0c2                	sd	a6,64(sp)
ffffffffc0206012:	e4c6                	sd	a7,72(sp)
    va_start(ap, fmt);
ffffffffc0206014:	e41a                	sd	t1,8(sp)
    vprintfmt(putch, putdat, fmt, ap);
ffffffffc0206016:	c89ff0ef          	jal	ra,ffffffffc0205c9e <vprintfmt>
}
ffffffffc020601a:	60e2                	ld	ra,24(sp)
ffffffffc020601c:	6161                	addi	sp,sp,80
ffffffffc020601e:	8082                	ret

ffffffffc0206020 <strlen>:
 * The strlen() function returns the length of string @s.
 * */
size_t
strlen(const char *s) {
    size_t cnt = 0;
    while (*s ++ != '\0') {
ffffffffc0206020:	00054783          	lbu	a5,0(a0)
strlen(const char *s) {
ffffffffc0206024:	872a                	mv	a4,a0
    size_t cnt = 0;
ffffffffc0206026:	4501                	li	a0,0
    while (*s ++ != '\0') {
ffffffffc0206028:	cb81                	beqz	a5,ffffffffc0206038 <strlen+0x18>
        cnt ++;
ffffffffc020602a:	0505                	addi	a0,a0,1
    while (*s ++ != '\0') {
ffffffffc020602c:	00a707b3          	add	a5,a4,a0
ffffffffc0206030:	0007c783          	lbu	a5,0(a5)
ffffffffc0206034:	fbfd                	bnez	a5,ffffffffc020602a <strlen+0xa>
ffffffffc0206036:	8082                	ret
    }
    return cnt;
}
ffffffffc0206038:	8082                	ret

ffffffffc020603a <strnlen>:
 * @len if there is no '\0' character among the first @len characters
 * pointed by @s.
 * */
size_t
strnlen(const char *s, size_t len) {
    size_t cnt = 0;
ffffffffc020603a:	4781                	li	a5,0
    while (cnt < len && *s ++ != '\0') {
ffffffffc020603c:	e589                	bnez	a1,ffffffffc0206046 <strnlen+0xc>
ffffffffc020603e:	a811                	j	ffffffffc0206052 <strnlen+0x18>
        cnt ++;
ffffffffc0206040:	0785                	addi	a5,a5,1
    while (cnt < len && *s ++ != '\0') {
ffffffffc0206042:	00f58863          	beq	a1,a5,ffffffffc0206052 <strnlen+0x18>
ffffffffc0206046:	00f50733          	add	a4,a0,a5
ffffffffc020604a:	00074703          	lbu	a4,0(a4)
ffffffffc020604e:	fb6d                	bnez	a4,ffffffffc0206040 <strnlen+0x6>
ffffffffc0206050:	85be                	mv	a1,a5
    }
    return cnt;
}
ffffffffc0206052:	852e                	mv	a0,a1
ffffffffc0206054:	8082                	ret

ffffffffc0206056 <strcpy>:
char *
strcpy(char *dst, const char *src) {
#ifdef __HAVE_ARCH_STRCPY
    return __strcpy(dst, src);
#else
    char *p = dst;
ffffffffc0206056:	87aa                	mv	a5,a0
    while ((*p ++ = *src ++) != '\0')
ffffffffc0206058:	0005c703          	lbu	a4,0(a1) # fffffffffffff000 <end+0x3fd4c94c>
ffffffffc020605c:	0785                	addi	a5,a5,1
ffffffffc020605e:	0585                	addi	a1,a1,1
ffffffffc0206060:	fee78fa3          	sb	a4,-1(a5)
ffffffffc0206064:	fb75                	bnez	a4,ffffffffc0206058 <strcpy+0x2>
        /* nothing */;
    return dst;
#endif /* __HAVE_ARCH_STRCPY */
}
ffffffffc0206066:	8082                	ret

ffffffffc0206068 <strcmp>:
int
strcmp(const char *s1, const char *s2) {
#ifdef __HAVE_ARCH_STRCMP
    return __strcmp(s1, s2);
#else
    while (*s1 != '\0' && *s1 == *s2) {
ffffffffc0206068:	00054783          	lbu	a5,0(a0)
        s1 ++, s2 ++;
    }
    return (int)((unsigned char)*s1 - (unsigned char)*s2);
ffffffffc020606c:	0005c703          	lbu	a4,0(a1)
    while (*s1 != '\0' && *s1 == *s2) {
ffffffffc0206070:	cb89                	beqz	a5,ffffffffc0206082 <strcmp+0x1a>
        s1 ++, s2 ++;
ffffffffc0206072:	0505                	addi	a0,a0,1
ffffffffc0206074:	0585                	addi	a1,a1,1
    while (*s1 != '\0' && *s1 == *s2) {
ffffffffc0206076:	fee789e3          	beq	a5,a4,ffffffffc0206068 <strcmp>
    return (int)((unsigned char)*s1 - (unsigned char)*s2);
ffffffffc020607a:	0007851b          	sext.w	a0,a5
#endif /* __HAVE_ARCH_STRCMP */
}
ffffffffc020607e:	9d19                	subw	a0,a0,a4
ffffffffc0206080:	8082                	ret
ffffffffc0206082:	4501                	li	a0,0
ffffffffc0206084:	bfed                	j	ffffffffc020607e <strcmp+0x16>

ffffffffc0206086 <strncmp>:
 * the characters differ, until a terminating null-character is reached, or
 * until @n characters match in both strings, whichever happens first.
 * */
int
strncmp(const char *s1, const char *s2, size_t n) {
    while (n > 0 && *s1 != '\0' && *s1 == *s2) {
ffffffffc0206086:	c20d                	beqz	a2,ffffffffc02060a8 <strncmp+0x22>
ffffffffc0206088:	962e                	add	a2,a2,a1
ffffffffc020608a:	a031                	j	ffffffffc0206096 <strncmp+0x10>
        n --, s1 ++, s2 ++;
ffffffffc020608c:	0505                	addi	a0,a0,1
    while (n > 0 && *s1 != '\0' && *s1 == *s2) {
ffffffffc020608e:	00e79a63          	bne	a5,a4,ffffffffc02060a2 <strncmp+0x1c>
ffffffffc0206092:	00b60b63          	beq	a2,a1,ffffffffc02060a8 <strncmp+0x22>
ffffffffc0206096:	00054783          	lbu	a5,0(a0)
        n --, s1 ++, s2 ++;
ffffffffc020609a:	0585                	addi	a1,a1,1
    while (n > 0 && *s1 != '\0' && *s1 == *s2) {
ffffffffc020609c:	fff5c703          	lbu	a4,-1(a1)
ffffffffc02060a0:	f7f5                	bnez	a5,ffffffffc020608c <strncmp+0x6>
    }
    return (n == 0) ? 0 : (int)((unsigned char)*s1 - (unsigned char)*s2);
ffffffffc02060a2:	40e7853b          	subw	a0,a5,a4
}
ffffffffc02060a6:	8082                	ret
    return (n == 0) ? 0 : (int)((unsigned char)*s1 - (unsigned char)*s2);
ffffffffc02060a8:	4501                	li	a0,0
ffffffffc02060aa:	8082                	ret

ffffffffc02060ac <strchr>:
 * The strchr() function returns a pointer to the first occurrence of
 * character in @s. If the value is not found, the function returns 'NULL'.
 * */
char *
strchr(const char *s, char c) {
    while (*s != '\0') {
ffffffffc02060ac:	00054783          	lbu	a5,0(a0)
ffffffffc02060b0:	c799                	beqz	a5,ffffffffc02060be <strchr+0x12>
        if (*s == c) {
ffffffffc02060b2:	00f58763          	beq	a1,a5,ffffffffc02060c0 <strchr+0x14>
    while (*s != '\0') {
ffffffffc02060b6:	00154783          	lbu	a5,1(a0)
            return (char *)s;
        }
        s ++;
ffffffffc02060ba:	0505                	addi	a0,a0,1
    while (*s != '\0') {
ffffffffc02060bc:	fbfd                	bnez	a5,ffffffffc02060b2 <strchr+0x6>
    }
    return NULL;
ffffffffc02060be:	4501                	li	a0,0
}
ffffffffc02060c0:	8082                	ret

ffffffffc02060c2 <memset>:
memset(void *s, char c, size_t n) {
#ifdef __HAVE_ARCH_MEMSET
    return __memset(s, c, n);
#else
    char *p = s;
    while (n -- > 0) {
ffffffffc02060c2:	ca01                	beqz	a2,ffffffffc02060d2 <memset+0x10>
ffffffffc02060c4:	962a                	add	a2,a2,a0
    char *p = s;
ffffffffc02060c6:	87aa                	mv	a5,a0
        *p ++ = c;
ffffffffc02060c8:	0785                	addi	a5,a5,1
ffffffffc02060ca:	feb78fa3          	sb	a1,-1(a5)
    while (n -- > 0) {
ffffffffc02060ce:	fec79de3          	bne	a5,a2,ffffffffc02060c8 <memset+0x6>
    }
    return s;
#endif /* __HAVE_ARCH_MEMSET */
}
ffffffffc02060d2:	8082                	ret

ffffffffc02060d4 <memcpy>:
#ifdef __HAVE_ARCH_MEMCPY
    return __memcpy(dst, src, n);
#else
    const char *s = src;
    char *d = dst;
    while (n -- > 0) {
ffffffffc02060d4:	ca19                	beqz	a2,ffffffffc02060ea <memcpy+0x16>
ffffffffc02060d6:	962e                	add	a2,a2,a1
    char *d = dst;
ffffffffc02060d8:	87aa                	mv	a5,a0
        *d ++ = *s ++;
ffffffffc02060da:	0005c703          	lbu	a4,0(a1)
ffffffffc02060de:	0585                	addi	a1,a1,1
ffffffffc02060e0:	0785                	addi	a5,a5,1
ffffffffc02060e2:	fee78fa3          	sb	a4,-1(a5)
    while (n -- > 0) {
ffffffffc02060e6:	fec59ae3          	bne	a1,a2,ffffffffc02060da <memcpy+0x6>
    }
    return dst;
#endif /* __HAVE_ARCH_MEMCPY */
}
ffffffffc02060ea:	8082                	ret
