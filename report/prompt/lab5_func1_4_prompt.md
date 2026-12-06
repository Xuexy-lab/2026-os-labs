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