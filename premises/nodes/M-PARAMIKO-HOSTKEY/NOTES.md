# M-PARAMIKO-HOSTKEY: a Lean model of the host-key block of paramiko 5.1.0 `SSHClient.connect`

File: `grammar/ParamikoHostKey.lean` (module `grammar.ParamikoHostKey`, namespace `Assure.ParamikoHostKey`),
imports nothing beyond `Init`. Sources and lines: `CITATION.json` (the release's sdist, `paramiko/client.py`,
`paramiko/hostkeys.py`, `paramiko/pkey.py`, `paramiko/config.py` and `paramiko/ssh_exception.py`). Proposed rows:
`ROWS.json`, one row, for 5.1.0. `validated_releases` is empty and every conformance field is empty: no case list
and no run exist yet.

## The surface

One call `connect(hostname, port, ...)` on an `SSHClient`, from the moment it has built and set up its transport
(`paramiko/client.py` 389-403) to the end of the host-key block (405-460): the lookup name, the system store and
then the local store, the key type the transport is asked to prefer, the key exchange and the call for the
server's key, and then either the policy's call for a host neither store knows or the test of a stored key
against the server's. The statement is of release 5.1.0 alone: no other release has a citation or a row here.

## The statement

The clauses are in `CITATION.json` (`statement`), each with its citations; the row's statement in `ROWS.json` is
the same text. In short:

- C0. Scope: a call that reaches the block with a true `sock`, a `username`, an `auth_strategy` object and
  `timeout` None; `hostname` a str of class exactly `str` (its code points), `port` an int of class exactly `int`
  not below zero; the outside answers taken as given; no raise from `get_security_options`, a read of `key_types`,
  `get_name` or the comparison; the block's reads of `key_types` give one value; a view is never empty and each entry holds a `PKey` with the library's own
  equality; the clauses run in order and say nothing past the block.
- C1. The lookup name: `hostname` when `port` is 22, else `[hostname]:port`.
- C2, C3, C4. The system store first; the local store only where the system store answered None; the view is the
  first answer that is not None; an exception from either `get` leaves the call.
- C5, C6. The first stored type and the reads of the preferred types; `ssh-rsa` replaced by `rsa-sha2-512`, else
  `rsa-sha2-256`, else the bare `Exception`.
- C7. The assignment of that type followed by the other preferred types, in order.
- C8, C9. The key exchange with the argument None, then the call for the server's key.
- C10. No view: the policy's `missing_host_key`; it returns (the call goes on) or raises.
- C11, C12, C13. A view: the first stored key of the server's key's type; none such gives `BadHostKeyException`
  with the first entry's key as expected; else the comparison decides between `BadHostKeyException` with the
  stored key and going on, the policy not asked.

### Where the statement differs from the draft, and why

The changes are of wording only: each clause states the behaviour the cited bytes give.

- The clause texts carry no line number: C0's "reaches line 405"
  became "reaches the host-key block", "the statements at 389-403" became "the statements that build and set up
  the transport", and "goes on to line 462" became "goes on to the statements after it"; C5's reads "at 431, 433
  and 440" are named by what each read is for (the test for `rsa-sha2-512`, the test for `rsa-sha2-256`, the
  building of the new list), and its "the assignment at 441 coming after the last" became "the assignment coming
  after the last"; C6's "the message at line 438" became "the block's own message". The lines stay in `citations`.
- The reading of C5 was checked against `paramiko/client.py` 427-441: the property is read at 431 when the first
  type is `ssh-rsa`, at 433 when it is and `rsa-sha2-512` was not among the types read, and at 440 unless the bare
  `Exception` was raised; the count of reads stated in C5 (one, two or three) is what those lines give.
- C12's expected key was checked against `paramiko/hostkeys.py` 140-142, 155-159 and 175-180: `values()` of the
  view iterates `keys()` and subscripts each name, so its first element is the key of the first entry whose key's
  name equals the first entry's key's name, which is the first entry's own key.
- C2 and C3: the store's `get` is `Mapping.get` over `HostKeys.__getitem__` (`paramiko/hostkeys.py` 237-241),
  which raises `KeyError` where `lookup` returns None; that lookup returns None where no entry matched (186-188)
  and a view otherwise. These lines are parameters' lines and are not cited by C2 or C3; C0 cites 186-188 for
  "never empty".

## Clause 0, sentence by sentence

