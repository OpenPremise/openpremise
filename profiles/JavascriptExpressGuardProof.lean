import profiles.ModelWordEntryExpress
import profiles.FactsWord

namespace Assure.ExpressGuard

open Assure.Ops Assure.RuleSet Assure.ModelWord

/-- An ordered, matching stack up to a protected handler. A handler ends the walk.
    A dead refusal which never executes is represented by pass. -/
inductive Layer where
  | pass | requireIdentity | deny | external | handler
  deriving DecidableEq

/-- Whether dispatch reaches the handler for this identity and this behavior of the
    unread middleware. The release and identity meaning of these steps are stated
    premises of the claim. -/
def reaches (signed externalNext : Bool) : List Layer → Bool
  | [] => false
  | .pass :: xs => reaches signed externalNext xs
  | .requireIdentity :: xs => signed && reaches signed externalNext xs
  | .deny :: _ => false
  | .external :: xs => externalNext && reaches signed externalNext xs
  | .handler :: _ => true

inductive State where
  | guarded | exposed | custom | unread | noCase
  deriving DecidableEq

def State.text : State → String
  | .guarded => "guarded"
  | .exposed => "exposed"
  | .custom => "custom"
  | .unread => "unread"
  | .noCase => "no_case"

/-- Read a private route. Reaching the handler even when unread middleware
    refuses is a concrete contradiction. Until a signed request can reach the
    handler, blanket rejection supplies no positive guard witness. -/
def classify (route : List Layer) : State :=
  if reaches false false route then .exposed
  else if !reaches true true route then .unread
  else if reaches false true route then .custom
  else if reaches true false route then .guarded
  else .custom

theorem guarded_requires_identity (r : List Layer) (h : classify r = .guarded)
    (externalNext : Bool) :
    reaches false externalNext r = false ∧ reaches true false r = true := by
  unfold classify at h
  cases a : reaches false false r <;> cases b : reaches true true r <;>
    cases c : reaches false true r <;> cases d : reaches true false r <;>
    cases externalNext <;> simp_all

theorem exposed_witness (r : List Layer) (h : classify r = .exposed) :
    reaches false false r = true := by
  unfold classify at h
  cases a : reaches false false r <;> cases b : reaches true true r <;>
    cases c : reaches false true r <;> cases d : reaches true false r <;> simp_all

/-- An unread guard is a conditional result. If it rejects unsigned callers
    and continues signed callers, a custom route actually separates the pair. -/
theorem custom_under_premise (r : List Layer) (h : classify r = .custom) :
    reaches false false r = false ∧ reaches true true r = true := by
  unfold classify at h
  cases a : reaches false false r <;> cases b : reaches true true r <;>
    cases c : reaches false true r <;> cases d : reaches true false r <;> simp_all

/-- SHA-256 of the ordered JSON list containing the single identity operand. -/
def State.idSuffix : State → String
  | .guarded => "1e0b1eaeae29a3939df1d26de4cba66ea7925fdb5e14cb7b35fd01ca2fd68c3b"
  | .exposed => "d93f60996ef766d1cc968eb0538c5f2ccc954da3410438c889a60c83b6979b0e"
  | .custom => "6035ee40bfd95b0a0181d40d79751858b7582dc5b79a0f2c9aa747caaecbc9fe"
  | .unread => "e50471d0ae0d1a5db4d25b8283576db0bb7cbf47d83af348572c5ffd99d8150a"
  | .noCase => "920c39c737b047266096894dbf40ec6d22b30a4706d6a41594b3aea832ecf24e"

def behavior : State → String
  | .guarded => "identity_separates"
  | .exposed => "unsigned_reaches"
  | .custom => "external_separates"
  | _ => "unknown"

def witness (s : State) (dispatch : String) : Fact :=
  ⟨"express.guard:" ++ s.idSuffix, "express.guard", .known, none, none, [], "express/guard.rs",
    [("state", .str s.text), ("places", .str "GET /example (app.js#app#app)"), ("detail", .str ""),
     ("rules_sha256", .str "5022d2b15668853393d837dc4279e490e0ace13ffb610531261a4460b357f630"),
     ("method", .str "GET"), ("route", .str "/example"), ("source", .str "app.js"), ("line", .int 1),
     ("dispatch", .str dispatch),
     ("dispatch_sha256", .str "1773a16c02b4422653479b9c4d211268f7022bdac0d817b5698535bb485dd005"),
     ("chains", .str "GET\t/example\tapp.js\t1\th")]⟩

/-- Read the actual registered rule, including its internal conditional and
    abstention words. Its model-word CLI counts the two unconditional words. -/
def checkedWord (s : State) (dispatch : String) : String :=
  wordOfDocAmong expressEntry.run expressEntry.members expressEntry.gaps expressEntry.cap
    expressEntry.answer "EXPRESS-AUTH-1" [witness s dispatch] ["holds", "fails", "external_guard", "unread", "no_case"]

def rawWord (s : State) : String := checkedWord s (behavior s)

