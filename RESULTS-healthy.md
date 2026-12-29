# Does a healthy service still pay for the modes?

Written by `just healthy`. Don't edit it by hand. It compares commit `ce633a2` with `f88cf73`, where latency
must last three windows before it ends Normal. The seeds (301 to 320) and loads hadn't been run before the
criteria in [DESIGN.md](DESIGN.md#the-cost-to-a-healthy-service) were committed. It is a simulation, not
production traffic.

### The three criteria

| Criterion | Old | New | |
|---|---|---|---|
| 1. Before the trouble at 800/s, Gradient against no modes | -0.8 | +0.0 | met |
| 1. Before the trouble at 950/s, Gradient against no modes | -10.0 | -2.9 | **not met** |
| 2. Fixed 20, good answers in 8 settings | | 0 wins, 0 losses | met |
| 2. Gradient, good answers in 8 settings | | 5 wins, 0 losses | met |
| 3. Fixed 20, Critical in its worst setting | | -0.5 | met |
| 3. Gradient, Critical in its worst setting | | -5.1 | **not met** |

### Fixed 20

| Setting | Good, old | new | Change, points (seeds won) | Critical, old | new | Change, points (seeds won) | Good before trouble, old | new |
|---|---|---|---|---|---|---|---|---|
| Slower, 500/s | 80.4 | 80.6 | tie +0.1 (11 of 20) | 96.4 | 96.3 | tie -0.1 (7 of 20) | 99.9 | 99.9 |
| Slower, 800/s | 72.6 | 72.9 | tie +0.2 (14 of 20) | 93.4 | 93.4 | tie +0.0 (7 of 20) | 98.5 | 98.9 |
| Slower, 950/s | 69.4 | 69.4 | tie +0.0 (7 of 20) | 89.9 | 90.1 | tie +0.2 (9 of 20) | 94.7 | 94.8 |
| Slower, 1300/s | 56.1 | 56.3 | tie +0.1 (4 of 20) | 79.1 | 78.6 | tie -0.5 (1 of 20) | 76.3 | 76.3 |
| Fewer, 500/s | 78.6 | 78.8 | tie +0.2 (7 of 20) | 99.6 | 99.5 | **loses** -0.0 (5 of 20) | 99.9 | 99.9 |
| Fewer, 800/s | 73.8 | 73.8 | tie +0.0 (8 of 20) | 99.1 | 99.1 | tie -0.0 (7 of 20) | 98.5 | 98.9 |
| Fewer, 950/s | 70.1 | 70.1 | tie -0.0 (5 of 20) | 97.4 | 97.3 | tie -0.0 (7 of 20) | 94.7 | 94.8 |
| Fewer, 1300/s | 56.3 | 56.3 | tie -0.0 (7 of 20) | 88.6 | 88.6 | tie -0.0 (7 of 20) | 76.3 | 76.3 |

### Gradient

| Setting | Good, old | new | Change, points (seeds won) | Critical, old | new | Change, points (seeds won) | Good before trouble, old | new |
|---|---|---|---|---|---|---|---|---|
| Slower, 500/s | 83.2 | 83.2 | tie +0.0 (3 of 20) | 91.4 | 91.5 | tie +0.0 (3 of 20) | 99.9 | 99.9 |
| Slower, 800/s | 76.8 | 77.0 | tie +0.2 (10 of 20) | 85.8 | 85.9 | tie +0.0 (5 of 20) | 99.0 | 99.8 |
| Slower, 950/s | 68.0 | 72.6 | **wins** +4.5 (20 of 20) | 83.7 | 83.2 | **loses** -0.5 (5 of 20) | 87.6 | 94.7 |
| Slower, 1300/s | 57.0 | 57.5 | **wins** +0.5 (18 of 20) | 78.4 | 74.3 | **loses** -4.1 (0 of 20) | 75.0 | 75.9 |
| Fewer, 500/s | 83.9 | 83.5 | tie -0.3 (6 of 20) | 95.8 | 95.8 | tie +0.0 (10 of 20) | 99.9 | 99.9 |
| Fewer, 800/s | 76.9 | 77.4 | **wins** +0.4 (15 of 20) | 92.1 | 91.3 | **loses** -0.8 (5 of 20) | 99.0 | 99.8 |
| Fewer, 950/s | 68.2 | 72.8 | **wins** +4.6 (20 of 20) | 88.3 | 87.7 | tie -0.6 (9 of 20) | 87.6 | 94.7 |
| Fewer, 1300/s | 57.0 | 57.6 | **wins** +0.6 (19 of 20) | 87.7 | 82.5 | **loses** -5.1 (5 of 20) | 75.0 | 75.9 |

### AIMD

| Setting | Good, old | new | Change, points (seeds won) | Critical, old | new | Change, points (seeds won) | Good before trouble, old | new |
|---|---|---|---|---|---|---|---|---|
| Slower, 500/s | 83.8 | 83.9 | tie +0.1 (8 of 20) | 93.6 | 93.5 | tie -0.0 (5 of 20) | 99.9 | 99.9 |
| Slower, 800/s | 78.1 | 78.1 | tie +0.0 (4 of 20) | 86.9 | 86.9 | tie +0.0 (7 of 20) | 99.8 | 99.9 |
| Slower, 950/s | 73.4 | 75.3 | **wins** +1.9 (20 of 20) | 84.4 | 84.4 | tie -0.0 (7 of 20) | 95.3 | 98.7 |
| Slower, 1300/s | 57.7 | 58.4 | **wins** +0.6 (17 of 20) | 76.9 | 75.1 | **loses** -1.8 (2 of 20) | 76.3 | 76.7 |
| Fewer, 500/s | 78.3 | 78.3 | tie -0.0 (7 of 20) | 99.3 | 99.2 | tie -0.0 (8 of 20) | 99.9 | 99.9 |
| Fewer, 800/s | 74.5 | 74.6 | tie +0.0 (6 of 20) | 98.8 | 98.8 | tie +0.0 (7 of 20) | 99.8 | 99.9 |
| Fewer, 950/s | 70.2 | 72.4 | **wins** +2.2 (20 of 20) | 98.5 | 98.3 | **loses** -0.1 (4 of 20) | 95.3 | 98.7 |
| Fewer, 1300/s | 56.1 | 56.5 | tie +0.4 (11 of 20) | 94.1 | 93.2 | **loses** -0.9 (2 of 20) | 76.3 | 76.6 |

### Fixed 100

| Setting | Good, old | new | Change, points (seeds won) | Critical, old | new | Change, points (seeds won) | Good before trouble, old | new |
|---|---|---|---|---|---|---|---|---|
| Slower, 500/s | 72.9 | 72.9 | tie +0.0 (0 of 20) | 97.5 | 97.5 | tie +0.0 (0 of 20) | 99.9 | 99.9 |
| Slower, 800/s | 70.9 | 70.9 | tie +0.0 (0 of 20) | 96.4 | 96.4 | tie +0.0 (0 of 20) | 99.9 | 99.9 |
| Slower, 950/s | 67.9 | 67.9 | tie +0.0 (1 of 20) | 95.9 | 95.9 | tie -0.0 (0 of 20) | 95.8 | 95.8 |
| Slower, 1300/s | 36.1 | 35.5 | tie -0.6 (6 of 20) | 93.0 | 93.0 | tie +0.0 (7 of 20) | 45.9 | 46.2 |
| Fewer, 500/s | 78.3 | 78.3 | tie +0.0 (0 of 20) | 98.1 | 98.1 | tie +0.0 (0 of 20) | 99.9 | 99.9 |
| Fewer, 800/s | 74.4 | 74.4 | tie +0.0 (1 of 20) | 97.0 | 97.0 | tie +0.0 (1 of 20) | 99.9 | 99.9 |
| Fewer, 950/s | 70.4 | 70.4 | tie -0.0 (1 of 20) | 96.2 | 96.2 | tie -0.0 (0 of 20) | 95.8 | 95.8 |
| Fewer, 1300/s | 37.0 | 36.6 | tie -0.3 (7 of 20) | 92.7 | 92.7 | tie +0.0 (7 of 20) | 45.9 | 46.2 |

### Gradient, no modes

| Setting | Good, old | new | Change, points (seeds won) | Critical, old | new | Change, points (seeds won) | Good before trouble, old | new |
|---|---|---|---|---|---|---|---|---|
| Slower, 500/s | 84.8 | 84.8 | tie +0.0 (0 of 20) | 88.2 | 88.2 | tie +0.0 (0 of 20) | 99.9 | 99.9 |
| Slower, 800/s | 78.0 | 78.0 | tie +0.0 (0 of 20) | 81.3 | 81.3 | tie +0.0 (0 of 20) | 99.9 | 99.9 |
| Slower, 950/s | 75.3 | 75.3 | tie +0.0 (0 of 20) | 78.9 | 78.9 | tie +0.0 (0 of 20) | 97.7 | 97.7 |
| Slower, 1300/s | 58.4 | 58.4 | tie +0.0 (0 of 20) | 66.6 | 66.6 | tie +0.0 (0 of 20) | 76.7 | 76.7 |
| Fewer, 500/s | 86.4 | 86.4 | tie +0.0 (0 of 20) | 90.1 | 90.1 | tie +0.0 (0 of 20) | 99.9 | 99.9 |
| Fewer, 800/s | 78.4 | 78.4 | tie +0.0 (0 of 20) | 81.7 | 81.7 | tie +0.0 (0 of 20) | 99.9 | 99.9 |
| Fewer, 950/s | 75.5 | 75.5 | tie +0.0 (0 of 20) | 79.4 | 79.4 | tie +0.0 (0 of 20) | 97.7 | 97.7 |
| Fewer, 1300/s | 58.7 | 58.7 | tie +0.0 (0 of 20) | 66.9 | 66.9 | tie +0.0 (0 of 20) | 76.7 | 76.7 |

### Fixed 20, no modes

| Setting | Good, old | new | Change, points (seeds won) | Critical, old | new | Change, points (seeds won) | Good before trouble, old | new |
|---|---|---|---|---|---|---|---|---|
| Slower, 500/s | 86.8 | 86.8 | tie +0.0 (0 of 20) | 89.6 | 89.6 | tie +0.0 (0 of 20) | 99.9 | 99.9 |
| Slower, 800/s | 78.3 | 78.3 | tie +0.0 (0 of 20) | 81.6 | 81.6 | tie +0.0 (0 of 20) | 98.9 | 98.9 |
| Slower, 950/s | 73.6 | 73.6 | tie +0.0 (0 of 20) | 77.7 | 77.7 | tie +0.0 (0 of 20) | 94.8 | 94.8 |
| Slower, 1300/s | 58.4 | 58.4 | tie +0.0 (0 of 20) | 65.6 | 65.6 | tie +0.0 (0 of 20) | 76.3 | 76.3 |
| Fewer, 500/s | 86.0 | 86.0 | tie +0.0 (0 of 20) | 89.3 | 89.3 | tie +0.0 (0 of 20) | 99.9 | 99.9 |
| Fewer, 800/s | 78.0 | 78.0 | tie +0.0 (0 of 20) | 81.5 | 81.5 | tie +0.0 (0 of 20) | 98.9 | 98.9 |
| Fewer, 950/s | 73.4 | 73.4 | tie +0.0 (0 of 20) | 77.5 | 77.5 | tie +0.0 (0 of 20) | 94.8 | 94.8 |
| Fewer, 1300/s | 58.2 | 58.2 | tie +0.0 (0 of 20) | 65.5 | 65.5 | tie +0.0 (0 of 20) | 76.3 | 76.3 |

