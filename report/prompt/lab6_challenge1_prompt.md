## Lab6_扩展练习Challenge1_多种基本调度算法实现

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

### 公共队列管理

- 复用或提取 RR 中的队列初始化、队尾插入及出队逻辑，分离 RR 特有的时间片管理。
- 使用断言防止重复入队、非法出队，保证 `run_link`、`rq` 和 `proc_num` 状态一致。
- 复用框架已有的空闲进程处理及中断保护机制。

### 调度参数管理

- 在 `proc_struct` 中增加 `estimated_burst` 和 `enqueue_time` 字段，分别记录预计执行时间和最近一次入队时间，在 `alloc_proc()` 中正确初始化。
- 提供统一的预计执行时间设置接口，复用已有的优先级设置接口。
- 在 `do_fork()` 中使子进程继承父进程的预计执行时间和优先级，保证首次入队前调度参数已正确设置。

### FIFO

- 直接复用 `RR_pick_next()`，选择队首进程，时间复杂度为 O(1)。

### SJF

- 遍历运行队列，选择 `estimated_burst` 最小的进程，时间复杂度为 O(n)。

### HRRN

- 在 `HRRN_enqueue()` 中记录当前 `ticks`，复用公共入队函数完成队列维护。
- 根据响应比公式选择响应比最高的进程，时间复杂度为 O(n)。

\[
R=\frac{W+S}{S}
\]

其中，\(W\) 为当前 `ticks` 与 `enqueue_time` 的差值，\(S\) 为预计执行时间，两者采用统一的时间单位。

- 使用交叉相乘比较响应比，避免内核浮点运算及整数除法精度损失，妥善处理零值和乘法溢出。

### Priority

- 复用 `lab6_priority` 字段，与 Stride 统一采用数值越大、优先级越高的约定。
- 遍历运行队列，选择优先级最高的进程，时间复杂度为 O(n)。
- 调度器不根据等待时间或运行时间动态调整优先级。

### nonpreemptive_proc_tick

- 四种算法共用非抢占式时钟处理函数。
- 不消耗时间片，不因时钟节拍设置重新调度标记，保留已有的 `need_resched` 状态。
- 允许当前进程运行至主动让出 CPU、阻塞或退出。

### 调度器注册与切换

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

### 其他注意事项

- 所有 `pick_next()` 在队列为空时返回 `NULL`，选择条件相同时遵循 FIFO 顺序，选择过程不修改队列状态。
- 保证不同调度算法使用统一的调度接口、测试接口及工作负载，便于后续定量对比。
- 在环境允许时分别编译运行各调度算法，验证调度顺序、边界条件、非抢占特性及算法切换功能，并执行 `make grade` 检查原有功能，未测试路径如实说明。