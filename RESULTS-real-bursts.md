# The remaining false alarms on the real server

Written by `just real-bursts`. Don't edit it by hand. The same experiment as in
[RESULTS-real-alarms.md](RESULTS-real-alarms.md), for the next change. "Old" is commit `4993c42`, where high
latency ends Normal when 30% of requests fail or are refused, and "new" is `04d1747`, where it takes 50%.
The claims were committed before these runs, and are in
[DESIGN.md](DESIGN.md#the-other-half-of-the-false-alarms).

400 requests/s for 30 s: 10 s healthy, 10 s in which queries read three times as many rows, and 10 s healthy
again. Seeds 961 to 970. The counts of every run are in [real/burst-runs.txt](real/burst-runs.txt). Running it
again gives other numbers.

Requests sent over 5 ms late or never answered: 45 of 715062. The runs count.

Just before each run, the machine could do 412 to 981 queries a second, 517 on average.

## The three claims

| Claim | Limiter | Measured | |
|---|---|---|---|
| 1. A healthy service gets more good answers | Fixed 20 | 2.4 points more, on 6 of 10 seeds | **doesn't hold** |
| 1. A healthy service gets more good answers | Gradient | 3.8 points more, on 7 of 10 seeds | **doesn't hold** |
| 2. Modes cost a healthy service little | Fixed 20 | -0.6 points fewer than without | holds |
| 2. Modes cost a healthy service little | Gradient | 1.1 points fewer than without | **doesn't hold** |
| 3. Critical stays protected during trouble | Fixed 20 | 0.0 points fewer | holds |
| 3. Critical stays protected during trouble | Gradient | -1.6 points fewer | holds |

## All numbers

| Limiter | Good, % | before | lowest and highest seed | during | after | Critical good, during | lowest and highest seed |
|---|---|---|---|---|---|---|---|
| Fixed 20, old | 72.2 | 93.5 | 88.5 to 98.6 | 32.6 | 90.7 | 95.0 | 93.4 to 96.8 |
| Fixed 20, new | 73.0 | 95.9 | 91.7 to 99.9 | 31.9 | 91.2 | 95.0 | 92.7 to 96.9 |
| Fixed 20, no modes | 70.9 | 95.3 | 92.3 to 99.0 | 21.3 | 96.4 | 27.2 | 21.1 to 33.1 |
| Gradient, old | 70.2 | 91.1 | 74.5 to 98.9 | 33.1 | 86.6 | 90.1 | 81.8 to 97.7 |
| Gradient, new | 72.4 | 94.9 | 85.8 to 98.2 | 32.9 | 89.5 | 91.7 | 77.8 to 95.9 |
| Gradient, no modes | 75.9 | 96.0 | 92.7 to 99.3 | 35.3 | 96.7 | 46.4 | 41.8 to 52.5 |
