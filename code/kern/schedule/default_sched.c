#include <defs.h>
#include <list.h>
#include <proc.h>
#include <assert.h>
#include <default_sched.h>
#include <clock.h>

//lab6 function2 2513907
static void common_init(struct run_queue *rq)
{
    list_init(&rq->run_list);
    rq->proc_num = 0;
    rq->max_time_slice = MAX_TIME_SLICE;
}

static void common_enqueue(struct run_queue *rq, struct proc_struct *proc)
{
    assert(list_empty(&proc->run_link) && proc->rq == NULL);
    list_add_before(&rq->run_list, &proc->run_link);
    proc->rq = rq;
    rq->proc_num++;
}

static void common_dequeue(struct run_queue *rq, struct proc_struct *proc)
{
    assert(!list_empty(&proc->run_link) && proc->rq == rq && rq->proc_num > 0);
    list_del_init(&proc->run_link);
    proc->rq = NULL;
    rq->proc_num--;
}

static void RR_enqueue(struct run_queue *rq, struct proc_struct *proc)
{
    common_enqueue(rq, proc);
    if (proc->time_slice <= 0 || proc->time_slice > rq->max_time_slice)
    {
        proc->time_slice = rq->max_time_slice;
    }
}

static struct proc_struct *RR_pick_next(struct run_queue *rq)
{
    list_entry_t *le = list_next(&rq->run_list);
    return le == &rq->run_list ? NULL : le2proc(le, run_link);
}

static void RR_proc_tick(struct run_queue *rq, struct proc_struct *proc)
{
    if (proc->time_slice > 0)
    {
        proc->time_slice--;
    }
    if (proc->time_slice == 0)
    {
        proc->need_resched = 1;
    }
}

struct sched_class default_sched_class = {
    .name = "RR_scheduler",
    .init = common_init,
    .enqueue = RR_enqueue,
    .dequeue = common_dequeue,
    .pick_next = RR_pick_next,
    .proc_tick = RR_proc_tick,
};

static struct proc_struct *SJF_pick_next(struct run_queue *rq)
{
    struct proc_struct *best = NULL;
    list_entry_t *le;
    for (le = list_next(&rq->run_list); le != &rq->run_list; le = list_next(le))
    {
        struct proc_struct *proc = le2proc(le, run_link);
        // Strict comparison preserves FIFO order for equal estimates.
        if (best == NULL || proc->estimated_burst < best->estimated_burst)
        {
            best = proc;
        }
    }
    return best;
}

static void nonpreemptive_proc_tick(struct run_queue *rq, struct proc_struct *proc)
{
    // Preserve both time_slice and any pending voluntary reschedule request.
    (void)rq;
    (void)proc;
}

static void HRRN_enqueue(struct run_queue *rq, struct proc_struct *proc)
{
    proc->enqueue_time = ticks;
    common_enqueue(rq, proc);
}

static struct proc_struct *HRRN_pick_next(struct run_queue *rq)
{
    struct proc_struct *best = NULL;
    const size_t now = ticks;
    size_t best_wait = 0;
    uint32_t best_burst = 1;
    list_entry_t *le;
    for (le = list_next(&rq->run_list); le != &rq->run_list; le = list_next(le))
    {
        struct proc_struct *proc = le2proc(le, run_link);
        // Unsigned subtraction also handles a single clock wraparound.
        size_t wait = now - proc->enqueue_time;
        uint32_t burst = proc->estimated_burst == 0 ? 1 : proc->estimated_burst;
        // R = 1 + W/S: compare W/S without adding W+S or dividing.
        // RV64 wait (64 bits) * burst (32 bits) fits exactly in 128 bits.
        // Strict comparison keeps the oldest queue entry on equal ratios.
        if (best == NULL || (unsigned __int128)wait * best_burst >
                            (unsigned __int128)best_wait * burst)
        {
            best = proc;
            best_wait = wait;
            best_burst = burst;
        }
    }
    return best;
}

static struct proc_struct *Priority_pick_next(struct run_queue *rq)
{
    struct proc_struct *best = NULL;
    list_entry_t *le;
    for (le = list_next(&rq->run_list); le != &rq->run_list; le = list_next(le))
    {
        struct proc_struct *proc = le2proc(le, run_link);
        if (best == NULL || proc->lab6_priority > best->lab6_priority)
        {
            best = proc;
        }
    }
    return best;
}

struct sched_class fifo_sched_class = {
    .name = "FIFO_scheduler",
    .init = common_init,
    .enqueue = common_enqueue,
    .dequeue = common_dequeue,
    .pick_next = RR_pick_next,
    .proc_tick = nonpreemptive_proc_tick,
};

struct sched_class sjf_sched_class = {
    .name = "SJF_scheduler",
    .init = common_init,
    .enqueue = common_enqueue,
    .dequeue = common_dequeue,
    .pick_next = SJF_pick_next,
    .proc_tick = nonpreemptive_proc_tick,
};

struct sched_class hrrn_sched_class = {
    .name = "HRRN_scheduler",
    .init = common_init,
    .enqueue = HRRN_enqueue,
    .dequeue = common_dequeue,
    .pick_next = HRRN_pick_next,
    .proc_tick = nonpreemptive_proc_tick,
};

struct sched_class priority_sched_class = {
    .name = "Priority_scheduler",
    .init = common_init,
    .enqueue = common_enqueue,
    .dequeue = common_dequeue,
    .pick_next = Priority_pick_next,
    .proc_tick = nonpreemptive_proc_tick,
};
