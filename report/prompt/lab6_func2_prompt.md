## Lab6_进程调度_RR时间片轮转调度算法

[PROMPT]

**任务**：在 `kern/schedule/default_sched.c` 中标有 `//lab6 function2 YOUR CODE` 的位置生成完整的时间片轮转（Round Robin）调度模块。

- RR 调度算法概述：采用先进先出（FIFO）的就绪队列，为可运行进程分配时间片。时间片耗尽时设置 `need_resched`，由通用调度框架将仍可运行的进程重新加入队尾，并选择队首进程运行。

**操作要求**：直接修改项目实际文件，仅在标记位置补全指定函数及调度器实例。保留现有代码、注释和标记，不修改其他文件或函数。

**输出要求**：完成修改后，简要说明实现要点和验证结果，未运行的测试明确标注。

[RELY]

实现前阅读相关定义和调用处，确认接口参数、返回值、调度流程及队列状态维护约定。复用以下接口和数据结构：

- 调度框架：`sched_init()`、`schedule()`、`wakeup_proc()`、`sched_class_proc_tick()`。
- 核心结构体：`struct sched_class`、`struct run_queue`、`struct proc_struct`。
- 运行队列字段：`run_list`、`proc_num`、`max_time_slice`。
- 进程调度字段：`run_link`、`rq`、`time_slice`、`need_resched`。
- 链表操作：`list_init()`、`list_add_before()`、`list_del_init()`、`list_next()`、`list_empty()`。
- 辅助宏及变量：`le2proc()`、`assert()`、`MAX_TIME_SLICE`、`idleproc`。

重点阅读 `sched.h`、`sched.c`、`proc.h`、`list.h` 和 `default_sched.h`，遵循已有调度框架及同步机制。

[GUARANTEE]

必须实现的主要接口：

```c
// kern/schedule/default_sched.c
static void RR_init(struct run_queue *rq);
static void RR_enqueue(struct run_queue *rq, struct proc_struct *proc);
static void RR_dequeue(struct run_queue *rq, struct proc_struct *proc);
static struct proc_struct *RR_pick_next(struct run_queue *rq);
static void RR_proc_tick(struct run_queue *rq, struct proc_struct *proc);

// RR调度器与通用框架接口点
struct sched_class default_sched_class;
```

仅补全上述五个函数及调度器实例，不新增无关辅助函数、宏或静态变量。依赖缺失时明确报告，不扩大修改范围。

[SPECIFICATION]

### RR_init

- 使用 `list_init()` 初始化双向循环链表 `run_list`。
- 将 `proc_num` 初始化为零，保证 `max_time_slice` 正确设置为 `MAX_TIME_SLICE`。

### RR_enqueue

- 使用断言检查 `run_link` 是否为空，防止重复入队。
- 使用 `list_add_before()` 将进程插入运行队列尾部，保证 FIFO 顺序。
- 当 `time_slice <= 0` 或超过 `max_time_slice` 时重置为最大时间片，否则保留剩余时间片。
- 设置 `proc->rq = rq`，递增 `proc_num`。

### RR_dequeue

- 使用断言检查进程已入队且属于当前运行队列，防止重复出队。
- 使用 `list_del_init()` 移除进程并重新初始化 `run_link`。
- 清空 `proc->rq`，递减 `proc_num`，保证队列状态一致。

### RR_pick_next

- 使用 `list_next()` 获取队首节点，队列为空时返回 `NULL`。
- 使用 `le2proc(le, run_link)` 获取并返回对应的进程控制块指针。
- 仅执行选择操作，不移除节点、不修改队列状态，出队由通用调度框架负责。

### RR_proc_tick

- 剩余时间片大于零时将其减一，避免出现负数。
- 时间片耗尽时设置 `proc->need_resched = 1`。
- 不直接调用 `schedule()`，不执行重新入队或时间片重置操作。

### default_sched_class

- 定义全局调度器实例 `default_sched_class`，名称设置为 `"RR_scheduler"`。
- 将 `init`、`enqueue`、`dequeue`、`pick_next`、`proc_tick` 分别绑定到对应的 RR 实现函数。

### 其他注意事项

