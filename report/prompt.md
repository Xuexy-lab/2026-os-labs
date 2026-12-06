# Lab5 提示词汇总

以下按来源保留本次提供的提示词原文；报告中的提示词与独立文件分别收录。


## 独立提示词：lab5_cow_prompt.md

来源：[report/prompt/lab5_cow_prompt.md](prompt/lab5_cow_prompt.md)

[PROMPT]

**任务**：
在现有 fork 实现基础上增加 COW（写时复制）机制。

1. fork 时：父子进程拥有独立页表，共享用户物理页；原本可写的页面均设为只读，并标记为 COW。
2. 读取时：共享页面，不复制。
3. 写入时：触发写页面异常，内核复制该页并更新写入方映射；若原页已经独占，则直接恢复写权限。
4. 恢复执行：重新执行原写指令，使父子修改互不影响。

不涉及 Dirty COW 漏洞模拟与修复。

**操作要求**：
- 直接修改项目实际文件。
- 新建 `kern/mm/cow.c` 和 `kern/mm/cow.h`，集中实现新增 COW 逻辑。
- 保留现有代码、注释和标记，优先在已有标记位置修改。
- 已实现的 fork 功能直接复用，不重新实现或复制到新文件。
- 仅修改 COW 接入所必需的函数、页表标志、头文件引用和构建配置。
- 依赖缺失时明确报告，不扩大修改范围。

**输出要求**：
完成修改后，简要说明修改位置、实现要点和验证结果；未运行的测试明确标注。


[RELY]

实现前阅读相关定义和调用处，确认权限位、返回值、引用计数及资源所有权。

复用：
- 地址空间管理：`find_vma`、`lock_mm/unlock_mm`。
- 页面分配与映射：`get_pte`、`pte2page`、`alloc_page`、`page2kva`、`page_insert`。
- 引用计数、释放及 TLB：从项目中查找并复用对应接口。
- 核心结构体：`mm_struct`、`vma_struct`、`Page`、`trapframe`。

重点确认：
- 页表软件保留位是否被占用，权限掩码是否保留 COW 标记。
- `page_insert` 对新旧页面引用计数及失败资源归属的处理。
- 写页面异常的分派路径、故障地址来源和异常返回约定。
- 现有同步机制及换页机制是否支持共享物理页。


[GUARANTEE]

新增文件及接口：

```c
// kern/mm/cow.h

// fork 时，为一个已映射用户页建立父子共享映射。
int cow_share_page(pde_t *to, pde_t *from, uintptr_t addr);

// 处理已通过 VMA 写权限检查的 COW 写缺页。
int cow_resolve(pde_t *pgdir, uintptr_t addr);
```

修改既有接口：

```c
// kern/mm/pmm.c
int copy_range(pde_t *to, pde_t *from,
               uintptr_t start, uintptr_t end, bool share);
```

- 新接口成功返回 `0`，失败返回项目约定的负错误码。
- `cow.h` 添加头文件保护，声明所需类型和接口。
- 在现有页表标志定义处添加 `PTE_COW`，使用未占用的软件保留位。
- 确保 `cow.c` 参与编译，仅在必要时修改构建配置。


[SPECIFICATION]

## do_fork

- 复用现有实现，无需因 COW 重写。
- 保留原有创建、登记、调度和失败回收逻辑。

## copy_mm

- 复用现有实现。
- 普通 fork 仍创建独立 `mm_struct` 和页表。
- `CLONE_VM` 分支保持原来的地址空间共享语义，不改为 COW。

## dup_mmap

- 复用现有 VMA 复制及 `copy_range` 调用。
- 保留 VMA 原有权限，不能清除 `VM_WRITE`。
- 保留现有锁约定及失败清理分工。

## copy_range

- 保留区间检查、对齐检查及未映射区域跳过逻辑。
- 将普通 fork 路径中的“分配新页并复制内容”替换为调用 `cow_share_page`。
- 保留 `share` 参数原有的显式共享语义。
- 失败时返回错误，由既有上层路径回收已建立的目标映射。
- 不重复实现 `cow.c` 内的逻辑。

## cow_share_page

- 检查源页表项是有效的用户叶子映射，按页处理地址。
- 原本可写的页面：父子映射指向同一物理页，均清除 `PTE_W` 并设置 `PTE_COW`。
- 已有 COW 页面：子映射继续保留 COW 标记，支持再次 fork。
- 真正只读页面：共享物理页，但不新增 COW 标记。
- 保留其他必要权限，不扩大访问权限。
- 复用 `page_insert` 管理映射引用，不重复增加引用计数。
- 修改父页表权限后刷新对应 TLB。
- 失败后保证父进程仍可正常运行，不遗留双方均可直接写入的共享私有页。

## cow_resolve

- 检查 PTE 有效且带 `PTE_COW`；调用者须先验证 VMA 允许写入。
- 确认原物理页已独占时，直接恢复写权限并清除 COW。
- 原物理页仍共享时：
  1. 分配新页。
  2. 复制完整页内容。
  3. 替换当前进程映射，恢复写权限并清除 COW。
