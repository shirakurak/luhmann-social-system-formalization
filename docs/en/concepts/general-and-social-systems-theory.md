# The Relationship Between General Systems Theory and Social Systems Theory

This document explains how general systems theory, which treats systems
across disciplines, relates to social systems theory, which treats society as
a system, focusing on Luhmann's position. Detailed explanations of individual
concepts are in [`luhmann-social-systems.md`](luhmann-social-systems.md).

## What is general systems theory?

General systems theory is a program proposed by the biologist Ludwig von
Bertalanffy in the 1940s and 1950s. It asked whether objects studied
separately in physics, biology, the social sciences, and other fields share
common principles as "systems," and sought to describe those principles
across disciplines.

Its main ideas are:

- **Whole and parts:** A whole is not the simple sum of its parts; properties
  of the whole emerge from the relations among the parts.
- **Open systems:** Systems such as organisms maintain a stable state while
  exchanging matter and energy with their environment.
- **Isomorphism across fields:** Phenomena in different fields can share
  structures that can be described in the same form.

Around the same time, Wiener and others developed cybernetics, which treated
control through feedback and communication as mechanisms common to machines,
organisms, and society. General systems theory and cybernetics became a shared
foundation for theories that understand society as a system.

## From general systems theory to social systems theory

In sociology, Talcott Parsons used systems ideas systematically. Parsons
understood society as a system composed of action and tried to explain social
structure in terms of the functions a system must fulfill to persist (the
AGIL scheme).

### The AGIL scheme

The AGIL scheme is a framework that Parsons developed with his collaborators
in the 1950s. It holds that any system of action must meet the following four
functional problems (functional requirements) to persist. AGIL is formed from
their initial letters.

| Function | Problem | Main area in society as a whole |
| --- | --- | --- |
| **A: Adaptation** | Obtaining resources from the environment and allocating them within the system. | The economy |
| **G: Goal attainment** | Setting the system's goals and mobilizing resources toward them. | Politics |
| **I: Integration** | Coordinating the parts of the system, containing conflict, and keeping the system together. | The societal community, through law and norms |
| **L: Latent pattern maintenance** | Maintaining values and motivation and passing them on to the next generation and new members. | Family, education, religion |

A and G concern the system's relation to what lies outside it (its
environment), while I and L concern the system's interior. In addition, A and
L are on the side that prepares the means for realizing ends (instrumental),
while G and I are on the side that realizes the ends and the system's unity
themselves (consummatory).

The scheme is applied repeatedly, not only to society as a whole but also to
its parts. A company, for example, can be analyzed as persisting by raising
funds and staff (A), setting and pursuing business goals (G), coordinating its
departments (I), and maintaining employees' values and motivation to work (L).

### Luhmann's reworking

Luhmann studied with Parsons at Harvard in 1960–61, but later built his own
social systems theory. While drawing on general systems theory and
cybernetics, Luhmann replaced several of their central assumptions.

Parsons's theory is called **structural functionalism**. It proceeds in the
order of first assuming a social structure and then asking which functions are
fulfilled to maintain that structure.

Luhmann reversed this order and called his own position **functional
structuralism**. Without presupposing structures, he sought to compare and
explain structures themselves from the standpoint of function: for a given
problem, what solutions are possible? Comparing different means that can
solve the same problem (**functional equivalents**) became central to his
functional analysis.

Luhmann also did not adopt the AGIL scheme's fixed set of four functions.
Function systems such as the economy, law, politics, and science are not
deduced from four functions; they are treated as having differentiated in the
course of history.

## Luhmann's position: three levels

In the first chapter of his major work *Social Systems* (*Soziale Systeme*,
1984), Luhmann organizes systems into the following three levels.

| Level | Content |
| --- | --- |
| General level | Systems in general |
| Types of systems | Machines, organisms, social systems, psychic systems |
| Types of social systems | Interactions, organizations, societies |

In this arrangement, general systems theory sits above the individual types of
systems. Social systems theory is positioned as a specification of the general
concepts of general systems theory (system/environment, complexity,
self-reference, and so on) for one type of system: social systems.

What matters here is that society is not treated *by analogy* with organisms
or machines. After defining features common at the general level, Luhmann
holds that each type of system has its own kind of operation. For example,
organisms reproduce themselves through the processes of life, psychic systems
through consciousness, and social systems through communication.

## Departures from general systems theory

Luhmann replaced the assumptions of general systems theory as follows.

| Earlier general systems theory | Luhmann's social systems theory |
| --- | --- |
| Understands a system through the whole/part distinction | Understands a system through the system/environment distinction |
| Open systems: maintain their state through exchange with the environment | Operational closure: a system produces its next operations only through its own operations, while remaining open to perturbations from the environment |
| A system maintains a structure given from outside | Autopoiesis: a system produces its own elements from its own elements |

Autopoiesis was originally a concept created by the biologists Maturana and
Varela to explain living systems. Luhmann generalized it and used it as a
form of system that applies not only to life but also to consciousness and
communication.

### Cautions

- Maturana himself was cautious about applying autopoiesis to social systems.
  Luhmann's usage is not a direct borrowing of the original biological
  concept; it includes his own generalized interpretation.
- Luhmann's "general systems theory" does not simply inherit Bertalanffy's
  general systems theory; it is Luhmann's own reconstruction.

## Relation to this project

Formalization in TLA+ describes a system in the general framework of states
and transitions, which does not depend on any particular discipline. In that
sense, the form of the model itself is close to the level of general systems
theory.

The model becomes a model of a "social system" when its states and
transitions are interpreted as a chain of communications. For example,
reading `history` as a sequence of communications is a choice that maps a
general state-transition form onto the operation specific to social systems.
For the validity of this mapping, see
[`../formalization-purpose.md`](../formalization-purpose.md).

**Key point:** General systems theory deals with concepts common to systems in
general, and social systems theory specifies them for social systems, whose
operation is communication. In doing so, Luhmann replaced earlier assumptions:
from whole/part to system/environment, and from open systems to operational
closure and autopoiesis.

- How does social systems theory differ from theories that compare society to
  an organism?

## References

- Ludwig von Bertalanffy, *General System Theory: Foundations, Development,
  Applications*, 1968.
- Niklas Luhmann, *Soziale Systeme: Grundriß einer allgemeinen Theorie*, 1984.
  (English translation: *Social Systems*, Stanford University Press, 1995)
- Humberto R. Maturana and Francisco J. Varela, *Autopoiesis and Cognition:
  The Realization of the Living*, 1980.
