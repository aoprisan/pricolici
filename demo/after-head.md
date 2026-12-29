# Does a shorter wait only after Shedding speed up recovery?

Written by `just after`. Don't edit it by hand. "Old" is commit `e9636f7`, where Shedding and Degraded both
last at least 5 s. "New" is `08646b8`, where Degraded lasts at least 2 s if it follows Shedding. The seeds
(601 to 620) and loads hadn't been run before the criteria in [DESIGN.md](DESIGN.md#only-after-shedding)
were committed. It is a simulation, not production traffic.