- 遵循现有调度框架的中断保护机制，空闲进程由框架单独处理，不加入普通运行队列。
- 保证 `run_link`、`rq` 和 `proc_num` 始终一致，五项调度操作的时间复杂度均为 O(1)。
- 在环境允许时执行编译及 `make grade` 测试，重点检查队列顺序、时间片更新、空队列处理及重新调度标记，未测试路径如实说明。


## 比较Lab5、6中sched.c中均存在但不同的函数
Lab5 和 Lab6 的 `kern/schedule/sched.c` 中，**共同存在且实现发生变化的函数只有两个：`wakeup_proc()` 和 `schedule()`。**

## 1. `wakeup_proc()`

**Lab5 实现**

```c
if (proc->state != PROC_RUNNABLE)
{
    proc->state = PROC_RUNNABLE;
    proc->wait_state = 0;
}
```

**Lab6 实现**

```c
if (proc->state != PROC_RUNNABLE)
{
    proc->state = PROC_RUNNABLE;
    proc->wait_state = 0;
    if (proc != current)
    {
        sched_class_enqueue(proc);
    }
}
```

**修改内容：** 增加对当前进程的判断及被唤醒进程的入队操作。

**修改原因：** Lab5 通过遍历全局进程链表选择可运行进程，因此只需修改进程状态。Lab6 引入独立的运行队列，被唤醒的进程还需要加入运行队列才能参与后续调度。同时，通过 `proc != current` 避免当前正在运行的进程重复入队。

## 2. `schedule()`

**Lab5 实现**

```c
struct proc_struct *next = NULL;
list_entry_t *last = (current == idleproc)
    ? &proc_list : &current->list_link;
list_entry_t *le = last;

do
{
    le = list_next(le);
    if (le != &proc_list)
    {
        struct proc_struct *candidate =
            le2proc(le, list_link);
        if (candidate->state == PROC_RUNNABLE)
        {
            next = candidate;
            break;
        }
    }
} while (le != last);

if (next == NULL)
{
    next = idleproc;
}
```

**Lab6 实现**

```c
if (current->state == PROC_RUNNABLE)
{
    sched_class_enqueue(current);
}

struct proc_struct *next = sched_class_pick_next();

if (next != NULL)
{
    sched_class_dequeue(next);
}
else
{
    next = idleproc;
}
```

**修改内容：**

- 增加当前可运行进程的重新入队操作。
- 将遍历全局进程链表的逻辑替换为 `sched_class_pick_next()`。
- 增加选中进程的出队操作。
- 保留原有的空闲进程兜底、调度次数统计、进程切换及中断保护逻辑。

**修改原因：** Lab5 将进程选择策略直接写在 `schedule()` 中，调度算法耦合度较高，且遍历进程链表的最坏时间复杂度为 O(n)。Lab6 通过统一调度接口管理运行队列和选择下一进程，实现调度机制与调度策略的分离，支持不同调度算法的灵活切换，并使 RR 调度下的进程选择时间复杂度降低至 O(1)。


## 如何实现各项调度接口，关键链表操作和边界情况的处理方式。
- **`RR_init`**：使用 `list_init()` 初始化双向循环链表，将 `proc_num` 置零，最大时间片设为 `MAX_TIME_SLICE`（5）。
- **`RR_enqueue`**：通过 `assert(list_empty())` 防止重复入队，使用 `list_add_before()` 插入队尾，保证 FIFO 顺序。时间片小于等于零或超过上限时重置，否则保留剩余时间片。更新 `rq` 和 `proc_num`。
- **`RR_dequeue`**：断言进程已入队且属于当前队列，使用 `list_del_init()` 删除并重新初始化节点，清空 `proc->rq`，递减 `proc_num`。
- **`RR_pick_next`**：通过 `list_next()` 获取队首，空队列返回 `NULL`，否则使用 `le2proc()` 获取进程控制块，仅选择、不出队。
- **`RR_proc_tick`**：时间片大于零时递减，避免减为负数。耗尽时设置 `need_resched = 1`，由调度框架负责重新调度。
- **`default_sched_class`**：名称设为 `"RR_scheduler"`，将上述五个函数绑定到对应接口。

所有操作的时间复杂度均为 **O(1)**，空闲进程及中断保护由通用调度框架统一处理。RR 单项评分 **10/10**。