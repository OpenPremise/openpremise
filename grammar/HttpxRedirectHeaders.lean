namespace Assure.HttpxRedirectHeaders

/-! M-HTTPX-REDIRECT-HEADERS: httpx 0.28.1, `BaseClient._redirect_headers`, the header rebuild of a
followed redirect. The statement's clauses are in the node's NOTES.md; each clause number below is the
statement's. -/

/-- The scheme of a URL inside the statement. -/
inductive Scheme where
  | http
  | https
  deriving Repr, DecidableEq

/-- A URL by the three properties the function reads: `scheme`, `host` by its code points, and `port`. -/
structure Url where
  scheme : Scheme
  host : List Nat
  port : Option Nat
  deriving Repr, DecidableEq

/-- The outcome of the call: the program's one exit, `returned`, and `raised` for every other record. -/
inductive Outcome where
  | returned (raw : List (List Nat × List Nat))   -- clause 11: the `raw` of the returned Headers
  /-- Any record of the call that is not a return of a `Headers` whose `raw` is a list of pairs of byte strings;
      the program never gives it. -/
  | raised
  deriving Repr, DecidableEq

def Outcome.raw : Outcome → List (List Nat × List Nat)
  | Outcome.returned r => r
  | Outcome.raised => []

def nameAuthorization : List Nat := [97, 117, 116, 104, 111, 114, 105, 122, 97, 116, 105, 111, 110]
def nameHost : List Nat := [104, 111, 115, 116]
def nameHostSet : List Nat := [72, 111, 115, 116]
def nameContentLength : List Nat := [99, 111, 110, 116, 101, 110, 116, 45, 108, 101, 110, 103, 116, 104]
def nameTransferEncoding : List Nat :=
  [116, 114, 97, 110, 115, 102, 101, 114, 45, 101, 110, 99, 111, 100, 105, 110, 103]
def nameCookie : List Nat := [99, 111, 111, 107, 105, 101]
def methodGet : List Nat := [71, 69, 84]

/-- The interpreter's lower-casing of one byte: an ASCII capital letter gains 32, any other byte is kept. -/
def lowerByte (b : Nat) : Nat := if 65 ≤ b ∧ b ≤ 90 then b + 32 else b

def lowerName (n : List Nat) : List Nat := n.map lowerByte

/-- An entry is named `key` when its name, lower-cased, is `key`. -/
def named (key : List Nat) (e : List Nat × List Nat) : Bool := decide (lowerName e.1 = key)

/-- Clause 2: the port when the URL holds one, else 80 for http and 443 for https. -/
def portOrDefault (u : Url) : Nat :=
  match u.port with
  | some p => p
  | none => match u.scheme with
    | Scheme.http => 80
    | Scheme.https => 443

def decimalAux : Nat → Nat → List Nat → List Nat
  | 0, _, acc => acc
  | fuel + 1, n, acc => if n < 10 then (48 + n) :: acc else decimalAux fuel (n / 10) ((48 + n % 10) :: acc)

/-- The interpreter's decimal text of a natural, by code points. -/
def decimal (n : Nat) : List Nat := decimalAux (n + 1) n []

/-- Clause 6: the host, then a colon and the port in decimal when the URL holds a port. -/
def netloc (u : Url) : List Nat :=
  u.host ++ (match u.port with
    | none => []
    | some p => 58 :: decimal p)

/-- An entry whose name is none of the five names the function removes or sets. -/
def otherEntry (e : List Nat × List Nat) : Bool :=
  !named nameAuthorization e && !named nameHost e && !named nameContentLength e &&
    !named nameTransferEncoding e && !named nameCookie e

/-! ## The program, from the source's control flow -/

/-- `headers.pop(key, None)`: every entry whose lower-cased name is `key` is taken out, the rest kept in order. -/
def removeNamed (key : List Nat) (hs : List (List Nat × List Nat)) : List (List Nat × List Nat) :=
  hs.filter (fun e => !named key e)

/-- The subscript set of the `Host` entry: the first entry named `host` is replaced in its place, every later one is taken
    out, and where none is found the new entry is appended. -/
def setHost (v : List Nat) : List (List Nat × List Nat) → List (List Nat × List Nat)
  | [] => [(nameHostSet, v)]
  | e :: rest => if named nameHost e then (nameHostSet, v) :: removeNamed nameHost rest else e :: setHost v rest

/-- `_same_origin(url, other)`. -/
def sameOrigin (url other : Url) : Bool :=
  decide (url.scheme = other.scheme) && decide (url.host = other.host) &&
    decide (portOrDefault url = portOrDefault other)

/-- `_is_https_redirect(url, location)`. -/
def isHttpsRedirect (url location : Url) : Bool :=
  if url.host ≠ location.host then false
  else decide (url.scheme = Scheme.http) && decide (portOrDefault url = 80) &&
    decide (location.scheme = Scheme.https) && decide (portOrDefault location = 443)

/-- The program: `_redirect_headers(request, url, method)`, its lines in their order. `req` is the request's URL,
    `target` the redirect's URL, `headers` the request's header entries and `reqMethod` the request's method. -/
