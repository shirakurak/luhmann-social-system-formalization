# Luhmann social-system core formalization

This directory contains a small TLA+ model for formalizing and verifying a
minimal interpretation of Niklas Luhmann's theory of social systems.

## Selected formalism

TLA+ is used because the core claims are state-transition and temporal claims:

- a system changes through communications;
- communications build a closed chain of self-reproduction;
- environmental disturbances are not direct system operations;
- reproduction can eventually continue.

TLA+ is also a more direct fit than a theorem prover for finding counterexamples
and testing liveness. Lean/Coq would be appropriate for formalizing the
mathematical metatheory or logic first, and Alloy would be stronger for
exploring a finite relational model without temporal liveness.

## Core model

The state contains:

- `history`: an ordered sequence of communications;
- `boundary`: identifiers of communications admitted to the system;
- `disturbance`: an exogenous input that can change independently.

The environment can change `disturbance` only. `SystemAction` is the only action
that appends to `history` and changes `boundary`.

A communication record has:

- `id`;
- `predecessor`;
- `understood`.

"Understanding" means successful processing, not agreement. A communication
enters the history only when `understood` is true.

## Meaning of the properties

- `BoundaryConsistent`: the boundary contains exactly the communications in
  history.
- `CommunicationChain`: all admitted communications are understood and each
  communication after the first refers to the preceding communication.
- `EveryCommunicationUnderstood`: no unsuccessful communication is admitted.
- `NoDuplicateCommunication`: no communication is admitted twice.
- `SelfReproducing`: the newest communication has a valid predecessor or the
  initial predecessor marker.
- `EventuallyReproduces`: with weak fairness, the finite model reaches the
  configured reproduction horizon.

## What the model does not establish

This is an axiomatic abstraction, not a complete reconstruction of Luhmann.
It does not formalize meaning, media, double contingency, structural coupling,
power, organizations, or functional subsystems. It also does not encode
the full Luhmannian difference of system/environment or the sociological
interpretation of "understanding."

## Run

The model is intended for TLC, for example:

```bash
cd specs
java -cp ../tools/tla2tools.jar tlc2.TLC -config luhmann_core.cfg luhmann_core
```

The [`luhmann_core.cfg`](specs/luhmann_core.cfg) file supplies the finite model values.

For a repeatable verification run:

```bash
./scripts/run_tlc.sh
```

The formal report is available in [`docs/formalization.md`](docs/formalization.md),
and the verification log is stored in [`verification/tlc.log`](verification/tlc.log).

## Verification result

A TLC run using `tla2tools.jar` found:

- 190 states generated;
- 48 distinct states;
- 0 states left on the queue;
- no invariant or temporal-property violation.

The configured run is finite and complete for `COMMIDS = {1,2,3}`,
`MAXCOMM = 3`, and the two disturbance values.
