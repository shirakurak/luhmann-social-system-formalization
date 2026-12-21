# Mathematical Definition of the Current Model

This document supplements [`luhmann_core.tla`](../../../specs/luhmann_core.tla)
by giving a strict set-theoretic description of the state space and transition
relation. It defines the current finite model, not a complete mathematical
reconstruction of Luhmann's theory.

## Notation

This document uses the notation for tuples and records and two ways of
building a new set from a set `S`.

### Tuples `<<…>>`

`<<a, b, c>>` denotes a tuple (an ordered group of values) in TLA+. It
corresponds to `(a, b, c)` in mathematics.

In TLA+, a tuple is the same thing as a sequence: a function whose domain is
`1..n`.

```text
<<a, b, c>> : {1, 2, 3} → values
<<a, b, c>>[1] = a
<<a, b, c>>[2] = b
<<a, b, c>>[3] = c
```

Indices start at `1`. Because `0` is not in the domain, the value of
`<<a, b, c>>[0]` is undefined. The tuple with no elements is the empty
sequence `<<>>`.

This document uses tuples in the following places:

- the tuple of state variables `vars = <<history, boundary, disturbance>>`,
  where `vars[2]` is `boundary`;
- a state `s = <<h, b, d>>`;
- values of history, such as `<< [id ↦ 2, …], [id ↦ 1, …] >>`.

`vars` groups the three state variables into one value. This lets the single
expression `vars' = vars` state that none of the three state variables changes.
`[][Next]_vars` states that every step either satisfies `Next` or leaves
`vars` unchanged (stuttering).

### Records `[…]`

A record is a value that has one value for each field name. TLA+ writes a
single record with `↦` and a set of records with `:`.

```text
[id ↦ 2, predecessor ↦ 0, understood ↦ TRUE]
[id: COMMIDS, predecessor: COMMIDS ∪ {0}, understood: BOOLEAN]
```

The first is a single record, and one value is written for each field. The
second is a set of records, and a set of candidate values is written for each
field. This set consists of all records that can be built by choosing one value
from each field's candidates.
`BOOLEAN` is `{TRUE, FALSE}`.

The second expression can be written with set-builder notation as follows:

```text
[id: COMMIDS, predecessor: COMMIDS ∪ {0}, understood: BOOLEAN]
  = { [id ↦ i, predecessor ↦ p, understood ↦ u] |
        i ∈ COMMIDS, p ∈ COMMIDS ∪ {0}, u ∈ BOOLEAN }
```

The value of a field is obtained with `.`.

```text
r = [id ↦ 2, predecessor ↦ 0, understood ↦ TRUE]
r.id = 2
r.predecessor = 0
r.understood = TRUE
```

In TLA+, a record is also a function, and its domain is the set of field
names. As in `x ↦ x^2` in mathematics, `↦` means "maps to". For example, the
`r` above is the following function whose domain is the set of field names
`{"id", "predecessor", "understood"}`:

```text
r : {"id", "predecessor", "understood"} → values
r["id"]          = 2
r["predecessor"] = 0
r["understood"]  = TRUE
```

Thus, `r` is a single record that maps `"id"` to `2`, `"predecessor"` to `0`,
and `"understood"` to `TRUE`. `r.id` is the same as `r["id"]`.

This document defines `COMM` with the `:` notation, which denotes a set of
records. On the other hand, it writes the elements of history with the `↦`
notation, which denotes a single record. Thus, each element of history is an
element of `COMM`, and the following holds:

```text
[id ↦ 2, predecessor ↦ 0, understood ↦ TRUE] ∈ COMM
```

In programming languages, Ruby's `Data` (Ruby 3.2 and later) and Java's
`record` (Java 16 and later) are close to a single record. In both, the set of
fields is fixed by the declaration, values cannot be modified, and equality
compares contents.

```ruby
Comm = Data.define(:id, :predecessor, :understood)
c = Comm.new(id: 2, predecessor: 0, understood: true)
c.id  # => 2
```

```java
record Comm(int id, int predecessor, boolean understood) {}
var c = new Comm(2, 0, true);
c.id();  // => 2
```

They differ in the following points:

- `Comm` is a type, and `c` is a value of that type. TLA+ has no types:
  `COMM` is a set, and `c ∈ COMM` is membership in a set.