- 保留其他必要权限，更新映射后刷新 TLB。
- 核对引用计数含义后再使用独占判断。
- 通过既有映射接口维护新旧页面引用，禁止重复增减或提前释放。
- 分配失败时保留旧映射；映射失败时释放尚未移交的新页。

## 缺页处理接入

- 在现有异常路径识别：
  - 写页面异常；
  - 地址位于合法且允许写入的 VMA；
  - PTE 有效且带 COW 标记。
- 满足条件时调用 `cow_resolve`。
- 成功后重新执行原指令，不推进 `epc`。
- 保留普通缺页处理及非法访问处理逻辑。
- 检查内核写用户内存路径，避免绕过 COW 或错误处理内核态缺页。

## 同步与回收

- 复用现有引用计数及解除映射接口，保证共享页仅在最后一个引用释放后回收。
- 页面共享、COW 拆分及失败返回时，正确维护引用计数和资源所有权。
- 遵循项目现有同步机制，保证页面状态判断与映射更新正确。
- 已有回收逻辑能够支持 COW 时直接复用，不重写无关函数。


## 独立提示词：lab5_func1_4_prompt.md

来源：[report/prompt/lab5_func1_4_prompt.md](prompt/lab5_func1_4_prompt.md)

# [PROMPT]

完成 uCore Lab5 中成员 A 负责的实验内容，包括：

1. 迁移 Lab3 的异常、中断处理代码及 Lab4 的进程调度代码。
2. 完善 `trapentry.S`，支持用户态和内核态之间的异常进入与返回。
3. 实现功能模块一：用户态系统调用。
4. 实现功能模块四：其余系统调用。
5. 实现 Challenge 中 COW 写缺页异常处理。
6. 整合成员 C 已完成的代码，进行编译和回归测试。

**操作要求：**

- 首先阅读当前项目源码、实验要求及之前 Lab3、Lab4 的实现。
- 以当前 Lab5 项目为基础，直接修改对应文件，不改变原有函数签名和项目结构。
- 保留实验注释，将本人负责部分的 `YOUR CODE` 替换为学号 `2513447`。
- 严格遵守小组分工，不覆盖其他成员的实现和学号标记。
- 不修改教师提供的测试程序及评分脚本。
- 按模块完成开发与测试，记录实际遇到的问题及解决过程。

# [RELY]

依赖当前项目中的以下文件、接口及已有实现：

- `kern/trap/trap.c`、`trapentry.S`、`trap.h`：异常分发、trapframe、SAVE_ALL 及 RISC-V 特权级切换机制。
- `kern/syscall/syscall.c`、`user/libs/syscall.c`、`libs/unistd.h`：系统调用分发表、系统调用编号及参数传递约定。
- `kern/process/proc.c`、`proc.h`：进程控制块、进程状态、父子进程关系及进程管理接口。
- `kern/schedule/sched.c`：Lab4 的调度机制及 Lab5 已有的 `wakeup_proc`。
- `kern/mm/pmm.c`、`vmm.c`、`mmu.h` 及对应头文件：页表管理、地址空间管理、物理页引用计数及 COW 相关接口。
- `tools/grade.sh`、`tools/inject.py`、`tools/test_lab5.c`：教师提供的测试与评分机制。

系统调用遵循当前项目的 ABI：`a0` 保存系统调用编号及返回值，`a1` 至 `a5` 传递参数。

将成员 C 提供的 `copy_range`、`dup_mmap`、`copy_mm`、`do_fork` 按函数进行合并，保留其学号 `2513907`，并补齐遗漏的学号标记。

`proc_run`、`copy_thread`、`kernel_execve`、`do_execve`、`load_icode`、`do_wait` 等函数由成员 B 负责；COW 共享映射及页表权限维护由成员 C 负责。所有接口以实际源码为准，不重复实现队友负责的功能。

# [GUARANTEE]

保证完成以下函数及相关功能：

| 文件 | 函数或模块 |
|---|---|
| `kern/trap/trap.c` | `interrupt_handler`、`exception_handler` |
| `kern/trap/trapentry.S` | `RESTORE_ALL`、`__alltraps`、`__trapret`、`forkrets` |
| `kern/schedule/sched.c` | `schedule` |
| `kern/syscall/syscall.c` | `syscall` 及九个 `sys_*` 函数 |
| `kern/process/proc.c` | `do_exit`、`do_yield`、`do_kill` |
| `kern/mm/vmm.c` 等 | COW 写缺页处理接口 |

保证用户程序能够通过 `ecall` 进入内核，完成系统调用后通过 `sret` 返回用户态；正确处理系统调用参数、返回值、进程状态变化以及 COW 页面权限和引用计数。

保持其他模块的原有功能不受影响。若队友负责的依赖尚未完成，应优先完成能够独立实现和验证的部分，明确记录依赖关系，不使用虚假占位实现通过测试。

# [SPECIFICATION]

## 1. Lab3、Lab4 代码迁移

### interrupt_handler

**Pre-Condition：** 当前异常现场有效，已获取 Lab3 的中断处理实现。

