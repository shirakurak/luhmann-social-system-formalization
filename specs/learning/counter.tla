---- MODULE counter ----
EXTENDS Naturals, TLC

VARIABLE n

vars == <<n>>

Init == n = 0

Increment ==
  /\ n < 3
  /\ n' = n + 1

Next == Increment \/ UNCHANGED n

Spec ==
  /\ Init
  /\ [][Next]_vars
  /\ WF_vars(Increment)

InBounds == n <= 3

EventuallyThree == <> (n = 3)

====
