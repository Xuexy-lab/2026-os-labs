#ifndef __KERN_MM_KMALLOC_H__
#define __KERN_MM_KMALLOC_H__

#include <defs.h>

#define KMALLOC_MAX_ORDER 10

void kmalloc_init(void);

void *kmalloc(size_t n);
void kfree(void *objp);

size_t kallocated(void);

// Free bytes retained by the small-block heap, excluding its static sentinel.
size_t kmalloc_free_bytes(void);

#endif /* !__KERN_MM_KMALLOC_H__ */
