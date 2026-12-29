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

**Pre-alpha, but all six phases are built.** Blood is pre-alpha too. The evidence here comes from simulation
and from a real HTTP server on one machine, not from production traffic.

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
   80 s     20  Shedding   60.0   44.8             0.2   32.2   35.4   63.4
   85 s     20  Normal     96.3   51.1             1.3    2.6    3.9    4.6
   90 s     20  Normal     96.6   50.6             1.6    3.0    3.2    4.2
```

**A well-chosen fixed limit with modes off answers the most requests.** Over 20 seeds, a fixed limit of twice
the workers without modes gave more good answers than Gradient with modes in 6 of 8 settings. When both have
modes on, Gradient gave more than Fixed in six, fewer in one, and tied one, but served critical requests worse
in six.

**What modes do is protect critical work.** In the setting above, 98% of critical requests were answered in time
during the trouble, against 41% with modes off. The price is fewer good answers overall.

`gradual_shedding: true` makes that trade milder. It lets some other work into Shedding, which gives more good
answers but costs critical work some when workers disappear. [RESULTS-split.md](RESULTS-split.md) shows how
much ("only latency" is off, "both" is on).

**Modes cost a healthy service little.** At 96% load, Gradient with modes answered 0.3 points fewer than
without, before anything went wrong. Until the mode looked at how much is refused, it was 10.2. The price is
paid in a mild overload, where critical work gets up to 1.9 points fewer answers.
[RESULTS-pressure.md](RESULTS-pressure.md) has both sides.

**Modes slow down recovery.** At 840 requests/s, in the 10 s after seven of ten workers came back, a limit
of 20 with modes answered 79% in time, against 98% before the trouble. Until Degraded got a shorter wait
after Shedding, it was 73%. That helped Fixed every time, but Gradient only when workers disappear.
[DESIGN.md](DESIGN.md#a-slow-recovery) has the details.

**A real HTTP server agrees with the simulation.** With real sockets and threads at 900 requests/s, modes gave
critical requests 29 to 57 points more good answers during the trouble, and cost a limit of 20 about 6 points
overall. On average the simulator was within 3.1 points of the server. The backend sleeps instead of
computing, and it all runs on one machine. [RESULTS-real.md](RESULTS-real.md) has the numbers.

[RESULTS.md](RESULTS.md) has every simulated number, and [DESIGN.md](DESIGN.md#the-comparison) the method,
which was fixed before the first run, and the faults it found.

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
- **Choose the limit well.** Modes make up for part of a Fixed limit that is far too high, but
  [not all of it](RESULTS.md). `gradual_shedding` helps most here. `modes: .None` turns modes off.
- Under load, Gradient lets in less work for a moment every few seconds, to see whether latency is its own
  doing. Requests refused for that are shed as `.Testing`. [DESIGN.md](DESIGN.md#drain-tests) has the
  details.
- `.Ignored` is for client errors and cancellations. It frees the slot and teaches nothing.
- `limiter.snapshot()` gives the mode, the limit, the permits out, recent and baseline latency, and what
  was shed, by reason and priority.
- Give each limiter its own `id`. Two that share one can't tell their permits apart.
- The core never reads a clock: you pass the time in.

## Many tasks, one limiter

The `pricolici_tasks` package puts the limiter behind a mutex. `Gate.run` gives the permit back however the
work ends, timeouts and cancellations included:

```blood
let gate = pricolici_tasks.Gate.new(config)?

// `fetch` can fail, so the work's value is a `Result`.
let answer = gate.run(.Normal, { r: Result<Page, Down> => if r.is_ok() { .Success } else { .Overload } }) {
    try fetch()
}
match answer {
    .Ok(result) => {} // it ran
    .Err(reason) => {} // it was shed, and `fetch` never ran
}

let still_out = pricolici_tasks.Gate.close(move gate)
```

## HTTP

The `pricolici_http` package wraps the `http.WorkerHandler` you already have. Shed requests get a 503 with
`Retry-After`. You say how important a request is:

```blood
layer ByPath: pricolici_http.Policy {
    fn priority(_meta: http.RequestMeta, req: http.Request) -> pricolici.Priority {
        if req.path() == b"/checkout" { .Critical } else { .Normal }
    }
}

// In `main`, around both `pool.run()` and the server:
provide { MyHandler, ByPath, std.sys.Clock.Live } {
    provide { pricolici_http.Limited(gate), http.WorkerLane.FromPool(pool) } {
        // ...
    }
}
```

- Only routes with `http.BodyPlan.Worker` are limited. Others run one at a time on the server's own thread.
- There are never more requests in flight than the pool has workers, so set `max_limit` no higher. The
  limiter doesn't see time spent in the pool's own queue.
- 429, 503 and 504 count as overload, and other errors teach nothing. `Policy.judge` changes that.
- The permit is back when the handler returns, even if it started a stream.

## Develop

Needs Blood 0.0.25, Clang 16+ and [just](https://github.com/casey/just).

```sh
just          # check, test, lint, refusals and real-check
just demo 7   # the demo, with seed 7
just results  # rewrites RESULTS.md, over 20 seeds
just judge    # rewrites RESULTS-modes.md: the modes of Phase 3 against their first change
just split    # rewrites RESULTS-split.md: each change of modes by itself
just healthy  # rewrites RESULTS-healthy.md: the first fix for what modes cost a healthy service
just pressure # rewrites RESULTS-pressure.md: the second fix, which is the one in use
just recovery # rewrites RESULTS-recovery.md: a shorter wait in Degraded, which cost too much
just after    # rewrites RESULTS-after.md: a shorter wait only after Shedding, which is in use
just real     # rewrites RESULTS-real.md: a real server, for 5 minutes, with other numbers each time
just real-after # rewrites RESULTS-real-after.md: recovery on the real server, for 5 minutes
```
