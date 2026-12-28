# pricolici

An adaptive concurrency limiter for [Blood](https://github.com/anomalyco/blood). It will find how
much concurrent work a service can handle, and shift between three modes: Normal, Degraded and
Shedding. The pricolici is a shapeshifting undead wolf from Romanian folklore; here, a server
changes form under load.

**Status: design only.** Nothing here limits anything yet. [DESIGN.md](DESIGN.md) holds the proposed
API, the mode transition table and the open questions.

Blood is pre-alpha, and so is this. Evidence for how well it works will come from simulation, not
production traffic.

## Develop

Needs Blood 0.0.25, Clang 16+ and [just](https://github.com/casey/just).

```sh
just        # check, test and lint
```
