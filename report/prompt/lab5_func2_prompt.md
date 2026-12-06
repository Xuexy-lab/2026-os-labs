## [PROMPT]

**任务**　修改 `kern/process/proc.c`。让第一个用户程序从内核线程启动，在用户态执行，并在退出后由父进程回收。

**操作要求**　直接修改工程中的实际文件。只在 `lab5 function2` 标记处补全或修正，保留注释和 `YOUR CODE`。

**输出要求**　按下面三部分完成实现并在同一轮自检。核对改动范围，用工程 Makefile 强制重新编译 `obj/kern/process/proc.o`，分别检查默认分支和带齐 `TEST`、`TESTSTART`、`TESTSIZE` 的 hello 分支。工具和其他模块齐全时运行 `make grade`。最后写明实际改了什么、哪项检查通过、哪项受阻及原因。

## [RELY]

- **进程和链表**　`proc.h` 中的 `tf` 保存陷入现场，`context` 保存调度现场。`cptr` 指向最年轻的直接子进程，沿 `optr` 可以遍历其兄姐。当前 `proc.c` 已有模块三的 `do_fork`、`copy_mm`，以及维护进程关系的 `set_links`、`remove_links`。idleproc 计入进程总数，但不在 `proc_list` 中。
- **启动和返回**　`kern/process/entry.S` 从 s0 取线程函数、从 s1 取参数。`forkrets(tf)` 在 `kern/trap/trapentry.S` 中接入异常返回路径。按讲义约定，返回用户态后再次陷入时使用的内核栈顶位于该帧末尾。
- **内存和 ELF**　按 `libs/elf.h` 的 `elfhdr`、`proghdr` 读镜像。用户栈由 `USTACKTOP`、`USTACKSIZE` 定位。`mm->pgdir` 是内核虚拟地址，`proc->pgdir` 是物理地址。按本工程的 `mm_map`、`pgdir_alloc_page`、`exit_mmap` 和引用计数接口管理映射。新数据页需要显式清零。
- **用户参数与测试**　`copy_from_user(mm, dst, src, len, writable)` 和 `copy_to_user(mm, dst, src, len)` 在 `vmm.c` 中检查访问范围。mm 为空时按内核地址检查。测试入口和输出以 `user/`、`tools/grade.sh`、`tools/test_lab5.c` 为准。

## [GUARANTEE]

核对基线中已有的前三个函数，补全其余六个函数。保留以下签名。必要的前置声明和 `static` 辅助函数放在本模块标记内。

```c
static struct proc_struct *alloc_proc(void);
int kernel_thread(int (*fn)(void *), void *arg, uint32_t clone_flags);
static void copy_thread(struct proc_struct *proc, uintptr_t esp, struct trapframe *tf);
static int init_main(void *arg);
static int user_main(void *arg);
static int kernel_execve(const char *name, unsigned char *binary, size_t size);
int do_execve(const char *name, size_t len, unsigned char *binary, size_t size);
static int load_icode(unsigned char *binary, size_t size);
int do_wait(int pid, int *code_store);
```

## [SPECIFICATION]

### alloc_proc

- **Pre-Condition**　内核堆可用，调用者需要一个尚未加入进程表的 PCB。
- **Post-Condition**　成功返回初始化好的 PCB，失败返回 NULL。
- **Case 1**　分配成功时清零 PCB，设为 `PROC_UNINIT`、pid 为 -1，使用内核页目录，初始化进程链表和哈希链表节点。父子指针、mm 和等待状态均为空或零。
- **Case 2**　分配失败时返回 NULL，进程表和进程数保持原值。

### kernel_thread

- **Pre-Condition**　当前进程有效，调用者提供线程函数和参数。
- **Post-Condition**　成功返回新线程 PID，失败返回 `do_fork` 的错误码。
- **Requirements**　新线程从 S 态进入 `kernel_thread_entry`，能取得原函数和参数。按现有约定设置返回后的中断状态，保留调用者传入的标志并加入 `CLONE_VM`。

### copy_thread

- **Pre-Condition**　子进程已有独立内核栈，调用者提供父进程或新内核线程的 trapframe。
- **Post-Condition**　子进程拥有自己的现场，首次调度从 `forkret` 开始，`context.sp` 指向该现场，子进程返回值 a0 为 0。
- **Case 1**　传入非零 esp 时，把它作为恢复执行后的栈指针。
- **Case 2**　esp 为零且来自用户态时，保留原用户 sp，使子进程能在复制后的用户栈上继续执行。
- **Case 3**　esp 为零且启动内核线程时，在内核栈顶留出完整 trapframe。线程后续 C 调用从这块区域下方用栈，直到首次 exec 都能安全使用该帧。

### init_main

- **Pre-Condition**　当前进程是 initproc，可调用 `kernel_thread` 启动 `user_main`。
- **Post-Condition**　用户进程及随后托管给 init 的后代都被回收，init 保持存活。
- **Case 1**　创建成功后持续等待。每成功回收一个子进程就再等一次，以覆盖后代被重新托管的情况。
- **Case 2**　等待返回 `-E_BAD_PROC` 表示已无子进程。检查子链为空、系统只余 idle 和 init、进程链表只含 init，再输出 `all user-mode processes have quit.` 和 `init check memory pass.`。空闲页数只作诊断。
- **Case 3**　创建失败或等待返回其他错误时，报告失败，避免误报正常收尾。

### user_main

