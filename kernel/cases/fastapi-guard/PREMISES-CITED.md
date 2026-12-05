# The three guard-form premises, line by line

A reference: every line of what the three guard-form premises do not establish, and which operand of the rule set
answers it. Start at this folder's `README.md`.

An unserved draft claims table of this folder, since removed, cited three run-footed rows of `premises/PREMISES.json`
on one line of the obligation `ROUTE-GUARD-1`. The served table is `kernel/profiles/python/fastapi/CLAIMS-TABLE.json`:
its line `IDENT-1` reads the same rule (`guard1_obligation`) over its own premise set and release bounds. The three
rows still stand in the ledger, and this page still reads them. Each row's footing record
(`premises/footings/ID.json`) carries a list of what it does not establish. This page takes every line of the three
lists and says which operand of the rule set reads it, and whether the rule asks no more than the row's cases show.

| row | id |
|---|---|
| route form | `3a9a2c4f1c469098fdacdc858629c083c90bdfde370f22590c38ccfb20f4edb7` |
| guard form | `752095106db20e6d4ee5667b3c42baaf9507c38c3cbebddcdff9c2d6d91fa14f` |
| header read | `903370677dea6ece7690d425fc604ccf5d0303e7c12e29e9967d2813ca01acdd` |

**The answer in one line: the rule asks more than the cases show, so no holds and no disproven of the draft table
was to be released.** Each row speaks of its tried module alone. The rule reads the written form the row's
statement gives, which is wider than the module that was run. That is why the draft was never served. What closes
the difference is named under each group.

## The lines on the form (route form 1 and 8; guard form 1, 8 and 9; header read 1 and 8)

| line | the rule's operand | asks no more than the cases show |
|---|---|---|
| route form 1: an application of another form | `fastapi.route.route_form` reads `guard_row_form` only inside the statement's written form (KINDS.md), the path's text and the pair registered once among it | no more than the statement's form; more than the tried module |
| route form 8: another count or order of registrations, a path of three to five segments, a name other than `app`, a call after more than 19 calls | none: `route_form` takes any name bound once, any count of registrations and any str literal path | **more** |
| guard form 1: an application of another form | `fastapi.dependency.guard_form` and `raise_form`, `fastapi.route.parameter_form` and `guards_form` | no more than the statement's form; more than the tried module |
| guard form 8: a status other than 401 and 403, another detail text, more than three guards, more than three parameters, a guarded registration under patch or delete, a name other than `app` | none: `raise_form` takes any int literal 400 to 499 and any str literal; no operand counts guards or parameters; `route_form` takes the five method attributes | **more** |
| guard form 9: a guard taken by an annotated parameter, a guard that is a class | `site_form` `parameter_annotation`, `annotation_form` other than `none`, and `callee_form` `class` each keep `guard_form` from reading `guard_row_form` | no more: neither is read as a guard of this row's form |
| header read 1: a read of another form | `body_form` reads `guard_row_list` only where every statement of the guard's own body is of the closed list G, whose one header read is `request.headers.get` with one str literal | no more than the statement's form |
| header read 8: a name other than `x-key`, more than two pairs, a scope with other members | none: any str literal name is taken; the pairs and the scope are a server's, not the source's | **more** |

HELD TO THE STATEMENTS' FORM ON 2026-11-14. The words "no more than the statement's form" in the table above were
not so in three details until that date. Each of these read as the guard form: a guard written with an annotation
of what it returns; any of the names FastAPI, Depends, HTTPException and Request written or imported otherwise than
as the bare name bound by `from fastapi import NAME`; a registration or a guard whose def is no statement of the
module's own body (a def under an `if` of the module). The statements give a guard no such annotation, import the
four names from the package, and make a registration and a guard at the module's top level. Each is now outside
the form: `fastapi.dependency.callee_returns_annotated`, `names_form` on the application and on the dependency, and
the corrected meaning of the top-level words (`KINDS.md`), with a case for each (guard-returns-annotated,
depends-alias, depends-dotted, request-from-starlette, error-from-submodule, application-alias,
registration-under-if, guard-under-if). No earlier case's expected facts or answer moved. One detail more of the
same class was held after it: an import of one of the four names that stands under an `if` or a `try` of the
module is no import the statements give (it may import nothing, and the module still loads); `names_form` reads
row_form only where the import is a statement of the module's own body (cases import-under-if, import-under-try). The first rung's form
does not hold these three details; no line of the table cites its rows.

