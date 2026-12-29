# False alarms on the real server

Written by `just real-alarms`. Don't edit it by hand. The server of
[RESULTS-real-cpu.md](RESULTS-real-cpu.md), where every request runs a query on a real database, with two
versions of the limiter. "Old" is commit `139a20e`, where 5% overloads in a window end Normal, and "new" is
`4993c42`, where it takes 20%. The claims were committed before these runs, and are in
[DESIGN.md](DESIGN.md#false-alarms).

400 requests/s for 30 s: 10 s healthy, 10 s in which queries read three times as many rows, and 10 s healthy
again. Seeds 951 to 960. The counts of every run are in [real/alarm-runs.txt](real/alarm-runs.txt). Running it
again gives other numbers.

Requests sent over 5 ms late or never answered: 24 of 720354. The runs count.

Just before each run, the machine could do 391 to 708 queries a second, 496 on average.

## The three claims

| Claim | Limiter | Measured | |
|---|---|---|---|
| 1. A healthy service gets more good answers | Fixed 20 | 5.5 points more, on 8 of 10 seeds | **doesn't hold** |
| 1. A healthy service gets more good answers | Gradient | 1.1 points more, on 6 of 10 seeds | **doesn't hold** |
| 2. Modes cost a healthy service little | Fixed 20 | 2.5 points fewer than without | **doesn't hold** |
| 2. Modes cost a healthy service little | Gradient | 6.0 points fewer than without | **doesn't hold** |
| 3. Critical stays protected during trouble | Fixed 20 | 0.1 points fewer | holds |
| 3. Critical stays protected during trouble | Gradient | 1.3 points fewer | holds |

## All numbers

| Limiter | Good, % | before | lowest and highest seed | during | after | Critical good, during | lowest and highest seed |
|---|---|---|---|---|---|---|---|
| Fixed 20, old | 68.3 | 86.6 | 83.8 to 92.0 | 32.1 | 86.2 | 94.0 | 91.2 to 95.9 |
| Fixed 20, new | 70.9 | 92.1 | 86.1 to 99.4 | 31.9 | 89.0 | 93.9 | 91.2 to 97.3 |
| Fixed 20, no modes | 71.3 | 94.6 | 90.8 to 97.8 | 22.6 | 96.7 | 27.5 | 21.9 to 37.2 |
| Gradient, old | 68.9 | 88.2 | 76.4 to 94.5 | 33.2 | 85.3 | 92.6 | 89.2 to 96.0 |
| Gradient, new | 70.3 | 89.3 | 74.4 to 97.6 | 32.2 | 89.6 | 91.3 | 78.3 to 96.8 |
| Gradient, no modes | 75.4 | 95.3 | 91.6 to 97.9 | 34.4 | 96.6 | 43.7 | 37.7 to 49.4 |