Each sentence of clause 0, by its opening words, with one of four kinds. A treatment says how the statement treats a thing ("is taken as given", "is not stated"). A definition says what a word of the statement means. A sentence that is shown says what the release does, and the cited lines that show it are given. A condition says something is so of the call, of the process the call is made in, or of an answer the call is given, which no cited line shows; by the clause's last sentence the statement speaks only of calls of which it is so. To place a sentence: if a line of the release could refute it, it is shown; if a caller's input, the caller's process or an answer the call is given could make it untrue, it is a condition; if neither, because it says how the statement speaks of a thing or what a word means, it is a treatment or a definition. A sentence of two kinds is given by its parts. The sentence on the clauses' order is a treatment; that the clauses stand in the order the call runs them is shown by the clauses' own cited lines together. The lines were read from paramiko/client.py 216-236, 350-353, 386-470, paramiko/hostkeys.py 138-143, 153-160, 173-190, paramiko/ssh_exception.py 20-28, 113-131 and paramiko/config.py 40-43 of the pinned 5.1.0 archive.

| | opening words | kind | cited lines |
|---|---|---|---|
| 1 | "The statement speaks of a call `connect(hostname, port, ...)` on an `SSHClient` that reaches the host-key block:" | condition, explicit | client.py 216-236 name the method |
| 1, second part | "the call passes a `sock` that counts as true, so no socket is opened," | condition, what the call is handed, as are `username`, `auth_strategy` and `timeout`; that no socket is opened for such a `sock` is shown by client.py 352-352 |  |
| 1, last part | "and the statements that build and set up the transport returned." | condition, what the answers are: each returned; the statements are client.py 389-403 |  |
| 2 | "`hostname` is a str of class exactly `str`, taken as its code points," | condition, what the call is handed |  |
| 3 | "Each store's answer for the lookup name (it returned, or it raised)," | treatment, taken as given; its brackets leave no answer out |  |
| 4 | "The call of `get_security_options`, each read of `key_types`," | condition, explicit |  |
| 5 | "The statement speaks of no call in which two of the reads of `key_types` that the block makes give different values." | condition, explicit |  |
| 6, first part | "A store's `get` returns None or a view over its matched entries," | condition, what an answer is; that the library's own lookup answers None where no entry matches, and else a view, is shown by hostkeys.py 186-188 |  |
| 6, second part | "every stored key and the server's key is an instance of `PKey`" | condition, what the answers hold, and that `get_name` gives one answer at each of its calls |  |
| 7 | "`BadHostKeyException` is the library's class of that name," | condition, the process: that the name the block raises is bound to that class; that the class is a subclass of `SSHException`, itself a subclass of `Exception`, is shown by ssh_exception.py 22-27, 115-130 |  |
| 8 | "Clauses 1 to 13 stand in the order the call runs them;" | treatment |  |
| 8, a phrase | "a call the block does not end goes on to the statements after it," | shown | client.py 462-467 |
| 9 | "Each sentence of this clause that says something is so of the call," | treatment |  |

## The model

