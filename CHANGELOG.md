# Changelog

Before 1.0, any release may change the API or the limiter's decisions. Each one names the Blood version it
needs.

## Unreleased

- **Fewer false alarms.** Normal now ends at 20% overloads in a window, not 5%
  (`ModeConfig.enter_degraded.overload` is 200, not 50). A healthy service whose requests share cores has a few
  timeouts whenever a burst arrives. It helps a Fixed limit most. Critical work gets up to 4.3 points fewer good
  answers with Gradient while a queued backend is slow. Set it to 50 for the old behaviour.
- **Fewer still.** High latency now counts as trouble only when 50% of requests fail or are refused, not 30%
  (`pressure` is 500, not 300, in both `enter_degraded` and `enter_shedding`). It helps Gradient most. The
  price is that critical work gets up to 4.6 points fewer good answers when more arrives than the backend
  can do. Set both to 300 for the old behaviour.
- A config that sets `enter_shedding.overload` to 200 or less, or `enter_shedding.pressure` below 500, must
  now set the same level in `enter_degraded` too, or it is refused.

A test with a backend that needs the processor also corrects two things said about 0.1.0:

- Modes can cost a healthy service much more than the simulation showed: 6.0 points of good answers with
  Gradient, nearly all of them Low priority. After the changes above it is 1.1.
- Gradient without modes can answer more requests than a well-chosen fixed limit. It did in both settings
  here, and in four of eight in the simulation.

## 0.1.0

The first release, for Blood 0.0.25.

- **`pricolici`**, the limiter. It has no dependencies and no access to the host: you pass the time in.
  - Permits that must be given back exactly once, or the code doesn't compile.
  - Three ways to choose the limit: Fixed, AIMD and Gradient.
  - Four priorities, each with reserved slots.
  - Three modes, Normal, Degraded and Shedding, which protect critical work when the backend is in trouble.
  - A snapshot for metrics and logs.
- **`pricolici_tasks`**, one limiter for many tasks. `Gate.run` gives the permit back however the work ends.
- **`pricolici_http`**, which limits the worker routes of an `http` server and answers 503 with `Retry-After`.

Known limits:

- A well-chosen fixed limit without modes usually answers more requests than Gradient.
- With modes, it takes some seconds to recover after trouble. Gradient can recover more slowly than it should
  after about 10 s of a slow backend.
- It has been tested in simulation and on one machine, never with production traffic.
- Every Blood release may need a new version of this one.
