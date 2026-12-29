# Does a shorter wait in Degraded speed up recovery?

Written by `just recovery`. Don't edit it by hand. "Old" is commit `e9636f7`, where Shedding and Degraded
both last at least 5 s. "New" is `67cfe02`, where Degraded lasts at least 2 s. The seeds (501 to 520) and
loads hadn't been run before the criteria in [DESIGN.md](DESIGN.md#a-slow-recovery) were committed. It is a
simulation, not production traffic.

### The three criteria

| Criterion | | |
|---|---|---|
| 1. Fixed 20, good answers in the 10 s after the trouble, mean of 6 settings | +5.7, 0 losses | met |
| 1. Gradient, good answers in the 10 s after the trouble, mean of 6 settings | +3.4, 0 losses | met |
| 2. Fixed 20, good answers over the whole run in 8 settings | 7 wins, 0 losses | met |
| 2. Gradient, good answers over the whole run in 8 settings | 2 wins, 0 losses | met |
| 3. Fixed 20, Critical over the whole run in its worst setting | -0.4 | met |
| 3. Gradient, Critical over the whole run in its worst setting | -4.0 | **not met** |

### Good answers in the 10 s after the trouble, %

| Limiter | Setting | Old | New | Change, points (seeds won) |
|---|---|---|---|---|
| Fixed 20 | Slower, 550/s | 90.0 | 95.0 | **wins** +5.0 (17 of 20) |
| Fixed 20 | Slower, 820/s | 83.5 | 90.3 | **wins** +6.8 (18 of 20) |
| Fixed 20 | Slower, 980/s | 76.6 | 82.8 | **wins** +6.2 (17 of 20) |
| Fixed 20 | Slower, 1400/s | 61.4 | 63.2 | **wins** +1.7 (16 of 20) |
| Fixed 20 | Fewer, 550/s | 71.9 | 77.5 | **wins** +5.6 (20 of 20) |
| Fixed 20 | Fewer, 820/s | 72.8 | 78.9 | **wins** +6.1 (20 of 20) |
| Fixed 20 | Fewer, 980/s | 69.6 | 74.7 | **wins** +5.0 (20 of 20) |
| Fixed 20 | Fewer, 1400/s | 55.0 | 55.9 | **wins** +0.9 (20 of 20) |
| Gradient | Slower, 550/s | 93.1 | 98.1 | **wins** +4.9 (17 of 20) |
| Gradient | Slower, 820/s | 93.0 | 97.1 | tie +4.0 (13 of 20) |
| Gradient | Slower, 980/s | 88.8 | 94.1 | **wins** +5.3 (19 of 20) |
| Gradient | Slower, 1400/s | 69.7 | 70.0 | **wins** +0.2 (16 of 20) |
| Gradient | Fewer, 550/s | 92.5 | 94.7 | tie +2.1 (14 of 20) |
| Gradient | Fewer, 820/s | 96.8 | 96.9 | tie +0.0 (13 of 20) |
| Gradient | Fewer, 980/s | 87.0 | 91.6 | tie +4.5 (14 of 20) |
| Gradient | Fewer, 1400/s | 65.1 | 69.5 | **wins** +4.4 (16 of 20) |
| AIMD | Slower, 550/s | 96.0 | 98.5 | **wins** +2.4 (18 of 20) |
| AIMD | Slower, 820/s | 95.5 | 97.9 | tie +2.3 (12 of 20) |
| AIMD | Slower, 980/s | 94.2 | 95.5 | tie +1.3 (14 of 20) |
| AIMD | Slower, 1400/s | 70.2 | 70.9 | **wins** +0.7 (17 of 20) |
| AIMD | Fewer, 550/s | 75.8 | 79.0 | **wins** +3.2 (20 of 20) |
| AIMD | Fewer, 820/s | 78.1 | 82.4 | **wins** +4.3 (20 of 20) |
| AIMD | Fewer, 980/s | 76.1 | 80.8 | **wins** +4.7 (20 of 20) |
| AIMD | Fewer, 1400/s | 59.9 | 60.4 | tie +0.5 (11 of 20) |
| Fixed 100 | Slower, 550/s | 79.0 | 79.2 | **wins** +0.2 (20 of 20) |
| Fixed 100 | Slower, 820/s | 81.7 | 82.6 | **wins** +0.9 (20 of 20) |
| Fixed 100 | Slower, 980/s | 80.3 | 78.5 | **wins** -1.8 (17 of 20) |
| Fixed 100 | Slower, 1400/s | 33.3 | 34.3 | tie +0.9 (7 of 20) |
| Fixed 100 | Fewer, 550/s | 81.8 | 82.0 | **wins** +0.1 (20 of 20) |
| Fixed 100 | Fewer, 820/s | 83.2 | 84.1 | **wins** +0.9 (20 of 20) |
| Fixed 100 | Fewer, 980/s | 80.7 | 78.4 | **wins** -2.3 (16 of 20) |
| Fixed 100 | Fewer, 1400/s | 33.6 | 34.6 | tie +0.9 (7 of 20) |
| Gradient, no modes | Slower, 550/s | 99.7 | 99.7 | tie +0.0 (0 of 20) |
| Gradient, no modes | Slower, 820/s | 98.7 | 98.7 | tie +0.0 (0 of 20) |
| Gradient, no modes | Slower, 980/s | 95.3 | 95.3 | tie +0.0 (0 of 20) |
| Gradient, no modes | Slower, 1400/s | 70.6 | 70.6 | tie +0.0 (0 of 20) |
| Gradient, no modes | Fewer, 550/s | 99.9 | 99.9 | tie +0.0 (0 of 20) |
| Gradient, no modes | Fewer, 820/s | 99.3 | 99.3 | tie +0.0 (0 of 20) |
| Gradient, no modes | Fewer, 980/s | 96.1 | 96.1 | tie +0.0 (0 of 20) |
| Gradient, no modes | Fewer, 1400/s | 71.3 | 71.3 | tie +0.0 (0 of 20) |
| Fixed 20, no modes | Slower, 550/s | 99.8 | 99.8 | tie +0.0 (0 of 20) |
| Fixed 20, no modes | Slower, 820/s | 98.5 | 98.5 | tie +0.0 (0 of 20) |
| Fixed 20, no modes | Slower, 980/s | 93.6 | 93.6 | tie +0.0 (0 of 20) |
| Fixed 20, no modes | Slower, 1400/s | 70.9 | 70.9 | tie +0.0 (0 of 20) |
| Fixed 20, no modes | Fewer, 550/s | 99.9 | 99.9 | tie +0.0 (0 of 20) |
| Fixed 20, no modes | Fewer, 820/s | 98.6 | 98.6 | tie +0.0 (0 of 20) |
| Fixed 20, no modes | Fewer, 980/s | 93.8 | 93.8 | tie +0.0 (0 of 20) |
| Fixed 20, no modes | Fewer, 1400/s | 71.1 | 71.1 | tie +0.0 (0 of 20) |

