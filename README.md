# Lab5 — 用户程序

## 实验内容

基于 RISC-V uCore，实现用户程序的装载、执行和进程管理：

- 系统调用：用户库通过 `ecall` 进入内核，由异常处理与系统调用表分发服务，再返回用户态。
- 首个用户进程：装载内嵌 ELF，建立用户地址空间、用户栈和 trapframe，通过异常返回进入 U 态。
- 进程生命周期：完成 `fork`、`exec`、`exit`、`wait`，以及 `yield`、`kill`，衔接调度、父子关系与资源回收。
- 写时复制：通过 `FORK_COW` 开关选择逐页复制或 COW，结合共享映射、引用计数和写缺页处理维护进程隔离。
- 双 GDB 调试：结合客体内核与宿主 QEMU，分析系统调用、异常返回和 TCG 执行路径。

## 主要流程

```text
init_main → user_main → kernel_execve → do_execve → load_icode
    → 建立用户页表、栈和 trapframe → sret → 用户程序
    → ecall → exception_handler → syscall → 对应进程服务

fork → do_fork → copy_mm → dup_mmap → copy_range
    ├─ FORK_COW=0：分配并复制物理页
    └─ FORK_COW=1：共享物理页 → 写缺页 → cow_resolve

exit → 释放用户地址空间、记录退出状态、唤醒父进程
    → wait → 回收内核栈和 PCB
```

## 运行与调试

需要 GNU Make、RISC-V 交叉编译工具链及 `qemu-system-riscv64`；评分脚本还使用 Python 3、Shell 等工具。在 `code/` 目录执行：

```bash
make                         # 编译，默认 FORK_COW=0
make qemu                    # QEMU 运行
make qemu FORK_COW=1          # 启用 COW
make build-forktest FORK_COW=1
make qemu FORK_COW=1          # 运行选定的用户程序
make debug                   # QEMU 等待 GDB 连接
make gdb                     # 另一终端连接 localhost:1234
make grade                   # 按工程脚本评分
```

`GCCPREFIX` 默认是 `riscv64-unknown-elf-`，`QEMU` 默认是 `qemu-system-riscv64`，可在 make 命令中覆盖。`make gdb` 目标直接调用 `riscv64-unknown-elf-gdb`，需确保该命令在 PATH 中；也可手动启动调试器，加载 `bin/kernel` 并连接 `localhost:1234`。退出 QEMU 时先按 `Ctrl+A`，再按 `X`。

报告记录了 QEMU 测试、COW 验证和双 GDB 调试过程。本次整理上传仅核验文件、资源引用与远端内容，未重新执行编译、QEMU 或评分。

## 项目目录

一个 `labN` 分支对应一次实验。本分支文件分布如下：

```text
README.md
code/
├── kern/                 # 进程、调度、异常、系统调用与内存管理
├── libs/                 # 公共库和 RISC-V 定义
├── user/                 # 用户程序、用户库与系统调用封装
├── tools/                # 链接、调试与评分脚本
├── bin/                  # 本次提供的内核和镜像
├── obj/                  # 本次提供的目标文件与反汇编等构建产物
├── Makefile
├── CMakeLists.txt
└── README.md             # 工程自带的普通 fork / COW 说明
report/
├── report.md             # 完整实验报告
├── prompt.md             # 独立文件与报告内提示词的汇总
├── prompt/               # 四份独立分模块提示词
└── images/               # 报告内全部图片及另附测试截图
    ├── gdb/
    ├── test/
    ├── qemu1.jpg
    ├── qemu2.jpg
    └── qemu_cow.png
```

## 报告与提示词

- [完整实验报告](report/report.md)
- [提示词汇总](report/prompt.md)
- [独立分模块提示词](report/prompt/)
- [报告图片与测试截图](report/images/)
- [工程自带的 COW 说明](code/README.md)
