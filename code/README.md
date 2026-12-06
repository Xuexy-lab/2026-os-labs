# Lab5 普通 fork 与 COW

本项目通过编译开关保留两种普通 fork 实现，默认逐页复制。
COW 模式下，父子进程拥有独立页表，共享用户物理页；读取不复制，写入时才拆分。
两种模式共用进程管理、调度、系统调用、exec 和 exit，`CLONE_VM` 仍直接共享整个地址空间。

## COW 接口

核心接口声明于 `kern/mm/cow.h`，实现在 `kern/mm/cow.c`，成功返回 `0`，失败返回负错误码。

| 接口 | 功能 |
| --- | --- |
| `cow_share_page(to, from, addr)` | 为子页表建立共享映射。原本可写的父子映射清除 `PTE_W`、设置 `PTE_COW`；已有 COW 标记继续保留，真正只读页不增加 COW 标记。 |
| `cow_resolve(pgdir, addr)` | 处理 COW 写入。原页独占时直接恢复写权限；仍共享时分配新页并复制整页内容，替换写入方映射。 |

调用者须持有对应地址空间锁；调用 `cow_resolve()` 前还须确认 VMA 允许写入。
两者内部通过关闭本地中断保护页表和引用计数更新，适用于当前单核内核。

`PTE_COW` 定义在 `kern/mm/mmu.h`，值为 `0x100`，使用 RISC-V PTE 的软件保留位。
权限更新保留其他低位标志；映射引用计数复用 `page_insert()`，权限改变后刷新 TLB。
共享页在最后一个映射引用释放后，沿现有解除映射路径回收。

## 接入的函数与构建配置

| 位置 | 函数或配置 | 作用 |
| --- | --- | --- |
| `kern/mm/pmm.c` | `copy_range()` | 根据 `FORK_COW` 选择立即分配复制，或调用 `cow_share_page()`；保留 `share` 参数的显式共享分支。 |
| `kern/mm/vmm.c` | `cow_handle_fault_locked()` | 检查地址、VMA 写权限及栈保护区，再调用 `cow_resolve()`。 |
| `kern/mm/vmm.c` | `cow_handle_fault()` | 获取、释放地址空间锁，调用上述带锁处理函数。 |
| `kern/mm/vmm.c` | `copy_to_user()` | 校验目标页并先解决 COW，再执行内核到用户的复制，支持 wait 状态写回等操作。 |
| `kern/trap/trap.c` | `exception_handler()` | 现有用户态写页面异常分支接入 COW；故障地址来自 `tf->tval`，成功后不推进 `epc`，重试原写指令；非法访问继续退出进程。 |
| `Makefile` | `FORK_COW`、构建依赖 | 传递编译宏；开关变化时重新编译 `pmm.o`。现有源文件扫描会自动编译 `cow.c`。 |

`proc.c` 的 `do_fork()`、`copy_mm()`、`do_exit()` 及 `vmm.c` 的 `dup_mmap()` 直接复用，
不重复实现进程创建与回收。VMA 的 `VM_WRITE` 保留，COW 只临时限制页表写权限。
当前工程未启用换页，不包含共享页换出支持或 Dirty COW 漏洞模拟。

## 基本调用链

fork：

```text
sys_fork → do_fork → copy_mm → dup_mmap → copy_range
  FORK_COW=0：alloc_page → memcpy → page_insert
  FORK_COW=1：cow_share_page → page_insert（共享物理页）
```

用户写入共享页：

```text
写页面异常 → exception_handler → cow_handle_fault
  → cow_handle_fault_locked → cow_resolve
  → 恢复写权限或复制并替换映射 → 返回并重试原写指令
```

内核写用户缓冲区：

```text
do_wait 等调用者 → copy_to_user → 检查映射并按需 cow_resolve → memcpy
```

## 切换模式并运行

在项目根目录执行，需要 RISC-V 交叉编译工具链和 `qemu-system-riscv64`。

```bash
make qemu                 # 默认普通模式，fork 时逐页复制
make qemu FORK_COW=0      # 显式选择普通模式
make qemu FORK_COW=1      # 选择 COW 模式
```

切换开关无需 `make clean`。开关只影响本次构建，未指定时采用 Makefile 中的默认值 `0`。
如需选择用户程序，构建和启动时使用相同开关：

```bash
make build-forktest FORK_COW=1
make qemu FORK_COW=1
```

退出 QEMU：先按 `Ctrl+A`，松开后按 `X`。
