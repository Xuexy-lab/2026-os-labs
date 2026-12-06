#include <pmm.h>
#include <list.h>
#include <string.h>
#include <default_pmm.h>

//lab2 请补充你在lab2中的代码
// Migrate existing Lab2 first-fit allocator; keep Lab5 checks unchanged.
free_area_t free_area;

#define free_list (free_area.free_list)
#define nr_free (free_area.nr_free)

//首先理解几个关键的变量，链表、字段、宏
//free_list 是一个双向链表头，所有空闲页块都挂在这条链上。
//每个空闲页块的第一个页（叫它“头页”）会通过 page_link 挂进链表。
//nr_free 记录当前系统里总共有多少个空闲页。

//struct page里的两个关键属性
//property：如果这个页是某个空闲块的头页，property 就表示这个块有多少页；普通页的 property 是 0。
//flags：里面的 PG_property 位用来标记“这个页是不是空闲块的头页”。


//SetPageProperty(p) / ClearPageProperty(p)：设置/清除“头页”标记。
//PageProperty(p)：判断这个页是不是空闲块的头页。
//page link是一个节点，封装在数据里，既有前指针，又有后指针，用来把页挂进双向链表


//刚开机，没有进行任何分配：空闲链表清空，空闲页数归零
static void
default_init(void) {
    list_init(&free_list);
    nr_free = 0;
}

//把内存加入空闲链表free list
//逐个页清零，同时把清空完的块（n个页）挂在free list上（通过头页的节点来挂）
static void
default_init_memmap(struct Page *base, size_t n) {
    assert(n > 0);
    struct Page *p = base;
    //---n个页逐个页清零---
    for (; p != base + n; p ++) {
        assert(PageReserved(p)); //断言是保留页（特殊的权限，保护不被随意修改），防止已经被伙伴系统接管
        p->flags = p->property = 0;//清零页的标志位集合，首页状态
        set_page_ref(p, 0);//引用请空
    }
    //---设置头页---
    base->property = n;
    SetPageProperty(base);//宏定义（预处理就展开），设置flags里有PG_property，让property字段有意义
    nr_free += n;
    //把base->page_link（空闲头页内部的链表节点）挂到free list上，同时保证地址从小到大排列
    if (list_empty(&free_list)) {
        list_add(&free_list, &(base->page_link));
    } else {
        list_entry_t* le = &free_list;
        while ((le = list_next(le)) != &free_list) {
            struct Page* page = le2page(le, page_link);
            if (base < page) {
                list_add_before(le, &(base->page_link));
                break;
            } else if (list_next(le) == &free_list) { //如果都没有比base大的，就放在最后
                list_add(le, &(base->page_link));
                break; // Do not visit/reinsert the node just added at the tail.
            }
        }
    }
}

//First-Fit分配：遍历的时候找第一个能用的，不用选最好的（eg最小适配的块），返回空闲块的头页指针
static struct Page *
default_alloc_pages(size_t n) {
    //排除不可能情况：要的页数大于空闲页数
    assert(n > 0);
    if (n > nr_free) {
        return NULL;
    }
    struct Page *page = NULL;
    list_entry_t *le = &free_list;//使用le遍历所有free list

    //遍历寻找第一个能提供size=n的空闲块，然后返回头页给page，用于最后返回
    while ((le = list_next(le)) != &free_list) {
        struct Page *p = le2page(le, page_link);//把头页的结点转成页指针
        if (p->property >= n) {
            page = p;
            break;
        }
    }
    //如果找到了，把剩下的页重新注册成空闲块，清除被分配出去的页的空闲块标记
    if (page != NULL) {//找前一个指针，方便重新连接
        list_entry_t* prev = list_prev(&(page->page_link));//通过page link找到前一个指针（因为page link本身是一个节点，里面有*next *prev）
        list_del(&(page->page_link));//摘下当前节点
        //如果块还有剩下的页，就重新注册一个空闲块
        if (page->property > n) {
            struct Page *p = page + n;
            p->property = page->property - n;
            SetPageProperty(p);
            list_add(prev, &(p->page_link));
        }
        nr_free -= n;
        ClearPageProperty(page);
    }
    return page;
}

