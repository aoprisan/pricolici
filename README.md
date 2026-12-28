# pricolici

An adaptive concurrency limiter for [Blood](https://github.com/anomalyco/blood). To start work you
need a permit, and losing one doesn't compile:

```blood
pub fn handle(mut limiter: pricolici.Limiter, now_ns: u64) {
    match move limiter.acquire(now_ns, .Normal) {
        .Granted(permit) => {}
        .Shed(_) => {}
    }
}
```

```
rejected linear_not_consumed: a `linear` value must be consumed exactly once: pass it on to the
function that consumes it (`close(move x)`, `send(move x)`), or return it
```

So does returning early while holding one, releasing one twice, or making one up. `just refusals`
[checks each case](refusals).

**Status: Phase 3 of 6.** The limit adapts and the limiter changes form, but there is no demo yet, and
nobody has shown that adapting beats a fixed limit. [DESIGN.md](DESIGN.md) has the plan. Blood is
pre-alpha, and so is this. Evidence for how well it works will come from simulation, not production
traffic.

The pricolici is a shapeshifting undead wolf from Romanian folklore. Here, a server changes form under
load:

| Form | What gets in |
|---|---|
| Normal | Anything up to the limit |
| Degraded | Low priority gets only its reserved slots |
| Shedding | Critical work, and two probes that notice when the backend is healthy again |

## Use

```blood
let limiter = pricolici.Limiter.new(pricolici.Config {
    id: 1, algorithm: .Fixed, initial_limit: 24, min_limit: 4, max_limit: 200,
})?

match move limiter.acquire(now_ns, .High) {
    .Granted(permit) => {
        // Do the work, then say how it went.
        match move limiter.release(move permit, later_ns, .Success) {
            .Done => {}
            .Foreign(stray) => pricolici.Permit.abandon(move stray) // another limiter's permit
        }
    }
    .Shed(reason) => {} // refuse the request
}

let still_out = pricolici.Limiter.close(move limiter)
```

- Priorities are Critical, High, Normal and Low. Each has reserved slots, so outside Shedding none
  can be locked out by the others. Reserved slots sit idle when their priority has no work.
- `algorithm` is `.Fixed`, `.Aimd(pricolici.AimdConfig {})` or
  `.Gradient(pricolici.GradientConfig {})`.
- Report timeouts as `.Overload`, so that AIMD and Gradient can cut the limit and the mode can change.
- `limiter.mode()` says which form it has, so that you can serve cheaper responses in Degraded.
- **Choose the limit well.** With a Fixed limit far too high, modes keep latency down but lose throughput:
  [41% in one simulation](DESIGN.md#what-modes-cost). `modes: .None` turns them off.
- Under load, Gradient lets in less work for a moment every few seconds, to see whether latency is its own
  doing. Requests refused for that are shed as `.Testing`. [DESIGN.md](DESIGN.md#drain-tests) has the
  details.
- `.Ignored` is for client errors and cancellations. It frees the slot and teaches nothing.
- `limiter.snapshot()` gives the mode, the limit, the permits out, recent and baseline latency, and what
  was shed, by reason and priority.
- Give each limiter its own `id`. Two that share one can't tell their permits apart.
- The core never reads a clock: you pass the time in.

## Develop

Needs Blood 0.0.25, Clang 16+ and [just](https://github.com/casey/just).

```sh
just        # check, test, lint and refusals
```
