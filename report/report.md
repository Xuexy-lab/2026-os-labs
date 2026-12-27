# 实验报告

## 实验基本信息

| 项目 | 内容 |
|------|------|
| **实验名称** | Lab 6：进程调度 |
| **小组成员** | 2513447-黄天怡、2513907-薛欣宜、2510943-张艺涵 |
| **完成日期** | 2026-12-26 |

### 小组分工


| 成员 | 负责的练习/模块 |
|------|----------------|
| 2513447-黄天怡 | 功能模块一：调度器框架准备、代码更新与理解，前序实验代码迁移 |
| 2513907-薛欣宜 | 功能模块二：Round Robin 调度算法，Challenge 1 |
| 2510943-张艺涵 | 功能模块三：Stride Scheduling 调度算法，Stride 性能验证 |

## 一、实验目的

本实验建立在实验 2、3、4、5 已完成的物理内存、虚拟内存和进程管理基础上，重点理解这些基础如何与调度器框架衔接。实验目标如下：

1. 补回 Lab 2、Lab 3、Lab 4、Lab 5 代码，并完成 `alloc_proc()` 和 `interrupt_handler()` 的 Lab 6 更新。
2. 理解 `struct sched_class`、`struct run_queue`、`sched_init()`、`wakeup_proc()` 和 `schedule()` 的作用。
3. 实现 Round Robin 调度算法，观察时间片轮转和 `need_resched` 驱动的进程切换。
4. 实现 Stride Scheduling，理解优先级与 CPU 时间分配的关系。
5. 通过编译、QEMU、`priority`、`schedtest` 和 `make grade` 验证实验结果。

## 二、实验环境

本实验依赖实验 2、3、4、5。实验在 uCore RISC-V 工程、QEMU 和 GNU Make 环境下完成。

| 成员 | AI 编程工具 | 底层模型 | 备注 |
|------|------------|---------|------|
| 2513447-黄天怡 |Codex | GPT-6.3 astra| |
| 2513907-薛欣宜 | Codex | GPT-6 Sol | 无 |
| 2510943-张艺涵 | Claude Code（终端 Agent） | DeepSeek-V4-Flash | |

## 三、实验整体逻辑分析

### 3.1 本章节的逻辑主线

本章实验围绕 uCore RISC-V 内核中的进程调度展开，重点理解调度器如何组织可运行进程、如何选择下一个进程，以及时钟中断如何推动调度策略持续运行。

在系统启动后，多个进程可能同时处于可运行状态，但处理器同一时刻只能执行其中一个进程。内核需要维护可运行进程集合，在进程创建、唤醒、时间片耗尽或进程主动让出 CPU 时，重新决定下一个获得处理器的进程。

为了让不同调度算法能够共用同一套内核流程，Lab 6 将通用调度机制和具体调度策略分开。`struct sched_class` 规定统一的 `init`、`enqueue`、`dequeue`、`pick_next` 和 `proc_tick` 接口，`struct run_queue` 保存当前调度器的运行队列，具体算法只需要实现这些接口即可接入调度框架。

本实验还需要把前面实验中的进程管理和时钟中断代码迁移到 Lab 6。`alloc_proc()` 负责初始化 PCB 中与调度有关的字段，`interrupt_handler()` 负责在时钟中断到来时调用当前调度类的节拍处理函数。这样，时钟中断只负责报告“一个时钟节拍已经过去”，时间片如何减少以及何时请求重新调度，则由当前调度算法决定。

因此，本实验按照“前序代码迁移与 PCB 初始化 → 调度框架建立 → 时钟中断驱动调度 → Round Robin 实现 → Stride Scheduling 实现 → 扩展算法与测试验证”的主线展开。

其中，`proc_struct` 保存进程的调度状态，`run_queue` 组织处于就绪状态的进程，`sched_class` 通过函数指针连接通用框架和具体算法。`schedule()` 负责执行通用调度流程，具体的 `pick_next()` 决定选择哪一个进程，`proc_tick()` 决定时间片变化以及是否设置 `need_resched`。这些部分相互配合，形成从时钟中断到进程切换的完整调度机制。

### 3.2 功能的逐步实现

1. **首先，迁移前序实验代码并补全 PCB 的调度字段。**

   先检查 Lab 6 工程中来自 Lab 2、Lab 3、Lab 4 和 Lab 5 的代码，确认进程创建、内存管理、异常处理和用户进程运行等基础功能能够继续使用。然后在 `alloc_proc()` 中初始化 Lab 6 新增的调度字段，包括运行队列指针 `rq`、链表节点 `run_link`、时间片 `time_slice`、Stride 斜堆节点 `lab6_run_pool`、步长值 `lab6_stride` 和优先级 `lab6_priority`。

   这一步只负责建立一个状态正确的 PCB，不在 `alloc_proc()` 中直接把进程加入运行队列。进程进入就绪队列仍然由调度框架在合适的时机完成，从而避免 PCB 初始化和调度策略发生不必要的耦合。

