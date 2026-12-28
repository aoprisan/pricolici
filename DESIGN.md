# Design

Status: Phase 1 is built: permits, the Fixed limiter, priorities and the snapshot. The sections on time,
windows, adaptive algorithms and modes are still plans. Numbers marked *provisional* are starting points
that nobody has measured.

## API

`mode` arrives in Phase 3. The rest exists.

```blood
pub enum Priority { Critical, High, Normal, Low }
pub enum Outcome { Success, Overload, Ignored }
pub enum Mode { Normal, Degraded, Shedding }
pub enum ShedReason { LimitReached, ShareExhausted, ModeShedding }

pub linear struct Permit { priv limiter: u64, priv priority: Priority }
pub enum Admit { Granted(Permit), Shed(ShedReason) }
pub enum Released { Done, Foreign(Permit) }

pub linear struct Limiter { /* priv */ }

pub fn Limiter.new(config: Config) -> Limiter fails { ConfigError }
pub fn Limiter.acquire(mut l: Limiter, now_ns: u64, priority: Priority) -> Admit
pub fn Limiter.release(mut l: Limiter, move p: Permit, now_ns: u64, outcome: Outcome) -> Released
pub fn Limiter.mode(l: Limiter) -> Mode
pub fn Limiter.snapshot(l: Limiter) -> Snapshot
pub fn Limiter.close(move l: Limiter) -> u64   // permits still out
pub fn Permit.abandon(move p: Permit)          // gives up on a permit, on purpose
```

`Snapshot` holds the limit, in-flight count (total and by priority), mode, recent and baseline
latency, and sheds by reason and priority. Counters saturate. Phase 1 leaves out the mode and latencies,
and permits don't record their start time yet, because nothing would read them. For the same reason
`acquire` and `release` ignore `now_ns` and the outcome.

`Config` holds an `id`, the algorithm, the initial, minimum and maximum limit, the shares, the window,
the mode thresholds and the probe slots. `Limiter.new` rejects a bad one with a `ConfigError`, so no
later call has to deal with it.

### Why the limiter is linear too

An ordinary struct can be cloned in Blood. A cloned limiter has the same id and its own in-flight
count, so a permit from one could be released to the other. `linear` makes `.clone()` a compile error.
The cost is that every limiter has to be closed, and a struct that holds one becomes linear as well.

### A permit released to the wrong limiter

`release` changes nothing and hands the permit back as `.Foreign(p)`. The alternatives are worse:

- Accepting it frees a slot that was never taken, and leaks one in the permit's own limiter.
- Swallowing it leaks that slot for ever.
- Failing with it isn't possible: 0.0.25 refuses a linear value inside a `fails` error.

`Foreign` holds a linear permit, so the caller can't ignore it: release it to the right limiter, or
call `Permit.abandon`, which is easy to search for. An abandoned permit keeps its slot.

The core has no randomness or global state, so it can't invent unique ids. The caller supplies `id`,
and two limiters given the same id can't be told apart. In-flight then saturates at zero, not trapping.

A phantom type parameter (`Limiter<Db>`, `Permit<Db>`) does turn most mix-ups into compile errors on
0.0.25. It isn't proposed, because it spreads a type argument through every caller and two limiters
can still share a brand.

## Time

Every call takes `now_ns`, and the limiter keeps the latest one it accepted.

- **Standing still:** zero time passes. No dwell time or window elapses.
- **A small step back**, up to a configured tolerance: zero time passes and the latest time stays.
  Concurrent callers read the clock before they take the lock, so this is normal.
- **A large step back:** zero time passes and the limiter restarts from the new time. Without this,
  one bogus far-future `now_ns` would freeze time and block recovery from Shedding for good.
- **Latency** is `now_ns - started_ns`, or no sample if that is zero or negative. The outcome still
  counts. Long latencies are capped (*provisional:* one hour), which bounds the arithmetic.

## Numbers

