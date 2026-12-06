# 实验报告

## 实验基本信息

| 项目 | 内容 |
|------|------|
| **实验名称** | Lab 5: [用户程序] |
| **小组成员** | 2510943-张艺涵、2513447-黄天怡、2513907-薛欣宜 |
| **完成日期** | 2026-12-06 |

### 小组分工

练习如何分工？

| 成员 | 负责的练习/模块 |
|------|----------------|
| 2513447-黄天怡 | [模块一、四，Challenge1 COW COW 写缺页处理] |
| 2510943-张艺涵 | [模块二，双重 GDB 调试，Challenge2 ] |
| 2513907-薛欣宜 | [模块三，Challenge1 COW 实现与基础测试] |

实验报告如何分工？

成员一和成员三各写自己负责的模块及第六部分的总结与收获，共同完成 Challenge1。成员二撰写其余内容并整合报告。

---

## 一、实验目的

本实验的主要目的是：

1. [目的1：理解 RISC-V 上用户程序怎样通过 `ecall` 请求内核服务，以及内核怎样通过 `sret` 将结果交还用户程序。]
2. [目的2：在 Lab2 的页分配、Lab3 的虚拟内存与异常处理、Lab4 的内核线程和调度基础上，建立第一个用户进程。理解装载 ELF、设置用户栈、准备 trapframe 和切换页表之间的关系。]
3. [目的3：结合 `fork`、`exec`、`exit`、`wait` 分析一个进程从创建到回收的完整过程。用四段式提示词明确各模块的接口，再通过编译检查和整机测试验证它们能否配合工作。]

---

## 二、实验环境

你们使用的 AI 工具

| 成员 | AI 编程工具 | 底层模型 | 备注 |
|------|------------|---------|------|
| 2513447-黄天怡 | Codex | GPT-6 Sol | |
| 2510943-张艺涵 | Claude Code（终端 Agent） | DeepSeek-V4-Flash| |
| 2513907-薛欣宜 | Codex | GPT-6 Sol | |

---

## 三、实验整体逻辑分析

### 2.1 本章节的逻辑主线

**本章围绕哪个核心主题展开？**  
本章围绕用户进程管理展开，主线是用户进程从创建、装载和执行，到复制、退出和回收的完整过程。系统调用把用户程序的请求接到这些内核操作上。

**整个实验解决什么问题？**  
Lab4 的 ucore 能调度内核线程。Lab5 要解决的是如何在这个基础上让用户程序在独立的用户地址空间中运行，并能通过系统调用使用内核服务。以内嵌的 `exit` 程序为例，内核先装载 ELF、准备用户栈和 trapframe，使它进入用户态。程序运行后通过 `fork` 创建子进程，子进程退出时保存退出码并唤醒父进程，父进程再通过 `wait` 取得退出码并回收子进程。

### 2.2 功能的逐步实现

1. **模块一建立用户态和内核态之间的通道。** 用户库把系统调用号放入 a0，参数放入 a1 至 a5。内核识别用户态 `ecall`，推进保存的 epc，按编号分发，再把返回值写回 a0。这样后续各模块可以分别实现进程操作，并共用同一套入口和返回路径。
2. **模块二启动第一个用户程序。** init 创建过渡内核线程，后者选择嵌入镜像的 ELF 程序。内核建立新地址空间并准备 trapframe，借助异常返回路径第一次进入 U 态。此时才有了能主动发起系统调用的用户进程。
3. **模块三让用户进程能够复制。** `do_fork` 准备子进程的 PCB、内核栈和上下文；普通 fork 复制地址空间，共享地址空间的调用则增加引用。子进程加入进程树并被唤醒。父进程取得子 PID，子进程从同一个调用位置得到 0。Challenge 在这一步进一步讨论如何用写时复制推迟物理页拷贝。
4. **模块四和模块二一起完成退出与回收。** `do_yield` 发出重新调度请求，`do_kill` 设置退出标志并按需唤醒目标。`do_exit` 释放用户地址空间、记录退出码、处理子进程托管并唤醒父进程。正在退出的进程还在用自己的内核栈，因此这部分资源要留给父进程在 `do_wait` 中回收。

---

## 四、实验内容与实现

### 功能模块一：用户态系统调用功能；功能模块四：其余系统调用功能；challenge1 COW 写缺页处理

**负责人：** 2513447-黄天怡

#### 模块功能描述

**需要实现/修改的函数：**

