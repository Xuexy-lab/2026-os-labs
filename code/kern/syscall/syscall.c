#include <unistd.h>
#include <proc.h>
#include <syscall.h>
#include <trap.h>
#include <stdio.h>
#include <pmm.h>
#include <assert.h>
#include <vmm.h>
#include <error.h>

//lab5 function1 2513447
static int sys_exit(uint64_t arg[]);
static int sys_fork(uint64_t arg[]);
static int sys_wait(uint64_t arg[]);
static int sys_exec(uint64_t arg[]);
static int sys_yield(uint64_t arg[]);
static int sys_kill(uint64_t arg[]);
static int sys_getpid(uint64_t arg[]);
static int sys_putc(uint64_t arg[]);
static int sys_pgdir(uint64_t arg[]);

static int (*syscalls[])(uint64_t arg[]) = {
    [SYS_exit]              sys_exit,
    [SYS_fork]              sys_fork,
    [SYS_wait]              sys_wait,
    [SYS_exec]              sys_exec,
    [SYS_yield]             sys_yield,
    [SYS_kill]              sys_kill,
    [SYS_getpid]            sys_getpid,
    [SYS_putc]              sys_putc,
    [SYS_pgdir]             sys_pgdir,
};

#define NUM_SYSCALLS        ((sizeof(syscalls)) / (sizeof(syscalls[0])))

//lab5 function1 2513447
/* Validate the VMA and the actual leaf mappings before a do_* dereferences
 * a user pointer. A writable COW mapping is accepted here; member B's
 * copy_to_user must resolve it with cow_handle_fault[_locked] before writing.
 * Kernel buffers are allowed only for a trap originating in a kernel thread.
 */
static bool syscall_buffer_ok(uintptr_t addr, size_t len, bool write)
{
    struct mm_struct *mm = current->mm;
    if (mm == NULL && !trap_in_kernel(current->tf))
    {
        return 0;
    }
    if (!user_mem_check(mm, addr, len, write))
    {
        return 0;
    }
    if (mm != NULL)
    {
        if (mm->pgdir == NULL)
        {
            return 0;
        }
        uintptr_t end = addr + len;
        for (uintptr_t la = ROUNDDOWN(addr, PGSIZE); la < end; la += PGSIZE)
        {
            pte_t *ptep = get_pte(mm->pgdir, la, 0);
            if (ptep == NULL || (*ptep & (PTE_V | PTE_U | PTE_R)) !=
                                (PTE_V | PTE_U | PTE_R))
            {
                return 0;
            }
            if (write && !(*ptep & (PTE_W | PTE_COW)))
            {
                return 0;
            }
        }
    }
    return 1;
}

static int sys_exit(uint64_t arg[])
{
    return do_exit((int)arg[0]);
}

static int sys_fork(uint64_t arg[])
{
    struct trapframe *tf = current->tf;
    return do_fork(0, tf->gpr.sp, tf);
}

static int sys_wait(uint64_t arg[])
{
    int pid = (int)arg[0];
    if ((int64_t)arg[0] != (int64_t)pid)
    {
        return -E_INVAL;
    }
    int *code_store = (int *)(uintptr_t)arg[1];
    if (code_store != NULL &&
        !syscall_buffer_ok((uintptr_t)code_store, sizeof(*code_store), 1))
    {
        return -E_INVAL;
    }
    return do_wait(pid, code_store);
}

static int sys_exec(uint64_t arg[])
{
    const char *name = (const char *)(uintptr_t)arg[0];
    size_t len = (size_t)arg[1];
    unsigned char *binary = (unsigned char *)(uintptr_t)arg[2];
    size_t size = (size_t)arg[3];
    if ((name != NULL && len != 0 &&
         !syscall_buffer_ok((uintptr_t)name, len, 0)) ||
        size == 0 || !syscall_buffer_ok((uintptr_t)binary, size, 0))
    {
        return -E_INVAL;
    }
    return do_execve(name, len, binary, size);
}

static int sys_yield(uint64_t arg[])
{
    return do_yield();
}

static int sys_kill(uint64_t arg[])
{
    int pid = (int)arg[0];
    if ((int64_t)arg[0] != (int64_t)pid)
    {
        return -E_INVAL;
    }
    return do_kill(pid);
}

static int sys_getpid(uint64_t arg[])
{
    return current->pid;
}

static int sys_putc(uint64_t arg[])
{
    cputchar((int)arg[0]);
    return 0;
}

static int sys_pgdir(uint64_t arg[])
{
    print_pgdir();
    return 0;
}

void syscall(void)
{
    struct trapframe *tf = current->tf;
    // Keep all 64 bits until after the bounds check: 2^32+SYS_* is invalid.
    uint64_t num = tf->gpr.a0;
    uint64_t arg[5] = {tf->gpr.a1, tf->gpr.a2, tf->gpr.a3,
                       tf->gpr.a4, tf->gpr.a5};
    int ret = -E_INVAL;
    if (num < NUM_SYSCALLS && syscalls[num] != NULL)
    {
        ret = syscalls[num](arg);
    }
    // do_execve can replace the contents of this frame. Do not restore a copy.
    tf->gpr.a0 = (intptr_t)ret;
}