- **Pre-Condition**　过渡内核线程已运行，选定的用户程序已嵌入镜像。
- **Post-Condition**　成功后由当前线程执行所选用户程序。若启动调用意外返回，显式报告失败。
- **Case 1**　默认编译时用已有的 `KERNEL_EXECVE(exit)` 启动 exit。
- **Case 2**　定义 TEST 时用 `KERNEL_EXECVE2(TEST, TESTSTART, TESTSIZE)` 启动指定程序。

### kernel_execve

- **Pre-Condition**　从 S 态内核线程调用，名称和嵌入镜像有效，当前线程已有独立保存的 trapframe。
- **Post-Condition**　装载成功后从 ELF 入口在 U 态执行。装载失败时返回错误码。
- **Case 1**　替换映像成功后，将已准备好的 trapframe 交给 `forkrets`，沿现有返回路径执行 sret。
- **Case 2**　替换失败时，将错误交回 `user_main`，只在现场有效且装载成功后进入返回路径。
- **Requirements**　成功路径在调用 `forkrets` 前关闭本地中断，使恢复 `sscratch` 和寄存器的过程免受中断。保持关中断直到 `sret` 按已保存的 SPIE 恢复中断状态。

### do_execve

- **Pre-Condition**　当前进程有可写的 trapframe。名称和镜像来自调用者，其长度和可读性需要检查。
- **Post-Condition**　成功后当前进程使用新名称、新地址空间及新入口，旧 mm 的引用已正确处理。
- **Case 1**　首次启动时旧 mm 为空。按内核地址检查参数，直接使用嵌入镜像。两条 exec 路径都将有效名称按 `min(len, PROC_NAME_LEN)` 个字节复制到可容纳终止符的本地数组，并补上 `\0`。有效长名称截短后继续装载。
- **Case 2**　用户进程替换映像时，在旧页表仍有效时保存名称并校验整个镜像可读。本工程的 SLOB 对部分大块请求会低估所需页数。确认 `size > 0` 后，用 `(size - 1) / PGSIZE + 1` 算出页数，调用 `alloc_pages` 暂存镜像。复制失败、装载失败或成功时，均用原页指针和相同页数调用 `free_pages` 释放一次。保存成功后切离旧页表，再减少旧 mm 的引用，只有最后一个引用消失时才释放旧映射和页目录。
- **Case 3**　参数无效或准备临时缓冲失败时，释放临时资源，返回错误并保留旧环境。若旧环境已拆除而新程序装载失败，清理临时资源并退出当前进程。
- **Requirements**　切换期间保证进程记录的页目录与硬件使用的页表一致，并刷新 TLB。

### load_icode

- **Pre-Condition**　当前进程准备接收新映像，输入为仍可读取的字节缓冲区和长度。文件头和程序头可能未自然对齐。
- **Post-Condition**　成功时新 mm 生效，旧寄存器内容已清理，入口、用户 sp 和 sstatus 已准备好。失败时返回错误并释放本次已分配的资源。
- **Case 1**　合法的 ELF64 小端 RISC-V 可执行文件，只装载非空 PT_LOAD 段。按段权限映射，复制文件内的字节，把其余空间清零，覆盖首尾不满一页、纯 BSS 和跨页 BSS。用户栈可读写，栈顶页清零，栈底保留保护页。
- **Case 2**　文件或程序头表截断、段超出文件或用户空间、文件长度大于内存长度、段对齐非法、映射页重叠、段与用户栈冲突、非空段无有效权限或入口不在可执行段内，均返回错误。边界运算要覆盖整数溢出。
  对每个 `PT_LOAD`，先检查 `p_filesz <= p_memsz`，再判断是否跳过空段。两者均为零时可跳过；`p_memsz == 0` 且 `p_filesz > 0` 时必须报错；只有 `p_filesz == 0` 而 `p_memsz > 0` 时按纯 BSS 装载。
- **Case 3**　创建 mm、页目录、段映射或栈页时资源不足，按已成功的分配逐项清理。只有所有段和用户栈都就绪后，才能提交新 mm。
- **Requirements**　用户页带 U 权限，RISC-V 可写页同时可读。写完所有可执行页后，在当前核首次执行该映像前执行 `fence.i` 同步取指。页表切换时仍需刷新 TLB。用户返回现场的 SPP、SIE 清零，SPIE 置位，sp 指向 `USTACKTOP`，epc 指向入口。

### do_wait

- **Pre-Condition**　当前进程可等待其直接子进程。pid 为 0 表示任一子进程，正数指定 PID，退出码指针允许为 NULL。
- **Post-Condition**　成功只回收一个直接子进程并返回 0。错误返回时，尚待回收的子进程仍可供后续等待。
- **Case 1**　pid 为负数或没有匹配的直接子进程时，返回 `-E_BAD_PROC`。非空退出码地址不可写时返回 `-E_INVAL`。
- **Case 2**　匹配到僵尸子进程时，按需先写退出码。写入成功或指针为空时，才摘除进程关系和哈希节点、回收内核栈和 PCB。写入失败则保留僵尸。
- **Case 3**　有匹配子进程但仍在运行时，父进程进入 `PROC_SLEEPING` 并设置 `WT_CHILD`，恢复中断后调度。被唤醒后重新检查退出标志和子进程状态。
- **Case 4**　父进程收到 `PF_EXITING` 时，离开临界区并按被终止路径退出，避免再次睡眠。
- **Requirements**　检查退出请求、扫描子进程和决定睡眠须在同一关中断临界区内完成，避免漏掉唤醒。子进程的用户地址空间由退出路径释放。