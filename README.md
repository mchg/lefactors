# LEFactors

## Low Energy Factorization Clock
*suitable for use as an Xcode Command Line Tool project*

Designed by Michael Griffiths

December 2026

LEFactors is an exercise in applying Swift Concurrency to a simple integer factorizer.

Its effect is a one second console update loop that can be observed for the purposes of amusement and learning.

Primes are displayed in descending order as a non-coalesced multiset simulated using Array.

Programmers can set any upper or lower range limit for the random input selection but bit depths closer to UInt.max often time out.

The implementation is deliberately simple as my goal was to study the most sensible and efficient way to arrange the program elements.

LLM assistance was used for some optimization passes, and helpful examples from various sources was also gratefully received.

Memory usage ramps according to the upper and lower limits, then stabilises after a time.

If running unattended, please first monitor resource consumption, just in case.
