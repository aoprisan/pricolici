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
| Fixed 20 | 91.8 | 99.9 | 75.7 | 99.7 | 95.8 | 100.0 | 7.1 | | |
| Gradient | 90.4 | 99.9 | 71.6 | 99.7 | 91.1 | 100.0 | 8.6 | **loses** -1.3 (3 of 20) | **loses** -1.5 (0 of 20) |
| AIMD | 91.5 | 99.9 | 74.9 | 99.7 | 94.7 | 100.0 | 7.4 | **loses** -0.2 (1 of 20) | **loses** -0.3 (0 of 20) |
| Fixed 20, no modes | 97.5 | 99.9 | 92.5 | 99.9 | 93.6 | 100.0 | 0.8 | **wins** +5.6 (20 of 20) | **loses** -0.7 (0 of 20) |
| Gradient, no modes | 93.7 | 99.9 | 81.2 | 99.9 | 86.1 | 100.0 | 5.2 | **wins** +1.9 (20 of 20) | **loses** -3.2 (0 of 20) |
| Fixed 100 | 91.8 | 99.9 | 75.9 | 99.6 | 95.1 | 100.0 | 6.8 | tie +0.0 (7 of 20) | **loses** -0.2 (1 of 20) |
| Fixed 100, no modes | 96.6 | 99.9 | 89.9 | 99.9 | 89.9 | 100.0 | 0.0 | **wins** +4.8 (20 of 20) | **loses** -1.9 (0 of 20) |
| Fixed 10, no modes | 93.0 | 99.8 | 79.3 | 99.7 | 85.3 | 100.0 | 6.0 | **wins** +1.1 (20 of 20) | **loses** -3.5 (0 of 20) |
| Fixed 15, no modes | 96.5 | 99.9 | 89.6 | 99.9 | 93.0 | 100.0 | 2.1 | **wins** +4.7 (20 of 20) | **loses** -0.9 (0 of 20) |
| Fixed 30, no modes | 97.4 | 99.9 | 92.3 | 99.9 | 92.4 | 100.0 | 0.1 | **wins** +5.6 (20 of 20) | **loses** -1.1 (0 of 20) |
| Fixed 50, no modes | 96.6 | 99.9 | 89.9 | 99.9 | 89.9 | 100.0 | 0.0 | **wins** +4.8 (20 of 20) | **loses** -1.9 (0 of 20) |

### Service time triples, 600 requests/s

| | Good, % | before | during | after | Critical good, during | p99 during, ms | Shed, % | Good vs Fixed 20, points (seeds won) | Critical vs Fixed 20 |
|---|---|---|---|---|---|---|---|---|---|
| Fixed 20 | 77.0 | 99.9 | 33.3 | 97.7 | 86.0 | 100.0 | 22.0 | | |
| Gradient | 80.6 | 99.9 | 42.4 | 99.4 | 67.2 | 100.0 | 18.7 | **wins** +3.5 (20 of 20) | **loses** -6.2 (0 of 20) |
| AIMD | 81.9 | 99.9 | 46.1 | 99.4 | 73.1 | 100.0 | 17.3 | **wins** +4.8 (20 of 20) | **loses** -4.2 (0 of 20) |
| Fixed 20, no modes | 83.3 | 99.9 | 50.1 | 99.9 | 59.2 | 100.0 | 14.7 | **wins** +6.3 (20 of 20) | **loses** -8.9 (0 of 20) |
| Gradient, no modes | 82.0 | 99.9 | 46.0 | 99.8 | 56.3 | 100.0 | 17.2 | **wins** +4.9 (20 of 20) | **loses** -9.9 (0 of 20) |
| Fixed 100 | 72.0 | 99.9 | 20.9 | 95.0 | 91.4 | 100.0 | 26.7 | **loses** -5.0 (0 of 20) | **wins** +1.8 (20 of 20) |
| Fixed 100, no modes | 66.5 | 99.9 | 0.2 | 99.2 | 0.2 | 100.0 | 0.0 | **loses** -10.4 (0 of 20) | **loses** -28.7 (0 of 20) |
| Fixed 10, no modes | 78.8 | 94.0 | 48.4 | 94.0 | 58.1 | 100.0 | 20.5 | **wins** +1.7 (18 of 20) | **loses** -11.5 (0 of 20) |
| Fixed 15, no modes | 83.8 | 99.3 | 52.5 | 99.3 | 66.8 | 100.0 | 15.2 | **wins** +6.7 (20 of 20) | **loses** -6.5 (0 of 20) |
| Fixed 30, no modes | 77.9 | 99.9 | 33.7 | 99.9 | 39.3 | 100.0 | 14.7 | **wins** +0.8 (15 of 20) | **loses** -15.5 (0 of 20) |
| Fixed 50, no modes | 66.6 | 99.9 | 0.2 | 99.3 | 0.3 | 100.0 | 0.4 | **loses** -10.4 (0 of 20) | **loses** -28.7 (0 of 20) |

