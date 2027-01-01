# Changelog

Before 1.0, any release may change the API or the limiter's decisions. Each one names the Blood version it
needs.

## 0.2.4 (2027-01-01)

For Blood 0.0.30. The library is the same as in 0.2.3.

## 0.2.3

For Blood 0.0.28. The API and the limiter's decisions are the same as in 0.2.2.

## 0.2.2

For Blood 0.0.27. The API and the limiter's decisions are the same as in 0.2.1. Blood now wants a `source` in every
`Grant`, as in the manifest for `pricolici_http` in the README.

## 0.2.1

For Blood 0.0.26, and only that. The API and the limiter's decisions are the same as in 0.2.0.

## 0.2.0

For Blood 0.0.25, like 0.1.0. The API is the same, but the limiter decides differently: it takes less of a
healthy service's bursts for trouble.

**Changed:**

- **A few timeouts no longer end Normal.** It takes 20% overloads in a window, not 5%
  (`enter_degraded.overload` is 200, not 50). A healthy service whose requests share cores has a few
  timeouts whenever a burst arrives.
- **Nor does a short burst.** High latency counts as trouble only when 50% of requests fail or are refused,
  not 30% (`pressure` is 500, not 300, in both `enter_degraded` and `enter_shedding`).

**What it costs,** in the simulation:

- With Gradient, critical requests get up to 4.3 points fewer good answers during trouble that slows a queued
  backend, from the first change.
- They get up to 4.6 points fewer when more arrives than the backend can do, from the second.
- A fixed limit that is far too high loses up to 7.0 points of good answers when overloaded.

**Before you upgrade:**

- For the decisions of 0.1.0, use its levels:

  ```blood
  ModeConfig {
      enter_degraded: Threshold { overload: 50, latency: 2000, pressure: 300 },
      enter_shedding: Threshold { overload: 300, latency: 4000, pressure: 300 },
  }
  ```

- If your config sets `enter_shedding.overload` to 200 or less, or `enter_shedding.pressure` below 500, and
  leaves `enter_degraded` out, `Limiter.new` now refuses it with `ConfigError.Modes`. Set `enter_degraded`
  too: its overload must be below that of Shedding, and its pressure not above it.

A test with a backend that needs the processor also corrects two things said about 0.1.0:

- Modes can cost a healthy service much more than the simulation showed: 6.0 points of good answers with
  Gradient, nearly all of them Low priority. After the changes above it was 1.1, in later runs.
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
