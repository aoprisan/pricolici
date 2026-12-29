# Does a higher level of overloads stop false alarms?

Written by `just alarms`. Don't edit it by hand. "Old" is the core of commit `139a20e`, where 5% overloads
in a window end Normal. "New" is `4993c42`, where it takes 20%. The seeds (701 to 720) and loads hadn't been
run before the criteria in [DESIGN.md](DESIGN.md#false-alarms) were committed. It is a simulation, not
production traffic.

## Cores that share the work

### The three criteria

| Criterion | Old | New | |
|---|---|---|---|
| 1. Before the trouble at 360/s, Gradient against no modes | -1.9 | +0.0 | met |
| 1. Before the trouble at 410/s, Gradient against no modes | -5.3 | -1.6 | **not met** |
| 2. Fixed 20, good answers in 8 settings | | 8 wins, 0 losses | met |
| 2. Gradient, good answers in 8 settings | | 6 wins, 0 losses | met |
| 3. Fixed 20, Critical in its worst setting | | -1.5 | met |
| 3. Gradient, Critical in its worst setting | | -0.7 | met |

### Fixed 20

| Setting | Good, old | new | Change, points (seeds won) | Critical, old | new | Change, points (seeds won) | Good before trouble, old | new |
|---|---|---|---|---|---|---|---|---|
| Slower, 360/s | 76.0 | 77.0 | **wins** +0.9 (19 of 20) | 98.4 | 98.4 | tie -0.0 (1 of 20) | 98.0 | 99.8 |
| Slower, 410/s | 71.6 | 75.0 | **wins** +3.4 (20 of 20) | 98.2 | 98.1 | **loses** -0.1 (2 of 20) | 93.1 | 98.5 |
| Slower, 460/s | 67.3 | 71.1 | **wins** +3.7 (20 of 20) | 97.7 | 97.1 | **loses** -0.6 (0 of 20) | 87.5 | 93.4 |
| Slower, 540/s | 62.1 | 62.9 | **wins** +0.8 (17 of 20) | 96.9 | 95.3 | **loses** -1.5 (0 of 20) | 81.4 | 83.1 |
| Fewer, 360/s | 78.4 | 79.4 | **wins** +0.9 (19 of 20) | 98.6 | 98.6 | tie +0.0 (1 of 20) | 97.9 | 99.8 |
| Fewer, 410/s | 73.5 | 76.9 | **wins** +3.3 (20 of 20) | 98.3 | 98.1 | **loses** -0.1 (0 of 20) | 93.1 | 98.5 |
| Fewer, 460/s | 68.8 | 72.4 | **wins** +3.5 (20 of 20) | 97.8 | 97.2 | **loses** -0.5 (0 of 20) | 87.5 | 93.4 |
| Fewer, 540/s | 63.2 | 64.1 | **wins** +0.8 (17 of 20) | 96.8 | 95.3 | **loses** -1.5 (0 of 20) | 81.3 | 83.1 |

### Gradient

| Setting | Good, old | new | Change, points (seeds won) | Critical, old | new | Change, points (seeds won) | Good before trouble, old | new |
|---|---|---|---|---|---|---|---|---|
| Slower, 360/s | 76.4 | 77.3 | **wins** +0.8 (15 of 20) | 97.4 | 97.1 | tie -0.3 (8 of 20) | 97.8 | 99.8 |
| Slower, 410/s | 72.3 | 74.6 | **wins** +2.3 (19 of 20) | 96.6 | 96.8 | tie +0.1 (11 of 20) | 93.6 | 97.3 |
| Slower, 460/s | 67.1 | 69.6 | **wins** +2.4 (18 of 20) | 96.3 | 95.6 | tie -0.7 (6 of 20) | 86.9 | 90.7 |
| Slower, 540/s | 61.2 | 61.5 | tie +0.3 (11 of 20) | 94.8 | 95.1 | tie +0.3 (11 of 20) | 79.3 | 80.0 |
| Fewer, 360/s | 78.7 | 79.5 | **wins** +0.8 (19 of 20) | 97.5 | 97.9 | tie +0.3 (11 of 20) | 97.8 | 99.7 |
| Fewer, 410/s | 74.0 | 76.4 | **wins** +2.3 (20 of 20) | 97.0 | 97.2 | tie +0.2 (11 of 20) | 93.6 | 97.3 |
| Fewer, 460/s | 68.3 | 71.2 | **wins** +2.9 (19 of 20) | 96.9 | 96.3 | **loses** -0.6 (4 of 20) | 86.9 | 90.7 |
| Fewer, 540/s | 61.9 | 62.3 | tie +0.4 (12 of 20) | 95.5 | 95.2 | tie -0.3 (6 of 20) | 79.3 | 79.9 |

### AIMD

| Setting | Good, old | new | Change, points (seeds won) | Critical, old | new | Change, points (seeds won) | Good before trouble, old | new |
|---|---|---|---|---|---|---|---|---|
| Slower, 360/s | 76.5 | 77.0 | **wins** +0.5 (19 of 20) | 98.2 | 98.2 | tie -0.0 (4 of 20) | 98.7 | 99.8 |
| Slower, 410/s | 72.7 | 74.9 | **wins** +2.1 (20 of 20) | 97.9 | 97.7 | **loses** -0.1 (3 of 20) | 95.2 | 98.7 |
| Slower, 460/s | 69.0 | 70.6 | **wins** +1.5 (19 of 20) | 97.5 | 96.9 | **loses** -0.6 (0 of 20) | 90.9 | 93.4 |
| Slower, 540/s | 62.8 | 63.2 | tie +0.4 (14 of 20) | 96.5 | 95.5 | **loses** -1.0 (0 of 20) | 83.0 | 83.6 |
| Fewer, 360/s | 78.8 | 79.5 | **wins** +0.6 (18 of 20) | 98.5 | 98.4 | tie -0.0 (3 of 20) | 98.7 | 99.8 |
| Fewer, 410/s | 74.9 | 76.9 | **wins** +1.9 (20 of 20) | 98.3 | 98.0 | **loses** -0.2 (4 of 20) | 95.2 | 98.7 |
| Fewer, 460/s | 70.6 | 71.9 | **wins** +1.2 (17 of 20) | 97.7 | 97.1 | **loses** -0.6 (0 of 20) | 90.9 | 93.4 |
| Fewer, 540/s | 64.2 | 64.2 | tie +0.0 (12 of 20) | 96.8 | 95.7 | **loses** -1.0 (0 of 20) | 83.0 | 83.6 |

### Fixed 100

| Setting | Good, old | new | Change, points (seeds won) | Critical, old | new | Change, points (seeds won) | Good before trouble, old | new |
|---|---|---|---|---|---|---|---|---|
| Slower, 360/s | 77.1 | 77.1 | **wins** +0.0 (18 of 20) | 98.0 | 98.0 | tie -0.0 (0 of 20) | 99.8 | 99.8 |
| Slower, 410/s | 75.2 | 75.3 | **wins** +0.1 (18 of 20) | 97.4 | 97.3 | **loses** -0.1 (2 of 20) | 98.9 | 99.0 |
| Slower, 460/s | 70.4 | 68.4 | **loses** -2.0 (4 of 20) | 96.1 | 95.9 | **loses** -0.2 (2 of 20) | 93.0 | 89.7 |
| Slower, 540/s | 52.7 | 50.8 | **loses** -1.9 (4 of 20) | 94.1 | 94.3 | tie +0.2 (14 of 20) | 67.4 | 63.9 |
| Fewer, 360/s | 79.5 | 79.5 | **wins** +0.0 (17 of 20) | 98.1 | 98.1 | tie -0.0 (0 of 20) | 99.8 | 99.8 |
| Fewer, 410/s | 77.2 | 77.3 | **wins** +0.1 (19 of 20) | 97.6 | 97.4 | **loses** -0.1 (2 of 20) | 98.9 | 99.0 |
| Fewer, 460/s | 72.3 | 70.0 | **loses** -2.2 (2 of 20) | 96.3 | 96.0 | **loses** -0.3 (2 of 20) | 93.0 | 89.7 |
| Fewer, 540/s | 53.7 | 51.7 | **loses** -1.9 (4 of 20) | 94.2 | 94.4 | tie +0.1 (10 of 20) | 67.4 | 63.9 |

### Gradient, no modes

| Setting | Good, old | new | Change, points (seeds won) | Critical, old | new | Change, points (seeds won) | Good before trouble, old | new |
|---|---|---|---|---|---|---|---|---|
| Slower, 360/s | 80.1 | 80.1 | tie +0.0 (0 of 20) | 83.9 | 83.9 | tie +0.0 (0 of 20) | 99.8 | 99.8 |
| Slower, 410/s | 77.9 | 77.9 | tie +0.0 (0 of 20) | 82.0 | 82.0 | tie +0.0 (0 of 20) | 99.0 | 99.0 |
| Slower, 460/s | 74.8 | 74.8 | tie +0.0 (0 of 20) | 79.6 | 79.6 | tie +0.0 (0 of 20) | 96.0 | 96.0 |
| Slower, 540/s | 67.4 | 67.4 | tie +0.0 (0 of 20) | 74.2 | 74.2 | tie +0.0 (0 of 20) | 87.4 | 87.4 |
| Fewer, 360/s | 80.3 | 80.3 | tie +0.0 (0 of 20) | 83.9 | 83.9 | tie +0.0 (0 of 20) | 99.7 | 99.7 |
| Fewer, 410/s | 77.9 | 77.9 | tie +0.0 (0 of 20) | 81.9 | 81.9 | tie +0.0 (0 of 20) | 99.0 | 99.0 |
| Fewer, 460/s | 74.8 | 74.8 | tie +0.0 (0 of 20) | 79.7 | 79.7 | tie +0.0 (0 of 20) | 96.0 | 96.0 |
| Fewer, 540/s | 67.6 | 67.6 | tie +0.0 (0 of 20) | 74.4 | 74.4 | tie +0.0 (0 of 20) | 87.4 | 87.4 |

### Fixed 20, no modes

| Setting | Good, old | new | Change, points (seeds won) | Critical, old | new | Change, points (seeds won) | Good before trouble, old | new |
|---|---|---|---|---|---|---|---|---|
| Slower, 360/s | 60.2 | 60.2 | tie +0.0 (0 of 20) | 60.3 | 60.3 | tie +0.0 (0 of 20) | 99.8 | 99.8 |
| Slower, 410/s | 58.5 | 58.5 | tie +0.0 (0 of 20) | 58.8 | 58.8 | tie +0.0 (0 of 20) | 99.2 | 99.2 |
| Slower, 460/s | 56.5 | 56.5 | tie +0.0 (0 of 20) | 57.2 | 57.2 | tie +0.0 (0 of 20) | 96.9 | 96.9 |
| Slower, 540/s | 50.2 | 50.2 | tie +0.0 (0 of 20) | 52.3 | 52.3 | tie +0.0 (0 of 20) | 87.4 | 87.4 |
| Fewer, 360/s | 65.1 | 65.1 | tie +0.0 (0 of 20) | 65.1 | 65.1 | tie +0.0 (0 of 20) | 99.8 | 99.8 |
| Fewer, 410/s | 64.1 | 64.1 | tie +0.0 (0 of 20) | 64.5 | 64.5 | tie +0.0 (0 of 20) | 99.2 | 99.2 |
| Fewer, 460/s | 62.4 | 62.4 | tie +0.0 (0 of 20) | 63.1 | 63.1 | tie +0.0 (0 of 20) | 96.8 | 96.8 |
| Fewer, 540/s | 56.0 | 56.0 | tie +0.0 (0 of 20) | 58.2 | 58.2 | tie +0.0 (0 of 20) | 87.4 | 87.4 |

## Workers with a queue

### The three criteria

| Criterion | Old | New | |
|---|---|---|---|
| 1. Before the trouble at 780/s, Gradient against no modes | +0.0 | +0.0 | met |
| 1. Before the trouble at 920/s, Gradient against no modes | +0.0 | +0.0 | met |
| 2. Fixed 20, good answers in 8 settings | | 0 wins, 0 losses | met |
| 2. Gradient, good answers in 8 settings | | 3 wins, 0 losses | met |
| 3. Fixed 20, Critical in its worst setting | | -0.1 | met |
| 3. Gradient, Critical in its worst setting | | -1.9 | met |

### Fixed 20

| Setting | Good, old | new | Change, points (seeds won) | Critical, old | new | Change, points (seeds won) | Good before trouble, old | new |
|---|---|---|---|---|---|---|---|---|
| Slower, 620/s | 76.3 | 76.0 | tie -0.2 (4 of 20) | 95.1 | 95.1 | tie -0.0 (3 of 20) | 99.9 | 99.9 |
| Slower, 780/s | 74.0 | 73.8 | tie -0.1 (4 of 20) | 93.1 | 93.2 | tie +0.0 (5 of 20) | 99.1 | 99.1 |
| Slower, 920/s | 70.9 | 71.1 | tie +0.1 (4 of 20) | 90.7 | 90.6 | tie -0.1 (2 of 20) | 96.1 | 96.1 |
| Slower, 1150/s | 62.2 | 62.3 | tie +0.0 (4 of 20) | 83.5 | 83.4 | tie -0.0 (5 of 20) | 84.7 | 84.7 |
| Fewer, 620/s | 77.1 | 77.1 | tie +0.0 (0 of 20) | 99.6 | 99.6 | tie +0.0 (0 of 20) | 99.9 | 99.9 |
| Fewer, 780/s | 74.8 | 74.8 | tie +0.0 (0 of 20) | 99.1 | 99.1 | tie +0.0 (0 of 20) | 99.1 | 99.1 |
| Fewer, 920/s | 71.5 | 71.5 | tie +0.0 (0 of 20) | 97.8 | 97.8 | tie +0.0 (0 of 20) | 96.1 | 96.1 |
| Fewer, 1150/s | 62.7 | 62.7 | tie +0.0 (0 of 20) | 92.5 | 92.5 | tie +0.0 (0 of 20) | 84.7 | 84.7 |

### Gradient

| Setting | Good, old | new | Change, points (seeds won) | Critical, old | new | Change, points (seeds won) | Good before trouble, old | new |
|---|---|---|---|---|---|---|---|---|
| Slower, 620/s | 79.9 | 80.6 | **wins** +0.6 (16 of 20) | 89.1 | 87.1 | **loses** -1.9 (0 of 20) | 99.9 | 99.9 |
| Slower, 780/s | 77.5 | 77.9 | **wins** +0.4 (16 of 20) | 86.2 | 84.8 | **loses** -1.4 (0 of 20) | 99.9 | 99.9 |
| Slower, 920/s | 75.3 | 75.5 | **wins** +0.2 (17 of 20) | 83.9 | 82.5 | **loses** -1.4 (0 of 20) | 98.8 | 98.8 |
| Slower, 1150/s | 62.5 | 62.6 | tie +0.0 (11 of 20) | 79.7 | 79.0 | **loses** -0.7 (3 of 20) | 81.9 | 81.9 |
| Fewer, 620/s | 80.1 | 80.1 | tie -0.0 (0 of 20) | 94.4 | 94.5 | tie +0.0 (1 of 20) | 99.9 | 99.9 |
| Fewer, 780/s | 77.8 | 77.8 | tie +0.0 (0 of 20) | 91.8 | 91.8 | tie +0.0 (0 of 20) | 99.9 | 99.9 |
| Fewer, 920/s | 75.5 | 75.4 | tie -0.0 (1 of 20) | 89.6 | 89.3 | tie -0.2 (1 of 20) | 98.8 | 98.8 |
| Fewer, 1150/s | 62.5 | 62.5 | tie -0.0 (1 of 20) | 86.7 | 86.2 | tie -0.5 (0 of 20) | 81.9 | 81.9 |

### AIMD

| Setting | Good, old | new | Change, points (seeds won) | Critical, old | new | Change, points (seeds won) | Good before trouble, old | new |
|---|---|---|---|---|---|---|---|---|
| Slower, 620/s | 81.1 | 81.5 | **wins** +0.4 (16 of 20) | 90.6 | 89.8 | **loses** -0.8 (0 of 20) | 99.9 | 99.9 |
| Slower, 780/s | 78.5 | 78.8 | **wins** +0.2 (16 of 20) | 87.3 | 86.6 | **loses** -0.7 (1 of 20) | 99.9 | 99.9 |
| Slower, 920/s | 76.5 | 76.6 | **wins** +0.1 (15 of 20) | 84.9 | 83.9 | **loses** -0.9 (2 of 20) | 99.7 | 99.7 |
| Slower, 1150/s | 64.3 | 64.6 | **wins** +0.3 (15 of 20) | 79.5 | 78.1 | **loses** -1.4 (2 of 20) | 84.7 | 85.6 |
| Fewer, 620/s | 77.0 | 77.0 | tie +0.0 (0 of 20) | 99.2 | 99.2 | tie +0.0 (0 of 20) | 99.9 | 99.9 |
| Fewer, 780/s | 75.2 | 75.2 | tie +0.0 (0 of 20) | 98.9 | 98.9 | tie +0.0 (0 of 20) | 99.9 | 99.9 |
| Fewer, 920/s | 73.7 | 73.7 | tie +0.0 (2 of 20) | 98.4 | 98.4 | tie -0.0 (0 of 20) | 99.7 | 99.7 |
| Fewer, 1150/s | 60.9 | 60.9 | tie +0.0 (10 of 20) | 96.0 | 95.6 | tie -0.4 (3 of 20) | 84.7 | 85.6 |

### Fixed 100

| Setting | Good, old | new | Change, points (seeds won) | Critical, old | new | Change, points (seeds won) | Good before trouble, old | new |
|---|---|---|---|---|---|---|---|---|
| Slower, 620/s | 71.8 | 71.8 | tie -0.0 (2 of 20) | 96.9 | 96.9 | tie -0.0 (1 of 20) | 99.9 | 99.9 |
| Slower, 780/s | 71.1 | 71.1 | tie -0.0 (1 of 20) | 96.5 | 96.5 | tie -0.0 (0 of 20) | 99.9 | 99.9 |
| Slower, 920/s | 70.1 | 70.2 | tie +0.0 (8 of 20) | 95.9 | 95.9 | tie -0.0 (1 of 20) | 99.6 | 99.8 |
| Slower, 1150/s | 43.1 | 36.1 | **loses** -7.0 (0 of 20) | 94.2 | 94.2 | tie +0.0 (7 of 20) | 59.0 | 47.3 |
| Fewer, 620/s | 76.5 | 76.5 | tie -0.0 (0 of 20) | 97.6 | 97.6 | tie -0.0 (0 of 20) | 99.9 | 99.9 |
| Fewer, 780/s | 74.7 | 74.7 | tie -0.0 (0 of 20) | 97.1 | 97.1 | tie -0.0 (0 of 20) | 99.9 | 99.9 |
| Fewer, 920/s | 73.2 | 73.3 | tie +0.0 (8 of 20) | 96.4 | 96.3 | tie -0.0 (0 of 20) | 99.6 | 99.8 |
| Fewer, 1150/s | 44.3 | 38.3 | **loses** -6.0 (0 of 20) | 94.3 | 94.3 | tie +0.0 (9 of 20) | 59.0 | 47.3 |

### Gradient, no modes

| Setting | Good, old | new | Change, points (seeds won) | Critical, old | new | Change, points (seeds won) | Good before trouble, old | new |
|---|---|---|---|---|---|---|---|---|
| Slower, 620/s | 81.7 | 81.7 | tie +0.0 (0 of 20) | 85.0 | 85.0 | tie +0.0 (0 of 20) | 99.9 | 99.9 |
| Slower, 780/s | 78.6 | 78.6 | tie +0.0 (0 of 20) | 82.0 | 82.0 | tie +0.0 (0 of 20) | 99.9 | 99.9 |
| Slower, 920/s | 76.1 | 76.1 | tie +0.0 (0 of 20) | 79.7 | 79.7 | tie +0.0 (0 of 20) | 98.8 | 98.8 |
| Slower, 1150/s | 65.5 | 65.5 | tie +0.0 (0 of 20) | 72.1 | 72.1 | tie +0.0 (0 of 20) | 85.8 | 85.8 |
| Fewer, 620/s | 82.4 | 82.4 | tie +0.0 (0 of 20) | 86.1 | 86.1 | tie +0.0 (0 of 20) | 99.9 | 99.9 |
| Fewer, 780/s | 79.0 | 79.0 | tie +0.0 (0 of 20) | 82.7 | 82.7 | tie +0.0 (0 of 20) | 99.9 | 99.9 |
| Fewer, 920/s | 76.3 | 76.3 | tie +0.0 (0 of 20) | 80.1 | 80.1 | tie +0.0 (0 of 20) | 98.8 | 98.8 |
| Fewer, 1150/s | 65.9 | 65.9 | tie +0.0 (0 of 20) | 72.5 | 72.5 | tie +0.0 (0 of 20) | 85.8 | 85.8 |

### Fixed 20, no modes

| Setting | Good, old | new | Change, points (seeds won) | Critical, old | new | Change, points (seeds won) | Good before trouble, old | new |
|---|---|---|---|---|---|---|---|---|
| Slower, 620/s | 82.8 | 82.8 | tie +0.0 (0 of 20) | 85.7 | 85.7 | tie +0.0 (0 of 20) | 99.9 | 99.9 |
| Slower, 780/s | 78.9 | 78.9 | tie +0.0 (0 of 20) | 82.1 | 82.1 | tie +0.0 (0 of 20) | 99.1 | 99.1 |
| Slower, 920/s | 74.8 | 74.8 | tie +0.0 (0 of 20) | 78.7 | 78.7 | tie +0.0 (0 of 20) | 96.1 | 96.1 |
| Slower, 1150/s | 65.0 | 65.0 | tie +0.0 (0 of 20) | 71.0 | 71.0 | tie +0.0 (0 of 20) | 84.7 | 84.7 |
| Fewer, 620/s | 82.3 | 82.3 | tie +0.0 (0 of 20) | 85.7 | 85.7 | tie +0.0 (0 of 20) | 99.9 | 99.9 |
| Fewer, 780/s | 78.6 | 78.6 | tie +0.0 (0 of 20) | 82.0 | 82.0 | tie +0.0 (0 of 20) | 99.1 | 99.1 |
| Fewer, 920/s | 74.5 | 74.5 | tie +0.0 (0 of 20) | 78.3 | 78.3 | tie +0.0 (0 of 20) | 96.1 | 96.1 |
| Fewer, 1150/s | 64.8 | 64.8 | tie +0.0 (0 of 20) | 70.8 | 70.8 | tie +0.0 (0 of 20) | 84.7 | 84.7 |

