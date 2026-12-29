# Design

Status: all six phases are built: permits, priorities, the snapshot, windows, the Fixed, AIMD and Gradient
algorithms, modes, the simulator and demo, the shared limiter, the HTTP adapter and an experiment with a
real server. Numbers marked *provisional* are starting points that nobody has measured.

## API

```blood
pub enum Priority { Critical, High, Normal, Low }
pub enum Outcome { Success, Overload, Ignored }
pub enum Mode { Normal, Degraded, Shedding }
pub enum ShedReason { LimitReached, ShareExhausted, ModeShedding, Testing }

pub linear struct Permit { /* priv */ }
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
latency, whether a drain test is running, and sheds by reason and priority. Counters
saturate.

`Config` holds an `id`, the algorithm, the initial, minimum and maximum limit, the shares, the window,
and the mode settings, where `None` means always Normal. `Limiter.new` rejects a bad one with a
`ConfigError`, so no later call has to deal with it.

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
- **A small step back**, up to `clock_slack_ns` (*provisional:* one second): zero time passes and
  the latest time stays. Concurrent callers read the clock before they take the lock, so this is
  normal.
- **A large step back:** zero time passes and the limiter restarts from the new time. Without this,
  one bogus far-future `now_ns` would freeze time and block recovery from Shedding for good.
- **Latency** is `now_ns - started_ns`, or no sample if that is zero or negative. The outcome still
  counts. Latencies are capped at one hour, which bounds the arithmetic.

One bogus far-future `now_ns` can still add an hour to a window's latency. That lifts the baseline until
it decays again.

## Numbers

Everything is `u64`; there are no floats. The limit is held in 1/65536ths, so slow growth isn't
rounded away. Ratios and shares are in thousandths. With the limit capped at 1,000,000 and latency at
one hour (under 2^42 ns), nothing overflows. The largest product is the baseline, in 1/64ths of a
nanosecond, times a tolerance of up to 10,000 thousandths: under 2^62.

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
5. A drain test has narrowed the pool, and `n` has reached its width: shed, `Testing`.
6. `n` plus everyone else's unused floors is below `L`: grant from the pool.
7. Otherwise shed, `ShareExhausted`.

**Policy:** outside Shedding, a Low request is admitted whenever Low has fewer than `floor_Low`
requests in flight and `n < L`. While the limit and mode hold steady, other priorities can't fill
Low's floor. After a cut, or on leaving Shedding, `n` may already be at or above `L`. Low then waits
for enough of that work to finish, as everyone does.

The cost is that reserved slots sit idle when their priority has no traffic.

In **Shedding**, floors are suspended. Critical is admitted up to `L`. Any other request is admitted if fewer
non-critical requests than the **room** are in flight. Otherwise it is shed, `ModeShedding`. The room is
`probe_slots` (*provisional:* 2), so nearly everything else waits until Shedding ends.

With `gradual_shedding`, which is off by default, the room starts at half the limit. After each window:

- If `SL` doesn't hold, the room halves, but never below `probe_slots`.
- Otherwise it grows by a twentieth of the limit, up to the limit. It doesn't grow during a drain test.

However wide the room, Critical keeps its floor. A drain test narrows what Critical can use, as it
narrows the pool elsewhere.

Work that isn't critical and was already in flight takes up room, so new work waits until it is done.

## Windows

`release` adds to a window, and `acquire` and `release` both first close one that is due. It is due after
`window_ns` with at least `min_samples` results, or after `window_max_ns` with at least one
(*provisional:* 100 ms, 10 and 1 s). Its time starts at its first result, so an idle spell doesn't use it
up. Only `Success` and `Overload` are results, and only `Success` adds a latency, because a timeout's
latency is the caller's timeout. Shed requests have no permit, so they can't add a latency.

The limiter keeps the latency estimates, not the algorithm, so modes will work with Fixed too.

- **Recent:** the mean latency of the last window that had a sample.
- **Baseline:** the mean of recent over the first windows, and then an exponential average over
  `baseline_windows` (*provisional:* 600). When it is over twice recent, it also loses a twentieth each
  window. While Gradient is busy, it only rises through [drain tests](#drain-tests).

A window is **busy** if in-flight reached half the limit, or if anything was shed. The second part is
needed because one priority can't use the others' reserved slots. With large shares it could never fill
half the limit, so the limit would never grow. The side effect is that one priority's demand raises the
limit for all of them. Refusals due to the mode don't count, because a higher limit wouldn't help.

## Algorithms

An algorithm sees one closed window and answers with one step. The limiter holds it to the configured
range.

```blood
priv enum Step { Stay, To(u64), Cut(u64) }
priv fn next_step(a: Algorithm, w: Closed) -> Step
```

- **Fixed** stays.
- **AIMD** adds 1 after a busy window.
- **Gradient:** `g = clamp(tolerance * baseline / recent, 0.5, 1)`. After a busy window, the limit moves a
  fifth of the way to `limit * g + headroom`. *Provisional:* tolerance 1.5 and headroom 4.

**Overload** is handled the same way by AIMD and Gradient. If at least 1% of a window's results are
overloads, the limit is multiplied by 0.9, both *provisional*. Two details matter:

- **The threshold.** Without one, a service with many requests and a rare timeout would have an overload
  in almost every window, and its limit would sink to the minimum.
- **Only work that started after the last cut counts.** Otherwise requests that outlast a window would
  cause a cut for every window they end in, all for one episode. Each permit remembers how many cuts there
  had been.

### Drain tests

Latency from our own queue looks just like a slower service. If the baseline followed both, then under
endless demand Gradient would build a queue, learn its latency, and raise the limit again, for ever. The
first version did.

So while the limiter is busy, Gradient's baseline only rises through a **drain test**, which lets in less
work and sees whether latency falls:

1. **Rest** for `test_every` windows, or that many times the recent latency if that is longer
   (*provisional:* 50, so 5 s). A test then starts after the next busy window.
2. **Drain:** the pool closes at `test_keep` of the limit (*provisional:* half). Wait until in-flight is
   down to that. Floors stay open, so no priority is locked out, and the pool never closes below their sum.
3. **Time a group:** the next requests, as many as the narrowed pool holds and at least `min_samples`.
   Once all are back, the baseline moves halfway to their mean latency.
4. **Settle** for twice the recent latency, while work from the test finishes. Until then, windows don't
   teach latency or raise the limit. Overloads still cut it.

- Requests refused only because of a test are shed as `Testing`, and the snapshot says when one is running.
- The whole group is timed because the first requests back are the fastest.
- Recent latency is still noted during a test, because the test's waits are multiples of it. Otherwise one
  absurd sample could hold a test open for hours.
- A test gives up after `window_max_ns` plus four times the recent latency, so hung work can't hold the
  pool closed. What it has by then counts only if at least half the group is back.
- `tolerance * test_keep` must be below 1. A queue's latency falls in step with the work let in, so a
  milder test would still find it tolerable. The shares can't add up to more than `test_keep`.

Measured on a simulated backend with random service times averaging 10 ms and demand at 1.5 times
capacity. It shows the second half of ten minutes, starting from a limit of 20. Ranges are over three seeds:

| Workers | | Mean limit | Mean latency | Throughput |
|---|---|---|---|---|
| 10 | Before | 3163 to 3168 | 3.1 s | 99.8 to 100% |
| 10 | With drain tests | 19 to 21 | 18 to 20 ms | 99.7 to 100% |
| 1 | Before | 2565 to 2741 | 24 to 26 s | 99.8 to 100% |
| 1 | With drain tests | 13 to 16 | 128 to 151 ms | 99.6 to 100% |

"Before" is commit `0160dc1`, run once and not kept here. `backend_tests.blood` checks the new
behaviour, also with service three times slower, 7 of 10 workers lost, and both undone.

What is left:

- **Small backends get too high a limit.** One worker needs a limit of about 1 or 2, not 13. The pool
  can't close below the floors, which take at least 4 slots, and `headroom` always pushes up by 4.
- **Several limiters in front of one backend** can hide a queue from each other: one draining alone barely
  shortens it. The core has no randomness to spread tests out, so this isn't solved, or measured.
- **Hung work** makes each test last until it gives up: about a second in every six, by default.
- **Below half the limit** the baseline still follows latency freely, so with too high a limit it can
  learn a queue before the limiter counts as busy. Tests correct that once it is busy.

## Modes

Three signals are read when a window closes:

- **O:** overloads as thousandths of the window's results.
- **R:** recent latency as thousandths of the baseline. 1000 is normal. With no latency sample in the
  window, R is ignored.
- **P,** the pressure: overloads and requests refused at the limit, as thousandths of the window's results
  and those refusals.

**R only counts under pressure.** Below, "O or R is at" a level means that O has reached the O level, or
that R has reached the R level while P has reached the P level. High latency alone isn't an overload: if the
answers still arrive and nobody is turned away, there is nothing to protect. A burst turns a few away even
when the backend is healthy, so entering Degraded by latency takes much more than a few: "Busy or
overloaded" has the measurements.

Weak evidence is left out:

- A window can only make the mode worse if it was busy or had `min_samples` results. Otherwise one timeout
  on an idle service, 100% of its window, would start Shedding.
- A window during a drain test, or while one settles, can't make the mode better, since the test lowers
  latency on purpose. Its overloads can still make it worse.

| Condition | Meaning | *Provisional* |
|---|---|---|
| `SE` | O or R is at or above its enter-Shedding threshold | O 300, R 4000, P 500 |
| `SL` | O and R are both below their leave-Shedding thresholds | O 100, R 2500, P 100 |
| `DE` | O or R is at or above its enter-Degraded threshold | O 200, R 2000, P 500 |
| `DL` | O and R are both below their leave-Degraded thresholds | O 10, R 1500, P 10 |

`Limiter.new` requires each leave threshold to be below its enter threshold, `DE` below `SE` (P may be
equal), and `DL` at or below `SL`. The lowest latency threshold must be at least 1100, because a healthy
service sits at about 1000 and Shedding would otherwise never end. So `SE` implies `DE`, `DL` implies `SL`,
and no window both enters and leaves a mode.

### Transition table

`dwell` means that the current mode has lasted at least `min_dwell_ns` (*provisional:* 5 s), or
`recovery_dwell_ns` (*provisional:* 2 s) in a Degraded that followed Shedding. "A slow recovery" says why
they differ.

| From | When a window closes | To |
|---|---|---|
| Normal | `SE` | Shedding |
| Normal | `DE`, not `SE` | Degraded |
| Normal | not `DE` | Normal |
| Degraded | `SE` | Shedding |
| Degraded | `DL` and dwell | Normal |
| Degraded | `DL`, no dwell yet | Degraded |
| Degraded | neither `SE` nor `DL` | Degraded |
| Shedding | `SL` and dwell (if gradual: and the room is back to the limit) | Degraded |
| Shedding | `SL`, but no dwell yet (if gradual: or less room) | Shedding |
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

In gradual Shedding, the room grows whether or not it is used, so it can't hold Shedding open.

### What modes cost

Refusing work protects Critical and loses good answers that the backend could have given. How much of each is
in [RESULTS.md](RESULTS.md). A good limit needs modes much less than a bad one.

**A limiter that starts during an overload** takes the queue for normal latency. Fixed at 200 in front of ten
workers then never left Normal. Gradient's drain tests correct this. Fixed and AIMD have only the overload
signal.

In Phase 3, Shedding admitted only Critical and two probes, and latency counted by itself. The comparison
below showed that this wasted capacity and shed a healthy service. Now latency only counts under pressure, and
`gradual_shedding` can let other work in.

## What latency can't tell you

**A slow service and an overloaded one look the same.** The baseline has to rise after a permanent
slowdown. Drain tests tell the two apart for Gradient, whose limit they can lower. Fixed and AIMD have
no tests, so there the baseline also rises during a long overload, and the latency signal fades. The
overload signal, O, doesn't fade.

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
high, or when the backend loses far more workers.

## The comparison

This plan was committed before the first comparison was run. Results are in [RESULTS.md](RESULTS.md).

- **Backend:** ten workers, 10 ms of service on average with exponential times, so 1000 requests/s. Up to
  200 more can wait in its queue, and beyond that it rejects at once.
- **Callers:** they arrive at random (Poisson), and don't retry. After 100 ms they give up, report
  `Overload` and return the permit. The backend doesn't notice, and still does the work.
- **Priorities:** 10% Critical, 20% High, 40% Normal and 30% Low.
- **Trouble:** a run is 40 s healthy, 40 s in trouble and 40 s healthy again. In one scenario service time
  triples; in the other, seven of ten workers disappear.
- **Load:** 300, 600, 900 and 1500 requests/s, the same traffic for every limiter, over 20 seeds.
- **Main comparison:** Gradient against Fixed at 20, both with modes, so that only the algorithm differs.
  20 is twice the workers, about the best healthy limit in the table above.
- **For reference:** AIMD, both without modes, Fixed at 100 as a limit set badly, and Fixed at 10, 15, 30
  and 50 to see whether 20 was a fair choice. Every limiter uses its default settings.
- **Main measure:** good answers, within 100 ms, over the whole run. Second: the same for Critical alone,
  which is what modes are meant to protect.
- **Winning** means having more good answers on at least 15 of the 20 seeds. Chance alone does that less
  than 5% of the time (two-sided sign test). Anything else is a tie. There are many comparisons and no
  correction for that, so a small gap that just wins isn't strong evidence.

### What it found

Good answers, in % of all requests. The verdict compares Gradient with Fixed 20, both with modes, seed by
seed:

| Trouble | Requests/s | Fixed 20 | Gradient | Verdict | Fixed 20, no modes | Gradient, no modes |
|---|---|---|---|---|---|---|
| Slower | 300 | 90.3 | 89.7 | tie | 97.5 | 93.7 |
| Slower | 600 | 76.4 | 80.0 | Gradient wins | 83.3 | 82.0 |
| Slower | 900 | 71.1 | 68.8 | Fixed wins | 75.5 | 76.5 |
| Slower | 1500 | 49.3 | 50.4 | Gradient wins | 51.0 | 50.9 |
| Fewer workers | 300 | 89.3 | 90.6 | tie | 98.1 | 97.7 |
| Fewer workers | 600 | 77.0 | 80.5 | Gradient wins | 82.9 | 83.1 |
| Fewer workers | 900 | 71.7 | 69.3 | Fixed wins | 75.2 | 76.9 |
| Fewer workers | 1500 | 49.4 | 50.1 | Gradient wins | 50.8 | 51.1 |

1. **Adaptive doesn't clearly beat a well-chosen Fixed limit.** Gradient wins four settings, loses two and
   ties two. For Critical requests it loses seven of eight.
2. **The simplest limiter did better than either.** Fixed 20 without modes has more good answers than
   Gradient with modes in all eight, by 0.6 to 7.8 points.
3. **Modes are a trade, not an improvement.** They cost 0.5 to 8.8 points of good answers, and protect
   Critical. With seven workers gone at 900 requests/s, Fixed 20 answers 98.2% of Critical requests during
   the trouble with modes, and 41.0% without.
4. **A bad Fixed limit is much worse than any of these.** Fixed 100 without modes answered almost nothing
   in time during the trouble at 600 requests/s and above. Modes rescue most of its Critical requests.
5. **Gradient with modes sheds a healthy service.** At 900 requests/s, before any trouble, it answers 88.3%
   against 99.1% without modes. Its limit settles near 40, ordinary swings in latency then reach the
   Degraded threshold, and Low loses its pool. This is a fault, not a trade.

The prediction was half right. Without modes, Gradient indeed doesn't gain when service time triples. With
modes it wins at two loads, because Fixed 20 spends more time in Shedding. Losing workers wasn't the clear
win for Gradient that it predicted either. Whether Gradient recovers from a badly chosen start wasn't
tested here, since it started at 20.

Points 2 to 4 compare averages, and "wins" was only defined against Fixed 20 with modes. These numbers are
in the RESULTS.md of commit `021729e`. For the current modes, see "With the current default".

### Judging the change of modes

The table above is from the modes of Phase 3. They were then changed in two ways: latency only counts under
pressure, and Shedding has room that shrinks and grows.

The change was checked for mistakes on the seeds and loads above. That run already hinted that criteria 1
and 3 below could fail. Neither the change nor the criteria were altered because of it. The verdict comes
from `just judge`, on seeds 101 to 120 and at 450, 750, 1200 and 2000 requests/s, which hadn't been run when
this was committed. It succeeds if:

1. **A healthy service isn't shed.** Before the trouble at 750 requests/s, Gradient with modes has within 1
   point of the good answers that it has without.
2. **There are more good answers.** Fixed 20 and Gradient, both with modes, each win at least five of the
   eight settings against their old selves, and lose at most one.
3. **Critical isn't sold for it.** Over the whole run, good answers for Critical fall by at most 2 points in
   every setting, for both.

**It failed two of the three.** All numbers are in [RESULTS-modes.md](RESULTS-modes.md).

| Criterion | Fixed 20 | Gradient | |
|---|---|---|---|
| 1. Healthy service at 750/s | | 99.9% with modes, 99.9% without | met |
| 2. Good answers | 8 wins, no losses, up to +8.6 points | 4 wins, 4 ties | **not met** by Gradient |
| 3. Critical, worst setting | -9.4 points | -3.8 points | **not met** |

- **Critical pays when workers vanish.** Fixed 20 loses 2.4 to 9.4 points of Critical there. When service
  slows down instead, its Critical gains 0.1 to 6.1.
- **Meeting criterion 1 doesn't settle the fault.** On the earlier seeds at 900 requests/s, Gradient with
  modes still answers 92.1% before the trouble, against 99.1% without. It was 88.3%.
- **A limit that is far too high hurts much less.** Fixed 100 gains 1.2 to 18.2 points of good answers, and
  loses 1.8 to 9.2 of Critical.
- **Modes are now a cheaper trade, but a weaker one.** With fewer workers at 750 requests/s, Fixed 20 with
  modes gives up 0.5 points of good answers for 11.0 of Critical. Before, it gave up 4.5 for 16.7.
- **Gradient still doesn't beat Fixed 20.** With both changes, on the earlier seeds, it wins none of the
  eight settings, ties four and loses four.

The two changes were judged together, so this doesn't say which one helped or harmed. Nothing was altered
after seeing it.

### Telling the two changes apart

`just split` runs all four combinations: neither change, each alone, and both. It uses seeds 201 to 220, and
400, 700, 850 and 1800 requests/s, none of which had been run when this was committed. 850 is there because the
fault with a healthy service showed at 900 but not at 750.

- **Which change costs Critical its answers?** One that takes more than 2 points from Critical in some setting,
  over the whole run, for Fixed 20 or Gradient, compared with neither. The table also shows each change added to
  the other, since they may interact.
- **Is one change better alone?** Each combination is held to the three criteria above, against neither, with
  the first at 850 requests/s. If exactly one change alone meets all three, that is the one to propose.
  Otherwise there is no winner.

`just split-control` checks the method: with both changes undone, today's core must give exactly the results of
Phase 3's, on the seeds of the previous comparison.

**The room costs Critical its answers. The latency change doesn't, unless the room is there too.** All
numbers are in [RESULTS-split.md](RESULTS-split.md). Critical's change in its worst setting, in points:

| Limiter | Latency, alone | Room, alone | Both |
|---|---|---|---|
| Fixed 20 | -0.3 | -4.7 | -6.3 |
| Gradient | -0.1 | -1.8 | -4.0 |

- **They interact.** Added to the room, the latency change takes up to 4.0 more points from Critical with
  Fixed 20, and 2.7 with Gradient. A likely reason, not checked, is that high latency by itself no longer
  shrinks the room.
- **There is no winner.** Neither change alone, nor both, meets all three criteria. Latency alone meets only
  the third, and room alone and both meet only the second.
- **Latency alone is close to free.** For Fixed 20, Gradient and AIMD it never loses good answers, and Critical
  loses at most 0.5 points. But it wins only one setting of eight with Fixed 20, and four with Gradient.
- **It doesn't cure the fault with a healthy service.** At 850 requests/s, Gradient with modes is 2.8 points
  below no modes before the trouble. It was 8.2. The room makes no difference to this.
- **The room gives most of the good answers,** up to 8.3 points with Fixed 20 and 20.8 with Fixed 100. When
  service slows down, it also gives Fixed 20 more answers for Critical, by 0.3 to 5.2 points. The loss comes
  when workers vanish.

After this, the room became a setting, `gradual_shedding`, off by default: it trades some of Critical's answers
for others, and protecting Critical is what modes are for. `just split-control` checks that today's core gives
exactly the results of "only latency", or of "both" with the setting on.

### With the current default

RESULTS.md has the current modes, on the seeds and loads of the first comparison. Against Fixed 20, both with
modes, Gradient now **wins six settings of eight** on good answers, by 0.9 to 4.1 points, loses one and ties
one. Three things put that in proportion:

- For Critical it loses six of eight, by up to 8.1 points, and ties two.
- Fixed 20 without modes still has more good answers than Gradient with modes in six of eight, by 0.4 to 7.4
  points. In the others, Gradient leads by 0.3 and 0.7. So Gradient wins where Shedding holds Fixed back,
  not because it finds a better limit.
- These seeds had been run before. The later fixes for a healthy service were even shaped on them, so this
  isn't an independent test of Gradient.

### The cost to a healthy service

**The fault.** Near capacity, Gradient with modes answered fewer requests than without, before anything went
wrong. On 8 healthy runs at 850 and 900 requests/s (seeds 1 to 4), a log of every window gave the cause. All 25
moves to a worse mode came from latency, none from overloads. A burst had filled the limit for one 100 ms
window, and Degraded then lasted its 5 s dwell.

**What tells a burst from trouble.** On healthy runs with seeds 1 to 6, latency stayed high for one window 22
times, for two 3 times, and never for three. In trouble, overloads usually came too, and they need no latency.
So latency must now be high for `latency_windows` (*provisional:* 3) in a row to end Normal.

**A first version was dropped.** There, latency also had to last to go from Degraded to Shedding. On the seeds
of RESULTS.md, Critical's good answers from Gradient during the trouble (1500 requests/s, three workers) fell
from 76.4% to 55.9%. Gradient keeps pulling latency down, so even in trouble it is high only in short spells.
In Degraded something is already known to be wrong, so there latency acts at once. That gave 77.1%.

**How it was judged.** `just healthy` compares the versions before and after, on seeds 301 to 320 and 500,
800, 950 and 1300 requests/s, none of which had been run when this was committed. It was to count as fixed
if all three held:

1. Before the trouble, at 800 and at 950 requests/s, Gradient with modes is at most 1 point below Gradient
   without.
2. Fixed 20 and Gradient each lose good answers in at most one setting of eight, over the whole run.
3. Critical's good answers fall by at most 2 points in any setting, for Fixed 20 and for Gradient.

**The result: it helps, but it failed two of the three.** All numbers are in
[RESULTS-healthy.md](RESULTS-healthy.md).

1. **Met at 800, not met at 950 requests/s.** There the gap shrank from 10.0 points to 2.9. A log of 8
   healthy runs at 950 shows the same cause as before, latency and no overloads: near capacity, a natural
   queue can last three windows.
2. **Met.** Gradient wins five settings and loses none, by up to 4.6 points. Fixed 20 ties all eight.
3. **Met for Fixed 20 (-0.5 at worst), not met for Gradient (-5.1).** The loss is at 1300 requests/s, mostly in
   the parts where the backend is healthy but gets 130% of what it can do: Critical falls there from 96.2% to
   90.1%. Before, single slow windows happened to keep Degraded on. Without modes it is 84.8%.

So how long latency lasts doesn't tell a busy service from an overloaded one well enough. The next section
replaced this rule.

### Busy or overloaded

**What was measured.** P in every window of Normal with high latency (R at least 2000, P at least 50), for
Gradient with the first fix, on seeds 1 to 8:

| Backend | Requests/s | Windows | P: tenth percentile | median | ninetieth |
|---|---|---|---|---|---|
| Healthy | 950 | 245 | 58 | 101 | 194 |
| Healthy | 1100 | 318 | 81 | 177 | 286 |
| Healthy | 1300 | 356 | 206 | 302 | 391 |
| 3 workers left | 950 | 68 | 635 | 714 | 826 |

So how much is refused does separate them, except for a mild overload, which looks like a busy service.

**The rule.** Every threshold has its own level of P. For entering Degraded it is now 300 (*provisional*), the
same as for Shedding. Before, it was always the O level, so 50. `latency_windows` is gone.

**How it was chosen.** Eleven rules were compared on seeds 301 to 320: acting at once from P 200, 250 or
300, and below that waiting 3, 5 or 10 windows, or never acting. Longer waits did better, and never acting
did as well or better than any wait. Never acting below P 300 did best on both the healthy service and
Critical, and met all three criteria. Those seeds were spent on choosing, so they prove nothing.

**How it was judged.** `just pressure` runs it on seeds 401 to 420 and 880, 960, 1100 and 1350 requests/s,
none of which had been run when this was committed. 1100 is there because a mild overload is where this rule is
most likely to fail. The criteria are the same three, against no fix, with the first at 880 and 960.

**The result: all three are met.** All numbers are in [RESULTS-pressure.md](RESULTS-pressure.md).

1. **Met.** Before the trouble, Gradient with modes is level with no modes at 880 requests/s (6.1 points below
   without the fix), and 0.3 points below at 960 (it was 10.2).
2. **Met.** Gradient wins six settings, by 1.3 to 6.0 points, and loses none. Fixed 20 ties all eight.
3. **Met, but narrowly.** Critical falls by 1.9 points at worst with Gradient, where 2 was allowed. That is at
   1100 requests/s, the mild overload where it was expected. Fixed 20 doesn't change.

What it doesn't do:

- **Against the first fix it isn't better everywhere.** At 1100 requests/s with three workers left, Critical
  gets 2.2 points less, though only as a tie over the seeds. At 1350 it gets up to 4.4 points more.
- **AIMD and Fixed 100 had no criteria.** AIMD gains up to 2.4 points and Critical loses up to 1.0. Fixed 100
  loses up to 1.4 points at 1100 requests/s.
- **A backend that is slow but refuses less than 30%** (since "The other half of the false alarms", 50%)
  doesn't end Normal until 5% of its results are overloads (since "False alarms", 20%). A lower
  `enter_degraded.pressure` makes it act sooner, and costs a busy service more.

Not simulated: retries, callers that use Degraded to send cheaper requests, and several limiters in front of
one backend.

## A real server

The comparison above is a simulation. The package `real/` repeats a small part of it with a real HTTP server
behind the HTTP adapter, real sockets, threads and clocks. This plan was committed before the runs that
judge it.

- **Server:** the `http` package with 160 handlers behind the adapter, on this repo's test machine (4 cores).
  Limits go no higher than 100, in the simulator's runs here too, so handlers are always free to refuse.
- **Backend:** threads that take work from a queue of 200 and sleep for as long as it takes. The simulator's
  rules hold: callers wait 100 ms, get 504 and leave their work behind, and a full queue gives 503.
- **Callers:** another process, which sends each request when it is due, however slow the server is. An answer
  is good if it is 200 and arrives within 100 ms of when the request was due.
- **Load:** 900 requests/s for 10 s healthy, 10 s in trouble (service time triples, or seven of ten workers
  disappear) and 10 s healthy again. That is shorter than the simulator's 40 s, and twice the shortest stay
  in a mode.
- **Limiters:** Fixed at 20 and Gradient, each with and without modes, on ten seeds that haven't been run: 911
  to 920. All eight settings of a seed run at the same time.
- **Beside it:** the simulator, with exactly the same arrivals, work and settings.

Timings vary between runs, so these claims are only about large effects:

1. **Modes protect Critical during trouble.** Critical gets at least 10 points more good answers with modes
   than without, and more on at least 9 of 10 seeds (chance does that about 2% of the time, two-sided).
   Checked four times: both algorithms, both kinds of trouble.
2. **Modes cost good answers overall,** with Fixed at 20: fewer over the whole run on at least 9 of 10 seeds.
3. **Modes cost a healthy service little:** at most 1.0 points before the trouble, with Gradient.
4. **The simulator is close:** in each part of each setting, the share of good answers is within 5 points of
   the server's, and that of Critical during the trouble within 10.

The runs don't count if more than 1 request in 1000 is sent over 5 ms late or gets no answer.

Practice runs on seeds 901 and 902 came first, to see whether the machine keeps up, and the limits above were
chosen after them. They matched claims 1 to 3. For claim 4, they showed that Gradient with modes can end up in
one of two places when workers disappear: the same traffic gave Critical 74% in one run and 97% in three
others, where the simulator said 77%. So that part of claim 4 may well fail.

**The result: all four hold, everywhere they were checked.** The tables are in
[RESULTS-real.md](RESULTS-real.md). No request went unanswered, and 62 of 2,164,464 were sent over 5 ms late.

- With modes, Critical got 29 to 57 points more good answers during the trouble, on all ten seeds each time.
- Modes cost Fixed at 20 5.9 and 6.7 points of good answers overall. Part of that is a slow recovery: in the
  10 s after the trouble it answered 83% and 86% in time, against 96% without modes.
- They cost a healthy Gradient 0.1 points.
- The simulator was at most 3.1 points off for all requests, and 0.9 for Critical during the trouble. Those are
  averages over ten seeds. Single runs differ much more: Gradient's Critical, with three workers left, ranged
  from 75.5% to 98.6% on the server.

**Not among the claims,** and so weaker evidence: with modes, Gradient gave more good answers overall than Fixed
at 20 (+4.7 points on 9 of 10 seeds when service slows, +3.5 on 10 of 10 when workers disappear), but served
Critical worse during the trouble (by 4.0 and 7.3 points). Fixed at 20 without modes gave more than Gradient
with them (+1.9 and +2.4, on 10 and 7 of 10 seeds). The simulator says the same of all three.

What this can't show: work that needs CPU, a network with delays or losses, or more than one server. Backend
workers sleep, and callers and server share one machine.

### A backend that needs the processor

Sleeping workers leave out what a busy server is mostly about: threads that compete for the processor. So
`real/` also has a backend that does real work. This plan was committed before the runs that judge it.

- **Work:** each request reads a range of rows from a SQLite database of 500,000 orders, with Blood's
  `bsqlite`, on the thread that handles it. The average query reads 12,000 rows, which takes about 3 ms of
  one core, and the sizes vary as in the simulator.
- **No queue and no workers.** Only the limiter decides how many queries run at once. They all share the
  processor with the HTTP server and with the refusals.
- **Nothing is cancelled.** A query whose caller gave up runs to its end, and its work is wasted.
- **Trouble:** queries read three times as many rows, as when an index is lost, or the server loses two of
  its three cores, as when a neighbour or a quota takes them.
- **Callers** have the fourth core. Only one server runs at a time, and the limiters take turns in random order.
- **Load:** 400 requests/s, for 10 s healthy, 10 s in trouble and 10 s healthy again.
- **Limiters:** Fixed at 20 and Gradient, each with and without modes. Also without modes, Fixed at 6, which is
  twice the cores, and Fixed at 100, which is far too high.

**This machine's speed isn't steady.** It is a virtual machine, and the same queries on three idle cores ran
at 420 to 1030 a second, for spells of seconds to minutes, without any stolen time showing. Practice runs at
800 and 600 requests/s therefore overloaded a "healthy" server at times, which is why the load is 400. The
speed is measured for a second just before each run, and reported.

**The question is whether the claims from the sleeping backend carry over,** so the first three are the
same, with the same limits. The fourth is new:

1. **Modes protect Critical during trouble:** at least 10 points more, on at least 9 of 10 seeds, four times.
2. **Modes cost good answers overall,** with Fixed at 20: fewer on at least 9 of 10 seeds, twice.
3. **Modes cost a healthy service little:** at most 1.0 points before the trouble, with Gradient.
4. **A sensible limit helps during trouble:** without modes, Fixed at 20 gives at least 10 points more good
   answers than Fixed at 100, on at least 9 of 10 seeds, twice.

Seeds 941 to 950 haven't been run. The runs don't count if more than 1 request in 1000 is sent over 5 ms
late or gets no answer. This rule leaves out Fixed at 100, which can use up every connection: its late requests
still count as due on time, and a real crowd of callers would only be harder on it.

The practice runs, on seeds 801 to 805, suggest that claims 2 and 3 may well fail here.

**The result: claims 1 and 4 hold. Claims 2 and 3 don't.** The tables are in
[RESULTS-real-cpu.md](RESULTS-real-cpu.md). The runs count: 19 of 1,197,510 requests were late or unanswered.

- **Modes protect Critical** by 30 to 65 points during the trouble, on all ten seeds each time.
- **Fixed at 20 is far better than 100** during the trouble, by 18 and 28 points.
- **What modes cost Fixed at 20 overall isn't clear:** 0.7 and 2.2 points, on 5 and 8 of 10 seeds. They gain 12
  and 9 points during the trouble, since refusing early wastes less work, and lose more than that outside it.
- **Modes cost a healthy Gradient 6.0 points,** not 1.0. Before the trouble, Low got 77.5% good answers with
  modes and 97.3% without. Fixed at 20 loses 5.3 points in the same way.

**Why a healthy service pays.** Eight more runs, on seeds 821 to 828 with 40 s of the healthy part, logged
the mode every 20 ms ([real/cpu-modes.txt](real/cpu-modes.txt): limiter, seed, seconds, mode, limit, in
flight, recent and baseline latency in ms). That took a copy of the server whose `/out` also gave the mode.
The limiter left Normal 28 times, 5 of them straight to Shedding, and spent 44% of the time outside it. It
happened all through the runs, so it isn't a cold start. Latency was high each time, in 24 of the 28 at
least three times the baseline, and the mode then lasted 5 s or more.

"False alarms" below finds the cause, and changes the limiter.

**Not among the claims,** and so weaker evidence:

- Gradient without modes gave the most good answers in both kinds of trouble: 6.2 and 2.9 points more than Fixed
  at 20 without modes, on 10 and 9 of 10 seeds. With the sleeping backend the gaps were 0.5 and 1.5.
- Twice the cores was too low a limit for a healthy service: Fixed at 6 answered 7 to 9 points fewer than 20. It
  did better during the trouble, by 21 and 6 points. The simulator's rule of twice the workers doesn't carry
  over to cores.

What this can't show: more than one server, a network with delays, work that waits as well as computes, or a
machine with a steady speed. Ten seconds healthy is also short next to a stay of 5 s in a mode, though in
the 40 s runs the limiter kept leaving Normal.

### False alarms

**The cause is timeouts, not slow answers.** The guess was that latency trips the limiter while it refuses
requests. A log of every window says otherwise ([real/cpu-windows.txt](real/cpu-windows.txt), seeds 830 to
833: limiter, trouble, seed, seconds, results, overloads, refused, R and the mode after it). All 11 times
that a healthy service left Normal there, at least 5% of a window's results were overloads, and latency
under pressure played no part. A window holds about 40 results, so two timeouts are enough.

**Where the timeouts come from.** Mostly larger queries, two to eight times the average, in bursts of a few
hundred ms. While 20 queries share three cores, each takes about seven times as long as alone, and an
average one already takes 5 to 7 ms. The simulator now has such a backend: cores that share everything
admitted. It shows the same fault at a steady speed, so it isn't the machine's doing. With 6 ms a query and
400 requests/s, a healthy Fixed 20 gets 99.4% good answers without modes and 94.2% with them. With 3 ms a
query there is no fault, even at 85% load: then a burst is over long before the deadline.

**What tells it from trouble** is how many time out. This is Fixed 20 without modes, from the same log:

| O at least | Healthy windows, of 971 | With one core left | With queries three times as long |
|---|---|---|---|
| 50 | 25 | 99% | 100% |
| 100 | 9 | 98% | 98% |
| 150 | 2 | 91% | 96% |
| 200 | 0 | 83% | 91% |

**The change:** `enter_degraded.overload` is now 200 (*provisional*), not 50. Real trouble still gets there
within a window or two. In the simulator 50, 100, 150, 200 and 250 were compared on seeds that had been run
before. 200 did about as well as 250 for a healthy service, and better than 150.

What those runs showed to expect:

- Gradient still pays about 5 points at 90% load on shared cores. So something else ends Normal there too.
- Fixed at 100, far too high, loses up to 6 points of good answers at full load on shared cores, and 12
  before the trouble at 1200 requests/s in front of a queue. The false alarms had protected it from itself.

**How it is judged in the simulator.** `just alarms` compares the versions before and after on seeds 701 to
720: the backend with a queue at 620, 780, 920 and 1150 requests/s, and the one with shared cores, which can
do 500, at 360, 410, 460 and 540. The criteria are those of the earlier fixes, for each backend:

1. Before the trouble, at 780 and 920, and at 360 and 410 on shared cores, Gradient with modes is at most 1
   point below Gradient without.
2. Fixed 20 and Gradient each lose good answers in at most one setting of eight, over the whole run.
3. Critical's good answers fall by at most 2 points in any setting, for Fixed 20 and for Gradient.

The first may well fail at 410, since at 400 the gap was 1.4 on the old seeds.

**How it is judged on the real server.** `just real-alarms` runs both versions, on seeds 951 to 960, with
queries that take three times as long as the trouble. The claims, for Fixed 20 and for Gradient:

1. A healthy service gets more good answers: at least 2.0 points before the trouble, on at least 9 of 10 seeds.
2. Modes cost a healthy service little: at most 1.0 points before the trouble.
3. Critical stays protected: at most 3.0 points fewer good answers during the trouble.

The runs count if at most 1 request in 1000 is late or unanswered. None of these seeds had been run when
this was committed.

**The result in the simulator: 11 of 12 criteria are met.** All numbers are in
[RESULTS-alarms.md](RESULTS-alarms.md).

- **Not met:** on shared cores at 410 requests/s, Gradient with modes is still 1.6 points below Gradient
  without. It was 5.3.
- Fixed 20 gains good answers in all eight settings on shared cores, by 0.8 to 3.7 points. Neither it nor
  Gradient loses any, on either backend.
- Critical falls by 1.9 points at worst, just inside the limit: Gradient in front of a queue.

**The result on the real server: it helps, but 4 of the 6 checks fail.** All numbers are in
[RESULTS-real-alarms.md](RESULTS-real-alarms.md). The runs count: 24 of 720,354 requests were late or
unanswered.

1. **Not met.** Before the trouble Fixed 20 gains 5.5 points, but on 8 of 10 seeds, not 9. Gradient gains
   1.1, on 6.
2. **Not met.** Modes still cost a healthy Fixed 20 2.5 points and Gradient 6.0.
3. **Met.** Critical loses 0.1 and 1.3 points during the trouble.

The machine was slower than for the last experiment, 496 queries a second instead of 603, so the load was
about 80% of what it could do, and more in slow spells. That is where the simulator shows Gradient still
paying.

**What is left is the other signal.** With the old seeds and shared cores at 450 requests/s, Gradient got
91.6% good answers before the trouble with modes, and 96.7% without. When latency under pressure could no
longer end Normal, it got 96.4%. So that rule causes the remaining false alarms, at least there. Raising the
level of overloads further changes nothing. Dropping the rule is not done here: Critical paid for it in
those runs, by up to 1.1 points, and it hasn't been judged.

**Why the change stays, though most checks on the real server fail:** in the judged runs neither main
limiter lost good answers in any setting, good answers rise on shared cores in both the simulator and the
server, and Critical keeps nearly all its protection. What it costs:

- **Critical, when a queued backend slows down.** In [RESULTS.md](RESULTS.md), where service time triples,
  Gradient gives Critical 2.5 to 4.3 points less during the trouble than before, and AIMD 1.9 to 3.3. Over
  the whole run that is within criterion 3. A lower `enter_degraded.overload` undoes it.
- **A limit that is far too high.** Fixed at 100 loses up to 7.0 points of good answers when overloaded.

### The other half of the false alarms

**The question.** After the last change, latency under pressure caused most of what modes still cost a
healthy service on shared cores. A burst makes answers slow and fills the limit, so for a window more than
30% of requests are refused.

**What was compared,** on seeds that had been run before, with both backends:

| Rule for latency | Gradient at 450/s on shared cores, before the trouble | Critical at worst, up to 850/s in front of a queue | Critical at worst, beyond capacity |
|---|---|---|---|
| P 300, as now | 91.6% (96.7% without modes) | | |
| P 400 | 94.9% | -0.4 | -4.1 |
| P 500 | 96.3% | -1.1 | -4.9 |
| P 600 | 96.4% | -3.0 | -4.8 |
| P 300, two windows in a row | 96.1% | -0.8 | -3.8 |
| P 300, three in a row | 96.4% | -1.8 | -7.2 |
| never | 96.4% | -7.7 | -16.6 |

Both columns on Critical are for Fixed 20 and Gradient, over the whole run. How long it lasts tells no more
than how much is refused, as "Busy or overloaded" found before. So the simplest is judged: P 500
(*provisional*) for entering Degraded and Shedding. Raising only Shedding's level leaves most of the cost,
and Degraded's may not be above it.

**The price.** With 10 to 20% more work than the backend can do, about that share is refused, so P stays
below 500. Then Normal goes on, where Degraded used to protect Critical. That is the case for not doing it.

**How it is judged in the simulator.** `just bursts` compares the versions before and after on seeds 721 to
740: a queue at 640, 790, 930 and 1160 requests/s, and shared cores at 370, 420, 470 and 560. The criteria
are those of "False alarms", with the first at 790, 930, 370 and 420. The third allows Critical 2 points in
every setting. **It should fail at 1160 and 560,** which are beyond capacity.

**How it is judged on the real server.** `just real-bursts` does what `just real-alarms` did, on seeds 961
to 970, with the same three claims. The first is likely to fail for Fixed 20: modes cost it only 2.5 points
now, so it can hardly gain 2.0. The second is the one that matters.

None of these seeds had been run when this was committed.

**The result in the simulator: 8 of 12 criteria are met.** All numbers are in
[RESULTS-bursts.md](RESULTS-bursts.md).

1. **Met.** Before the trouble, modes cost Gradient nothing at 420 requests/s on shared cores. It was 2.4
   points. At 470, 94% of capacity, good answers rise from 88.4% to 94.8%.
2. **Met, but for Fixed 20 in front of a queue.** It loses in two settings where one was allowed, by 0.1
   points each. On shared cores both limiters win six settings of eight and lose none.
3. **Met only for Fixed 20 in front of a queue.** Beyond capacity Critical loses 2.8 points with Fixed 20
   and 3.4 with Gradient on shared cores, and 4.6 with Gradient in front of a queue. In every setting below
   capacity it loses at most 1.0. This was expected.

**The result on the real server: 3 of 6 checks hold.** All numbers are in
[RESULTS-real-bursts.md](RESULTS-real-bursts.md). The runs count: 45 of 715,062 requests were late or
unanswered.

1. **Not met.** Before the trouble Fixed 20 gains 2.4 points on 6 of 10 seeds, and Gradient 3.8 on 7. Nine
   were needed.
2. **Met for Fixed 20,** which does 0.6 points better with modes than without, no more than noise. **Just
   missed for Gradient:** 1.1 points, where 1.0 was allowed. With the old rule it was 4.9 in the same runs.
3. **Met.** Critical loses nothing during the trouble.

**Why it stays:** false alarms hit any busy service, and this removes most of them, in the simulator and on
the server. The loss needs a backend that gets more than it can do for a long time without many timeouts. If
yours does, and critical work matters more than the rest, set both `enter_degraded.pressure` and
`enter_shedding.pressure` to 300.

## A slow recovery

After the trouble, a Fixed limit of 20 with modes took seconds to get back to normal, in the simulation and on
the real server. Both modes then lasted at least 5 s, so stepping from Shedding through Degraded could take 10.

**What was measured,** on seeds 1 to 20, for Fixed at 20 and 900 requests/s with three workers left:

| Shedding lasts | Degraded lasts | Good in the 10 s after, % | Critical good during the trouble, % |
|---|---|---|---|
| 5 s | 5 s | 72.2 | 98.3 |
| 5 s | 2 s | 77.9 | 98.3 |
| 5 s | 1 s | 79.8 | 98.3 |
| 2 s | 5 s | 77.0 | 95.5 |
| 1 s | 1 s | 93.3 | 88.5 |
| no modes | | 96.7 | 41.0 |

After the trouble it spent 2.2 s on average in Shedding, and 5.1 s in Degraded.

**Shedding's wait buys protection.** The limiter can only tell that trouble is over by letting work in, and
each try during the trouble makes Critical wait behind that work. **Degraded's wait buys little:** if the
trouble isn't over, the overload shows within a window or two, and Shedding is back.

**The first change:** each mode had its own wait, and Degraded's was 2 s. At 1 s it recovers a little faster
still, but in an overload that never ends (1500 requests/s), where Degraded does protect Critical, that cost
Critical up to 2.0 points over the run instead of 1.2. These seeds were spent on choosing, so they prove
nothing.

**How it is judged.** This was committed before the runs. `just recovery` compares it with a wait of 5 s, on
seeds 501 to 520 and at 550, 820, 980 and 1400 requests/s, none of which had been run:

1. **Faster recovery.** In the 10 s after the trouble, averaged over the six settings below 1000 requests/s,
   Fixed 20 gives at least 4.0 points more good answers and Gradient at least 2.0. Neither loses a setting.
2. **No fewer good answers overall.** Fixed 20 and Gradient each lose at most one of the eight settings.
3. **Critical keeps its protection.** Over the whole run, neither loses more than 2.0 points in any setting.

`just real-recovery` then runs both on the real server, as in "A real server", on seeds 921 to 930. Noise is
larger there, so it has only two claims, both for Fixed 20:

1. In the 10 s after the trouble, it gives at least 3.0 points more good answers, over both kinds of trouble.
2. With three workers left, Critical gets at most 3.0 points fewer during the trouble. When service slows
   instead, Critical varied from 48% to 94% between seeds, so ten seeds can't tell; that is only reported.

**The result: it failed the third.** The numbers are in [RESULTS-recovery.md](RESULTS-recovery.md) and
[RESULTS-real-recovery.md](RESULTS-real-recovery.md).

1. **Met.** Fixed 20 gives 5.7 points more after the trouble and Gradient 3.4, and neither loses a setting.
2. **Met.** Fixed 20 wins seven of eight settings by up to 0.5 points, Gradient two by up to 0.6. No losses.
3. **Not met.** With Gradient, Critical loses 4.0 points at 1400 requests/s with three workers left. With
   Fixed 20 it loses 0.4 at worst.

On the real server both claims hold: 4.2 points more after the trouble, and 0.1 fewer for Critical.

### Only after Shedding

**What went wrong,** on the same seeds 501 to 520. The demand of 1400 requests/s is more than even the healthy
backend can do, so the overload never ends. Gradient then swings between Normal and Degraded, and only in
Degraded is Critical protected. A shorter stay there cost Critical in both parts of the run, in %:

| Degraded lasts | Critical good while healthy | during the trouble | whole run |
|---|---|---|---|
| 5 s | 92.5 | 77.6 | 87.5 |
| 2 s | 91.0 | 69.0 | 83.5 |
| 2 s after Shedding, else 5 s | 92.5 | 77.3 | 87.5 |

**The change:** the shorter wait only counts on the way back from Shedding, which is what recovery is.
`min_dwell_ns` (5 s) is for everything else, and `recovery_dwell_ns` (2 s) for Degraded after Shedding.

**How it is judged.** This was committed before the runs. The three criteria and the two claims stay as they
are. `just after` uses seeds 601 to 620 and 580, 840, 970 and 1450 requests/s, and `just real-after` seeds
931 to 940, none of which had been run. On the seeds spent on choosing, Gradient's gain after the trouble
was only 2.0 points, so the first criterion may fail for it.

**The result: Fixed 20 meets everything, and Gradient misses the first criterion.** The numbers are in
[RESULTS-after.md](RESULTS-after.md) and [RESULTS-real-after.md](RESULTS-real-after.md).

1. **Met by Fixed 20,** with 4.3 points more after the trouble. **Not met by Gradient:** 1.1 points, where
   2.0 was needed. Neither loses a setting.
2. **Met.** Fixed 20 wins all eight settings, by up to 0.5 points. Gradient ties all eight.
3. **Met.** Critical loses 0.3 points at worst with Fixed 20, and 0.1 with Gradient.

On the real server both claims hold, with 4.6 points more after the trouble and 0.3 fewer for Critical. But
**Gradient got worse there when service slows:** 93.5% good after the trouble instead of 97.8%, on all ten
seeds. The simulator says the same for that traffic.

**Why.** Gradient cuts its limit, so Degraded can be enough to hold a slow backend, and Shedding may end
early in the trouble. The quick wait then leads back to Normal while the trouble lasts. Degraded returns,
now for the full 5 s, which can end later than it would have. So the length of the trouble matters. Measured
afterwards, on seeds 1 to 20, 700 and 900 requests/s and 16 lengths from 4 to 30 s, the change in good
answers in the 10 s after it:

| Limiter | Trouble | Mean of all lengths, points | Worst length | At 10 s, as on the server |
|---|---|---|---|---|
| Fixed 20 | Slower | +4.3 and +5.0 | +2.3 | +2.3 and +4.0 |
| Fixed 20 | Fewer | +6.1 and +5.8 | +5.6 | +6.0 and +5.9 |
| Gradient | Slower | +0.2 and -0.2 | -6.1 | -6.1 and -3.9 |
| Gradient | Fewer | +2.8 and +2.5 | -2.6 | +1.6 and +1.8 |

**It stays the default,** although it missed a criterion: it helps Fixed at every length, costs Critical next to
nothing, and for Gradient it helps or evens out. `recovery_dwell_ns: 5_000_000_000` turns it off, which may suit
Gradient in front of a backend that tends to slow down for about 10 s. It wasn't tuned further, since that would
fit the rule to these tests.

**What is left of the slow recovery.** With Fixed 20 and three workers left, 79% of requests are answered in
time in those 10 s at 840 requests/s, instead of 73%. Most of the rest is Shedding's 5 s, which protects
Critical.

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

## Sharing a limiter between tasks

`tasks/` is a package of its own, so the core keeps no locks. A `Gate` is a handle to a
`Shared<Mutex<Limiter>>`.

- **The mutex is held only for the limiter's arithmetic,** never while work runs. The clock is read before
  taking it, so waiting for the mutex doesn't count as latency. Times can then arrive slightly out of order,
  which the core treats as time standing still.
- **`Gate.run` takes work that returns a value,** and a failure is a `Result` inside it. In 0.0.25 a function
  can't catch whatever a callback `fails` with, so a callback that could fail would need a `defer` to return the
  permit, and couldn't tell the limiter why it failed. This way the compiler checks every exit.
- **Timeouts and cancellations** arrive as failures of the work, so they take the same path. A trap ends the
  whole process.
- **`Gate` isn't declared `linear`,** because 0.0.25 won't let tasks share a linear value. It still can't be
  dropped or cloned, since it holds one (`refusals/leaked_gate.blood`).

The cost of the mutex hasn't been measured.

## The HTTP adapter

`http/` wraps the `http.WorkerHandler` that is already provided, with a layer of the same service.

- An `http.App` or `http.Exchange` handler runs on the reactor's one thread, so a limiter there would never see
  two requests at once. Only `BodyPlan.Worker` routes overlap.
- Acquiring in `check_head` would leak: `on_close` isn't called if the request fails while its body arrives.
- A request holds its permit while its handler runs. Time in the pool's queue isn't measured (decision 7), and
  neither are sending the answer and any stream that the handler starts.
- A shed request gets a 503 with a fixed `Retry-After` (*provisional:* 1 s). The core has no randomness and the
  limiter can't predict when there will be room, so clients that obey it exactly will return together.
- The pool sheds with a 503 of its own when `max_in_flight` is reached, before the limiter is asked. The
  limiter doesn't count those.
- `Policy` is a service, not a struct of functions, because 0.0.25 doesn't count function values as shareable
  between workers.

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
- Gradient2 has the drift described under "Drain tests", which are our answer to it.
- Gradient2 ignores its `didDrop` argument. Our Gradient cuts on overload.
- Used on its own, Netflix's AIMD cuts on every drop, so one burst can cut many times. Ours needs a share
  of overloads, and cuts once for each round of work.
- Ours raises the limit once a window, where Netflix's AIMD can do so for every request.
- A shed counts as being busy.
- Modes, floors for priorities and probes are part of the limiter. Arithmetic is integer only.

Its older *GradientLimit* measures a fresh baseline now and then, and drops the limit first "to avoid
having the limit drift upwards". Drain tests share that idea.

**Envoy's adaptive concurrency filter** (Apache-2.0), from its documentation, is the closest to drain tests.
Its gradient controller periodically pins the limit to a small fixed number and measures an ideal latency.
Its newer EWMA controller doesn't, and its documentation warns of the same drift. Differences: ours keeps
part of the limit instead of a fixed number, waits for older work to drain, keeps every priority's floor
open, and moves the baseline halfway instead of replacing it. Envoy adds random jitter so that hosts don't
test at the same time. We can't, because the core has no randomness.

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
7. **No queue time in `release`,** decided before Phase 3. DAGOR found it more reliable than latency, but
   many callers can't measure the backend's queue. Adding it later may change the signature.

8. **Latency only counts under pressure,** and **gradual Shedding is a setting, off by default.** Both began as
   one change, which failed two of its three criteria. The numbers are under "Telling the two changes apart".
9. **Latency can end Normal only when 50% of requests fail or are refused.** It was 30% until "The other
   half of the false alarms". A first fix made it last three windows instead, which failed two of its three
   criteria. The numbers are under "Busy or overloaded".
10. **Degraded has a shorter wait after Shedding.** A shorter wait in all of Degraded failed a criterion,
    and this one missed one for Gradient. The numbers are under "A slow recovery".

## Open questions

1. **Do the results hold in production?** They hold with a real server and threads on one machine, at one load,
   with a backend that sleeps. Backends that need CPU, real networks and real traffic are untested.
