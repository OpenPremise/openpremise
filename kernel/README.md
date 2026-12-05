# kernel: the checker

Start with [RUN-YOUR-OWN-CHECKER.md](RUN-YOUR-OWN-CHECKER.md). It builds the checker, runs it on a supplied sample
and reads the verdict.

A check follows one profile from its input to a claim:

1. **The input.** A snapshot of the thing checked, written by a collector or by hand. The supplied ones are in
   [samples/](samples/).
2. **The facts.** The profile's fact-makers in [src/](src/) read the input and write facts. The folder of each maker
   is named by its kinds prefix: `pd` for declared PostgreSQL, `ho` for observed HTTP, and so on
   ([READING-THE-TREE.md](/.github/READING-THE-TREE.md) lists them).
3. **The rules.** Each profile folder under [profiles/](profiles/) holds its rules, kinds, words and its
   `CLAIMS-TABLE.json`, which says which premises each obligation rests on.
4. **The claim.** The checker reads the rules over the facts and writes one claim per obligation: holds, disproven or
   not established, with the premises and work behind it.

[cases/](cases/) holds case folders with expected facts and answers; each has its own `README.md`. What this folder
promises is in [requirements.md](requirements.md).
