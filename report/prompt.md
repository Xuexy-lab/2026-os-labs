# Lab6 提示词汇总

## 1. 调度框架

来源 [prompt-func1.md](prompt/prompt-func1.md) · [报告中的最终提示词](report.md)

````markdown
[PROMPT]
任务　完成 uCore RISC-V Lab6 功能模块一：调度器框架准备、代码更新与理解。迁移 Lab2/3/4/5 已完成的代码，更新 alloc_proc() 和 interrupt_handler()，并结合实际源码完成调度器框架的六项理解题，为 RR 和 Stride 调度模块提供正确的接入基础。

操作要求　直接修改工程中的实际文件。先检查 Lab6 工程及前序实验的最终实现、已有提示词和新增代码。仅在对应 lab2/3/4/5 标记及 lab6 function1-1、function1-2 标记处补全或修正，保留原有注释和 YOUR CODE。不得使用旧实验文件整体覆盖 Lab6 文件，不得覆盖已有的正确实现。保留 Lab6 已提供的调度框架、系统调用、数据结构及测试代码，不实现功能模块二、三或 Challenge。

输出要求　按迁移、PCB 初始化、时钟中断更新、框架理解四部分完成任务，并在同一轮自检。使用工程 Makefile 强制重新编译受影响的目标文件；依赖齐全时执行完整编译、make qemu 和 make grade。输出实际修改的文件与内容、真实测试结果及受阻原因。另生成一份 Markdown 理解报告，包含六项分析、关键源码片段和进程调度流程图。

[RELY]
前序实验　优先以最近已完成且经过验证的 Lab5 实现为迁移基线，并对照 Lab2/3/4/5 最终代码及提示词补齐缺失内容。按本工程实际标记和接口迁移物理内存管理、虚拟内存管理、异常处理、内核线程、用户进程和系统调用相关代码。

进程管理　kern/process/proc.h 中的 proc_struct 保存进程状态、内核栈、上下文及调度字段。current 指向当前进程，idleproc 为空闲进程。alloc_proc() 负责创建并初始化 PCB，不负责将新进程加入运行队列。新进程通过已有的创建和唤醒流程进入可运行状态。

调度框架　kern/schedule/sched.h、sched.c 定义 struct sched_class、struct run_queue 及通用调度流程。sched_class 通过 init、enqueue、dequeue、pick_next、proc_tick 五个函数指针接入具体算法。default_sched_class 对应 RR，stride_sched_class 对应 Stride。Lab6 以单核调度框架为基础。

运行队列　libs/list.h 提供链表操作，libs/skew_heap.h 提供斜堆节点初始化及优先队列操作。run_link 是进程嵌入的链表节点，lab6_run_pool 是进程嵌入的斜堆节点，两者由相应调度算法使用。rq、proc_num、max_time_slice 等字段以实际结构体定义为准。

时钟与切换　kern/driver/clock.c 提供时钟事件设置接口，kern/trap/trap.c 负责处理中断。sched_class_proc_tick(current) 将时钟节拍交给当前调度类；need_resched 表示需要重新调度，而不表示已经切换进程。schedule() 组织调度流程，proc_run() 和 switch_to() 执行实际的上下文切换。

测试依据　以本工程 Makefile、tools/grade.sh、user/ 中的测试程序及实验讲义为准。若 RR 或 Stride 尚未实现，区分 A 模块自身的验证与全组集成验证，不得为通过测试而自行补写其他同学的算法或修改测试标准。

[GUARANTEE]
完整迁移本实验实际依赖的前序代码，并完成以下两个函数的 Lab6 更新，保留原有函数签名：

```c
static struct proc_struct *alloc_proc(void);
void interrupt_handler(struct trapframe *tf);
```

仅阅读和分析以下已有框架接口，不重新实现或改写其调度逻辑：

```c
void sched_init(void);
void wakeup_proc(struct proc_struct *proc);
void schedule(void);
void sched_class_proc_tick(struct proc_struct *proc);
```

保留原有调度算法选择和接口声明。必要的头文件依赖若确实缺失，仅允许最小范围补充并单独说明。最终修改不得破坏前序实验功能，也不得引入具体 RR 或 Stride 调度策略。

[SPECIFICATION]

任务一：前序实验代码迁移

