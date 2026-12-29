# A backend that needs the processor

A real HTTP server where every request runs a query on a real SQLite database, on its own thread. So the
queries, the limiter's refusals and the server share three cores, and letting in more work slows everything
down. The plan and the claims were committed before these runs, and are in
[DESIGN.md](DESIGN.md#a-backend-that-needs-the-processor).

400 requests/s for 30 s: 10 s healthy, 10 s in trouble, 10 s healthy again. Seeds 941 to 950. "Good" is the
share of requests answered within 100 ms. The counts of every run are in
[real/cpu-runs.txt](real/cpu-runs.txt). `just real-cpu` runs it all again, and gives other numbers each
time.

Requests sent over 5 ms late or never answered: 19 of 1197510. The runs count.
With the limit of 100, which can use up every connection: 17543 of 239502.

Just before each run, the machine could do 377 to 983 queries a second, 603 on average.

## The four claims

| Claim | Where | Measured | |
|---|---|---|---|
| 1. Modes protect Critical during trouble | Queries, Fixed 20 | 64.7 points more, on 10 of 10 seeds | holds |
| 1. Modes protect Critical during trouble | Queries, Gradient | 40.4 points more, on 10 of 10 seeds | holds |
| 1. Modes protect Critical during trouble | Cores, Fixed 20 | 45.7 points more, on 10 of 10 seeds | holds |
| 1. Modes protect Critical during trouble | Cores, Gradient | 29.8 points more, on 10 of 10 seeds | holds |
| 2. Modes cost good answers overall | Queries, Fixed 20 | 0.7 points fewer, on 5 of 10 seeds | **doesn't hold** |
| 2. Modes cost good answers overall | Cores, Fixed 20 | 2.2 points fewer, on 8 of 10 seeds | **doesn't hold** |
| 3. Modes cost a healthy service little | Before trouble, Gradient | 6.0 points fewer | **doesn't hold** |
| 4. A sensible limit helps during trouble | Queries, Fixed 20 against 100, no modes | 17.6 points more, on 10 of 10 seeds | holds |
| 4. A sensible limit helps during trouble | Cores, Fixed 20 against 100, no modes | 28.2 points more, on 10 of 10 seeds | holds |

## Queries read three times as many rows

| Limiter | Good, % | lowest and highest seed | before | during | after | Critical good, during | lowest and highest seed |
|---|---|---|---|---|---|---|---|
| Fixed 20 | 72.6 | 67.1 to 75.4 | 92.0 | 36.7 | 89.2 | 95.6 | 92.4 to 98.4 |
| Fixed 20, no modes | 73.3 | 70.2 to 76.7 | 97.6 | 24.9 | 97.7 | 30.9 | 23.9 to 42.9 |
| Gradient | 71.9 | 66.7 to 78.4 | 90.2 | 38.0 | 87.6 | 92.8 | 84.3 to 96.9 |
| Gradient, no modes | 79.5 | 76.2 to 84.6 | 97.6 | 42.8 | 98.2 | 52.4 | 44.9 to 62.9 |
| Fixed 6, no modes | 75.9 | 67.6 to 80.9 | 90.6 | 46.1 | 91.0 | 61.7 | 48.3 to 72.3 |
| Fixed 100, no modes | 61.1 | 39.7 to 67.2 | 92.7 | 7.3 | 83.4 | 8.4 | 4.8 to 12.1 |

## The server loses two of its three cores

| Limiter | Good, % | lowest and highest seed | before | during | after | Critical good, during | lowest and highest seed |
|---|---|---|---|---|---|---|---|
| Fixed 20 | 77.3 | 69.8 to 84.6 | 92.8 | 51.5 | 87.6 | 95.3 | 92.5 to 97.0 |
| Fixed 20, no modes | 79.5 | 69.7 to 83.9 | 97.9 | 42.7 | 98.2 | 49.6 | 30.7 to 64.6 |
| Gradient | 78.4 | 69.6 to 88.7 | 92.6 | 53.8 | 89.0 | 91.2 | 83.3 to 97.0 |
| Gradient, no modes | 82.4 | 70.6 to 89.1 | 97.3 | 51.9 | 98.2 | 61.4 | 40.3 to 79.6 |
| Fixed 6, no modes | 75.6 | 66.7 to 84.2 | 89.1 | 48.9 | 89.0 | 63.3 | 47.8 to 79.6 |
| Fixed 100, no modes | 66.0 | 41.2 to 74.4 | 94.1 | 14.5 | 89.7 | 15.9 | 1.2 to 34.1 |