//回收 + 合并
static void
default_free_pages(struct Page *base, size_t n) {
    //断言检查、设置头页、增加空闲页的数量
    assert(n > 0);
    struct Page *p = base;
    for (; p != base + n; p ++) {
        assert(!PageReserved(p) && !PageProperty(p));
        p->flags = 0;
        set_page_ref(p, 0);
    }
    base->property = n;
    SetPageProperty(base);
    nr_free += n;

    //按照地址顺序，头页插入空闲链表free list（同之前）
    if (list_empty(&free_list)) {
        list_add(&free_list, &(base->page_link));
    } else {
        list_entry_t* le = &free_list;
        while ((le = list_next(le)) != &free_list) {
            struct Page* page = le2page(le, page_link);
            if (base < page) {
                list_add_before(le, &(base->page_link));
                break;
            } else if (list_next(le) == &free_list) {
                list_add(le, &(base->page_link));
                break; // Preserve the new tail's backward link.
            }
        }
    }

    //如果前面块刚好接着base，向前合并
    list_entry_t* le = list_prev(&(base->page_link));
    if (le != &free_list) {//free list是哨兵节点
        p = le2page(le, page_link);
        if (p + p->property == base) {
            p->property += base->property;
            ClearPageProperty(base);
            list_del(&(base->page_link));
            base = p;
        }
    }

    //如果base刚好接着后面块，向后合并
    le = list_next(&(base->page_link));
    if (le != &free_list) {//同理判断，因为使用循环链表，因为不用额外判断空和边界，使得代码更简洁
        p = le2page(le, page_link);
        if (base + base->property == p) {
            base->property += p->property;
            ClearPageProperty(p);
            list_del(&(p->page_link));
        }
    }
}

//返回全局变量nr_free（number of free pages
static size_t
default_nr_free_pages(void) {
    return nr_free;
}

//基础正确性测试


static void
basic_check(void)
{
    struct Page *p0, *p1, *p2;
    p0 = p1 = p2 = NULL;
    assert((p0 = alloc_page()) != NULL);
    assert((p1 = alloc_page()) != NULL);
    assert((p2 = alloc_page()) != NULL);

    assert(p0 != p1 && p0 != p2 && p1 != p2);
    assert(page_ref(p0) == 0 && page_ref(p1) == 0 && page_ref(p2) == 0);

    assert(page2pa(p0) < npage * PGSIZE);
    assert(page2pa(p1) < npage * PGSIZE);
    assert(page2pa(p2) < npage * PGSIZE);

    list_entry_t free_list_store = free_list;
    list_init(&free_list);
    assert(list_empty(&free_list));

    unsigned int nr_free_store = nr_free;
    nr_free = 0;

    assert(alloc_page() == NULL);

    free_page(p0);
    free_page(p1);
    free_page(p2);
    assert(nr_free == 3);

    assert((p0 = alloc_page()) != NULL);
    assert((p1 = alloc_page()) != NULL);
    assert((p2 = alloc_page()) != NULL);

    assert(alloc_page() == NULL);

    free_page(p0);
    assert(!list_empty(&free_list));

    struct Page *p;
    assert((p = alloc_page()) == p0);
    assert(alloc_page() == NULL);

    assert(nr_free == 0);
    free_list = free_list_store;
    nr_free = nr_free_store;

    free_page(p);
    free_page(p1);
    free_page(p2);
}

// below code is used to check the first fit allocation algorithm (your EXERCISE 1)
// NOTICE: You SHOULD NOT CHANGE basic_check, default_check functions!
static void
default_check(void)
{
    int count = 0, total = 0;
    list_entry_t *le = &free_list;
    while ((le = list_next(le)) != &free_list)
    {
        struct Page *p = le2page(le, page_link);
        assert(PageProperty(p));
        count++, total += p->property;
    }
    assert(total == nr_free_pages());

    basic_check();

    struct Page *p0 = alloc_pages(5), *p1, *p2;
    assert(p0 != NULL);
    assert(!PageProperty(p0));

    list_entry_t free_list_store = free_list;
    list_init(&free_list);
    assert(list_empty(&free_list));
    assert(alloc_page() == NULL);

    unsigned int nr_free_store = nr_free;
    nr_free = 0;

    free_pages(p0 + 2, 3);
    assert(alloc_pages(4) == NULL);
    assert(PageProperty(p0 + 2) && p0[2].property == 3);
    assert((p1 = alloc_pages(3)) != NULL);
    assert(alloc_page() == NULL);
    assert(p0 + 2 == p1);

    p2 = p0 + 1;
    free_page(p0);
    free_pages(p1, 3);
    assert(PageProperty(p0) && p0->property == 1);
    assert(PageProperty(p1) && p1->property == 3);

    assert((p0 = alloc_page()) == p2 - 1);
    free_page(p0);
    assert((p0 = alloc_pages(2)) == p2 + 1);

    free_pages(p0, 2);
    free_page(p2);

    assert((p0 = alloc_pages(5)) != NULL);
    assert(alloc_page() == NULL);

    assert(nr_free == 0);
    nr_free = nr_free_store;

    free_list = free_list_store;
    free_pages(p0, 5);

    le = &free_list;
    while ((le = list_next(le)) != &free_list)
    {
        struct Page *p = le2page(le, page_link);
        count--, total -= p->property;
    }
    assert(count == 0);
    assert(total == 0);
}


const struct pmm_manager default_pmm_manager = {
    .name = "default_pmm_manager",
    .init = default_init,
    .init_memmap = default_init_memmap,
    .alloc_pages = default_alloc_pages,
    .free_pages = default_free_pages,
    .nr_free_pages = default_nr_free_pages,
    .check = default_check,
};//一个语法，用点，使得每个值赋给哪个变量的顺序可以调换
