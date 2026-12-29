# Results

Written by `just results`. Don't edit it by hand: the same code gives the same bytes. The setting, the
measures and the meaning of "wins" are in [DESIGN.md](DESIGN.md#the-comparison), and were fixed before the
first run.

It is a simulation, not production traffic. "Good" is the share of all requests answered within 100 ms,
over the whole run and in each part of it. "Shed" is the share refused. Each row adds up 20 seeds. A caller
who gives up counts as 100 ms in the p99. An entry can lose most seeds and still have a slightly better sum.

### Service time triples, 300 requests/s

| | Good, % | before | during | after | Critical good, during | p99 during, ms | Shed, % | Good vs Fixed 20, points (seeds won) | Critical vs Fixed 20 |
|---|---|---|---|---|---|---|---|---|---|
| Fixed 20 | 91.6 | 99.9 | 76.1 | 98.8 | 95.9 | 100.0 | 7.2 | | |
| Gradient | 90.1 | 99.9 | 71.7 | 98.8 | 91.5 | 100.0 | 8.9 | **loses** -1.4 (0 of 20) | **loses** -1.4 (0 of 20) |
| AIMD | 91.3 | 99.9 | 75.0 | 98.9 | 95.0 | 100.0 | 7.7 | **loses** -0.3 (2 of 20) | **loses** -0.2 (0 of 20) |
| Fixed 20, no modes | 97.5 | 99.9 | 92.5 | 99.9 | 93.6 | 100.0 | 0.8 | **wins** +5.8 (20 of 20) | **loses** -0.7 (0 of 20) |
| Gradient, no modes | 93.7 | 99.9 | 81.2 | 99.9 | 86.1 | 100.0 | 5.2 | **wins** +2.0 (20 of 20) | **loses** -3.2 (0 of 20) |
| Fixed 100 | 96.9 | 99.9 | 90.7 | 99.9 | 94.4 | 100.0 | 1.3 | **wins** +5.2 (20 of 20) | **loses** -0.4 (0 of 20) |
| Fixed 100, no modes | 96.6 | 99.9 | 89.9 | 99.9 | 89.9 | 100.0 | 0.0 | **wins** +4.9 (20 of 20) | **loses** -1.9 (0 of 20) |
| Fixed 10, no modes | 93.0 | 99.8 | 79.3 | 99.7 | 85.3 | 100.0 | 6.0 | **wins** +1.3 (20 of 20) | **loses** -3.5 (0 of 20) |
| Fixed 15, no modes | 96.5 | 99.9 | 89.6 | 99.9 | 93.0 | 100.0 | 2.1 | **wins** +4.8 (20 of 20) | **loses** -0.9 (0 of 20) |
| Fixed 30, no modes | 97.4 | 99.9 | 92.3 | 99.9 | 92.4 | 100.0 | 0.1 | **wins** +5.7 (20 of 20) | **loses** -1.1 (0 of 20) |
| Fixed 50, no modes | 96.6 | 99.9 | 89.9 | 99.9 | 89.9 | 100.0 | 0.0 | **wins** +4.9 (20 of 20) | **loses** -1.9 (0 of 20) |

### Service time triples, 600 requests/s

| | Good, % | before | during | after | Critical good, during | p99 during, ms | Shed, % | Good vs Fixed 20, points (seeds won) | Critical vs Fixed 20 |
|---|---|---|---|---|---|---|---|---|---|
| Fixed 20 | 81.1 | 99.9 | 45.7 | 97.5 | 91.9 | 100.0 | 18.0 | | |
| Gradient | 81.1 | 99.9 | 44.6 | 98.6 | 65.8 | 100.0 | 18.2 | tie -0.0 (9 of 20) | **loses** -8.6 (0 of 20) |
| AIMD | 82.4 | 99.9 | 48.6 | 98.7 | 74.6 | 100.0 | 16.7 | **wins** +1.3 (19 of 20) | **loses** -5.7 (0 of 20) |
| Fixed 20, no modes | 83.3 | 99.9 | 50.1 | 99.9 | 59.2 | 100.0 | 14.7 | **wins** +2.2 (20 of 20) | **loses** -10.9 (0 of 20) |
| Gradient, no modes | 82.0 | 99.9 | 46.0 | 99.8 | 56.3 | 100.0 | 17.2 | **wins** +0.8 (18 of 20) | **loses** -11.8 (0 of 20) |
| Fixed 100 | 81.4 | 99.9 | 44.5 | 99.8 | 85.9 | 100.0 | 16.1 | **wins** +0.3 (17 of 20) | **loses** -1.9 (0 of 20) |
| Fixed 100, no modes | 66.5 | 99.9 | 0.2 | 99.2 | 0.2 | 100.0 | 0.0 | **loses** -14.5 (0 of 20) | **loses** -30.7 (0 of 20) |
| Fixed 10, no modes | 78.8 | 94.0 | 48.4 | 94.0 | 58.1 | 100.0 | 20.5 | **loses** -2.2 (0 of 20) | **loses** -13.4 (0 of 20) |
| Fixed 15, no modes | 83.8 | 99.3 | 52.5 | 99.3 | 66.8 | 100.0 | 15.2 | **wins** +2.6 (20 of 20) | **loses** -8.4 (0 of 20) |
| Fixed 30, no modes | 77.9 | 99.9 | 33.7 | 99.9 | 39.3 | 100.0 | 14.7 | **loses** -3.1 (0 of 20) | **loses** -17.4 (0 of 20) |
| Fixed 50, no modes | 66.6 | 99.9 | 0.2 | 99.3 | 0.3 | 100.0 | 0.4 | **loses** -14.5 (0 of 20) | **loses** -30.7 (0 of 20) |

### Service time triples, 900 requests/s

| | Good, % | before | during | after | Critical good, during | p99 during, ms | Shed, % | Good vs Fixed 20, points (seeds won) | Critical vs Fixed 20 |
|---|---|---|---|---|---|---|---|---|---|
| Fixed 20 | 74.0 | 96.7 | 31.0 | 94.2 | 91.2 | 100.0 | 25.3 | | |
| Gradient | 72.1 | 92.1 | 30.9 | 93.3 | 50.8 | 100.0 | 27.3 | **loses** -1.8 (1 of 20) | **loses** -12.3 (0 of 20) |
| AIMD | 76.4 | 97.9 | 33.5 | 98.0 | 56.1 | 100.0 | 22.8 | **wins** +2.4 (20 of 20) | **loses** -10.4 (0 of 20) |
| Fixed 20, no modes | 75.5 | 96.7 | 33.1 | 96.7 | 41.7 | 100.0 | 23.1 | **wins** +1.5 (20 of 20) | **loses** -16.5 (0 of 20) |
| Gradient, no modes | 76.5 | 99.1 | 31.2 | 99.1 | 41.1 | 100.0 | 22.8 | **wins** +2.5 (20 of 20) | **loses** -15.6 (0 of 20) |
| Fixed 100 | 76.0 | 99.8 | 29.0 | 99.2 | 83.9 | 100.0 | 22.1 | **wins** +2.0 (20 of 20) | **loses** -1.2 (1 of 20) |
| Fixed 100, no modes | 65.8 | 99.9 | 0.1 | 97.5 | 0.1 | 100.0 | 0.0 | **loses** -8.1 (0 of 20) | **loses** -29.8 (0 of 20) |
| Fixed 10, no modes | 65.0 | 80.6 | 33.6 | 80.7 | 43.3 | 100.0 | 34.5 | **loses** -8.9 (0 of 20) | **loses** -23.2 (0 of 20) |
| Fixed 15, no modes | 73.3 | 92.6 | 34.7 | 92.6 | 49.1 | 100.0 | 25.9 | **loses** -0.6 (0 of 20) | **loses** -14.9 (0 of 20) |
| Fixed 30, no modes | 72.8 | 98.9 | 20.6 | 98.9 | 25.8 | 100.0 | 21.6 | **loses** -1.1 (0 of 20) | **loses** -20.8 (0 of 20) |
| Fixed 50, no modes | 66.3 | 99.8 | 0.1 | 99.1 | 0.1 | 100.0 | 0.7 | **loses** -7.6 (0 of 20) | **loses** -29.2 (0 of 20) |

### Service time triples, 1500 requests/s

| | Good, % | before | during | after | Critical good, during | p99 during, ms | Shed, % | Good vs Fixed 20, points (seeds won) | Critical vs Fixed 20 |
|---|---|---|---|---|---|---|---|---|---|
| Fixed 20 | 50.8 | 66.6 | 19.6 | 66.2 | 81.9 | 100.0 | 48.6 | | |
| Gradient | 50.6 | 66.3 | 19.4 | 66.0 | 34.4 | 100.0 | 49.1 | **loses** -0.2 (5 of 20) | **loses** -8.2 (1 of 20) |
| AIMD | 51.1 | 66.5 | 20.5 | 66.4 | 38.4 | 100.0 | 48.2 | **wins** +0.3 (20 of 20) | **loses** -12.5 (1 of 20) |
| Fixed 20, no modes | 51.0 | 66.6 | 19.8 | 66.5 | 26.2 | 100.0 | 48.1 | **wins** +0.1 (19 of 20) | **loses** -19.4 (0 of 20) |
| Gradient, no modes | 50.9 | 66.7 | 19.5 | 66.5 | 27.1 | 100.0 | 48.8 | tie +0.0 (14 of 20) | **loses** -18.5 (0 of 20) |
| Fixed 100 | 47.7 | 62.9 | 17.1 | 63.2 | 79.7 | 100.0 | 48.3 | **loses** -3.0 (0 of 20) | **wins** +10.5 (20 of 20) |
| Fixed 100, no modes | 11.6 | 18.2 | 0.0 | 16.7 | 0.0 | 100.0 | 22.0 | **loses** -39.2 (0 of 20) | **loses** -65.5 (0 of 20) |
| Fixed 10, no modes | 45.0 | 57.2 | 20.7 | 57.2 | 28.3 | 100.0 | 54.6 | **loses** -5.7 (0 of 20) | **loses** -24.1 (0 of 20) |
| Fixed 15, no modes | 50.6 | 65.5 | 20.9 | 65.4 | 31.8 | 100.0 | 48.9 | **loses** -0.2 (0 of 20) | **loses** -15.0 (0 of 20) |
| Fixed 30, no modes | 48.4 | 66.7 | 11.8 | 66.7 | 15.2 | 100.0 | 48.0 | **loses** -2.4 (0 of 20) | **loses** -23.0 (0 of 20) |
| Fixed 50, no modes | 44.2 | 66.6 | 0.0 | 66.0 | 0.0 | 100.0 | 22.9 | **loses** -6.6 (0 of 20) | **loses** -28.5 (0 of 20) |

### Workers drop from 10 to 3, 300 requests/s

| | Good, % | before | during | after | Critical good, during | p99 during, ms | Shed, % | Good vs Fixed 20, points (seeds won) | Critical vs Fixed 20 |
|---|---|---|---|---|---|---|---|---|---|
| Fixed 20 | 94.7 | 99.9 | 85.1 | 98.9 | 99.3 | 78.3 | 5.2 | | |
| Gradient | 94.7 | 99.9 | 85.2 | 99.1 | 99.1 | 79.0 | 5.1 | tie +0.0 (11 of 20) | tie -0.0 (3 of 20) |
| AIMD | 96.6 | 99.9 | 90.3 | 99.5 | 97.8 | 100.0 | 2.8 | **wins** +1.9 (20 of 20) | **loses** -0.4 (0 of 20) |
| Fixed 20, no modes | 98.1 | 99.9 | 94.5 | 99.9 | 96.2 | 93.9 | 1.6 | **wins** +3.4 (20 of 20) | **loses** -1.0 (0 of 20) |
| Gradient, no modes | 97.7 | 99.9 | 93.3 | 99.9 | 96.2 | 87.4 | 2.0 | **wins** +3.0 (20 of 20) | **loses** -1.0 (0 of 20) |
| Fixed 100 | 96.3 | 99.9 | 88.9 | 99.9 | 92.8 | 100.0 | 1.5 | **wins** +1.6 (20 of 20) | **loses** -2.1 (0 of 20) |
| Fixed 100, no modes | 77.4 | 99.9 | 32.2 | 99.9 | 32.0 | 100.0 | 0.0 | **loses** -17.2 (0 of 20) | **loses** -22.3 (0 of 20) |
| Fixed 10, no modes | 96.4 | 99.8 | 89.5 | 99.7 | 92.8 | 61.9 | 3.5 | **wins** +1.6 (20 of 20) | **loses** -2.2 (0 of 20) |
| Fixed 15, no modes | 97.6 | 99.9 | 92.9 | 99.9 | 96.6 | 76.0 | 2.3 | **wins** +2.9 (20 of 20) | **loses** -0.8 (0 of 20) |
| Fixed 30, no modes | 95.8 | 99.9 | 87.6 | 99.9 | 88.1 | 100.0 | 0.9 | **wins** +1.1 (19 of 20) | **loses** -3.7 (0 of 20) |
| Fixed 50, no modes | 77.5 | 99.9 | 32.5 | 99.9 | 32.4 | 100.0 | 0.0 | **loses** -17.1 (0 of 20) | **loses** -22.2 (0 of 20) |

### Workers drop from 10 to 3, 600 requests/s

| | Good, % | before | during | after | Critical good, during | p99 during, ms | Shed, % | Good vs Fixed 20, points (seeds won) | Critical vs Fixed 20 |
|---|---|---|---|---|---|---|---|---|---|
| Fixed 20 | 82.6 | 99.9 | 49.4 | 98.3 | 85.5 | 100.0 | 17.1 | | |
| Gradient | 82.7 | 99.9 | 49.2 | 99.0 | 78.7 | 100.0 | 16.9 | tie +0.1 (14 of 20) | **loses** -2.2 (0 of 20) |
| AIMD | 82.1 | 99.9 | 47.7 | 98.6 | 93.7 | 100.0 | 17.1 | **loses** -0.4 (2 of 20) | **wins** +2.7 (20 of 20) |
| Fixed 20, no modes | 82.9 | 99.9 | 48.7 | 99.9 | 58.1 | 100.0 | 16.6 | **wins** +0.2 (15 of 20) | **loses** -9.1 (0 of 20) |
| Gradient, no modes | 83.1 | 99.9 | 49.2 | 99.9 | 60.9 | 100.0 | 16.6 | **wins** +0.4 (19 of 20) | **loses** -8.1 (0 of 20) |
| Fixed 100 | 79.2 | 99.9 | 37.8 | 99.8 | 74.2 | 100.0 | 16.7 | **loses** -3.3 (0 of 20) | **loses** -3.7 (0 of 20) |
| Fixed 100, no modes | 66.5 | 99.9 | 0.2 | 99.3 | 0.2 | 100.0 | 0.0 | **loses** -16.0 (0 of 20) | **loses** -28.6 (0 of 20) |
| Fixed 10, no modes | 79.4 | 94.0 | 50.0 | 94.0 | 60.0 | 70.5 | 20.5 | **loses** -3.2 (0 of 20) | **loses** -10.7 (0 of 20) |
| Fixed 15, no modes | 82.9 | 99.3 | 49.9 | 99.3 | 65.6 | 89.8 | 17.0 | **wins** +0.3 (16 of 20) | **loses** -6.7 (0 of 20) |
| Fixed 30, no modes | 71.4 | 99.9 | 14.1 | 99.9 | 16.8 | 100.0 | 16.5 | **loses** -11.1 (0 of 20) | **loses** -22.8 (0 of 20) |
| Fixed 50, no modes | 66.6 | 99.9 | 0.2 | 99.4 | 0.2 | 100.0 | 0.2 | **loses** -16.0 (0 of 20) | **loses** -28.5 (0 of 20) |

### Workers drop from 10 to 3, 900 requests/s

| | Good, % | before | during | after | Critical good, during | p99 during, ms | Shed, % | Good vs Fixed 20, points (seeds won) | Critical vs Fixed 20 |
|---|---|---|---|---|---|---|---|---|---|
| Fixed 20 | 74.7 | 96.7 | 32.7 | 94.7 | 79.1 | 100.0 | 25.0 | | |
| Gradient | 73.0 | 92.1 | 32.9 | 94.0 | 63.3 | 100.0 | 26.8 | **loses** -1.6 (2 of 20) | **loses** -4.0 (0 of 20) |
| AIMD | 75.6 | 97.9 | 31.0 | 97.9 | 91.6 | 100.0 | 23.6 | **wins** +0.8 (17 of 20) | **wins** +5.3 (20 of 20) |
| Fixed 20, no modes | 75.2 | 96.7 | 32.1 | 96.8 | 41.0 | 100.0 | 24.3 | **wins** +0.4 (18 of 20) | **loses** -12.6 (0 of 20) |
| Gradient, no modes | 76.9 | 99.1 | 32.2 | 99.3 | 42.0 | 100.0 | 22.7 | **wins** +2.1 (20 of 20) | **loses** -11.3 (0 of 20) |
| Fixed 100 | 74.3 | 99.8 | 23.9 | 99.2 | 70.0 | 100.0 | 22.5 | **loses** -0.3 (1 of 20) | **loses** -1.8 (0 of 20) |
| Fixed 100, no modes | 65.9 | 99.9 | 0.0 | 97.8 | 0.0 | 100.0 | 0.0 | **loses** -8.7 (0 of 20) | **loses** -25.6 (0 of 20) |
| Fixed 10, no modes | 64.9 | 80.6 | 33.3 | 80.8 | 42.8 | 72.4 | 35.0 | **loses** -9.7 (0 of 20) | **loses** -19.2 (0 of 20) |
| Fixed 15, no modes | 72.8 | 92.6 | 33.2 | 92.6 | 47.8 | 91.8 | 27.1 | **loses** -1.8 (0 of 20) | **loses** -11.2 (0 of 20) |
| Fixed 30, no modes | 67.9 | 98.9 | 5.8 | 98.9 | 7.4 | 100.0 | 22.8 | **loses** -6.7 (0 of 20) | **loses** -22.8 (0 of 20) |
| Fixed 50, no modes | 66.3 | 99.8 | 0.0 | 99.2 | 0.0 | 100.0 | 0.5 | **loses** -8.3 (0 of 20) | **loses** -25.2 (0 of 20) |

### Workers drop from 10 to 3, 1500 requests/s

| | Good, % | before | during | after | Critical good, during | p99 during, ms | Shed, % | Good vs Fixed 20, points (seeds won) | Critical vs Fixed 20 |
|---|---|---|---|---|---|---|---|---|---|
| Fixed 20 | 50.9 | 66.6 | 19.6 | 66.4 | 60.6 | 100.0 | 48.9 | | |
| Gradient | 50.8 | 66.3 | 19.8 | 66.3 | 47.4 | 96.4 | 49.0 | tie -0.0 (10 of 20) | **wins** +3.6 (18 of 20) |
| AIMD | 50.4 | 66.5 | 18.3 | 66.5 | 85.3 | 100.0 | 48.8 | **loses** -0.4 (0 of 20) | **wins** +10.2 (20 of 20) |
| Fixed 20, no modes | 50.8 | 66.6 | 19.3 | 66.5 | 25.6 | 100.0 | 48.8 | tie -0.0 (7 of 20) | **loses** -12.1 (0 of 20) |
| Gradient, no modes | 51.1 | 66.7 | 20.0 | 66.6 | 27.3 | 87.8 | 48.8 | **wins** +0.2 (18 of 20) | **loses** -10.8 (0 of 20) |
| Fixed 100 | 46.3 | 62.9 | 12.7 | 63.3 | 61.0 | 100.0 | 48.8 | **loses** -4.5 (0 of 20) | **wins** +11.7 (20 of 20) |
| Fixed 100, no modes | 11.3 | 18.2 | 0.0 | 15.8 | 0.0 | 100.0 | 22.0 | **loses** -39.5 (0 of 20) | **loses** -58.5 (0 of 20) |
| Fixed 10, no modes | 44.8 | 57.2 | 19.9 | 57.2 | 26.9 | 73.0 | 55.1 | **loses** -6.1 (0 of 20) | **loses** -17.1 (0 of 20) |
| Fixed 15, no modes | 50.3 | 65.5 | 19.9 | 65.4 | 30.6 | 92.5 | 49.6 | **loses** -0.5 (0 of 20) | **loses** -8.0 (0 of 20) |
| Fixed 30, no modes | 45.3 | 66.7 | 2.5 | 66.7 | 3.2 | 100.0 | 48.7 | **loses** -5.6 (0 of 20) | **loses** -19.6 (0 of 20) |
| Fixed 50, no modes | 44.2 | 66.6 | 0.0 | 66.1 | 0.0 | 100.0 | 22.7 | **loses** -6.6 (0 of 20) | **loses** -21.0 (0 of 20) |