**Post-Condition：** 正确处理时钟等中断，设置下一次时钟中断，并与当前进程的 `need_resched` 及调度机制衔接。

### trapentry.S

**Pre-Condition：** 已明确 SAVE_ALL、trapframe 布局、`sscratch` 及用户栈和内核栈的使用约定。

**Post-Condition：**

- 正确保存和恢复通用寄存器、`sstatus`、`sepc` 及栈指针。
- 根据 `SSTATUS_SPP` 判断返回的目标特权级。
- 返回用户态前，在 `sscratch` 中保存内核栈顶；返回内核态时保持其为 0。
- 正确支持用户态、内核态的异常进入与返回，以及新进程通过 `forkrets` 恢复现场。

### schedule

**Pre-Condition：** 当前进程及进程链表已初始化。

**Post-Condition：** 选择处于 `PROC_RUNNABLE` 状态的进程运行，正确更新 `need_resched` 和运行次数，无可运行进程时选择 `idleproc`。

保留 Lab5 中已有的 `wakeup_proc` 逻辑及临界区保护机制。

## 2. 功能模块一：用户态系统调用

### void exception_handler(struct trapframe *tf)

**Pre-Condition：** `tf` 为当前异常对应的有效现场。

**Post-Condition：**

- 发生用户态 `ecall` 时，将 `tf->epc` 增加 4，并调用 `syscall()`。
- 合法 COW 写缺页异常进入 COW 处理流程。
- 非法用户态异常终止对应进程，不影响其他进程。
- 与成员 B 的 `kernel_execve` 异常触发及用户态返回机制兼容。

### void syscall(void)

**Pre-Condition：** 当前进程及其 trapframe 有效。

**Post-Condition：** 从 trapframe 中获取系统调用编号和参数，通过 `syscalls` 分发表执行对应函数，并将返回值写入 `a0`。

对于越界或不存在的系统调用编号，返回 `-E_INVAL`，不得直接导致内核崩溃。

### sys_* 系列函数

**Pre-Condition：** 参数数组按照系统调用 ABI 正确传递，参数值可能非法。

**Post-Condition：** 正确调用对应的内核接口并返回执行结果。

| 函数 | 对应操作 |
|---|---|
| `sys_exit` | 调用 `do_exit` |
| `sys_fork` | 调用 `do_fork` |
| `sys_wait` | 调用 `do_wait` |
| `sys_exec` | 调用 `do_execve` |
| `sys_yield` | 调用 `do_yield` |
| `sys_kill` | 调用 `do_kill` |
| `sys_getpid` | 返回 `current->pid` |
| `sys_putc` | 调用 `cputchar` |
| `sys_pgdir` | 调用 `print_pgdir` |

保证参数类型转换、用户指针检查及返回值正确，并与底层函数已有的检查机制保持一致。

## 3. 功能模块四：其余系统调用

### int do_exit(int error_code)

**Pre-Condition：** 当前进程有效，且具有完整的进程管理信息。

**Post-Condition：**

- 正确释放或减少当前进程的地址空间引用。
- 保存退出码，将进程状态设置为 `PROC_ZOMBIE`。
- 唤醒正在等待的父进程，将遗留子进程交给 `initproc`。
- 调用 `schedule()`，不再返回原执行流程。

**Requirements：** 禁止 `idleproc` 和 `initproc` 正常退出；释放用户页表前切换至安全的内核页表；PCB 和内核栈由 `do_wait` 最终回收，不能提前释放。

### int do_yield(void)

**Pre-Condition：** 当前进程有效。

**Post-Condition：** 将 `current->need_resched` 设置为 `true`，返回 0。

### int do_kill(int pid)

**Pre-Condition：** 进程管理及查找机制有效，PID 可能非法。

**Post-Condition：** 查找目标进程，设置 `PF_EXITING` 标志，必要时唤醒处于可中断等待状态的进程。

非法 PID 返回对应错误码，其中 `do_kill(-1)` 返回 `-E_INVAL`。禁止直接释放目标进程资源，并保护 `idleproc` 和 `initproc` 的生命周期。

## 4. Challenge：COW 写缺页异常处理

### int cow_handle_fault(struct mm_struct *mm, uintptr_t addr)

函数名称及具体接口可根据成员 C 的实际实现调整。

**Pre-Condition：** 已发生写缺页异常，相关页表管理及物理页引用计数接口可用。

**Post-Condition：**

- 检查异常地址、VMA 权限、页表项及 COW 标志，确认该页面允许进行 COW 修复。
- 若物理页引用计数大于 1，分配新物理页、复制原有内容并建立私有映射。
- 若引用计数等于 1，直接恢复页面写权限。
- 正确清除 COW 标志，维护页表、引用计数及 TLB 的一致性。
- 修复成功后保持原 `epc` 不变，使原写入指令重新执行。
- 修复失败时保留原有映射，并返回相应错误。

**Requirements：**

