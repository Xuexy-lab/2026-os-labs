# Lab6 — uCore 进程调度

每次实验对应一个分支。本分支包含 [Lab6 工程](code/)、[实验报告](report/report.md)、[提示词汇总](report/prompt.md)、[分模块提示词](report/prompt/)和[测试截图](report/images/)。

## 实验内容

- 将进程唤醒、时钟中断和上下文切换接入统一的调度框架。
- 用双向循环链表实现 RR 时间片轮转，用斜堆实现 Stride 比例共享调度。
- 扩展 FIFO、SJF、HRRN 和静态优先级调度，用相同工作负载比较平均周转时间、平均响应时间和总耗时。

## 调度流程

时钟中断触发调度类的 `proc_tick()`。RR 和 Stride 在时间片耗尽时设置 `need_resched`。返回用户态前，内核检查该标志并按需调用 `schedule()`。调度器将仍可运行的普通进程重新入队，选择下一进程并将其出队，必要时切换上下文。

## 运行与调试

在 Linux 或 WSL 中准备 RISC-V 交叉工具链和 QEMU。默认工具链前缀为 `riscv64-unknown-elf-`，可用 `GCCPREFIX` 覆盖。切换算法或测试程序前先清理已有构建产物。

```bash
cd code
make clean && make RR build-schedtest && make RR qemu
make clean && make STRIDE build-priority && make STRIDE qemu
make clean && make HRRN build-schedbench && make HRRN qemu
make clean && make grade
make clean && make debug
```

对比性能时，将示例中的两处 `HRRN` 同时替换为 `RR`、`FIFO`、`SJF`、`PRIORITY` 或 `STRIDE`。未指定算法时默认使用 RR。报告记录的评分为 60/60，Stride 实测比例与理论值的差异见报告第 5.2 节。

## 项目目录

- [code/kern/schedule/](code/kern/schedule/) 包含调度框架和各算法实现。
- [code/user/](code/user/) 包含 schedtest、priority 和 schedbench 测试程序。
- [code/tools/](code/tools/) 包含评分脚本和调度器测试。
- [code/Makefile](code/Makefile) 定义算法选择、构建和运行目标。
- [report/](report/) 收录报告、提示词和配图。
