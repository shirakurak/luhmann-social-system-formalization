# The Relationship Between Luhmann's Social Systems Theory and the TLA+ Model

This document explains how concepts from Luhmann's social systems theory are
represented in the current TLA+ model, and what is not represented.

Luhmann's concepts themselves are explained in
[`luhmann-social-systems.md`](luhmann-social-systems.md) and
[`general-and-social-systems-theory.md`](general-and-social-systems-theory.md);
the basics of TLA+ and TLC are explained in [`tla-plus.md`](tla-plus.md). The
project's research question, provisional claim, model, and limitations are
presented in [`../formalization.md`](../formalization.md).

## General systems theory and the TLA+ model

Formalization in TLA+ describes a system in the general framework of states
and transitions, which does not depend on any particular discipline. In that
sense, the form of the model itself is close to the level of general systems
theory.

The model becomes a model of a "social system" when its states and
transitions are interpreted as a chain of communications. For example,
reading `history` as a sequence of communications is a choice that maps a
general state-transition form onto the operation specific to social systems.

"State" and "transition" are terms of state transition systems, not basic
terms of Luhmann's social systems theory. What Luhmann places at the
foundation of the theory is not the state but communication as an operation.

This mapping is not written in the formulas. Taking `SystemAction` in
[`../../../specs/luhmann_core.tla`](../../../specs/luhmann_core.tla) as an
example, the same single transition can be read in two ways:

- as form: one record with `id`, `predecessor`, and `understood` is appended
  to the end of `history`;
- as interpretation: a new communication occurs, following the immediately
  preceding communication.

TLA+ and TLC deal only with the former. Renaming `history` to `orders` and
`understood` to `paid` does not change the result of TLC's check. The meaning
"communication" is supplied by the person who reads the variable names, field
names, and comments.

TLC therefore guarantees only properties on the side of form. For example,
that `CommunicationChain` holds shows that each record's `predecessor` equals
the `id` of the immediately preceding record. Whether this adequately captures
what Luhmann calls a chain of communications is a question on the side of
interpretation, and TLC cannot check it.

## What formalization can establish, and why it matters

### Checking a model and validating a model

Model checking establishes whether a model satisfies the specified
properties. Whether the model adequately represents its target is a separate
question. Software engineering calls the former verification and the latter
validation. This distinction always arises when formal methods are used; it is
not specific to this project.

Ordinary system verification, however, has ways to narrow the gap between the
two questions:

- there is an implementation, so recorded executions can be compared against
  the behaviors the model permits;
- there is a designer, who can confirm whether the specification matches the
  intent.

Neither is available when the target is Luhmann's theory. The target is a
theory written in natural language; there is no artifact to execute and no
designer who can settle the interpretation. Only the interpretation of the
literature supports the model's validity.

### Relation to mathematical models in general

This holds for mathematical models in general, not only for TLA+. A TLA+
specification is a kind of mathematical model, and
[`mathematical-model.md`](mathematical-model.md) writes the same model in
terms of sets and relations. Changing the notation leaves the mapping "read
the elements of this set as communications" outside the mathematics.

In the empirical sciences, this mapping can be tested by measurement. Once a
variable is mapped to an observable quantity, the model's predictions can be
compared with observations. The current model has no such convention; `id` is
not a value obtained by observing anything.

### The value of formalization

The value of formalization therefore does not lie in showing that Luhmann's
theory is correct. It can lie in the following three points.