The lines marked **more** for route form 8, guard form 8 and header read 8 were written before the tried values
(`KINDS.md`, The tried values) closed each difference that has values. What stays more is the count and the order
of registrations.

What a call sends where a registration's function is entered and raises is in no row: the rows speak of a
function that returns. A disproven of the draft table said that a request no guard refused ENTERS the function; it said
nothing of what is then sent.

What closes it: a claims table that holds the checked application to the applications that were tried (an item
under the table that names the three rows and reads the input's listing), which the claims form does not carry
yet; or more modules run as cases under the same statements; or each operand narrowed to the tried values. Until
one of the three stands, the rule's word `holds` on an application is the rule set's answer and no claim.

## A decided word is read only of a tried application

A row footed by a run speaks of the one application its case shows. From the unit that adds the test of the tree
(`KINDS.md`), the rule set reads a holds or a disproven only of a folder whose listing and handed declaration are a
tried application's, by the trunk's own fact. So whatever this page marks **more** is asked of no folder but a
tried one, where it is no difference at all; the test gives way for a line only when the rows that carry the
width stand at the floor.

## The conditions of the read that is to close the count and the order

The count and the order of registrations have no values, so no run closes them. They are to be closed by a read
of the release: a request that a registration has by method and path is answered by that registration alone. That
read is the row whose alias is `P-LIB-FASTAPI-REGISTRATION-DECIDES-ALONE-0-162-0`. No line cites it. Its statement stands under two conditions of the
checked module, and each is held by a fact from this commit on, so that a line which comes to cite the read reads
holds only where they are met.

| the read's condition | what holds it |
|---|---|
| no function of the module has the name of another function of the module or of a name it imports | `fastapi.application.function_names` reads `once`: every name a function binds at the module's scope has one binding there, an import's and an assignment's counted with a def's |
| a guard, entered, returns or raises the error | list G, form 2: the raise is `HTTPException(status_code=I, detail=S)`, the name resolving to the framework's through a name bound once, I and S written constants; form 3: a return of a literal; a top-level return or raise is the last statement |
| whether it returns or raises, and with what, turns on nothing but the method, path and headers of its request | list G, form 1: an append reads nothing and writes a list no code reads back; form 2: the one test is one header's absence, and the status and detail are written constants; form 3 reads nothing. No form of the list reads the method, the path, the application, or a name another function binds |
| the guard's function is the one its text gives, at every call | `fastapi.dependency.callee_uses` reads `depends_only`: the guard's name is used nowhere but as the argument of Depends, and no other file takes it; a function's body that rebinds a name the guard reads makes that name bound twice |

The last line is not a sentence of the read's. It is what the second condition needs of the module around the
guard: another function's body, called earlier, must not be able to change what the guard does later. What the
read leaves out, and the fact that turns each to not established, is in `KINDS.md`.

## The lines on the release (line 2 of each row)

No operand reads the framework's, the router library's or the interpreter's release. The Python half has no fact of
a pinned package or of the declared interpreter release on this tree, and the draft table's `release` was null. **More**:
the rule would answer the same at any release. What closes it: those two facts, and a table's `release` naming
them.

## The lines on what runs around the application (route form 3, 4, 9, 10, 14; guard form 3, 4, 10, 11, 13; header read 3, 4, 9, 13)

A server or proxy in front, the hash seed, the event loop, the interpreter's switches, and what other loaded
packages do. No fact of the source shows any of them and no operand reads them. The rule does not ask them and
cannot: a holds that rests on these rows carries each as a condition it does not establish, by name, as the
footing record lists it.

## The lines on the record itself (route form 5, 6, 7, 11, 12, 13, 15; guard form 5, 6, 7, 12, 16; header read 5, 6, 7, 10, 11, 12)

That the result is what the release answered, that the interpreter was built from its public source, that the
archive's sum is its publisher's, that the driver did as the case's head says and gave each call the receive and
the send the record names, and, in the route form's and the header read's records, the alias in the case's first
line. These are the record's readers' to hold. No operand reads them and the rule asks nothing of them.

## The lines on what a guard is handed (guard form 14 and 15)

The requirement asks that a route is guarded by a dependency that raises. Its holds line reads that a guard of the
written form holds a reached raise of the written form; it does not say on which requests the guard raises, nor
what object the guard was handed. No operand reads the request object's identity or its scope. The rule asks
nothing of these two lines. (The guard form's record is its case's second run: what a guard is handed in a call
where a guard raises is now a line of the run, and no longer in the list.)

## Which line of the rule rests on which row

A decided form word names the row it is the form of (KINDS.md, The two written forms).

| the route's line | word | rests on |
|---|---|---|
| a form not `outside_form`, `parameter_form` `none`, not declared public | fails | `guard_row_form`: the route form row (the function is entered, no guard called). `rung_row_form`: the control's row |
| `guard_row_form` for the route and its guards, `plain_default_depends`, `guards_raise` `one_or_more`, not declared public | holds | the route form row and the guard form row |
| the same with `guards_raise` `none` | fails | the route form row, the guard form row (every guard returns, the function is entered) and, where a guard's body reads a header, the header read row |
| `rung_row_form` for the route and its guards, `annotated_default_depends`, `guards_raise` `one_or_more`, not declared public | holds | the first rung's row |

The first rung's row and its control's left this tree's ledger when the FastAPI rows were restated; each speaks of one
application given whole, the rung's own folder. The draft table did not cite them: it named the three guard-form
rows on one line, for both readings. A table whose lines are alternatives gives each form its own line, and an item
under the table holds the checked folder to the folders the line's premises were tried on. Until both stand, the
claims word's `holds` on `tried-first-rung` rests on rows that do not speak of it, and is no claim; and a line that
cites the rung's row for any other application than the rung's own folder reads not established there.

## The tried modules as cases

The four cases named `tried-…` are the bytes the rows were run on. The two rows' modules are laid as `app/main.py`:
that path is a stand-in, since the rows' cases give the module no file name, and no listing sum of a tried
application is to be made from it. What the rule set reads on each:

| case | the row's module | reading | why |
|---|---|---|---|
| `tried-route-form-module` | the route form row's | disproven | seven registrations, none with a parameter |
| `tried-guard-form-module` | the guard form row's | disproven | `/open`'s one guard returns and never raises; `/one`, `/two`, `/twice` and `/mixed` hold |
| `tried-first-rung` | the first rung's folder | holds | `/ping` is declared public; `/ledger/entries` is guarded |
| `tried-first-rung-control` | its control | disproven | the dependency is taken off `/ledger/entries` |

## A term of the makers' own reading, cited to no row

The rule reads `holds` or `fails` only over an application whose `surface_form` is `registrations_only` (KINDS.md,
"What keeps a holds on one route from being undone by another registration"). That word is read from the Python
half's facts over the whole input, and it does not establish that the input reaches its own modules and names by no
computed lookup outside the Python half's closed list of written forms (an outside function that takes a name as
text and returns a module or an attribute gives no fact).

No cited row speaks of it, and none can: a premise says what a public release does, and this is a statement about
the code under check. Its place is the claims table's line, among that line's unproved items, as one sentence with its
work; the claim's basis is then judgement. The draft table carried that item on its one line, its two lines copied
by program from the one file every Python profile's table takes them from; the served `IDENT-1` line carries it too.

The draft also carried a second unproved item that the served line does not: "Links, submodules and files that are
not Python source were not read", with the work "An Action release that records what it did not send". It is kept
here so the limit is not lost with the draft.

The road through a request (`request.app`) needs no item of its own: the decided forms hand a request to a guard's
closed list alone, which reads one attribute of it and hands it on only to a module-level list that is written and
never read (KINDS.md, list G's form 1).