```c
// kern/trap/trap.c
void interrupt_handler(struct trapframe *tf);
void exception_handler(struct trapframe *tf);

// kern/schedule/sched.c
void schedule(void);

// kern/syscall/syscall.c
void syscall(void);
static int sys_exit(uint64_t arg[]);
static int sys_fork(uint64_t arg[]);
static int sys_wait(uint64_t arg[]);
static int sys_exec(uint64_t arg[]);
static int sys_yield(uint64_t arg[]);
static int sys_kill(uint64_t arg[]);
static int sys_getpid(uint64_t arg[]);
static int sys_putc(uint64_t arg[]);
static int sys_pgdir(uint64_t arg[]);

// kern/process/proc.c
int do_exit(int error_code);
int do_yield(void);
int do_kill(int pid);
```

此外，还需要完善 `kern/trap/trapentry.S` 中的 `RESTORE_ALL`、`__alltraps`、`__trapret` 和 `forkrets`，迁移前序实验中的异常、中断处理及进程调度代码。

**功能说明：**

本模块主要实现 uCore 的用户态系统调用机制及部分进程控制功能。在 Lab4 已经建立内核线程创建和调度机制的基础上，进一步支持用户程序主动进入内核、获取内核服务，并完成进程退出、主动让出 CPU 和终止指定进程等操作。

具体包括以下四个部分：

- 异常处理与特权级切换。迁移 Lab3 的异常和中断处理代码，完善 TrapFrame 的保存与恢复机制，通过 `sscratch` 实现用户栈与内核栈之间的切换，使系统能够正确处理来自用户态和内核态的异常，并返回对应的执行环境。

- 系统调用分发。用户程序通过 `ecall` 指令进入内核，由 `exception_handler()` 识别系统调用异常，再由 `syscall()` 获取系统调用编号和参数，调用对应的 `sys_*` 函数，并将执行结果返回给用户程序。

- 进程控制与资源管理。通过 `do_exit()` 实现进程退出、地址空间释放及父子进程关系维护；通过 `do_yield()` 实现主动让出 CPU；通过 `do_kill()` 设置目标进程的退出标志，使其在适当时机结束运行。

- 进程调度与模块衔接。迁移 Lab4 中的进程调度机制，使时钟中断、进程主动让出 CPU、进程退出和进程唤醒等操作能够与调度器正确协同。同时与其他成员负责的进程创建、用户程序加载和进程等待功能相互配合，形成完整的用户进程生命周期。

#### 最终提示词

本次实验将功能模块一、功能模块四、前序实验代码迁移以及本人负责的 COW 写缺页异常处理统一纳入开发提示词。最终采用的提示词如下：

````markdown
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

````



---

**最终结果：**
经过 [1] 次迭代，该模块最终：
- ✅ 完成功能模块一与功能模块四的功能分析、接口设计及开发提示词编写。
- ✅ 明确用户态系统调用的完整执行链路。
- ✅ 明确进程退出、主动调度和进程终止的实现要求。


**关键改进点总结**
**（1）完善用户态与内核态的异常处理机制**

在 Lab3 的异常处理机制基础上，引入用户态和内核态之间的栈切换逻辑。利用 `sscratch` 保存进入内核所需的栈指针，并根据 `sstatus` 中的 SPP 位判断异常返回的目标特权级，使用户程序能够通过异常机制进入内核并恢复执行。

**（2）建立统一的系统调用分发机制**

通过 `exception_handler()` 识别用户态 `ecall` 异常，将 `epc` 增加 4，避免系统调用返回后重复执行 `ecall` 指令。

在 `syscall()` 中，从 TrapFrame 的 `a0` 寄存器获取系统调用编号，从 `a1` 至 `a5` 获取参数，通过 `syscalls` 分发表调用相应的处理函数，并将执行结果写回 `a0`。

对于非法系统调用编号，返回 `-E_INVAL`，避免用户程序的不合法请求导致整个内核崩溃。

**（3）实现进程退出与资源分阶段回收**

`do_exit()` 首先处理当前进程的地址空间及其引用计数，然后保存退出码，将进程状态设置为 `PROC_ZOMBIE`，唤醒正在等待的父进程，并将遗留的子进程交由 `initproc` 管理。

退出进程不能立即释放自身正在使用的内核栈，因此由父进程通过 `do_wait()` 完成 PCB 和内核栈等资源的最终回收。

这种设计将进程退出与进程资源回收划分为两个阶段，保证父进程能够获取子进程的退出状态。

**（4）实现主动调度与进程终止机制**

`do_yield()` 通过设置 `current->need_resched` 标志提出重新调度请求，由后续调度检查选择其他可运行进程。

