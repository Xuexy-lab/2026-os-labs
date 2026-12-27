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