Everything is `u64`; there are no floats. The limit is held in 1/65536ths, so slow growth isn't
rounded away. Ratios and shares are in thousandths. With the limit capped at 1,000,000 and latency at
one hour (under 2^42 ns), a latency times a ratio of up to 10,000 thousandths stays under 2^56.

## Priorities and starvation

There is no queue, so nothing waits. Starvation here means that a priority is refused over and over
while others are admitted.

Each priority has a **floor**: slots reserved for it. The other slots are the **pool**, first come,
first served. For limit `L` and shares `s_p` in thousandths, with a sum of at most 1000:

    floor_p = 1 + (L - 4) * s_p / 1000

So the floors never add up to more than `L`, and every priority has at least one slot. This needs
`min_limit >= 4`, which `Limiter.new` enforces. *Provisional* shares: Critical, High and Normal 100
each, Low 50.

With `n` in flight and `n_p` of them at priority `p`, a request is checked in this order:

1. `n >= L`: shed, `LimitReached`. There are no exceptions, for Critical or for probes.
2. In Shedding, see below.
3. `n_p < floor_p`: grant.
4. In Degraded, Low has no pool: shed, `ShareExhausted`.
5. `n` plus everyone else's unused floors is below `L`: grant from the pool.
6. Otherwise shed, `ShareExhausted`.

**Policy:** outside Shedding, a Low request is admitted whenever Low has fewer than `floor_Low`
requests in flight and `n < L`. While the limit and mode hold steady, other priorities can't fill
Low's floor. After a cut, or on leaving Shedding, `n` may already be at or above `L`. Low then waits
for enough of that work to finish, as everyone does.

The cost is that reserved slots sit idle when their priority has no traffic.

In **Shedding**, floors are suspended. Critical is admitted up to `L`. Any other request is admitted as
a probe if fewer than `probe_slots` non-critical requests are in flight (*provisional:* 2). Otherwise it
is shed, `ModeShedding`.

## Windows

`release` adds to a window, and `acquire` and `release` both close one that is due. It is due after
`window_ns` with at least `min_samples` results, or after `window_max_ns` with at least one. Only
`Success` and `Overload` are results, and only `Success` adds a latency, because a timeout's latency is
the caller's timeout. Shed requests have no permit, so they can't reach a window.

The limiter keeps the latency estimates, not the algorithm, so modes work with Fixed too.

- **Recent:** the mean latency of the last closed window.
- **Baseline:** a slow moving average of recent. It falls faster when recent is far below it.

## Algorithms

An algorithm sees one closed window (recent, baseline, peak in-flight, overload count) and returns the
next limit. The limiter clamps it to the configured range.

```blood
pub trait Adapt { fn next_limit(mut a: Self, limit_fp: u64, w: Window) -> u64 }
```

- **Fixed** returns the same limit.
- **AIMD:** any overload in the window multiplies the limit by 0.9. Otherwise it adds 1, but only if
  peak in-flight reached half the limit.
- **Gradient:** `g = clamp(tolerance * baseline / recent, 0.5, 1)`, then the limit moves part of the
  way to `limit * g + headroom`. It has the same idle rule, and cuts on overload as AIMD does.

## Modes

Two signals are read when a window closes:

- **O:** overloads as thousandths of the window's results.
- **R:** recent latency as thousandths of the baseline. 1000 is normal. With no latency sample in the
  window, R is ignored.

| Condition | Meaning | *Provisional* |
|---|---|---|
| `SE` | O or R is at or above its enter-Shedding threshold | O 300, R 4000 |
| `SL` | O and R are both below their leave-Shedding thresholds | O 100, R 2500 |
| `DE` | O or R is at or above its enter-Degraded threshold | O 50, R 2000 |
| `DL` | O and R are both below their leave-Degraded thresholds | O 10, R 1500 |

`Limiter.new` requires each leave threshold to be below its enter threshold, `DE` below `SE`, and `DL`
at or below `SL`. So `SE` implies `DE`, `DL` implies `SL`, and no window both enters and leaves a mode.