- 区分真正只读页面与 COW 页面。
- 避免重复修改物理页引用计数。
- 保证权限检查、引用计数判断和映射更新过程的同步性。
- 与成员 B 的内核写入路径及成员 C 的共享映射机制保持兼容。

## 5. 实验验证与交付

完成代码修改后，执行：

    make clean
    make
    make grade

重点验证系统调用、进程退出、进程调度、非法访问以及父子进程的数据隔离、COW 单引用恢复、只读页面保护、分配失败及资源回收等功能。

生成以下材料：

- `Lab5_2513447_实验报告.md`：按照 Lab3、Lab4 的报告格式，记录模块功能、Spec、最终 Prompt、核心实现、测试结果及知识点总结，补充 COW 状态转换图和实验思考题。
- `Lab5_2513447_AI迭代记录.md`：记录各模块实际遇到的 Bug、原因分析、提示词调整及解决结果。
- 双重 GDB 调试指南：沿用 Lab2 的三终端调试方式，观察用户态 `ecall`、QEMU 特权级切换、内核系统调用处理、TCG 指令翻译及 `sret` 返回过程。
- 实际编译测试日志及修改文件列表。

所有实验结果必须来自实际运行，尚未验证的内容明确标注，不虚构 Bug、测试结果或调试记录。完成后检查本人负责部分的学号标记，不擅自执行 `git push`。

## 独立提示词：lab5_func2_prompt.md

来源：[report/prompt/lab5_func2_prompt.md](prompt/lab5_func2_prompt.md)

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

## 独立提示词：lab5_func3_prompt.md

来源：[report/prompt/lab5_func3_prompt.md](prompt/lab5_func3_prompt.md)

[PROMPT]

**任务**：修改 `kern/process/proc.c`、`kern/mm/vmm.c`、`kern/mm/pmm.c`，实现进程复制模块，完成子进程创建、地址空间共享或复制、进程登记及调度准备。

**操作要求**：直接修改项目实际文件，仅在标记位置补全指定函数。保留现有代码、注释和标记，不修改其他函数。

**输出要求**：完成修改后，简要说明实现要点和验证结果；未运行的测试明确标注。

[RELY]

实现前阅读相关定义和调用处，确认参数、返回值、引用计数及资源所有权。复用以下接口和数据结构：

- 进程创建：`alloc_proc`、`setup_kstack`、`copy_thread`。
- 进程登记与调度：`get_pid`、`set_links`、`hash_proc`、`wakeup_proc`、`current`、`proc_list`、`hash_list`。
- 地址空间管理：`mm_create`、`setup_pgdir`、`lock_mm/unlock_mm`、`find_vma`。
- 页面复制与映射：`get_pte`、`page_insert`、`page2kva`、`pte2page`、`alloc_page`。
- 核心结构体：`proc_struct`、`mm_struct`、`vma_struct`、`trapframe`。

VMA 创建、插入、引用计数及资源释放所需接口，从项目中查找并复用。

[GUARANTEE]

必须实现或修改的主要接口：

```c
// kern/process/proc.c
int do_fork(uint32_t clone_flags, uintptr_t stack, struct trapframe *tf);
static int copy_mm(uint32_t clone_flags, struct proc_struct *proc);

// kern/mm/vmm.c
int dup_mmap(struct mm_struct *to, struct mm_struct *from);

// kern/mm/pmm.c
int copy_range(pde_t *to, pde_t *from,
               uintptr_t start, uintptr_t end, bool share);
```

仅补全上述接口，不新增无关辅助函数、宏或静态变量。依赖缺失时明确报告，不扩大修改范围。

[SPECIFICATION]

## do_fork

- 检查进程数量，创建子进程结构，分配独立内核栈。
- 调用 `copy_mm`、`copy_thread`，正确设置 trapframe、用户栈和调度上下文。
- 准备成功后，在必要临界区内分配 PID、登记进程并维护父子关系及进程计数，再唤醒子进程。
- 父进程成功返回子进程 PID，子进程从 fork 返回时得到 `0`。
- 失败时逆序释放资源，返回相应错误码，禁止登记或调度不完整的子进程。

## copy_mm

- 父进程无用户地址空间时，按现有内核线程约定处理。
- 设置 `CLONE_VM` 时共享父进程的 `mm_struct`，正确增加引用计数。
- 否则创建独立 `mm_struct` 和页目录，调用 `dup_mmap` 复制地址空间。
- 成功后设置子进程的内存管理和页目录字段；失败时回收已创建资源，不破坏父进程。

## dup_mmap

- 遵循现有锁约定，遍历源 VMA，复制区间及权限属性。
- 使用现有插入接口，保证目标 VMA 有序且不重叠。
- 调用 `copy_range` 复制对应区域，独立复制路径不得意外共享可写页。
- 与上层明确失败清理分工，避免泄漏或重复释放。

## copy_range

- 检查区间与对齐要求，遍历半开区间 `[start, end)`，跳过未映射区域。
- 独立复制时分配目标物理页，复制完整页内容，再建立目标映射。
- 保持源页的权限语义，不照搬源物理页号，不扩大访问权限。
- 按项目约定处理 `share`，不自行引入写时复制。
- 遵循映射接口的引用计数和 TLB 更新约定；失败时释放尚未移交目标地址空间的资源，并返回错误。