### Service time triples, 900 requests/s

| | Good, % | before | during | after | Critical good, during | p99 during, ms | Shed, % | Good vs Fixed 20, points (seeds won) | Critical vs Fixed 20 |
|---|---|---|---|---|---|---|---|---|---|
| Fixed 20 | 71.7 | 96.7 | 24.0 | 94.6 | 76.5 | 100.0 | 27.5 | | |
| Gradient | 75.7 | 99.1 | 29.7 | 98.4 | 53.4 | 100.0 | 23.8 | **wins** +3.9 (20 of 20) | **loses** -6.6 (0 of 20) |
| AIMD | 77.0 | 99.7 | 32.1 | 99.2 | 55.7 | 100.0 | 22.3 | **wins** +5.2 (20 of 20) | **loses** -5.6 (0 of 20) |
| Fixed 20, no modes | 75.5 | 96.7 | 33.1 | 96.7 | 41.7 | 100.0 | 23.1 | **wins** +3.7 (20 of 20) | **loses** -11.5 (0 of 20) |
| Gradient, no modes | 76.5 | 99.1 | 31.2 | 99.1 | 41.1 | 100.0 | 22.8 | **wins** +4.7 (20 of 20) | **loses** -10.7 (0 of 20) |
| Fixed 100 | 70.5 | 99.7 | 16.0 | 95.9 | 88.4 | 100.0 | 28.2 | **loses** -1.2 (2 of 20) | **wins** +5.1 (20 of 20) |
| Fixed 100, no modes | 65.8 | 99.9 | 0.1 | 97.5 | 0.1 | 100.0 | 0.0 | **loses** -5.9 (0 of 20) | **loses** -24.8 (0 of 20) |
| Fixed 10, no modes | 65.0 | 80.6 | 33.6 | 80.7 | 43.3 | 100.0 | 34.5 | **loses** -6.7 (0 of 20) | **loses** -18.2 (0 of 20) |
| Fixed 15, no modes | 73.3 | 92.6 | 34.7 | 92.6 | 49.1 | 100.0 | 25.9 | **wins** +1.5 (18 of 20) | **loses** -9.9 (0 of 20) |
| Fixed 30, no modes | 72.8 | 98.9 | 20.6 | 98.9 | 25.8 | 100.0 | 21.6 | **wins** +1.0 (18 of 20) | **loses** -15.9 (0 of 20) |
| Fixed 50, no modes | 66.3 | 99.8 | 0.1 | 99.1 | 0.1 | 100.0 | 0.7 | **loses** -5.4 (0 of 20) | **loses** -24.3 (0 of 20) |

### Service time triples, 1500 requests/s

