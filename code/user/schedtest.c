#include <ulib.h>
#include <stdio.h>

int main(void)
{
    const uint32_t bursts[] = {3, 1, 1, 2};
    const uint32_t priorities[] = {1, 3, 3, 2};
    int pids[4];
    for (int i = 0; i < 4; i++)
    {
        lab6_set_estimated_burst(bursts[i] * 8);
        lab6_setpriority(priorities[i]);
        pids[i] = fork();
        assert(pids[i] >= 0);
        if (pids[i] == 0)
        {
            cprintf("schedtest: start %d burst %d priority %d\n",
                    i, bursts[i] * 8, priorities[i]);
            // Every job spans multiple RR quanta, without voluntarily yielding.
            unsigned int start = gettime_msec();
            while (gettime_msec() - start < bursts[i] * 80)
                ;
            cprintf("schedtest: end %d\n", i);
            yield();
            cprintf("schedtest: resumed %d\n", i);
            return 0;
        }
    }
    lab6_set_estimated_burst(10);
    lab6_setpriority(1);
    for (int i = 0; i < 4; i++)
    {
        int status = -1;
        assert(waitpid(pids[i], &status) == 0 && status == 0);
    }
    cprintf("schedtest: PASS\n");
    return 0;
}