1. Making interpretive choices explicit. What natural language can leave
   ambiguous must be decided before it can be written as a formula. The
   decisions are recorded in the mapping table in
   [section 3.1 of the formalization report](../formalization.md#31-mapping-between-theory-and-model-elements).
2. Mechanically examining the consequences of those decisions. Consequences
   or counterexamples that are not immediately visible from the assumptions
   give grounds for revising the interpretation.
3. Comparing multiple interpretations. The same concept can be formalized in
   two ways to examine which properties differ.

The current model delivers little beyond point 1. Most of the checked
invariants follow directly from the conditions of `SystemAction`, so the
absence of violations is not a new finding
([section 9 of the formalization report](../formalization.md#9-limitations-and-next-steps)).

Even so, point 1 has revealed something. `SystemAction` does not use the value
of `disturbance`. As a result, operational closure in the current model cannot
be distinguished from the system being unrelated to its environment.
Luhmann's operational closure means that a system is exposed to disturbances
from its environment while processing them through its own operations. In
this respect the current model departs from the theory.

One way to move on to points 2 and 3 is to build a model that responds to
disturbances without the disturbances themselves entering the history, and to
compare its properties with those of the current model
([section 10 of the formalization report](../formalization.md#10-possible-extensions)).

## Correspondence with basic TLA+ constructions

In [`../../../specs/luhmann_core.tla`](../../../specs/luhmann_core.tla):

- `history`, `boundary`, and `disturbance` are state variables;
- `Init` describes the initial state;
- `EnvEvent` and `SystemAction` are actions;
- `Next` lists permitted transitions;
- `BoundaryConsistent` and the other invariants are safety properties;
- `EventuallyReproduces` is a temporal property;
- `WF_vars(SystemAction)` specifies weak fairness for the system action.

While reading it, relate each formula to `n`, `Increment`, and `InBounds` in
the executable example in [`tla-plus.md`](tla-plus.md).

## How to read `history` and `boundary`

Both `history` and `boundary` record accepted communications, but they answer
different questions.

| State variable | Shape of the value | Question it answers |
|---|---|---|
| `history` | a sequence of communications (ordered) | in what order communications have followed one another |
| `boundary` | a set of `id`s (unordered) | which communications are inside the system |

### `history`: the record of what has followed

`history` is the sequence of communications accepted so far, in the order in
which they occurred. The initial state is the empty sequence `<<>>`, and one
element at a time is appended to the end. Elements are never removed or
reordered.

`history` records the result of continuation; what determines how
communication continues is `SystemAction`. `SystemAction` sets the
`predecessor` of a new communication to the `id` of the last element of
`history`. Only for the first communication is it `0`. A new communication
therefore always connects to the immediately preceding one.

The order is determined by position in `history` and by the `predecessor`
links. The numerical order of `id`s has nothing to do with it.

### `boundary`: the set of what is inside

`boundary` is the set of `id`s that appear in `history`. The specification
uses it in three ways:

- as a condition for appending: `c.id \notin boundary`. An `id` that is
  already inside cannot be used for a new communication;
- extended together with appending: `boundary' = boundary \union {c.id}`. The
  same transition that appends one element to `history` also adds its `id` to
  `boundary`;
- unchangeable by the environment: in `EnvEvent`, `boundary' = boundary`.

Because of the second point, `boundary` always equals the set of `id`s that
appear in `history`. `BoundaryConsistent` states this as an invariant.

In Luhmann's theory, the boundary of a system is not a line drawn from
outside; the system's own operations produce it. The current model simplifies
this to the form "the elements inside increase only through `SystemAction`".

`boundary` can be computed from `history`, so as information it is a copy of
`history`. The current model does not include the system itself observing the
distinction between system and environment, or drawing the boundary by
meaning.

### A concrete example

In the example state in [`mathematical-model.md`](mathematical-model.md),
`history` contains two communications whose `id`s are `2` and `1`, in that
order, and `boundary` is `{1, 2}`.

- The `predecessor` of the second communication is `2`, the `id` of the first.
- If a third communication is appended, its `predecessor` is `1`. Its `id` is
  chosen from the values not yet in `boundary`.
- When `EnvEvent` occurs, `history` and `boundary` do not change.

## The three selections of communication and `understood`

In the current TLA+ model, each communication's `understood` is represented as
a Boolean, and only understood communications are added to `history`. This
simplifies the idea that understanding completes a communication. The model
does not, however, include the distinction between information and utterance,
or the difference between understanding and acceptance/rejection.
