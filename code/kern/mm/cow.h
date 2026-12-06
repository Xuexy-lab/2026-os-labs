#ifndef __KERN_MM_COW_H__
#define __KERN_MM_COW_H__

#include <defs.h>
#include <memlayout.h>

// Caller holds the source mm lock; the destination is private during fork.
int cow_share_page(pde_t *to, pde_t *from, uintptr_t addr);

// Caller holds the mm lock and has checked that the VMA allows writing.
int cow_resolve(pde_t *pgdir, uintptr_t addr);

#endif /* !__KERN_MM_COW_H__ */
