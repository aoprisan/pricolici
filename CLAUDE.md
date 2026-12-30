# pricolici

An adaptive concurrency limiter library for Blood. Read DESIGN.md before changing behaviour.

## Hard rules

- The core has no I/O, clock, randomness, threads or host capabilities. Time is always an argument
  (`now_ns`). `caps: []` alone doesn't prove this, so `just lint` also searches for violations.
- The same inputs give the same decisions. Prefer integer or fixed-point maths; justify any float in
  DESIGN.md.
- A permit is a `linear struct`. Dropping one must be a compile error, and it must be consumed
  exactly once.
- Never trap on caller input. Handle clocks that stand still or go backwards, zero latency, overflow
  and extreme limits.
- Make no performance or production claims without a measurement in the repo.
- Shed requests never enter latency samples.
- The core has no dependencies. `verify` is a test dependency only.
- Credit prior art and state how this differs. Don't copy its code.
- If adaptive doesn't beat Fixed, say so. Never tune a scenario until it does.

## Toolchain

- Blood 0.0.27, pinned in `workspace.blood`. It is pre-alpha: don't trust memory for syntax or `std`
  names.
- Read `~/.blood/toolchains/v0.0.27/share/skill/SKILL.md` first, then `blood guide language`,
  `ownership`, `testing`, `concurrency` and `packages`.
- Look up signatures with `blood map --sig` before calling anything.
- The library is in `core/`, the shared limiter in `tasks/`, the HTTP adapter in `http/`, and the simulator
  and demo in `demo/`. The pin stays in `workspace.blood`:
  0.0.25 refuses `toolchain` in a member's manifest.
- `just results` rewrites RESULTS.md. Run it after any change to the core that could alter decisions, and
  commit whatever it says. `just judge`, `just split`, `just healthy`, `just pressure`, `just recovery`,
  `just after`, `just alarms` and `just bursts` compare fixed commits, so they only change with `demo/`. `just
  split-control` fails once the core decides differently from what they judged.
- `real/` runs the experiment with a real HTTP server. `just real`, `just real-recovery` and `just
  real-after` take 5 minutes each on an idle machine and give other numbers each time, so don't run them
  again to get better ones. If you do rerun one, commit what it says. `just real-check` checks their results
  against the counts kept in `real/`.
- `just real-cpu` does the same with queries that need the processor. It takes 70 minutes on 4 idle cores,
  and `just real-alarms` and `just real-bursts` 35 each.
- `examples/` has a program for each package. `just examples` installs them from a Git copy with the
  manifests in README.md, and catches what a workspace lets through, such as a missing capability. For a
  release, change the version in every `package.blood`, those manifests and CHANGELOG.md. Only the owner
  tags.
- `.github/workflows/check.yml` runs `just` on `main` and on pull requests. When the pin changes, change the two
  hashes there too.

## Done means

`blood check --all-errors && blood test && blood lint`, with the real summary lines shown. `just`
runs all three, plus the purity search and the compile-fail cases in `refusals/`
and `real-check`, and installs
and runs the examples.

## Phases: stop after each for review

0. Scaffold, this file, justfile, DESIGN.md. No algorithms.
1. Permits, Fixed limiter, priorities, snapshot.
2. AIMD and Gradient.
3. Modes and starvation policy.
4. Deterministic simulator and demo, in a separate workspace member.
5. HTTP adapter, as a separate package. Map Shed to 503 with Retry-After.
6. Shared limiter for concurrent tasks. Every exit path must return the permit.

## Required tests

- A `verify` model: in-flight equals outstanding permits, is never negative, and nothing is granted
  while in-flight is at or above the limit. In-flight may exceed the limit just after a cut.
- The limit stays within its configured min and max.
- Properties over arbitrary time, latency, outcome and priority sequences: no traps.
- No mode flapping when load sits exactly on a threshold.
- Low isn't starved outside Shedding, and Shedding always ends once the backend is healthy.
- The baseline recovers after a permanent latency step, up and down.
- A documented compile-fail example of a leaked permit.