所有函数遵循项目现有同步机制，避免长时间关闭中断执行内存复制。在环境允许时执行编译及已有 fork 测试，检查返回值、内存隔离和退出回收；未测试路径如实说明。

## 报告提示词：模块一、四与 COW 写缺页处理

来源：[实验报告](report.md)对应模块“最终提示词”。

# [PROMPT]

完成 uCore Lab5 中成员 A 负责的实验内容，包括：

1. 迁移 Lab3 的异常、中断处理代码及 Lab4 的进程调度代码。
2. 完善 `trapentry.S`，支持用户态和内核态之间的异常进入与返回。
3. 实现功能模块一：用户态系统调用。
4. 实现功能模块四：其余系统调用。
5. 实现 Challenge 中 COW 写缺页异常处理。
6. 整合成员 C 已完成的代码，进行编译和回归测试。

**操作要求：**

- 首先阅读当前项目源码、实验要求及之前 Lab3、Lab4 的实现。
- 以当前 Lab5 项目为基础，直接修改对应文件，不改变原有函数签名和项目结构。
- 保留实验注释，将本人负责部分的 `YOUR CODE` 替换为学号 `2513447`。
- 严格遵守小组分工，不覆盖其他成员的实现和学号标记。
- 不修改教师提供的测试程序及评分脚本。
- 按模块完成开发与测试，记录实际遇到的问题及解决过程。

# [RELY]

依赖当前项目中的以下文件、接口及已有实现：

- `kern/trap/trap.c`、`trapentry.S`、`trap.h`：异常分发、trapframe、SAVE_ALL 及 RISC-V 特权级切换机制。
- `kern/syscall/syscall.c`、`user/libs/syscall.c`、`libs/unistd.h`：系统调用分发表、系统调用编号及参数传递约定。
- `kern/process/proc.c`、`proc.h`：进程控制块、进程状态、父子进程关系及进程管理接口。
- `kern/schedule/sched.c`：Lab4 的调度机制及 Lab5 已有的 `wakeup_proc`。
- `kern/mm/pmm.c`、`vmm.c`、`mmu.h` 及对应头文件：页表管理、地址空间管理、物理页引用计数及 COW 相关接口。
- `tools/grade.sh`、`tools/inject.py`、`tools/test_lab5.c`：教师提供的测试与评分机制。

系统调用遵循当前项目的 ABI：`a0` 保存系统调用编号及返回值，`a1` 至 `a5` 传递参数。

将成员 C 提供的 `copy_range`、`dup_mmap`、`copy_mm`、`do_fork` 按函数进行合并，保留其学号 `2513907`，并补齐遗漏的学号标记。

`proc_run`、`copy_thread`、`kernel_execve`、`do_execve`、`load_icode`、`do_wait` 等函数由成员 B 负责；COW 共享映射及页表权限维护由成员 C 负责。所有接口以实际源码为准，不重复实现队友负责的功能。

# [GUARANTEE]

保证完成以下函数及相关功能：

| 文件 | 函数或模块 |
|---|---|
| `kern/trap/trap.c` | `interrupt_handler`、`exception_handler` |
| `kern/trap/trapentry.S` | `RESTORE_ALL`、`__alltraps`、`__trapret`、`forkrets` |
| `kern/schedule/sched.c` | `schedule` |
| `kern/syscall/syscall.c` | `syscall` 及九个 `sys_*` 函数 |
| `kern/process/proc.c` | `do_exit`、`do_yield`、`do_kill` |
| `kern/mm/vmm.c` 等 | COW 写缺页处理接口 |

保证用户程序能够通过 `ecall` 进入内核，完成系统调用后通过 `sret` 返回用户态；正确处理系统调用参数、返回值、进程状态变化以及 COW 页面权限和引用计数。

保持其他模块的原有功能不受影响。若队友负责的依赖尚未完成，应优先完成能够独立实现和验证的部分，明确记录依赖关系，不使用虚假占位实现通过测试。

# [SPECIFICATION]

## 1. Lab3、Lab4 代码迁移

### interrupt_handler

**Pre-Condition：** 当前异常现场有效，已获取 Lab3 的中断处理实现。

**Post-Condition：** 正确处理时钟等中断，设置下一次时钟中断，并与当前进程的 `need_resched` 及调度机制衔接。

### trapentry.S

**Pre-Condition：** 已明确 SAVE_ALL、trapframe 布局、`sscratch` 及用户栈和内核栈的使用约定。

**Post-Condition：**

- 正确保存和恢复通用寄存器、`sstatus`、`sepc` 及栈指针。
- 根据 `SSTATUS_SPP` 判断返回的目标特权级。
- 返回用户态前，在 `sscratch` 中保存内核栈顶；返回内核态时保持其为 0。
- 正确支持用户态、内核态的异常进入与返回，以及新进程通过 `forkrets` 恢复现场。

### schedule

