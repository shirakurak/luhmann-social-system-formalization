# Explanation of TLA+ and Temporal Properties

This document introduces the basics of TLA+ and TLC using a small example before
examining the Luhmann formalization.

## What TLA+ is

TLA stands for **Temporal Logic of Actions**, devised by Leslie Lamport.

- **Temporal Logic**: expresses properties over time, such as "always holds" or
  "eventually happens".
- **of Actions**: describes a single step of state change (an action) as a
  relation between the current value `x` and the next value `x'`.
- **"+"**: marks the specification language that adds set theory, modules, and
  definitions on top of the TLA logic.

Specifications written in TLA+ can be checked with the **TLC** model checker,
which exhaustively explores the reachable states.

## What TLC is

TLC is a program that reads a TLA+ specification and mechanically checks
whether its properties hold. It is included in the repository as
[`tools/tla2tools.jar`](../../../tools/tla2tools.jar).

TLC checks a specification as follows:

1. Starting from the states that satisfy `Init`, it enumerates every state
   reachable through `Next`.
2. It checks invariants (for example, `InBounds`) in every enumerated state, and
   temporal properties (for example, `EventuallyThree`) over whole executions,
   which are sequences of states.
3. If a property fails, it prints the sequence of transitions leading to the
   violation as a **counterexample**.

Whereas tests try only some execution paths, TLC examines every path within a
finite bound. It is called *model* checking because constants and similar
parameters are fixed in a `.cfg` file, cutting the specification down to a
finite instance (a model) that is then checked.

### Requirements

TLC is written in Java, so running it requires **Java (a JDK)**. On macOS, for
example, it can be installed with Homebrew:

```bash
brew install openjdk
echo 'export PATH="/opt/homebrew/opt/openjdk/bin:$PATH"' >> ~/.bash_profile  # ~/.zshrc for zsh
source ~/.bash_profile
java -version
```

Without Java, the command prints `Unable to locate a Java Runtime.` Also,
`../../tools/tla2tools.jar` in the command is a relative path, so running it
outside the stated directory (for example, `specs/learning`) fails with
`ClassNotFoundException: tlc2.TLC`.

## What state transitions represent

The basic TLA+ model describes a system with three elements:

- **State variables** represent the system at a point in time.
- **Initial states** describe where executions begin.
- **Next-state relations** describe transitions from one state to another.

For example, a computation that starts with `n = 0` and increases `n` by one
can be represented as state transitions. TLA+ does not directly describe one
line of a program; it describes the permitted behavior as predicates and
transitions.

The correspondence is roughly:

| TLA+ | Role |
| --- | --- |
| `VARIABLE n` | Declares a state variable |
| `Init == n = 0` | Describes the initial state |
| `n' = n + 1` | Describes the value in the next state |
| `Next == ...` | Groups permitted transitions |
| `Spec == Init /\ [][Next]_vars` | Describes all execution behavior |

`n'` is the value of `n` in the next state, while `n` is its value in the
current state. A transition that does not update a state variable can be
written explicitly:

```tla
UNCHANGED n
```

### Safety, liveness, and fairness

Three terms appear when verifying a specification. They are illustrated here
with the counter example below, where `n` increases from 0 to 3.

- **Safety**: "something bad never happens".
  Example: `n` is always at most 3 (it never becomes 4).
- **Liveness**: "something good eventually happens".
  Example: `n` eventually becomes 3.
- **Fairness**: an assumption that "an enabled transition is not ignored
  forever". Example: if `n` can keep being increased, it is eventually
  increased.

