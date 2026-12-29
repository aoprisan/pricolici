# Recovery on a real server, with the shorter wait only after Shedding

As [RESULTS-real-recovery.md](RESULTS-real-recovery.md), on seeds 931 to 940. "Old" is commit `e9636f7`,
where Degraded lasts at least 5 s, and "new" is `08646b8`, where it lasts 2 s if it follows Shedding. The
claims and their limits were committed before these runs, and are in
[DESIGN.md](DESIGN.md#only-after-shedding). The counts of every run are in
[real/after-runs.txt](real/after-runs.txt). `just real-after` runs it all again, and gives other numbers
each time.