**Pre-Condition：** 当前进程及进程链表已初始化。

**Post-Condition：** 选择处于 `PROC_RUNNABLE` 状态的进程运行，正确更新 `need_resched` 和运行次数，无可运行进程时选择 `idleproc`。

保留 Lab5 中已有的 `wakeup_proc` 逻辑及临界区保护机制。

## 2. 功能模块一：用户态系统调用

### void exception_handler(struct trapframe *tf)

**Pre-Condition：** `tf` 为当前异常对应的有效现场。

**Post-Condition：**

- 发生用户态 `ecall` 时，将 `tf->epc` 增加 4，并调用 `syscall()`。
- 合法 COW 写缺页异常进入 COW 处理流程。
- 非法用户态异常终止对应进程，不影响其他进程。
- 与成员 B 的 `kernel_execve` 异常触发及用户态返回机制兼容。

### void syscall(void)

**Pre-Condition：** 当前进程及其 trapframe 有效。

**Post-Condition：** 从 trapframe 中获取系统调用编号和参数，通过 `syscalls` 分发表执行对应函数，并将返回值写入 `a0`。

对于越界或不存在的系统调用编号，返回 `-E_INVAL`，不得直接导致内核崩溃。

### sys_* 系列函数

**Pre-Condition：** 参数数组按照系统调用 ABI 正确传递，参数值可能非法。

**Post-Condition：** 正确调用对应的内核接口并返回执行结果。

| 函数 | 对应操作 |
|---|---|
| `sys_exit` | 调用 `do_exit` |
| `sys_fork` | 调用 `do_fork` |
| `sys_wait` | 调用 `do_wait` |
| `sys_exec` | 调用 `do_execve` |
| `sys_yield` | 调用 `do_yield` |
| `sys_kill` | 调用 `do_kill` |
| `sys_getpid` | 返回 `current->pid` |
| `sys_putc` | 调用 `cputchar` |
| `sys_pgdir` | 调用 `print_pgdir` |

保证参数类型转换、用户指针检查及返回值正确，并与底层函数已有的检查机制保持一致。

## 3. 功能模块四：其余系统调用

### int do_exit(int error_code)

**Pre-Condition：** 当前进程有效，且具有完整的进程管理信息。

**Post-Condition：**

- 正确释放或减少当前进程的地址空间引用。
- 保存退出码，将进程状态设置为 `PROC_ZOMBIE`。
- 唤醒正在等待的父进程，将遗留子进程交给 `initproc`。
- 调用 `schedule()`，不再返回原执行流程。

**Requirements：** 禁止 `idleproc` 和 `initproc` 正常退出；释放用户页表前切换至安全的内核页表；PCB 和内核栈由 `do_wait` 最终回收，不能提前释放。

### int do_yield(void)

**Pre-Condition：** 当前进程有效。

**Post-Condition：** 将 `current->need_resched` 设置为 `true`，返回 0。

### int do_kill(int pid)

**Pre-Condition：** 进程管理及查找机制有效，PID 可能非法。

**Post-Condition：** 查找目标进程，设置 `PF_EXITING` 标志，必要时唤醒处于可中断等待状态的进程。

非法 PID 返回对应错误码，其中 `do_kill(-1)` 返回 `-E_INVAL`。禁止直接释放目标进程资源，并保护 `idleproc` 和 `initproc` 的生命周期。

## 4. Challenge：COW 写缺页异常处理

### int cow_handle_fault(struct mm_struct *mm, uintptr_t addr)

函数名称及具体接口可根据成员 C 的实际实现调整。

**Pre-Condition：** 已发生写缺页异常，相关页表管理及物理页引用计数接口可用。

**Post-Condition：**

- 检查异常地址、VMA 权限、页表项及 COW 标志，确认该页面允许进行 COW 修复。
- 若物理页引用计数大于 1，分配新物理页、复制原有内容并建立私有映射。
- 若引用计数等于 1，直接恢复页面写权限。
- 正确清除 COW 标志，维护页表、引用计数及 TLB 的一致性。
- 修复成功后保持原 `epc` 不变，使原写入指令重新执行。
- 修复失败时保留原有映射，并返回相应错误。

**Requirements：**

- 区分真正只读页面与 COW 页面。
- 避免重复修改物理页引用计数。
- 保证权限检查、引用计数判断和映射更新过程的同步性。
- 与成员 B 的内核写入路径及成员 C 的共享映射机制保持兼容。

## 5. 实验验证与交付

完成代码修改后，执行：

    make clean
    make
    make grade

重点验证系统调用、进程退出、进程调度、非法访问以及父子进程的数据隔离、COW 单引用恢复、只读页面保护、分配失败及资源回收等功能。



## 报告提示词：模块二：创建加载第一个用户进程

来源：[实验报告](report.md)对应模块“最终提示词”。

## [PROMPT]

**任务**　修改 `kern/process/proc.c`，完成 Lab5 模块二。让第一个用户程序从内核线程启动，在用户态执行，并在退出后由父进程回收。

