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

**Pre-alpha: Phase 4 of 6.** Blood is pre-alpha too. All evidence here comes from simulation, not
production traffic.

## The demo

`just demo` runs a simulated backend with ten workers and a queue. Partway through its service time triples,
or seven workers disappear, and then it recovers. It shows Fixed and Gradient on the same traffic, over
time. Part of the output, at 900 requests/s:

```
Workers drop from 10 to 3 from 40 s to 80 s. 900 requests/s, seed 1.
good: % of requests answered within 100 ms. p99: ms. shed: % by priority.

Fixed 20
   time  limit  mode       good    p99   shed: critical   high normal    low
   35 s     20  Normal     97.0   46.7             1.9    2.3    3.3    3.0
   40 s     20  Shedding   27.7   76.8             2.3   77.8   79.8   83.0
   45 s     20  Shedding   28.1   75.3             1.0   79.2   79.1   80.9
   75 s     20  Shedding   28.9   85.6             1.7   77.2   78.2   80.2
   80 s     20  Degraded   56.6   45.5             0.0   31.9   35.1   75.4
   85 s     20  Normal     88.7   49.4             0.9    1.5    1.7   33.7
   90 s     20  Normal     96.6   50.6             1.6    3.0    3.2    4.2
```

**Adapting doesn't clearly beat a well-chosen fixed limit.** Over 20 seeds and 8 settings, Gradient gave
more good answers than Fixed in four, fewer in two, and tied two. The simplest choice, a fixed limit of
twice the workers with modes off, gave more than Gradient with modes in all eight.

What modes do is protect critical work. In the setting above, 98% of critical requests were answered in time
during the trouble, against 41% with modes off. The price is fewer good answers overall.

[RESULTS.md](RESULTS.md) has every number, and [DESIGN.md](DESIGN.md#the-comparison) the method, which was
fixed before the first run, and the faults it found.

## The name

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
just          # check, test, lint and refusals
just demo 7   # the demo, with seed 7
just results  # rewrites RESULTS.md, over 20 seeds
```
