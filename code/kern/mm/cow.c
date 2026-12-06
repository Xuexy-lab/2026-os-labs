#include <cow.h>
#include <error.h>
#include <pmm.h>
#include <string.h>
#include <sync.h>

// Preserve all low PTE flags, including RSW, A and D, but never the PPN.
#define COW_PTE_FLAGS ((1U << PTE_PPN_SHIFT) - 1)

static bool cow_user_leaf(pte_t *ptep)
{
    return ptep != NULL && (*ptep & (PTE_V | PTE_U)) == (PTE_V | PTE_U) &&
           (*ptep & (PTE_R | PTE_X)) != 0 &&
           (!(*ptep & PTE_W) || (*ptep & PTE_R));
}

int cow_share_page(pde_t *to, pde_t *from, uintptr_t addr)
{
    addr = ROUNDDOWN(addr, PGSIZE);
    if (to == NULL || from == NULL || to == from ||
        !USER_ACCESS(addr, addr + PGSIZE))
    {
        return -E_INVAL;
    }

    // This kernel uses local interrupt exclusion, not SMP page locks.
    bool intr_flag;
    local_intr_save(intr_flag);
    int ret = -E_INVAL;
    pte_t *ptep = get_pte(from, addr, 0);
    if (!cow_user_leaf(ptep))
    {
        goto out;
    }
    uint32_t perm = *ptep & COW_PTE_FLAGS;
    if (perm & PTE_W)
    {
        perm = (perm & ~PTE_W) | PTE_COW;
    }
    // page_insert owns the reference only on success (as required by
    // pgdir_alloc_page). No manual reference increment is needed here.
    ret = page_insert(to, pte2page(*ptep), addr, perm);
    if (ret == 0 && (*ptep & PTE_W))
    {
        *ptep = (*ptep & ~PTE_W) | PTE_COW;
        tlb_invalidate(from, addr);
    }
    // Failure leaves the parent unchanged; partial target page tables are
    // reclaimed by the existing copy_mm/exit_mmap failure path.
out:
    local_intr_restore(intr_flag);
    return ret;
}

int cow_resolve(pde_t *pgdir, uintptr_t addr)
{
    addr = ROUNDDOWN(addr, PGSIZE);
    if (pgdir == NULL || !USER_ACCESS(addr, addr + PGSIZE))
    {
        return -E_INVAL;
    }

    bool intr_flag;
    local_intr_save(intr_flag);
    int ret = -E_INVAL;
    pte_t *ptep = get_pte(pgdir, addr, 0);
    if (!cow_user_leaf(ptep) || !(*ptep & PTE_COW) || !(*ptep & PTE_R))
    {
        goto out;
    }
    struct Page *page = pte2page(*ptep);
    uint32_t perm = ((*ptep & COW_PTE_FLAGS) | PTE_W) & ~PTE_COW;
    // User-page refs count mappings; the kernel direct map adds no ref.
    if (page_ref(page) == 1)
    {
        *ptep = (*ptep | PTE_W) & ~PTE_COW;
        tlb_invalidate(pgdir, addr);
        ret = 0;
        goto out;
    }
    if (page_ref(page) < 1)
    {
        goto out;
    }
    struct Page *newpage = alloc_page();
    if (newpage == NULL)
    {
        ret = -E_NO_MEM;
        goto out;
    }
    memcpy(page2kva(newpage), page2kva(page), PGSIZE);
    ret = page_insert(pgdir, newpage, addr, perm);
    if (ret != 0)
    {
        // Failed insertion has not taken ownership of the allocated page.
        free_page(newpage);
    }
out:
    local_intr_restore(intr_flag);
    return ret;
}