Pre-Condition　Lab6 工程已提供基本结构和待补全标记；前序实验代码或提示词可供核对。
Post-Condition　Lab6 所需的前序功能完整保留，并与新增调度框架兼容。
Case 1　检查 Lab6 中所有 lab2/3/4/5 待实现区域，建立标记、对应函数与前序实现的映射，优先复用已验证代码。
Case 2　若旧代码与 Lab6 接口、结构体或调用流程存在差异，保留 Lab6 的新增设计，仅对迁移部分作必要适配，不恢复 Lab5 的固定调度逻辑或旧时钟调度行为。
Case 3　若缺少前序代码或提示词，不猜测已有实现；可依据本工程接口和讲义补全能够确定的部分，并记录来源、差异和仍未解决的问题。
Requirements　保留此前完成的内存管理、异常处理、进程创建与回收、用户程序装载等功能。不得擅自改变已有算法、删除测试或覆盖 Lab6 新增的系统调用和调度框架。迁移完成后检查头文件、函数签名、结构体字段及调用关系。

任务二：更新 alloc_proc()

Pre-Condition　内核堆可用，调用者需要一个尚未加入运行队列的 PCB。
Post-Condition　成功返回初始化完整的 PCB，失败返回 NULL；新增调度字段具有确定的初始状态。
Case 1　在 //lab6 function1-1 YOUR CODE update alloc_proc 标记处初始化以下六个字段：rq = NULL；使用 list_init() 初始化 run_link；time_slice = 0；使用 skew_heap_init() 初始化 lab6_run_pool；lab6_stride = 0；lab6_priority = 1（合法的默认正优先级，如工程明确另有约定则核对并说明）。
Case 2　内存分配失败时保持原有错误处理，不访问空指针，不改变进程表或运行队列。
Requirements　保留前序实验对其他 PCB 字段的初始化。链表节点、斜堆节点必须通过已有接口正确初始化。不得在 alloc_proc() 中提前入队、分配实际运行时间片或写入任何具体调度算法的选择逻辑。

任务三：更新 interrupt_handler()

Pre-Condition　时钟中断已由现有机制启用，interrupt_handler() 收到中断现场 tf；current 在启动早期可能为空。
Post-Condition　时钟事件持续触发，时钟计数正确更新，有效的当前进程能够收到调度节拍。
Case 1　在 //lab6 function1-2 YOUR CODE update interrupt_handler 标记处更新 IRQ_S_TIMER 分支。调用工程已有接口设置下一次时钟事件，递增 ticks 一次；current != NULL 时调用 sched_class_proc_tick(current)。
Case 2　current == NULL 时跳过调度节拍调用，但仍正常设置时钟事件并更新时间计数。空闲进程的处理遵循调度框架已有逻辑，不在中断分支中重复实现。
Case 3　保留其他中断和异常处理逻辑。检查 Lab3 迁移代码是否含有旧的固定周期调度标记或测试专用行为，避免与 Lab6 新节拍机制重复或冲突。
Requirements　不在时钟中断处理函数内直接递减 time_slice、写死 need_resched 的设置规则或直接调用 schedule()；由调度类处理节拍，由既有的调度检查点决定是否重新调度。不得改变已有 trap 返回路径或中断管理约定。

任务四：调度器框架理解与报告

Pre-Condition　能够读取 Lab5 和 Lab6 的相关源码；若部分源码不可用，应明确注明分析依据和限制。
Post-Condition　生成一份 Markdown 理解报告，按实验文档的六项要求逐项回答，结合实际函数、结构体字段和调用顺序说明，不仅复述讲义。

