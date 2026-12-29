# The remaining false alarms on the real server

Written by `just real-bursts`. Don't edit it by hand. The same experiment as in
[RESULTS-real-alarms.md](RESULTS-real-alarms.md), for the next change. "Old" is commit `4993c42`, where high
latency ends Normal when 30% of requests fail or are refused, and "new" is `04d1747`, where it takes 50%.
The claims were committed before these runs, and are in
[DESIGN.md](DESIGN.md#the-other-half-of-the-false-alarms).

400 requests/s for 30 s: 10 s healthy, 10 s in which queries read three times as many rows, and 10 s healthy
again. Seeds 961 to 970. The counts of every run are in [real/burst-runs.txt](real/burst-runs.txt). Running it
again gives other numbers.

