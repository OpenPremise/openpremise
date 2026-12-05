# grammar: models and proofs

The Lean 4 models of the libraries and languages the checker reads, and the theorems the readings cite.

Start with **Python name resolution: tracking the origin of a value**, in [h7/](h7/requirements.md) and
`H7Lexical.lean`. It answers one question about a synchronous Python subset: at one use site, is the value used one
that a call to a designated verifier produced? The node's `requirements.md` states the claim, its scope and its
children; follow each claim to the premises it names in [premises/PREMISES.json](/premises/PREMISES.json) and to
their footings.

Other families of files here:

- One file per library model, such as `FlaskOpenSession.lean` or `BcryptCheckpw.lean`.
- [proposers/](proposers/requirements.md): requirements for the Django, FastAPI and Flask readers.

The profile-specific proofs live in [profiles/](/profiles/README.md). The Lean module roots are declared in
[lakefile.toml](/lakefile.toml).
