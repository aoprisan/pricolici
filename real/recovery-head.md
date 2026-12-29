# Recovery on a real server

The experiment of [RESULTS-real.md](RESULTS-real.md) again, on seeds 921 to 930, with two versions of the
library: "old" is commit `e9636f7`, where Degraded lasts at least 5 s, and "new" is `67cfe02`, where it
lasts 2 s. The claims and their limits were committed before these runs, and are in
[DESIGN.md](DESIGN.md#a-slow-recovery). The counts of every run are in
[real/recovery-runs.txt](real/recovery-runs.txt). `just real-recovery` runs it all again, and gives other
numbers each time.