`do_kill()` 不直接释放目标进程的资源，而是设置 `PF_EXITING` 标志，并在必要时唤醒处于可中断等待状态的目标进程，使其在适当时机执行退出操作。

**（5）加强模块之间的协同**

系统调用、异常处理、进程调度、进程创建和地址空间管理并不是相互独立的功能。本次实验通过明确各模块的接口及状态约定，使用户程序能够完成创建、执行、系统调用、退出和回收等操作，形成完整的进程生命周期。


---

### 功能模块二：创建加载第一个用户进程功能

**负责人：** 2510943-张艺涵

#### 模块功能描述

**需要实现或核对的函数**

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

前三个函数在基线中已有实现。本次核对了 PCB 初始化和内核线程入口，调整了 `copy_thread` 的栈处理，并补全了其余六个函数。

**功能说明**

- **从内核线程进入用户态。** `init_main` 创建 `user_main`，默认选择 `exit`，指定 TEST 时选择对应用户程序。`copy_thread` 对新内核线程在内核栈顶留出一份 trapframe，后续 C 调用从它下方用栈。用户进程 fork 没有指定新栈时则保留原用户 sp。这两个场景如果都直接取内核栈顶，用户现场就可能被覆盖或恢复到错误的位置。
- **装载和切换地址空间。** `do_execve` 在旧页表仍有效时保存名称；用户传入的 ELF 按页暂存，首次启动可直接使用内嵌镜像。`load_icode` 检查程序头表以及可装载段的文件和地址范围，按权限映射、逐页清零后复制文件内容。这样纯 BSS 和跨页 BSS 都能正确置零。用户栈和各段都准备好后才切换到新页表，执行 `fence.i`，设置入口、用户 sp 和返回特权级。`kernel_execve` 关中断后将现场交给 `forkrets`。
- **等待和回收。** `do_wait` 可以等待任意直接子进程，也可以按 PID 等待。子进程尚在运行时，父进程在同一关中断区间检查退出请求、扫描子进程并决定睡眠，以免漏掉唤醒。遇到僵尸时，先写退出码，再摘链并释放内核栈和 PCB。写退出码失败会保留僵尸，父进程可以重试。模块四释放用户地址空间并通知父进程，模块二负责最后回收，两处各自释放仍归自己管理的资源。

#### 最终提示词

````markdown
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
````

#### 实现迭代过程

##### 第一次迭代

**关键改进点总结**
1. 在 `[SPECIFICATION]` 中写清了 `copy_thread` 的栈指针选择。新内核线程为 trapframe 留出空间，用户进程 fork 时保留原来的用户栈指针。
2. 写清了 `init_main` 和 `do_wait` 的配合。每回收一个子进程，init 就再等一次，直到没有子进程，确保后来托管给 init 的子进程也能被回收。

经过 1 次迭代，该模块最终：
- ✅ 编译通过
- ✅ 所有相关测试通过
- ✅ 功能符合预期

### 功能模块三：复制用户进程功能
**负责人：** 2513907-薛欣宜
#### 模块功能描述

**需要实现或修改的函数**

`kern/process/proc.c`

```c
int do_fork(uint32_t clone_flags, uintptr_t stack, struct trapframe *tf);
static int copy_mm(uint32_t clone_flags, struct proc_struct *proc);
```

`kern/mm/vmm.c`

```c
int dup_mmap(struct mm_struct *to, struct mm_struct *from);
```

`kern/mm/pmm.c`

```c
int copy_range(pde_t *to, pde_t *from,
               uintptr_t start, uintptr_t end, bool share);
```

**功能说明**

- **创建子进程**。`do_fork()` 检查进程数量，分配进程控制块和独立内核栈，调用 `copy_mm()`、`copy_thread()` 准备地址空间和执行现场。分配 PID，建立父子关系并加入进程链表、哈希表，最后唤醒子进程。成功时父进程返回子进程 PID，子进程恢复执行后返回 `0`。
- **共享或复制地址空间**。`copy_mm()` 根据 `CLONE_VM` 决定共享父进程的 `mm_struct`，或创建独立内存管理结构和页目录，并调用 `dup_mmap()` 复制用户地址空间。正确维护地址空间引用计数及子进程页目录字段；父进程无用户地址空间时，沿用内核线程处理方式。
- **复制虚拟内存区域**。`dup_mmap()` 遍历源 VMA 链表，创建具有相同地址区间和权限属性的 VMA，按序插入目标地址空间，保持区间不重叠，并调用 `copy_range()` 处理对应页面。
- **复制页面与建立映射**。普通 fork 模式下，`copy_range()` 遍历指定区间，跳过未映射区域；独立复制时分配新物理页，复制完整页内容，并调用 `page_insert()` 建立相同虚拟地址的目标映射。共享分支复用原物理页，保持原页面权限语义。
- **同步与失败回收**。复制源地址空间时使用现有内存管理锁；登记进程时保护 PID、链表、进程关系和计数的更新。任一步失败均返回相应错误码，并按资源归属回收已分配的页面、页表、VMA、内核栈和进程控制块。