1. 调度类结构体分析：解释 struct sched_class 中 name 及五个函数指针的职责、参数、返回值与调用时机。结合 RR 和 Stride 的接口绑定说明为何使用函数指针实现调度机制与策略分离，并区分结构体对象、指针和具体函数。
2. 运行队列结构体分析：对照 Lab5 和 Lab6 实际源码，说明 Lab5 如何保存和查找可运行进程，Lab6 如何通过 struct run_queue 组织它们。若 Lab5 并没有独立的 struct run_queue，明确指出，不虚构旧结构体。解释 run_list、proc_num、max_time_slice、lab6_run_pool 的作用，以及 PCB 中 rq、run_link、lab6_run_pool 与运行队列的关联。说明链表和斜堆是为不同调度策略预留的数据结构，而非要求每个算法同时维护两套队列。
3. 调度器框架函数分析：对比 sched_init()、wakeup_proc()、schedule() 在 Lab5 与 Lab6 的实际实现；若某函数为 Lab6 新增，明确指出。说明算法绑定、进程唤醒入队、当前进程重新入队、选择下一进程、出队、idle 回退、运行次数及上下文切换等实际逻辑，并解释中断保护范围。只分析源码实际存在的操作。
4. 调度类初始化流程：从 kern/init/init.c 的内核入口开始，追踪 sched_init() 的实际调用顺序，说明当前调度类如何指向 default_sched_class、运行队列如何建立以及 init 函数指针如何被调用。区分框架初始化和算法内部初始化，并核对其与进程及中断初始化的先后关系。
5. 进程调度流程：使用 Mermaid 绘制从用户态时钟中断到调度和上下文切换的完整流程图，覆盖 interrupt_handler()、sched_class_proc_tick()、具体 proc_tick()、need_resched、trap 中的调度检查点、schedule()、enqueue、pick_next、dequeue、proc_run() 和 switch_to()。区分时间片未耗尽、已耗尽、当前进程不可运行、无可运行进程以及选中当前进程等分支。补充说明主动调度的入口，并区分用户态抢占与内核态调度限制。调用顺序以实际源码为准。
6. 调度算法切换机制：说明新增算法文件、实现五个接口、定义 sched_class 对象、提供声明及修改 sched_init() 中算法选择的步骤。结合 RR 切换到 Stride 的示例说明为何无需重写通用调度流程。仅做分析，不实际切换默认算法，不实现功能模块二、三。

任务五：编译、测试与自检

Pre-Condition　上述代码更新已完成，工程 Makefile 和相应工具可用。
Post-Condition　得到可追溯的改动清单、编译结果、集成测试状态和理解报告；未执行的检查不得标记为通过。
Case 1　检查 git diff（若有 Git）或修改前后的文件差异，确认迁移范围、两个 Lab6 更新点以及必要的依赖修改，确保未改动 RR、Stride、Challenge、测试代码和已有通用调度逻辑。
Case 2　按 Makefile 的实际目标强制重新编译 proc.o、trap.o 及迁移涉及的目标文件，排除旧构建产物的影响。工具和依赖齐全时执行完整构建。
Case 3　当默认调度算法及其他依赖已经可用时，运行 make qemu 和 make grade，记录真实输出、通过项与失败项；重点核对时钟持续触发、进程正常运行和退出、时间片驱动的调度行为。已有 Stride 依赖时也仅在不改变本次提交范围的前提下协助验证，不要求完成其性能验证。
Case 4　若 RR/Stride 尚未完成或工具链不可用，尽量完成 A 模块可独立执行的编译及静态核对，并说明哪些测试因何受阻、需要什么依赖才能继续。不得添加临时假调度算法或修改测试以获得通过结果。
Requirements　最后按“实际修改内容 / 验证命令与结果 / 未通过或受阻项 / 待组员集成事项 / 理解报告路径”输出总结。保留真实测试日志，不编造运行现象、实验结果或源码差异。
````

## 2. Round Robin

来源 [lab6_func2_prompt.md](prompt/lab6_func2_prompt.md) · [报告中的最终提示词](report.md)

````markdown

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

#### RR_init

- 使用 `list_init()` 初始化双向循环链表 `run_list`。
- 将 `proc_num` 初始化为零，保证 `max_time_slice` 正确设置为 `MAX_TIME_SLICE`。

#### RR_enqueue

- 使用断言检查 `run_link` 是否为空，防止重复入队。
- 使用 `list_add_before()` 将进程插入运行队列尾部，保证 FIFO 顺序。
- 当 `time_slice <= 0` 或超过 `max_time_slice` 时重置为最大时间片，否则保留剩余时间片。
- 设置 `proc->rq = rq`，递增 `proc_num`。

#### RR_dequeue

- 使用断言检查进程已入队且属于当前运行队列，防止重复出队。
- 使用 `list_del_init()` 移除进程并重新初始化 `run_link`。
- 清空 `proc->rq`，递减 `proc_num`，保证队列状态一致。

#### RR_pick_next

