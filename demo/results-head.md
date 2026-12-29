# Results

Written by `just results`. Don't edit it by hand: the same code gives the same bytes. The setting, the
measures and the meaning of "wins" are in [DESIGN.md](DESIGN.md#the-comparison), and were fixed before the
first run.

It is a simulation, not production traffic. "Good" is the share of all requests answered within 100 ms,
over the whole run and in each part of it. "Shed" is the share refused. Each row adds up 20 seeds. A caller
who gives up counts as 100 ms in the p99. An entry can lose most seeds and still have a slightly better sum.

