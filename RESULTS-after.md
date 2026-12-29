# Does a shorter wait only after Shedding speed up recovery?

Written by `just after`. Don't edit it by hand. "Old" is commit `e9636f7`, where Shedding and Degraded both
last at least 5 s. "New" is `08646b8`, where Degraded lasts at least 2 s if it follows Shedding. The seeds
(601 to 620) and loads hadn't been run before the criteria in [DESIGN.md](DESIGN.md#only-after-shedding)
were committed. It is a simulation, not production traffic.

### The three criteria

| Criterion | | |
|---|---|---|
| 1. Fixed 20, good answers in the 10 s after the trouble, mean of 6 settings | +4.3, 0 losses | met |
| 1. Gradient, good answers in the 10 s after the trouble, mean of 6 settings | +1.1, 0 losses | **not met** |
| 2. Fixed 20, good answers over the whole run in 8 settings | 8 wins, 0 losses | met |
| 2. Gradient, good answers over the whole run in 8 settings | 0 wins, 0 losses | met |
| 3. Fixed 20, Critical over the whole run in its worst setting | -0.3 | met |
| 3. Gradient, Critical over the whole run in its worst setting | -0.1 | met |

### Good answers in the 10 s after the trouble, %

| Limiter | Setting | Old | New | Change, points (seeds won) |
|---|---|---|---|---|
| Fixed 20 | Slower, 580/s | 88.5 | 92.4 | **wins** +3.8 (16 of 20) |
| Fixed 20 | Slower, 840/s | 79.6 | 82.9 | **wins** +3.2 (16 of 20) |
| Fixed 20 | Slower, 970/s | 83.7 | 86.0 | **wins** +2.3 (15 of 20) |
| Fixed 20 | Slower, 1450/s | 61.0 | 61.8 | **wins** +0.7 (17 of 20) |
| Fixed 20 | Fewer, 580/s | 73.4 | 79.0 | **wins** +5.6 (20 of 20) |
| Fixed 20 | Fewer, 840/s | 73.2 | 79.3 | **wins** +6.0 (20 of 20) |
| Fixed 20 | Fewer, 970/s | 70.3 | 75.5 | **wins** +5.2 (20 of 20) |
| Fixed 20 | Fewer, 1450/s | 52.1 | 52.7 | **wins** +0.6 (19 of 20) |
| Gradient | Slower, 580/s | 94.3 | 96.6 | **wins** +2.2 (15 of 20) |
| Gradient | Slower, 840/s | 93.2 | 96.0 | **wins** +2.7 (16 of 20) |
| Gradient | Slower, 970/s | 92.1 | 94.5 | **wins** +2.4 (15 of 20) |
| Gradient | Slower, 1450/s | 67.1 | 67.6 | tie +0.4 (12 of 20) |
| Gradient | Fewer, 580/s | 89.6 | 91.2 | tie +1.5 (14 of 20) |
| Gradient | Fewer, 840/s | 94.9 | 93.9 | tie -1.0 (7 of 20) |
| Gradient | Fewer, 970/s | 90.8 | 89.7 | tie -1.0 (12 of 20) |
| Gradient | Fewer, 1450/s | 63.4 | 63.1 | tie -0.3 (14 of 20) |
| AIMD | Slower, 580/s | 95.2 | 95.2 | tie -0.0 (5 of 20) |
| AIMD | Slower, 840/s | 95.5 | 94.0 | tie -1.5 (7 of 20) |
| AIMD | Slower, 970/s | 93.5 | 95.1 | **wins** +1.6 (15 of 20) |
| AIMD | Slower, 1450/s | 67.7 | 68.3 | tie +0.5 (13 of 20) |
| AIMD | Fewer, 580/s | 77.2 | 80.6 | **wins** +3.3 (20 of 20) |
| AIMD | Fewer, 840/s | 77.7 | 82.1 | **wins** +4.4 (20 of 20) |
| AIMD | Fewer, 970/s | 76.1 | 80.7 | **wins** +4.6 (20 of 20) |
| AIMD | Fewer, 1450/s | 57.9 | 58.1 | tie +0.1 (8 of 20) |
| Fixed 100 | Slower, 580/s | 79.6 | 79.8 | **wins** +0.2 (20 of 20) |
| Fixed 100 | Slower, 840/s | 81.5 | 82.5 | **wins** +1.0 (20 of 20) |
| Fixed 100 | Slower, 970/s | 80.5 | 80.8 | **wins** +0.3 (17 of 20) |
| Fixed 100 | Slower, 1450/s | 29.2 | 29.2 | tie +0.0 (0 of 20) |
| Fixed 100 | Fewer, 580/s | 82.6 | 82.8 | **wins** +0.2 (20 of 20) |
| Fixed 100 | Fewer, 840/s | 83.8 | 84.8 | **wins** +1.0 (20 of 20) |
| Fixed 100 | Fewer, 970/s | 81.5 | 81.9 | **wins** +0.3 (17 of 20) |
| Fixed 100 | Fewer, 1450/s | 29.1 | 29.1 | tie +0.0 (0 of 20) |
| Gradient, no modes | Slower, 580/s | 99.6 | 99.6 | tie +0.0 (0 of 20) |
| Gradient, no modes | Slower, 840/s | 98.4 | 98.4 | tie +0.0 (0 of 20) |
| Gradient, no modes | Slower, 970/s | 96.2 | 96.2 | tie +0.0 (0 of 20) |
| Gradient, no modes | Slower, 1450/s | 68.2 | 68.2 | tie +0.0 (0 of 20) |
| Gradient, no modes | Fewer, 580/s | 99.9 | 99.9 | tie +0.0 (0 of 20) |
| Gradient, no modes | Fewer, 840/s | 99.3 | 99.3 | tie +0.0 (0 of 20) |
| Gradient, no modes | Fewer, 970/s | 97.0 | 97.0 | tie +0.0 (0 of 20) |
| Gradient, no modes | Fewer, 1450/s | 68.7 | 68.7 | tie +0.0 (0 of 20) |
| Fixed 20, no modes | Slower, 580/s | 99.8 | 99.8 | tie +0.0 (0 of 20) |
| Fixed 20, no modes | Slower, 840/s | 98.2 | 98.2 | tie +0.0 (0 of 20) |
| Fixed 20, no modes | Slower, 970/s | 94.1 | 94.1 | tie +0.0 (0 of 20) |
| Fixed 20, no modes | Slower, 1450/s | 68.4 | 68.4 | tie +0.0 (0 of 20) |
| Fixed 20, no modes | Fewer, 580/s | 99.9 | 99.9 | tie +0.0 (0 of 20) |
| Fixed 20, no modes | Fewer, 840/s | 98.3 | 98.3 | tie +0.0 (0 of 20) |
| Fixed 20, no modes | Fewer, 970/s | 94.3 | 94.3 | tie +0.0 (0 of 20) |
| Fixed 20, no modes | Fewer, 1450/s | 68.6 | 68.6 | tie +0.0 (0 of 20) |

