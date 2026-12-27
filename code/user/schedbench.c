#include <ulib.h>
#include <stdio.h>

#define N 5
#define WORK_UNIT 1000000U

// 固定计算量
void workload(uint32_t burst)
{
    volatile uint32_t sum = 0;

    for (uint32_t i = 0; i < burst * WORK_UNIT; i++)
    {
        sum += i;
    }
}

int main(void)
{
    const uint32_t bursts[N] = {20, 3, 5, 2, 10};
    const uint32_t priorities[N] = {1, 2, 4, 3, 5};

    int pids[N];
    int status;

    unsigned int arrival;
    unsigned int start;
    unsigned int finish;

    unsigned int begin = gettime_msec();

    unsigned int total_turnaround = 0;
    unsigned int total_response = 0;

    for (int i = 0; i < N; i++)
    {
        lab6_set_estimated_burst(bursts[i]);
        lab6_setpriority(priorities[i]);

        arrival = gettime_msec();

        pids[i] = fork();
        assert(pids[i] >= 0);

        if (pids[i] == 0)
        {
            start = gettime_msec();

            workload(bursts[i]);

            finish = gettime_msec();

            unsigned int turnaround = finish - arrival;
            unsigned int response = start - arrival;

            cprintf(
                "P%d burst=%d priority=%d "
                "turnaround=%dms response=%dms\n",
                i, bursts[i], priorities[i],
                turnaround, response
            );

            // 分别使用两个16位字段传递统计结果
            assert(turnaround <= 65535);
            assert(response <= 65535);

            exit((int)((turnaround << 16) | response));
        }
    }

    lab6_setpriority(1);

    // 回收子进程并汇总统计数据
    for (int i = 0; i < N; i++)
    {
        assert(waitpid(pids[i], &status) == 0);

        unsigned int result = (unsigned int)status;

        total_turnaround += result >> 16;
        total_response += result & 0xFFFF;
    }

    unsigned int elapsed = gettime_msec() - begin;

    cprintf("\n========== Result ==========\n");
    cprintf("Average turnaround: %d ms\n",
            total_turnaround / N);
    cprintf("Average response:   %d ms\n",
            total_response / N);
    cprintf("Total elapsed:      %d ms\n", elapsed);
    cprintf("schedbench: PASS\n");

    return 0;
}