# Research Framework for the Formalization

## Research subject

This project examines how selected claims from Niklas Luhmann's social systems
theory can be represented as a formal model. Its focus is the idea that social
systems reproduce themselves through communication, and that environmental
events do not directly become operations of the system.

The project does not treat formalization as a way to prove the theory true.
Instead, it uses formal modeling to make one interpretation explicit and to
examine the assumptions and consequences of that interpretation.

## Research question

How can one interpretation of self-reproduction and operational closure in
Luhmann's social systems theory be represented as a finite state-transition
model, and what can checking that model reveal about the interpretation's
assumptions, consequences, and limits?

## Provisional central claim

The contribution of this project is methodological: formalization can make
the mapping from theoretical concepts to model elements explicit, and model
checking can examine the properties and counterexamples that follow within a
specified finite model. These results concern the formalized interpretation;
they do not establish that the interpretation is sociologically adequate or
that Luhmann's theory is true of real societies.

## Why use this approach?

Formalization requires choices about what counts as a state, an operation, a
transition, and a property to be checked. Making those choices explicit helps
distinguish claims drawn from the theory from assumptions introduced to build
the model. TLC can then exhaustively explore the reachable states of a finite
configuration and provide concrete counterexamples when a checked property
fails.

This is one complementary research approach, not a replacement for textual
interpretation, conceptual analysis, or empirical research. Model checking
can assess consequences and internal consistency within a model; it cannot
decide whether the model is a sound sociological interpretation.

## Research process

The project follows this cycle:

1. Select a theoretical claim and clarify its meaning from relevant sources.
2. State how the claim and its concepts are represented in the model.
3. Specify states, transitions, assumptions, and properties in TLA+.
4. Use TLC to check the properties and inspect counterexamples within a finite
   configuration.
5. Reconsider the interpretation and compare alternative assumptions or
   representations where useful.

## Current model and result

The current model represents `history` as a sequence of communications,
`boundary` as the set of their identifiers, and `disturbance` as an
environmental perturbation. Each communication has an `id`, a `predecessor`,
and a Boolean `understood` value.

For the configured finite model, TLC found 48 reachable states and no
invariant or temporal-property violations. This establishes only that the
specified properties hold in that configuration under the model's assumptions.
It is not evidence that the corresponding claims hold in real social systems.

There is an important limitation in the current representation: `disturbance`
can change, but `SystemAction` does not use it. The model therefore rules out
direct insertion of an environmental event into the communication history,
but does not represent how a system responds to a disturbance or how
structural coupling works. In addition, some checked properties are enforced
by the transition conditions themselves, so the absence of violations is not
an independent validation of those assumptions.

## Scope and next steps

The model does not currently formalize meaning, double contingency, structural
coupling, organizations, media, power, or functionally differentiated
subsystems. Nor does it decide whether the chosen mappings are faithful to
Luhmann's theory.

Further work should make the relationship between source claims, modeling
choices, and checked properties more explicit. Comparing alternative
representations and examining how their properties differ would make the
results more informative. Any extension should state which additional
theoretical claim it is intended to clarify.

## How the repository documents fit together

- This document is the central research framework: it states the question,
  provisional claim, method, and scope.
- The [formalization report](./formalization.md) documents the current model,
  its assumptions, checked properties, and TLC results.
- The [concept explanations](./concepts/README.md) provide supporting
  explanations of the theory and formal methods.
- The [TLA+ specification](../../specs/luhmann_core.tla) and
  [verification log](../../verification/tlc.log) are the executable model
  and its recorded result.
- The [README](../../README.md) is the repository entry point.