#### 最终提示词

以下是经过迭代优化后，最终成功实现该功能的提示词：

````markdown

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
````
#### 实现迭代过程

本模块的实现经历了 **2 次迭代**，过程如下：

1. **明确需求与完善提示词**：梳理 `do_fork()`、`copy_mm()`、`dup_mmap()` 和 `copy_range()` 的职责，补充接口依赖、同步保护与失败回收要求，限定修改范围。
2. **完成实现与整合验证**：实现普通 fork 的进程创建、地址空间复制和上下文准备；整合其他模块后，通过 QEMU 输出确认父子进程运行、退出及回收链路正常，内存账目恢复。

**最终结果：**

经过 **2 次迭代**，该模块最终：

- ✅ 完成 fork 的完整复制链路。
- ✅ 单独编译和汇编检查由 AI 报告通过
- ✅ 功能符合预期

### 练习：[双 GDB 调试系统调用及返回]

**负责人：** [2510943-张艺涵]

#### 完整调试流程与实测结果

**观测方式**　终端 A 启动 QEMU 并观察控制台。终端 B 连接 QEMU 的 GDB stub，观察客体 RISC-V 指令与 uCore 源码。终端 C 附加到 Ubuntu 上运行的 QEMU 进程，观察模拟器的 C 函数和模拟 CPU 状态。

##### 1. 终端 A 启动 QEMU，终端 C 提前附加

在 A 的 Lab5 工程目录执行以下命令。`export` 为当前终端指定带符号的 QEMU，`make build-exit` 通过 `TEST=exit` 选定本次启动的用户程序。`make debug` 使用 `-s -S`，分别开启 `1234` 端口的 GDB stub、让模拟 CPU 在启动时等待调试器。

```
export QEMU=/mnt/d/OS/qemu-4.1.1/riscv64-softmmu/qemu-system-riscv64
make build-exit
make debug
```

![alt text](images/gdb/01.jpg)

在 C 中查找本次的 QEMU PID，再打开宿主 GDB。

```
pgrep -f qemu-system-riscv64
sudo gdb
```

进入 C 的 `(gdb)` 后执行 `attach PID`，其中 `PID` 替换为当次查到的数字（图中 为 `57330`）。附加会先暂停宿主进程。再输入 `c` 让 QEMU 可以响应终端 B，客体 CPU 仍由 `-S` 保持初始暂停。

```
attach PID
c
```

![alt text](images/gdb/02.jpg)



##### 2. 终端 B 加载用户符号，停在 `ecall`

在 B 的 Lab5 工程目录运行 `make gdb`。这个目标启动 `riscv64-unknown-elf-gdb`，加载 `bin/kernel`，将目标架构设为 `riscv:rv64`，并连接 `localhost:1234`。进入 `(gdb)` 后补载 `exit` 的 ELF 调试符号，GDB 才能把用户指令关联到 `user/libs/syscall.c`。本次截图中的 `set remotetimeout unlimited` 让 B 等待 QEMU 对远程调试请求的回复时不设超时。C 暂停 QEMU 检查断点时，B 仍须等待 C 放行才能收到回应。

```
set remotetimeout unlimited
add-symbol-file obj/__user_exit.out
```

GDB 询问是否加载符号时输入 `y`，然后在 B 运行下面三条命令。

```
b user/libs/syscall.c:16
c
x/i $pc
```

`b` 按源码行设断点，`c` 执行到下一处断点，`x/i $pc` 显示 PC 指向的机器指令。这份代码的第 16 行是内联 `ecall`。断点显示多个位置，与 `syscall` 内联到多处用户封装相符。本次实际停在 `0x800136 <sys_putc+12>: ecall`，调用号为 `30`，参数为 `73`。B 此时停在该指令执行前。

![alt text](images/gdb/03.jpg)

![alt text](images/gdb/04.jpg) 


此时终端 A 确认 uCore 启动了 exit，这里的 `2` 是 uCore 的用户进程号
![alt text](images/gdb/05.jpg)

