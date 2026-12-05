# Requirements

## V. What it is for

- V1: OpenPremise lets people state in natural language what their software must do, and formally verifies what it can.
- V2: A repository's requirements sit in a requirements.md at its root.
- V3: Every requirement reads one of three words: holds, not established or disproven.
- V4: OpenPremise holds itself to this: this repository states its requirements here and has no test suite.
- V5: The key properties come first: the ones whose failure would matter most to the people who rely on the system.

## R. What a reading is

- R1: A requirement that holds cites a theorem in this tree that anyone can replay.
- R2: Every theorem names what ties it to the code: a proof, or a named premise.
- R3: A requirement that holds names every premise it rests on, each premise's footing, and the next step up.
- R4: "Not established" always comes with the work that would establish it.
- R5: A requirement with nothing to check reads not established.
- R6: The same input always gives the same reading.
- R7: The word is computed by the gate from the records in this tree; nobody writes it.
- R8: A disproof names what it rests on, as a holds does.
- R9: Every count of requirements that hold is printed with the premises they rest on and how many of those are proved.

## P. What a premise must be to carry a holds

- P1: A premise is about something pinned outside the claim: a library release, the language, a host or a tool. What the code under test does is never a premise; it is a requirement to prove.
- P2: A premise has a footing of a known kind: a model validated against the release itself, a run on an isolated host, or a read by someone other than its author against a named reference. At genesis grade (P12) a read may be its author's.
- P3: A footing is a record anyone can check again: what was pinned, who wrote it, who ran or read it, and what was observed.
- P4: A footing shows the premise could have failed: a planted fault was reported as a fault.
- P5: A premise carries only inside what its footing covers: the exact release in use and the stated domain, with every known disagreement named.
- P6: A premise is not the claim again: the claim fails on a planted fault in the code under test, and its premises can all be true together.
- P7: A footing made only by its author carries nothing, except at genesis grade (P12); a contributor's footing counts once this tree's own gate has made it again.
- P8: A footing lapses when the bytes it was made on change.
- P9: A counterexample to a premise turns every requirement resting on it to not established, and whoever relies on it is told.
- P10: A requirement resting on a premise that fails any of these reads not established, naming the test and the work that would pass it.
- P11: A holds names its weakest footing first.
- P12: Genesis grade: while this tree's floor admits it, a premise may carry a holds on a footing its author made alone, one read with its places or the author's own run; every holds that rests on it says so first, and its record names the work that would raise it.

## A. How it is built

- A1: A small kernel decides; everything else is data the kernel reads.
- A2: The requirements tree mirrors the directory tree and the proof tree as the system architecture, over time all the way down the dependency graph to kernel level.
- A3: Every premise sits in one ledger with its footing, and a premise's debt falls when a proof lands beneath it, down to the kernel.
- A4: Every lifecycle is declared once, and the words a customer reads are generated from that declaration.
- A5: Everything the system is built from is named and pinned: the toolchain, the sources and the inputs.
- A6: The system is checked by proofs, builds and boundary checks.
- A7: A model is tied to the code it models by a proof over the code's own bytes, or by a tool whose reading is a premise with a footing.

## G. The open graph

- G1: Anyone's agent can add a formal model of a premise their code depends on and have it verified at the fidelity they need.
- G2: A contributor's private code stays private.
- G3: A premise enters at a visible starting grade, and review raises it.
- G4: Anyone can host the graph and check every proof in it independently.
- G5: The graph can formalise the world's software, step by step, down to its fundamentals.
- G6: Entry is open and carrying a holds is earned: a stated premise carries nothing until it has a footing.
- G7: The graph shows every premise anyone depends on and, for each, what would give it a footing.
- G8: Open agent skills teach the method: stating requirements, modelling a library, and checking a claim with the graph and OpenPremise.
- G9: What is open is under the Apache 2.0 licence.

## C. The customer's path

- C1: OpenPremise reads a repository's requirements.md and the code the customer sends, and gives each requirement it can check a verdict.
- C2: The customer sees what will leave a repository before it leaves.
- C3: Every run tells the customer something useful and names one next step.
- C4: OpenPremise keeps the reading current: on every change the customer is told which requirements still hold, which no longer do, and which cannot yet be checked, with the work that would let them be.
- C5: There is one product on prepaid credit: a check is priced at a stated rate per input token, and model work it forwards at what that work costs plus a stated margin.
- C6: Everything OpenPremise offers a customer it does for itself, over the same API, on an ordinary key.
- C7: A holds is delivered to a customer with each premise it rests on and its footing, and only at or above the footing the customer's key asks for.
- C8: When a premise a customer relies on falls, the customer is told which.
- C9: Where a repository has no requirements.md, an agent with the open skills drafts one from the README, the documents and the tests, for a person to edit.
- C10: A holds that is shown wrong is repaired before other work on that reader, and the customer who was served it is told.

## S. Scale

- S1: Every gap is a named piece of work with its own done-when, visible in the tree, that an agent can pick up.
- S2: Symbolia delivers learned insights for speeding up our own development process through OpenPremise.
- S3: Coverage follows use: the libraries and frameworks most software rests on are prioritised in building the open graph.
