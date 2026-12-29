# Recovery on a real server

The experiment of [RESULTS-real.md](RESULTS-real.md) again, on seeds 921 to 930, with two versions of the
library: "old" is commit `e9636f7`, where Degraded lasts at least 5 s, and "new" is `67cfe02`, where it
lasts 2 s. The claims and their limits were committed before these runs, and are in
[DESIGN.md](DESIGN.md#a-slow-recovery). The counts of every run are in
[real/recovery-runs.txt](real/recovery-runs.txt). `just real-recovery` runs it all again, and gives other
numbers each time.

Requests sent over 5 ms late or never answered: 106 of 2163432. The runs count.

| Claim | Measured | |
|---|---|---|
| 1. Fixed 20 recovers faster | 4.2 points more good answers in the 10 s after the trouble | holds |
| 2. Critical stays protected with 3 workers left, Fixed 20 | -0.1 points more | holds |

| Limiter | Trouble | Good after, %: old | new | seeds better | Critical during, %: old | new | Good overall, %: old | new |
|---|---|---|---|---|---|---|---|---|
| Fixed 20 | Slower | 79.3 | 82.0 | 8 of 10 | 78.6 | 82.2 | 66.3 | 66.7 |
| Fixed 20 | Fewer | 83.2 | 89.0 | 10 of 10 | 98.2 | 98.1 | 69.0 | 70.9 |
| Gradient | Slower | 96.1 | 95.9 | 4 of 10 | 74.3 | 72.0 | 72.8 | 72.9 |
| Gradient | Fewer | 86.4 | 93.7 | 9 of 10 | 92.9 | 93.0 | 70.8 | 73.3 |
