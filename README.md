# Lab6 — 进程调度

## 实验内容

基于 RISC-V uCore，搭建统一的调度框架，实现并比较六种进程调度算法。

- **调度框架**：通过 `sched_class` 统一运行队列初始化、入队、出队、进程选择和时钟节拍处理。
- **时间片轮转（RR）**：用双向循环链表维护就绪队列，时间片耗尽后请求重新调度。
- **比例共享（Stride）**：用斜堆选择累计 stride 最小的进程，根据优先级计算步长。
- **扩展调度算法**：实现 FIFO、SJF、HRRN 和静态优先级调度，共用队列管理和非抢占式时钟处理逻辑。
- **性能测试**：使用 `schedbench` 在相同工作负载下比较平均周转时间、平均响应时间和总耗时。

## 主要流程

```text
进程唤醒 → wakeup_proc → 标记为可运行 → 非当前进程入队

用户态时钟中断 → interrupt_handler → sched_class_proc_tick
    → RR 或 Stride 时间片耗尽 → 设置 need_resched
    → 返回用户态前检查标志 → schedule

schedule → 仍可运行的普通进程重新入队 → pick_next
    ├─ 选中进程 → dequeue
    └─ 队列为空 → 选择 idleproc
    → 若选中进程与当前进程不同，调用 proc_run 切换上下文
```

## 运行与调试

需要 GNU Make、RISC-V 交叉编译工具链和 `qemu-system-riscv64`。在 `code/` 目录执行，切换算法或测试程序前先运行 `make clean`。

```bash
make clean && make                   # 编译，默认使用 RR
make qemu                            # QEMU 运行
make clean && make RR build-schedtest && make RR qemu
make clean && make STRIDE build-priority && make STRIDE qemu
make clean && make HRRN build-schedbench && make HRRN qemu
make clean && make grade             # 按工程脚本评分
make clean && make debug             # QEMU 等待 GDB 连接
make gdb                             # 另一终端连接 localhost:1234
```

对比性能时，将示例中的两处 `HRRN` 同时替换为 `RR`、`FIFO`、`SJF`、`PRIORITY` 或 `STRIDE`。

`GCCPREFIX` 默认为 `riscv64-unknown-elf-`，`QEMU` 默认为 `qemu-system-riscv64`，均可在 make 命令中覆盖。`make gdb` 直接调用 `riscv64-unknown-elf-gdb`。退出 QEMU 时先按 `Ctrl+A`，再按 `X`。

报告记录的评分为 60/60。Stride 实测比例与理论值的差异见报告第 5.2 节，六种算法的性能对比见第 5.3 节。

## 项目目录

一个 `labN` 分支对应一次实验。本分支文件分布如下。

```text
README.md
code/
├── kern/                 # 内核实现，调度框架及算法位于 schedule/
├── libs/                 # 公共库、链表和斜堆
├── user/                 # 用户库及 schedtest、priority、schedbench 测试程序
├── tools/                # 链接、调试与评分脚本
├── bin/                  # 内核和镜像
├── obj/                  # 目标文件、反汇编等构建产物
├── Makefile
├── CMakeLists.txt
└── stride.log            # Stride 运行日志
report/
├── report.md             # 完整实验报告
├── prompt.md             # 分模块提示词及性能测试提示词汇总
├── prompt/               # 四份独立提示词
└── images/               # 实验报告配图
```

## 报告与提示词

- [完整实验报告](report/report.md)
- [提示词汇总](report/prompt.md)
- [独立分模块提示词](report/prompt/)
- [测试截图](report/images/)