- 使用 `list_next()` 获取队首节点，队列为空时返回 `NULL`。
- 使用 `le2proc(le, run_link)` 获取并返回对应的进程控制块指针。
- 仅执行选择操作，不移除节点、不修改队列状态，出队由通用调度框架负责。

#### RR_proc_tick

- 剩余时间片大于零时将其减一，避免出现负数。
- 时间片耗尽时设置 `proc->need_resched = 1`。
- 不直接调用 `schedule()`，不执行重新入队或时间片重置操作。

#### default_sched_class

- 定义全局调度器实例 `default_sched_class`，名称设置为 `"RR_scheduler"`。
- 将 `init`、`enqueue`、`dequeue`、`pick_next`、`proc_tick` 分别绑定到对应的 RR 实现函数。

#### 其他注意事项

- 遵循现有调度框架的中断保护机制，空闲进程由框架单独处理，不加入普通运行队列。
- 保证 `run_link`、`rq` 和 `proc_num` 始终一致，五项调度操作的时间复杂度均为 O(1)。
- 在环境允许时执行编译及 `make grade` 测试，重点检查队列顺序、时间片更新、空队列处理及重新调度标记，未测试路径如实说明。
````

## 3. Stride

来源 [Lab6_func3_prompt.md](prompt/Lab6_func3_prompt.md) · [报告中的最终提示词](report.md)

````markdown
[PROMPT]

**任务**：修改 kern/schedule/default_sched_stride.c，实现完整的 Stride 调度模块，使用斜堆管理可运行进程，根据进程优先级分配 CPU 时间，并通过 stride_sched_class 接入现有调度框架。

**操作要求**：必须在项目中修改实际文件，只允许在该文件的 `//lab6 function3 YOUR CODE` 标记位置补全代码，保留已有代码，不得修改其他文件。

**输出要求**：直接进行文件操作，根据下面 [RELY]、[GUARANTEE] 和 [SPECIFICATION] 中的信息完成实现。以工程中的实际定义为准，使用已有的斜堆接口，保持代码简洁，不引入无关功能。

[RELY]

##### 宏定义

```c
#define MAX_TIME_SLICE 5

#define le2proc(le, member) \
    to_struct((le), struct proc_struct, member)
```

##### 数据结构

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

##### 可用接口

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

##### 已有调度框架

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

##### proc_stride_comp_f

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

##### stride_init

**Pre-Condition**:
- rq 指向待初始化的运行队列，调度框架已设置最大时间片。

**Post-Condition**:
- 斜堆为空，进程数量为 0，运行队列中的链表处于空链表状态。
- 保留调度框架设置的最大时间片。

##### stride_enqueue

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

##### stride_dequeue

**Pre-Condition**:
- proc 已经位于 rq 管理的斜堆中。

**Post-Condition**:
- 指定进程从斜堆中移除，其所属运行队列指针置空，运行队列进程数量相应减少。
- 正确维护斜堆根节点，剩余节点满足堆序性质。
- 不改变被移除进程的 stride、优先级和剩余时间片。

**Requirements**:
- 能够正确删除堆顶、非堆顶及最后一个节点。
- 使用已有斜堆接口和必要的断言维护运行队列状态。

##### stride_pick_next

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

##### stride_proc_tick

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

##### 整体要求

- 正确维护斜堆、进程所属运行队列、进程数量及时间片之间的关系。
- 保持现有调度框架和其他调度算法不变。
- 在进程持续可运行且完整使用时间片的情况下，不同优先级进程获得的 CPU 时间应大致符合优先级比例。
- 生成的代码应能够正常编译，并支持现有 priority.c 测试。
````

## 4. 扩展调度算法

来源 [lab6_challenge1_prompt.md](prompt/lab6_challenge1_prompt.md) · [报告中的最终提示词](report.md)

````markdown
#### Lab6_扩展练习Challenge1_多种基本调度算法实现

[PROMPT]

**任务**：基于现有 uCore 调度框架，实现 FIFO、SJF、HRRN 和 Priority 四种非抢占式调度算法，并提供统一的调度算法切换机制。

- FIFO（先来先服务）：按照进程进入就绪队列的先后顺序进行调度。
- SJF（短作业优先）：优先选择预计执行时间最短的进程。
- HRRN（最高响应比优先）：综合考虑等待时间和预计执行时间，优先选择响应比最高的进程。
- Priority（静态优先级）：优先选择优先级最高的进程。

