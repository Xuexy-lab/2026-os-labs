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