2. **接着，理解调度类和运行队列的统一接口。**

   在 `sched.h` 和 `sched.c` 中分析 `struct sched_class`、`struct run_queue` 以及 `sched_init()`、`wakeup_proc()`、`schedule()` 的调用关系。`sched_init()` 选择当前调度类并初始化运行队列，`wakeup_proc()` 将被唤醒且状态为可运行的进程加入队列，`schedule()` 负责让当前进程重新入队、选择下一个进程、将其移出队列并执行上下文切换。

   通过函数指针组织接口后，通用调度流程不需要知道进程是按照链表顺序、Stride 值还是其他规则被选中。RR 和 Stride 只需分别提供自己的入队、出队、选取和节拍处理函数，就可以复用同一套调度框架。

3. **然后，在时钟中断中接入当前调度算法。**

   在 `interrupt_handler()` 的 `IRQ_S_TIMER` 分支中，先设置下一次时钟事件，再调用 `sched_class_proc_tick(current)`，把本次时钟节拍交给当前调度类处理。RR 算法会在这里递减剩余时间片，Stride 算法则保持统一的节拍接口并按照框架要求处理调度请求。

   当具体算法判断当前进程的时间片已经耗尽时，只设置 `need_resched`，不在节拍处理函数中直接完成进程切换。内核在返回用户态或适合调度的检查点调用 `schedule()`，这样可以把“提出调度请求”和“执行进程切换”分开。

4. **随后，实现 Round Robin 调度算法。**

   RR 使用双向链表维护运行队列。`RR_init()` 初始化队列，`RR_enqueue()` 将就绪进程插入队尾，`RR_dequeue()` 将指定进程移出队列，`RR_pick_next()` 选择队首进程，`RR_proc_tick()` 负责消耗时间片并在时间片耗尽时设置 `need_resched`。

   进程被调度运行后，如果时间片仍有剩余，就继续执行当前进程。如果时间片耗尽，调度框架会在下一次调度时将当前进程重新放回队尾，再选择新的队首进程。由此形成按时间片轮流运行的效果。

5. **之后，实现 Stride Scheduling。**

   Stride 使用斜堆组织运行队列，并为每个进程维护 `lab6_stride` 和 `lab6_priority`。`proc_stride_comp_f()` 比较两个进程的 stride 值，`stride_pick_next()` 取出 stride 最小的进程，进程运行后按照 `BIG_STRIDE / priority` 增加自己的 stride。优先级越高，步长越小，进程再次被选中的机会越多。

   Stride 的实现仍然遵循 `sched_class` 的五个接口，因此它只改变队列组织方式和进程选择规则，不需要重写 `schedule()`、`wakeup_proc()` 等通用逻辑。

6. **最后，完成 Challenge 1 扩展算法并进行验证。**

   在统一调度框架上继续实现 FIFO、SJF、HRRN 和 Priority 等算法，复用公共的队列管理接口和时钟处理函数，按策略选择进程，并在 HRRN 入队时记录等待起点。随后使用 `make qemu`、`priority`、`schedtest` 和 `make grade` 等命令检查系统启动、进程运行、时间片调度、优先级分配以及整体编译结果。

   整个实现过程由底层数据结构、调度框架、具体算法和测试结果逐层验证。只有 PCB 字段初始化正确、运行队列状态一致、调度接口调用顺序正确，RR、Stride 以及扩展算法才能在同一套内核流程中稳定运行。

## 四、实验内容与实现

### 功能模块一：调度器框架准备、代码更新与理解
**负责人：** 2513447-黄天怡

#### 模块功能描述

**需要实现/修改的函数及代码：**

1. `alloc_proc()`：负责创建并初始化进程控制块，补充 Lab 6 调度器需要的运行队列、时间片、Stride 和优先级字段。
2. `interrupt_handler()`：负责处理时钟中断，在 `IRQ_S_TIMER` 分支中调用当前调度类的节拍处理函数。
3. `sched_init()`：负责选择当前调度类并初始化运行队列，是通用调度框架的初始化入口。
4. `wakeup_proc()`：负责将被唤醒且可以运行的进程加入当前调度器的运行队列。
5. `schedule()`：负责组织重新入队、选择下一个进程、出队以及上下文切换等通用调度流程。

**功能说明：**

本模块主要完成 Lab 6 调度器框架的准备工作，使前序实验中的进程管理和时钟中断代码能够与统一调度接口衔接，并为 RR、Stride 和扩展调度算法提供共同的运行环境。

具体包括以下几个部分：

