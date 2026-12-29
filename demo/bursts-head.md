# Does a higher level of pressure stop the remaining false alarms?

Written by `just bursts`. Don't edit it by hand. "Old" is the core of commit `4993c42`, where high latency
ends Normal when 30% of requests fail or are refused. "New" is `04d1747`, where it takes 50%. The seeds (721
to 740) and loads hadn't been run before the criteria in
[DESIGN.md](DESIGN.md#the-other-half-of-the-false-alarms) were committed. It is a simulation, not production
traffic.