def redirectHeaders (req target : Url) (headers : List (List Nat × List Nat)) (reqMethod method : List Nat) :
    Outcome :=
  let copied := headers
  let afterOrigin :=
    if !sameOrigin target req then
      let stripped := if !isHttpsRedirect req target then removeNamed nameAuthorization copied else copied
      setHost (netloc target) stripped
    else copied
  let afterMethod :=
    if decide (method ≠ reqMethod) && decide (method = methodGet) then
      removeNamed nameTransferEncoding (removeNamed nameContentLength afterOrigin)
    else afterOrigin
  Outcome.returned (removeNamed nameCookie afterMethod)

/-! ## The statement's relations and the Prop, from the clauses -/

/-- Clauses 3, 8 and 10: `out` is `inp` with every entry named `key` removed and the others kept in order. -/
inductive WithoutNamed (key : List Nat) : List (List Nat × List Nat) → List (List Nat × List Nat) → Prop
  /-- Nothing is left of nothing. -/
  | nil : WithoutNamed key [] []
  /-- An entry named `key` is removed. -/
  | drop (e : List Nat × List Nat) (inp out : List (List Nat × List Nat)) :
      named key e = true → WithoutNamed key inp out → WithoutNamed key (e :: inp) out
  /-- Any other entry stands in its place. -/
  | keep (e : List Nat × List Nat) (inp out : List (List Nat × List Nat)) :
      named key e = false → WithoutNamed key inp out → WithoutNamed key (e :: inp) (e :: out)

/-- Clause 5: the first entry named `host` is replaced in its place by `Host` with the value `v`, every later
    entry named `host` is removed, and where there is none the new entry is last. -/
inductive HostReplaced (v : List Nat) : List (List Nat × List Nat) → List (List Nat × List Nat) → Prop
  /-- Clause 5: no entry named `host`, so the new entry is appended last. -/
  | appended : HostReplaced v [] [(nameHostSet, v)]
  /-- Clause 5: the first entry named `host` is replaced; every later one is removed. -/
  | first (e : List Nat × List Nat) (inp out : List (List Nat × List Nat)) :
      named nameHost e = true → WithoutNamed nameHost inp out →
        HostReplaced v (e :: inp) ((nameHostSet, v) :: out)
  /-- Clause 5: an entry before the first entry named `host` stands in its place. -/
  | before (e : List Nat × List Nat) (inp out : List (List Nat × List Nat)) :
      named nameHost e = false → HostReplaced v inp out → HostReplaced v (e :: inp) (e :: out)

/-- Clause 2: a URL's port-or-default is `n`: a held port reads as itself, no port as 80 under http and 443
    under https. -/
inductive PortOrDefaultIs : Url → Nat → Prop
  /-- Clause 2: the URL holds a port. -/
  | held (s : Scheme) (h : List Nat) (p : Nat) : PortOrDefaultIs ⟨s, h, some p⟩ p
  /-- Clause 2: no port, scheme http. -/
  | http (h : List Nat) : PortOrDefaultIs ⟨Scheme.http, h, none⟩ 80
  /-- Clause 2: no port, scheme https. -/
  | https (h : List Nat) : PortOrDefaultIs ⟨Scheme.https, h, none⟩ 443

/-- Clause 6: `v` is the URL's netloc: its host, then, where it holds a port, a colon and the port in decimal. -/
inductive NetlocIs : Url → List Nat → Prop
  /-- Clause 6: no port, the host alone. -/
  | bare (s : Scheme) (h : List Nat) : NetlocIs ⟨s, h, none⟩ h
  /-- Clause 6: a port, written after a colon (code point 58) in decimal. -/
  | withPort (s : Scheme) (h : List Nat) (p : Nat) : NetlocIs ⟨s, h, some p⟩ (h ++ 58 :: decimal p)

/-- Clause 2: two URLs have the same origin exactly when schemes, hosts and ports-or-default are equal. -/
def SameOriginRel (a b : Url) : Prop :=
  a.scheme = b.scheme ∧ a.host = b.host ∧ ∃ n, PortOrDefaultIs a n ∧ PortOrDefaultIs b n

/-- Clauses 3 and 4: the redirect `target` is the HTTPS form of `req`'s address. -/
def HttpsFormRel (req target : Url) : Prop :=
  req.host = target.host ∧ req.scheme = Scheme.http ∧ PortOrDefaultIs req 80 ∧
    target.scheme = Scheme.https ∧ PortOrDefaultIs target 443

/-- The Prop: the outcome of `_redirect_headers` on the request URL `req`, the redirect URL `target`, the
    request's header entries `headers`, the request's method `reqMethod` and the call's `method`. -/
