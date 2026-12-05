import profiles.PythonFlaskIdentityRules
import profiles.PythonFlaskRoleGuardRules
import profiles.PythonFlaskSecondFactorRules
import profiles.PythonFlaskElevationRules
import profiles.PythonFlaskSignOutRules
import profiles.PythonFlaskBearerTokenRules
import profiles.PythonFlaskPrincipalReadRules
import profiles.PythonFlaskSigningKeyRules

/-! THE PROFILES' CONSTANTS, one table: for each profile that has an entry in the table of
profiles/ModelWordTable.lean, the profile's word, which the table lists that profile's entries under, and the
profile's answer kind, which each of its entries takes as its `answer`. Every entry takes its profile's two
constants BY NAME from this file, so a profile's word and answer kind are written once in the Lean tree.

EACH VALUE IS A COPY of the file it names, written here by hand: a profile's word is the member `profile` of its
kernel/profiles/<word>/HEAD.json (the word kernel/lists/PROFILE-WORDS.json lists for it); its answer kind is the
`answer_kind` of the lines of its kernel/profiles/<word>/CLAIMS-TABLE.json that carry one. Each is held to that file
by rows of the vocabulary-agreement gate (ci/spec/vocab/ROWS.json): a word by the row `profile-entry/<word>/word`
(its HEAD.json) and the row `profile-entry/<word>/word-listed` (kernel/lists/PROFILE-WORDS.json), each profile
word by its own two (`profile-entry/pg-declared/word`, `profile-entry/pg-declared/word-listed`,
`profile-entry/mysql-declared/word`, `profile-entry/mysql-declared/word-listed`, `profile-entry/http-observed/word`,
`profile-entry/http-observed/word-listed`, and the like two of each of `python/fastapi`, `python/django`,
`python/stdlib-http` and `pg-observed`); an answer kind by the rows `profile-entry/<word>/answer-kind/<ID>`, one for
each id the profile's rule sets stamp whose claims line is built (pg-declared: LR-2-APPLY, LR-3, REP-1, REP-3, SU-1,
SU-2, SU-3, SU-4, TLS-2, TLS-3, TLS-4, TLS-5; mysql-declared: CONN-2, CONN-4, CONN-10; http-observed:
HTTP-STS-PRESENT, HTTP-NOSNIFF-PRESENT, HTTP-CACHE-NO-STORE, HTTP-FRAMING-CL-TE, HTTP-FRAMING-TE-STATUS,
HTTP-FRAMING-CL-STATUS, HTTP-NO-SET-COOKIE, HTTP-STS-GRAMMAR,
HTTP-STS-MULTIPLICITY; python/fastapi, python/django and python/stdlib-http: IDENT-1, Django's twenty lines of it
and its identity and token rules additionally stamp IDENT-8, IDENT-7 and IDENT-9; pg-observed: the thirty-nine of its baseline group's forty ids other than SD-4-OB,
CVE-2018-1058, CVE-2024-7348, CVE-2023-2454, CVE-2023-39418, CVE-2023-5870, CVE-2024-0985, CVE-2024-10976,
CVE-2025-8713, CVE-2026-14666, CVE-2026-14672, CVE-2026-14673, CVE-2026-14681, CVE-2026-6471, CVE-2026-14676,
CVE-2021-23214, CVE-2026-2006, CVE-2026-2003, CVE-2025-4207, CVE-2023-5869, CVE-2023-5868, CVE-2026-2007,
CVE-2026-2004, CVE-2025-12817, CVE-2023-39417, CVE-2024-10979, CVE-2026-14670, CVE-2024-4317, CVE-2026-6469,
CVE-2026-14677, CVE-2026-6470, CVE-2025-8715, SU-4-OB, REP-2-OB, LR-2-OB, LR-2-APPLY-OB, LR-3-OB, LR-4-OB, TLS-1-OB
and PRIV-1, SD-4-OB's line not being built). An id whose line is not built has no row, and the change that builds its
line adds the row. The gate reads them as text: one definition a name, its value one text literal on the
definition's own line or the next, and no expression.

