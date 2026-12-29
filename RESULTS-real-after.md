# Recovery on a real server, with the shorter wait only after Shedding

As [RESULTS-real-recovery.md](RESULTS-real-recovery.md), on seeds 931 to 940. "Old" is commit `e9636f7`,
where Degraded lasts at least 5 s, and "new" is `08646b8`, where it lasts 2 s if it follows Shedding. The
claims and their limits were committed before these runs, and are in
[DESIGN.md](DESIGN.md#only-after-shedding). The counts of every run are in
[real/after-runs.txt](real/after-runs.txt). `just real-after` runs it all again, and gives other numbers
each time.

Requests sent over 5 ms late or never answered: 1 of 2155808. The runs count.

| Claim | Measured | |
|---|---|---|
| 1. Fixed 20 recovers faster | 4.6 points more good answers in the 10 s after the trouble | holds |
| 2. Critical stays protected with 3 workers left, Fixed 20 | -0.3 points more | holds |

| Limiter | Trouble | Good after, %: old | new | seeds better | Critical during, %: old | new | Good overall, %: old | new |
|---|---|---|---|---|---|---|---|---|
| Fixed 20 | Slower | 79.6 | 83.7 | 7 of 10 | 79.5 | 83.1 | 66.3 | 67.4 |
| Fixed 20 | Fewer | 83.5 | 88.7 | 10 of 10 | 98.4 | 98.1 | 69.3 | 71.0 |
| Gradient | Slower | 97.8 | 93.5 | 0 of 10 | 72.5 | 73.0 | 73.6 | 72.2 |
| Gradient | Fewer | 88.3 | 93.0 | 9 of 10 | 95.0 | 95.1 | 71.5 | 72.8 |