theorem rawWord_of_state (s : State) :
    rawWord s = (match s with
      | .guarded => "holds" | .exposed => "fails" | .custom => "external_guard"
      | .unread => "unread" | .noCase => "no_case") := by
  cases s <;> decide_cbv

/-- A plain positive word of the registered rule on this dispatch model gives a
    live path for a signed caller and blocks an unsigned caller for either
    behavior of an unread middleware. -/
theorem holds_requires_identity (r : List Layer) (word : rawWord (classify r) = "holds")
    (externalNext : Bool) :
    reaches false externalNext r = false ∧ reaches true false r = true := by
  refine guarded_requires_identity r ?_ externalNext
  cases h : classify r <;> simp_all [rawWord_of_state]

theorem fails_reaches_handler (r : List Layer) (word : rawWord (classify r) = "fails") :
    reaches false false r = true := by
  apply exposed_witness r
  cases h : classify r <;> simp_all [rawWord_of_state]

/-- Moving the identical middleware behind the handler changes the rule's word. -/
theorem ordered_twins :
    rawWord (classify [.requireIdentity, .handler]) = "holds" ∧
    rawWord (classify [.handler, .requireIdentity]) = "fails" := by
  exact ⟨rawWord_of_state .guarded, rawWord_of_state .exposed⟩

theorem refusal_twins :
    rawWord (classify [.pass, .handler]) = "fails" ∧
    rawWord (classify [.deny, .handler]) = "unread" := by
  exact ⟨rawWord_of_state .exposed, rawWord_of_state .unread⟩

theorem custom_witness :
    rawWord (classify [.external, .handler]) = "external_guard" := by
  exact rawWord_of_state .custom

/-- Events of the closed startup grammar after resolving imports, path matches and the
    selected method. An unrecognized initializer stops the entire read. Only registrations
    in this run become dispatch chains; middleware added later cannot guard an earlier route. -/
inductive Startup where
  | middleware (layer : Layer)
  | register (handlers : List Layer)
  | stop

def registered (prior : List Layer) : List Startup → Option (List (List Layer))
  | [] => some []
  | .stop :: _ => none
  | .middleware step :: rest => registered (prior ++ [step]) rest
  | .register handlers :: rest =>
    (registered prior rest).map (fun routes => (prior ++ handlers) :: routes)

/-- The independent dispatch key read by the two-key rule. -/
def dispatchKey (route : List Layer) : String :=
  if reaches false false route then "unsigned_reaches"
  else if !reaches true true route then "unknown"
  else if !(reaches false true route) && reaches true false route then "identity_separates"
  else "external_separates"

theorem dispatchKey_agrees (r : List Layer) : dispatchKey r = behavior (classify r) := by
  cases a : reaches false false r <;> cases b : reaches true true r <;>
    cases c : reaches false true r <;> cases d : reaches true false r <;> simp [dispatchKey, classify, behavior, *]

def routeWord (r : List Layer) : String := checkedWord (classify r) (dispatchKey r)

theorem routeWord_fails (r : List Layer) (h : routeWord r = "fails") :
    reaches false false r = true := by
  apply fails_reaches_handler r
  simpa [routeWord, rawWord, dispatchKey_agrees] using h

def hasWord (word : String) (routes : List (List Layer)) : Bool :=
  routes.any (fun r => decide (routeWord r = word))

def moduleWord (program : List Startup) : String :=
  match registered [] program with
  | none => "unread"
  | some routes =>
    if hasWord "fails" routes then "fails"
    else if hasWord "unread" routes then "unread"
    else if hasWord "external_guard" routes then "external_guard"
    else if hasWord "holds" routes then "holds"
    else "no_case"

theorem failure_has_registered_unsigned_path (program : List Startup)
    (h : moduleWord program = "fails") :
    ∃ routes r, registered [] program = some routes ∧ r ∈ routes ∧ reaches false false r = true := by
  cases hr : registered [] program with
  | none => simp [moduleWord, hr] at h
  | some routes =>
    by_cases hf : hasWord "fails" routes = true
    · obtain ⟨r, hm, hw⟩ := List.any_eq_true.mp hf
      refine ⟨routes, r, ?_, hm, routeWord_fails r (of_decide_eq_true hw)⟩
      first | exact hr | rfl
    · cases hu : hasWord "unread" routes <;> cases hc : hasWord "external_guard" routes <;>
        cases hg : hasWord "holds" routes <;> simp [moduleWord, hr, hf, hu, hc, hg] at h

theorem registration_twins :
    moduleWord [.register [.handler]] = "fails" ∧
    moduleWord [.stop, .register [.handler]] = "unread" ∧
    moduleWord [.middleware .requireIdentity, .register [.handler]] = "holds" := by
  decide_cbv

theorem mismatched_dispatch_is_unread : checkedWord .exposed "unknown" = "unread" := by
  decide_cbv

/-- Each line records a registered method, path, source, line number and its ordered
    matching chain. A question mark withholds a route whose startup or chain was unread.
    Fields are tab-separated. The native reader excludes control bytes in source locators. -/
