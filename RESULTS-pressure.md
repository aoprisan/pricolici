# Does how much is refused tell a busy service from an overloaded one?

Written by `just pressure`. Don't edit it by hand. In commit `bcc9f73`, latency can end Normal only while at
least 30% of the requests fail or are refused at the limit. "No fix" is `ce633a2`, and "the first fix" is
`f88cf73`, where latency had to last three windows. The seeds (401 to 420) and loads hadn't been run before
the criteria in [DESIGN.md](DESIGN.md#busy-or-overloaded) were committed. It is a simulation, not production
traffic.

## Against no fix

### The three criteria

| Criterion | Old | New | |
|---|---|---|---|
| 1. Before the trouble at 880/s, Gradient against no modes | -6.1 | +0.0 | met |
| 1. Before the trouble at 960/s, Gradient against no modes | -10.2 | -0.3 | met |
| 2. Fixed 20, good answers in 8 settings | | 0 wins, 0 losses | met |
| 2. Gradient, good answers in 8 settings | | 6 wins, 0 losses | met |
| 3. Fixed 20, Critical in its worst setting | | +0.0 | met |
| 3. Gradient, Critical in its worst setting | | -1.9 | met |

### Fixed 20

| Setting | Good, old | new | Change, points (seeds won) | Critical, old | new | Change, points (seeds won) | Good before trouble, old | new |
|---|---|---|---|---|---|---|---|---|
| Slower, 880/s | 71.5 | 71.5 | tie +0.0 (0 of 20) | 91.7 | 91.7 | tie +0.0 (0 of 20) | 97.3 | 97.3 |
| Slower, 960/s | 69.3 | 69.3 | tie +0.0 (0 of 20) | 89.7 | 89.7 | tie +0.0 (0 of 20) | 94.5 | 94.5 |
| Slower, 1100/s | 64.5 | 64.5 | tie +0.0 (0 of 20) | 85.4 | 85.4 | tie +0.0 (0 of 20) | 87.6 | 87.6 |
| Slower, 1350/s | 54.4 | 54.4 | tie +0.0 (0 of 20) | 77.0 | 77.0 | tie +0.0 (0 of 20) | 73.5 | 73.5 |
| Fewer, 880/s | 72.1 | 72.2 | tie +0.0 (2 of 20) | 98.4 | 98.4 | tie -0.0 (0 of 20) | 97.3 | 97.3 |
| Fewer, 960/s | 69.8 | 69.8 | tie +0.0 (0 of 20) | 97.2 | 97.2 | tie +0.0 (0 of 20) | 94.5 | 94.5 |
| Fewer, 1100/s | 64.6 | 64.6 | tie +0.0 (0 of 20) | 94.1 | 94.1 | tie +0.0 (0 of 20) | 87.6 | 87.6 |
| Fewer, 1350/s | 54.5 | 54.5 | tie +0.0 (0 of 20) | 87.0 | 87.0 | tie +0.0 (0 of 20) | 73.5 | 73.5 |

### Gradient

| Setting | Good, old | new | Change, points (seeds won) | Critical, old | new | Change, points (seeds won) | Good before trouble, old | new |
|---|---|---|---|---|---|---|---|---|
| Slower, 880/s | 72.7 | 75.9 | **wins** +3.1 (20 of 20) | 84.9 | 84.7 | tie -0.1 (10 of 20) | 93.3 | 99.5 |
| Slower, 960/s | 67.6 | 73.6 | **wins** +6.0 (20 of 20) | 83.4 | 82.9 | **loses** -0.5 (2 of 20) | 87.1 | 96.9 |
| Slower, 1100/s | 63.6 | 64.9 | **wins** +1.3 (18 of 20) | 81.9 | 80.4 | **loses** -1.5 (2 of 20) | 82.8 | 85.2 |
| Slower, 1350/s | 55.1 | 55.0 | tie -0.1 (8 of 20) | 76.7 | 76.7 | tie +0.0 (7 of 20) | 72.6 | 72.5 |
| Fewer, 880/s | 73.0 | 76.0 | **wins** +2.9 (20 of 20) | 90.3 | 90.1 | tie -0.1 (11 of 20) | 93.3 | 99.5 |
| Fewer, 960/s | 67.8 | 73.7 | **wins** +5.8 (20 of 20) | 89.1 | 88.5 | tie -0.6 (8 of 20) | 87.1 | 96.9 |
| Fewer, 1100/s | 63.8 | 65.2 | **wins** +1.3 (18 of 20) | 87.8 | 85.9 | **loses** -1.9 (5 of 20) | 82.8 | 85.2 |
| Fewer, 1350/s | 55.1 | 55.1 | tie +0.0 (9 of 20) | 87.5 | 86.3 | tie -1.2 (9 of 20) | 72.6 | 72.5 |

### AIMD

| Setting | Good, old | new | Change, points (seeds won) | Critical, old | new | Change, points (seeds won) | Good before trouble, old | new |
|---|---|---|---|---|---|---|---|---|
| Slower, 880/s | 76.4 | 77.1 | **wins** +0.7 (16 of 20) | 85.7 | 85.6 | tie -0.0 (3 of 20) | 98.8 | 99.9 |
| Slower, 960/s | 72.6 | 74.6 | **wins** +1.9 (19 of 20) | 84.5 | 84.4 | tie -0.0 (11 of 20) | 93.4 | 97.3 |
| Slower, 1100/s | 66.0 | 66.9 | **wins** +0.8 (16 of 20) | 82.4 | 81.4 | **loses** -0.9 (3 of 20) | 86.5 | 88.3 |
| Slower, 1350/s | 56.1 | 56.0 | **loses** -0.1 (4 of 20) | 74.1 | 74.0 | tie -0.1 (9 of 20) | 73.8 | 73.8 |
| Fewer, 880/s | 73.3 | 73.9 | **wins** +0.5 (15 of 20) | 98.6 | 98.6 | tie -0.0 (2 of 20) | 98.8 | 99.9 |
| Fewer, 960/s | 69.6 | 72.0 | **wins** +2.4 (20 of 20) | 98.4 | 98.2 | **loses** -0.1 (2 of 20) | 93.4 | 97.3 |
| Fewer, 1100/s | 64.0 | 64.1 | tie +0.0 (13 of 20) | 97.8 | 96.8 | **loses** -1.0 (0 of 20) | 86.5 | 88.3 |
| Fewer, 1350/s | 53.9 | 53.4 | tie -0.5 (6 of 20) | 91.9 | 91.7 | tie -0.1 (7 of 20) | 73.8 | 73.8 |

### Fixed 100

| Setting | Good, old | new | Change, points (seeds won) | Critical, old | new | Change, points (seeds won) | Good before trouble, old | new |
|---|---|---|---|---|---|---|---|---|
| Slower, 880/s | 70.5 | 70.5 | tie -0.0 (0 of 20) | 96.1 | 96.1 | tie -0.0 (0 of 20) | 99.9 | 99.9 |
| Slower, 960/s | 67.3 | 67.3 | tie -0.0 (0 of 20) | 95.8 | 95.8 | tie -0.0 (0 of 20) | 95.6 | 95.6 |
| Slower, 1100/s | 52.2 | 50.9 | tie -1.3 (3 of 20) | 94.7 | 94.8 | tie +0.0 (5 of 20) | 71.0 | 69.5 |
| Slower, 1350/s | 29.8 | 29.8 | tie +0.0 (4 of 20) | 92.7 | 92.7 | tie +0.0 (3 of 20) | 38.0 | 38.0 |
| Fewer, 880/s | 73.7 | 73.7 | tie +0.0 (0 of 20) | 96.6 | 96.6 | tie +0.0 (0 of 20) | 99.9 | 99.9 |
| Fewer, 960/s | 70.1 | 70.1 | tie -0.0 (0 of 20) | 96.2 | 96.2 | tie -0.0 (0 of 20) | 95.6 | 95.6 |
| Fewer, 1100/s | 54.4 | 53.0 | **loses** -1.4 (1 of 20) | 94.9 | 94.9 | tie -0.0 (2 of 20) | 71.0 | 69.5 |
| Fewer, 1350/s | 31.2 | 31.2 | tie -0.0 (1 of 20) | 92.4 | 92.4 | tie -0.0 (2 of 20) | 38.0 | 38.0 |

### Gradient, no modes

| Setting | Good, old | new | Change, points (seeds won) | Critical, old | new | Change, points (seeds won) | Good before trouble, old | new |
|---|---|---|---|---|---|---|---|---|
| Slower, 880/s | 77.0 | 77.0 | tie +0.0 (0 of 20) | 80.3 | 80.3 | tie +0.0 (0 of 20) | 99.5 | 99.5 |
| Slower, 960/s | 75.1 | 75.1 | tie +0.0 (0 of 20) | 79.0 | 79.0 | tie +0.0 (0 of 20) | 97.3 | 97.3 |
| Slower, 1100/s | 68.3 | 68.3 | tie +0.0 (0 of 20) | 74.1 | 74.1 | tie +0.0 (0 of 20) | 88.9 | 88.9 |
| Slower, 1350/s | 56.3 | 56.3 | tie +0.0 (0 of 20) | 64.9 | 64.9 | tie +0.0 (0 of 20) | 73.6 | 73.6 |
| Fewer, 880/s | 77.3 | 77.3 | tie +0.0 (0 of 20) | 80.5 | 80.5 | tie +0.0 (0 of 20) | 99.5 | 99.5 |
| Fewer, 960/s | 75.2 | 75.2 | tie +0.0 (0 of 20) | 79.5 | 79.5 | tie +0.0 (0 of 20) | 97.3 | 97.3 |
| Fewer, 1100/s | 68.5 | 68.5 | tie +0.0 (0 of 20) | 74.6 | 74.6 | tie +0.0 (0 of 20) | 88.9 | 88.9 |
| Fewer, 1350/s | 56.5 | 56.5 | tie +0.0 (0 of 20) | 65.1 | 65.1 | tie +0.0 (0 of 20) | 73.6 | 73.6 |

### Fixed 20, no modes

| Setting | Good, old | new | Change, points (seeds won) | Critical, old | new | Change, points (seeds won) | Good before trouble, old | new |
|---|---|---|---|---|---|---|---|---|
| Slower, 880/s | 76.1 | 76.1 | tie +0.0 (0 of 20) | 79.8 | 79.8 | tie +0.0 (0 of 20) | 97.3 | 97.3 |
| Slower, 960/s | 73.3 | 73.3 | tie +0.0 (0 of 20) | 77.6 | 77.6 | tie +0.0 (0 of 20) | 94.5 | 94.5 |
| Slower, 1100/s | 67.4 | 67.4 | tie +0.0 (0 of 20) | 72.9 | 72.9 | tie +0.0 (0 of 20) | 87.6 | 87.6 |
| Slower, 1350/s | 56.3 | 56.3 | tie +0.0 (0 of 20) | 64.0 | 64.0 | tie +0.0 (0 of 20) | 73.5 | 73.5 |
| Fewer, 880/s | 75.8 | 75.8 | tie +0.0 (0 of 20) | 79.6 | 79.6 | tie +0.0 (0 of 20) | 97.3 | 97.3 |
| Fewer, 960/s | 73.1 | 73.1 | tie +0.0 (0 of 20) | 77.5 | 77.5 | tie +0.0 (0 of 20) | 94.5 | 94.5 |
| Fewer, 1100/s | 67.2 | 67.2 | tie +0.0 (0 of 20) | 72.8 | 72.8 | tie +0.0 (0 of 20) | 87.6 | 87.6 |
| Fewer, 1350/s | 56.1 | 56.1 | tie +0.0 (0 of 20) | 63.8 | 63.8 | tie +0.0 (0 of 20) | 73.5 | 73.5 |

## Against the first fix

### The three criteria

| Criterion | Old | New | |
|---|---|---|---|
| 1. Before the trouble at 880/s, Gradient against no modes | -0.1 | +0.0 | met |
| 1. Before the trouble at 960/s, Gradient against no modes | -3.4 | -0.3 | met |
| 2. Fixed 20, good answers in 8 settings | | 2 wins, 0 losses | met |
| 2. Gradient, good answers in 8 settings | | 2 wins, 1 losses | met |
| 3. Fixed 20, Critical in its worst setting | | -0.6 | met |
| 3. Gradient, Critical in its worst setting | | -2.2 | **not met** |

### Fixed 20

| Setting | Good, old | new | Change, points (seeds won) | Critical, old | new | Change, points (seeds won) | Good before trouble, old | new |
|---|---|---|---|---|---|---|---|---|
| Slower, 880/s | 71.6 | 71.5 | tie -0.0 (7 of 20) | 91.7 | 91.7 | tie +0.0 (10 of 20) | 97.3 | 97.3 |
| Slower, 960/s | 69.5 | 69.3 | tie -0.2 (3 of 20) | 90.0 | 89.7 | tie -0.3 (5 of 20) | 94.5 | 94.5 |
| Slower, 1100/s | 64.8 | 64.5 | tie -0.2 (6 of 20) | 85.0 | 85.4 | tie +0.3 (9 of 20) | 87.6 | 87.6 |
| Slower, 1350/s | 54.0 | 54.4 | tie +0.4 (9 of 20) | 77.7 | 77.0 | tie -0.6 (4 of 20) | 73.5 | 73.5 |
| Fewer, 880/s | 72.1 | 72.2 | **wins** +0.0 (16 of 20) | 98.3 | 98.4 | **wins** +0.0 (15 of 20) | 97.3 | 97.3 |
| Fewer, 960/s | 69.7 | 69.8 | **wins** +0.0 (17 of 20) | 97.2 | 97.2 | tie +0.0 (13 of 20) | 94.5 | 94.5 |
| Fewer, 1100/s | 64.6 | 64.6 | tie +0.0 (13 of 20) | 94.1 | 94.1 | tie +0.0 (11 of 20) | 87.6 | 87.6 |
| Fewer, 1350/s | 54.4 | 54.5 | tie +0.1 (12 of 20) | 86.8 | 87.0 | tie +0.2 (11 of 20) | 73.5 | 73.5 |

### Gradient

| Setting | Good, old | new | Change, points (seeds won) | Critical, old | new | Change, points (seeds won) | Good before trouble, old | new |
|---|---|---|---|---|---|---|---|---|
| Slower, 880/s | 75.8 | 75.9 | tie +0.0 (9 of 20) | 84.6 | 84.7 | tie +0.1 (8 of 20) | 99.3 | 99.5 |
| Slower, 960/s | 72.1 | 73.6 | **wins** +1.5 (17 of 20) | 83.1 | 82.9 | tie -0.2 (6 of 20) | 93.9 | 96.9 |
| Slower, 1100/s | 64.6 | 64.9 | tie +0.3 (14 of 20) | 80.7 | 80.4 | tie -0.2 (6 of 20) | 84.7 | 85.2 |
| Slower, 1350/s | 55.5 | 55.0 | **loses** -0.4 (1 of 20) | 72.2 | 76.7 | **wins** +4.4 (20 of 20) | 73.1 | 72.5 |
| Fewer, 880/s | 76.1 | 76.0 | tie -0.1 (10 of 20) | 89.4 | 90.1 | tie +0.7 (14 of 20) | 99.3 | 99.5 |
| Fewer, 960/s | 72.6 | 73.7 | **wins** +1.1 (15 of 20) | 88.5 | 88.5 | tie +0.0 (10 of 20) | 93.9 | 96.9 |
| Fewer, 1100/s | 64.6 | 65.2 | tie +0.5 (13 of 20) | 88.1 | 85.9 | tie -2.2 (7 of 20) | 84.7 | 85.2 |
| Fewer, 1350/s | 55.0 | 55.1 | tie +0.0 (12 of 20) | 86.4 | 86.3 | tie -0.0 (10 of 20) | 73.1 | 72.5 |

### AIMD

| Setting | Good, old | new | Change, points (seeds won) | Critical, old | new | Change, points (seeds won) | Good before trouble, old | new |
|---|---|---|---|---|---|---|---|---|
| Slower, 880/s | 77.1 | 77.1 | tie -0.0 (3 of 20) | 85.4 | 85.6 | tie +0.2 (6 of 20) | 99.9 | 99.9 |
| Slower, 960/s | 74.5 | 74.6 | tie +0.0 (14 of 20) | 84.4 | 84.4 | tie -0.0 (6 of 20) | 97.4 | 97.3 |
| Slower, 1100/s | 66.7 | 66.9 | tie +0.1 (14 of 20) | 81.6 | 81.4 | tie -0.2 (6 of 20) | 88.0 | 88.3 |
| Slower, 1350/s | 56.0 | 56.0 | tie -0.0 (10 of 20) | 72.7 | 74.0 | **wins** +1.3 (18 of 20) | 73.8 | 73.8 |
| Fewer, 880/s | 73.8 | 73.9 | tie +0.0 (3 of 20) | 98.5 | 98.6 | tie +0.0 (2 of 20) | 99.9 | 99.9 |
| Fewer, 960/s | 71.7 | 72.0 | **wins** +0.2 (16 of 20) | 98.3 | 98.2 | tie -0.0 (4 of 20) | 97.4 | 97.3 |
| Fewer, 1100/s | 64.2 | 64.1 | tie -0.1 (11 of 20) | 97.2 | 96.8 | **loses** -0.3 (4 of 20) | 88.0 | 88.3 |
| Fewer, 1350/s | 54.3 | 53.4 | tie -0.9 (7 of 20) | 91.0 | 91.7 | **wins** +0.7 (17 of 20) | 73.7 | 73.8 |

### Fixed 100

| Setting | Good, old | new | Change, points (seeds won) | Critical, old | new | Change, points (seeds won) | Good before trouble, old | new |
|---|---|---|---|---|---|---|---|---|
| Slower, 880/s | 70.5 | 70.5 | tie +0.0 (0 of 20) | 96.1 | 96.1 | tie +0.0 (0 of 20) | 99.9 | 99.9 |
| Slower, 960/s | 67.5 | 67.3 | tie -0.1 (0 of 20) | 95.8 | 95.8 | tie +0.0 (1 of 20) | 96.1 | 95.6 |
| Slower, 1100/s | 51.7 | 50.9 | tie -0.7 (4 of 20) | 94.8 | 94.8 | tie +0.0 (6 of 20) | 70.8 | 69.5 |
| Slower, 1350/s | 29.8 | 29.8 | tie +0.0 (2 of 20) | 92.7 | 92.7 | tie +0.0 (3 of 20) | 38.0 | 38.0 |
| Fewer, 880/s | 73.7 | 73.7 | tie +0.0 (1 of 20) | 96.6 | 96.6 | tie +0.0 (1 of 20) | 99.9 | 99.9 |
| Fewer, 960/s | 70.3 | 70.1 | tie -0.1 (1 of 20) | 96.2 | 96.2 | tie +0.0 (2 of 20) | 96.1 | 95.6 |
| Fewer, 1100/s | 54.1 | 53.0 | tie -1.1 (4 of 20) | 94.9 | 94.9 | tie +0.0 (5 of 20) | 70.8 | 69.5 |
| Fewer, 1350/s | 31.2 | 31.2 | tie -0.0 (1 of 20) | 92.5 | 92.4 | tie -0.0 (1 of 20) | 38.0 | 38.0 |

### Gradient, no modes

| Setting | Good, old | new | Change, points (seeds won) | Critical, old | new | Change, points (seeds won) | Good before trouble, old | new |
|---|---|---|---|---|---|---|---|---|
| Slower, 880/s | 77.0 | 77.0 | tie +0.0 (0 of 20) | 80.3 | 80.3 | tie +0.0 (0 of 20) | 99.5 | 99.5 |
| Slower, 960/s | 75.1 | 75.1 | tie +0.0 (0 of 20) | 79.0 | 79.0 | tie +0.0 (0 of 20) | 97.3 | 97.3 |
| Slower, 1100/s | 68.3 | 68.3 | tie +0.0 (0 of 20) | 74.1 | 74.1 | tie +0.0 (0 of 20) | 88.9 | 88.9 |
| Slower, 1350/s | 56.3 | 56.3 | tie +0.0 (0 of 20) | 64.9 | 64.9 | tie +0.0 (0 of 20) | 73.6 | 73.6 |
| Fewer, 880/s | 77.3 | 77.3 | tie +0.0 (0 of 20) | 80.5 | 80.5 | tie +0.0 (0 of 20) | 99.5 | 99.5 |
| Fewer, 960/s | 75.2 | 75.2 | tie +0.0 (0 of 20) | 79.5 | 79.5 | tie +0.0 (0 of 20) | 97.3 | 97.3 |
| Fewer, 1100/s | 68.5 | 68.5 | tie +0.0 (0 of 20) | 74.6 | 74.6 | tie +0.0 (0 of 20) | 88.9 | 88.9 |
| Fewer, 1350/s | 56.5 | 56.5 | tie +0.0 (0 of 20) | 65.1 | 65.1 | tie +0.0 (0 of 20) | 73.6 | 73.6 |

### Fixed 20, no modes

| Setting | Good, old | new | Change, points (seeds won) | Critical, old | new | Change, points (seeds won) | Good before trouble, old | new |
|---|---|---|---|---|---|---|---|---|
| Slower, 880/s | 76.1 | 76.1 | tie +0.0 (0 of 20) | 79.8 | 79.8 | tie +0.0 (0 of 20) | 97.3 | 97.3 |
| Slower, 960/s | 73.3 | 73.3 | tie +0.0 (0 of 20) | 77.6 | 77.6 | tie +0.0 (0 of 20) | 94.5 | 94.5 |
| Slower, 1100/s | 67.4 | 67.4 | tie +0.0 (0 of 20) | 72.9 | 72.9 | tie +0.0 (0 of 20) | 87.6 | 87.6 |
| Slower, 1350/s | 56.3 | 56.3 | tie +0.0 (0 of 20) | 64.0 | 64.0 | tie +0.0 (0 of 20) | 73.5 | 73.5 |
| Fewer, 880/s | 75.8 | 75.8 | tie +0.0 (0 of 20) | 79.6 | 79.6 | tie +0.0 (0 of 20) | 97.3 | 97.3 |
| Fewer, 960/s | 73.1 | 73.1 | tie +0.0 (0 of 20) | 77.5 | 77.5 | tie +0.0 (0 of 20) | 94.5 | 94.5 |
| Fewer, 1100/s | 67.2 | 67.2 | tie +0.0 (0 of 20) | 72.8 | 72.8 | tie +0.0 (0 of 20) | 87.6 | 87.6 |
| Fewer, 1350/s | 56.1 | 56.1 | tie +0.0 (0 of 20) | 63.8 | 63.8 | tie +0.0 (0 of 20) | 73.5 | 73.5 |