### Transition table

`dwell` means that at least `min_dwell_ns` has passed since the current mode was entered.

| From | When a window closes | To |
|---|---|---|
| Normal | `SE` | Shedding |
| Normal | `DE`, not `SE` | Degraded |
| Normal | not `DE` | Normal |
| Degraded | `SE` | Shedding |
| Degraded | `DL` and dwell | Normal |
| Degraded | `DL`, no dwell yet | Degraded |
| Degraded | neither `SE` nor `DL` | Degraded |
| Shedding | `SL` and dwell | Degraded |
| Shedding | `SL`, no dwell yet | Shedding |
| Shedding | not `SL` | Shedding |
| Any | no window closes | unchanged |

- Getting worse is immediate, and only getting better waits. A dwell on the way up would delay
  protection.
- Shedding never goes straight to Normal.
- A steady signal exactly on an enter threshold enters once and stays, because leaving needs a lower
  one. Whatever the signal does, there is at most one step down per dwell.

### Recovery from Shedding

It is guaranteed only if all of these hold, since the core has no clock or threads of its own:

1. Requests keep arriving. An idle limiter stays in its mode, and its next request may be a probe.
2. `now_ns` advances.
3. Permits come back. A caller must time out hung work and release it as `Overload`.
4. Some results are `Success`. `Ignored` teaches nothing.

A known risk: shedding makes the backend look healthy, so if demand stays too high and the limit doesn't
adapt, the limiter can swing between modes. The dwell limits how often. Fixed is the most exposed.

## What latency can't tell you

**A slow service and an overloaded one look the same.** The baseline has to rise after a permanent
slowdown, so it also rises during a long overload, and the latency signal fades. The averaging period
only chooses how long that takes. The overload signal, O, doesn't fade.