1. 在 `alloc_proc()` 中初始化 `rq`、`run_link`、`time_slice`、`lab6_run_pool`、`lab6_stride` 和 `lab6_priority`。这些字段只表示进程当前的调度状态，不能在 PCB 创建阶段提前把进程加入运行队列。
2. 在 `interrupt_handler()` 中处理 `IRQ_S_TIMER`，设置下一次时钟事件并调用 `sched_class_proc_tick(current)`。时钟中断只负责把节拍交给当前调度类，具体的时间片处理由 RR 或其他算法完成。
3. 通过 `struct sched_class` 的函数指针把通用调度流程和具体算法分开。`wakeup_proc()` 和 `schedule()` 只调用统一接口，不直接写死 RR 或 Stride 的选择规则。
4. 保持运行队列、PCB 字段和调度接口之间的状态一致，使后续算法可以安全地完成入队、出队、选择进程和上下文切换。

本模块是后续调度算法实现的基础。其他模块只需要按照 `sched_class` 规定实现具体函数，就可以复用本模块提供的通用调度流程。

#### 最终提示词

`````text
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
`````

#### 调度器框架理解与分析

**1. 调度类结构体分析**

在 `kern/schedule/sched.h` 中，`struct sched_class` 定义了统一的调度算法接口。

| 接口 | 作用与调用时机 |
| --- | --- |
| `init(rq)` | 初始化运行队列，在 `sched_init()` 中调用。 |
| `enqueue(rq, proc)` | 将就绪进程加入运行队列，在唤醒进程或当前进程仍然就绪、需要重新参与调度时调用。 |
| `dequeue(rq, proc)` | 将指定进程移出运行队列，在 `schedule()` 选出下一个运行进程后调用。 |
| `pick_next(rq)` | 根据调度策略选择下一个进程，在 `schedule()` 中调用；队列为空时返回 NULL。 |
| `proc_tick(rq, proc)` | 处理时钟节拍，在时钟中断中通过 `sched_class_proc_tick()` 调用，例如 RR 算法递减时间片。 |

使用函数指针可以让调度框架只依赖统一接口，而不依赖某个具体算法。例如，`sched_class->pick_next(rq)` 在 RR 中选择链表队首，在 Stride 中选择斜堆根节点。这样，同一套调度流程可以复用，不需要为每种算法重复编写 `schedule()`。

**2. 运行队列结构体分析**

标准 uCore Lab5 没有 Lab6 这种独立、统一的 `struct run_queue` 调度抽象，调度器主要通过全局进程链表 `proc_list` 查找处于 `PROC_RUNNABLE` 状态的进程。Lab6 将进程管理链表与专门的就绪队列分离，定义如下字段：

| Lab6 字段 | 作用 |
| --- | --- |
| `run_list` | 运行队列的双向链表头，供 RR 等基于链表的算法使用。 |
| `proc_num` | 记录当前运行队列中的进程数量。 |
| `max_time_slice` | 记录进程可分配的最大时间片。 |
| `lab6_run_pool` | 指向斜堆根节点，供 Stride 算法使用。 |

RR 需要按先进先出的顺序轮流执行进程，因此适合使用链表；Stride 需要快速找到 stride 值最小的进程，因此采用斜堆维护优先队列。同一个 `run_queue` 结构支持两种数据结构，使不同调度算法能够共用调度框架。实际运行时由选定的调度算法管理相应的数据结构，而不是同时用两套结构保存所有就绪进程。

> 说明：当前实验工程未包含 Lab5 源码，此处的 Lab5 对比以标准 uCore Lab5 实现为依据。

**3. 调度器框架函数分析**

三个函数均位于 `kern/schedule/sched.c`。

- **`sched_init()`：** 初始化定时器链表，选择对应的调度类，将全局指针 `rq` 指向运行队列 `__rq`，设置最大时间片，并调用 `sched_class->init(rq)`。它不直接规定运行队列必须怎样初始化。
- **`wakeup_proc()`：** 将非就绪进程的状态改为 `PROC_RUNNABLE`，清除等待状态；若该进程不是当前进程，则通过 `sched_class_enqueue(proc)` 将其加入运行队列。具体入队方式由调度类决定。
- **`schedule()`：** 清除当前进程的 `need_resched` 标志；若当前进程仍处于就绪状态，则将其重新入队（空闲进程例外）；调用 `pick_next` 选出下一个进程，再调用 `dequeue` 将其移出运行队列。若没有可运行进程，则选择 `idleproc`。最后更新运行次数，必要时通过 `proc_run(next)` 切换进程。

与 Lab5 直接遍历进程链表选择进程的方式相比，Lab6 的上述函数只负责通用调度流程，而将队列的维护、进程的选择和时间片处理交给具体的调度类，实现了调度机制与调度策略的解耦。

**4. 调度类初始化流程**

在 `kern/init/init.c` 中，内核通过 `kern_init()` 完成初始化。与调度相关的主要调用顺序为：

`kern_init()` → `vmm_init()` → `sched_init()` → `proc_init()` → `clock_init()` → `intr_enable()` → `cpu_idle()`

其中：

