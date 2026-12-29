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
| Fixed 20 | 91.3 | 99.9 | 75.0 | 98.8 | 95.9 | 100.0 | 7.6 | | |
| Gradient | 90.0 | 99.9 | 71.3 | 98.8 | 91.5 | 100.0 | 9.0 | **loses** -1.2 (3 of 20) | **loses** -1.4 (0 of 20) |
| AIMD | 91.0 | 99.9 | 74.1 | 98.9 | 95.0 | 100.0 | 8.0 | **loses** -0.2 (2 of 20) | **loses** -0.2 (0 of 20) |
| Fixed 20, no modes | 97.5 | 99.9 | 92.5 | 99.9 | 93.6 | 100.0 | 0.8 | **wins** +6.2 (20 of 20) | **loses** -0.7 (0 of 20) |
| Gradient, no modes | 93.7 | 99.9 | 81.2 | 99.9 | 86.1 | 100.0 | 5.2 | **wins** +2.4 (20 of 20) | **loses** -3.2 (0 of 20) |
| Fixed 100 | 92.3 | 99.9 | 77.2 | 99.6 | 95.1 | 100.0 | 6.3 | tie +1.0 (14 of 20) | **loses** -0.2 (0 of 20) |
| Fixed 100, no modes | 96.6 | 99.9 | 89.9 | 99.9 | 89.9 | 100.0 | 0.0 | **wins** +5.3 (20 of 20) | **loses** -1.9 (0 of 20) |
| Fixed 10, no modes | 93.0 | 99.8 | 79.3 | 99.7 | 85.3 | 100.0 | 6.0 | **wins** +1.6 (20 of 20) | **loses** -3.5 (0 of 20) |
| Fixed 15, no modes | 96.5 | 99.9 | 89.6 | 99.9 | 93.0 | 100.0 | 2.1 | **wins** +5.2 (20 of 20) | **loses** -0.9 (0 of 20) |
| Fixed 30, no modes | 97.4 | 99.9 | 92.3 | 99.9 | 92.4 | 100.0 | 0.1 | **wins** +6.1 (20 of 20) | **loses** -1.1 (0 of 20) |
| Fixed 50, no modes | 96.6 | 99.9 | 89.9 | 99.9 | 89.9 | 100.0 | 0.0 | **wins** +5.3 (20 of 20) | **loses** -1.9 (0 of 20) |

### Service time triples, 600 requests/s

| | Good, % | before | during | after | Critical good, during | p99 during, ms | Shed, % | Good vs Fixed 20, points (seeds won) | Critical vs Fixed 20 |
|---|---|---|---|---|---|---|---|---|---|
| Fixed 20 | 76.4 | 99.9 | 33.6 | 95.6 | 85.9 | 100.0 | 22.6 | | |
| Gradient | 80.2 | 99.9 | 42.2 | 98.4 | 68.1 | 100.0 | 19.1 | **wins** +3.8 (19 of 20) | **loses** -5.9 (0 of 20) |
| AIMD | 81.6 | 99.9 | 45.8 | 98.9 | 73.5 | 100.0 | 17.6 | **wins** +5.1 (20 of 20) | **loses** -4.1 (0 of 20) |
| Fixed 20, no modes | 83.3 | 99.9 | 50.1 | 99.9 | 59.2 | 100.0 | 14.7 | **wins** +6.9 (20 of 20) | **loses** -8.9 (0 of 20) |
| Gradient, no modes | 82.0 | 99.9 | 46.0 | 99.8 | 56.3 | 100.0 | 17.2 | **wins** +5.5 (20 of 20) | **loses** -9.8 (0 of 20) |
| Fixed 100 | 72.0 | 99.9 | 20.9 | 95.0 | 91.4 | 100.0 | 26.7 | **loses** -4.4 (0 of 20) | **wins** +1.8 (20 of 20) |
| Fixed 100, no modes | 66.5 | 99.9 | 0.2 | 99.2 | 0.2 | 100.0 | 0.0 | **loses** -9.8 (0 of 20) | **loses** -28.7 (0 of 20) |
| Fixed 10, no modes | 78.8 | 94.0 | 48.4 | 94.0 | 58.1 | 100.0 | 20.5 | **wins** +2.4 (17 of 20) | **loses** -11.5 (0 of 20) |
| Fixed 15, no modes | 83.8 | 99.3 | 52.5 | 99.3 | 66.8 | 100.0 | 15.2 | **wins** +7.3 (20 of 20) | **loses** -6.4 (0 of 20) |
| Fixed 30, no modes | 77.9 | 99.9 | 33.7 | 99.9 | 39.3 | 100.0 | 14.7 | **wins** +1.4 (16 of 20) | **loses** -15.5 (0 of 20) |
| Fixed 50, no modes | 66.6 | 99.9 | 0.2 | 99.3 | 0.3 | 100.0 | 0.4 | **loses** -9.8 (0 of 20) | **loses** -28.7 (0 of 20) |

