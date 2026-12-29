# Changelog

Before 1.0, any release may change the API or the limiter's decisions. Each one names the Blood version it
needs.

## Unreleased

No change to the packages. A test with a backend that needs the processor corrects two things said about 0.1.0:

- Modes can cost a healthy service much more than the simulation showed: 6.0 points of good answers, nearly all
  of them Low priority.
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