1. `sched_init()` 初始化定时器链表，并选择调度类。未指定其他算法时，将全局指针 `sched_class` 指向 `default_sched_class`。
2. `default_sched_class` 定义在 `kern/schedule/default_sched.c` 中，其中各函数指针分别指向 RR 算法对应的初始化、入队、出队、选择及时间节拍处理函数。
3. 初始化运行队列后，`proc_init()` 创建空闲进程和初始内核线程，后者通过 `wakeup_proc()` 加入运行队列。
4. 内核完成时钟及中断初始化后进入 `cpu_idle()`。由于空闲进程初始的 `need_resched` 为 1，因此会调用 `schedule()` 开始调度。

框架通过 `sched_class = &default_sched_class` 建立与默认 RR 算法的关联，此后即可通过统一的函数指针调用 RR 的具体实现。

**5. 进程调度流程**

下面以时钟中断触发抢占式调度（如 RR、Stride）为例：

```mermaid
flowchart TD
    A["时钟中断 IRQ_S_TIMER"] --> B["interrupt_handler() 更新时钟与 ticks"]
    B --> C["sched_class_proc_tick(current)"]
    C --> D{"当前进程是否为 idleproc？"}
    D -- 是 --> E["设置 need_resched = 1"]
    D -- 否 --> F["sched_class->proc_tick(rq, current)"]
    F --> G{"时间片是否耗尽？"}
    G -- 是 --> E
    G -- 否 --> H["保留当前调度标志"]
    E --> I{"是否从用户态陷入，且 need_resched 为 1？"}
    H --> I
    I -- 否 --> J["返回被中断的执行流程"]
    J --> K{"处于 cpu_idle 且 need_resched 为 1？"}
    K -- 是 --> L["schedule()"]
    K -- 否 --> Z["继续执行"]
    I -- 是 --> L
    L --> M["清除 current->need_resched"]
    M --> N{"当前进程仍为就绪态且不是 idleproc？"}
    N -- 是 --> O["sched_class->enqueue(rq, current)"]
    N -- 否 --> P["sched_class->pick_next(rq)"]
    O --> P
    P --> Q{"选到进程？"}
    Q -- 是 --> R["sched_class->dequeue(rq, next)"]
    Q -- 否 --> S["next = idleproc"]
    R --> T["next->runs++"]
    S --> T
    T --> U{"next 与 current 是否不同？"}
    U -- 是 --> V["proc_run(next)：切换进程"]
    U -- 否 --> W["继续执行当前进程"]
```

`need_resched` 是 PCB 中的重新调度请求标志。时间片耗尽等情况只负责将该标志设为 1，并不立即切换进程。当前源码在从用户态陷入后的中断或异常处理结束阶段检查它，空闲进程也会在 `cpu_idle()` 中检查它；运行 `schedule()` 时则清除该标志。这样可以将提出调度请求与实际执行进程切换分开。

除此之外，进程主动让出 CPU 时也可以通过 `do_yield()` 设置该标志；进程退出或阻塞等待时则可能直接调用 `schedule()`。非抢占式调度算法的 `proc_tick` 不会因时间片耗尽而请求调度。

**6. 调度算法切换机制**

以添加 Stride 调度算法为例，需要完成以下修改：

1. 在 `kern/schedule/default_sched_stride.c` 中实现 Stride 对应的 `init`、`enqueue`、`dequeue`、`pick_next` 和 `proc_tick`，并组装为 `stride_sched_class`。
2. 在 `kern/schedule/default_sched.h` 中声明 `extern struct sched_class stride_sched_class;`，供框架使用。
3. 如果需要专用的数据结构或调度信息，则在运行队列及 PCB 中增加相应字段，并在进程创建时初始化。例如 Stride 所需的斜堆节点、stride 值和优先级。
4. 在 `sched_init()` 中将 `sched_class` 指向 `stride_sched_class`，或者通过条件编译选择它。

当前工程已经在 `Makefile` 和 `sched_init()` 中提供了编译时算法选择机制：定义 `SCHED_STRIDE` 时使用 Stride，未指定其他算法时使用默认 RR。切换算法后，`wakeup_proc()` 和 `schedule()` 等通用函数无需修改，体现了框架良好的可扩展性。
#### 实现迭代过程

本模块经过 1 次迭代，过程如下：

##### 第一次迭代（最终版本）

**最终结果：**

- ✅ 完成 `alloc_proc()` 和 `interrupt_handler()` 的修改。初步独立检查通过；
- ✅ 在其他模块完成并合并后，随小组进行了整体测试。与本模块直接相关的调度框架和时钟中断测试通过；
- ✅ PCB 调度字段初始化、调度接口衔接及时间片处理正常，验证了本模块能够与 RR、Stride 调度流程正确配合。

**关键实现点总结：**