**Tripling the service time doesn't move the best limit much.** With `c` workers, about `c` requests
in flight keep them busy however long each takes (Little's law). A sensible Fixed limit stays sensible,
while Gradient sees latency triple and cuts a limit that was right. A throwaway simulation agreed: 10
workers, 900 requests/s, 100 ms deadline, five seeds of 60 s for each limit, not kept in this repo.

| Goodput, requests/s | Limit 10 | 15 | 20 | 30 | 50 |
|---|---|---|---|---|---|
| Healthy, 10 ms service | 750 | 845 | 872 | 892 | 899 |
| Service time tripled | 305 | 313 | 299 | 241 | 13 |
| Workers cut to 3 | 300 | 298 | 289 | 169 | 1 |

**Prediction, before the demo exists:** when service time triples, Gradient won't beat a well-chosen
Fixed limit, and may lose while its baseline catches up. Adaptive should win when Fixed was set too
high, or when the backend loses far more workers. Phase 4 will report whichever happens.

## What the compiler does and doesn't enforce

Tried on 0.0.25, from a separate package:

| Attempt | Result |
|---|---|
| Ignore a granted permit, match it with `_`, or drop the whole `Admit` | `linear_not_consumed` |
| Return early while holding one | `linear_not_consumed` |
| Release one twice | `use_after_move` |
| Clone one | `not_copyable` |
| Build or take one apart outside the namespace | `privacy_violation` |
| Call `std.perf.now_ns()` in a package with `caps: []` | **compiles** |
| Raise an error that holds a permit | `invalid_error_type` |
| Hold permits in a type passed to `verify`'s `conform` | refused: it needs `Discard` |

- `caps: []` doesn't prove that the core has no clock, so `just lint` also searches for ambient calls.
- The conformance test keeps a log of actions and replays it on a fresh limiter, because the tested type
  can't hold permits.
- `blood test` has no compile-fail test that we found, so `refusals/check.sh` compiles each bad file as
  a separate package and expects a specific error code.

## Later phases

- **Workspace (4):** `toolchain` has to move to `workspace.blood`. 0.0.25 refuses it in a member.
- **HTTP (5):** an `http.App` or `http.Exchange` handler runs synchronously on the reactor's one
  thread, so a limiter inside it would never see two requests at once. Overlap needs
  `BodyPlan.Worker` routes and a `WorkerPool`, so the adapter should wrap `http.WorkerHandler`. The
  limit can't usefully exceed the number of workers. Acquiring in `check_head` would leak: `on_close`
  isn't called if the request fails while its body is arriving.
- **Tasks (6):** a `fork` can't capture a linear type, so the limiter goes inside
  `Shared<Mutex<Limiter>>`. In a prototype using `defer`, failure, timeout and cancellation all
  returned the permit. A trap skips `defer`, but it also ends the process.

## Prior art

**Netflix concurrency-limits** (Apache-2.0), read at commit `78a74b98`. Formulas as in its source:

- *AIMD:* on a drop, or latency over a timeout, `limit * 0.9`. Otherwise `+1` if
  `inflight * 2 >= limit`.
- *Gradient2:* `gradient = clamp(1.5 * long / short, 0.5, 1)`, `new = limit * gradient + 4`, smoothed
  by 0.2. The long average weighs each sample by `2 / 601`, and is multiplied by 0.95 when it exceeds
  twice the short one. It doesn't move the limit when in-flight is under half of it.
- *Vegas:* `queue = ceil(limit * (1 - min_latency / latency))`, then raise, hold or cut by comparing
  that with multiples of `log10(limit)`.

Differences:

- Permits are checked by the compiler, and time is an argument.
- Gradient2 ignores its `didDrop` argument. Our Gradient cuts on overload.
- Used on its own, Netflix's AIMD cuts on every drop, so one burst can cut many times. Ours cuts once a
  window.
- Modes, floors for priorities and probes are part of the limiter. Arithmetic is integer only.

**DAGOR** ("Overload Control for Scaling WeChat Microservices", arXiv 1806.04075; v1, read here, is
titled "Scalable Overload Control for Large-scale Microservice Architecture"). Sections 3 to 4.2 of v1:

- It detects overload by the average time requests wait in the server's queue, above 20 ms, measured
  every second or every 2000 requests, whichever comes first (4.1).
- It sheds by a compound priority: tens of business levels, each with 128 user levels (4.2.3).
- Each window, it aims to admit 5% fewer requests if overloaded, or 1% more if not, and picks the
  level from a histogram of priorities (Algorithm 1).
- Servers send their level back with each response, so callers can shed early (4.2.4).

Differences: DAGOR sets a priority cut-off, while pricolici limits concurrency and has no queue of its
own. It also has no upstream signalling, and one shed doesn't take its user's other requests with it.

Two of its findings are warnings for this design:

- **Response time gives false positives** (4.1): it rises when something downstream is slow, though this
  server isn't overloaded. Latency is all pricolici sees, so R has this flaw. That suits a limiter in
  front of the slow dependency, and suits a whole server less well.
- **Coarse levels oscillate** (4.2.2): shedding one level fixes the overload, readmitting it brings the
  overload back, and so on. DAGOR adds 128 user levels for this. Four priorities are coarse, so this is
  the risk described under "Recovery from Shedding".

## Decisions

Accepted as proposed at the end of Phase 0.

1. **Linear limiter:** callers have to call `close`, and in return cloning is impossible.
2. **Wrong limiter:** `release` hands the permit back as `Foreign`, with `Permit.abandon` as the way
   out. Every `release` is therefore matched.
3. **`min_limit >= 4`,** so that every priority has a slot. A limit of 1 couldn't reserve anything for
   Low.
4. **Reserved slots** may sit idle. Lending them out would use capacity better, but break the promise to
   Low.
5. **Demo:** a second scenario removes workers. It was chosen before any results, and both are reported.
6. **Fixed in the demo** runs with modes and priorities on, so that only the algorithm differs, plus a
   plain Fixed for reference.
7. **Queue time:** `release` doesn't accept one yet, though DAGOR found it more reliable than latency.
   To be decided before Phase 3.