### Service time triples, 900 requests/s

| | Good, % | before | during | after | Critical good, during | p99 during, ms | Shed, % | Good vs Fixed 20, points (seeds won) | Critical vs Fixed 20 |
|---|---|---|---|---|---|---|---|---|---|
| Fixed 20 | 71.1 | 96.7 | 24.1 | 92.4 | 76.2 | 100.0 | 28.2 | | |
| Gradient | 71.8 | 92.1 | 29.7 | 93.7 | 53.9 | 100.0 | 27.6 | **wins** +0.7 (15 of 20) | **loses** -6.2 (0 of 20) |
| AIMD | 75.8 | 97.9 | 31.8 | 97.6 | 56.6 | 100.0 | 23.5 | **wins** +4.7 (20 of 20) | **loses** -5.3 (0 of 20) |
| Fixed 20, no modes | 75.5 | 96.7 | 33.1 | 96.7 | 41.7 | 100.0 | 23.1 | **wins** +4.4 (20 of 20) | **loses** -11.5 (0 of 20) |
| Gradient, no modes | 76.5 | 99.1 | 31.2 | 99.1 | 41.1 | 100.0 | 22.8 | **wins** +5.4 (20 of 20) | **loses** -10.7 (0 of 20) |
| Fixed 100 | 70.4 | 99.6 | 16.0 | 95.5 | 88.4 | 100.0 | 28.3 | tie -0.6 (7 of 20) | **wins** +5.2 (20 of 20) |
| Fixed 100, no modes | 65.8 | 99.9 | 0.1 | 97.5 | 0.1 | 100.0 | 0.0 | **loses** -5.2 (0 of 20) | **loses** -24.8 (0 of 20) |
| Fixed 10, no modes | 65.0 | 80.6 | 33.6 | 80.7 | 43.3 | 100.0 | 34.5 | **loses** -6.0 (0 of 20) | **loses** -18.2 (0 of 20) |
| Fixed 15, no modes | 73.3 | 92.6 | 34.7 | 92.6 | 49.1 | 100.0 | 25.9 | **wins** +2.2 (19 of 20) | **loses** -9.9 (0 of 20) |
| Fixed 30, no modes | 72.8 | 98.9 | 20.6 | 98.9 | 25.8 | 100.0 | 21.6 | **wins** +1.7 (19 of 20) | **loses** -15.8 (0 of 20) |
| Fixed 50, no modes | 66.3 | 99.8 | 0.1 | 99.1 | 0.1 | 100.0 | 0.7 | **loses** -4.7 (0 of 20) | **loses** -24.3 (0 of 20) |

### Service time triples, 1500 requests/s

