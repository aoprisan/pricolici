# Which change of modes does what?

Written by `just split`. Don't edit it by hand. "Latency" means that latency only counts under pressure, and
"room" that Shedding lets in some work that isn't critical. "Neither" is the modes of Phase 3. "Only
latency" is now the default, and "both" is `gradual_shedding: true`. The seeds (201 to 220) and loads hadn't
been run before the plan in [DESIGN.md](DESIGN.md#telling-the-two-changes-apart) was committed. Verdicts
compare with "neither", seed by seed. It is a simulation, not production traffic.

### The three criteria

| Modes | 1. Healthy: Gradient below no modes at 850/s | 2. More good: wins, losses of 8 (Fixed 20; Gradient) | 3. Critical, worst setting (Fixed 20; Gradient) |
|---|---|---|---|
| Only latency | -2.8: **not met** | 1, 0; 4, 0: **not met** | -0.3; -0.1: met |
| Only room | -8.2: **not met** | 7, 0; 5, 0: met | -4.7; -1.8: **not met** |
| Both | -2.8: **not met** | 8, 0; 5, 0: met | -6.3; -4.0: **not met** |

### What each change does to Critical in its worst setting, points

| Limiter | Latency, alone | Latency, added to room | Room, alone | Room, added to latency |
|---|---|---|---|---|
| Fixed 20 | -0.3 | -4.0 | -4.7 | -6.3 |
| Gradient | -0.1 | -2.7 | -1.8 | -4.4 |
| AIMD | -0.5 | -1.8 | -5.4 | -5.4 |
| Fixed 100 | -1.0 | -4.3 | -10.0 | -9.3 |

### Good answers, %: Fixed 20

| Setting | Neither | Only latency | Only room | Both |
|---|---|---|---|---|
| Slower, 400/s | 86.0 | 86.6 tie +0.6 (13 of 20) | 86.7 tie +0.6 (13 of 20) | 88.8 **wins** +2.7 (20 of 20) |
| Slower, 700/s | 74.9 | 74.8 tie -0.0 (0 of 20) | 77.9 **wins** +3.0 (20 of 20) | 78.5 **wins** +3.5 (20 of 20) |
| Slower, 850/s | 72.4 | 72.4 tie +0.0 (0 of 20) | 75.1 **wins** +2.6 (20 of 20) | 75.3 **wins** +2.9 (20 of 20) |
| Slower, 1800/s | 41.4 | 41.4 tie +0.0 (0 of 20) | 42.4 **wins** +1.0 (20 of 20) | 42.4 **wins** +1.0 (20 of 20) |
| Fewer, 400/s | 81.6 | 83.8 **wins** +2.1 (19 of 20) | 90.0 **wins** +8.3 (20 of 20) | 90.6 **wins** +8.9 (20 of 20) |
| Fewer, 700/s | 75.4 | 75.4 tie -0.0 (1 of 20) | 79.8 **wins** +4.3 (20 of 20) | 79.7 **wins** +4.3 (20 of 20) |
| Fewer, 850/s | 72.8 | 72.8 tie +0.0 (1 of 20) | 76.3 **wins** +3.4 (20 of 20) | 76.3 **wins** +3.4 (20 of 20) |
| Fewer, 1800/s | 42.0 | 42.0 tie -0.0 (0 of 20) | 42.3 **wins** +0.3 (16 of 20) | 42.3 **wins** +0.3 (16 of 20) |

### Good answers, %: Gradient

| Setting | Neither | Only latency | Only room | Both |
|---|---|---|---|---|
| Slower, 400/s | 86.1 | 86.2 tie +0.0 (8 of 20) | 86.5 tie +0.4 (8 of 20) | 86.5 tie +0.4 (12 of 20) |
| Slower, 700/s | 77.6 | 78.3 **wins** +0.7 (17 of 20) | 78.4 **wins** +0.8 (19 of 20) | 79.2 **wins** +1.6 (19 of 20) |
| Slower, 850/s | 71.7 | 74.8 **wins** +3.1 (20 of 20) | 72.3 tie +0.5 (13 of 20) | 75.5 **wins** +3.7 (20 of 20) |
| Slower, 1800/s | 42.0 | 42.0 tie -0.0 (0 of 20) | 42.2 **wins** +0.1 (16 of 20) | 42.2 tie +0.1 (14 of 20) |
| Fewer, 400/s | 85.5 | 86.2 tie +0.6 (13 of 20) | 90.1 **wins** +4.5 (19 of 20) | 90.3 **wins** +4.7 (20 of 20) |
| Fewer, 700/s | 77.9 | 79.1 **wins** +1.1 (17 of 20) | 79.2 **wins** +1.3 (18 of 20) | 80.4 **wins** +2.5 (20 of 20) |
| Fewer, 850/s | 72.5 | 75.3 **wins** +2.8 (19 of 20) | 73.4 **wins** +0.9 (16 of 20) | 76.3 **wins** +3.8 (20 of 20) |
| Fewer, 1800/s | 42.2 | 42.2 tie +0.0 (3 of 20) | 42.3 tie +0.1 (9 of 20) | 42.4 tie +0.1 (13 of 20) |

### Good answers, %: AIMD

| Setting | Neither | Only latency | Only room | Both |
|---|---|---|---|---|
| Slower, 400/s | 86.7 | 87.0 tie +0.2 (9 of 20) | 86.8 tie +0.1 (11 of 20) | 88.4 **wins** +1.6 (20 of 20) |
| Slower, 700/s | 79.3 | 79.6 tie +0.3 (12 of 20) | 79.3 tie +0.0 (10 of 20) | 80.2 **wins** +0.9 (19 of 20) |
| Slower, 850/s | 74.3 | 77.0 **wins** +2.7 (20 of 20) | 75.0 **wins** +0.7 (17 of 20) | 77.8 **wins** +3.5 (20 of 20) |
| Slower, 1800/s | 42.4 | 42.4 tie +0.0 (0 of 20) | 42.5 **wins** +0.0 (16 of 20) | 42.5 **wins** +0.0 (16 of 20) |
| Fewer, 400/s | 81.2 | 82.8 **wins** +1.6 (19 of 20) | 90.3 **wins** +9.1 (20 of 20) | 90.1 **wins** +8.9 (20 of 20) |
| Fewer, 700/s | 75.3 | 75.7 **wins** +0.4 (18 of 20) | 79.5 **wins** +4.1 (20 of 20) | 79.5 **wins** +4.1 (20 of 20) |
| Fewer, 850/s | 70.7 | 73.9 **wins** +3.2 (20 of 20) | 74.5 **wins** +3.8 (20 of 20) | 76.9 **wins** +6.1 (20 of 20) |
| Fewer, 1800/s | 41.3 | 41.3 tie +0.0 (5 of 20) | 41.8 **wins** +0.4 (20 of 20) | 41.8 **wins** +0.4 (20 of 20) |

### Good answers, %: Fixed 100

| Setting | Neither | Only latency | Only room | Both |
|---|---|---|---|---|
| Slower, 400/s | 76.6 | 76.6 tie +0.0 (6 of 20) | 88.6 **wins** +11.9 (20 of 20) | 89.0 **wins** +12.3 (20 of 20) |
| Slower, 700/s | 71.3 | 71.3 tie -0.0 (7 of 20) | 79.0 **wins** +7.7 (20 of 20) | 79.1 **wins** +7.7 (20 of 20) |
| Slower, 850/s | 69.6 | 70.6 **wins** +1.0 (20 of 20) | 75.9 **wins** +6.3 (20 of 20) | 76.7 **wins** +7.1 (20 of 20) |
| Slower, 1800/s | 18.5 | 18.9 **wins** +0.3 (20 of 20) | 39.4 **wins** +20.8 (20 of 20) | 39.4 **wins** +20.8 (20 of 20) |
| Fewer, 400/s | 81.5 | 81.9 tie +0.3 (13 of 20) | 89.0 **wins** +7.5 (20 of 20) | 86.1 **wins** +4.5 (20 of 20) |
| Fewer, 700/s | 75.9 | 75.4 **loses** -0.4 (0 of 20) | 78.6 **wins** +2.7 (20 of 20) | 77.0 **wins** +1.1 (20 of 20) |
| Fewer, 850/s | 72.9 | 74.0 **wins** +1.0 (20 of 20) | 75.2 **wins** +2.2 (20 of 20) | 75.0 **wins** +2.0 (20 of 20) |
| Fewer, 1800/s | 18.9 | 19.2 **wins** +0.3 (20 of 20) | 37.9 **wins** +19.0 (20 of 20) | 37.9 **wins** +19.0 (20 of 20) |

### Good answers for Critical, %: Fixed 20

| Setting | Neither | Only latency | Only room | Both |
|---|---|---|---|---|
| Slower, 400/s | 97.8 | 97.8 tie -0.0 (8 of 20) | 98.1 **wins** +0.3 (19 of 20) | 97.9 tie +0.0 (12 of 20) |
| Slower, 700/s | 94.0 | 94.1 tie +0.1 (2 of 20) | 97.5 **wins** +3.5 (20 of 20) | 97.3 **wins** +3.3 (20 of 20) |
| Slower, 850/s | 92.0 | 92.0 tie +0.0 (0 of 20) | 96.6 **wins** +4.6 (20 of 20) | 96.3 **wins** +4.2 (20 of 20) |
| Slower, 1800/s | 66.6 | 66.6 tie +0.0 (0 of 20) | 71.9 **wins** +5.2 (20 of 20) | 71.9 **wins** +5.2 (20 of 20) |
| Fewer, 400/s | 99.9 | 99.5 **loses** -0.3 (0 of 20) | 99.6 **loses** -0.2 (0 of 20) | 98.5 **loses** -1.3 (0 of 20) |
| Fewer, 700/s | 99.5 | 99.5 tie -0.0 (3 of 20) | 98.2 **loses** -1.2 (0 of 20) | 94.2 **loses** -5.2 (0 of 20) |
| Fewer, 850/s | 98.6 | 98.6 tie +0.0 (1 of 20) | 96.0 **loses** -2.6 (0 of 20) | 92.3 **loses** -6.3 (0 of 20) |
| Fewer, 1800/s | 67.7 | 67.7 tie -0.0 (0 of 20) | 62.9 **loses** -4.7 (1 of 20) | 62.4 **loses** -5.3 (0 of 20) |

### Good answers for Critical, %: Gradient

| Setting | Neither | Only latency | Only room | Both |
|---|---|---|---|---|
| Slower, 400/s | 94.5 | 94.4 tie -0.1 (6 of 20) | 94.3 tie -0.2 (2 of 20) | 94.2 tie -0.3 (4 of 20) |
| Slower, 700/s | 87.4 | 87.3 tie -0.1 (5 of 20) | 86.9 **loses** -0.5 (1 of 20) | 86.8 **loses** -0.5 (3 of 20) |
| Slower, 850/s | 85.0 | 85.0 tie +0.0 (9 of 20) | 84.4 **loses** -0.6 (2 of 20) | 84.1 **loses** -0.9 (2 of 20) |
| Slower, 1800/s | 62.8 | 62.8 tie -0.0 (0 of 20) | 61.0 **loses** -1.8 (1 of 20) | 60.9 **loses** -1.9 (0 of 20) |
| Fewer, 400/s | 98.9 | 98.9 tie -0.0 (10 of 20) | 98.8 tie -0.1 (8 of 20) | 98.0 **loses** -0.9 (0 of 20) |
| Fewer, 700/s | 91.9 | 92.1 tie +0.2 (9 of 20) | 91.9 tie -0.0 (8 of 20) | 90.3 **loses** -1.5 (4 of 20) |
| Fewer, 850/s | 90.2 | 91.0 tie +0.7 (11 of 20) | 90.7 tie +0.4 (11 of 20) | 88.5 tie -1.6 (6 of 20) |
| Fewer, 1800/s | 72.5 | 73.0 tie +0.4 (3 of 20) | 71.3 tie -1.2 (10 of 20) | 68.5 tie -4.0 (6 of 20) |

### Good answers for Critical, %: AIMD

| Setting | Neither | Only latency | Only room | Both |
|---|---|---|---|---|
| Slower, 400/s | 96.5 | 96.5 tie -0.0 (11 of 20) | 96.8 **wins** +0.2 (17 of 20) | 96.5 tie -0.0 (7 of 20) |
| Slower, 700/s | 88.8 | 88.8 tie +0.0 (8 of 20) | 89.7 **wins** +0.8 (16 of 20) | 89.2 tie +0.4 (14 of 20) |
| Slower, 850/s | 86.2 | 86.3 tie +0.0 (7 of 20) | 86.7 **wins** +0.4 (15 of 20) | 85.9 tie -0.3 (8 of 20) |
| Slower, 1800/s | 57.0 | 57.0 tie -0.0 (0 of 20) | 56.6 tie -0.4 (6 of 20) | 56.6 tie -0.4 (6 of 20) |
| Fewer, 400/s | 99.8 | 99.3 **loses** -0.5 (0 of 20) | 99.8 tie -0.0 (10 of 20) | 98.3 **loses** -1.5 (0 of 20) |
| Fewer, 700/s | 99.2 | 99.2 **loses** -0.0 (2 of 20) | 99.4 **wins** +0.1 (15 of 20) | 97.6 **loses** -1.6 (0 of 20) |
| Fewer, 850/s | 98.8 | 98.7 **loses** -0.0 (5 of 20) | 98.9 tie +0.0 (12 of 20) | 97.1 **loses** -1.7 (0 of 20) |
| Fewer, 1800/s | 78.0 | 78.0 tie +0.0 (3 of 20) | 72.5 **loses** -5.4 (0 of 20) | 72.5 **loses** -5.4 (0 of 20) |

### Good answers for Critical, %: Fixed 100

| Setting | Neither | Only latency | Only room | Both |
|---|---|---|---|---|
| Slower, 400/s | 98.2 | 97.9 **loses** -0.3 (0 of 20) | 96.9 **loses** -1.2 (0 of 20) | 96.0 **loses** -2.1 (0 of 20) |
| Slower, 700/s | 97.0 | 96.7 **loses** -0.2 (0 of 20) | 96.0 **loses** -0.9 (0 of 20) | 95.1 **loses** -1.9 (0 of 20) |
| Slower, 850/s | 96.3 | 96.2 **loses** -0.1 (4 of 20) | 95.4 **loses** -0.9 (0 of 20) | 94.7 **loses** -1.6 (0 of 20) |
| Slower, 1800/s | 91.1 | 90.9 tie -0.1 (6 of 20) | 87.3 **loses** -3.7 (0 of 20) | 87.3 **loses** -3.7 (0 of 20) |
| Fewer, 400/s | 99.8 | 98.7 **loses** -1.0 (0 of 20) | 96.9 **loses** -2.8 (0 of 20) | 92.6 **loses** -7.1 (0 of 20) |
| Fewer, 700/s | 98.3 | 97.4 **loses** -0.8 (0 of 20) | 95.0 **loses** -3.3 (0 of 20) | 90.7 **loses** -7.5 (0 of 20) |
| Fewer, 850/s | 97.1 | 96.8 **loses** -0.3 (0 of 20) | 93.9 **loses** -3.2 (0 of 20) | 90.3 **loses** -6.8 (0 of 20) |
| Fewer, 1800/s | 90.2 | 89.6 tie -0.6 (6 of 20) | 80.2 **loses** -10.0 (0 of 20) | 80.2 **loses** -10.0 (0 of 20) |

### Good answers before the trouble, %: Fixed 20

| Setting | Neither | Only latency | Only room | Both |
|---|---|---|---|---|
| Slower, 400/s | 99.9 | 99.9 | 99.9 | 99.9 |
| Slower, 700/s | 99.6 | 99.6 | 99.6 | 99.6 |
| Slower, 850/s | 98.0 | 98.0 | 98.0 | 98.0 |
| Slower, 1800/s | 55.4 | 55.4 | 55.4 | 55.4 |
| Fewer, 400/s | 99.9 | 99.9 | 99.9 | 99.9 |
| Fewer, 700/s | 99.6 | 99.6 | 99.6 | 99.6 |
| Fewer, 850/s | 98.0 | 98.0 | 98.0 | 98.0 |
| Fewer, 1800/s | 55.4 | 55.4 | 55.4 | 55.4 |

### Good answers before the trouble, %: Gradient

| Setting | Neither | Only latency | Only room | Both |
|---|---|---|---|---|
| Slower, 400/s | 99.9 | 99.9 | 99.9 | 99.9 |
| Slower, 700/s | 98.3 | 99.9 | 98.3 | 99.9 |
| Slower, 850/s | 91.5 | 96.9 | 91.5 | 96.9 |
| Slower, 1800/s | 55.2 | 55.2 | 55.2 | 55.2 |
| Fewer, 400/s | 99.9 | 99.9 | 99.9 | 99.9 |
| Fewer, 700/s | 98.3 | 99.9 | 98.3 | 99.9 |
| Fewer, 850/s | 91.5 | 96.9 | 91.5 | 96.9 |
| Fewer, 1800/s | 55.2 | 55.2 | 55.2 | 55.2 |

### Good answers before the trouble, %: AIMD

| Setting | Neither | Only latency | Only room | Both |
|---|---|---|---|---|
| Slower, 400/s | 99.9 | 99.9 | 99.9 | 99.9 |
| Slower, 700/s | 98.8 | 99.9 | 98.8 | 99.9 |
| Slower, 850/s | 93.9 | 99.7 | 94.3 | 99.7 |
| Slower, 1800/s | 55.2 | 55.2 | 55.2 | 55.2 |
| Fewer, 400/s | 99.9 | 99.9 | 99.9 | 99.9 |
| Fewer, 700/s | 98.8 | 99.9 | 98.8 | 99.9 |
| Fewer, 850/s | 93.9 | 99.7 | 94.3 | 99.7 |
| Fewer, 1800/s | 55.2 | 55.2 | 55.2 | 55.2 |

### Good answers before the trouble, %: Fixed 100

| Setting | Neither | Only latency | Only room | Both |
|---|---|---|---|---|
| Slower, 400/s | 99.9 | 99.9 | 99.9 | 99.9 |
| Slower, 700/s | 99.8 | 99.9 | 99.8 | 99.9 |
| Slower, 850/s | 97.6 | 99.9 | 98.1 | 99.9 |
| Slower, 1800/s | 22.6 | 22.9 | 52.1 | 52.1 |
| Fewer, 400/s | 99.9 | 99.9 | 99.9 | 99.9 |
| Fewer, 700/s | 99.8 | 99.9 | 99.8 | 99.9 |
| Fewer, 850/s | 97.6 | 99.9 | 98.1 | 99.9 |
| Fewer, 1800/s | 22.6 | 22.9 | 52.1 | 52.1 |
