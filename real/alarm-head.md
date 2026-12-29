# False alarms on the real server

Written by `just real-alarms`. Don't edit it by hand. The server of
[RESULTS-real-cpu.md](RESULTS-real-cpu.md), where every request runs a query on a real database, with two
versions of the limiter. "Old" is commit `139a20e`, where 5% overloads in a window end Normal, and "new" is
`4993c42`, where it takes 20%. The claims were committed before these runs, and are in
[DESIGN.md](DESIGN.md#false-alarms).

400 requests/s for 30 s: 10 s healthy, 10 s in which queries read three times as many rows, and 10 s healthy
again. Seeds 951 to 960. The counts of every run are in [real/alarm-runs.txt](real/alarm-runs.txt). Running it
again gives other numbers.