| | Good, % | before | during | after | Critical good, during | p99 during, ms | Shed, % | Good vs Fixed 20, points (seeds won) | Critical vs Fixed 20 |
|---|---|---|---|---|---|---|---|---|---|
| Fixed 20 | 49.3 | 66.6 | 16.8 | 64.4 | 64.8 | 100.0 | 50.1 | | |
| Gradient | 50.4 | 66.3 | 18.7 | 66.2 | 39.5 | 100.0 | 49.2 | **wins** +1.1 (18 of 20) | **loses** -0.7 (5 of 20) |
| AIMD | 51.0 | 66.5 | 20.0 | 66.4 | 40.9 | 100.0 | 48.4 | **wins** +1.6 (20 of 20) | **loses** -6.0 (1 of 20) |
| Fixed 20, no modes | 51.0 | 66.6 | 19.8 | 66.5 | 26.2 | 100.0 | 48.1 | **wins** +1.7 (20 of 20) | **loses** -13.6 (0 of 20) |
| Gradient, no modes | 50.9 | 66.7 | 19.5 | 66.5 | 27.1 | 100.0 | 48.8 | **wins** +1.5 (19 of 20) | **loses** -12.7 (0 of 20) |
| Fixed 100 | 22.8 | 28.4 | 11.8 | 28.3 | 79.5 | 100.0 | 74.8 | **loses** -26.4 (0 of 20) | **wins** +18.7 (20 of 20) |
| Fixed 100, no modes | 11.6 | 18.2 | 0.0 | 16.7 | 0.0 | 100.0 | 22.0 | **loses** -37.6 (0 of 20) | **loses** -59.8 (0 of 20) |
| Fixed 10, no modes | 45.0 | 57.2 | 20.7 | 57.2 | 28.3 | 100.0 | 54.6 | **loses** -4.2 (0 of 20) | **loses** -18.3 (0 of 20) |
| Fixed 15, no modes | 50.6 | 65.5 | 20.9 | 65.4 | 31.8 | 100.0 | 48.9 | **wins** +1.3 (19 of 20) | **loses** -9.3 (0 of 20) |
| Fixed 30, no modes | 48.4 | 66.7 | 11.8 | 66.7 | 15.2 | 100.0 | 48.0 | **loses** -0.8 (4 of 20) | **loses** -17.2 (0 of 20) |
| Fixed 50, no modes | 44.2 | 66.6 | 0.0 | 66.0 | 0.0 | 100.0 | 22.9 | **loses** -5.0 (0 of 20) | **loses** -22.7 (0 of 20) |

### Workers drop from 10 to 3, 300 requests/s

| | Good, % | before | during | after | Critical good, during | p99 during, ms | Shed, % | Good vs Fixed 20, points (seeds won) | Critical vs Fixed 20 |
|---|---|---|---|---|---|---|---|---|---|
| Fixed 20 | 93.1 | 99.9 | 80.5 | 98.7 | 99.5 | 75.4 | 6.8 | | |
| Gradient | 93.3 | 99.9 | 81.0 | 98.8 | 99.3 | 76.1 | 6.6 | tie +0.1 (11 of 20) | **loses** -0.0 (3 of 20) |
| AIMD | 92.7 | 99.9 | 79.1 | 98.9 | 99.0 | 99.0 | 7.0 | tie -0.4 (9 of 20) | **loses** -0.1 (0 of 20) |
| Fixed 20, no modes | 98.1 | 99.9 | 94.5 | 99.9 | 96.2 | 93.9 | 1.6 | **wins** +5.0 (20 of 20) | **loses** -1.1 (0 of 20) |
| Gradient, no modes | 97.7 | 99.9 | 93.3 | 99.9 | 96.2 | 87.4 | 2.0 | **wins** +4.6 (20 of 20) | **loses** -1.1 (0 of 20) |
| Fixed 100 | 91.2 | 99.9 | 74.9 | 98.7 | 98.2 | 100.0 | 8.2 | **loses** -1.8 (4 of 20) | **loses** -0.4 (0 of 20) |
| Fixed 100, no modes | 77.4 | 99.9 | 32.2 | 99.9 | 32.0 | 100.0 | 0.0 | **loses** -15.6 (0 of 20) | **loses** -22.3 (0 of 20) |
| Fixed 10, no modes | 96.4 | 99.8 | 89.5 | 99.7 | 92.8 | 61.9 | 3.5 | **wins** +3.3 (20 of 20) | **loses** -2.2 (0 of 20) |
| Fixed 15, no modes | 97.6 | 99.9 | 92.9 | 99.9 | 96.6 | 76.0 | 2.3 | **wins** +4.5 (20 of 20) | **loses** -0.9 (0 of 20) |
| Fixed 30, no modes | 95.8 | 99.9 | 87.6 | 99.9 | 88.1 | 100.0 | 0.9 | **wins** +2.7 (20 of 20) | **loses** -3.7 (0 of 20) |
| Fixed 50, no modes | 77.5 | 99.9 | 32.5 | 99.9 | 32.4 | 100.0 | 0.0 | **loses** -15.5 (0 of 20) | **loses** -22.2 (0 of 20) |