##### 3. 单步执行 `ecall`，观察 QEMU 进入 S 态

B 停在 `ecall` 前时，在显示 `Continuing` 的 C 按 `Ctrl+C`，然后执行：

```
tbreak riscv_cpu_do_interrupt
c
```

`tbreak` 设置一次性断点，命中后自动删除。C 放行后，在 B 输入 `si`，让模拟 CPU 执行眼前的 `ecall`。C 命中本机构建的 `target/riscv/cpu_helper.c:504`。此时 B 等待 QEMU 完成这一步。

![alt text](images/gdb/06.jpg)

##### 4. uCore 分发本次调用，终端 B 停在 `sret` 前

在 C 输入 `c`，B 的 `si` 完成后在 `__alltraps` 的 `SAVE_ALL` 处停下（ `kern/trap/trapentry.S 的 121 行`）。在 B 为返回指令设断点并继续：

```
b kern/trap/trapentry.S:132
c
```

本次断在 `__trapret` 的 `sret`，地址为 `0xffffffffc0200ede`。这一段由 uCore 的异常入口、系统调用分发和返回代码共同完成。

1. `__alltraps` 执行 `SAVE_ALL` 建立 `trapframe`，再调用 `trap`。`kern/trap/trap.c` 识别 `CAUSE_USER_ECALL`，将 `tf->epc` 加 `4`，再调用内核 `syscall()`。
2. `kern/syscall/syscall.c` 从 `tf->gpr.a0` 取调用号，从 `a1–a5` 取参数，查表执行 `sys_putc`。该函数调用 `cputchar` 并返回 `0`，分发函数将返回值写回 `tf->gpr.a0`。
3. `__trapret` 中的 `RESTORE_ALL` 恢复寄存器以及 `sstatus`、`sepc`，随后由 `sret` 完成控制流和特权级的返回。本次 `ecall` 指令占 4 字节，所以返回地址计算为 `0x800136 + 4 = 0x80013a`。

![alt text](images/gdb/07.jpg)

##### 5. 单步执行 `sret`，核对最终返回地址

B 停在 `sret` 前时，在 C 按 `Ctrl+C`，执行 `tbreak helper_sret` 和 `c`。回 B 输入 `si`，C 命中本机构建的 `target/riscv/op_helper.c:75`。在 C 读取 `env->sepc`，再让 QEMU 恢复。

```gdb
p/x env->sepc
c
```

![alt text](images/gdb/08.jpg)


等 B 回到提示符后，输入 `x/i $pc`。C 读到 `sepc = 0x80013a`，B 显示 `0x80013a <sys_putc+16>: sext.w a0,a0`，说明同一次 `SYS_putc` 回到了 `ecall` 后的用户代码。`sext.w` 将 `a0` 的低 32 位符号扩展，随后用户封装函数会返回给调用者。

![alt text](images/gdb/09.jpg)

#### QEMU 源码阅读与 TCG

TCG（Tiny Code Generator）对客体指令进行动态翻译。QEMU 将一段 RISC-V 指令转换为 TCG 中间操作，再生成宿主可执行代码。需要访问完整 CPU 状态或改变执行流时，生成的代码可以调用 C 辅助函数。本次练习根据翻译入口找到两个运行时观察点，并用 B 的单步和 C 的断点对应同一条客体指令。

| 指令 | TCG 翻译阶段 | 执行阶段与本次观察 |
|---|---|---|
| `ecall` | `trans_ecall` 调用 `generate_exception`，生成保存客体 PC、调用异常辅助函数等操作。 | `riscv_raise_exception` 记录异常原因并退出当前执行。CPU 执行循环经 RISC-V 异常处理回调进入 `riscv_cpu_do_interrupt`。本次异常被委托给 S 态，QEMU 更新 `scause`、`sepc` 和 `sstatus` 相关状态，以 `stvec` 确定入口并切到 S 态。 |
| `sret` | `trans_sret` 通过 `gen_helper_sret` 生成对 `helper_sret` 的调用及返回 PC 的更新。 | `helper_sret` 读取 `sepc`，用 `sstatus.SPP` 对应的状态恢复特权级，并恢复相关中断状态，返回新的 PC。C 读出的地址由 B 的实际返回位置验证。 |

QEMU 4.1.1 的源码位置如下：