**操作要求**　直接修改工程中的实际文件。从已合入 Lab4 和模块三、末尾 `function2` 仍为空的版本开始。只在 `lab5 function2` 标记处补全或修正，保留注释和 `YOUR CODE`。复用已经满足规格的实现，保留队友代码；本次范围不含 Challenge。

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


## 报告提示词：模块三：复制用户进程

来源：[实验报告](report.md)对应模块“最终提示词”。


[PROMPT]

**任务**：修改 `kern/process/proc.c`、`kern/mm/vmm.c`、`kern/mm/pmm.c`，实现进程复制模块，完成子进程创建、地址空间共享或复制、进程登记及调度准备。

**操作要求**：直接修改项目实际文件，仅在标记位置补全指定函数。保留现有代码、注释和标记，不修改其他函数。

**输出要求**：完成修改后，简要说明实现要点和验证结果；未运行的测试明确标注。

[RELY]

实现前阅读相关定义和调用处，确认参数、返回值、引用计数及资源所有权。复用以下接口和数据结构：

- 进程创建：`alloc_proc`、`setup_kstack`、`copy_thread`。
- 进程登记与调度：`get_pid`、`set_links`、`hash_proc`、`wakeup_proc`、`current`、`proc_list`、`hash_list`。
- 地址空间管理：`mm_create`、`setup_pgdir`、`lock_mm/unlock_mm`、`find_vma`。
- 页面复制与映射：`get_pte`、`page_insert`、`page2kva`、`pte2page`、`alloc_page`。
- 核心结构体：`proc_struct`、`mm_struct`、`vma_struct`、`trapframe`。

VMA 创建、插入、引用计数及资源释放所需接口，从项目中查找并复用。

[GUARANTEE]

必须实现或修改的主要接口：

```c
// kern/process/proc.c
int do_fork(uint32_t clone_flags, uintptr_t stack, struct trapframe *tf);
static int copy_mm(uint32_t clone_flags, struct proc_struct *proc);

// kern/mm/vmm.c
int dup_mmap(struct mm_struct *to, struct mm_struct *from);

// kern/mm/pmm.c
int copy_range(pde_t *to, pde_t *from,
               uintptr_t start, uintptr_t end, bool share);
```

仅补全上述接口，不新增无关辅助函数、宏或静态变量。依赖缺失时明确报告，不扩大修改范围。

[SPECIFICATION]

## do_fork

- 检查进程数量，创建子进程结构，分配独立内核栈。
- 调用 `copy_mm`、`copy_thread`，正确设置 trapframe、用户栈和调度上下文。
- 准备成功后，在必要临界区内分配 PID、登记进程并维护父子关系及进程计数，再唤醒子进程。
- 父进程成功返回子进程 PID，子进程从 fork 返回时得到 `0`。
- 失败时逆序释放资源，返回相应错误码，禁止登记或调度不完整的子进程。

## copy_mm

- 父进程无用户地址空间时，按现有内核线程约定处理。
- 设置 `CLONE_VM` 时共享父进程的 `mm_struct`，正确增加引用计数。
- 否则创建独立 `mm_struct` 和页目录，调用 `dup_mmap` 复制地址空间。
- 成功后设置子进程的内存管理和页目录字段；失败时回收已创建资源，不破坏父进程。

## dup_mmap

- 遵循现有锁约定，遍历源 VMA，复制区间及权限属性。
- 使用现有插入接口，保证目标 VMA 有序且不重叠。
- 调用 `copy_range` 复制对应区域，独立复制路径不得意外共享可写页。
- 与上层明确失败清理分工，避免泄漏或重复释放。

## copy_range

- 检查区间与对齐要求，遍历半开区间 `[start, end)`，跳过未映射区域。
- 独立复制时分配目标物理页，复制完整页内容，再建立目标映射。
- 保持源页的权限语义，不照搬源物理页号，不扩大访问权限。
- 按项目约定处理 `share`，不自行引入写时复制。
- 遵循映射接口的引用计数和 TLB 更新约定；失败时释放尚未移交目标地址空间的资源，并返回错误。

所有函数遵循项目现有同步机制，避免长时间关闭中断执行内存复制。在环境允许时执行编译及已有 fork 测试，检查返回值、内存隔离和退出回收；未测试路径如实说明。


## 报告提示词：Challenge 1：COW

来源：[实验报告](report.md)对应模块“最终提示词”。

[PROMPT]

**任务**：
在现有 fork 实现基础上增加 COW（写时复制）机制。

1. fork 时：父子进程拥有独立页表，共享用户物理页；原本可写的页面均设为只读，并标记为 COW。
2. 读取时：共享页面，不复制。
3. 写入时：触发写页面异常，内核复制该页并更新写入方映射；若原页已经独占，则直接恢复写权限。
4. 恢复执行：重新执行原写指令，使父子修改互不影响。

不涉及 Dirty COW 漏洞模拟与修复。

