# Does a higher level of pressure stop the remaining false alarms?

Written by `just bursts`. Don't edit it by hand. "Old" is the core of commit `4993c42`, where high latency
ends Normal when 30% of requests fail or are refused. "New" is `04d1747`, where it takes 50%. The seeds (721
to 740) and loads hadn't been run before the criteria in
[DESIGN.md](DESIGN.md#the-other-half-of-the-false-alarms) were committed. It is a simulation, not production
traffic.

## Cores that share the work

### The three criteria

| Criterion | Old | New | |
|---|---|---|---|
| 1. Before the trouble at 370/s, Gradient against no modes | +0.0 | +0.0 | met |
| 1. Before the trouble at 420/s, Gradient against no modes | -2.4 | +0.0 | met |
| 2. Fixed 20, good answers in 8 settings | | 6 wins, 0 losses | met |
| 2. Gradient, good answers in 8 settings | | 6 wins, 0 losses | met |
| 3. Fixed 20, Critical in its worst setting | | -2.8 | **not met** |
| 3. Gradient, Critical in its worst setting | | -3.4 | **not met** |

### Fixed 20

| Setting | Good, old | new | Change, points (seeds won) | Critical, old | new | Change, points (seeds won) | Good before trouble, old | new |
|---|---|---|---|---|---|---|---|---|
| Slower, 370/s | 76.5 | 76.6 | tie +0.1 (5 of 20) | 98.4 | 98.4 | tie -0.0 (2 of 20) | 99.8 | 99.8 |
| Slower, 420/s | 74.2 | 74.9 | **wins** +0.7 (17 of 20) | 97.8 | 97.8 | tie -0.0 (1 of 20) | 97.8 | 98.7 |
| Slower, 470/s | 69.5 | 71.9 | **wins** +2.4 (20 of 20) | 96.9 | 96.3 | **loses** -0.6 (0 of 20) | 91.8 | 95.2 |
| Slower, 560/s | 61.6 | 62.9 | **wins** +1.3 (20 of 20) | 94.9 | 92.0 | **loses** -2.8 (0 of 20) | 81.8 | 83.2 |
| Fewer, 370/s | 78.8 | 78.9 | tie +0.0 (2 of 20) | 98.5 | 98.4 | tie -0.0 (1 of 20) | 99.7 | 99.7 |
| Fewer, 420/s | 76.1 | 76.9 | **wins** +0.7 (17 of 20) | 98.0 | 98.0 | tie -0.0 (1 of 20) | 97.8 | 98.7 |
| Fewer, 470/s | 71.0 | 73.5 | **wins** +2.4 (20 of 20) | 96.9 | 96.3 | **loses** -0.5 (0 of 20) | 91.8 | 95.2 |
| Fewer, 560/s | 62.7 | 64.0 | **wins** +1.3 (20 of 20) | 94.9 | 92.1 | **loses** -2.8 (0 of 20) | 81.7 | 83.2 |

### Gradient

| Setting | Good, old | new | Change, points (seeds won) | Critical, old | new | Change, points (seeds won) | Good before trouble, old | new |
|---|---|---|---|---|---|---|---|---|
| Slower, 370/s | 77.1 | 77.1 | tie -0.0 (2 of 20) | 96.8 | 96.8 | tie -0.0 (3 of 20) | 99.7 | 99.7 |
| Slower, 420/s | 73.7 | 74.9 | **wins** +1.1 (16 of 20) | 96.7 | 96.9 | tie +0.1 (6 of 20) | 96.0 | 98.5 |
| Slower, 470/s | 68.2 | 71.8 | **wins** +3.6 (20 of 20) | 95.6 | 94.6 | **loses** -1.0 (3 of 20) | 88.4 | 94.8 |
| Slower, 560/s | 59.8 | 63.6 | **wins** +3.7 (19 of 20) | 94.3 | 90.8 | **loses** -3.4 (0 of 20) | 78.2 | 84.1 |
| Fewer, 370/s | 79.0 | 79.1 | tie +0.1 (5 of 20) | 97.7 | 97.6 | tie -0.1 (3 of 20) | 99.7 | 99.7 |
| Fewer, 420/s | 75.6 | 76.8 | **wins** +1.2 (15 of 20) | 97.2 | 97.2 | tie -0.0 (7 of 20) | 96.0 | 98.5 |
| Fewer, 470/s | 69.2 | 73.1 | **wins** +3.8 (20 of 20) | 95.9 | 95.3 | **loses** -0.5 (4 of 20) | 88.4 | 94.8 |
| Fewer, 560/s | 60.7 | 64.6 | **wins** +3.8 (20 of 20) | 95.0 | 91.6 | **loses** -3.4 (1 of 20) | 78.2 | 84.1 |

### AIMD

| Setting | Good, old | new | Change, points (seeds won) | Critical, old | new | Change, points (seeds won) | Good before trouble, old | new |
|---|---|---|---|---|---|---|---|---|
| Slower, 370/s | 76.5 | 76.4 | tie -0.0 (1 of 20) | 98.1 | 98.1 | tie +0.0 (4 of 20) | 99.8 | 99.8 |
| Slower, 420/s | 73.9 | 74.5 | tie +0.5 (11 of 20) | 97.6 | 97.6 | tie +0.0 (5 of 20) | 97.4 | 98.3 |
| Slower, 470/s | 69.1 | 70.6 | **wins** +1.5 (16 of 20) | 96.7 | 96.3 | **loses** -0.4 (0 of 20) | 92.3 | 93.6 |
| Slower, 560/s | 61.2 | 63.3 | **wins** +2.1 (19 of 20) | 94.8 | 92.4 | **loses** -2.4 (0 of 20) | 82.2 | 84.6 |
| Fewer, 370/s | 78.9 | 78.9 | tie -0.0 (2 of 20) | 98.4 | 98.4 | tie -0.0 (1 of 20) | 99.7 | 99.7 |
| Fewer, 420/s | 76.0 | 76.5 | tie +0.4 (11 of 20) | 97.9 | 97.9 | tie +0.0 (2 of 20) | 97.4 | 98.3 |
| Fewer, 470/s | 71.0 | 72.4 | **wins** +1.3 (18 of 20) | 96.9 | 96.5 | **loses** -0.3 (1 of 20) | 92.3 | 93.6 |
| Fewer, 560/s | 62.4 | 64.6 | **wins** +2.1 (19 of 20) | 95.0 | 92.6 | **loses** -2.4 (0 of 20) | 82.2 | 84.5 |

### Fixed 100

| Setting | Good, old | new | Change, points (seeds won) | Critical, old | new | Change, points (seeds won) | Good before trouble, old | new |
|---|---|---|---|---|---|---|---|---|
| Slower, 370/s | 76.7 | 76.7 | tie +0.0 (0 of 20) | 97.9 | 97.9 | tie +0.0 (0 of 20) | 99.8 | 99.8 |
| Slower, 420/s | 74.6 | 74.6 | tie +0.0 (0 of 20) | 97.0 | 97.0 | tie +0.0 (0 of 20) | 98.1 | 98.1 |
| Slower, 470/s | 66.4 | 66.4 | tie +0.0 (0 of 20) | 95.7 | 95.7 | tie +0.0 (0 of 20) | 88.9 | 88.9 |
| Slower, 560/s | 47.9 | 47.9 | tie +0.0 (0 of 20) | 94.0 | 94.0 | tie +0.0 (0 of 20) | 61.1 | 61.1 |
| Fewer, 370/s | 79.0 | 79.0 | tie +0.0 (0 of 20) | 98.1 | 98.1 | tie +0.0 (0 of 20) | 99.8 | 99.8 |
| Fewer, 420/s | 76.3 | 76.3 | tie +0.0 (0 of 20) | 97.1 | 97.1 | tie +0.0 (0 of 20) | 98.1 | 98.1 |
| Fewer, 470/s | 67.7 | 67.7 | tie +0.0 (0 of 20) | 95.8 | 95.8 | tie +0.0 (0 of 20) | 88.8 | 88.8 |
| Fewer, 560/s | 48.9 | 48.9 | tie +0.0 (0 of 20) | 94.1 | 94.1 | tie +0.0 (0 of 20) | 61.1 | 61.1 |

### Gradient, no modes

| Setting | Good, old | new | Change, points (seeds won) | Critical, old | new | Change, points (seeds won) | Good before trouble, old | new |
|---|---|---|---|---|---|---|---|---|
| Slower, 370/s | 79.7 | 79.7 | tie +0.0 (0 of 20) | 83.9 | 83.9 | tie +0.0 (0 of 20) | 99.7 | 99.7 |
| Slower, 420/s | 77.3 | 77.3 | tie +0.0 (0 of 20) | 81.7 | 81.7 | tie +0.0 (0 of 20) | 98.5 | 98.5 |
| Slower, 470/s | 73.7 | 73.7 | tie +0.0 (0 of 20) | 78.5 | 78.5 | tie +0.0 (0 of 20) | 94.9 | 94.9 |
| Slower, 560/s | 65.5 | 65.5 | tie +0.0 (0 of 20) | 72.8 | 72.8 | tie +0.0 (0 of 20) | 85.1 | 85.1 |
| Fewer, 370/s | 79.7 | 79.7 | tie +0.0 (0 of 20) | 83.9 | 83.9 | tie +0.0 (0 of 20) | 99.7 | 99.7 |
| Fewer, 420/s | 77.3 | 77.3 | tie +0.0 (0 of 20) | 81.7 | 81.7 | tie +0.0 (0 of 20) | 98.5 | 98.5 |
| Fewer, 470/s | 73.8 | 73.8 | tie +0.0 (0 of 20) | 78.6 | 78.6 | tie +0.0 (0 of 20) | 94.9 | 94.9 |
| Fewer, 560/s | 65.6 | 65.6 | tie +0.0 (0 of 20) | 72.9 | 72.9 | tie +0.0 (0 of 20) | 85.1 | 85.1 |

### Fixed 20, no modes

| Setting | Good, old | new | Change, points (seeds won) | Critical, old | new | Change, points (seeds won) | Good before trouble, old | new |
|---|---|---|---|---|---|---|---|---|
| Slower, 370/s | 59.5 | 59.5 | tie +0.0 (0 of 20) | 60.0 | 60.0 | tie +0.0 (0 of 20) | 99.8 | 99.8 |
| Slower, 420/s | 58.1 | 58.1 | tie +0.0 (0 of 20) | 58.9 | 58.9 | tie +0.0 (0 of 20) | 98.8 | 98.8 |
| Slower, 470/s | 55.7 | 55.7 | tie +0.0 (0 of 20) | 56.3 | 56.3 | tie +0.0 (0 of 20) | 95.9 | 95.9 |
| Slower, 560/s | 48.5 | 48.5 | tie +0.0 (0 of 20) | 50.9 | 50.9 | tie +0.0 (0 of 20) | 84.4 | 84.4 |
| Fewer, 370/s | 64.8 | 64.8 | tie +0.0 (0 of 20) | 65.2 | 65.2 | tie +0.0 (0 of 20) | 99.7 | 99.7 |
| Fewer, 420/s | 63.8 | 63.8 | tie +0.0 (0 of 20) | 64.5 | 64.5 | tie +0.0 (0 of 20) | 98.8 | 98.8 |
| Fewer, 470/s | 61.6 | 61.6 | tie +0.0 (0 of 20) | 62.2 | 62.2 | tie +0.0 (0 of 20) | 95.9 | 95.9 |
| Fewer, 560/s | 54.0 | 54.0 | tie +0.0 (0 of 20) | 56.7 | 56.7 | tie +0.0 (0 of 20) | 84.3 | 84.3 |

## Workers with a queue

### The three criteria

| Criterion | Old | New | |
|---|---|---|---|
| 1. Before the trouble at 790/s, Gradient against no modes | +0.0 | +0.0 | met |
| 1. Before the trouble at 930/s, Gradient against no modes | +0.0 | +0.0 | met |
| 2. Fixed 20, good answers in 8 settings | | 0 wins, 2 losses | **not met** |
| 2. Gradient, good answers in 8 settings | | 2 wins, 0 losses | met |
| 3. Fixed 20, Critical in its worst setting | | -0.3 | met |
| 3. Gradient, Critical in its worst setting | | -4.6 | **not met** |

### Fixed 20

| Setting | Good, old | new | Change, points (seeds won) | Critical, old | new | Change, points (seeds won) | Good before trouble, old | new |
|---|---|---|---|---|---|---|---|---|
| Slower, 640/s | 76.1 | 76.2 | tie +0.0 (7 of 20) | 94.6 | 94.8 | tie +0.1 (5 of 20) | 99.9 | 99.9 |
| Slower, 790/s | 73.9 | 73.7 | tie -0.2 (3 of 20) | 93.1 | 93.3 | tie +0.1 (2 of 20) | 99.0 | 99.0 |
| Slower, 930/s | 70.7 | 70.7 | tie -0.0 (0 of 20) | 90.4 | 90.4 | tie -0.0 (0 of 20) | 95.8 | 95.8 |
| Slower, 1160/s | 62.0 | 62.0 | tie +0.0 (0 of 20) | 83.5 | 83.5 | tie +0.0 (0 of 20) | 84.1 | 84.1 |
| Fewer, 640/s | 76.7 | 76.6 | **loses** -0.1 (3 of 20) | 99.5 | 99.1 | **loses** -0.3 (0 of 20) | 99.9 | 99.9 |
| Fewer, 790/s | 74.6 | 74.4 | **loses** -0.1 (4 of 20) | 99.1 | 99.0 | **loses** -0.0 (2 of 20) | 99.0 | 99.0 |
| Fewer, 930/s | 71.4 | 71.4 | tie -0.0 (0 of 20) | 97.7 | 97.7 | tie -0.0 (0 of 20) | 95.8 | 95.8 |
| Fewer, 1160/s | 62.3 | 62.3 | tie +0.0 (0 of 20) | 92.3 | 92.3 | tie +0.0 (0 of 20) | 84.1 | 84.1 |

### Gradient

| Setting | Good, old | new | Change, points (seeds won) | Critical, old | new | Change, points (seeds won) | Good before trouble, old | new |
|---|---|---|---|---|---|---|---|---|
| Slower, 640/s | 79.8 | 79.7 | tie -0.0 (4 of 20) | 87.0 | 87.0 | tie -0.0 (3 of 20) | 99.9 | 99.9 |
| Slower, 790/s | 77.3 | 77.5 | tie +0.1 (3 of 20) | 84.7 | 84.6 | tie -0.1 (3 of 20) | 99.9 | 99.9 |
| Slower, 930/s | 75.5 | 75.5 | tie +0.0 (4 of 20) | 82.9 | 82.8 | tie -0.0 (4 of 20) | 98.7 | 98.7 |
| Slower, 1160/s | 62.4 | 64.4 | **wins** +1.9 (20 of 20) | 78.7 | 75.1 | **loses** -3.5 (0 of 20) | 81.7 | 84.9 |
| Fewer, 640/s | 80.3 | 80.3 | tie -0.0 (8 of 20) | 93.1 | 92.8 | tie -0.2 (4 of 20) | 99.9 | 99.9 |
| Fewer, 790/s | 77.5 | 77.4 | tie -0.0 (4 of 20) | 91.6 | 91.7 | tie +0.0 (5 of 20) | 99.9 | 99.9 |
| Fewer, 930/s | 75.2 | 75.3 | tie +0.1 (2 of 20) | 89.2 | 89.2 | tie +0.0 (3 of 20) | 98.7 | 98.7 |
| Fewer, 1160/s | 62.1 | 64.5 | **wins** +2.3 (19 of 20) | 87.9 | 83.3 | **loses** -4.6 (4 of 20) | 81.7 | 84.9 |

### AIMD

| Setting | Good, old | new | Change, points (seeds won) | Critical, old | new | Change, points (seeds won) | Good before trouble, old | new |
|---|---|---|---|---|---|---|---|---|
| Slower, 640/s | 80.9 | 80.9 | tie +0.0 (2 of 20) | 89.6 | 89.5 | tie -0.0 (2 of 20) | 99.9 | 99.9 |
| Slower, 790/s | 78.3 | 78.2 | tie -0.0 (2 of 20) | 86.6 | 86.8 | tie +0.1 (4 of 20) | 99.9 | 99.9 |
| Slower, 930/s | 76.7 | 76.7 | tie -0.0 (1 of 20) | 84.0 | 84.1 | tie +0.1 (2 of 20) | 99.7 | 99.7 |
| Slower, 1160/s | 64.1 | 65.5 | **wins** +1.3 (20 of 20) | 78.2 | 75.4 | **loses** -2.8 (0 of 20) | 85.5 | 85.9 |
| Fewer, 640/s | 76.8 | 76.4 | **loses** -0.3 (0 of 20) | 99.2 | 98.9 | **loses** -0.3 (0 of 20) | 99.9 | 99.9 |
| Fewer, 790/s | 75.0 | 74.9 | **loses** -0.1 (1 of 20) | 98.9 | 98.8 | **loses** -0.1 (2 of 20) | 99.9 | 99.9 |
| Fewer, 930/s | 73.8 | 73.7 | tie -0.0 (1 of 20) | 98.4 | 98.3 | tie -0.0 (2 of 20) | 99.7 | 99.7 |
| Fewer, 1160/s | 59.7 | 63.5 | **wins** +3.7 (20 of 20) | 95.5 | 93.0 | **loses** -2.5 (0 of 20) | 85.5 | 85.9 |

### Fixed 100

| Setting | Good, old | new | Change, points (seeds won) | Critical, old | new | Change, points (seeds won) | Good before trouble, old | new |
|---|---|---|---|---|---|---|---|---|
| Slower, 640/s | 71.7 | 71.7 | tie +0.0 (0 of 20) | 97.0 | 97.0 | tie +0.0 (0 of 20) | 99.9 | 99.9 |
| Slower, 790/s | 70.9 | 70.9 | tie +0.0 (0 of 20) | 96.5 | 96.5 | tie +0.0 (0 of 20) | 99.9 | 99.9 |
| Slower, 930/s | 70.0 | 70.0 | tie +0.0 (0 of 20) | 95.9 | 95.9 | tie +0.0 (0 of 20) | 98.8 | 98.8 |
| Slower, 1160/s | 36.4 | 37.7 | tie +1.2 (14 of 20) | 94.1 | 93.8 | **loses** -0.2 (3 of 20) | 48.4 | 49.2 |
| Fewer, 640/s | 76.2 | 76.2 | tie +0.0 (0 of 20) | 97.6 | 97.6 | tie +0.0 (0 of 20) | 99.9 | 99.9 |
| Fewer, 790/s | 74.6 | 74.6 | tie +0.0 (0 of 20) | 97.0 | 97.0 | tie +0.0 (0 of 20) | 99.9 | 99.9 |
| Fewer, 930/s | 73.0 | 73.0 | tie +0.0 (0 of 20) | 96.4 | 96.4 | tie +0.0 (0 of 20) | 98.8 | 98.8 |
| Fewer, 1160/s | 38.4 | 40.0 | **wins** +1.6 (18 of 20) | 94.3 | 93.9 | **loses** -0.3 (2 of 20) | 48.4 | 49.2 |

### Gradient, no modes

| Setting | Good, old | new | Change, points (seeds won) | Critical, old | new | Change, points (seeds won) | Good before trouble, old | new |
|---|---|---|---|---|---|---|---|---|
| Slower, 640/s | 81.1 | 81.1 | tie +0.0 (0 of 20) | 84.6 | 84.6 | tie +0.0 (0 of 20) | 99.9 | 99.9 |
| Slower, 790/s | 78.2 | 78.2 | tie +0.0 (0 of 20) | 81.7 | 81.7 | tie +0.0 (0 of 20) | 99.9 | 99.9 |
| Slower, 930/s | 76.1 | 76.1 | tie +0.0 (0 of 20) | 79.7 | 79.7 | tie +0.0 (0 of 20) | 98.7 | 98.7 |
| Slower, 1160/s | 64.9 | 64.9 | tie +0.0 (0 of 20) | 71.6 | 71.6 | tie +0.0 (0 of 20) | 84.9 | 84.9 |
| Fewer, 640/s | 81.9 | 81.9 | tie +0.0 (0 of 20) | 85.6 | 85.6 | tie +0.0 (0 of 20) | 99.9 | 99.9 |
| Fewer, 790/s | 78.6 | 78.6 | tie +0.0 (0 of 20) | 82.0 | 82.0 | tie +0.0 (0 of 20) | 99.9 | 99.9 |
| Fewer, 930/s | 76.3 | 76.3 | tie +0.0 (0 of 20) | 79.9 | 79.9 | tie +0.0 (0 of 20) | 98.7 | 98.7 |
| Fewer, 1160/s | 65.2 | 65.2 | tie +0.0 (0 of 20) | 71.9 | 71.9 | tie +0.0 (0 of 20) | 84.9 | 84.9 |

### Fixed 20, no modes

| Setting | Good, old | new | Change, points (seeds won) | Critical, old | new | Change, points (seeds won) | Good before trouble, old | new |
|---|---|---|---|---|---|---|---|---|
| Slower, 640/s | 82.1 | 82.1 | tie +0.0 (0 of 20) | 85.1 | 85.1 | tie +0.0 (0 of 20) | 99.9 | 99.9 |
| Slower, 790/s | 78.5 | 78.5 | tie +0.0 (0 of 20) | 81.8 | 81.8 | tie +0.0 (0 of 20) | 99.0 | 99.0 |
| Slower, 930/s | 74.6 | 74.6 | tie +0.0 (0 of 20) | 78.5 | 78.5 | tie +0.0 (0 of 20) | 95.8 | 95.8 |
| Slower, 1160/s | 64.5 | 64.5 | tie +0.0 (0 of 20) | 70.6 | 70.6 | tie +0.0 (0 of 20) | 84.1 | 84.1 |
| Fewer, 640/s | 81.7 | 81.7 | tie +0.0 (0 of 20) | 85.0 | 85.0 | tie +0.0 (0 of 20) | 99.9 | 99.9 |
| Fewer, 790/s | 78.2 | 78.2 | tie +0.0 (0 of 20) | 81.7 | 81.7 | tie +0.0 (0 of 20) | 99.0 | 99.0 |
| Fewer, 930/s | 74.3 | 74.3 | tie +0.0 (0 of 20) | 78.3 | 78.3 | tie +0.0 (0 of 20) | 95.8 | 95.8 |
| Fewer, 1160/s | 64.4 | 64.4 | tie +0.0 (0 of 20) | 70.4 | 70.4 | tie +0.0 (0 of 20) | 84.1 | 84.1 |

