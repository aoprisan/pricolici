# Does a higher level of overloads stop false alarms?

Written by `just alarms`. Don't edit it by hand. "Old" is the core of commit `139a20e`, where 5% overloads
in a window end Normal. "New" is `4993c42`, where it takes 20%. The seeds (701 to 720) and loads hadn't been
run before the criteria in [DESIGN.md](DESIGN.md#false-alarms) were committed. It is a simulation, not
production traffic.

