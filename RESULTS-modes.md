# Did the change of modes help?

Written by `just judge`. Don't edit it by hand. It compares the modes of Phase 3 (commit `021729e`) with
their first change (`b20f3bb`), which is now `gradual_shedding: true`. The seeds (101 to 120) and loads
weren't run before the change was finished, and the criteria in
[DESIGN.md](DESIGN.md#judging-the-change-of-modes) were committed first. "Good" is the share of all requests
answered within 100 ms. It is a simulation, not production traffic.

### Fixed 20

| Setting | Good, old | new | Change, points (seeds won) | Critical, old | new | Change, points (seeds won) | Good before trouble, old | new |
|---|---|---|---|---|---|---|---|---|
| Slower, 450/s | 82.3 | 86.4 | **wins** +4.1 (19 of 20) | 97.1 | 97.2 | tie +0.1 (11 of 20) | 99.9 | 99.9 |
| Slower, 750/s | 74.1 | 77.8 | **wins** +3.6 (20 of 20) | 93.2 | 96.5 | **wins** +3.3 (19 of 20) | 99.2 | 99.2 |
| Slower, 1200/s | 60.2 | 62.1 | **wins** +1.9 (20 of 20) | 82.0 | 86.9 | **wins** +4.8 (18 of 20) | 81.9 | 81.9 |
| Slower, 2000/s | 37.6 | 38.2 | **wins** +0.5 (20 of 20) | 61.6 | 67.7 | **wins** +6.1 (20 of 20) | 50.0 | 50.0 |
| Fewer, 450/s | 79.4 | 88.1 | **wins** +8.6 (20 of 20) | 99.8 | 97.3 | **loses** -2.4 (0 of 20) | 99.9 | 99.9 |
| Fewer, 750/s | 74.7 | 78.7 | **wins** +4.0 (20 of 20) | 99.3 | 93.6 | **loses** -5.7 (0 of 20) | 99.2 | 99.2 |
| Fewer, 1200/s | 60.4 | 62.4 | **wins** +1.9 (20 of 20) | 91.4 | 81.9 | **loses** -9.4 (0 of 20) | 81.9 | 81.9 |
| Fewer, 2000/s | 37.9 | 38.2 | **wins** +0.2 (15 of 20) | 62.9 | 58.3 | **loses** -4.6 (1 of 20) | 50.0 | 50.0 |

### Gradient

| Setting | Good, old | new | Change, points (seeds won) | Critical, old | new | Change, points (seeds won) | Good before trouble, old | new |
|---|---|---|---|---|---|---|---|---|
| Slower, 450/s | 84.7 | 85.3 | tie +0.6 (13 of 20) | 92.9 | 92.7 | tie -0.2 (5 of 20) | 99.9 | 99.9 |
| Slower, 750/s | 75.6 | 78.5 | **wins** +2.8 (20 of 20) | 86.7 | 86.0 | **loses** -0.6 (4 of 20) | 96.2 | 99.9 |
| Slower, 1200/s | 60.6 | 61.0 | tie +0.3 (14 of 20) | 80.9 | 79.3 | **loses** -1.6 (0 of 20) | 79.3 | 79.6 |
| Slower, 2000/s | 38.1 | 38.2 | tie +0.0 (13 of 20) | 57.4 | 55.8 | **loses** -1.5 (1 of 20) | 50.0 | 50.0 |
| Fewer, 450/s | 85.0 | 87.9 | **wins** +2.9 (19 of 20) | 97.4 | 96.5 | **loses** -0.9 (4 of 20) | 99.9 | 99.9 |
| Fewer, 750/s | 76.5 | 79.4 | **wins** +2.8 (20 of 20) | 91.9 | 89.5 | **loses** -2.4 (3 of 20) | 96.2 | 99.9 |
| Fewer, 1200/s | 60.6 | 61.4 | **wins** +0.8 (19 of 20) | 87.5 | 83.6 | **loses** -3.8 (2 of 20) | 79.3 | 79.6 |
| Fewer, 2000/s | 38.0 | 38.2 | tie +0.2 (12 of 20) | 64.2 | 64.6 | tie +0.3 (10 of 20) | 50.0 | 50.0 |

### AIMD

| Setting | Good, old | new | Change, points (seeds won) | Critical, old | new | Change, points (seeds won) | Good before trouble, old | new |
|---|---|---|---|---|---|---|---|---|
| Slower, 450/s | 85.3 | 86.6 | **wins** +1.3 (20 of 20) | 95.0 | 94.9 | tie -0.0 (11 of 20) | 99.9 | 99.9 |
| Slower, 750/s | 77.8 | 79.7 | **wins** +1.8 (20 of 20) | 88.0 | 88.1 | tie +0.1 (13 of 20) | 97.7 | 99.9 |
| Slower, 1200/s | 62.5 | 63.2 | **wins** +0.7 (17 of 20) | 79.9 | 79.5 | **loses** -0.4 (5 of 20) | 82.8 | 82.7 |
| Slower, 2000/s | 38.3 | 38.4 | tie +0.0 (14 of 20) | 52.9 | 52.1 | **loses** -0.8 (3 of 20) | 49.8 | 49.8 |
| Fewer, 450/s | 80.0 | 87.4 | **wins** +7.4 (20 of 20) | 99.8 | 98.1 | **loses** -1.6 (0 of 20) | 99.9 | 99.9 |
| Fewer, 750/s | 74.3 | 78.7 | **wins** +4.4 (20 of 20) | 99.1 | 97.5 | **loses** -1.6 (0 of 20) | 97.7 | 99.9 |
| Fewer, 1200/s | 57.1 | 62.5 | **wins** +5.4 (20 of 20) | 96.3 | 93.9 | **loses** -2.3 (0 of 20) | 82.8 | 82.7 |
| Fewer, 2000/s | 37.2 | 37.7 | **wins** +0.4 (20 of 20) | 73.8 | 67.4 | **loses** -6.4 (0 of 20) | 49.8 | 49.8 |

### Fixed 100

| Setting | Good, old | new | Change, points (seeds won) | Critical, old | new | Change, points (seeds won) | Good before trouble, old | new |
|---|---|---|---|---|---|---|---|---|
| Slower, 450/s | 73.9 | 86.4 | **wins** +12.4 (20 of 20) | 98.0 | 95.6 | **loses** -2.4 (0 of 20) | 99.9 | 99.9 |
| Slower, 750/s | 71.0 | 78.4 | **wins** +7.3 (20 of 20) | 96.9 | 95.0 | **loses** -1.8 (0 of 20) | 99.5 | 99.9 |
| Slower, 1200/s | 47.0 | 60.4 | **wins** +13.3 (20 of 20) | 94.5 | 90.8 | **loses** -3.7 (0 of 20) | 67.9 | 80.0 |
| Slower, 2000/s | 17.2 | 35.4 | **wins** +18.2 (20 of 20) | 89.8 | 86.4 | **loses** -3.3 (0 of 20) | 21.1 | 47.0 |
| Fewer, 450/s | 80.4 | 83.7 | **wins** +3.3 (20 of 20) | 99.6 | 92.0 | **loses** -7.6 (0 of 20) | 99.9 | 99.9 |
| Fewer, 750/s | 75.2 | 76.5 | **wins** +1.2 (20 of 20) | 98.0 | 90.9 | **loses** -7.1 (0 of 20) | 99.5 | 99.9 |
| Fewer, 1200/s | 46.9 | 58.9 | **wins** +12.0 (20 of 20) | 94.4 | 85.7 | **loses** -8.6 (0 of 20) | 67.9 | 79.9 |
| Fewer, 2000/s | 17.2 | 34.0 | **wins** +16.7 (20 of 20) | 87.6 | 78.3 | **loses** -9.2 (0 of 20) | 21.1 | 47.0 |

### Gradient, no modes

| Setting | Good, old | new | Change, points (seeds won) | Critical, old | new | Change, points (seeds won) | Good before trouble, old | new |
|---|---|---|---|---|---|---|---|---|
| Slower, 450/s | 86.7 | 86.7 | tie +0.0 (0 of 20) | 89.7 | 89.7 | tie +0.0 (0 of 20) | 99.9 | 99.9 |
| Slower, 750/s | 79.2 | 79.2 | tie +0.0 (0 of 20) | 82.5 | 82.5 | tie +0.0 (0 of 20) | 99.9 | 99.9 |
| Slower, 1200/s | 63.0 | 63.0 | tie +0.0 (0 of 20) | 70.1 | 70.1 | tie +0.0 (0 of 20) | 82.6 | 82.6 |
| Slower, 2000/s | 38.2 | 38.2 | tie +0.0 (0 of 20) | 47.8 | 47.8 | tie +0.0 (0 of 20) | 50.0 | 50.0 |
| Fewer, 450/s | 88.6 | 88.6 | tie +0.0 (0 of 20) | 92.0 | 92.0 | tie +0.0 (0 of 20) | 99.9 | 99.9 |
| Fewer, 750/s | 79.5 | 79.5 | tie +0.0 (0 of 20) | 83.2 | 83.2 | tie +0.0 (0 of 20) | 99.9 | 99.9 |
| Fewer, 1200/s | 63.3 | 63.3 | tie +0.0 (0 of 20) | 70.6 | 70.6 | tie +0.0 (0 of 20) | 82.6 | 82.6 |
| Fewer, 2000/s | 38.3 | 38.3 | tie +0.0 (0 of 20) | 47.8 | 47.8 | tie +0.0 (0 of 20) | 50.0 | 50.0 |

### Fixed 20, no modes

| Setting | Good, old | new | Change, points (seeds won) | Critical, old | new | Change, points (seeds won) | Good before trouble, old | new |
|---|---|---|---|---|---|---|---|---|
| Slower, 450/s | 89.1 | 89.1 | tie +0.0 (0 of 20) | 91.2 | 91.2 | tie +0.0 (0 of 20) | 99.9 | 99.9 |
| Slower, 750/s | 79.6 | 79.6 | tie +0.0 (0 of 20) | 82.8 | 82.8 | tie +0.0 (0 of 20) | 99.4 | 99.4 |
| Slower, 1200/s | 62.8 | 62.8 | tie +0.0 (0 of 20) | 69.2 | 69.2 | tie +0.0 (0 of 20) | 81.9 | 81.9 |
| Slower, 2000/s | 38.3 | 38.3 | tie +0.0 (0 of 20) | 46.8 | 46.8 | tie +0.0 (0 of 20) | 50.0 | 50.0 |
| Fewer, 450/s | 88.3 | 88.3 | tie +0.0 (0 of 20) | 91.1 | 91.1 | tie +0.0 (0 of 20) | 99.9 | 99.9 |
| Fewer, 750/s | 79.2 | 79.2 | tie +0.0 (0 of 20) | 82.6 | 82.6 | tie +0.0 (0 of 20) | 99.4 | 99.4 |
| Fewer, 1200/s | 62.6 | 62.6 | tie +0.0 (0 of 20) | 69.1 | 69.1 | tie +0.0 (0 of 20) | 81.9 | 81.9 |
| Fewer, 2000/s | 38.1 | 38.1 | tie +0.0 (0 of 20) | 46.6 | 46.6 | tie +0.0 (0 of 20) | 50.0 | 50.0 |

