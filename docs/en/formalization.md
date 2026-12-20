# Luhmann's Social Systems Theory: Research Framework and Core Formalization

## Contents

- [1. Introduction](#1-introduction)
  - [1.1. Research question and central claim](#11-research-question-and-central-claim)
- [2. Theoretical scope and formalization approach](#2-theoretical-scope-and-formalization-approach)
  - [2.1. Scope and claims](#21-scope-and-claims)
  - [2.2. Formal method](#22-formal-method)
- [3. State space](#3-state-space)
  - [3.1. Definition of a finite-state transition system](#31-definition-of-a-finite-state-transition-system)
- [4. Transitions](#4-transitions)
  - [4.1. Environment transition](#41-environment-transition)
  - [4.2. System transition](#42-system-transition)
- [5. Properties checked](#5-properties-checked)
  - [5.1. Invariants](#51-invariants)
  - [5.2. Temporal property](#52-temporal-property)
- [6. TLC verification results](#6-tlc-verification-results)
- [7. Interpretive assumptions](#7-interpretive-assumptions)
- [8. Limitations and next steps](#8-limitations-and-next-steps)
- [9. Possible extensions](#9-possible-extensions)
- [How the repository documents fit together](#how-the-repository-documents-fit-together)

## 1. Introduction

### 1.1. Research question and central claim

This paper asks how one interpretation of self-reproduction and operational
closure in Luhmann's social systems theory can be represented as a finite
state-transition model under explicit assumptions. It also asks what checking
such a model can reveal about the interpretation's assumptions, consequences,
and limits.

The provisional central claim is methodological: formalization can make the
mapping from theoretical concepts to model elements explicit, and model
checking can examine properties and counterexamples within a specified finite
model. The resulting evidence concerns the formalized interpretation; it does
not establish that the interpretation is sociologically adequate or that
Luhmann's theory is true of real societies.

This approach complements, rather than replaces, textual interpretation,
conceptual analysis, and empirical research. Formalization requires choices
about what counts as a state, operation, transition, and property to be
checked. Making those choices explicit helps distinguish claims drawn from
the theory from assumptions introduced to build the model. TLC exhaustively
explores reachable states in a finite configuration and provides concrete
counterexamples when a checked property fails.

The research proceeds iteratively: clarify a theoretical claim against
relevant sources, state the modeling choices, specify the model in TLA+, and
examine TLC's results and counterexamples before revisiting the interpretation
or model. Where useful, alternative assumptions or representations can be
compared.

## 2. Theoretical scope and formalization approach

### 2.1. Scope and claims

This work formalizes the following core ideas from Luhmann's social systems
theory as a finite-state transition system:

- Social systems reproduce themselves through communication.
- Communications accumulate through a sequence of relations.
- Environmental disturbances are not direct internal operations; they are
  perturbations originating outside the system.
- The system boundary consists of communications selected internally.

The model is not a complete reconstruction of Luhmann's theory. It is a
minimal core designed to be verifiable.

### 2.2. Formal method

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

### 3.1. Definition of a finite-state transition system

A finite-state transition system is a model consisting of the following three
elements:

- `S`: a finite set of states;
- `S0`: a set of initial states, usually consisting of a single state;
- `R`: a transition relation on `S`; `(s, s') \in R` means that the state
  moves from `s` to the next state `s'`.

In this model, each state is represented as the tuple of variables
`<<history, boundary, disturbance>>`. The state set can therefore be defined
as follows:

```text
S = { <<history, boundary, disturbance>> |
      history is a sequence of accepted communications,
      boundary is the set of identifiers appearing in history,
      disturbance is an element of DISTURBANCES }
```

Finiteness follows because the set of communication identifiers `COMMIDS`,
the set of disturbances `DISTURBANCES`, and the upper bound on history length
`MAXCOMM` are all finite. Consequently, the number of reachable states is
finite, and TLC can exhaustively check all of them.

TLA+ maps the elements above as follows:

- `S0` is defined by `Init`;
- `R` is the transition relation defined by `Next`;
- `Spec` represents the behaviors allowed by the initial state and transition
  relation.

```tla
Init ==
  /\ history = <<>>
  /\ boundary = {}
  /\ disturbance = "none"

Next == EnvEvent \/ SystemAction

Spec ==
  /\ Init
  /\ [][Next]_vars
  /\ WF_vars(SystemAction)
```

## 4. Transitions

### 4.1. Environment transition

The environment transition updates only `disturbance`.

- It does not change `history`.
- It does not change `boundary`.

This makes explicit the closure assumption that the environment does not
directly add elements to the system's communication history.

### 4.2. System transition

The system transition appends only communications that satisfy all of the
following conditions:

- `understood = TRUE`;
- the identifier is not already in the boundary;
- the first communication has predecessor `0`;
- each later communication refers to the immediately preceding communication.

Thus, the system does not generate an internal state directly from an external
event; it selects a new communication in relation to the existing sequence.

## 5. Properties checked

### 5.1. Invariants

- `BoundaryConsistent`: the boundary is exactly the set of identifiers in the
  history.
- `CommunicationChain`: communications are understood and preserve the
  predecessor relation.
- `EveryCommunicationUnderstood`: unsuccessful communications do not enter the
  history.
- `NoDuplicateCommunication`: no communication is accepted more than once.
- `SelfReproducing`: the latest communication refers to the initial
  predecessor marker or to a communication already in the history.

### 5.2. Temporal property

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

## 8. Limitations and next steps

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

In the current model, `disturbance` can change, but `SystemAction` does not use
its value. The model therefore rules out direct insertion of environmental
events into the communication history, but does not represent how a system
responds to a disturbance or how structural coupling works. In addition, some
checked properties are enforced by the transition conditions themselves, so
the absence of violations is not an independent validation of those
assumptions.

Further work should make the relationship between source claims, modeling
choices, and checked properties more explicit, and compare how alternative
representations or assumptions affect the results. Each extension should
state which theoretical claim it is intended to clarify.

## 9. Possible extensions

The next step could be to extend the core model gradually to structural
coupling and organizations:

1. A double-contingency model with visible choices.
2. Multiple system boundaries and mutual perturbations.
3. An organizational model representing decisions as sequences of
   communication.
4. Finite models of media and differentiated codes.

## How the repository documents fit together

This paper is the main document, bringing together the research question,
provisional central claim, method, current model and verification, and
limitations. Supporting explanations of concepts, theory, TLA+, and
references are in [`concepts/`](./concepts/README.md), while the executable
specification is in [`../../specs/`](../../specs/). The verification log is
available at [`../../verification/tlc.log`](../../verification/tlc.log).