### Fixed 20

| Setting | Good, old | new | Change, points (seeds won) | Critical, old | new | Change, points (seeds won) | Good before trouble, old | new |
|---|---|---|---|---|---|---|---|---|
| Slower, 550/s | 78.5 | 78.7 | tie +0.1 (13 of 20) | 95.7 | 95.7 | tie +0.0 (7 of 20) | 99.9 | 99.9 |
| Slower, 820/s | 72.9 | 73.4 | **wins** +0.5 (18 of 20) | 92.7 | 92.6 | tie -0.0 (2 of 20) | 98.5 | 98.5 |
| Slower, 980/s | 68.7 | 69.2 | **wins** +0.5 (17 of 20) | 88.8 | 88.6 | **loses** -0.2 (2 of 20) | 93.7 | 93.7 |
| Slower, 1400/s | 52.3 | 52.5 | **wins** +0.1 (16 of 20) | 76.0 | 75.5 | **loses** -0.4 (0 of 20) | 71.1 | 71.1 |
| Fewer, 550/s | 77.5 | 78.0 | **wins** +0.4 (20 of 20) | 99.6 | 99.6 | tie +0.0 (0 of 20) | 99.9 | 99.9 |
| Fewer, 820/s | 73.5 | 74.0 | **wins** +0.5 (20 of 20) | 99.0 | 98.9 | **loses** -0.0 (0 of 20) | 98.5 | 98.5 |
| Fewer, 980/s | 69.2 | 69.7 | **wins** +0.4 (20 of 20) | 96.9 | 96.8 | **loses** -0.0 (0 of 20) | 93.7 | 93.7 |
| Fewer, 1400/s | 52.7 | 52.7 | **wins** +0.0 (19 of 20) | 85.3 | 85.0 | **loses** -0.3 (0 of 20) | 71.1 | 71.1 |

### Gradient