1. 在 `alloc_proc()` 中初始化 `rq`、`run_link`、`time_slice`、`lab6_run_pool`、`lab6_stride` 和 `lab6_priority`，保持新建 PCB 的调度状态完整且一致。
2. 在 `interrupt_handler()` 的 `IRQ_S_TIMER` 分支中只调用 `sched_class_proc_tick(current)`，不在中断处理函数中直接写死某一种调度算法或执行进程切换。
3. 利用 `struct sched_class` 中的函数指针连接通用调度框架和具体调度算法，使 `schedule()`、`wakeup_proc()` 等框架函数能够复用 RR、Stride 以及其他算法的实现。


### 功能模块二：Round Robin 调度算法

**负责人：** 2513907-薛欣宜

#### 模块功能描述

**需要实现/修改的函数及代码：**

```c
static void common_init(struct run_queue *rq);
static void common_enqueue(struct run_queue *rq, struct proc_struct *proc);
static void common_dequeue(struct run_queue *rq, struct proc_struct *proc);
static void RR_enqueue(struct run_queue *rq, struct proc_struct *proc);
static struct proc_struct *RR_pick_next(struct run_queue *rq);
static void RR_proc_tick(struct run_queue *rq, struct proc_struct *proc);
```

**功能说明：**

本模块主要实现时间片轮转（Round Robin，RR）调度算法，使各个可运行进程按照先进先出（FIFO）的顺序轮流使用 CPU。每个进程被分配一定长度的时间片，当时间片耗尽时，设置 `need_resched` 标记，由通用调度框架将仍处于可运行状态的进程重新加入队尾，并选择队首进程运行，从而避免单个用户进程长期独占 CPU。

本模块使用双向循环链表组织运行队列，将队列初始化、入队和出队操作封装为公共函数，便于其他调度算法复用。RR 调度算法在公共入队操作的基础上增加时间片管理逻辑，当剩余时间片无效或耗尽时重新分配最大时间片，否则保留剩余时间片。同时，需要考虑运行队列为空、重复入队、非法出队及时间片耗尽等情况，保证队列状态和进程调度信息的一致性。

最后，通过定义 `default_sched_class`，将各个调度函数与现有调度框架中的接口绑定，使系统能够通过统一的调度接口使用 RR 调度算法。

#### 最终提示词

以下是最终成功实现该功能的提示词：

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

**问题一：比较Lab5、6中sched.c中均存在但不同的函数:**
Lab5 和 Lab6 的 `kern/schedule/sched.c` 中，**共同存在且实现发生变化的函数只有两个：`wakeup_proc()` 和 `schedule()`。**

**1. `wakeup_proc()`**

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

**2. `schedule()`**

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


**问题二：如何实现各项调度接口，关键链表操作和边界情况的处理方式。**
- **`common_init`**：使用 `list_init()` 初始化双向循环链表，将 `proc_num` 置零，最大时间片设为 `MAX_TIME_SLICE`（5）。
- **`RR_enqueue`** 调用 `common_enqueue()` 检查进程尚未入队，将其插入队尾并更新 `rq` 和 `proc_num`。剩余时间片小于等于零或超过上限时重置，否则保留。
- **`common_dequeue`**：断言进程已入队且属于当前队列，使用 `list_del_init()` 删除并重新初始化节点，清空 `proc->rq`，递减 `proc_num`。
- **`RR_pick_next`**：通过 `list_next()` 获取队首，空队列返回 `NULL`，否则使用 `le2proc()` 获取进程控制块，仅选择、不出队。
- **`RR_proc_tick`**：时间片大于零时递减，避免减为负数。耗尽时设置 `need_resched = 1`，由调度框架负责重新调度。
- **`default_sched_class`** 将初始化和出队分别绑定到 `common_init` 和 `common_dequeue`，其余三项操作使用 RR 专用接口。


**问题三： Round Robin 调度算法的优缺点，讨论时间片大小对系统性能的影响**
**优点：** 实现简单，调度开销较低，各进程能够公平地获得 CPU 时间，有效避免进程饥饿，适合分时系统。

**缺点：** 未考虑进程优先级和任务长度，频繁的上下文切换会增加系统开销，平均周转时间可能较长。

**时间片大小的影响：**

- **时间片过大**：上下文切换次数减少，但响应时间增加，算法逐渐退化为 FIFO。
- **时间片过小**：响应速度提高，但频繁的上下文切换会降低 CPU 有效利用率和系统吞吐量。

因此，时间片大小需要在系统响应性与调度开销之间取得平衡。
**拓展思考：让 AI 生成支持优先级的 RR 调度器？是否支持多核调度？如果不支持，提示词还需要增加哪些要求？**


**1. 如何修改提示词以支持优先级 RR 调度？**

要求根据进程优先级维护多个就绪队列，优先调度高优先级进程，同一优先级内采用 RR 时间片轮转，并引入优先级老化机制避免低优先级进程饥饿。

**2. 当前实现是否支持多核调度？提示词需要增加哪些要求？**

