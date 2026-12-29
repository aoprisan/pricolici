# A real server

The simulator's experiment with a real HTTP server: real sockets, threads, clocks and scheduling. Every number
labelled "simulator" is the simulator's answer for the same arrivals and the same work. The plan, the claims
and their limits were committed before these runs, and are in [DESIGN.md](DESIGN.md#a-real-server).

900 requests/s for 30 s: 10 s healthy, 10 s in trouble, 10 s healthy again. Seeds 911 to 920. The limiter is
that of commit `e9636f7`, where Degraded lasted at least 5 s. The counts of every run are in
[real/runs.txt](real/runs.txt). `just real` runs it all again, and gives other numbers each time.

Requests sent over 5 ms late or never answered: 62 of 2164464. The runs count.

## The four claims

| Claim | Where | Measured | |
|---|---|---|---|
| 1. Modes protect Critical during trouble | Slower, Fixed 20 | 33.8 points more, on 10 of 10 seeds | holds |
| 1. Modes protect Critical during trouble | Slower, Gradient | 29.2 points more, on 10 of 10 seeds | holds |
| 1. Modes protect Critical during trouble | Fewer, Fixed 20 | 56.7 points more, on 10 of 10 seeds | holds |
| 1. Modes protect Critical during trouble | Fewer, Gradient | 47.0 points more, on 10 of 10 seeds | holds |
| 2. Modes cost good answers overall | Slower, Fixed 20 | 6.7 points fewer, on 10 of 10 seeds | holds |
| 2. Modes cost good answers overall | Fewer, Fixed 20 | 5.9 points fewer, on 10 of 10 seeds | holds |
| 3. Modes cost a healthy service little | Before trouble, Gradient | 0.1 points fewer | holds |
| 4. The simulator is close | Good answers, 24 numbers | at most 3.1 points apart | holds |
| 4. The simulator is close | Critical during trouble, 8 numbers | at most 0.9 points apart | holds |

## Service time triples

| Limiter | | Good, % | before | during | after | Critical good, during | lowest and highest seed |
|---|---|---|---|---|---|---|---|
| Fixed 20 | server | 68.7 | 96.2 | 24.2 | 85.9 | 76.3 | 48.5 to 93.7 |
| | simulator | 70.1 | 96.5 | 24.9 | 89.0 | 76.8 | 51.6 to 94.0 |
| Fixed 20, no modes | server | 75.4 | 96.2 | 33.7 | 96.3 | 42.5 | 39.3 to 45.6 |
| | simulator | 75.5 | 96.5 | 33.5 | 96.6 | 42.5 | 37.5 to 46.5 |
| Gradient | server | 73.5 | 98.2 | 24.6 | 97.6 | 72.3 | 70.1 to 75.5 |
| | simulator | 73.3 | 98.6 | 24.9 | 96.3 | 73.2 | 52.5 to 91.8 |
| Gradient, no modes | server | 75.9 | 98.2 | 31.7 | 97.7 | 43.1 | 38.8 to 47.1 |
| | simulator | 76.2 | 98.6 | 32.2 | 97.8 | 42.7 | 38.4 to 46.3 |

## Workers drop from 10 to 3

| Limiter | | Good, % | before | during | after | Critical good, during | lowest and highest seed |
|---|---|---|---|---|---|---|---|
| Fixed 20 | server | 69.0 | 96.2 | 27.6 | 83.3 | 98.3 | 97.2 to 99.0 |
| | simulator | 69.2 | 96.5 | 27.7 | 83.4 | 98.2 | 97.6 to 99.0 |
| Fixed 20, no modes | server | 74.9 | 96.2 | 32.1 | 96.5 | 41.6 | 39.5 to 43.7 |
| | simulator | 75.3 | 96.5 | 32.5 | 96.8 | 41.7 | 39.3 to 44.4 |
| Gradient | server | 72.5 | 98.2 | 28.0 | 91.3 | 91.0 | 75.5 to 98.6 |
| | simulator | 72.6 | 98.6 | 28.3 | 90.8 | 91.3 | 53.4 to 99.0 |
| Gradient, no modes | server | 76.4 | 98.3 | 31.9 | 99.0 | 44.0 | 37.8 to 47.3 |
| | simulator | 76.7 | 98.6 | 32.5 | 99.1 | 43.8 | 40.0 to 46.4 |