| | Good, % | before | during | after | Critical good, during | p99 during, ms | Shed, % | Good vs Fixed 20, points (seeds won) | Critical vs Fixed 20 |
|---|---|---|---|---|---|---|---|---|---|
| Fixed 20 | 49.2 | 66.6 | 16.8 | 64.3 | 65.3 | 100.0 | 50.2 | | |
| Gradient | 50.4 | 66.2 | 18.9 | 66.0 | 38.6 | 100.0 | 49.3 | **wins** +1.1 (18 of 20) | **loses** -1.7 (3 of 20) |
| AIMD | 51.0 | 66.5 | 20.0 | 66.4 | 40.1 | 100.0 | 48.4 | **wins** +1.7 (20 of 20) | **loses** -7.2 (0 of 20) |
| Fixed 20, no modes | 51.0 | 66.6 | 19.8 | 66.5 | 26.2 | 100.0 | 48.1 | **wins** +1.7 (20 of 20) | **loses** -13.6 (0 of 20) |
| Gradient, no modes | 50.9 | 66.7 | 19.5 | 66.5 | 27.1 | 100.0 | 48.8 | **wins** +1.6 (20 of 20) | **loses** -12.7 (0 of 20) |
| Fixed 100 | 22.8 | 28.4 | 11.8 | 28.3 | 79.4 | 100.0 | 74.8 | **loses** -26.4 (0 of 20) | **wins** +18.8 (20 of 20) |
| Fixed 100, no modes | 11.6 | 18.2 | 0.0 | 16.7 | 0.0 | 100.0 | 22.0 | **loses** -37.6 (0 of 20) | **loses** -59.7 (0 of 20) |
| Fixed 10, no modes | 45.0 | 57.2 | 20.7 | 57.2 | 28.3 | 100.0 | 54.6 | **loses** -4.2 (0 of 20) | **loses** -18.3 (0 of 20) |
| Fixed 15, no modes | 50.6 | 65.5 | 20.9 | 65.4 | 31.8 | 100.0 | 48.9 | **wins** +1.3 (20 of 20) | **loses** -9.2 (0 of 20) |
| Fixed 30, no modes | 48.4 | 66.7 | 11.8 | 66.7 | 15.2 | 100.0 | 48.0 | **loses** -0.8 (4 of 20) | **loses** -17.1 (0 of 20) |
| Fixed 50, no modes | 44.2 | 66.6 | 0.0 | 66.0 | 0.0 | 100.0 | 22.9 | **loses** -5.0 (0 of 20) | **loses** -22.7 (0 of 20) |

### Workers drop from 10 to 3, 300 requests/s

| | Good, % | before | during | after | Critical good, during | p99 during, ms | Shed, % | Good vs Fixed 20, points (seeds won) | Critical vs Fixed 20 |
|---|---|---|---|---|---|---|---|---|---|
| Fixed 20 | 91.3 | 99.9 | 74.9 | 98.9 | 98.8 | 84.3 | 8.6 | | |
| Gradient | 92.1 | 99.9 | 77.4 | 99.0 | 98.2 | 79.7 | 7.7 | **wins** +0.8 (15 of 20) | **loses** -0.1 (5 of 20) |
| AIMD | 90.8 | 99.9 | 73.6 | 98.9 | 98.3 | 100.0 | 8.7 | tie -0.4 (10 of 20) | **loses** -0.1 (2 of 20) |
| Fixed 20, no modes | 98.1 | 99.9 | 94.5 | 99.9 | 96.2 | 93.9 | 1.6 | **wins** +6.8 (20 of 20) | **loses** -0.8 (0 of 20) |
| Gradient, no modes | 97.7 | 99.9 | 93.3 | 99.9 | 96.2 | 87.4 | 2.0 | **wins** +6.4 (20 of 20) | **loses** -0.8 (0 of 20) |
| Fixed 100 | 90.4 | 99.9 | 72.6 | 98.6 | 97.8 | 100.0 | 8.9 | tie -0.8 (10 of 20) | **loses** -0.3 (1 of 20) |
| Fixed 100, no modes | 77.4 | 99.9 | 32.2 | 99.9 | 32.0 | 100.0 | 0.0 | **loses** -13.8 (0 of 20) | **loses** -22.1 (0 of 20) |
| Fixed 10, no modes | 96.4 | 99.8 | 89.5 | 99.7 | 92.8 | 61.9 | 3.5 | **wins** +5.0 (20 of 20) | **loses** -2.0 (0 of 20) |
| Fixed 15, no modes | 97.6 | 99.9 | 92.9 | 99.9 | 96.6 | 76.0 | 2.3 | **wins** +6.3 (20 of 20) | **loses** -0.7 (0 of 20) |
| Fixed 30, no modes | 95.8 | 99.9 | 87.6 | 99.9 | 88.1 | 100.0 | 0.9 | **wins** +4.5 (20 of 20) | **loses** -3.5 (0 of 20) |
| Fixed 50, no modes | 77.5 | 99.9 | 32.5 | 99.9 | 32.4 | 100.0 | 0.0 | **loses** -13.7 (0 of 20) | **loses** -22.0 (0 of 20) |