def RedirectHeaders (req target : Url) (headers : List (List Nat × List Nat)) (reqMethod method : List Nat) :
    Outcome → Prop :=
  fun o => ∃ start stripped hosted bodied final : List (List Nat × List Nat),
    -- clause 1: the copy of the request's entries, in order, nothing added
    start = headers ∧
    -- clause 3: other origin, not the HTTPS form: every `authorization` entry removed
    (¬ SameOriginRel target req → ¬ HttpsFormRel req target → WithoutNamed nameAuthorization start stripped) ∧
    -- clause 4: other origin, the HTTPS form: the `authorization` entries kept
    (¬ SameOriginRel target req → HttpsFormRel req target → stripped = start) ∧
    -- clauses 5 and 6: other origin: the `Host` entry set to the redirect URL's netloc
    (¬ SameOriginRel target req → ∃ v, NetlocIs target v ∧ HostReplaced v stripped hosted) ∧
    -- clause 7: same origin: neither the removal nor the set runs
    (SameOriginRel target req → stripped = start ∧ hosted = stripped) ∧
    -- clause 8: the method turns into GET: `content-length`, then `transfer-encoding`, removed
    (method ≠ reqMethod ∧ method = methodGet →
      ∃ mid, WithoutNamed nameContentLength hosted mid ∧ WithoutNamed nameTransferEncoding mid bodied) ∧
    -- clause 9: otherwise those entries kept
    (¬ (method ≠ reqMethod ∧ method = methodGet) → bodied = hosted) ∧
    -- clause 10: every `cookie` entry removed
    WithoutNamed nameCookie bodied final ∧
    -- clause 11: the returned Headers, read by its `raw`
    o = Outcome.returned final

/-! ## Small rewriting lemmas -/

theorem ite_tt {α : Type} (a b : α) : (if true = true then a else b) = a := rfl

theorem ite_ff {α : Type} (a b : α) : (if false = true then a else b) = b := rfl

theorem ite_pos' {α : Type} {c : Prop} [h : Decidable c] (hc : c) (a b : α) : (if c then a else b) = a := by
  cases h with
  | isTrue _ => rfl
  | isFalse hn => exact absurd hc hn

theorem ite_neg' {α : Type} {c : Prop} [h : Decidable c] (hc : ¬ c) (a b : α) : (if c then a else b) = b := by
  cases h with
  | isTrue hp => exact absurd hp hc
  | isFalse _ => rfl

theorem bool_false_of_not {b : Bool} (h : ¬ b = true) : b = false := by
  cases b with
  | false => rfl
  | true => exact absurd rfl h

theorem filter_cons_true {α : Type} (p : α → Bool) (a : α) (l : List α) (h : p a = true) :
    (a :: l).filter p = a :: l.filter p := by
  rw [List.filter_cons, h, ite_tt]

theorem filter_cons_false {α : Type} (p : α → Bool) (a : α) (l : List α) (h : p a = false) :
    (a :: l).filter p = l.filter p := by
  rw [List.filter_cons, h, ite_ff]

theorem removeNamed_cons_named {key : List Nat} {e : List Nat × List Nat} (rest : List (List Nat × List Nat))
    (h : named key e = true) : removeNamed key (e :: rest) = removeNamed key rest := by
  unfold removeNamed
  apply filter_cons_false
  show (!named key e) = false
  rw [h]
  rfl

theorem removeNamed_cons_other {key : List Nat} {e : List Nat × List Nat} (rest : List (List Nat × List Nat))
    (h : named key e = false) : removeNamed key (e :: rest) = e :: removeNamed key rest := by
  unfold removeNamed
  apply filter_cons_true
  show (!named key e) = true
  rw [h]
  rfl

theorem setHost_cons_host {v : List Nat} {e : List Nat × List Nat} (rest : List (List Nat × List Nat))
    (h : named nameHost e = true) : setHost v (e :: rest) = (nameHostSet, v) :: removeNamed nameHost rest := by
  rw [setHost, h, ite_tt]

theorem setHost_cons_other {v : List Nat} {e : List Nat × List Nat} (rest : List (List Nat × List Nat))
    (h : named nameHost e = false) : setHost v (e :: rest) = e :: setHost v rest := by
  rw [setHost, h, ite_ff]

theorem methodTest_iff (reqMethod method : List Nat) :
    (decide (method ≠ reqMethod) && decide (method = methodGet)) = true ↔
      method ≠ reqMethod ∧ method = methodGet := by
  rw [Bool.and_eq_true, decide_eq_true_eq, decide_eq_true_eq]

theorem methodTest_false {reqMethod method : List Nat} (h : ¬ (method ≠ reqMethod ∧ method = methodGet)) :
    (decide (method ≠ reqMethod) && decide (method = methodGet)) = false :=
  bool_false_of_not (fun hb => h ((methodTest_iff reqMethod method).mp hb))

/-! ## Each relation against its function -/

