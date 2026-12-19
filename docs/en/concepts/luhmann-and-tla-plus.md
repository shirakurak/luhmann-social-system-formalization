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

## The three selections of communication and `understood`

In the current TLA+ model, each communication's `understood` is represented as
a Boolean, and only understood communications are added to `history`. This
simplifies the idea that understanding completes a communication. The model
does not, however, include the distinction between information and utterance,
or the difference between understanding and acceptance/rejection.