**操作要求**：
- 直接修改项目实际文件。
- 新建 `kern/mm/cow.c` 和 `kern/mm/cow.h`，集中实现新增 COW 逻辑。
- 保留现有代码、注释和标记，优先在已有标记位置修改。
- 已实现的 fork 功能直接复用，不重新实现或复制到新文件。
- 仅修改 COW 接入所必需的函数、页表标志、头文件引用和构建配置。
- 依赖缺失时明确报告，不扩大修改范围。

**输出要求**：
完成修改后，简要说明修改位置、实现要点和验证结果；未运行的测试明确标注。


[RELY]

实现前阅读相关定义和调用处，确认权限位、返回值、引用计数及资源所有权。

复用：
- 地址空间管理：`find_vma`、`lock_mm/unlock_mm`。
- 页面分配与映射：`get_pte`、`pte2page`、`alloc_page`、`page2kva`、`page_insert`。
- 引用计数、释放及 TLB：从项目中查找并复用对应接口。
- 核心结构体：`mm_struct`、`vma_struct`、`Page`、`trapframe`。

重点确认：
- 页表软件保留位是否被占用，权限掩码是否保留 COW 标记。
- `page_insert` 对新旧页面引用计数及失败资源归属的处理。
- 写页面异常的分派路径、故障地址来源和异常返回约定。
- 现有同步机制及换页机制是否支持共享物理页。


[GUARANTEE]

新增文件及接口：

```c
// kern/mm/cow.h

// fork 时，为一个已映射用户页建立父子共享映射。
int cow_share_page(pde_t *to, pde_t *from, uintptr_t addr);

// 处理已通过 VMA 写权限检查的 COW 写缺页。
int cow_resolve(pde_t *pgdir, uintptr_t addr);
```

修改既有接口：

```c
// kern/mm/pmm.c
int copy_range(pde_t *to, pde_t *from,
               uintptr_t start, uintptr_t end, bool share);
```

- 新接口成功返回 `0`，失败返回项目约定的负错误码。
- `cow.h` 添加头文件保护，声明所需类型和接口。
- 在现有页表标志定义处添加 `PTE_COW`，使用未占用的软件保留位。
- 确保 `cow.c` 参与编译，仅在必要时修改构建配置。


[SPECIFICATION]

## do_fork

- 复用现有实现，无需因 COW 重写。
- 保留原有创建、登记、调度和失败回收逻辑。

## copy_mm

- 复用现有实现。
- 普通 fork 仍创建独立 `mm_struct` 和页表。
- `CLONE_VM` 分支保持原来的地址空间共享语义，不改为 COW。

## dup_mmap

- 复用现有 VMA 复制及 `copy_range` 调用。
- 保留 VMA 原有权限，不能清除 `VM_WRITE`。
- 保留现有锁约定及失败清理分工。

## copy_range

- 保留区间检查、对齐检查及未映射区域跳过逻辑。
- 将普通 fork 路径中的“分配新页并复制内容”替换为调用 `cow_share_page`。
- 保留 `share` 参数原有的显式共享语义。
- 失败时返回错误，由既有上层路径回收已建立的目标映射。
- 不重复实现 `cow.c` 内的逻辑。

## cow_share_page

- 检查源页表项是有效的用户叶子映射，按页处理地址。
- 原本可写的页面：父子映射指向同一物理页，均清除 `PTE_W` 并设置 `PTE_COW`。
- 已有 COW 页面：子映射继续保留 COW 标记，支持再次 fork。
- 真正只读页面：共享物理页，但不新增 COW 标记。
- 保留其他必要权限，不扩大访问权限。
- 复用 `page_insert` 管理映射引用，不重复增加引用计数。
- 修改父页表权限后刷新对应 TLB。
- 失败后保证父进程仍可正常运行，不遗留双方均可直接写入的共享私有页。

## cow_resolve

- 检查 PTE 有效且带 `PTE_COW`；调用者须先验证 VMA 允许写入。
- 确认原物理页已独占时，直接恢复写权限并清除 COW。
- 原物理页仍共享时：
  1. 分配新页。
  2. 复制完整页内容。
  3. 替换当前进程映射，恢复写权限并清除 COW。
- 保留其他必要权限，更新映射后刷新 TLB。
- 核对引用计数含义后再使用独占判断。
- 通过既有映射接口维护新旧页面引用，禁止重复增减或提前释放。
- 分配失败时保留旧映射；映射失败时释放尚未移交的新页。

## 缺页处理接入

- 在现有异常路径识别：
  - 写页面异常；
  - 地址位于合法且允许写入的 VMA；
  - PTE 有效且带 COW 标记。
- 满足条件时调用 `cow_resolve`。
- 成功后重新执行原指令，不推进 `epc`。
- 保留普通缺页处理及非法访问处理逻辑。
- 检查内核写用户内存路径，避免绕过 COW 或错误处理内核态缺页。

## 同步与回收

- 复用现有引用计数及解除映射接口，保证共享页仅在最后一个引用释放后回收。
- 页面共享、COW 拆分及失败返回时，正确维护引用计数和资源所有权。
- 遵循项目现有同步机制，保证页面状态判断与映射更新正确。
- 已有回收逻辑能够支持 COW 时直接复用，不重写无关函数。