### Fixed 20

| Setting | Good, old | new | Change, points (seeds won) | Critical, old | new | Change, points (seeds won) | Good before trouble, old | new |
|---|---|---|---|---|---|---|---|---|
| Slower, 580/s | 77.1 | 77.7 | **wins** +0.5 (16 of 20) | 95.5 | 95.3 | tie -0.1 (5 of 20) | 99.9 | 99.9 |
| Slower, 840/s | 72.1 | 72.4 | **wins** +0.2 (17 of 20) | 92.4 | 92.3 | **loses** -0.0 (1 of 20) | 98.1 | 98.1 |
| Slower, 970/s | 69.3 | 69.6 | **wins** +0.2 (15 of 20) | 89.6 | 89.4 | **loses** -0.2 (1 of 20) | 94.2 | 94.2 |
| Slower, 1450/s | 50.8 | 50.9 | **wins** +0.0 (18 of 20) | 74.5 | 74.2 | **loses** -0.3 (0 of 20) | 68.7 | 68.7 |
| Fewer, 580/s | 77.1 | 77.6 | **wins** +0.4 (20 of 20) | 99.6 | 99.6 | tie +0.0 (0 of 20) | 99.9 | 99.9 |
| Fewer, 840/s | 73.1 | 73.6 | **wins** +0.5 (20 of 20) | 98.7 | 98.7 | **loses** -0.0 (0 of 20) | 98.1 | 98.1 |
| Fewer, 970/s | 69.5 | 69.9 | **wins** +0.4 (20 of 20) | 97.1 | 97.0 | **loses** -0.0 (0 of 20) | 94.2 | 94.2 |
| Fewer, 1450/s | 50.9 | 50.9 | **wins** +0.0 (16 of 20) | 84.1 | 83.8 | **loses** -0.3 (0 of 20) | 68.7 | 68.7 |

### Gradient

