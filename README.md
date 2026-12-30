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

It decides how much work may be in flight, with a fixed limit or one that follows latency, and refuses the
rest at once. When the backend is in trouble it changes form, and lets in the work that matters most:

| Form | What gets in |
|---|---|
| Normal | Anything up to the limit |
| Degraded | Low priority gets only its reserved slots |
| Shedding | Critical work, and two probes that notice when the backend is healthy again |

**Version 0.2.3 is early.** Blood is pre-alpha, and the API may change in any release. The evidence comes from
simulation and from a real HTTP server on one machine, not from production traffic.

## Install

For Blood 0.0.28. There are three packages, and each needs the ones before it. Put what you need in your
`package.blood`, then run `blood pkg lock`.

The limiter alone, which has no access to the host:

<!-- core -->

```blood
Package {
    name: "app"
    deps: [
        Dep {
            name: "pricolici", caps: [],
            source: .Git { url: "https://github.com/aoprisan/pricolici", tag: "v0.2.3", path: "core" }
        }
    ]
}
```

With `pricolici_tasks`, for [many tasks](#many-tasks-one-limiter). It reads the clock:

<!-- tasks -->

```blood
Package {
    name: "app"
    deps: [
        Dep {
            name: "pricolici", caps: [],
            source: .Git { url: "https://github.com/aoprisan/pricolici", tag: "v0.2.3", path: "core" }
        }
        Dep {
            name: "pricolici_tasks", caps: [.Clock],
            source: .Git { url: "https://github.com/aoprisan/pricolici", tag: "v0.2.3", path: "tasks" }
        }
    ]
}
```

With `pricolici_http`, for [a server](#http). Most of its access is what Blood's `http` package asks for:

<!-- http -->

```blood
Package {
    name: "app"
    deps: [
        Dep {
            name: "pricolici", caps: [],
            source: .Git { url: "https://github.com/aoprisan/pricolici", tag: "v0.2.3", path: "core" }
        }
        Dep {
            name: "pricolici_tasks", caps: [.Clock],
            source: .Git { url: "https://github.com/aoprisan/pricolici", tag: "v0.2.3", path: "tasks" }
        }
        Dep {
            name: "pricolici_http", caps: [.Clock, .Fs, .Net, .Process, .Random, .Scheduler],
            source: .Git { url: "https://github.com/aoprisan/pricolici", tag: "v0.2.3", path: "http" }
        }
        Dep { name: "http", source: .Blood, caps: [.Clock, .Fs, .Net, .Process, .Random, .Scheduler] }
    ]
    grants: [
        Grant { source: .Blood, via: ["http", "schedule"], caps: [.Clock] }
        Grant { source: .Blood, via: ["http", "tls"], caps: [.Fs] }
        Grant { source: .Blood, via: ["http", "tls.io"], caps: [.Fs, .Net] }
    ]
}
```

[examples/](examples) has a complete program for each. `just examples` installs and runs them.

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
- **Choose the limit well.** About twice the number of workers did well in the simulation. When the work
  needs the processor, twice the number of cores was [too low](RESULTS-real-cpu.md) for a healthy service.
  Modes make up for part of a Fixed limit that is far too high, but [not all of it](RESULTS.md).
- **Modes are on by default.** They protect critical work and cost good answers overall: see
  [what to expect](#what-to-expect). `modes: .None` turns them off.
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

## What to expect

**Modes cost more than the choice of algorithm.** In the simulation, a well-chosen fixed limit without modes
gave more good answers than Gradient with modes in 6 of 8 settings. With modes off for both, each won four
of the eight. With modes on for both, Gradient gave more good answers in six, but served critical requests
worse in seven. So use `.Fixed` if you know what your backend can take, and Gradient if you don't.

**Modes protect critical work.** With seven of ten workers gone, 98% of critical requests were answered in time,
against 41% without modes. The price is fewer good answers overall.

**Modes slow down recovery.** In the 10 s after those workers came back, a limit of 20 with modes answered
79% in time at 840 requests/s, against 98% before the trouble. Gradient in front of a slow backend can
recover more slowly still when the trouble lasts about 10 s: [DESIGN.md](DESIGN.md#only-after-shedding) says
why.

**Modes can cost a busy, healthy service a little.** The limiter can take a short burst for trouble, and
then refuses mostly Low priority. With queries on a real database, Gradient answered 1.1 points fewer with
modes than without before any trouble, and a limit of 20 lost nothing
([RESULTS-real-bursts.md](RESULTS-real-bursts.md)). In 0.1.0 it was 6.0 points for Gradient.

**Modes protect less against a mild overload that lasts.** That is the price of fewer false alarms. In the
simulation, with 12 to 16% more work than the backend could do, critical requests got up to 4.6 points fewer
good answers than with the stricter rule ([RESULTS-bursts.md](RESULTS-bursts.md)). If that is your case, set
the `pressure` of both `enter_degraded` and `enter_shedding` to 300.
[DESIGN.md](DESIGN.md#the-other-half-of-the-false-alarms) has the details.

**`gradual_shedding: true`** lets some other work into Shedding. That gives more good answers, but costs
critical work some when workers disappear ([RESULTS-split.md](RESULTS-split.md): "both" has it on, "only
latency" off).

**A real HTTP server agrees with the simulation.** At 900 requests/s, modes gave critical requests 29 to 57
points more good answers during the trouble, and cost a limit of 20 about 6 points overall, before recovery was
made faster. The backend there sleeps instead of computing.

**With a backend that computes, only part of that holds** ([RESULTS-real-cpu.md](RESULTS-real-cpu.md)). Modes
still gave critical requests 30 to 65 points more during the trouble, and a limit of 20 did far better than 100.
But modes cost a healthy service more, as above, and Gradient without modes did best overall, ahead of Fixed.
Both servers ran on one machine.

The other numbers are in [RESULTS.md](RESULTS.md), [RESULTS-after.md](RESULTS-after.md) and
[RESULTS-real.md](RESULTS-real.md). [DESIGN.md](DESIGN.md) has the method, the faults that it found, and
what this takes from Netflix's concurrency-limits, Envoy and DAGOR.

`just demo` shows it over time. Part of the output:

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

## The name

The pricolici is a shapeshifting undead wolf from Romanian folklore. Here, a server changes form under load.

## Develop

Needs Blood 0.0.28, Clang 16+ and [just](https://github.com/casey/just).

```sh
just          # every check
just demo 7   # the demo, with seed 7
just results  # rewrites RESULTS.md, over 20 seeds
just --list   # the rest, such as the comparisons behind each decision
```

## Licence

Copyright 2026 The pricolici authors. [Apache-2.0](LICENSE).