当前实现不支持多核调度。其使用全局运行队列 `rq`，仅通过关闭本地中断保护临界区，无法保证多核并发安全。

提示词需要增加以下要求：

- **独立运行队列**：为每个 CPU 核心分配独立的 `rq` 和空闲进程。
- **并发控制**：使用自旋锁保护运行队列，跨核迁移时按固定顺序加锁，避免死锁及重复调度。
- **缓存一致性**：使用原子操作和内存屏障保证共享数据的跨核可见性，通过缓存行对齐减少伪共享。
- **负载均衡**：支持跨核进程迁移，避免各核心负载分配不均。


#### 实现迭代过程

本模块的实现经历了 1 次迭代，根据提示词生成 RR 调度算法，并将公共队列操作封装为独立函数，便于后续扩展其他调度算法。

---

**最终结果：**

经过 1 次迭代，该模块最终：

- ✅ RR 调度器成功接入现有调度框架
- ✅ 实现了基于 FIFO 的时间片轮转调度
- ✅ 正确维护运行队列及进程时间片
- ✅ 通过调度算法宿主机回归测试

### 功能模块三：Stride Scheduling 调度算法

**负责人：** [2510943-张艺涵]

#### 模块功能描述

**需要实现/修改的函数及代码：**

```c
static int proc_stride_comp_f(void *a, void *b);
static void stride_init(struct run_queue *rq);
static void stride_enqueue(struct run_queue *rq, struct proc_struct *proc);
static void stride_dequeue(struct run_queue *rq, struct proc_struct *proc);
static struct proc_struct *stride_pick_next(struct run_queue *rq);
static void stride_proc_tick(struct run_queue *rq, struct proc_struct *proc);
```

**功能说明：**

本模块主要实现 Stride 调度算法，使操作系统能够按照进程的优先级分配 CPU 时间。与 RR 调度算法不同，Stride 调度算法不是按照进程进入运行队列的顺序选择进程，而是每次选择 stride 最小的进程，并根据其优先级增加相应的 stride 值。优先级越高的进程，每次被选中后增加的 stride 越小，因此能够获得更多的调度机会。

本模块使用斜堆组织运行队列，通过斜堆的插入、删除操作维护可运行进程，并直接通过堆顶获取 stride 最小的进程，避免每次调度时遍历整个运行队列。同时，需要考虑 stride 的整数回绕、优先级为零、运行队列为空和时间片耗尽等情况。

最后，通过定义 stride_sched_class，将各个调度函数与现有调度框架中的接口绑定，使系统能够通过统一的调度接口使用 Stride 调度算法。

#### 最终提示词

以下是最终成功实现该功能的提示词：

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

#### 实现迭代过程

本模块的实现经历了 1 次迭代，过程如下：

---

**最终结果：**

经过 1 次迭代，该模块最终：

- ✅ 编译通过
- ✅ priority.c 测试程序正常运行并结束
- ✅ Stride 调度器成功接入现有调度框架
- ✅ 实现了按照进程优先级分配 CPU 资源的功能

**提示词与 AI 生成结果分析**

1. **Stride 调度规则**

   提示词要求每次选择 stride 最小的可运行进程，并按照 BIG_STRIDE / priority 计算步长，更新被选中进程的 stride。优先级为零时按照优先级为 1 的情况处理，避免出现除零错误。AI 生成的 stride_pick_next() 实现了上述功能，符合提示词中的调度规则。

2. **运行队列数据结构**

   提示词要求使用斜堆组织运行队列，并在进程入队和出队时正确维护斜堆根节点、进程所属运行队列以及队列中的进程数量。AI 生成的代码使用已有的 skew_heap_insert() 和 skew_heap_remove() 完成斜堆的插入和删除，并通过堆顶直接获取 stride 最小的进程，避免了遍历整个运行队列，满足相关要求。

3. **stride 溢出处理**

   提示词要求将 BIG_STRIDE 设置为 0x7FFFFFFF，并通过无符号减法和有符号类型转换处理 stride 回绕问题。AI 生成的 proc_stride_comp_f() 先计算两个无符号 stride 的差值，再将结果转换为 int32_t 类型，根据其正负返回 -1、0 或 1。在 stride 的理论差值不超过规定范围时，该方法能够正确判断两个进程的先后关系，且返回值符合已有斜堆比较接口的要求。

4. **调度框架接口**

   提示词明确了需要实现的各个函数及其参数和返回值，并要求通过 stride_sched_class 将初始化、入队、出队、进程选择和时钟节拍处理五个接口与对应的 Stride 函数绑定。AI 生成的代码完成了全部接口，使 Stride 调度算法能够接入现有调度框架，不需要修改其他调度算法。

综上，AI 生成的代码整体符合提示词要求，并成功通过编译和 priority.c 运行测试。实验结果表明，优先级越高的进程获得的 CPU 资源越多，但实际比例与理论比例仍存在一定偏差。

**Stride 调度算法的比例分配证明**