| Setting | Good, old | new | Change, points (seeds won) | Critical, old | new | Change, points (seeds won) | Good before trouble, old | new |
|---|---|---|---|---|---|---|---|---|
| Slower, 580/s | 80.8 | 80.9 | tie +0.0 (11 of 20) | 90.0 | 90.1 | tie +0.0 (6 of 20) | 99.9 | 99.9 |
| Slower, 840/s | 76.5 | 76.7 | tie +0.1 (14 of 20) | 84.9 | 85.0 | tie +0.0 (13 of 20) | 99.8 | 99.8 |
| Slower, 970/s | 72.9 | 73.0 | tie +0.1 (14 of 20) | 82.7 | 82.8 | tie +0.0 (12 of 20) | 95.3 | 95.3 |
| Slower, 1450/s | 51.8 | 51.9 | tie +0.0 (11 of 20) | 73.7 | 73.6 | tie -0.1 (9 of 20) | 68.2 | 68.2 |
| Fewer, 580/s | 81.5 | 81.5 | tie +0.0 (11 of 20) | 93.9 | 94.0 | tie +0.0 (12 of 20) | 99.9 | 99.9 |
| Fewer, 840/s | 76.8 | 76.7 | tie -0.0 (9 of 20) | 91.4 | 91.2 | tie -0.1 (9 of 20) | 99.8 | 99.8 |
| Fewer, 970/s | 73.3 | 73.1 | tie -0.2 (9 of 20) | 87.3 | 87.8 | tie +0.4 (9 of 20) | 95.3 | 95.3 |
| Fewer, 1450/s | 51.6 | 51.5 | tie -0.0 (9 of 20) | 86.8 | 86.9 | tie +0.0 (11 of 20) | 68.2 | 68.2 |

### AIMD

| Setting | Good, old | new | Change, points (seeds won) | Critical, old | new | Change, points (seeds won) | Good before trouble, old | new |
|---|---|---|---|---|---|---|---|---|
| Slower, 580/s | 82.0 | 82.0 | tie +0.0 (5 of 20) | 91.6 | 91.6 | tie -0.0 (5 of 20) | 99.9 | 99.9 |
| Slower, 840/s | 77.6 | 77.4 | tie -0.1 (6 of 20) | 86.0 | 86.0 | tie +0.0 (8 of 20) | 99.9 | 99.9 |
| Slower, 970/s | 74.0 | 74.3 | tie +0.2 (14 of 20) | 83.9 | 83.9 | **wins** +0.0 (15 of 20) | 97.0 | 97.0 |
| Slower, 1450/s | 52.5 | 52.6 | tie +0.0 (10 of 20) | 69.2 | 68.3 | **loses** -0.8 (5 of 20) | 68.6 | 68.6 |
| Fewer, 580/s | 77.2 | 77.5 | **wins** +0.2 (20 of 20) | 99.3 | 99.3 | tie +0.0 (0 of 20) | 99.9 | 99.9 |
| Fewer, 840/s | 74.1 | 74.5 | **wins** +0.3 (20 of 20) | 98.6 | 98.6 | tie +0.0 (0 of 20) | 99.9 | 99.9 |
| Fewer, 970/s | 71.2 | 71.6 | **wins** +0.4 (18 of 20) | 98.2 | 98.1 | tie -0.0 (7 of 20) | 97.0 | 97.0 |
| Fewer, 1450/s | 51.1 | 51.0 | tie -0.0 (11 of 20) | 88.3 | 88.3 | tie +0.0 (11 of 20) | 68.6 | 68.6 |

### Fixed 100