**操作要求**：直接修改项目实际文件，保留已有 RR 和 Stride 调度算法。充分复用现有接口及公共逻辑，避免重复实现功能相同的函数，仅修改必要文件。

**输出要求**：完成修改后，简要说明实现要点、接口复用方式、调度算法切换方式及验证结果，未运行的测试明确标注。

[RELY]

实现前阅读相关定义和调用处，确认调度流程、接口约定及队列维护机制。复用以下接口和数据结构：

- 调度框架：`sched_init()`、`schedule()`、`wakeup_proc()`、`sched_class_proc_tick()`。
- 核心结构体：`struct sched_class`、`struct run_queue`、`struct proc_struct`。
- 已有调度实现：`RR_init()`、`RR_enqueue()`、`RR_dequeue()`、`RR_pick_next()`。
- 队列及进程字段：`run_list`、`proc_num`、`run_link`、`rq`、`time_slice`、`need_resched`、`lab6_priority`。
- 时间及优先级设置：`ticks`、`lab6_set_priority()`。
- 链表及辅助接口：`list_init()`、`list_add_before()`、`list_del_init()`、`list_next()`、`list_empty()`、`le2proc()`、`assert()`。

重点阅读 `sched.h`、`sched.c`、`default_sched.h`、`default_sched.c`、`proc.h`、`clock.h` 和 `Makefile`。

[GUARANTEE]

统一遵循 `struct sched_class` 规定的五项调度接口，建议采用以下函数组织方式：

```c
// 公共队列操作
static void common_init(struct run_queue *rq);
static void common_enqueue(struct run_queue *rq, struct proc_struct *proc);
static void common_dequeue(struct run_queue *rq, struct proc_struct *proc);

// HRRN 入队操作
static void HRRN_enqueue(struct run_queue *rq, struct proc_struct *proc);

// 进程选择接口，FIFO 直接复用 RR_pick_next
static struct proc_struct *SJF_pick_next(struct run_queue *rq);
static struct proc_struct *HRRN_pick_next(struct run_queue *rq);
static struct proc_struct *Priority_pick_next(struct run_queue *rq);

// 非抢占式调度算法共用时钟接口
static void nonpreemptive_proc_tick(struct run_queue *rq,
                                   struct proc_struct *proc);

// 预计执行时间设置接口
void lab6_set_estimated_burst(uint32_t burst);

// 调度器实例
extern struct sched_class fifo_sched_class;
extern struct sched_class sjf_sched_class;
extern struct sched_class hrrn_sched_class;
extern struct sched_class priority_sched_class;
```

公共函数名称可根据现有实现调整，允许直接绑定已有函数。保持通用调度接口不变，不新增重复的系统调用、辅助函数或数据结构。

[SPECIFICATION]

#### 公共队列管理

- 复用或提取 RR 中的队列初始化、队尾插入及出队逻辑，分离 RR 特有的时间片管理。
- 使用断言防止重复入队、非法出队，保证 `run_link`、`rq` 和 `proc_num` 状态一致。
- 复用框架已有的空闲进程处理及中断保护机制。

#### 调度参数管理

- 在 `proc_struct` 中增加 `estimated_burst` 和 `enqueue_time` 字段，分别记录预计执行时间和最近一次入队时间，在 `alloc_proc()` 中正确初始化。
- 提供统一的预计执行时间设置接口，复用已有的优先级设置接口。
- 在 `do_fork()` 中使子进程继承父进程的预计执行时间和优先级，保证首次入队前调度参数已正确设置。

#### FIFO

- 直接复用 `RR_pick_next()`，选择队首进程，时间复杂度为 O(1)。

#### SJF

- 遍历运行队列，选择 `estimated_burst` 最小的进程，时间复杂度为 O(n)。

#### HRRN

- 在 `HRRN_enqueue()` 中记录当前 `ticks`，复用公共入队函数完成队列维护。
- 根据响应比公式选择响应比最高的进程，时间复杂度为 O(n)。

\[
R=\frac{W+S}{S}
\]

其中，\(W\) 为当前 `ticks` 与 `enqueue_time` 的差值，\(S\) 为预计执行时间，两者采用统一的时间单位。

