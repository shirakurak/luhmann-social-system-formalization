# Mathematical Definition of the Current Model

This document supplements [`luhmann_core.tla`](../../../specs/luhmann_core.tla)
by giving a strict set-theoretic description of the state space and transition
relation. It defines the current finite model, not a complete mathematical
reconstruction of Luhmann's theory.

## Constants and state variables

The current model has the following constants:

- `COMMIDS`: the finite set of communication identifiers;
- `DISTURBANCES`: the finite set of environmental disturbances;
- `MAXCOMM`: the maximum history length.

Constants do not depend on a state and remain fixed throughout a verification
configuration.

The current configuration uses:

```text
COMMIDS = {1, 2, 3}
DISTURBANCES = {"none", "d1", "d2"}
MAXCOMM = 3
```

The state variables are:

- `history`
- `boundary`
- `disturbance`

A state variable has a value in each state, and its value may change after a
transition. The tuple of state variables is written as:

```text
vars = <<history, boundary, disturbance>>
```

## Definition of communication

`COMM` is the set of communication records that can be created.

```text
COMM =
  [id: COMMIDS,
   predecessor: COMMIDS ∪ {0},
   understood: BOOLEAN]
```

This means that every `c ∈ COMM` has the following fields:

```text
c.id ∈ COMMIDS
c.predecessor ∈ COMMIDS ∪ {0}
c.understood ∈ BOOLEAN
```

`c.id` is a finite identifier for the communication.
`c.predecessor` is the identifier of the preceding communication and is `0`
for the first communication. `c.understood` is Boolean, but it represents a
successful processing condition rather than agreement.

`COMMIDS` is the set of identifiers, while `COMM` is the set of records
containing identifiers, predecessor relations, and understood values.

## Ranges of the state variables

### 1. History

`history` is the finite sequence of accepted communications. Its range is:

```text
HISTORY = {h ∈ Seq(COMM) | Len(h) ≤ MAXCOMM}
```

Thus, every value of `history` is a sequence whose elements belong to `COMM`.

### 2. Boundary

`boundary` is the set of communication identifiers appearing in history. Its
range is:

```text
BOUNDARY = P(COMMIDS)
```

Here, `P(COMMIDS)` is the power set of `COMMIDS`. In every reachable state,
the boundary is derived from history as follows:

```text
boundary = {history[k].id | k ∈ 1..Len(history)}
```

### 3. Disturbance

`disturbance` represents a disturbance provided by the environment.

```text
DISTURBANCE = DISTURBANCES
```

In the current configuration, its range is:

```text
DISTURBANCE = {"none", "d1", "d2"}
```

## State space

A state is a tuple that assigns one value to each of the three state variables:

```text
s = <<h, b, d>>
```

where:

```text
h ∈ HISTORY
b ∈ BOUNDARY
d ∈ DISTURBANCE
```

The set of all theoretically possible states is their Cartesian product:

```text
S_all = HISTORY × BOUNDARY × DISTURBANCE
```

This set includes values satisfying the variable ranges, but it does not
include reachability constraints imposed by the transitions. Reachable states
are determined by the initial state and transition relation.

## Initial state

The initial-state set contains one state:

```text
S0 = { << <<>>, {}, "none" >> }
```

In TLA+, it is expressed by:

```tla
Init ==
  /\ history = <<>>
  /\ boundary = {}
  /\ disturbance = "none"
```

## Transition relation

Let the tuple of state variables be
`vars = <<history, boundary, disturbance>>`. The transition relation `R` is
a binary relation connecting a current state `s` to a next state `s'`.

```text
R ⊆ S × S
(s, s') ∈ R
```

In the current model:

```text
R = EnvEvent ∪ SystemAction
```

An environment transition updates only disturbance:

```text
EnvEvent(s, s') =
  s'.disturbance ∈ DISTURBANCES
  /\ s'.history = s.history
  /\ s'.boundary = s.boundary
```

A system transition appends a communication that is understood and preserves
the predecessor relation:

```text
SystemAction(s, s') =
  Len(s.history) < MAXCOMM
  /\ ∃ c ∈ COMM:
       c.understood
       /\ c.id ∉ s.boundary
       /\ c.predecessor =
            IF Len(s.history) = 0
            THEN 0
            ELSE s.history[Len(s.history)].id
       /\ s'.history = Append(s.history, c)
       /\ s'.boundary = s.boundary ∪ {c.id}
       /\ s'.disturbance = s.disturbance
```

In TLA+:

```tla
Next == EnvEvent \/ SystemAction

Spec ==
  /\ Init
  /\ [][Next]_vars
```

To add weak fairness:

```tla
Spec ==
  /\ Init
  /\ [][Next]_vars
  /\ WF_vars(SystemAction)
```

## Reachable states

The reachable-state set `Reachable` contains all states that can be reached
from `S0` by applying the transition relation `R` finitely many times:

```text
Reachable =
  {s ∈ S_all |
   ∃ n ∈ Nat,
   ∃ s0, s1, ..., sn:
     s0 ∈ S0
     /\ sn = s
     /\ ∀ k ∈ 0..n-1: (sk, sk+1) ∈ R}
```

Consequently:

```text
S0 ⊆ Reachable ⊆ S_all
```

In the current configuration, constants, the maximum history length, and the
transition relation make the number of states finite. TLC can therefore
exhaustively check the reachable states.