### Workers drop from 10 to 3, 600 requests/s

| | Good, % | before | during | after | Critical good, during | p99 during, ms | Shed, % | Good vs Fixed 20, points (seeds won) | Critical vs Fixed 20 |
|---|---|---|---|---|---|---|---|---|---|
| Fixed 20 | 77.4 | 99.9 | 37.3 | 94.9 | 98.8 | 75.6 | 22.5 | | |
| Gradient | 81.2 | 99.9 | 44.7 | 98.8 | 82.4 | 94.8 | 18.6 | **wins** +3.7 (20 of 20) | **loses** -5.4 (0 of 20) |
| AIMD | 77.3 | 99.9 | 36.8 | 95.1 | 97.9 | 100.0 | 22.3 | **loses** -0.0 (5 of 20) | **loses** -0.3 (0 of 20) |
| Fixed 20, no modes | 82.9 | 99.9 | 48.7 | 99.9 | 58.1 | 100.0 | 16.6 | **wins** +5.4 (20 of 20) | **loses** -13.5 (0 of 20) |
| Gradient, no modes | 83.1 | 99.9 | 49.2 | 99.9 | 60.9 | 100.0 | 16.6 | **wins** +5.6 (20 of 20) | **loses** -12.6 (0 of 20) |
| Fixed 100 | 76.8 | 99.9 | 34.8 | 95.5 | 93.3 | 100.0 | 22.0 | **loses** -0.5 (0 of 20) | **loses** -1.8 (0 of 20) |
| Fixed 100, no modes | 66.5 | 99.9 | 0.2 | 99.3 | 0.2 | 100.0 | 0.0 | **loses** -10.8 (0 of 20) | **loses** -33.0 (0 of 20) |
| Fixed 10, no modes | 79.4 | 94.0 | 50.0 | 94.0 | 60.0 | 70.5 | 20.5 | **wins** +1.9 (20 of 20) | **loses** -15.1 (0 of 20) |
| Fixed 15, no modes | 82.9 | 99.3 | 49.9 | 99.3 | 65.6 | 89.8 | 17.0 | **wins** +5.4 (20 of 20) | **loses** -11.2 (0 of 20) |
| Fixed 30, no modes | 71.4 | 99.9 | 14.1 | 99.9 | 16.8 | 100.0 | 16.5 | **loses** -6.0 (0 of 20) | **loses** -27.3 (0 of 20) |
| Fixed 50, no modes | 66.6 | 99.9 | 0.2 | 99.4 | 0.2 | 100.0 | 0.2 | **loses** -10.8 (0 of 20) | **loses** -33.0 (0 of 20) |

### Workers drop from 10 to 3, 900 requests/s

