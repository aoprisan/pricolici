# A backend that needs the processor

A real HTTP server where every request runs a query on a real SQLite database, on its own thread. So the
queries, the limiter's refusals and the server share three cores, and letting in more work slows everything
down. The plan and the claims were committed before these runs, and are in
[DESIGN.md](DESIGN.md#a-backend-that-needs-the-processor).

400 requests/s for 30 s: 10 s healthy, 10 s in trouble, 10 s healthy again. Seeds 941 to 950. "Good" is the
share of requests answered within 100 ms. The counts of every run are in
[real/cpu-runs.txt](real/cpu-runs.txt). `just real-cpu` runs it all again, and gives other numbers each
time.