A PROFILE's DECIDED WORDS are two lists more: its holds words, the words of its kernel/profiles/<word>/WORDS.json
`readings` whose `reading` is `holds`, and its disproven words, those whose `reading` is `disproven`, each in that
file's order. Each entry takes its profile's two lists joined, BY NAME, as its decided words (`Entry.decided`,
profiles/ModelWordEntry.lean), and the model's word over a run is one of them or `neither` (profiles/FactsWord.lean,
`wordOfDocAmong`). Each list is held to WORDS.json, in order, by two rows of the same gate:
`profile-entry/pg-declared/holds-words`, `profile-entry/pg-declared/disproven-words`,
`profile-entry/mysql-declared/holds-words`, `profile-entry/mysql-declared/disproven-words`,
`profile-entry/http-observed/holds-words`, `profile-entry/http-observed/disproven-words`, and the like two of each of
`python/fastapi`, `python/django`, `python/stdlib-http` and `pg-observed`. The standard library's WORDS.json reads no
word as disproven, so its disproven words are the empty list and its decided words the one word `holds`. WORDS.json is
the rows' owner: that the profile's claims table (`word_readings`) reads each word as WORDS.json does is held by the
folder tool's lay (tools/profile_folder.py, `word_reading_differs`), not here. The gate reads each as text: one
definition a name, its value one list literal of texts on the definition's own line or the next, and no expression.

WHERE A PROFILE's DECIDED WORDS ARE WRITTEN AS A LIST: each entry writes its own list, its profile's two lists joined
by name (`Entry.decided`), and the function `profileDecided` writes them once more, from a profile's word to its two
lists joined; the closed line `entries_decided_profile` (profiles/ModelWordTable.lean) holds every entry's list EQUAL
to the function's at the word the entry is listed under, so a reader of an entry knows where its words come from.