| | Good, % | before | during | after | Critical good, during | p99 during, ms | Shed, % | Good vs Fixed 20, points (seeds won) | Critical vs Fixed 20 |
|---|---|---|---|---|---|---|---|---|---|
| Fixed 20 | 72.2 | 96.7 | 27.9 | 92.1 | 98.2 | 76.9 | 27.7 | | |
| Gradient | 76.1 | 99.1 | 30.8 | 98.5 | 69.7 | 100.0 | 23.6 | **wins** +3.9 (20 of 20) | **loses** -8.4 (0 of 20) |
| AIMD | 74.0 | 99.7 | 26.8 | 95.4 | 95.8 | 100.0 | 25.5 | **wins** +1.7 (20 of 20) | **wins** +0.3 (20 of 20) |
| Fixed 20, no modes | 75.2 | 96.7 | 32.1 | 96.8 | 41.0 | 100.0 | 24.3 | **wins** +2.9 (20 of 20) | **loses** -19.0 (0 of 20) |
| Gradient, no modes | 76.9 | 99.1 | 32.2 | 99.3 | 42.0 | 100.0 | 22.7 | **wins** +4.6 (20 of 20) | **loses** -17.6 (0 of 20) |
| Fixed 100 | 73.6 | 99.7 | 25.0 | 96.1 | 89.8 | 100.0 | 25.2 | **wins** +1.3 (20 of 20) | **loses** -1.5 (0 of 20) |
| Fixed 100, no modes | 65.9 | 99.9 | 0.0 | 97.8 | 0.0 | 100.0 | 0.0 | **loses** -6.2 (0 of 20) | **loses** -32.0 (0 of 20) |
| Fixed 10, no modes | 64.9 | 80.6 | 33.3 | 80.8 | 42.8 | 72.4 | 35.0 | **loses** -7.3 (0 of 20) | **loses** -25.6 (0 of 20) |
| Fixed 15, no modes | 72.8 | 92.6 | 33.2 | 92.6 | 47.8 | 91.8 | 27.1 | **wins** +0.5 (20 of 20) | **loses** -17.6 (0 of 20) |
| Fixed 30, no modes | 67.9 | 98.9 | 5.8 | 98.9 | 7.4 | 100.0 | 22.8 | **loses** -4.3 (0 of 20) | **loses** -29.2 (0 of 20) |
| Fixed 50, no modes | 66.3 | 99.8 | 0.0 | 99.2 | 0.0 | 100.0 | 0.5 | **loses** -5.8 (0 of 20) | **loses** -31.5 (0 of 20) |

### Workers drop from 10 to 3, 1500 requests/s

| | Good, % | before | during | after | Critical good, during | p99 during, ms | Shed, % | Good vs Fixed 20, points (seeds won) | Critical vs Fixed 20 |
|---|---|---|---|---|---|---|---|---|---|
| Fixed 20 | 49.4 | 66.6 | 18.9 | 62.7 | 89.2 | 93.3 | 50.4 | | |
| Gradient | 50.3 | 66.2 | 19.2 | 65.4 | 75.9 | 86.2 | 49.6 | **wins** +0.8 (18 of 20) | tie +2.5 (12 of 20) |
| AIMD | 49.7 | 66.5 | 18.3 | 64.2 | 95.4 | 100.0 | 49.9 | **wins** +0.2 (18 of 20) | **wins** +4.4 (20 of 20) |
| Fixed 20, no modes | 50.8 | 66.6 | 19.3 | 66.5 | 25.6 | 100.0 | 48.8 | **wins** +1.4 (20 of 20) | **loses** -22.1 (0 of 20) |
| Gradient, no modes | 51.1 | 66.7 | 20.0 | 66.6 | 27.3 | 87.8 | 48.8 | **wins** +1.6 (20 of 20) | **loses** -20.8 (0 of 20) |
| Fixed 100 | 23.8 | 28.4 | 14.6 | 28.3 | 77.2 | 100.0 | 73.8 | **loses** -25.6 (0 of 20) | **wins** +9.7 (20 of 20) |
| Fixed 100, no modes | 11.3 | 18.2 | 0.0 | 15.8 | 0.0 | 100.0 | 22.0 | **loses** -38.1 (0 of 20) | **loses** -68.4 (0 of 20) |
| Fixed 10, no modes | 44.8 | 57.2 | 19.9 | 57.2 | 26.9 | 73.0 | 55.1 | **loses** -4.6 (0 of 20) | **loses** -27.1 (0 of 20) |
| Fixed 15, no modes | 50.3 | 65.5 | 19.9 | 65.4 | 30.6 | 92.5 | 49.6 | **wins** +0.8 (18 of 20) | **loses** -18.0 (0 of 20) |
| Fixed 30, no modes | 45.3 | 66.7 | 2.5 | 66.7 | 3.2 | 100.0 | 48.7 | **loses** -4.1 (0 of 20) | **loses** -29.5 (0 of 20) |
| Fixed 50, no modes | 44.2 | 66.6 | 0.0 | 66.1 | 0.0 | 100.0 | 22.7 | **loses** -5.2 (0 of 20) | **loses** -30.9 (0 of 20) |