| Setting | Good, old | new | Change, points (seeds won) | Critical, old | new | Change, points (seeds won) | Good before trouble, old | new |
|---|---|---|---|---|---|---|---|---|
| Slower, 550/s | 81.2 | 81.6 | **wins** +0.4 (17 of 20) | 90.3 | 90.0 | tie -0.3 (6 of 20) | 99.9 | 99.9 |
| Slower, 820/s | 76.8 | 77.1 | tie +0.3 (12 of 20) | 85.5 | 85.3 | **loses** -0.1 (5 of 20) | 99.8 | 99.8 |
| Slower, 980/s | 72.6 | 73.2 | **wins** +0.6 (17 of 20) | 82.7 | 82.4 | **loses** -0.2 (4 of 20) | 95.7 | 96.1 |
| Slower, 1400/s | 53.5 | 53.6 | tie +0.0 (9 of 20) | 75.1 | 73.8 | **loses** -1.3 (0 of 20) | 70.5 | 70.5 |
| Fewer, 550/s | 82.2 | 82.2 | tie +0.0 (12 of 20) | 95.0 | 95.1 | tie +0.1 (10 of 20) | 99.9 | 99.9 |
| Fewer, 820/s | 77.5 | 77.4 | tie -0.0 (9 of 20) | 90.4 | 91.0 | tie +0.5 (12 of 20) | 99.8 | 99.8 |
| Fewer, 980/s | 72.7 | 73.3 | tie +0.5 (13 of 20) | 89.6 | 88.3 | tie -1.3 (8 of 20) | 95.7 | 96.1 |
| Fewer, 1400/s | 53.3 | 53.7 | tie +0.4 (14 of 20) | 87.5 | 83.4 | **loses** -4.0 (4 of 20) | 70.5 | 70.5 |

### AIMD

| Setting | Good, old | new | Change, points (seeds won) | Critical, old | new | Change, points (seeds won) | Good before trouble, old | new |
|---|---|---|---|---|---|---|---|---|
| Slower, 550/s | 82.8 | 83.1 | tie +0.2 (13 of 20) | 92.4 | 92.1 | **loses** -0.2 (4 of 20) | 99.9 | 99.9 |
| Slower, 820/s | 77.8 | 78.1 | tie +0.2 (11 of 20) | 86.7 | 86.4 | tie -0.2 (6 of 20) | 99.9 | 99.9 |
| Slower, 980/s | 74.3 | 74.9 | **wins** +0.5 (16 of 20) | 84.1 | 83.8 | **loses** -0.2 (4 of 20) | 97.4 | 98.2 |
| Slower, 1400/s | 54.4 | 54.4 | tie +0.0 (11 of 20) | 71.3 | 69.4 | **loses** -1.9 (2 of 20) | 71.2 | 71.2 |
| Fewer, 550/s | 77.7 | 78.0 | **wins** +0.2 (20 of 20) | 99.2 | 99.2 | tie +0.0 (0 of 20) | 99.9 | 99.9 |
| Fewer, 820/s | 74.4 | 74.8 | **wins** +0.3 (20 of 20) | 98.7 | 98.7 | tie +0.0 (0 of 20) | 99.9 | 99.9 |
| Fewer, 980/s | 71.4 | 72.2 | **wins** +0.8 (19 of 20) | 98.1 | 98.1 | **loses** -0.0 (5 of 20) | 97.4 | 98.2 |
| Fewer, 1400/s | 52.8 | 52.9 | tie +0.1 (10 of 20) | 90.1 | 88.8 | **loses** -1.2 (2 of 20) | 71.2 | 71.2 |

### Fixed 100