### Workers drop from 10 to 3, 600 requests/s

| | Good, % | before | during | after | Critical good, during | p99 during, ms | Shed, % | Good vs Fixed 20, points (seeds won) | Critical vs Fixed 20 |
|---|---|---|---|---|---|---|---|---|---|
| Fixed 20 | 76.9 | 99.9 | 37.3 | 93.3 | 98.8 | 75.5 | 23.0 | | |
| Gradient | 80.6 | 99.9 | 44.3 | 97.4 | 83.2 | 95.1 | 19.2 | **wins** +3.7 (20 of 20) | **loses** -5.2 (0 of 20) |
| AIMD | 77.0 | 99.9 | 36.8 | 94.2 | 97.9 | 100.0 | 22.6 | **wins** +0.1 (15 of 20) | **loses** -0.3 (0 of 20) |
| Fixed 20, no modes | 82.9 | 99.9 | 48.7 | 99.9 | 58.1 | 100.0 | 16.6 | **wins** +5.9 (20 of 20) | **loses** -13.5 (0 of 20) |
| Gradient, no modes | 83.1 | 99.9 | 49.2 | 99.9 | 60.9 | 100.0 | 16.6 | **wins** +6.1 (20 of 20) | **loses** -12.6 (0 of 20) |
| Fixed 100 | 76.8 | 99.9 | 34.8 | 95.5 | 93.3 | 100.0 | 22.1 | tie -0.1 (6 of 20) | **loses** -1.8 (0 of 20) |
| Fixed 100, no modes | 66.5 | 99.9 | 0.2 | 99.3 | 0.2 | 100.0 | 0.0 | **loses** -10.3 (0 of 20) | **loses** -33.0 (0 of 20) |
| Fixed 10, no modes | 79.4 | 94.0 | 50.0 | 94.0 | 60.0 | 70.5 | 20.5 | **wins** +2.4 (20 of 20) | **loses** -15.1 (0 of 20) |
| Fixed 15, no modes | 82.9 | 99.3 | 49.9 | 99.3 | 65.6 | 89.8 | 17.0 | **wins** +6.0 (20 of 20) | **loses** -11.2 (0 of 20) |
| Fixed 30, no modes | 71.4 | 99.9 | 14.1 | 99.9 | 16.8 | 100.0 | 16.5 | **loses** -5.4 (0 of 20) | **loses** -27.3 (0 of 20) |
| Fixed 50, no modes | 66.6 | 99.9 | 0.2 | 99.4 | 0.2 | 100.0 | 0.2 | **loses** -10.3 (0 of 20) | **loses** -33.0 (0 of 20) |

### Workers drop from 10 to 3, 900 requests/s