假设各进程的初始 stride 均为 0，优先级保持不变，并且始终处于可运行状态，每次都完整使用相同长度的时间片。暂时忽略整数除法带来的误差。

设进程 $i$ 的优先级为 $P_i$，被调度的次数为 $N_i$，则该进程每次被调度后增加的 stride 为：

$$
pass_i=\frac{BIG\_STRIDE}{P_i}
$$

经过 $N_i$ 次调度后，其累计 stride 为：

$$
stride_i=N_i\times\frac{BIG\_STRIDE}{P_i}
$$

由于 Stride 调度算法每次都选择 stride 最小的进程，因此 stride 较小的进程会优先获得运行机会，使不同进程之间的 stride 差值始终受到最大步长的限制，不会无限增大。

经过足够多次调度后，各进程累计的 stride 不断增大，而它们之间的差值仍然有限，因此对于任意两个进程 $i$ 和 $j$，可以近似认为：

$$
stride_i\approx stride_j
$$

将 stride 的计算公式代入，得到：

$$
N_i\times\frac{BIG\_STRIDE}{P_i}
\approx
N_j\times\frac{BIG\_STRIDE}{P_j}
$$

化简可得：

$$
\frac{N_i}{P_i}\approx\frac{N_j}{P_j}
$$

进一步得到：

$$
\frac{N_i}{N_j}\approx\frac{P_i}{P_j}
$$

因此，经过足够多次调度后，各进程获得的调度次数近似与其优先级成正比。由于各进程每次获得的完整时间片长度相同，因此各进程获得的时间片总数和 CPU 时间也近似与其优先级成正比。

---

### 扩展练习 Challenge 1：实现其他基本调度算法

**负责人：** 2513907-薛欣宜

#### 模块功能描述

**需要实现/修改的函数及代码：**

```c
static void common_init(struct run_queue *rq);
static void common_enqueue(struct run_queue *rq, struct proc_struct *proc);
static void common_dequeue(struct run_queue *rq, struct proc_struct *proc);
static struct proc_struct *SJF_pick_next(struct run_queue *rq);
static void HRRN_enqueue(struct run_queue *rq, struct proc_struct *proc);
static struct proc_struct *HRRN_pick_next(struct run_queue *rq);
static struct proc_struct *Priority_pick_next(struct run_queue *rq);
static void nonpreemptive_proc_tick(struct run_queue *rq, struct proc_struct *proc);
void sched_init(void);
void lab6_set_estimated_burst(uint32_t burst);
```

**功能说明：**

本模块主要实现 FIFO、SJF、HRRN 和 Priority 四种非抢占式调度算法。其中，FIFO 按照进程入队顺序选择进程，SJF 优先选择预计执行时间最短的进程，HRRN 综合考虑等待时间和预计执行时间，优先选择响应比最高的进程，Priority 优先选择静态优先级最高的进程。

本模块复用已有的运行队列管理接口及公共时钟处理函数，针对不同调度策略分别实现进程选择逻辑。其中，FIFO 直接复用 RR 的队首选择函数，SJF 和 HRRN 共用预计执行时间字段，Priority 复用 Stride 的优先级字段。同时，需要考虑空队列、相同调度条件下的选择顺序及响应比计算中的整数精度和溢出问题。

最后，通过定义各自的 `sched_class` 实例，将四种调度算法接入统一调度框架，并修改 `Makefile` 和 `sched_init()`，支持通过编译命令切换调度算法，为后续定量对比实验提供便利。

**最终提示词**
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
**调度算法性能测试**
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

**实验结果分析**

- **FIFO**：平均周转时间和响应时间分别为 128 ms 和 102 ms，均为最高，体现了护航效应，适用于任务长度相近的批处理系统。
- **SJF**：平均响应时间最短（56 ms），较 FIFO 降低 45.1%，适用于执行时间可预测的场景，但存在长作业饥饿风险。
- **HRRN**：平均周转时间最短（84 ms），较 FIFO 降低 34.4%，适用于兼顾效率与公平性的批处理系统。
- **Priority**：平均周转时间为 104 ms，适用于任务重要程度差异明显的系统。
- **RR**：平均响应时间较 FIFO 降低 23.5%，适用于强调公平性和交互性的分时系统。
- **Stride**：平均周转时间较 RR 降低 19.7%，适用于需要按权重分配 CPU 资源的系统。

六种算法的总耗时均在 200～210 ms 之间，差异较小。**没有完美的调度算法，实际应用中需要根据工作负载，在调度效率、响应性能、公平性和资源分配需求之间进行权衡。**

#### 实现迭代过程

分为两个阶段实现：

**第一次迭代：** 实现 FIFO 和 SJF 调度算法，提取公共队列操作，增加预计执行时间设置接口及统一的调度算法切换机制。

**第二次迭代：** 在已有实现的基础上增加 HRRN 和 Priority 调度算法，复用公共接口，补充入队时间记录、响应比计算及静态优先级比较逻辑。