`target/riscv/insn_trans/trans_privileged.inc.c` 定义 `trans_ecall` 和 `trans_sret`。`target/riscv/translate.c` 中的 `generate_exception` 生成触发异常的操作。`target/riscv/cpu.c` 注册异常处理回调，`target/riscv/cpu_helper.c` 中的 `riscv_cpu_do_interrupt` 实现进入异常的处理。`target/riscv/op_helper.c` 中的 `riscv_raise_exception` 记录异常，`helper_sret` 恢复返回状态。

**与 Lab2 的联系**　Lab2 的双 GDB 实验也涉及 TCG。RISC-V 的访存指令可以由 TCG 生成访存操作，执行时通过 QEMU 模拟的 MMU 和软件 TLB 完成地址转换。首次访问或 TLB 未命中时，可跟踪 `riscv_cpu_tlb_fill` 及其地址转换路径。两次实验都沿着“客体执行一条指令，宿主观察模拟器实现”的思路进行。Lab2 关注的是访问数据时虚拟地址如何映射到物理地址，Lab5 关注的是特权级、异常寄存器和 PC 如何改变。

**有意思的调试细节**　C 按 `Ctrl+C` 时，暂停的是 Ubuntu 上的整个 QEMU 进程，B 依赖的 GDB stub 也会暂停。实验中我先在 C 输入 `c` 放行，再在 B 输入 `si`。B 执行客体指令时，C 的断点会在对应的 QEMU C 函数中命中。

#### 观察模拟器时学到的知识

1. **模拟 CPU 的寄存器和特权级可以在宿主侧看到。** 在 B 看来，`ecall` 触发了硬件异常。在 C 看来，QEMU 的 C 代码在更新自己维护的 RISC-V CPU 状态。`riscv_cpu_do_interrupt` 返回时，`priv` 已从 `0` 变为 `1`，`sepc` 保存了 `0x800136`。从中看到模拟器怎样用软件实现 CPU 的特权级切换。
2. **异常进入时保存的地址和异常返回时使用的地址由不同阶段决定。** 进入异常时，QEMU 保存触发异常的指令地址 `0x800136`。uCore 处理系统调用时把保存的 PC 加 `4`，并在返回前恢复到 `sepc`。最后 C 在 `helper_sret` 读到 `0x80013a`，B 单步后也停在 `0x80013a`。这组地址把 QEMU 模拟硬件、uCore 修改返回现场、QEMU 执行返回三个阶段对应起来。

| 当时的现象 | 证据与思路 | AI 辅助后的处理与验证 |
|---|---|---|
| 用户断点看起来命中，PC 处却是意外的指令。 | B 加载的是 `exit` 的 ELF，A 的日志显示实际启动了 `hello`。把启动日志和 `x/6i $pc` 一起发给 AI，先核对运行映像和用户符号是否对应。 | 用 `make build-exit` 明确选择 `exit`，重启后以 `kernel_execve: ... name = "exit"` 和 `0x800136: ecall` 验证。 |
| 第一次查 PID 得到空结果，之后普通 GDB 附加报 `ptrace: Operation not permitted`。 | 贴出 `pgrep` 关于进程名超过 15 字符的提示，以及 GDB 关于 `ptrace_scope` 的报错。分开检查“有没有查到 PID”和“有没有权限附加”。 | 用 `pgrep -f` 按完整命令行查 PID，再通过 `sudo gdb` 和 `attach PID` 成功附加。 |
| 宿主 GDB 已经附加成功，却找不到 `riscv_cpu_do_interrupt`。 | `info proc exe` 指向 `/usr/local/bin/qemu-system-riscv64`，`file` 标为 `stripped`。AI 最初建议另外编译，我继续提供现有源码目录和二进制输出。 | 用 `find /mnt/d/OS/qemu-4.1.1 -type f -name qemu-system-riscv64 -exec file {} +` 找到了 `with debug_info, not stripped` 的编译产物，两份文件的 Build ID 完全相同。先用 GDB 的 `-se` 读取匹配符号验证，再在最终流程中直接启动这份 QEMU。两个宿主源码断点均命中。 |

---



### Challenge 1：实现 Copy on Write （COW）机制

**负责人：** 2513907-薛欣宜

#### 模块功能描述

**需要实现或修改的函数**

新增 `kern/mm/cow.c`、`kern/mm/cow.h`：

```c
int cow_share_page(pde_t *to, pde_t *from, uintptr_t addr);
int cow_resolve(pde_t *pgdir, uintptr_t addr);
```

修改 `kern/mm/pmm.c`：

```c
int copy_range(pde_t *to, pde_t *from,
               uintptr_t start, uintptr_t end, bool share);
```

**功能说明**