NOT ESTABLISHED HERE: that a value equals the file it is copied from (that is the gate row's); that a profile's
claims table reads its decided words as its WORDS.json does (that is the folder tool's); that an entry listed
under a word holds rules of that word's profile (what IS held in Lean: an entry's decided words to the word it is
listed under, `entries_decided_profile`; what is not: an entry's rules, its answer kind or its run to that word's
profile); and that a case of `profileDecided` is THAT word's constants: nothing holds it, so the function's case and
its entries wrong together would compile, and a third word would read `neither`. A gate row for it lands no later
than the unit that adds the next profile's case. -/

namespace Assure.ModelWord

/-- The word of declared PostgreSQL: kernel/profiles/pg-declared/HEAD.json, member `profile`. -/
def pgDeclaredWord : String := "pg-declared"

/-- The answer kind of declared PostgreSQL: kernel/profiles/pg-declared/CLAIMS-TABLE.json, `answer_kind`. -/
def pgDeclaredAnswerKind : String := "pda.obligation"

/-- The holds words of declared PostgreSQL: kernel/profiles/pg-declared/WORDS.json, `readings` read `holds`. -/
def pgDeclaredHoldsWords : List String := ["holds"]

/-- The disproven words of declared PostgreSQL: kernel/profiles/pg-declared/WORDS.json, `readings` read
`disproven`. -/
def pgDeclaredDisprovenWords : List String := ["fails"]

/-- The word of declared MySQL: kernel/profiles/mysql-declared/HEAD.json, member `profile`. -/
def mysqlDeclaredWord : String := "mysql-declared"

/-- The answer kind of declared MySQL: kernel/profiles/mysql-declared/CLAIMS-TABLE.json, `answer_kind`. -/
def mysqlDeclaredAnswerKind : String := "mya.obligation"

/-- The holds words of declared MySQL: kernel/profiles/mysql-declared/WORDS.json, `readings` read `holds`. -/
def mysqlDeclaredHoldsWords : List String := ["holds"]

/-- The disproven words of declared MySQL: kernel/profiles/mysql-declared/WORDS.json, `readings` read
`disproven`. -/
def mysqlDeclaredDisprovenWords : List String := ["fails"]

/-- The word of observed HTTP: kernel/profiles/http-observed/HEAD.json, member `profile`. -/
def httpObservedWord : String := "http-observed"

/-- The answer kind of observed HTTP: kernel/profiles/http-observed/CLAIMS-TABLE.json, `answer_kind`. -/
def httpObservedAnswerKind : String := "hoa.obligation"

/-- The holds words of observed HTTP: kernel/profiles/http-observed/WORDS.json, `readings` read `holds`. -/
def httpObservedHoldsWords : List String := ["holds"]

/-- The disproven words of observed HTTP: kernel/profiles/http-observed/WORDS.json, `readings` read
`disproven`, in that file's order. -/
def httpObservedDisprovenWords : List String := ["fails", "deviates"]

/-- The word of FastAPI: kernel/profiles/python/fastapi/HEAD.json, member `profile`. -/
def pythonFastapiWord : String := "python/fastapi"

/-- The answer kind of FastAPI: kernel/profiles/python/fastapi/CLAIMS-TABLE.json, `answer_kind` of the line of
`IDENT-1`. -/
def pythonFastapiAnswerKind : String := "fastapia.obligation"

/-- The holds words of FastAPI: kernel/profiles/python/fastapi/WORDS.json, `readings` read `holds`. -/
def pythonFastapiHoldsWords : List String := ["holds"]

/-- The disproven words of FastAPI: kernel/profiles/python/fastapi/WORDS.json, `readings` read `disproven`. -/
def pythonFastapiDisprovenWords : List String := ["fails"]

/-- The word of Django: kernel/profiles/python/django/HEAD.json, member `profile`. -/
def pythonDjangoWord : String := "python/django"

/-- The answer kind of Django: kernel/profiles/python/django/CLAIMS-TABLE.json, `answer_kind` of the lines of
`IDENT-1`. -/
def pythonDjangoAnswerKind : String := "djangoa.obligation"

/-- The served answer kinds of Django's second factor, sign-out, elevation, principal read,
filter-chain and optional-guard obligations. -/
def pythonDjangoSecondFactorAnswerKind : String := "djangoa.second_factor_obligation"
def pythonDjangoSignOutAnswerKind : String := "djangoa.signout_obligation"
def pythonDjangoIdent5AnswerKind : String := "djangoa.ident5_obligation"
def pythonDjangoPrincipalReadAnswerKind : String := "djangoa.principal_read"
def pythonDjangoChainAnswerKind : String := "djangoa.chain10_obligation"
def pythonDjangoOptAnswerKind : String := "djangoa.opt11_obligation"

/-- The answer kinds used by the Django role and token obligations. -/
def pythonDjangoRoleAnswerKind : String := "djangoa.role_obligation"
def pythonDjangoTokenAnswerKind : String := "djangoa.token_obligation"

/-- The holds words of Django: kernel/profiles/python/django/WORDS.json, `readings` read `holds`. -/
def pythonDjangoHoldsWords : List String := ["holds"]

/-- The disproven words of Django: kernel/profiles/python/django/WORDS.json, `readings` read `disproven`. -/
def pythonDjangoDisprovenWords : List String := ["fails"]

/-- Flask profile dispatch and answer vocabulary, in the order supplied by its profile files. -/
def pythonFlaskWord : String := "python/flask"
def pythonFlaskAnswerKind : String := "flaska.obligation"
def pythonFlaskHoldsWords : List String := ["holds", "holds_on_stated_machinery", "holds_on_stated_machinery_and_factory_calls", "holds_on_stated_factory_calls"]
def pythonFlaskDisprovenWords : List String := ["fails"]

/-- The word of the standard library's HTTP server: kernel/profiles/python/stdlib-http/HEAD.json, member
`profile`. -/
def pythonStdlibHttpWord : String := "python/stdlib-http"

/-- The answer kind of the standard library's HTTP server: kernel/profiles/python/stdlib-http/CLAIMS-TABLE.json,
`answer_kind` of the line of `IDENT-1`. -/
def pythonStdlibHttpAnswerKind : String := "stdhttpa.obligation"

def pythonStdlibHttpSelectedAnswerKind : String := "stdhttpa.selected_entry"

/-- The holds words of the standard library's HTTP server: kernel/profiles/python/stdlib-http/WORDS.json, `readings`
read `holds`. -/
def pythonStdlibHttpHoldsWords : List String := ["holds"]

/-- The disproven words of the standard library's HTTP server, the empty list: its
kernel/profiles/python/stdlib-http/WORDS.json reads no word as `disproven`. -/
def pythonStdlibHttpDisprovenWords : List String := []

/-- The word of observed PostgreSQL: kernel/profiles/pg-observed/HEAD.json, member `profile`. -/
def pgObservedWord : String := "pg-observed"

/-- The answer kind of observed PostgreSQL: kernel/profiles/pg-observed/CLAIMS-TABLE.json, `answer_kind`. -/
def pgObservedAnswerKind : String := "poa.obligation"

/-- The holds words of observed PostgreSQL: kernel/profiles/pg-observed/WORDS.json, `readings` read `holds`. -/
def pgObservedHoldsWords : List String := ["holds"]

/-- The disproven words of observed PostgreSQL: kernel/profiles/pg-observed/WORDS.json, `readings` read
`disproven`, in that file's order. -/
def pgObservedDisprovenWords : List String := ["fails", "deviates"]

/-- Constants bound to the Express profile by the vocabulary agreement rows. -/
def expressWord : String := "javascript/express"
def expressAnswerKind : String := "expressa.guard"
def expressHoldsWords : List String := ["holds"]
def expressDisprovenWords : List String := ["fails"]

def nextjsWord : String := "javascript/nextjs"
def nextjsAnswerKind : String := "nextjsa.guard"
def nextjsHoldsWords : List String := ["holds"]
def nextjsDisprovenWords : List String := ["fails"]

/-- The decided words of the profile whose word is the text given: its holds words joined with its disproven words,
by name, and the empty list for any text that is no profile's word of this file. -/
def profileDecided (profile : String) : List String :=
  if profile = pgDeclaredWord then pgDeclaredHoldsWords ++ pgDeclaredDisprovenWords
  else if profile = mysqlDeclaredWord then mysqlDeclaredHoldsWords ++ mysqlDeclaredDisprovenWords
  else if profile = httpObservedWord then httpObservedHoldsWords ++ httpObservedDisprovenWords
  else if profile = pythonFastapiWord then pythonFastapiHoldsWords ++ pythonFastapiDisprovenWords
  else if profile = pythonDjangoWord then pythonDjangoHoldsWords ++ pythonDjangoDisprovenWords
  else if profile = pythonFlaskWord then pythonFlaskHoldsWords ++ pythonFlaskDisprovenWords
  else if profile = pythonStdlibHttpWord then pythonStdlibHttpHoldsWords ++ pythonStdlibHttpDisprovenWords
  else if profile = pgObservedWord then pgObservedHoldsWords ++ pgObservedDisprovenWords
  else if profile = nextjsWord then nextjsHoldsWords ++ nextjsDisprovenWords
  else if profile = expressWord then expressHoldsWords ++ expressDisprovenWords
  else []

/-- Flask answer kinds carried by built claim lines. Each binding is checked against its emitting rule below. -/
def pythonFlaskIdentityAnswerKind : String := "flaska.obligation"
def pythonFlaskRoleGuardAnswerKind : String := "flaska.obligation"
def pythonFlaskSecondFactorAnswerKind : String := "flaska.second_factor_obligation"
def pythonFlaskSignOutAnswerKind : String := "flaska.signout_obligation"
def pythonFlaskElevationAnswerKind : String := "flaska.auth5_obligation"
def pythonFlaskBearerTokenAnswerKind : String := "flaska.bearer_obligation"
def pythonFlaskPrincipalReadAnswerKind : String := "flaska.principal_read"
def pythonFlaskSigningKeyAnswerKind : String := "flaska.ident8_obligation"

/-- The source rules used by the served Flask claims agree with the model vocabulary. -/
theorem pythonFlaskAnswerKinds :
    PythonFlaskIdentityRules.rule2.row.emit = pythonFlaskIdentityAnswerKind ∧
    PythonFlaskRoleGuardRules.rule4.row.emit = pythonFlaskRoleGuardAnswerKind ∧
    PythonFlaskSecondFactorRules.rule0.row.emit = pythonFlaskSecondFactorAnswerKind ∧
    PythonFlaskSignOutRules.rule1.row.emit = pythonFlaskSignOutAnswerKind ∧
    PythonFlaskElevationRules.rule1.row.emit = pythonFlaskElevationAnswerKind ∧
    PythonFlaskBearerTokenRules.rule0.row.emit = pythonFlaskBearerTokenAnswerKind ∧
    PythonFlaskPrincipalReadRules.rule0.row.emit = pythonFlaskPrincipalReadAnswerKind ∧
    PythonFlaskSigningKeyRules.rule1.row.emit = pythonFlaskSigningKeyAnswerKind := by decide

end Assure.ModelWord