| Setting | Good, old | new | Change, points (seeds won) | Critical, old | new | Change, points (seeds won) | Good before trouble, old | new |
|---|---|---|---|---|---|---|---|---|
| Slower, 550/s | 72.4 | 72.4 | **wins** +0.0 (20 of 20) | 97.3 | 97.3 | tie +0.0 (0 of 20) | 99.9 | 99.9 |
| Slower, 820/s | 70.8 | 70.8 | **wins** +0.0 (20 of 20) | 96.4 | 96.4 | tie +0.0 (0 of 20) | 99.9 | 99.9 |
| Slower, 980/s | 65.2 | 64.4 | tie -0.8 (12 of 20) | 95.6 | 95.5 | **loses** -0.1 (3 of 20) | 91.5 | 91.5 |
| Slower, 1400/s | 26.6 | 26.4 | tie -0.1 (8 of 20) | 92.4 | 92.5 | tie +0.0 (13 of 20) | 33.7 | 33.4 |
| Fewer, 550/s | 77.5 | 77.6 | **wins** +0.0 (20 of 20) | 98.0 | 98.0 | tie +0.0 (0 of 20) | 99.9 | 99.9 |
| Fewer, 820/s | 74.2 | 74.3 | **wins** +0.0 (20 of 20) | 97.0 | 97.0 | tie +0.0 (0 of 20) | 99.9 | 99.9 |
| Fewer, 980/s | 67.6 | 67.1 | tie -0.4 (12 of 20) | 96.0 | 95.8 | **loses** -0.1 (2 of 20) | 91.5 | 91.5 |
| Fewer, 1400/s | 27.8 | 27.6 | tie -0.1 (6 of 20) | 92.1 | 92.1 | tie +0.0 (11 of 20) | 33.7 | 33.4 |

### Gradient, no modes

| Setting | Good, old | new | Change, points (seeds won) | Critical, old | new | Change, points (seeds won) | Good before trouble, old | new |
|---|---|---|---|---|---|---|---|---|
| Slower, 550/s | 83.4 | 83.4 | tie +0.0 (0 of 20) | 86.7 | 86.7 | tie +0.0 (0 of 20) | 99.9 | 99.9 |
| Slower, 820/s | 77.7 | 77.7 | tie +0.0 (0 of 20) | 81.1 | 81.1 | tie +0.0 (0 of 20) | 99.8 | 99.8 |
| Slower, 980/s | 74.1 | 74.1 | tie +0.0 (0 of 20) | 78.3 | 78.3 | tie +0.0 (0 of 20) | 96.4 | 96.4 |
| Slower, 1400/s | 54.3 | 54.3 | tie +0.0 (0 of 20) | 63.1 | 63.1 | tie +0.0 (0 of 20) | 71.2 | 71.2 |
| Fewer, 550/s | 84.6 | 84.6 | tie +0.0 (0 of 20) | 88.2 | 88.2 | tie +0.0 (0 of 20) | 99.9 | 99.9 |
| Fewer, 820/s | 78.1 | 78.1 | tie +0.0 (0 of 20) | 81.5 | 81.5 | tie +0.0 (0 of 20) | 99.8 | 99.8 |
| Fewer, 980/s | 74.5 | 74.5 | tie +0.0 (0 of 20) | 78.9 | 78.9 | tie +0.0 (0 of 20) | 96.4 | 96.4 |
| Fewer, 1400/s | 54.6 | 54.6 | tie +0.0 (0 of 20) | 63.4 | 63.4 | tie +0.0 (0 of 20) | 71.2 | 71.2 |

### Fixed 20, no modes

| Setting | Good, old | new | Change, points (seeds won) | Critical, old | new | Change, points (seeds won) | Good before trouble, old | new |
|---|---|---|---|---|---|---|---|---|
| Slower, 550/s | 84.9 | 84.9 | tie +0.0 (0 of 20) | 87.6 | 87.6 | tie +0.0 (0 of 20) | 99.9 | 99.9 |
| Slower, 820/s | 77.8 | 77.8 | tie +0.0 (0 of 20) | 81.2 | 81.2 | tie +0.0 (0 of 20) | 98.5 | 98.5 |
| Slower, 980/s | 72.7 | 72.7 | tie +0.0 (0 of 20) | 77.1 | 77.1 | tie +0.0 (0 of 20) | 93.8 | 93.8 |
| Slower, 1400/s | 54.4 | 54.4 | tie +0.0 (0 of 20) | 62.1 | 62.1 | tie +0.0 (0 of 20) | 71.1 | 71.1 |
| Fewer, 550/s | 84.3 | 84.3 | tie +0.0 (0 of 20) | 87.5 | 87.5 | tie +0.0 (0 of 20) | 99.9 | 99.9 |
| Fewer, 820/s | 77.5 | 77.5 | tie +0.0 (0 of 20) | 81.1 | 81.1 | tie +0.0 (0 of 20) | 98.5 | 98.5 |
| Fewer, 980/s | 72.4 | 72.4 | tie +0.0 (0 of 20) | 76.9 | 76.9 | tie +0.0 (0 of 20) | 93.8 | 93.8 |
| Fewer, 1400/s | 54.2 | 54.2 | tie +0.0 (0 of 20) | 62.0 | 62.0 | tie +0.0 (0 of 20) | 71.1 | 71.1 |