---

**最终结果：**

- ✅ 实现 FIFO、SJF、HRRN 和 Priority 四种调度算法
- ✅ 四种调度算法统一接入现有调度框架
- ✅ 实现公共调度接口复用及编译参数切换机制
- ✅ 通过调度算法宿主机回归测试

---

**拓展设想（未实现）** 后续可用平衡树维护进程的虚拟运行时间，在现有调度框架中实现 CFS。

## 五、测试与验证

### 5.1 Round Robin QEMU 测试

RR 测试执行了 `make clean`、`make RR build-schedtest` 和 `make RR qemu`。QEMU 日志显示 `sched class: RR_scheduler`，`schedtest` 中的进程能够依次开始、暂停和恢复，最后输出 `schedtest: PASS`，并显示所有用户进程退出和内存检查通过。

![RR QEMU 启动与内核检查](images/img_rr_1.png)

![RR schedtest 运行结果](images/img_rr_2.png)

### 5.2 Stride priority 测试

QEMU 输出 `sched class: stride_scheduler`。按优先级 1～5 排列，五个子进程的累计计算量分别为 456000、668000、904000、1128000 和 1336000。以第一个进程为基准，实测比例约为 **1∶1.46∶1.98∶2.47∶2.93**，取整后与日志中的 `sched result: 1 1 2 2 3` 一致。

优先级越高，累计计算量越大，但本次结果与理论比例 1∶2∶3∶4∶5 有明显偏差。理论推导假设各进程持续就绪且每次用完整个时间片。`priority.c` 统计的是截止时刻前的循环次数，现有日志不足以确定偏差原因。可延长测试时间并记录各进程实际运行的 tick 数，进一步核对 CPU 份额。

![Stride 启动和调度器选择](images/img_stride_1.jpg)

![Stride priority 输出](images/img_stride_2.jpg)

![Stride 运行结束输出](images/img_stride_3.jpg)

### 5.3 调度算法性能测试

`schedbench` 使用相同的五个任务比较各算法，以相对工作量估计 CPU 执行时间。到达时刻取自 `fork()` 前，响应时间包含创建子进程的开销。总耗时从创建任务前计至父进程回收全部子进程。

| 调度算法 | 平均周转时间（ms） | 平均响应时间（ms） | 总耗时（ms） |
| --- | ---: | ---: | ---: |
| FIFO | 128 | 102 | 200 |
| SJF | 86 | **56** | 200 |
| HRRN | **84** | 58 | 200 |
| Priority | 104 | 76 | 210 |
| RR | 122 | 78 | 200 |
| Stride | 98 | 72 | 200 |

本次测试中，SJF 和 HRRN 在两项平均时间上各领先对方 2 ms。单次测量不足以说明这一差距稳定存在。下图展示 Priority、RR 和 Stride 的运行日志。

![调度算法性能对比](images/img_rr_3.png)

### 5.4 `make grade` 测试

`make grade` 输出显示 RR 和 Stride 调度器检查均为 `OK`，总分为 **60/60**。

```text
lab6 injection complete
priority:                 (3.1s)
  -check result:           -RR Scheduler:             OK
                            -Stride Scheduler:         OK
OK
  -check output:           OK
Total Score: 60/60
```

![make grade 结果](images/img_stride_4.png)

## 六、实验总结与收获

### 对操作系统的理解

**1. 实验知识点与 OS 原理的对应关系**

| 实验知识点 | 对应原理 | 实验中的体现 |
| --- | --- | --- |
| RR 与时间片 | 分时与抢占 | RR 每个时间片最多分配 5 个 tick。耗尽时设置 `need_resched`，从用户态陷入后在返回用户态前检查该标志。 |
| 调度器接口 | 机制与策略分离 | `schedule()` 负责通用流程，调度类决定如何组织队列和选择进程。 |
| Stride | 比例共享 | 选择累计 stride 最小的进程，优先级越高，每次增加的步长越小。 |
| 四种非抢占式策略 | 调度性能权衡 | FIFO 考虑到达顺序，SJF 关注作业长度，HRRN 兼顾等待时间，Priority 体现任务优先级。 |

**2. 本实验未覆盖的 OS 原理**

- **多处理器调度**：本实验使用单核运行队列。多核环境还要处理跨核同步、进程迁移和负载均衡。
- **动态优先级与多级反馈队列**：当前 RR 使用固定的最大时间片。多级反馈队列可根据进程的运行行为调整队列等级和时间片长度。

### AI 协作开发的经验

编写提示词前需要确认接口的调用顺序。例如，`pick_next()` 只选择进程，随后由 `schedule()` 调用 `dequeue()`，明确分工可以避免重复出队。验证时还要对照理论与实测数据。Stride 通过了评分脚本，但计算量比例仍有偏差，说明功能检查和性能验证需要分别进行。

