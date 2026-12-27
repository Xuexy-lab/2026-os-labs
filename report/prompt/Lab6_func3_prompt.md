**任务**：修改 kern/schedule/default_sched_stride.c，实现完整的 Stride 调度模块，使用斜堆管理可运行进程，根据进程优先级分配 CPU 时间，并通过 stride_sched_class 接入现有调度框架。

**操作要求**：必须在项目中修改实际文件，只允许在该文件的 `//lab6 function3 YOUR CODE` 标记位置补全代码，保留已有代码，不得修改其他文件。

**输出要求**：直接进行文件操作，根据下面 [RELY]、[GUARANTEE] 和 [SPECIFICATION] 中的信息完成实现。以工程中的实际定义为准，使用已有的斜堆接口，保持代码简洁，不引入无关功能。

[RELY]

## 宏定义

```c
#define MAX_TIME_SLICE 5

#define le2proc(le, member) \
    to_struct((le), struct proc_struct, member)
```

## 数据结构

sched.h 中的运行队列和调度类：

```c
struct run_queue
{
    list_entry_t run_list;
    unsigned int proc_num;
    int max_time_slice;
    skew_heap_entry_t *lab6_run_pool;
};

struct sched_class
{
    const char *name;
    void (*init)(struct run_queue *rq);
    void (*enqueue)(struct run_queue *rq, struct proc_struct *proc);
    void (*dequeue)(struct run_queue *rq, struct proc_struct *proc);
    struct proc_struct *(*pick_next)(struct run_queue *rq);
    void (*proc_tick)(struct run_queue *rq, struct proc_struct *proc);
};
```

proc.h 中 struct proc_struct 的相关成员：

```c
volatile bool need_resched;
struct run_queue *rq;
list_entry_t run_link;
int time_slice;
skew_heap_entry_t lab6_run_pool;
uint32_t lab6_stride;
uint32_t lab6_priority;
```

skew_heap.h 中的相关定义：

```c
struct skew_heap_entry {
    struct skew_heap_entry *parent, *left, *right;
};

typedef struct skew_heap_entry skew_heap_entry_t;

typedef int(*compare_f)(void *a, void *b);
```

## 可用接口

```c
static inline void skew_heap_init(skew_heap_entry_t *a);

static inline skew_heap_entry_t *skew_heap_insert(
    skew_heap_entry_t *a, skew_heap_entry_t *b,
    compare_f comp);

static inline skew_heap_entry_t *skew_heap_remove(
    skew_heap_entry_t *a, skew_heap_entry_t *b,
    compare_f comp);
```

还可以使用 list_init()、assert() 和 le2proc() 等已有接口。

skew_heap_insert() 和 skew_heap_remove() 返回操作后的斜堆根节点。斜堆内部通过 `comp(a, b) == -1` 判断 a 是否小于 b。

default_sched.h 中已有声明：

```c
extern struct sched_class stride_sched_class;
```

## 已有调度框架

alloc_proc() 已经完成运行队列指针、链表节点、斜堆节点、时间片、stride 和优先级的初始化，其中 stride 初始值为 0，优先级初始值为 1。

sched_init() 已经设置 max_time_slice，并支持通过 SCHED_STRIDE 选择 stride_sched_class。

schedule() 会将仍处于可运行状态的当前进程重新入队，然后选择下一进程，并立即将选中的进程出队。空闲进程的入队和时钟节拍由调度框架单独处理。

[GUARANTEE]

必须实现以下函数：

```c
static int proc_stride_comp_f(void *a, void *b);

static void stride_init(struct run_queue *rq);

static void stride_enqueue(struct run_queue *rq,
                           struct proc_struct *proc);

static void stride_dequeue(struct run_queue *rq,
                           struct proc_struct *proc);

static struct proc_struct *stride_pick_next(struct run_queue *rq);

static void stride_proc_tick(struct run_queue *rq,
                             struct proc_struct *proc);
```

必须定义：

```c
struct sched_class stride_sched_class;
```

调度类名称为 "stride_scheduler"，并将五个调度接口分别绑定到对应的 Stride 函数。

允许在本模块中定义 BIG_STRIDE 等必要的宏，或添加必要的 static 辅助函数，不得改变已有公开接口。

[SPECIFICATION]