- **建立 COW 共享映射**。`copy_range()` 在普通 fork 路径中调用 `cow_share_page()`，使父子进程的独立页表指向同一用户物理页。原本可写的页面在父子页表中均清除写权限并设置 `PTE_COW`；已有 COW 页面保留标记，真正只读的页面不新增 COW 标记。保留显式 `share` 路径的原有语义。
- **处理写页面异常**。在现有缺页处理路径中，确认异常为写访问、所属 VMA 允许写入且页表项带有 COW 标记后，调用 `cow_resolve()`。共享页发生写入时，分配新物理页并复制完整页内容，仅更新写入方的映射，恢复写权限并清除 COW 标记；原页已经独占时，直接恢复写权限，无须复制。
- **维护引用与资源回收**。复用现有映射接口维护引用计数，建立共享映射时增加引用，替换或撤销映射时减少引用，最后一个引用消失后释放物理页。分配失败时保留原映射，映射失败时释放尚未移交的新页，返回相应错误码。
- **同步 TLB 与恢复执行**。父映射写权限改变或写入方映射更新后，调用 `tlb_invalidate()` 使对应缓存失效。COW 缺页处理成功后保持 `epc` 不变，重新执行原写指令，保证父子进程修改互不影响。

实现时复用已有 `do_fork()`、`copy_mm()`、`dup_mmap()` 及底层页管理接口，将新增核心逻辑集中在 `cow.c`，通过 `cow.h` 声明接口。在现有页表定义中使用未占用的软件保留位定义 `PTE_COW`，仅修改必要的调用位置、头文件引用和构建配置，保留其他代码、注释及标记。

---
#### 最终提示词

以下是经过迭代优化后，最终成功实现该功能的提示词：

````markdown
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

````
#### 实现迭代过程

本模块的实现经历了 3 次迭代，过程如下：
1. 明确实现范围：基于已有 fork 链路增加 COW，重点修改页面共享及写缺页处理。
2. 调整代码组织：新增 cow.c、`cow.h` 集中实现 COW，复用现有页管理接口。
3. 完善实现要求：明确修改位置，补充引用计数、TLB 更新、同步与资源回收要求。

**最终结果：**
- ✅ 完成 COW 模块功能描述及实现方案。
- ✅ 明确新增接口、修改位置和代码复用关系。
- ✅ 单独编译和汇编检查由 AI 报告通过
- ✅ 功能符合预期

---

#### Challenge2：用户程序何时预加载到内存

**预加载发生在内核启动前。** 构建时，Makefile 先把 `user/exit.c` 等用户程序链接成独立的 ELF 文件，再用链接器的 `--format=binary` 把这些 ELF 的原始字节打包进内核镜像 `ucore.img`。运行 `make qemu` 时，QEMU 的 loader 把整个镜像放到物理地址 `0x80200000`，用户程序的 ELF 字节也随之进入物理内存。

**用户地址空间在运行时才建立。** `user_main` 通过 `KERNEL_EXECVE(exit)` 取得内嵌 ELF 的起始地址和大小。随后 `load_icode` 为进程建立页表，把可装载段复制到对应的用户页，清零 BSS，并准备用户栈和入口。完成这些步骤后，进程才会进入用户态执行。

**与常用操作系统的区别及原因。** 例如在 Linux 中，通常由 `execve` 按路径打开文件系统里的可执行文件，建立程序段的映射，许多页面在首次访问时才通过缺页处理调入。Lab5 在构建时就选定并嵌入测试程序，启动时从内核镜像取得 ELF，运行时装载用户段。这让实验无需先实现文件系统的路径查找和可执行文件读取，就能验证 ELF 装载、用户态切换和系统调用。

---

## 五、测试与验证

**测试截图：**

![测试结果截图](images/test/01.jpg)
![测试结果截图](images/test/02.jpg)
![测试结果截图](images/test/03.png)

---

## 六、实验总结与收获

### 对操作系统的理解

#### 1. 本实验的重要知识点及其与 OS 原理的联系

