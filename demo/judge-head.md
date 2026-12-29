# Did the change of modes help?

Written by `just judge`. Don't edit it by hand. It compares the modes of Phase 3 (commit `021729e`) with
their first change (`b20f3bb`), which is now `gradual_shedding: true`. The seeds (101 to 120) and loads
weren't run before the change was finished, and the criteria in
[DESIGN.md](DESIGN.md#judging-the-change-of-modes) were committed first. "Good" is the share of all requests
answered within 100 ms. It is a simulation, not production traffic.