- The `id` of `Comm` can hold any integer. In `[id: COMMIDS, …]`, `id` is
  limited to elements of `COMMIDS`, so `COMM` is a finite set of 24 elements.
- Ruby's `Hash` also holds a value for each field name, but it differs from a
  record in that keys can be added or removed and values can be overwritten.

### The set of sequences `Seq(S)`

In TLA+, a sequence of length `n` is a function whose domain is `1..n` and
whose values belong to `S`. `Seq(S)` is the set of all finite sequences of
elements of `S`. The standard module `Sequences` defines it as follows:

```text
Seq(S) = ⋃ { [1..n → S] | n ∈ Nat }
```

Here, `[1..n → S]` is the set of all functions from `{1, …, n}` to `S`. When
`n = 0`, `1..0 = {}`, and there is exactly one function with an empty domain.
This is the empty sequence `<<>>`.

For example, `h = <<c1, c2>>` is the following function:

```text
h : {1, 2} → S
h[1] = c1
h[2] = c2
Len(h) = 2
```

`Len(h)` is the number of elements in the domain of `h`. Because `Seq(S)` has
no upper bound on length, it is an infinite set whenever `S` is not empty.

### The power set `P(S)`

`P(S)` is the set of all subsets of `S`.

```text
P(S) = {T | T ⊆ S}
```

TLA+ writes it as `SUBSET S`. `T ∈ P(S)` and `T ⊆ S` are equivalent. The
elements of `P(S)` are not elements of `S` but subsets of `S`. If `S` is
finite, `|P(S)| = 2^|S|`.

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

In the current configuration, the number of elements of `COMM` is:

```text
|COMM| = |COMMIDS| × |COMMIDS ∪ {0}| × |BOOLEAN| = 3 × 4 × 2 = 24
```

## Ranges of the state variables

### 1. History

`history` is the finite sequence of accepted communications. Its range is:

```text
HISTORY = {h ∈ Seq(COMM) | Len(h) ≤ MAXCOMM}
```

Thus, every value of `history` is a sequence whose elements belong to `COMM`.
`Seq(COMM)` is an infinite set, but limiting the length to at most `MAXCOMM`
makes `HISTORY` a finite set.

In the current configuration, counting the sequences of length 0 to 3 gives:

```text
|HISTORY| = 24^0 + 24^1 + 24^2 + 24^3 = 1 + 24 + 576 + 13,824 = 14,425
```

This number is the size of the range, not the number of reachable values of
`history`. For example, the following value belongs to `HISTORY`, but it is not
reachable because it contains an element whose `understood` is `FALSE` and a
duplicated identifier:

```text
<< [id ↦ 1, predecessor ↦ 0, understood ↦ FALSE],
   [id ↦ 1, predecessor ↦ 3, understood ↦ TRUE] >>
```

### 2. Boundary

`boundary` is the set of communication identifiers appearing in history. Its
range is:

```text
BOUNDARY = P(COMMIDS)
```

Here, `P(COMMIDS)` is the power set of `COMMIDS`. Thus, a value of `boundary`
is not an identifier itself but a set of identifiers. In the current
configuration, the range consists of the following eight sets:

```text
BOUNDARY = { {}, {1}, {2}, {3}, {1, 2}, {1, 3}, {2, 3}, {1, 2, 3} }
|BOUNDARY| = 2^3 = 8
```

In every reachable state,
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

In the current configuration, the number of elements of the set of all states
is:

```text
|S_all| = 14,425 × 8 × 3 = 346,200
```

### Example state

The following is an example of a reachable state in which all three state
variables have values:

```text
history     = << [id ↦ 2, predecessor ↦ 0, understood ↦ TRUE],
                 [id ↦ 1, predecessor ↦ 2, understood ↦ TRUE] >>
boundary    = {1, 2}
disturbance = "d1"
```

This state is reached from the initial state by, for example, the following
transitions:

1. `SystemAction` adds a communication with `id = 2`. Because it is the first
   communication, `predecessor = 0`.
2. `SystemAction` adds a communication with `id = 1`. Because the preceding
   identifier is `2`, `predecessor = 2`.
3. `EnvEvent` changes `disturbance` to `"d1"`. `history` and `boundary` do not
   change.

`boundary` equals the set of identifiers `2` and `1` appearing in `history`.
The length of `history` is 2, which is less than `MAXCOMM = 3`, so one more
communication can be added from this state.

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
