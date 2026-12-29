# Does how much is refused tell a busy service from an overloaded one?

Written by `just pressure`. Don't edit it by hand. In commit `bcc9f73`, latency can end Normal only while at
least 30% of the requests fail or are refused at the limit. "No fix" is `ce633a2`, and "the first fix" is
`f88cf73`, where latency had to last three windows. The seeds (401 to 420) and loads hadn't been run before
the criteria in [DESIGN.md](DESIGN.md#busy-or-overloaded) were committed. It is a simulation, not production
traffic.