| 本实验重要知识点 | 对应的 OS 原理知识点 | 二者的含义、联系与差异 |
|---|---|---|
| 用户程序的装载与启动 | 程序与进程、可执行文件加载 | 用户程序是在用户态执行的代码，进程是其运行实体。本实验通过 `load_icode()` 解析 ELF，建立用户地址空间，加载代码与数据并准备用户栈。启动时需要构造初始 trapframe，设置入口地址、用户栈指针和 SPP，再复用异常返回路径，通过 `sret` 进入用户态。 |
| 系统调用与特权级切换 | 用户态与内核态、受控内核入口 | 用户程序通过封装函数将调用号和参数放入寄存器，执行 `ecall` 进入 S 态。内核根据 `scause` 识别异常，经系统调用表执行对应服务，将结果写回 trapframe，再通过 `sret` 返回用户态。双重 GDB 跟踪 `SYS_putc` 时，可以对照 `sepc` 和客体 GDB 的 PC，核对系统调用返回后是否从 `ecall` 的下一条指令继续执行。 |
| 异常现场与进程切换 | 处理器现场保存、进程调度 | 调度决定下一个运行的进程，上下文切换负责保存当前进程的执行上下文并恢复目标进程的上下文。Lab5 在 Lab4 的 `context` 基础上，还通过 `SAVE_ALL` 和 `RESTORE_ALL` 保存与恢复异常现场，并利用 `sscratch` 和 `sstatus` 处理栈和特权级切换。这样可以区分调度时恢复的内核执行上下文与异常返回时恢复的 trapframe。 |
| 系统调用封装中的内联汇编 | 调用约定与软硬件接口 | 用户库的内联汇编将 C 接口与 RISC-V 的 `ecall` 指令连接起来。固定寄存器变量用于传递调用号和参数，`"+r"` 表示返回值寄存器同时作为输入和输出，`"memory"` 让编译器考虑汇编对内存的影响。 |
| 进程退出与两阶段回收 | 进程生命周期、僵尸进程与父子同步 | `fork()`、`exec()`、`exit()` 和 `wait()` 串起了进程的创建、执行与回收。子进程退出时先处理用户地址空间，保存退出码并进入 `PROC_ZOMBIE` 状态。父进程通过 `wait` 取得退出状态，再回收子进程的内核栈和 PCB。如果写入退出码失败，子进程会保持僵尸态，父进程可以再次等待。 |
| COW 共享映射与写缺页处理 | 写时复制、页保护与引用计数 | COW fork 为父子建立独立页表，暂时共享物理页，对原可写页撤销写权限并设置 COW 标记。写入触发异常后，若页面仍有多个引用，则复制并替换写入方映射；若只剩一个引用，则直接恢复写权限。它保持普通 fork 的内存隔离语义，同时减少不必要的页面复制。 |

#### 2. OS 原理中重要、但本实验未完整涉及的知识点

1. **文件系统与进程资源。** 本实验将用户程序预先嵌入内核镜像，`SYS_putc` 也只涉及字符输出。完整的操作系统还需要按路径查找可执行文件、检查访问权限、处理父子进程对打开文件的继承，并确保文件元数据在掉电后可以恢复。
2. **按需分页与页面置换。** 完整操作系统可以在首次访问时建立或加载页面，并在内存不足时换出页面。本实验主要提前建立用户页面，COW 写缺页处理针对已有共享页，完整的按需分页、页面置换和磁盘交换仍未涉及。
3. **多核调度与跨核同步。** 多个核心同时运行时，需要协调调度状态和共享内核数据，并在修改共享映射后通知其他核心刷新 TLB。本实验中的页表切换主要涉及当前核，双重 GDB 跟踪的也是一个客体 CPU 上的一次系统调用。宿主机线程的切换用于定位 QEMU 断点。

### AI 协作开发的经验

1. **在提示词中写清模块依赖和具体情况。** 本次实验中，系统调用依赖异常处理，进程退出涉及地址空间管理和调度，COW 同时涉及页表权限、引用计数和写缺页处理。在编写提示词前，可以先和 AI 核对这些接口、前后条件和失败处理。比如 `copy_thread` 的显式传栈、继承用户栈和内核线程启动三种情况，分开写成 Case 后，就能逐项检查生成代码使用的栈。
2. **先梳理共用流程，再接入新功能。** 引入 COW 时，可以借助 AI 梳理它与普通 fork 的共用流程，把共享映射和写缺页处理拆为独立接口，并通过开关保留原有功能。这样更容易按模块合并代码，也方便根据接口检查页表权限、引用计数和失败回收是否一致。
3. **用可以复核的证据验证 AI 的建议。** 做双重 GDB 调试时，我们把运行的程序、客体 PC 和反汇编、宿主 QEMU 路径及报错一起交给 AI，先确认各终端停在哪。排查符号问题时核对 Build ID，以实际命中的源码断点为准。核对返回路径时，再比较宿主侧观测到的 `sepc` 和客体 GDB 的 PC。模块二的验证也分别记录默认与 TEST 分支的静态检查、ELF 布局检查和 QEMU 运行结果，让每项结论都对应具体观测。

---