| | Good, % | before | during | after | Critical good, during | p99 during, ms | Shed, % | Good vs Fixed 20, points (seeds won) | Critical vs Fixed 20 |
|---|---|---|---|---|---|---|---|---|---|
| Fixed 20 | 71.7 | 96.7 | 27.9 | 90.6 | 98.2 | 76.9 | 28.2 | | |
| Gradient | 71.9 | 92.1 | 30.5 | 93.0 | 73.0 | 100.0 | 27.9 | **wins** +0.1 (15 of 20) | **loses** -7.2 (0 of 20) |
| AIMD | 72.7 | 97.9 | 26.8 | 93.5 | 95.8 | 100.0 | 26.8 | **wins** +1.0 (19 of 20) | **wins** +0.3 (20 of 20) |
| Fixed 20, no modes | 75.2 | 96.7 | 32.1 | 96.8 | 41.0 | 100.0 | 24.3 | **wins** +3.4 (20 of 20) | **loses** -19.0 (0 of 20) |
| Gradient, no modes | 76.9 | 99.1 | 32.2 | 99.3 | 42.0 | 100.0 | 22.7 | **wins** +5.1 (20 of 20) | **loses** -17.6 (0 of 20) |
| Fixed 100 | 73.5 | 99.6 | 25.0 | 95.8 | 89.9 | 100.0 | 25.3 | **wins** +1.7 (20 of 20) | **loses** -1.5 (0 of 20) |
| Fixed 100, no modes | 65.9 | 99.9 | 0.0 | 97.8 | 0.0 | 100.0 | 0.0 | **loses** -5.8 (0 of 20) | **loses** -32.0 (0 of 20) |
| Fixed 10, no modes | 64.9 | 80.6 | 33.3 | 80.8 | 42.8 | 72.4 | 35.0 | **loses** -6.8 (0 of 20) | **loses** -25.6 (0 of 20) |
| Fixed 15, no modes | 72.8 | 92.6 | 33.2 | 92.6 | 47.8 | 91.8 | 27.1 | **wins** +1.0 (20 of 20) | **loses** -17.6 (0 of 20) |
| Fixed 30, no modes | 67.9 | 98.9 | 5.8 | 98.9 | 7.4 | 100.0 | 22.8 | **loses** -3.8 (0 of 20) | **loses** -29.2 (0 of 20) |
| Fixed 50, no modes | 66.3 | 99.8 | 0.0 | 99.2 | 0.0 | 100.0 | 0.5 | **loses** -5.3 (0 of 20) | **loses** -31.6 (0 of 20) |

### Workers drop from 10 to 3, 1500 requests/s

| | Good, % | before | during | after | Critical good, during | p99 during, ms | Shed, % | Good vs Fixed 20, points (seeds won) | Critical vs Fixed 20 |
|---|---|---|---|---|---|---|---|---|---|
| Fixed 20 | 49.4 | 66.6 | 18.9 | 62.6 | 89.2 | 93.3 | 50.5 | | |
| Gradient | 50.2 | 66.3 | 19.1 | 65.1 | 76.4 | 86.4 | 49.7 | **wins** +0.7 (17 of 20) | **wins** +3.1 (16 of 20) |
| AIMD | 49.6 | 66.5 | 18.2 | 64.1 | 95.4 | 100.0 | 49.9 | **wins** +0.1 (18 of 20) | **wins** +4.8 (20 of 20) |
| Fixed 20, no modes | 50.8 | 66.6 | 19.3 | 66.5 | 25.6 | 100.0 | 48.8 | **wins** +1.4 (20 of 20) | **loses** -22.4 (0 of 20) |
| Gradient, no modes | 51.1 | 66.7 | 20.0 | 66.6 | 27.3 | 87.8 | 48.8 | **wins** +1.6 (20 of 20) | **loses** -21.1 (0 of 20) |
| Fixed 100 | 23.8 | 28.4 | 14.7 | 28.2 | 77.4 | 100.0 | 73.8 | **loses** -25.6 (0 of 20) | **wins** +9.5 (20 of 20) |
| Fixed 100, no modes | 11.3 | 18.2 | 0.0 | 15.8 | 0.0 | 100.0 | 22.0 | **loses** -38.0 (0 of 20) | **loses** -68.8 (0 of 20) |
| Fixed 10, no modes | 44.8 | 57.2 | 19.9 | 57.2 | 26.9 | 73.0 | 55.1 | **loses** -4.6 (0 of 20) | **loses** -27.4 (0 of 20) |
| Fixed 15, no modes | 50.3 | 65.5 | 19.9 | 65.4 | 30.6 | 92.5 | 49.6 | **wins** +0.8 (18 of 20) | **loses** -18.3 (0 of 20) |
| Fixed 30, no modes | 45.3 | 66.7 | 2.5 | 66.7 | 3.2 | 100.0 | 48.7 | **loses** -4.1 (0 of 20) | **loses** -29.9 (0 of 20) |
| Fixed 50, no modes | 44.2 | 66.6 | 0.0 | 66.1 | 0.0 | 100.0 | 22.7 | **loses** -5.1 (0 of 20) | **loses** -31.3 (0 of 20) |