structure RecordedRoute where
  method : String
  path : String
  source : String
  line : Nat
  layers : Option (List Layer)

def layer? : Char → Option Layer
  | 'p' => some .pass
  | 'i' => some .requireIdentity
  | 'e' => some .external
  | 'd' => some .deny
  | 'h' => some .handler
  | _ => none

def readRoute? (row : String) : Option RecordedRoute := do
  let [method, path, source, n, trace] := row.splitOn "\t" | none
  let line ← n.toNat?
  if line == 0 || source.isEmpty || !path.startsWith "/" ||
      !["GET","HEAD","POST","PUT","PATCH","DELETE","OPTIONS"].contains method then none else
    if trace == "?" then some ⟨method, path, source, line, none⟩ else
      let layers ← trace.toList.mapM layer?
      if layers.isEmpty then none else some ⟨method, path, source, line, some layers⟩

def RecordedRoute.state (r : RecordedRoute) : State :=
  match r.layers with
  | none => .unread
  | some chain => classify chain

/-- Same priority as the native aggregate. Within each class the first registered
    route wins, so its concrete locator is checked against the failure witness. -/
def replay (rs : List RecordedRoute) : State × Option RecordedRoute :=
  match rs.find? (fun r => r.state == .exposed) with
  | some r => (.exposed, some r)
  | none =>
    if rs.any (fun r => r.state == .unread) then (.unread, none)
    else if rs.any (fun r => r.state == .custom) then (.custom, none)
    else if rs.any (fun r => r.state == .guarded) then (.guarded, none)
    else (.noCase, none)

def replayAgrees (f : Fact) : Bool := Id.run do
  let some (.str trace) := f.value? "chains" | return false
  let result : Option (State × Option RecordedRoute) := if trace == "?" then some (State.unread, none)
    else if trace.isEmpty then some (State.noCase, none)
    else ((trace.splitOn "\n").mapM readRoute?).map replay
  let some (state, found) := result | return false
  if f.value? "state" != some (.str state.text) ||
      f.value? "dispatch" != some (.str (behavior state)) then return false
  match found with
  | none => return ["method", "route", "source", "line"].all (fun k => f.value? k == some .null)
  | some r => return f.value? "method" == some (.str r.method) &&
      f.value? "route" == some (.str r.path) && f.value? "source" == some (.str r.source) &&
      f.value? "line" == some (.int (Int.ofNat r.line))

/-- Called by the installed model-word program on the same fact bytes it hashes. -/
def replayBytes (bytes : ByteArray) : Bool := Id.run do
  let some facts := writtenOfFacts? expressEntry.run expressEntry.members expressEntry.decls bytes
    | return false
  let [f] := facts.filter (fun item => item.kind == "express.guard") | return false
  return replayAgrees f

theorem edited_chain_loses_failure :
    let original := witness .exposed "unsigned_reaches"
    let edited := { original with values := original.values.map (fun (k,v) =>
      (k, if k == "chains" then .str "GET\t/example\tapp.js\t1\tih" else v)) }
    replayAgrees original = true ∧ replayAgrees edited = false := by
  decide_cbv

/-- A status-only layer that calls next is represented by pass. At any position
    in a matching stack it has the same reach as the stack with that layer removed. -/
theorem status_fallthrough_preserves_reach (prior rest : List Layer)
    (signed externalNext : Bool) :
    reaches signed externalNext (prior ++ (.pass :: rest)) =
      reaches signed externalNext (prior ++ rest) := by
  induction prior with
  | nil => rfl
  | cons step tail ih =>
    cases step with
    | pass => exact ih
    | requireIdentity => exact congrArg (fun reached => signed && reached) ih
    | deny => rfl
    | external => exact congrArg (fun reached => externalNext && reached) ih
    | handler => rfl

theorem status_fallthrough_and_terminal_denial :
    routeWord [.pass, .handler] = "fails" ∧
      routeWord [.deny, .handler] = "unread" := by
  decide_cbv

/-- For the resolved matching paths, the public registration precedes the mounted
    identity layer and the later protected registration. -/
theorem public_then_mounted_guard :
    registered []
      [.middleware .pass, .register [.handler], .middleware .requireIdentity,
       .register [.handler]] =
        some [[.pass, .handler], [.pass, .requireIdentity, .handler]] ∧
    routeWord [.pass, .requireIdentity, .handler] = "holds" := by
  decide_cbv

/-- The reader supplies only the retained private rows to replay. -/
theorem replay_mounted_guard_with_public_route_omitted :
    let get := "GET\t/workshop/draft\tsrc/app.mjs\t8\tpih"
    let head := "HEAD\t/workshop/draft\tsrc/app.mjs\t8\tpih"
    (((get ++ "\n" ++ head).splitOn "\n").mapM readRoute?).map
      (fun rs => let result := replay rs; (result.1, result.2.isNone)) =
        some (State.guarded, true) := by
  decide_cbv

end Assure.ExpressGuard