theorem withoutNamed_iff (key : List Nat) (inp out : List (List Nat × List Nat)) :
    WithoutNamed key inp out ↔ out = removeNamed key inp := by
  induction inp generalizing out with
  | nil =>
    constructor
    · intro h; cases h; rfl
    · intro h; subst h; exact WithoutNamed.nil
  | cons e rest ih =>
    constructor
    · intro h
      cases h with
      | drop _ _ _ hn hr =>
        rw [removeNamed_cons_named rest hn]
        exact (ih out).mp hr
      | keep _ _ out' hn hr =>
        rw [removeNamed_cons_other rest hn, (ih out').mp hr]
    · intro h
      subst h
      cases hn : named key e with
      | true =>
        rw [removeNamed_cons_named rest hn]
        exact WithoutNamed.drop e rest _ hn ((ih _).mpr rfl)
      | false =>
        rw [removeNamed_cons_other rest hn]
        exact WithoutNamed.keep e rest _ hn ((ih _).mpr rfl)

theorem hostReplaced_iff (v : List Nat) (inp out : List (List Nat × List Nat)) :
    HostReplaced v inp out ↔ out = setHost v inp := by
  induction inp generalizing out with
  | nil =>
    constructor
    · intro h; cases h; rfl
    · intro h; subst h; exact HostReplaced.appended
  | cons e rest ih =>
    constructor
    · intro h
      cases h with
      | first _ _ out' hn hr =>
        simp [setHost, hn]
        exact (withoutNamed_iff _ _ _).mp hr
      | before _ _ out' hn hr =>
        simp [setHost, hn]
        exact (ih out').mp hr
    · intro h
      subst h
      cases hn : named nameHost e with
      | true =>
        simp only [setHost, hn, ite_true]
        exact HostReplaced.first e rest _ hn ((withoutNamed_iff _ _ _).mpr rfl)
      | false =>
        simp only [setHost, hn]
        exact HostReplaced.before e rest _ hn ((ih _).mpr rfl)

theorem portOrDefaultIs_iff (u : Url) (n : Nat) : PortOrDefaultIs u n ↔ portOrDefault u = n := by
  rcases u with ⟨s, h, p⟩
  constructor
  · intro hr
    cases hr <;> rfl
  · intro he
    subst he
    cases p with
    | some p => exact PortOrDefaultIs.held s h p
    | none =>
      cases s with
      | http => exact PortOrDefaultIs.http h
      | https => exact PortOrDefaultIs.https h

theorem netlocIs_iff (u : Url) (v : List Nat) : NetlocIs u v ↔ v = netloc u := by
  rcases u with ⟨s, h, p⟩
  constructor
  · intro hr
    cases hr <;> simp [netloc]
  · intro he
    subst he
    cases p with
    | none => simpa [netloc] using NetlocIs.bare s h
    | some p => simpa [netloc] using NetlocIs.withPort s h p

theorem sameOrigin_iff (a b : Url) :
    sameOrigin a b = true ↔ a.scheme = b.scheme ∧ a.host = b.host ∧ portOrDefault a = portOrDefault b := by
  simp [sameOrigin, Bool.and_eq_true, decide_eq_true_eq, and_assoc]

theorem sameOriginRel_iff (a b : Url) : SameOriginRel a b ↔ sameOrigin a b = true := by
  rw [sameOrigin_iff]
  unfold SameOriginRel
  constructor
  · rintro ⟨h1, h2, n, ha, hb⟩
    exact ⟨h1, h2, ((portOrDefaultIs_iff a n).mp ha).trans ((portOrDefaultIs_iff b n).mp hb).symm⟩
  · rintro ⟨h1, h2, h3⟩
    exact ⟨h1, h2, portOrDefault b, (portOrDefaultIs_iff a _).mpr h3, (portOrDefaultIs_iff b _).mpr rfl⟩

theorem isHttpsRedirect_iff (a b : Url) :
    isHttpsRedirect a b = true ↔ a.host = b.host ∧ a.scheme = Scheme.http ∧ portOrDefault a = 80 ∧
      b.scheme = Scheme.https ∧ portOrDefault b = 443 := by
  unfold isHttpsRedirect
  by_cases hh : a.host = b.host
  · simp [hh, Bool.and_eq_true, decide_eq_true_eq, and_assoc]
  · simp [hh]

theorem httpsFormRel_iff (a b : Url) : HttpsFormRel a b ↔ isHttpsRedirect a b = true := by
  rw [isHttpsRedirect_iff]
  unfold HttpsFormRel
  rw [portOrDefaultIs_iff, portOrDefaultIs_iff]

/-! ## The join -/

variable (req target : Url) (headers : List (List Nat × List Nat)) (reqMethod method : List Nat)

/-- The program's outcome, its stages written out. -/
theorem redirectHeaders_out :
    redirectHeaders req target headers reqMethod method =
      Outcome.returned (removeNamed nameCookie
        (if decide (method ≠ reqMethod) && decide (method = methodGet) then
          removeNamed nameTransferEncoding (removeNamed nameContentLength
            (if !sameOrigin target req then
              setHost (netloc target)
                (if !isHttpsRedirect req target then removeNamed nameAuthorization headers else headers)
            else headers))
        else
          (if !sameOrigin target req then
            setHost (netloc target)
              (if !isHttpsRedirect req target then removeNamed nameAuthorization headers else headers)
          else headers))) := rfl

theorem redirectHeaders_iff (o : Outcome) :
    redirectHeaders req target headers reqMethod method = o ↔ RedirectHeaders req target headers reqMethod method o := by
  have hso := sameOriginRel_iff target req
  have hhf := httpsFormRel_iff req target
  constructor
  · intro h
    subst h
    let stripped := if sameOrigin target req then headers
      else if isHttpsRedirect req target then headers else removeNamed nameAuthorization headers
    let hosted := if sameOrigin target req then headers else setHost (netloc target) stripped
    let bodied := if decide (method ≠ reqMethod) && decide (method = methodGet) then
      removeNamed nameTransferEncoding (removeNamed nameContentLength hosted) else hosted
    refine ⟨headers, stripped, hosted, bodied, removeNamed nameCookie bodied, rfl, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩
    · intro h1 h2
      have e1 : sameOrigin target req = false := bool_false_of_not (fun h => h1 (hso.mpr h))
      have e2 : isHttpsRedirect req target = false := bool_false_of_not (fun h => h2 (hhf.mpr h))
      show WithoutNamed nameAuthorization headers (if sameOrigin target req = true then headers
        else if isHttpsRedirect req target = true then headers else removeNamed nameAuthorization headers)
      rw [e1, e2, ite_ff, ite_ff]
      exact (withoutNamed_iff _ _ _).mpr rfl
    · intro h1 h2
      have e1 : sameOrigin target req = false := bool_false_of_not (fun h => h1 (hso.mpr h))
      have e2 : isHttpsRedirect req target = true := hhf.mp h2
      show (if sameOrigin target req = true then headers
        else if isHttpsRedirect req target = true then headers else removeNamed nameAuthorization headers) = headers
      rw [e1, e2, ite_ff, ite_tt]
    · intro h1
      have e1 : sameOrigin target req = false := bool_false_of_not (fun h => h1 (hso.mpr h))
      refine ⟨netloc target, (netlocIs_iff _ _).mpr rfl, (hostReplaced_iff _ _ _).mpr ?_⟩
      show (if sameOrigin target req = true then headers else setHost (netloc target) stripped) =
        setHost (netloc target) stripped
      rw [e1, ite_ff]
    · intro h1
      have e1 : sameOrigin target req = true := hso.mp h1
      show (if sameOrigin target req = true then headers
        else if isHttpsRedirect req target = true then headers else removeNamed nameAuthorization headers) =
          headers ∧
        (if sameOrigin target req = true then headers else setHost (netloc target) stripped) =
          (if sameOrigin target req = true then headers
            else if isHttpsRedirect req target = true then headers else removeNamed nameAuthorization headers)
      rw [e1, ite_tt, ite_tt]
      exact ⟨rfl, rfl⟩
    · intro hm
      refine ⟨removeNamed nameContentLength hosted, (withoutNamed_iff _ _ _).mpr rfl,
        (withoutNamed_iff _ _ _).mpr ?_⟩
      show (if (decide (method ≠ reqMethod) && decide (method = methodGet)) = true then
        removeNamed nameTransferEncoding (removeNamed nameContentLength hosted) else hosted) =
          removeNamed nameTransferEncoding (removeNamed nameContentLength hosted)
      rw [(methodTest_iff reqMethod method).mpr hm, ite_tt]
    · intro hm
      show (if (decide (method ≠ reqMethod) && decide (method = methodGet)) = true then
        removeNamed nameTransferEncoding (removeNamed nameContentLength hosted) else hosted) = hosted
      rw [methodTest_false hm, ite_ff]
    · exact (withoutNamed_iff _ _ _).mpr rfl
    · simp only [bodied, hosted, stripped]
      rw [redirectHeaders_out]
      cases sameOrigin target req <;> cases isHttpsRedirect req target <;> rfl
  · rintro ⟨start, stripped, hosted, bodied, final, h1, h3, h4, h5, h7, h8, h9, h10, h11⟩
    subst h1 h11
    rw [(withoutNamed_iff _ _ _).mp h10]
    have hhosted : hosted = (if !sameOrigin target req then
        setHost (netloc target)
          (if !isHttpsRedirect req target then removeNamed nameAuthorization start else start)
        else start) := by
      cases hs : sameOrigin target req with
      | true =>
        obtain ⟨e1, e2⟩ := h7 (hso.mpr hs)
        rw [Bool.not_true, ite_ff, e2, e1]
      | false =>
        have hs' : ¬ SameOriginRel target req := fun h => absurd ((hso.mp h).symm.trans hs) (by decide)
        obtain ⟨v, hv, hr⟩ := h5 hs'
        rw [(hostReplaced_iff _ _ _).mp hr, (netlocIs_iff _ _).mp hv, Bool.not_false, ite_tt]
        cases hh : isHttpsRedirect req target with
        | true => rw [h4 hs' (hhf.mpr hh), Bool.not_true, ite_ff]
        | false =>
          have hh' : ¬ HttpsFormRel req target := fun h => absurd ((hhf.mp h).symm.trans hh) (by decide)
          rw [(withoutNamed_iff _ _ _).mp (h3 hs' hh'), Bool.not_false, ite_tt]
    have hbodied : bodied = (if decide (method ≠ reqMethod) && decide (method = methodGet) then
        removeNamed nameTransferEncoding (removeNamed nameContentLength hosted) else hosted) := by
      by_cases hm : method ≠ reqMethod ∧ method = methodGet
      · obtain ⟨mid, hm1, hm2⟩ := h8 hm
        rw [(methodTest_iff reqMethod method).mpr hm, ite_tt, (withoutNamed_iff _ _ _).mp hm2,
          (withoutNamed_iff _ _ _).mp hm1]
      · rw [methodTest_false hm, ite_ff, h9 hm]
    rw [hbodied, hhosted]
    rfl

/-! ## The entry point -/

/-- The entry point: no parameter, so it is `some` of the program on the decoded arguments. -/
def redirectHeadersRun (reqScheme : Scheme) (reqHost : List Nat) (reqPort : Option Nat)
    (headers : List (List Nat × List Nat)) (reqMethod : List Nat)
    (scheme : Scheme) (host : List Nat) (port : Option Nat) (method : List Nat) : Option Outcome :=
  some (redirectHeaders { scheme := reqScheme, host := reqHost, port := reqPort }
    { scheme := scheme, host := host, port := port } headers reqMethod method)

theorem redirectHeadersRun_some (reqScheme : Scheme) (reqHost : List Nat) (reqPort : Option Nat)
    (scheme : Scheme) (host : List Nat) (port : Option Nat) :
    redirectHeadersRun reqScheme reqHost reqPort headers reqMethod scheme host port method =
      some (redirectHeaders { scheme := reqScheme, host := reqHost, port := reqPort }
        { scheme := scheme, host := host, port := port } headers reqMethod method) := by
  unfold redirectHeadersRun
  rfl

theorem redirectHeadersRun_sound (reqScheme : Scheme) (reqHost : List Nat) (reqPort : Option Nat)
    (scheme : Scheme) (host : List Nat) (port : Option Nat) (o : Outcome)
    (h : redirectHeadersRun reqScheme reqHost reqPort headers reqMethod scheme host port method = some o) :
    redirectHeaders { scheme := reqScheme, host := reqHost, port := reqPort }
      { scheme := scheme, host := host, port := port } headers reqMethod method = o := by
  unfold redirectHeadersRun at h
  exact Option.some.inj h

theorem redirectHeaders_never_raised :
    redirectHeaders req target headers reqMethod method ≠ Outcome.raised := by
  unfold redirectHeaders
  intro h
  cases h

/-! ## Lemmas on the program's helpers -/

theorem named_other {j k : List Nat} (hjk : j ≠ k) (e : List Nat × List Nat) (he : named k e = true) :
    named j e = false := by
  unfold named at *
  simp only [decide_eq_true_eq] at he
  simp only [decide_eq_false_iff_not]
  intro hj
  exact hjk (hj.symm.trans he)

theorem filter_removeNamed_of (p : List Nat × List Nat → Bool) (k : List Nat)
    (hp : ∀ e, named k e = true → p e = false) (l : List (List Nat × List Nat)) :
    (removeNamed k l).filter p = l.filter p := by
  induction l with
  | nil => rfl
  | cons e rest ih =>
    cases hn : named k e with
    | true =>
      rw [removeNamed_cons_named rest hn, filter_cons_false _ _ _ (hp e hn)]
      exact ih
    | false =>
      rw [removeNamed_cons_other rest hn]
      cases hq : p e with
      | false =>
        rw [filter_cons_false _ _ _ hq, filter_cons_false _ _ _ hq]
        exact ih
      | true =>
        rw [filter_cons_true _ _ _ hq, filter_cons_true _ _ _ hq, ih]

theorem filter_removeNamed_self (k : List Nat) (l : List (List Nat × List Nat)) :
    (removeNamed k l).filter (named k) = [] := by
  induction l with
  | nil => rfl
  | cons e rest ih =>
    cases hn : named k e with
    | true =>
      rw [removeNamed_cons_named rest hn]
      exact ih
    | false =>
      rw [removeNamed_cons_other rest hn, filter_cons_false _ _ _ hn]
      exact ih

theorem filter_setHost_of (p : List Nat × List Nat → Bool) (v : List Nat)
    (hp : ∀ e, named nameHost e = true → p e = false) (hv : p (nameHostSet, v) = false)
    (l : List (List Nat × List Nat)) :
    (setHost v l).filter p = l.filter p := by
  induction l with
  | nil =>
    show [(nameHostSet, v)].filter p = []
    rw [filter_cons_false _ _ _ hv]
    rfl
  | cons e rest ih =>
    cases hn : named nameHost e with
    | true =>
      rw [setHost_cons_host rest hn, filter_cons_false _ _ _ hv, filter_cons_false _ _ _ (hp e hn)]
      exact filter_removeNamed_of p nameHost hp rest
    | false =>
      rw [setHost_cons_other rest hn]
      cases hq : p e with
      | false =>
        rw [filter_cons_false _ _ _ hq, filter_cons_false _ _ _ hq]
        exact ih
      | true =>
        rw [filter_cons_true _ _ _ hq, filter_cons_true _ _ _ hq, ih]

theorem named_hostSet (v : List Nat) : named nameHost (nameHostSet, v) = true := by
  show decide (lowerName nameHostSet = nameHost) = true
  decide

theorem filter_setHost_host (v : List Nat) (l : List (List Nat × List Nat)) :
    (setHost v l).filter (named nameHost) = [(nameHostSet, v)] := by
  induction l with
  | nil =>
    show [(nameHostSet, v)].filter (named nameHost) = [(nameHostSet, v)]
    rw [filter_cons_true _ _ _ (named_hostSet v)]
    rfl
  | cons e rest ih =>
    cases hn : named nameHost e with
    | true =>
      rw [setHost_cons_host rest hn, filter_cons_true _ _ _ (named_hostSet v), filter_removeNamed_self]
    | false =>
      rw [setHost_cons_other rest hn, filter_cons_false _ _ _ hn]
      exact ih

theorem named_hostSet_other {j : List Nat} (hj : j ≠ nameHost) (v : List Nat) :
    named j (nameHostSet, v) = false :=
  named_other hj _ (named_hostSet v)

/-- A filter by `j` through the body removals and the cookie removal, for a `j` none of those three names. -/
theorem filter_tail (j : List Nat) (h1 : j ≠ nameCookie) (h2 : j ≠ nameContentLength)
    (h3 : j ≠ nameTransferEncoding) (l : List (List Nat × List Nat)) (b : Bool) :
    (removeNamed nameCookie (if b then removeNamed nameTransferEncoding (removeNamed nameContentLength l) else l)).filter
      (named j) = l.filter (named j) := by
  rw [filter_removeNamed_of _ _ (named_other h1)]
  cases b with
  | false => rfl
  | true =>
    rw [ite_tt, filter_removeNamed_of _ _ (named_other h3), filter_removeNamed_of _ _ (named_other h2)]

/-- The program's `raw`, its stages written out. -/
theorem redirectHeaders_raw :
    (redirectHeaders req target headers reqMethod method).raw =
      removeNamed nameCookie
        (if decide (method ≠ reqMethod) && decide (method = methodGet) then
          removeNamed nameTransferEncoding (removeNamed nameContentLength
            (if !sameOrigin target req then
              setHost (netloc target)
                (if !isHttpsRedirect req target then removeNamed nameAuthorization headers else headers)
            else headers))
        else
          (if !sameOrigin target req then
            setHost (netloc target)
              (if !isHttpsRedirect req target then removeNamed nameAuthorization headers else headers)
          else headers)) := rfl

/-! ## The named theorems -/

theorem authorization_filter :
    (redirectHeaders req target headers reqMethod method).raw.filter (named nameAuthorization) =
      if (target.scheme = req.scheme ∧ target.host = req.host ∧ portOrDefault target = portOrDefault req) ∨
         (req.host = target.host ∧ req.scheme = Scheme.http ∧ portOrDefault req = 80 ∧
          target.scheme = Scheme.https ∧ portOrDefault target = 443)
      then headers.filter (named nameAuthorization) else [] := by
  rw [redirectHeaders_raw, filter_tail _ (by decide) (by decide) (by decide)]
  cases hs : sameOrigin target req with
  | true =>
    rw [ite_pos' (Or.inl ((sameOrigin_iff _ _).mp hs)), Bool.not_true, ite_ff]
  | false =>
    rw [Bool.not_false, ite_tt,
      filter_setHost_of _ _ (named_other (by decide)) (named_hostSet_other (by decide) _)]
    cases hh : isHttpsRedirect req target with
    | true =>
      rw [ite_pos' (Or.inr ((isHttpsRedirect_iff _ _).mp hh)), Bool.not_true, ite_ff]
    | false =>
      rw [Bool.not_false, ite_tt, filter_removeNamed_self, ite_neg']
      rw [← sameOrigin_iff, ← isHttpsRedirect_iff, hs, hh]
      decide

theorem host_filter :
    (redirectHeaders req target headers reqMethod method).raw.filter (named nameHost) =
      if target.scheme = req.scheme ∧ target.host = req.host ∧ portOrDefault target = portOrDefault req
      then headers.filter (named nameHost) else [(nameHostSet, netloc target)] := by
  rw [redirectHeaders_raw, filter_tail _ (by decide) (by decide) (by decide)]
  cases hs : sameOrigin target req with
  | true =>
    rw [ite_pos' ((sameOrigin_iff _ _).mp hs), Bool.not_true, ite_ff]
  | false =>
    rw [Bool.not_false, ite_tt, filter_setHost_host, ite_neg']
    rw [← sameOrigin_iff, hs]
    decide

theorem body_filter (k : List Nat) (hk : k = nameContentLength ∨ k = nameTransferEncoding) :
    (redirectHeaders req target headers reqMethod method).raw.filter (named k) =
      if method ≠ reqMethod ∧ method = methodGet then [] else headers.filter (named k) := by
  have hc : k ≠ nameCookie := by rcases hk with h | h <;> (subst h; decide)
  have ha : k ≠ nameAuthorization := by rcases hk with h | h <;> (subst h; decide)
  have hh : k ≠ nameHost := by rcases hk with h | h <;> (subst h; decide)
  have hmid : (if !sameOrigin target req then
        setHost (netloc target)
          (if !isHttpsRedirect req target then removeNamed nameAuthorization headers else headers)
      else headers).filter (named k) = headers.filter (named k) := by
    cases sameOrigin target req with
    | true => rfl
    | false =>
      rw [Bool.not_false, ite_tt, filter_setHost_of _ _ (named_other hh) (named_hostSet_other hh _)]
      cases isHttpsRedirect req target with
      | true => rfl
      | false =>
        rw [Bool.not_false, ite_tt]
        exact filter_removeNamed_of _ _ (named_other ha) _
  rw [redirectHeaders_raw, filter_removeNamed_of _ _ (named_other hc)]
  by_cases hm : method ≠ reqMethod ∧ method = methodGet
  · rw [(methodTest_iff reqMethod method).mpr hm, ite_tt, ite_pos' hm]
    rcases hk with h | h
    · subst h
      rw [filter_removeNamed_of _ _ (named_other (by decide)), filter_removeNamed_self]
    · subst h
      rw [filter_removeNamed_self]
  · rw [methodTest_false hm, ite_ff, ite_neg' hm]
    exact hmid

theorem cookie_filter :
    (redirectHeaders req target headers reqMethod method).raw.filter (named nameCookie) = [] := by
  rw [redirectHeaders_raw, filter_removeNamed_self]

theorem otherEntry_of_named (k : List Nat)
    (hk : k = nameAuthorization ∨ k = nameHost ∨ k = nameContentLength ∨ k = nameTransferEncoding ∨
      k = nameCookie) (e : List Nat × List Nat) (he : named k e = true) : otherEntry e = false := by
  unfold otherEntry
  rcases hk with h | h | h | h | h <;> subst h <;> simp [he]

theorem others_kept :
    (redirectHeaders req target headers reqMethod method).raw.filter otherEntry = headers.filter otherEntry := by
  have hv : otherEntry (nameHostSet, netloc target) = false :=
    otherEntry_of_named nameHost (Or.inr (Or.inl rfl)) _ (named_hostSet _)
  have hmid : (if !sameOrigin target req then
        setHost (netloc target)
          (if !isHttpsRedirect req target then removeNamed nameAuthorization headers else headers)
      else headers).filter otherEntry = headers.filter otherEntry := by
    cases sameOrigin target req with
    | true => rfl
    | false =>
      rw [Bool.not_false, ite_tt, filter_setHost_of _ _ (otherEntry_of_named _ (Or.inr (Or.inl rfl))) hv]
      cases isHttpsRedirect req target with
      | true => rfl
      | false =>
        rw [Bool.not_false, ite_tt]
        exact filter_removeNamed_of _ _ (otherEntry_of_named _ (Or.inl rfl)) _
  rw [redirectHeaders_raw,
    filter_removeNamed_of _ _ (otherEntry_of_named _ (Or.inr (Or.inr (Or.inr (Or.inr rfl)))))]
  cases (decide (method ≠ reqMethod) && decide (method = methodGet)) with
  | false => exact hmid
  | true =>
    rw [ite_tt, filter_removeNamed_of _ _ (otherEntry_of_named _ (Or.inr (Or.inr (Or.inr (Or.inl rfl))))),
      filter_removeNamed_of _ _ (otherEntry_of_named _ (Or.inr (Or.inr (Or.inl rfl))))]
    exact hmid

/-! ## The domain -/

def byteOk (b : Nat) : Bool := decide (b < 256)

def hostOk (h : List Nat) : Bool :=
  h.all (fun c => (decide (97 ≤ c) && decide (c ≤ 122)) || (decide (48 ≤ c) && decide (c ≤ 57)) ||
    decide (c = 45) || decide (c = 46)) &&
  h.any (fun c => decide (97 ≤ c) && decide (c ≤ 122)) &&
  !decide (h.take 4 = [120, 110, 45, 45]) &&
  decide (h.length ≤ 63)

def portOk (s : Scheme) (p : Option Nat) : Bool :=
  match p with
  | none => true
  | some n => decide (n ≤ 65535) && !decide (n = (match s with
      | Scheme.http => 80
      | Scheme.https => 443))

def methodOk (m : List Nat) : Bool :=
  !m.isEmpty && m.all (fun c => decide (65 ≤ c) && decide (c ≤ 90))

/-- The domain: the inputs for which agreement with the library is claimed and on which a counterexample counts.
    Read from the input alone. Each host is non-empty, of lowercase ASCII letters, digits, hyphens and dots,
    holds a letter, does not begin with the four characters x, n, hyphen, hyphen, and is at most 63 characters
    long. Each port is absent, or at most 65535 and not the default port of its scheme. Every byte of every
    header name and value is below 256. Each method is non-empty and of uppercase ASCII letters. -/
def inDomain (reqScheme : Scheme) (reqHost : List Nat) (reqPort : Option Nat)
    (headers : List (List Nat × List Nat)) (reqMethod : List Nat)
    (scheme : Scheme) (host : List Nat) (port : Option Nat) (method : List Nat) : Bool :=
  hostOk reqHost && portOk reqScheme reqPort && hostOk host && portOk scheme port &&
  headers.all (fun e => e.1.all byteOk && e.2.all byteOk) &&
  methodOk reqMethod && methodOk method

end Assure.HttpxRedirectHeaders