- Types. Text is its code points (`List Nat`). `Key` is the run's label for a key object and the name its
  `get_name` gives. `Lookup` is a store's answer: `got none`, `got (some (first, rest))` (a view: its matched
  entries' keys in order, the first apart, so no view is empty) or `raised`. `ServerKey` is the call for the
  server's key: `got k` or `raised`. `Step` names the six outside steps whose own exception can leave the block.
  `Outcome` is `rsaNoSha2`, `raisedAt s`, `badHostKey got expected` (by the keys' labels) or `passed`.
- Constants. `rsaName`, `sha512Name` and `sha256Name` are the code points of `ssh-rsa`, `rsa-sha2-512` and
  `rsa-sha2-256`, recomputed on the host with `python3.14` (`[ord(c) for c in s]`), whose version line is
  `Python 3.14.8 (main, Oct  1 2026, 15:42:08) [GCC 13.3.0]`; they equal the values the Lean file holds. They
  are the only constants.
- Parameters (`Params`; each is one Not established item below, which names the model that would close it, and
  beside each item stand the source lines that implement the parameter): `sysLookup` and `localLookup` (each store's `get` on a name), `keyTypes`
  (the preferred types as read, one question keyed by the unit value), `setKeyTypes` (the assignment of a list:
  true, it returned), `startClient` (the key exchange: true, it returned), `serverKey`, `differ`
  (`our_key != server_key` for a stored key and the server's key) and `policy` (the policy's call: true, it
  returned). No theorem assumes a property of a parameter that it does not state:
  `system_shadows_local`, `known_never_asks_policy`, `known_passed` and `unknown_passed_iff` each take as a
  hypothesis what a store answers at the lookup name, and `hostKeyCheckAsked_sound` and `hostKeyCheckRun_sound`
  take as a hypothesis that the parameters give the answers of `Q` (`Agrees`) or of the tables (`Covers`).
- The program, `hostKeyCheck`, follows `paramiko/client.py` 405-460 in its order: the lookup name
  (`lookupName`), the system store and its raise, the local store only where the system store answered None and
  its raise, then with a view `knownHost` (the first type through `preferred`, the assignment of `written`, the
  key exchange, the server's key, the stored key through `firstNamed`, the comparison) and with no view
  `unknownHost` (the key exchange, the server's key, the policy). It reads `P.policy` only with no view and
  `P.keyTypes ()`, `P.setKeyTypes` and `P.differ` only with one.
- The Prop, `ChecksHostKey`, is an inductive relation with eleven constructors for the block's ten exits (one for
  each exit but `BadHostKeyException`, which has two: C12 and C13), each carrying its own test and every earlier one. It is
  written from the clauses with relations of its own: `ViewIs` and `NoView` (C4), `Replaced` and `NoReplacement`
  (C6), `FirstOfName` and `NoneOfName` (C11), and `ReachesKex` (C4 to C7: no view, or a view whose first
  type was kept or replaced, as `Replaced` has it (kept where it is not `ssh-rsa`), and whose assignment returned). It uses `lookupName` (C1) and `written` (C7) as functions and calls
  neither `preferred` nor `firstNamed`. Helper lemmas tie each relation to its function: `firstNamed_some`,
  `firstNamed_none`, `preferred_some`, `preferred_none`; and `hostKeyCheck_view`, `hostKeyCheck_noView`,
  `hostKeyCheck_kex`, `hostKeyCheck_checks` (the program's answer satisfies the Prop) and `checks_hostKeyCheck`
  (a case of the Prop gives the program's answer). These are helpers.
- The interface for the conformance run: `hostKeyCheckAsked`, `Agrees`, `Params.asks`,
  `ask`, `hostKeyCheckRun` and `Covers`. `knownAsked` is a helper definition equal, term for term,
  to the `let known` inside `hostKeyCheckAsked`; `known_sound` and `known_total` are its two lemmas and `ask_mem`
  is the lookup lemma. The entry point reaches nine definitions (`def`) of this file: `hostKeyCheckAsked`,
  `ask`, `lookupName`, `preferred`, `written` and `firstNamed`, and through `preferred` the three names `rsaName`,
  `sha512Name` and `sha256Name`, each a list literal. Two of the nine call themselves, `firstNamed` and `ask`, each
  on the tail of its list; the other seven do not call themselves. The file holds no `partial` and no measure. Its
  types and structures are not counted among the nine. The entry point also reaches definitions of Lean's core
  library, among them `Nat.toDigits`, list append, `List.map`, `Char.toNat`, the test of membership in a list,
  `List.filter`, `decide` and the tests of equality on naturals and on lists of naturals (Lean lines 75, 80, 84, 85
  and 90); that list is not whole. How the core library defines them is not shown here.
- The entry point's signature differs from a signature over plain data alone:
  besides lists of naturals, naturals, booleans, options, pairs and lists, it takes the node's own `Key`, `Lookup`
  and `ServerKey` in its tables and options, and decodes nothing.

### The map from the library's observed outcome to a constructor

First by the exception object itself, then by exact class, never by subclass.

- `raisedAt s`: the very exception object the recorded call of step `s` raised, unchanged and whatever its class:
  the system store's `get` (`sysLookup`), the local store's `get` (`localLookup`), the assignment of `key_types`
  (`setKeyTypes`), `start_client` (`startClient`), `get_remote_server_key` (`serverKey`), the policy's
  `missing_host_key` (`policy`).
- Of an exception that no recorded call raised: `rsaNoSha2` is one of class exactly `Exception` whose message is
  `TODO: REPLACEME with appropriate exception for 'what even is this key type in your known_hosts files?'` (`paramiko/client.py` line 438); `badHostKey g e` is one of class exactly `BadHostKeyException` whose
  `hostname` is the call's `hostname`, whose `key` is the object labelled `g` and whose `expected_key` is the
  object labelled `e`.
- `passed`: the call goes on past the block, which the run sees as `connect` returning the object that
  `auth_strategy.authenticate(transport=t)` (`paramiko/client.py` line 467) returns, with no exception.

### The map from a call to the entry point's arguments

`host` is the host name's code points; `port` the port; each table as the record gives it, a key by its label and
the name its `get_name` gave; a store's answer as `Lookup.got` of None or of a view, or `Lookup.raised`; a view by
its matched entries' keys in order, the first apart; the preferred types' table as the one row keyed by `()` with
the answer the reads gave where the block read them, and no row where it did not; the assignment's table keyed by
the list assigned; `startClient` as `some true` (returned), `some false` (raised) or `none` (no recorded call);
`serverKey` as `some (ServerKey.got k)`, `some ServerKey.raised` or `none`; the comparison's table keyed by the
pair (stored key, server's key), its answer the negation of the recorded `__eq__`; the policy's table keyed by
(lookup name, server's key), true where it returned.

### Thresholds

The port against 22 (C1: 21, 22 and 23 straddle it); the first stored type against `ssh-rsa`, with each of
`rsa-sha2-512` and `rsa-sha2-256` present or absent among the preferred types (C6). The domain's bounds: a host
name of 255 code points, a code point of 1114111, port 65535. No case list exists yet, so no case is counted on a
bound here.

### Lean text notes

No double quote appears in the Lean file. No `set_option`, no attribute, no instance of its own; `deriving Repr,
DecidableEq` on `Key`, `Lookup`, `ServerKey`, `Step` and `Outcome`. The axioms of the named theorems, as Lean
4.35.0 prints them: `propext` and `Quot.sound` (`ask_mem`: `propext` alone).

## The domain

`inDomain host port`: the host name has at most 255 code points, each below 1114112, and the port is at most
65535. It reads the input alone. No theorem takes it as a hypothesis: the join and every named theorem hold for
every host name and port. Each conjunct has its Not established item below.

## The theorems

All in namespace `Assure.ParamikoHostKey`, each closed in the file, none an open goal. From `hostKeyCheck_iff` on, the file's `variable (P : Params) (Q : Asks) (host : List Nat) (port : Nat)` binds the names each statement uses. The join, `hostKeyCheck_iff`, holds for every parameter, host name, port and outcome, with no hypothesis on the input.

```lean
theorem hostKeyCheck_iff (o : Outcome) :
    hostKeyCheck P host port = o ↔ ChecksHostKey P host port o
```

```lean
theorem hostKeyCheckAsked_sound (o : Outcome) (h : hostKeyCheckAsked Q host port = some o)
    (hA : Agrees Q P) : hostKeyCheck P host port = o
```

```lean
theorem hostKeyCheckAsked_total :
    hostKeyCheckAsked P.asks host port = some (hostKeyCheck P host port)
```

```lean
theorem ask_mem {K A : Type} [DecidableEq K] (t : List (K × A)) (k : K) (a : A) (h : ask t k = some a) :
    (k, a) ∈ t
```

```lean
theorem hostKeyCheckRun_sound (sysLookup localLookup : List (List Nat × Lookup))
    (keyTypes : List (Unit × List (List Nat))) (setKeyTypes : List (List (List Nat) × Bool))
    (startClient : Option Bool) (serverKey : Option ServerKey)
    (differ : List ((Key × Key) × Bool)) (policy : List ((List Nat × Key) × Bool)) (o : Outcome)
    (h : hostKeyCheckRun host port sysLookup localLookup keyTypes setKeyTypes startClient serverKey differ policy
      = some o)
    (hC : Covers sysLookup localLookup keyTypes setKeyTypes startClient serverKey differ policy P) :
    hostKeyCheck P host port = o
```

```lean
theorem system_shadows_local (v : Key × List Key) (h : P.sysLookup (lookupName host port) = Lookup.got (some v))
    (l : List Nat → Lookup) :
    hostKeyCheck { P with localLookup := l } host port = hostKeyCheck P host port
```

```lean
theorem known_never_asks_policy (v : Key × List Key)
    (hv : P.sysLookup (lookupName host port) = Lookup.got (some v) ∨
      P.localLookup (lookupName host port) = Lookup.got (some v))
    (pol : List Nat → Key → Bool) :
    hostKeyCheck { P with policy := pol } host port = hostKeyCheck P host port
```

```lean
theorem known_passed (v : Key × List Key)
    (hv : P.sysLookup (lookupName host port) = Lookup.got (some v) ∨
      (P.sysLookup (lookupName host port) = Lookup.got none ∧
        P.localLookup (lookupName host port) = Lookup.got (some v)))
    (h : hostKeyCheck P host port = Outcome.passed) :
    ∃ sk k, P.serverKey = ServerKey.got sk ∧
      firstNamed sk.name (v.1 :: v.2) = some k ∧ P.differ k sk = false ∧ P.startClient = true
```

```lean
theorem unknown_passed_iff (hs : P.sysLookup (lookupName host port) = Lookup.got none)
    (hl : P.localLookup (lookupName host port) = Lookup.got none) :
    hostKeyCheck P host port = Outcome.passed ↔
    P.startClient = true ∧ ∃ sk, P.serverKey = ServerKey.got sk ∧ P.policy (lookupName host port) sk = true
```

```lean
theorem rsaNoSha2_iff :
    hostKeyCheck P host port = Outcome.rsaNoSha2 ↔
    ∃ v : Key × List Key, (P.sysLookup (lookupName host port) = Lookup.got (some v) ∨
      (P.sysLookup (lookupName host port) = Lookup.got none ∧
        P.localLookup (lookupName host port) = Lookup.got (some v))) ∧
      v.1.name = rsaName ∧ sha512Name ∉ P.keyTypes () ∧ sha256Name ∉ P.keyTypes ()
```

```lean
theorem badHostKey_got (g e : Nat) (h : hostKeyCheck P host port = Outcome.badHostKey g e) :
    ∃ sk, P.serverKey = ServerKey.got sk ∧ sk.id = g
```

Open goals: none. The stretch name `badHostKey_got` closed.

## Limits

- Not established: The system store's answer: what `HostKeys.get` returns for a name, through `lookup`, `_hostname_matches` and `hash_host` (`paramiko/hostkeys.py` 123-204 and 282-302), the hashed names, the HMAC and base64 included, what `load_system_host_keys` put there, and when `get` raises: `binascii.Error` or `AssertionError` where the lookup name does not begin with `|1|` and the store holds a name that begins with `|1|`, differs from the lookup name, follows no name of its own entry that matched, and whose salt field does not decode as base64 to 20 octets (`binascii.Error` where the decoding fails, `AssertionError` where it gives another length), and `UnicodeEncodeError` where the store holds a well-formed such name and `hostname` holds a lone surrogate code point (55296 to 57343, which the domain admits), since `get` reaches `lookup` through `HostKeys.__getitem__`, `lookup` tries every entry, `_hostname_matches` hashes a lookup name that does not begin with `|1|` against each such name it comes to, and `Mapping.get` passes on every exception but `KeyError` (`paramiko/hostkeys.py` 183-185, 196-203, 237-241 and 296-300; `paramiko/util.py` sha256 `6a940ee306d748cf2ef08119871867af0604e1ac69a0118dbe767120a1a14c89`, 336 lines, 318-325). Work that would establish it: The node M-PARAMIKO-HOSTKEYS-LOOKUP, not in the tree at this base, composed with this one by a theorem that puts its function in this parameter's place.
  - The parameter's own lines, cited by no clause: `HostKeys.lookup` (`paramiko/hostkeys.py` 123-188), `HostKeys._hostname_matches` (190-204), `HostKeys.__getitem__` (237-241) and `HostKeys.hash_host` (282-302), on the system store.
- Not established: The local store's answer: the same lookup on the local store, and when its `get` raises, as for the system store, on the local store, which `load_host_keys`, `get_host_keys().add` and the policy class `AutoAddPolicy` fill. Work that would establish it: The same node M-PARAMIKO-HOSTKEYS-LOOKUP, not in the tree at this base.
  - The parameter's own lines, cited by no clause: the same lines, `paramiko/hostkeys.py` 123-188, 190-204, 237-241 and 282-302, on the local store.
- Not established: The transport's preferred host-key types: that the read gives the class's tuple at `paramiko/transport.py` 198-205 or what an earlier assignment or a subclass put in its place. Work that would establish it: A model of the transport's preferred lists at this release.
  - The parameter's own lines, cited by no clause: `Transport._preferred_keys` (`paramiko/transport.py` 198-205), `Transport.get_security_options` (646-653) and the getter of `SecurityOptions.key_types` (3091-3094).
- Not established: The assignment of the preferred types: that it returns exactly when every name in the list is in the transport's key table and raises `ValueError` otherwise (`paramiko/transport.py` 3062-3071 and 3096-3106). Work that would establish it: A model of that table and of the assignment.
  - The parameter's own lines, cited by no clause: `SecurityOptions._set` (`paramiko/transport.py` 3062-3071) and the setter of `SecurityOptions.key_types` (3096-3106).
- Not established: The key exchange: what `start_client` does and when it raises (`paramiko/transport.py` 655-711), and that the key it leaves is one whose signature over the exchange hash was checked. Work that would establish it: Models of the SSH key exchange and of the server's signature check for each key type.
  - The parameter's own lines, cited by no clause: `Transport.start_client` (`paramiko/transport.py` 655-711).
- Not established: The call for the server's key: that it returns the key the key exchange checked and raises `SSHException` unless the transport is active with its first key exchange done (`paramiko/transport.py` 871-886). Work that would establish it: The same models of the key exchange.
  - The parameter's own lines, cited by no clause: `Transport.get_remote_server_key` (`paramiko/transport.py` 871-886).
- Not established: The comparison: what `PKey.__eq__` gives for two keys, which rests on the `_fields` of each key class and on the equality of the objects of the compiled packages they hold. Work that would establish it: A model of each key type's public fields over the SSH public key wire format, with equality stated.
  - The parameter's own lines, cited by no clause: `PKey.__eq__`, `PKey.__hash__` and `PKey._fields` (`paramiko/pkey.py` 322-330).
- Not established: The policy's answer: what `RejectPolicy`, `WarningPolicy`, `AutoAddPolicy` or a caller's own policy does, and how `set_missing_host_key_policy` stores it (`paramiko/client.py` 170-190 and 786-854). Work that would establish it: The node M-PARAMIKO-HOSTKEY-POLICY, not in the tree at this base.
  - The parameter's own lines, cited by no clause: `SSHClient.set_missing_host_key_policy` (`paramiko/client.py` 170-190) and `MissingHostKeyPolicy`, `AutoAddPolicy`, `RejectPolicy` and `WarningPolicy` (`paramiko/client.py` 786-854).
- Not established: A `hostname` that is not a str of class exactly `str` (bytes, None, or a subclass of str, which may define its own `__format__` and `__eq__`) and a `port` that is not an int of class exactly `int` not below zero (a bool, a negative int, a str, or an object of another class): the model's input holds code points and a natural, and what the comparison with 22 and the decimal text do with another class is not stated. Work that would establish it: Input kinds for them with the interpreter's rules stated, and cases.
- Not established: A view holding an entry whose key is None, as `add` with None makes one: the view's `keys()` skips that entry, so that `paramiko/client.py` line 427, the read of the first type, raises `IndexError` where every matched entry's key is None, and the view's subscript reads the name of each entry's key in order and so raises `AttributeError` at such an entry unless an earlier entry's key has the name asked for (`paramiko/hostkeys.py` 155-159 and 175-180). Work that would establish it: An answer kind for such a view and its exits, and cases.
- Not established: A step that clause 0 takes to return and that raises: a `get_name` raises, a read of `key_types` on a transport class of the caller's own raises, or the comparison raises, as `PKey._fields` does on a class that does not define it (`paramiko/pkey.py` 328-330); each such exception leaves the call at `paramiko/client.py` lines 427 to 433, 440, 456 or 457, and the outcome type has no constructor for it. Work that would establish it: A `raised` answer for each of these steps with its exit and clause, and cases.
- Not established: A stored key or a server's key whose class defines `__eq__` or `__ne__` of its own, or that is not a `PKey`, and a key whose `get_name` answers two calls differently: the comparison is then not the one clause 12 and the parameter speak of. Work that would establish it: A scope clause for such classes and cases.
- Not established: That the preferred types answer every read alike: the call reads `key_types` at `paramiko/client.py` line 431 where the first type is `ssh-rsa`, at 433 where it is and `rsa-sha2-512` is not among the types read at 431, and at 440 unless clause 6 raised, and the model asks one row, keyed by the unit value, for all of them; nothing in the block changes the property between the reads, and a case in which two reads of that row gave different answers is void and stays in the list with this item. Work that would establish it: Answers by occurrence, one row each, if a case ever records two reads that differ.
- Not established: The raise of clause 9 on a real transport: with `timeout` None, as clause 0 leaves it, `start_client` returns only once its event is set while the transport is active (`paramiko/transport.py` 698-711); the event is set where the transport stops (2168-2172), at the end of a key exchange (2765-2772) and on the reply to a global request (2824-2834), and that no such reply is handled before the first key exchange is done was not read; granted that, the call for the server's key raises only where the transport stops between the two calls; a call with another `timeout` has its own item below. Work that would establish it: A reading of the transport's handling of packets before the first key exchange, or a model of `start_client`; a transport subclass of the run's own that closes itself after the key exchange (`close`, `paramiko/transport.py` 860-869) is one way a transport stops between the two calls, and reaches the raise.
- Not established: That the transport is not closed when the call raises in the block: the cited lines raise without closing it. Work that would establish it: A reading of the client's `close` and a case that observes the transport after the exception.
- Not established: A call with a `timeout` other than None: it is outside this node, since clause 0 leaves `timeout` at None and clause 8 names that constant; with such a `timeout` the key exchange is asked with that argument, and `start_client` also returns when the time is up (`paramiko/transport.py` 700 and 708-711), after which the call for the server's key raises where the first key exchange is not done (`paramiko/transport.py` 884-885). Work that would establish it: The key exchange as a table keyed by its argument, and the exit where the time is up, with its clause and cases.
- Not established: A call outside clause 0's scope: with no `sock`, with `username` None (`paramiko/client.py` line 463 then reads the user name from the system, by `getpass.getuser`), with no `auth_strategy`, or whose statements at `paramiko/client.py` 389-403, which build and set up the transport, raise. Work that would establish it: A scope clause and cases for each.
- Not established: Everything after the block: the call goes on to the steps that follow `paramiko/client.py` line 462, of which this statement says nothing. Work that would establish it: A node for them.
- Not established: Any release of the package but 5.1.0: the statement is written from the lines of 5.1.0 alone. Work that would establish it: That release's own sdist pinned, its lines cited, and its own statement, in its own node.
- Not established: The interpreter's own rules, which clauses 0 to 13 lean on and no cited line carries: that `==` between an int and 22 is the integers' equality, that `format` writes a str as itself and an int in decimal, that str equality and membership of a str in a tuple are by code points, that the list comprehension keeps the order, that `Mapping.get` turns a `KeyError` into None, that the view's `values()` iterates over its `keys()`, and that `None != server_key` falls back to the server's key's `__eq__`; the library's own metadata allows Python 3.9 and later (`pyproject.toml`, sha256 `2e82e5daad2628ec9810ef7997f936a643fdf166e02d2797a0c5e4654a423c0d`, 80 lines, line 3). Work that would establish it: A cited reading of that interpreter's source for these rules; for another interpreter release, the run repeated on it.
- Not established: That the run observes the stores, the transport, the comparison and the policy by recorders, two of them (the two stores) put in place after construction and one (the comparison) by replacing `PKey.__eq__` at the class, which changes nothing only if the library reads them where the run replaced them. Work that would establish it: Recording from the interpreter's own call events.
- Not established: A host name of more than 255 code points: the theorems hold at every length, and the bound is where agreement with the library is claimed; it is the length in octets the domain name system allows a name, and keeps each table's keys short. Work that would establish it: A run and a kernel replay with longer names.
- Not established: A code point of 1114112 or above in the host name: the interpreter's str holds none, so no case can hold one. Work that would establish it: None for a str; the item on a `hostname` of another class covers other objects.
- Not established: A port above 65535: the theorems hold for every natural, and the bound is where agreement with the library is claimed; it is the largest port a TCP socket takes, and `connect` itself does not refuse a larger one in the block, which writes it in decimal. Work that would establish it: A run and a kernel replay with larger ports.
- Not established: Agreement beyond the listed cases. Work that would establish it: A model of the library's cited source with a proof against it, or a drawn case set of a stated size.

## Conformance

No case list and no run exist at this commit; every conformance field in `CITATION.json` is empty and `validated_releases` is empty. The case list, the run and its record are later commits.
