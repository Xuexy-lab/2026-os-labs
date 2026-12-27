/* Host regression test using the real scheduler and kernel structures:
 * gcc -std=gnu99 -O2 -D__riscv_xlen=64 -Ilibs -Ikern/process \
 *   -Ikern/trap -Ikern/mm -Ikern/debug -Ikern/driver -Ikern/schedule \
 *   tools/test_sched_policies.c kern/schedule/default_sched.c -o /tmp/test_sched
 * /tmp/test_sched
 */
#include <default_sched.h>
#include <proc.h>
#include <clock.h>
#include <assert.h>

volatile size_t ticks;
extern int printf(const char *, ...);
extern void abort(void) __attribute__((noreturn));

void __panic(const char *file, int line, const char *fmt, ...)
{
    printf("scheduler assertion failed at %s:%d\n", file, line);
    abort();
}

static void check_policy(struct sched_class *sc)
{
    struct run_queue rq;
    struct proc_struct a = {0}, b = {0};
    list_init(&a.run_link);
    list_init(&b.run_link);
    sc->init(&rq);
    assert(sc->pick_next(&rq) == NULL && rq.proc_num == 0);
    ticks = 10;
    a.estimated_burst = b.estimated_burst = 2;
    a.lab6_priority = b.lab6_priority = 3;
    sc->enqueue(&rq, &a);
    sc->enqueue(&rq, &b);
    assert(a.rq == &rq && b.rq == &rq && rq.proc_num == 2);
    ticks = 20;
    assert(sc->pick_next(&rq) == &a); // FIFO tie
    assert(sc->pick_next(&rq) == &a && rq.proc_num == 2); // no dequeue
    if (sc == &hrrn_sched_class)
    {
        assert(a.enqueue_time == 10 && b.enqueue_time == 10);
        b.estimated_burst = 1;
        assert(sc->pick_next(&rq) == &b);
        // A long job with sufficient waiting beats a short, newer job.
        a.estimated_burst = 10;
        a.enqueue_time = 0;
        b.enqueue_time = 19;
        assert(sc->pick_next(&rq) == &a);
        // Equal W/S despite different waits and service times.
        a.enqueue_time = 10;
        assert(sc->pick_next(&rq) == &a);
        b.estimated_burst = 0; // same semantics as setter: zero becomes one
        assert(sc->pick_next(&rq) == &a);
        // Products exceed 64 bits; addition W+S would also wrap.
        ticks = (size_t)-1;
        a.enqueue_time = b.enqueue_time = 0;
        a.estimated_burst = (uint32_t)-1;
        b.estimated_burst = (uint32_t)-2;
        assert(sc->pick_next(&rq) == &b);
        ticks = 3;
        a.enqueue_time = (size_t)-2; // elapsed = 6 across wrap
        b.enqueue_time = 0;
        a.estimated_burst = b.estimated_burst = 1;
        assert(sc->pick_next(&rq) == &a);
    }
    if (sc == &priority_sched_class)
    {
        b.lab6_priority = (uint32_t)-1;
        assert(sc->pick_next(&rq) == &b);
        ticks = (size_t)-1;
        assert(sc->pick_next(&rq) == &b); // no aging
    }
    for (int pending = 0; pending <= 1; pending++)
    {
        a.need_resched = pending;
        a.time_slice = 1;
        for (int i = 0; i < 100; i++)
            sc->proc_tick(&rq, &a);
        assert(a.need_resched == pending && a.time_slice == 1);
    }
    sc->dequeue(&rq, &a);
    assert(a.rq == NULL && list_empty(&a.run_link) && rq.proc_num == 1);
    ticks = 42;
    sc->enqueue(&rq, &a);
    if (sc == &hrrn_sched_class)
        assert(a.enqueue_time == 42);
    sc->dequeue(&rq, &b);
    sc->dequeue(&rq, &a);
    assert(sc->pick_next(&rq) == NULL && rq.proc_num == 0);
}

int main(void)
{
    check_policy(&hrrn_sched_class);
    check_policy(&priority_sched_class);
    check_policy(&fifo_sched_class);
    check_policy(&sjf_sched_class);
    printf("scheduler policy tests: PASS\n");
    return 0;
}
