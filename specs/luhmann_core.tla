---- MODULE luhmann_core ----
EXTENDS Sequences, Naturals, FiniteSets, TLC

(*
  Minimal, computational model of Luhmann's core social-system ideas.

  Scope: a social system is represented by an ordered sequence of
  successful communications. An external disturbance may affect a system,
  but it does not directly append a communication or change the boundary.

  Semantic assumptions:
  - Understanding means successful communicative processing, not agreement.
  - "Predecessor" is a deliberately abstract causal/meaning relation.
  - The model does not claim that a numerical identifier is a real meaning.
*)

CONSTANT COMMIDS, DISTURBANCES, MAXCOMM

VARIABLES history, boundary, disturbance

vars == <<history, boundary, disturbance>>

(*
  A communication record contains:
  id:           a finite identifier for the communication
  predecessor:  the immediately preceding communication (or 0 initially)
  understood:   whether the communication is successful

  Only understood communications are admitted to history.
*)
COMM ==
  [id: COMMIDS,
   predecessor: COMMIDS \union {0},
   understood: BOOLEAN]

Init ==
  /\ history = <<>>
  /\ boundary = {}
  /\ disturbance = "none"

(*
  Environment event: disturbance changes only.
  This is the explicit abstraction of an exogenous perturbation.
*)
EnvEvent ==
  /\ disturbance' \in DISTURBANCES
  /\ history' = history
  /\ boundary' = boundary

(*
  System event: only the system may append a communication.
  A communication must follow the previous one and must be understood.
*)
SystemAction ==
  /\ Len(history) < MAXCOMM
  /\ \E c \in COMM:
       /\ c.understood
       /\ c.id \notin boundary
       /\ c.predecessor =
            IF Len(history) = 0
            THEN 0
            ELSE history[Len(history)].id
       /\ history' = Append(history, c)
       /\ boundary' = boundary \union {c.id}
  /\ disturbance' = disturbance

Next == EnvEvent \/ SystemAction

Spec ==
  /\ Init
  /\ [][Next]_vars
  /\ WF_vars(SystemAction)

(*
  Structural properties
*)
BoundaryConsistent ==
  boundary = {history[k].id : k \in 1..Len(history)}

CommunicationChain ==
  /\ \A k \in 1..Len(history):
       /\ history[k].understood
       /\ IF k = 1
          THEN history[k].predecessor = 0
          ELSE history[k].predecessor = history[k-1].id
  /\ Len(history) <= MAXCOMM

EveryCommunicationUnderstood ==
  \A k \in 1..Len(history):
    history[k].understood

NoDuplicateCommunication ==
  Cardinality(boundary) = Len(history)

SelfReproducing ==
  Len(history) > 0 => history[Len(history)].predecessor = 0
    \/ \E k \in 1..Len(history)-1:
         history[k].id = history[Len(history)].predecessor

(*
  Temporal property: under weak fairness, reproduction eventually reaches
  the finite configured horizon.
*)
EventuallyReproduces == <> (Len(history) = MAXCOMM)

====
