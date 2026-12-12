# Purpose and Significance of the Formalization

## What this project aims to clarify

This project does not aim to prove that Luhmann's social systems theory is
correct using TLA+. It aims to make explicit how the theory has been
interpreted in a model and to examine what follows from that model's
assumptions.

Formalization can be useful in several ways:

- Abstract claims can be expressed as states and transitions, making the
  interpretation and its assumptions explicit.
- TLC can exhaustively explore a finite model and check for counterexamples
  to specified invariants and temporal properties.
- Sharing a model makes it possible to discuss the mapping between concepts
  and model elements, as well as the assumptions, in concrete terms.

## What the current model shows

The current TLA+ model represents `history` as a sequence of communications,
`boundary` as a set of their identifiers, and `disturbance` as an
environmental perturbation. It represents `understood` as a Boolean value.

For the configured finite model, TLC found 48 reachable states and no
invariant or temporal-property violations. This shows that the specified
properties hold within the bounds and assumptions of that finite model. It
does not prove that Luhmann's theory is true of real social systems.

## Limitations and next steps

Choosing which theoretical concepts to represent as variables and transitions
always involves interpretation. For example, representing `understood` as a
Boolean value and the boundary as a set of identifiers in the history are
modeling choices, not the theory itself. TLC cannot determine whether these
mappings are sociologically valid.

To make the formalization more meaningful, it is necessary to explain which
claim from the original theory is being represented, how its concepts map to
elements of the model, and why particular properties are checked. Comparing
different interpretations or assumptions can further clarify their
consequences.

## Position of this project

The immediate goal is not to prove the theory correct, but to formalize one
interpretation of Luhmann's claims and examine its assumptions, consequences,
and limits. This is a way to deepen one's understanding and to create a
concrete basis for discussion between sociological concepts and formal
methods.
