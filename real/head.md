# A real server

The simulator's experiment with a real HTTP server: real sockets, threads, clocks and scheduling. Every number
labelled "simulator" is the simulator's answer for the same arrivals and the same work. The plan, the claims
and their limits were committed before these runs, and are in [DESIGN.md](DESIGN.md#a-real-server).

900 requests/s for 30 s: 10 s healthy, 10 s in trouble, 10 s healthy again. Seeds 911 to 920. The limiter is
that of commit `e9636f7`, where Degraded lasted at least 5 s. The counts of every run are in
[real/runs.txt](real/runs.txt). `just real` runs it all again, and gives other numbers each time.

