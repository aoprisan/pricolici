# Does a shorter wait in Degraded speed up recovery?

Written by `just recovery`. Don't edit it by hand. "Old" is commit `e9636f7`, where Shedding and Degraded
both last at least 5 s. "New" is `67cfe02`, where Degraded lasts at least 2 s. The seeds (501 to 520) and
loads hadn't been run before the criteria in [DESIGN.md](DESIGN.md#a-slow-recovery) were committed. It is a
simulation, not production traffic.

