# Luhmann's Social Systems Theory: Core Formalization Report

This report documents the current model and its verification. For the
project's central research question, provisional claim, method, and scope,
see the [research framework](./formalization-purpose.md).

## 1. Scope and claims

This work formalizes the following core ideas from Luhmann's social systems
theory as a finite-state transition system:

- Social systems reproduce themselves through communication.
- Communications accumulate through a sequence of relations.
- Environmental disturbances are not direct internal operations; they are
  perturbations originating outside the system.
- The system boundary consists of communications selected internally.

The model is not a complete reconstruction of Luhmann's theory. It is a
minimal core designed to be verifiable.

## 2. Formal method

TLA+ was chosen because the subject can be expressed in terms of state
transitions, reachable states, invariants, and temporal reachability, rather
than primarily as a type system or proof calculus.

TLC enumerates reachable states in a finite model and returns a concrete
transition trace if it finds a counterexample. In particular, it can check:

- preservation of operational closure;
- consistency between the boundary and the history;
- prevention of duplicate communications;
- the absence of direct injection of environmental disturbances;
- reachability of reproduction within a finite number of steps under weak
  fairness.

Lean and Coq are better suited to proving more abstract theorems. Alloy is
well suited to counterexample exploration over finite structures, but TLA+ is
more direct for the reachability and fairness properties considered here.

## 3. State space

The state variables are:

- `history`: the sequence of accepted communications;
- `boundary`: the set of communication identifiers appearing in the history;
- `disturbance`: a disturbance originating from the environment.

A communication has the following fields:

- `id`
- `predecessor`
- `understood`

`understood` represents whether the communication was understood, but not
whether it was agreed with. In the model, this state is an abstraction of
Luhmann's three selections of communication (information, utterance, and
understanding), used as a success condition for communication.

## 4. Transitions

### Environment transition

The environment transition updates only `disturbance`.

- It does not change `history`.
- It does not change `boundary`.

This makes explicit the closure assumption that the environment does not
directly add elements to the system's communication history.

### System transition

The system transition appends only communications that satisfy all of the
following conditions:

- `understood = TRUE`;
- the identifier is not already in the boundary;
- the first communication has predecessor `0`;
- each later communication refers to the immediately preceding communication.

Thus, the system does not generate an internal state directly from an external
event; it selects a new communication in relation to the existing sequence.

## 5. Properties checked

### Invariants

- `BoundaryConsistent`: the boundary is exactly the set of identifiers in the
  history.
- `CommunicationChain`: communications are understood and preserve the
  predecessor relation.
- `EveryCommunicationUnderstood`: unsuccessful communications do not enter the
  history.
- `NoDuplicateCommunication`: no communication is accepted more than once.
- `SelfReproducing`: the latest communication refers to the initial
  predecessor marker or to a communication already in the history.

### Temporal property

- Under weak fairness, if the system transition remains possible, the model
  eventually reaches the finite horizon.

The property is expressed as:

```tla
EventuallyReproduces == <> (Len(history) = MAXCOMM)
```

## 6. TLC verification results

The configuration is:

- `COMMIDS = {1,2,3}`
- `DISTURBANCES = {"none","d1","d2"}`
- `MAXCOMM = 3`

The verification confirmed:

- Initial states: 1
- Reachable states: 48
- Generated transition states: 190
- Invariant violations: none
- Temporal-property violations: none
- Maximum exploration depth: 5

This is exhaustive model checking for the finite configuration; it is not a
mathematical proof of a general proposition.

## 7. Interpretive assumptions

The model assumes that:

1. Communications occur one at a time as discrete events.
2. The predecessor relation is an identifiable sequential relation.
3. Understanding can be represented as a Boolean value.
4. The boundary can be represented as the set of identifiers in the history.
5. The environment can provide disturbances but cannot directly select the
   history.

These are working assumptions used to make a core aspect of Luhmann's theory
verifiable.

## 8. Limitations

The following concepts are not formalized:

- double contingency;
- the selectivity of communication;
- the distinction between meaning and information;
- structural coupling between psychic and social systems;
- media and generalized symbolic media;
- decision communication;
- functionally differentiated subsystems;
- codes such as those of politics, the economy, law, and science.

Therefore, the model should be understood as verifying one aspect of Luhmann's
theory, not the theory as a whole.

## 9. Possible extensions

The next step could be to extend the core model gradually to structural
coupling and organizations:

1. A double-contingency model with visible choices.
2. Multiple system boundaries and mutual perturbations.
3. An organizational model representing decisions as sequences of
   communication.
4. Finite models of media and differentiated codes.