The three elements above determine which transitions are allowed, so safety
can be verified with them alone. However, the allowed transitions include
"doing nothing", so the three elements alone also allow an execution that does
nothing forever, and liveness does not hold. To verify liveness, add fairness to
the three elements (see [Liveness and fairness](#liveness-and-fairness)).

## A minimal executable example

[`../../../specs/learning/counter.tla`](../../../specs/learning/counter.tla) is a
counter that starts at zero and increases to a maximum value of three.

```tla
Increment ==
  /\ n < 3
  /\ n' = n + 1

Next == Increment \/ UNCHANGED n
```

`UNCHANGED n` permits a transition that does not increase the counter. The
example also configures checks for:

```tla
InBounds == n <= 3
EventuallyThree == <> (n = 3)
```

Run it with:

```bash
cd specs/learning
java -cp ../../tools/tla2tools.jar tlc2.TLC -config counter.cfg counter
```

The repository can later wrap this command in a repeatable script.

### Reading the output

The run ends with lines like these (excerpt):

```text
Finished computing initial states: 1 distinct state generated ...
Checking temporal properties for the complete state space with 4 total distinct states ...
Model checking completed. No error has been found.
8 states generated, 4 distinct states found, 0 states left on queue.
```

| Output | Meaning |
| --- | --- |
| `1 distinct state` (initial states) | Only `n = 0` satisfies `Init` |
| `4 distinct states found` | The reachable states are `n = 0, 1, 2, 3` |
| `8 states generated` | Total states produced by transitions, counting revisits |
| `No error has been found.` | No counterexample to `InBounds` or `EventuallyThree` |

A TLC *state* is an assignment of values to all state variables at one point.
This example has only the variable `n`, so a state is determined by the value of
`n`.

`generated` exceeds `distinct` because each state produces successors through
both `Increment` and `UNCHANGED n`:

| State | `Increment` | `UNCHANGED n` | Produced |
| --- | --- | --- | --- |
| (initial) | — | — | 1 |
| `n = 0` | → 1 | → 0 | 2 |
| `n = 1` | → 2 | → 1 | 2 |
| `n = 2` | → 3 | → 2 | 2 |
| `n = 3` | none (`n < 3` is false) | → 3 | 1 |
| Total | | | 8 |

TLC does not expand a state it has already seen. Therefore, even a
specification whose executions run forever is checked in finite time when it has
finitely many distinct states.

## Invariants

An invariant is a property that should hold in every reachable state:

```tla
InBounds == n <= 3
```

TLC can evaluate this expression in each reachable state. If it finds a
violation, it returns a concrete transition sequence from an initial state to
the violating state.

Invariants and temporal properties can both be expressed as TLA+ formulas,
but they describe different things:

- An invariant: every current state satisfies the property.
- Liveness: the desired event eventually occurs in an execution.
- Safety: a bad event does not occur.

A typical invariant may be combined with temporal safety as `[][Safety]`.

## Temporal properties

A temporal property describes the behavior of a complete sequence of states
over time.

The principal operators are:

| Operator | Meaning |
| --- | --- |
| `[]P` | `P` always holds |
| `<>P` | `P` eventually holds |
| `P ~> Q` | Whenever `P` holds, `Q` eventually holds |

The formula:

```tla
[]InBounds
```

means "the counter is always at or below its maximum."

The formula:

```tla
<> (n = 3)
```

means "the counter eventually reaches three."

However, `<>P` may not hold depending on the environment or fairness
assumptions. In the counter example, once `n = 2`, the model may choose either
`Increment` or `UNCHANGED n`. If it keeps choosing `UNCHANGED n`, it never
reaches `n = 3`.

## Liveness and fairness

Fairness is an assumption about executions: an action that remains possible
should not be ignored indefinitely.

The counter example specifies weak fairness:

```tla
WF_vars(Increment)
```

Weak fairness means that if an action remains enabled continuously, it is
eventually selected. Once `n = 3`, `Increment` is disabled, so fairness is no
longer needed after the counter reaches its goal.

Without fairness, TLC also considers executions that repeatedly choose
`UNCHANGED n`. Consequently, liveness results must be interpreted together
with their fairness assumptions.

TLA+ primarily distinguishes:

- `WF_x(A)`: weak fairness. If an action remains enabled, it eventually runs.
- `SF_x(A)`: strong fairness. An action is not ignored indefinitely even if
  it is enabled only intermittently.

Fairness makes it possible to discuss reachability under a reasonable
scheduling assumption rather than abstractly alone. It does not prove that an
actual concurrent system will always make progress.

## What state variables should contain

State variables should contain only the information needed for the properties
being verified. For example, a model that verifies a system boundary may need:

- a history;
- a boundary;
- an external disturbance.

Adding details that are not needed for verification can cause state-space
explosion. Formalization should therefore begin with a simple abstraction and
strengthen it gradually rather than modeling every aspect of the theory at once.

## Reading counterexamples

When TLC finds an invariant or temporal-property violation, it outputs a
counterexample as a transition sequence.

Check:

1. What is the initial state?
2. Which transition leads toward the violation?
3. At what point is the property first violated?
4. Does the counterexample reveal an ambiguity in the model or a problem in
   the theory interpretation?

A valid counterexample may still expose an issue with the interpretation.
Conversely, a counterexample that does not represent the intended theory may
indicate an unsuitable abstraction or model constants.

## Study loop

Use this sequence to deepen understanding:

1. Change the minimal model and observe how its state count changes.
2. Weaken or strengthen an invariant and construct a violation.
3. Remove `WF` and confirm that liveness can fail.
4. Add `SF` and distinguish behavior that requires strong fairness.
5. Relate expressions in the current Luhmann model to the basic constructions
   above.

## Correspondence with the current Luhmann model

In [`../../../specs/luhmann_core.tla`](../../../specs/luhmann_core.tla):

- `history`, `boundary`, and `disturbance` are state variables;
- `Init` describes the initial state;
- `EnvEvent` and `SystemAction` are actions;
- `Next` lists permitted transitions;
- `BoundaryConsistent` and the other invariants are safety properties;
- `EventuallyReproduces` is a temporal property;
- `WF_vars(SystemAction)` specifies weak fairness for the system action.

While reading it, relate each formula to `n`, `Increment`, and `InBounds` in
the executable example.