## proc_stride_comp_f

**Pre-Condition**:
- a 和 b 指向有效进程的斜堆节点。

**Post-Condition**:
- 根据两个节点对应进程的 stride 判断大小。
- a 的 stride 小于 b 时返回 -1，相等时返回 0，大于 b 时返回 1。
- 不修改进程及斜堆的状态。

**Requirements**:
- 考虑 uint32_t 类型的 stride 发生回绕的情况，不能直接比较两个无符号 stride 的大小。
- 通过无符号差值对应的有符号数值判断大小，避免有符号整数减法溢出。
- 返回值必须符合已有斜堆比较接口的要求。

## stride_init

**Pre-Condition**:
- rq 指向待初始化的运行队列，调度框架已设置最大时间片。

**Post-Condition**:
- 斜堆为空，进程数量为 0，运行队列中的链表处于空链表状态。
- 保留调度框架设置的最大时间片。

## stride_enqueue

**Pre-Condition**:
- proc 为需要加入运行队列的可运行进程，当前未处于任何运行队列中。
- rq 已完成初始化。

**Post-Condition**:
- 进程被加入斜堆，斜堆保持正确的堆序性质。
- 运行队列根节点、进程所属运行队列和进程数量保持一致。
- 进程原有的 stride 和优先级保持不变。

**Case 1**:
- 进程的剩余时间片小于等于 0 或超过运行队列允许的最大时间片时，将其恢复为最大时间片。

**Case 2**:
- 进程仍有有效的剩余时间片时，保留原有时间片。

**Requirements**:
- 使用已有斜堆接口维护运行队列，不使用链表扫描代替斜堆。
- 使用必要的断言检查进程未重复入队。

## stride_dequeue

**Pre-Condition**:
- proc 已经位于 rq 管理的斜堆中。

**Post-Condition**:
- 指定进程从斜堆中移除，其所属运行队列指针置空，运行队列进程数量相应减少。
- 正确维护斜堆根节点，剩余节点满足堆序性质。
- 不改变被移除进程的 stride、优先级和剩余时间片。

**Requirements**:
- 能够正确删除堆顶、非堆顶及最后一个节点。
- 使用已有斜堆接口和必要的断言维护运行队列状态。

## stride_pick_next

**Pre-Condition**:
- rq 已完成初始化，运行队列状态正确。

**Post-Condition**:
- 返回当前 stride 最小的可运行进程，并根据其优先级更新 stride。
- 不负责将选中的进程出队，不改变运行队列中的进程数量。

**Case 1**:
- 运行队列为空时，返回 NULL，不修改运行队列状态。

**Case 2**:
- 运行队列非空且选中进程的优先级不为 0 时，按照 BIG_STRIDE / priority 计算步长，并增加该进程的 stride。

**Case 3**:
- 选中进程的优先级为 0 时，按照优先级为 1 的情况计算步长，避免除零错误。

**Requirements**:
- BIG_STRIDE 取 0x7FFFFFFF，保证正常调度情况下 stride 差值的比较能够正确处理无符号整数回绕。
- 直接通过斜堆根节点获取 stride 最小的进程，不遍历运行队列。
- 允许 stride 在 uint32_t 范围内自然回绕。
- 选中进程的 stride 只更新一次。调度框架随后会立即将其出队，因此不需要在本函数中重新调整斜堆。

## stride_proc_tick

**Pre-Condition**:
- proc 为当前正在运行的普通进程。

**Post-Condition**:
- 正确消耗当前进程的时间片。
- 时间片耗尽时设置 need_resched，通知调度框架进行重新调度。

**Case 1**:
- 剩余时间片大于 0 时，消耗一个时钟节拍对应的时间片。

**Case 2**:
- 剩余时间片为 0 时，设置 need_resched 为 1，时间片不再减少。

**Requirements**:
- 不清除已有的重新调度请求，不直接进行进程切换，也不在此函数中更新 stride。

## 整体要求

- 正确维护斜堆、进程所属运行队列、进程数量及时间片之间的关系。
- 保持现有调度框架和其他调度算法不变。
- 在进程持续可运行且完整使用时间片的情况下，不同优先级进程获得的 CPU 时间应大致符合优先级比例。
- 生成的代码应能够正常编译，并支持现有 priority.c 测试。