- 使用交叉相乘比较响应比，避免内核浮点运算及整数除法精度损失，妥善处理零值和乘法溢出。

#### Priority

- 复用 `lab6_priority` 字段，与 Stride 统一采用数值越大、优先级越高的约定。
- 遍历运行队列，选择优先级最高的进程，时间复杂度为 O(n)。
- 调度器不根据等待时间或运行时间动态调整优先级。

#### nonpreemptive_proc_tick

- 四种算法共用非抢占式时钟处理函数。
- 不消耗时间片，不因时钟节拍设置重新调度标记，保留已有的 `need_resched` 状态。
- 允许当前进程运行至主动让出 CPU、阻塞或退出。

#### 调度器注册与切换

- 在 `default_sched.h` 中统一声明调度器实例，在对应实现文件中完成定义及函数绑定。
- 在 `Makefile` 中通过 `MAKECMDGOALS` 解析算法名称，设置对应的条件编译宏，将算法名称声明为空操作伪目标。
- 在 `sched_init()` 中根据编译宏绑定对应的调度器实例，默认使用 RR，保留手动切换方式及调度器名称输出。
- 不在 `schedule()`、`wakeup_proc()` 等通用调度函数中增加算法相关分支。
- 支持以下编译运行方式：

```bash
make clean && make qemu            # 默认 RR
make clean && make qemu FIFO       # 先来先服务
make clean && make qemu SJF        # 短作业优先
make clean && make qemu HRRN       # 最高响应比优先
make clean && make qemu PRIORITY   # 静态优先级
make clean && make qemu STRIDE     # Stride
```

#### 其他注意事项

- 所有 `pick_next()` 在队列为空时返回 `NULL`，选择条件相同时遵循 FIFO 顺序，选择过程不修改队列状态。
- 保证不同调度算法使用统一的调度接口、测试接口及工作负载，便于后续定量对比。
- 在环境允许时分别编译运行各调度算法，验证调度顺序、边界条件、非抢占特性及算法切换功能，并执行 `make grade` 检查原有功能，未测试路径如实说明。
````

## 5. 调度性能测试

来源 [实验报告中的 schedbench 测试提示词](report.md)

````markdown

[PROMPT]

**任务**：在 `user/schedbench.c` 中实现统一的调度算法性能测试程序，通过相同的工作负载定量比较不同调度算法的性能。

**操作要求**：复用已有用户态接口，通过固定计算量模拟不同长度的 CPU 密集型任务，不修改内核调度逻辑。

**输出要求**：输出各进程的运行统计信息及三项总体性能指标。

[RELY]

- 进程管理：`fork()`、`exit()`、`waitpid()`。
- 调度参数设置：`lab6_set_estimated_burst()`、`lab6_setpriority()`。
- 时间获取及结果输出：`gettime_msec()`、`cprintf()`、`assert()`。

[GUARANTEE]

需要实现的主要函数：

```c
void workload(uint32_t burst);
int main(void);
```

保证不同调度算法使用相同的任务数量、计算量、优先级及统计方式。

[SPECIFICATION]

#### workload

- 使用固定次数的循环模拟 CPU 密集型任务，计算量为 `burst × 1000000`。
- 使用 `volatile` 防止编译器优化掉计算过程。

#### main

- 创建 5 个子进程，设置工作量为 `{20, 3, 5, 2, 10}`，优先级为 `{1, 2, 4, 3, 5}`。
- 在 `fork()` 前设置调度参数并记录到达时间，子进程首次运行时记录开始时间，完成计算后记录结束时间。
- 使用以下三个指标评价调度算法，时间单位统一为毫秒。

| 指标 | 计算方式 | 评价意义 |
|---|---|---|
| 平均周转时间 | 各进程结束时间与到达时间之差的平均值 | 衡量任务整体完成效率 |
| 平均响应时间 | 各进程首次运行时间与到达时间之差的平均值 | 衡量调度响应能力 |
| 总执行时间 | 全部子进程回收完成时间减去测试开始时间 | 衡量整体工作负载的处理效率 |

- 子进程通过退出状态的高、低 16 位分别传递周转时间和响应时间，使用断言检查数值范围。
- 父进程通过 `waitpid()` 回收所有子进程，汇总并输出三项性能指标，测试完成后输出 `schedbench: PASS`。
````