| Setting | Good, old | new | Change, points (seeds won) | Critical, old | new | Change, points (seeds won) | Good before trouble, old | new |
|---|---|---|---|---|---|---|---|---|
| Slower, 580/s | 72.1 | 72.1 | **wins** +0.0 (20 of 20) | 97.2 | 97.2 | tie +0.0 (0 of 20) | 99.9 | 99.9 |
| Slower, 840/s | 70.6 | 70.7 | **wins** +0.0 (20 of 20) | 96.2 | 96.2 | tie +0.0 (0 of 20) | 99.9 | 99.9 |
| Slower, 970/s | 66.2 | 66.2 | **wins** -0.0 (16 of 20) | 95.7 | 95.7 | tie -0.0 (2 of 20) | 92.4 | 92.4 |
| Slower, 1450/s | 24.1 | 24.1 | tie -0.0 (0 of 20) | 91.9 | 91.9 | tie -0.0 (1 of 20) | 30.2 | 30.1 |
| Fewer, 580/s | 77.1 | 77.1 | **wins** +0.0 (20 of 20) | 97.9 | 97.9 | tie +0.0 (0 of 20) | 99.9 | 99.9 |
| Fewer, 840/s | 74.1 | 74.2 | **wins** +0.0 (20 of 20) | 96.9 | 96.9 | tie +0.0 (0 of 20) | 99.9 | 99.9 |
| Fewer, 970/s | 68.8 | 68.7 | **wins** -0.0 (17 of 20) | 96.0 | 96.0 | tie -0.0 (3 of 20) | 92.3 | 92.4 |
| Fewer, 1450/s | 25.2 | 25.2 | tie -0.0 (0 of 20) | 91.4 | 91.4 | tie -0.0 (1 of 20) | 30.2 | 30.1 |

### Gradient, no modes

| Setting | Good, old | new | Change, points (seeds won) | Critical, old | new | Change, points (seeds won) | Good before trouble, old | new |
|---|---|---|---|---|---|---|---|---|
| Slower, 580/s | 82.5 | 82.5 | tie +0.0 (0 of 20) | 86.0 | 86.0 | tie +0.0 (0 of 20) | 99.9 | 99.9 |
| Slower, 840/s | 77.4 | 77.4 | tie +0.0 (0 of 20) | 80.6 | 80.6 | tie +0.0 (0 of 20) | 99.8 | 99.8 |
| Slower, 970/s | 74.6 | 74.6 | tie +0.0 (0 of 20) | 78.6 | 78.6 | tie +0.0 (0 of 20) | 96.8 | 96.8 |
| Slower, 1450/s | 52.5 | 52.5 | tie +0.0 (0 of 20) | 61.5 | 61.5 | tie +0.0 (0 of 20) | 68.8 | 68.8 |
| Fewer, 580/s | 83.7 | 83.7 | tie +0.0 (0 of 20) | 87.3 | 87.3 | tie +0.0 (0 of 20) | 99.9 | 99.9 |
| Fewer, 840/s | 77.8 | 77.8 | tie +0.0 (0 of 20) | 80.9 | 80.9 | tie +0.0 (0 of 20) | 99.8 | 99.8 |
| Fewer, 970/s | 74.8 | 74.8 | tie +0.0 (0 of 20) | 79.3 | 79.3 | tie +0.0 (0 of 20) | 96.8 | 96.8 |
| Fewer, 1450/s | 52.7 | 52.7 | tie +0.0 (0 of 20) | 61.4 | 61.4 | tie +0.0 (0 of 20) | 68.8 | 68.8 |

### Fixed 20, no modes

| Setting | Good, old | new | Change, points (seeds won) | Critical, old | new | Change, points (seeds won) | Good before trouble, old | new |
|---|---|---|---|---|---|---|---|---|
| Slower, 580/s | 83.9 | 83.9 | tie +0.0 (0 of 20) | 86.9 | 86.9 | tie +0.0 (0 of 20) | 99.9 | 99.9 |
| Slower, 840/s | 77.2 | 77.2 | tie +0.0 (0 of 20) | 80.4 | 80.4 | tie +0.0 (0 of 20) | 98.1 | 98.1 |
| Slower, 970/s | 73.0 | 73.0 | tie +0.0 (0 of 20) | 77.1 | 77.1 | tie +0.0 (0 of 20) | 94.2 | 94.2 |
| Slower, 1450/s | 52.6 | 52.6 | tie +0.0 (0 of 20) | 60.4 | 60.4 | tie +0.0 (0 of 20) | 68.7 | 68.7 |
| Fewer, 580/s | 83.4 | 83.4 | tie +0.0 (0 of 20) | 86.6 | 86.6 | tie +0.0 (0 of 20) | 99.9 | 99.9 |
| Fewer, 840/s | 76.9 | 76.9 | tie +0.0 (0 of 20) | 80.3 | 80.3 | tie +0.0 (0 of 20) | 98.1 | 98.1 |
| Fewer, 970/s | 72.7 | 72.7 | tie +0.0 (0 of 20) | 77.0 | 77.0 | tie +0.0 (0 of 20) | 94.2 | 94.2 |
| Fewer, 1450/s | 52.4 | 52.4 | tie +0.0 (0 of 20) | 60.3 | 60.3 | tie +0.0 (0 of 20) | 68.7 | 68.7 |

