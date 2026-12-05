/-!
# M-UVICORN-PROXY-HEADERS: uvicorn's proxy headers middleware, the scope it hands on

A model of `ProxyHeadersMiddleware.__call__` in `uvicorn/middleware/proxy_headers.py` at uvicorn 0.54.0: what the
call writes into the scope's "scheme" and "client" entries before it hands the scope to the application. The trust
test `client_host in self.trusted_hosts` and the pick `self.trusted_hosts.get_trusted_client_address(...)` are the
two parameters. The statement, its citations and its limits are in `premises/nodes/M-UVICORN-PROXY-HEADERS/`.
-/

namespace Assure.UvicornProxyHeaders

/-- The scope's "client" entry by its kind. -/
inductive Client where
  | absent                               -- the key is not in the scope
  | null                                 -- the key holds None
  | addr (host : List Nat) (port : Int)  -- a pair (host, port): a str by its code points, and an int
  deriving Repr, DecidableEq

/-- What the app received, read from its recorded call at the call: "scheme" and "client", and whether the
    `scope`, the `receive` and the `send` it got are the ones the call was given. -/
inductive Outcome where
  -- clause 1: "scheme" and "client", untouched; the call's own `scope`, `receive` and `send` handed on (line 30)
  | lifespan (scheme : Option (List Nat)) (client : Client) (sameScope : Bool) (sameReceive : Bool)
      (sameSend : Bool)
  -- clauses 3 and 5 to 11: "scheme" and "client"; the call's own `scope`, `receive` and `send` handed on
  -- (line 63)
  | passed (scheme : Option (List Nat)) (client : Client) (sameScope : Bool) (sameReceive : Bool)
      (sameSend : Bool)
  deriving Repr, DecidableEq

/-- The two questions the call asks of the object its `trusted_hosts` holds, each a total function. -/
structure Params where
  trusts  : Option (List Nat) → Bool         -- `client_host in self.trusted_hosts`, by client_host
  address : List Nat → List Nat × Int        -- `get_trusted_client_address`, by the joined text

/-- The same two questions, each answer possibly absent. -/
structure Asks where
  trusts  : Option (List Nat) → Option Bool
  address : List Nat → Option (List Nat × Int)

/-- "lifespan", "websocket", b"x-forwarded-proto", b"x-forwarded-for" and the four schemes, by code point
    and by byte. -/
def lifespanName : List Nat := [108, 105, 102, 101, 115, 112, 97, 110]

def websocketName : List Nat := [119, 101, 98, 115, 111, 99, 107, 101, 116]

def protoName : List UInt8 :=
  [120, 45, 102, 111, 114, 119, 97, 114, 100, 101, 100, 45, 112, 114, 111, 116, 111]

def forName : List UInt8 := [120, 45, 102, 111, 114, 119, 97, 114, 100, 101, 100, 45, 102, 111, 114]

def schemeHttp : List Nat := [104, 116, 116, 112]

def schemeHttps : List Nat := [104, 116, 116, 112, 115]

def schemeWs : List Nat := [119, 115]

def schemeWss : List Nat := [119, 115, 115]

/-- Clause 6: the code points below 256 that `str.strip` with no argument removes. -/
def isStripSpace (c : Nat) : Bool := [9, 10, 11, 12, 13, 28, 29, 30, 31, 32, 133, 160].contains c

/-- Clause 6: `str.strip` with no argument, on code points below 256. -/
def strip (s : List Nat) : List Nat := ((s.dropWhile isStripSpace).reverse.dropWhile isStripSpace).reverse

/-- Clauses 6 and 10: `bytes.decode("latin1")`, each byte to the code point of the same value. -/
def latin1 (b : List UInt8) : List Nat := b.map UInt8.toNat

/-- Clause 2: `client_addr[0] if client_addr else None`. -/
def clientHost : Client → Option (List Nat)
  | Client.addr h _ => some h
  | _ => none

/-- Clause 4: the value of the last header whose name is exactly b"x-forwarded-proto". -/
def protoValue : List (List UInt8 × List UInt8) → Option (List UInt8)
  | [] => none
  | (n, v) :: r =>
    match protoValue r with
    | some w => some w
    | none => if n = protoName then some v else none

/-- Clause 4: the values of the headers whose name is exactly b"x-forwarded-for", in order. -/
def forwardedFor (headers : List (List UInt8 × List UInt8)) : List (List UInt8) :=
  headers.filterMap (fun p => if p.1 = forName then some p.2 else none)

/-- Clause 10: `b", ".join(values)`. -/
def joinComma : List (List UInt8) → List UInt8
  | [] => []
  | [v] => v
  | v :: r => v ++ [44, 32] ++ joinComma r

/-! ## The program, from the control flow of lines 28-63 -/

/-- Lines 36-42: the loop `for name, value in scope["headers"]`, carrying `x_forwarded_proto_value` (each header
    named b"x-forwarded-proto" overwrites it) and `x_forwarded_for_values` (each header named b"x-forwarded-for"
    is appended to it), the `elif` passing over a name that is neither. -/
def scan : List (List UInt8 × List UInt8) → Option (List UInt8) → List (List UInt8) →
    Option (List UInt8) × List (List UInt8)
  | [], p, vs => (p, vs)
  | (n, v) :: r, p, vs =>
    if n = protoName then scan r (some v) vs
    else if n = forName then scan r p (vs ++ [v])
    else scan r p vs

/-- Line 49: `x_forwarded_proto.replace("http", "ws")`, every occurrence from the left, none overlapping. -/
def replaceHttp : List Nat → List Nat
  | 104 :: 116 :: 116 :: 112 :: r => 119 :: 115 :: replaceHttp r
  | c :: r => c :: replaceHttp r
  | [] => []

/-- Lines 44-51: the "scheme" after the header scan, from `x_forwarded_proto_value`. -/
def schemeAfter (ty : List Nat) (scheme : Option (List Nat)) : Option (List UInt8) → Option (List Nat)
  | none => scheme
  | some v =>
    if strip (latin1 v) ∈ [schemeHttp, schemeHttps, schemeWs, schemeWss] then
      if ty = websocketName then some (replaceHttp (strip (latin1 v))) else some (strip (latin1 v))
    else scheme

/-- Lines 57-61: `if host: scope["client"] = (host, port)`. -/
def clientAfter (client : Client) (a : List Nat × Int) : Client :=
  if a.1 = [] then client else Client.addr a.1 a.2

/-- The program: lines 29-63 in their order. -/
def proxyHeaders (P : Params) (ty : List Nat) (scheme : Option (List Nat)) (client : Client)
    (headers : List (List UInt8 × List UInt8)) : Outcome :=
  if ty = lifespanName then Outcome.lifespan scheme client true true true
  else if P.trusts (clientHost client) then
    match scan headers none [] with
    | (pv, []) => Outcome.passed (schemeAfter ty scheme pv) client true true true
    | (pv, v :: vs) =>
      Outcome.passed (schemeAfter ty scheme pv)
        (clientAfter client (P.address (latin1 (joinComma (v :: vs))))) true true true
  else Outcome.passed scheme client true true true

/-! ## The Prop, from the statement's clauses -/

/-- Clauses 5 to 8: the "scheme" handed on, from the `x-forwarded-proto` value. -/
inductive SchemeOut (ty : List Nat) (scheme : Option (List Nat)) : Option (List UInt8) → Option (List Nat) → Prop
  /-- Clause 5: no header named b"x-forwarded-proto"; "scheme" is left as it is. -/
  | noProto : SchemeOut ty scheme none scheme
  /-- Clause 6: a websocket scope and the stripped value "http": "scheme" is "ws". -/
  | wsHttp (v : List UInt8) (hv : strip (latin1 v) = schemeHttp) (hw : ty = websocketName) :
      SchemeOut ty scheme (some v) (some schemeWs)
  /-- Clause 6: a websocket scope and the stripped value "https": "scheme" is "wss". -/
  | wsHttps (v : List UInt8) (hv : strip (latin1 v) = schemeHttps) (hw : ty = websocketName) :
      SchemeOut ty scheme (some v) (some schemeWss)
  /-- Clause 6: a websocket scope and the stripped value "ws": "scheme" is "ws". -/
  | wsWs (v : List UInt8) (hv : strip (latin1 v) = schemeWs) (hw : ty = websocketName) :
      SchemeOut ty scheme (some v) (some schemeWs)
  /-- Clause 6: a websocket scope and the stripped value "wss": "scheme" is "wss". -/
  | wsWss (v : List UInt8) (hv : strip (latin1 v) = schemeWss) (hw : ty = websocketName) :
      SchemeOut ty scheme (some v) (some schemeWss)
  /-- Clause 7: a scope whose type is not "websocket" and a stripped value that is one of the four: "scheme" is
      the stripped value itself. -/
  | plain (v : List UInt8)
      (hv : strip (latin1 v) = schemeHttp ∨ strip (latin1 v) = schemeHttps ∨ strip (latin1 v) = schemeWs ∨
        strip (latin1 v) = schemeWss)
      (hw : ty ≠ websocketName) :
      SchemeOut ty scheme (some v) (some (strip (latin1 v)))
  /-- Clause 8: a stripped value that is none of the four: "scheme" is left as it is. -/
  | other (v : List UInt8) (h1 : strip (latin1 v) ≠ schemeHttp) (h2 : strip (latin1 v) ≠ schemeHttps)
      (h3 : strip (latin1 v) ≠ schemeWs) (h4 : strip (latin1 v) ≠ schemeWss) :
      SchemeOut ty scheme (some v) scheme

/-- Clauses 0 to 11: the outcome of the call, one constructor per way the call ends. -/
inductive ProxyHeaders (P : Params) (ty : List Nat) (scheme : Option (List Nat)) (client : Client)
    (headers : List (List UInt8 × List UInt8)) : Outcome → Prop
  /-- Clauses 0 and 1: the type is "lifespan"; the scope is handed on untouched, with the call's own `scope`,
      `receive` and `send`, and no question is asked. -/
  | lifespan (hl : ty = lifespanName) :
      ProxyHeaders P ty scheme client headers (Outcome.lifespan scheme client true true true)
  /-- Clauses 0, 2 and 3: the type is not "lifespan" and the trust test of the client's host does not hold; the
      scope is handed on untouched. -/
  | refused (hl : ty ≠ lifespanName) (ht : P.trusts (clientHost client) = false) :
      ProxyHeaders P ty scheme client headers (Outcome.passed scheme client true true true)
  /-- Clauses 0, 2, 4 to 8 and 9: the trust test holds and no header is named b"x-forwarded-for"; "scheme" is
      as clauses 5 to 8 say and "client" is left as it is. -/
  | noFor (hl : ty ≠ lifespanName) (ht : P.trusts (clientHost client) = true) (hf : forwardedFor headers = [])
      (s : Option (List Nat)) (hs : SchemeOut ty scheme (protoValue headers) s) :
      ProxyHeaders P ty scheme client headers (Outcome.passed s client true true true)
  /-- Clauses 0, 2, 4 to 8 and 10: the trust test holds, some header is named b"x-forwarded-for", and the address
      asked of the joined values has the empty host; "client" is left as it is. -/
  | emptyHost (hl : ty ≠ lifespanName) (ht : P.trusts (clientHost client) = true)
      (hf : forwardedFor headers ≠ []) (port : Int)
      (ha : P.address (latin1 (joinComma (forwardedFor headers))) = ([], port))
      (s : Option (List Nat)) (hs : SchemeOut ty scheme (protoValue headers) s) :
      ProxyHeaders P ty scheme client headers (Outcome.passed s client true true true)
  /-- Clauses 0, 2, 4 to 8 and 11: the same with a host that is not empty; "client" is that host and port. -/
  | setClient (hl : ty ≠ lifespanName) (ht : P.trusts (clientHost client) = true)
      (hf : forwardedFor headers ≠ []) (host : List Nat) (port : Int) (hh : host ≠ [])
      (ha : P.address (latin1 (joinComma (forwardedFor headers))) = (host, port))
      (s : Option (List Nat)) (hs : SchemeOut ty scheme (protoValue headers) s) :
      ProxyHeaders P ty scheme client headers (Outcome.passed s (Client.addr host port) true true true)

/-! ## The one pass agrees with the clause 4 helpers -/

theorem protoName_ne_forName : protoName ≠ forName := by
  intro h
  have := congrArg List.length h
  simp [protoName, forName] at this

theorem scan_fst (headers : List (List UInt8 × List UInt8)) (p : Option (List UInt8)) (vs : List (List UInt8)) :
    (scan headers p vs).1 = (match protoValue headers with | some w => some w | none => p) := by
  induction headers generalizing p vs with
  | nil => simp [scan, protoValue]
  | cons hd r ih =>
    obtain ⟨n, v⟩ := hd
    by_cases h1 : n = protoName
    · simp only [scan, eq_true h1, ite_true, ih, protoValue]
      cases protoValue r <;> simp
    · by_cases h2 : n = forName
      · simp only [scan, eq_false h1, eq_true h2, ite_false, ite_true, ih, protoValue]
        cases protoValue r <;> simp
      · simp only [scan, eq_false h1, eq_false h2, ite_false, ih, protoValue]
        cases protoValue r <;> simp

theorem scan_snd (headers : List (List UInt8 × List UInt8)) (p : Option (List UInt8)) (vs : List (List UInt8)) :
    (scan headers p vs).2 = vs ++ forwardedFor headers := by
  induction headers generalizing p vs with
  | nil => simp [scan, forwardedFor]
  | cons hd r ih =>
    obtain ⟨n, v⟩ := hd
    by_cases h1 : n = protoName
    · have h2 : n ≠ forName := by rw [h1]; exact protoName_ne_forName
      simp only [scan, eq_true h1, ite_true, ih]
      simp [forwardedFor, eq_false h2]
    · by_cases h2 : n = forName
      · simp only [scan, eq_false h1, eq_true h2, ite_false, ite_true, ih]
        simp [forwardedFor, eq_true h2]
      · simp only [scan, eq_false h1, eq_false h2, ite_false, ih]
        simp [forwardedFor, eq_false h2]

theorem scan_eq (headers : List (List UInt8 × List UInt8)) :
    scan headers none [] = (protoValue headers, forwardedFor headers) := by
  have h1 := scan_fst headers none []
  have h2 := scan_snd headers none []
  have e : (match protoValue headers with | some w => some w | none => (none : Option (List UInt8))) =
      protoValue headers := by cases protoValue headers <;> rfl
  rw [e] at h1
  simp only [List.nil_append] at h2
  rw [← h1, ← h2]

/-! ## The scheme: the program's step and the clauses 5 to 8 relation -/

theorem schemeAfter_out (ty : List Nat) (scheme : Option (List Nat)) (pv : Option (List UInt8)) :
    SchemeOut ty scheme pv (schemeAfter ty scheme pv) := by
  cases pv with
  | none => exact SchemeOut.noProto
  | some v =>
    by_cases hm : strip (latin1 v) ∈ [schemeHttp, schemeHttps, schemeWs, schemeWss]
    · by_cases hw : ty = websocketName
      · simp only [schemeAfter, hm, hw, ite_true]
        simp only [List.mem_cons, List.mem_nil_iff, or_false] at hm
        rcases hm with h | h | h | h
        · rw [h]; exact SchemeOut.wsHttp v h rfl
        · rw [h]; exact SchemeOut.wsHttps v h rfl
        · rw [h]; exact SchemeOut.wsWs v h rfl
        · rw [h]; exact SchemeOut.wsWss v h rfl
      · simp only [schemeAfter, hm, hw, ite_true, ite_false]
        simp only [List.mem_cons, List.mem_nil_iff, or_false] at hm
        exact SchemeOut.plain v hm hw
    · simp only [schemeAfter, hm, ite_false]
      simp only [List.mem_cons, List.mem_nil_iff, or_false, not_or] at hm
      obtain ⟨h1, h2, h3, h4⟩ := hm
      exact SchemeOut.other v h1 h2 h3 h4

theorem schemeOut_eq (ty : List Nat) (scheme : Option (List Nat)) (pv : Option (List UInt8))
    (s : Option (List Nat)) (h : SchemeOut ty scheme pv s) : schemeAfter ty scheme pv = s := by
  cases h with
  | noProto => rfl
  | wsHttp v hv hw => simp only [schemeAfter, hv, hw]; rfl
  | wsHttps v hv hw => simp only [schemeAfter, hv, hw]; rfl
  | wsWs v hv hw => simp only [schemeAfter, hv, hw]; rfl
  | wsWss v hv hw => simp only [schemeAfter, hv, hw]; rfl
  | plain v hv hw =>
    have hm : strip (latin1 v) ∈ [schemeHttp, schemeHttps, schemeWs, schemeWss] := by
      simp only [List.mem_cons, List.mem_nil_iff, or_false]; exact hv
    simp only [schemeAfter, hm, hw, ite_true, ite_false]
  | other v h1 h2 h3 h4 =>
    have hm : strip (latin1 v) ∉ [schemeHttp, schemeHttps, schemeWs, schemeWss] := by
      simp only [List.mem_cons, List.mem_nil_iff, or_false, not_or]; exact ⟨h1, h2, h3, h4⟩
    simp only [schemeAfter, hm, ite_false]

/-! ## The join -/

theorem proxyHeaders_prop (P : Params) (ty : List Nat) (scheme : Option (List Nat)) (client : Client)
    (headers : List (List UInt8 × List UInt8)) :
    ProxyHeaders P ty scheme client headers (proxyHeaders P ty scheme client headers) := by
  unfold proxyHeaders
  rw [scan_eq]
  by_cases hl : ty = lifespanName
  · simp only [hl, ite_true]; exact ProxyHeaders.lifespan rfl
  · simp only [hl, ite_false]
    cases ht : P.trusts (clientHost client) with
    | false => exact ProxyHeaders.refused hl ht
    | true =>
      simp only [ite_true]
      cases hf : forwardedFor headers with
      | nil => exact ProxyHeaders.noFor hl ht hf _ (schemeAfter_out ty scheme (protoValue headers))
      | cons v vs =>
        have hne : forwardedFor headers ≠ [] := by rw [hf]; exact List.cons_ne_nil v vs
        simp only []
        cases ha : P.address (latin1 (joinComma (v :: vs))) with
        | mk host port =>
          by_cases hh : host = []
          · simp only [clientAfter, hh, ite_true]
            rw [hh] at ha
            exact ProxyHeaders.emptyHost hl ht hne port (by rw [hf]; exact ha) _
              (schemeAfter_out ty scheme (protoValue headers))
          · simp only [clientAfter, hh, ite_false]
            exact ProxyHeaders.setClient hl ht hne host port hh (by rw [hf]; exact ha) _
              (schemeAfter_out ty scheme (protoValue headers))

theorem proxyHeaders_of_prop (P : Params) (ty : List Nat) (scheme : Option (List Nat)) (client : Client)
    (headers : List (List UInt8 × List UInt8)) (o : Outcome) (h : ProxyHeaders P ty scheme client headers o) :
    proxyHeaders P ty scheme client headers = o := by
  unfold proxyHeaders
  rw [scan_eq]
  cases h with
  | lifespan hl => simp only [hl, ite_true]
  | refused hl ht => simp only [hl, ht, Bool.false_eq_true, ite_false]
  | noFor hl ht hf s hs => simp only [hl, ht, hf, ite_false, ite_true, schemeOut_eq ty scheme _ s hs]
  | emptyHost hl ht hf port ha s hs =>
    cases e : forwardedFor headers with
    | nil => exact absurd e hf
    | cons v vs =>
      rw [e] at ha
      simp only [hl, ht, ite_false, ite_true, ha, clientAfter, schemeOut_eq ty scheme _ s hs]
  | setClient hl ht hf host port hh ha s hs =>
    cases e : forwardedFor headers with
    | nil => exact absurd e hf
    | cons v vs =>
      rw [e] at ha
      simp only [hl, ht, ite_false, ite_true, ha, clientAfter, hh, schemeOut_eq ty scheme _ s hs]

variable (P : Params) (Q : Asks) (ty : List Nat) (scheme : Option (List Nat)) (client : Client)
  (headers : List (List UInt8 × List UInt8))

theorem proxyHeaders_iff (o : Outcome) :
    proxyHeaders P ty scheme client headers = o ↔ ProxyHeaders P ty scheme client headers o := by
  constructor
  · intro h; rw [← h]; exact proxyHeaders_prop P ty scheme client headers
  · exact proxyHeaders_of_prop P ty scheme client headers o

/-! ## The interface for the conformance run -/

/-- The program over answers that may be absent. -/
def proxyHeadersAsked (Q : Asks) (ty : List Nat) (scheme : Option (List Nat)) (client : Client)
    (headers : List (List UInt8 × List UInt8)) : Option Outcome :=
  if ty = lifespanName then some (Outcome.lifespan scheme client true true true)
  else
    match Q.trusts (clientHost client) with
    | none => none
    | some false => some (Outcome.passed scheme client true true true)
    | some true =>
      match scan headers none [] with
      | (pv, []) => some (Outcome.passed (schemeAfter ty scheme pv) client true true true)
      | (pv, v :: vs) =>
        match Q.address (latin1 (joinComma (v :: vs))) with
        | none => none
        | some a => some (Outcome.passed (schemeAfter ty scheme pv) (clientAfter client a) true true true)

/-- P gives every answer Q gives. -/
def Agrees (Q : Asks) (P : Params) : Prop :=
  (∀ h a, Q.trusts h = some a → P.trusts h = a) ∧ (∀ x a, Q.address x = some a → P.address x = a)

/-- The parameters that answer every question as P does. -/
def Params.asks (P : Params) : Asks :=
  { trusts := fun h => some (P.trusts h), address := fun x => some (P.address x) }

theorem proxyHeadersAsked_sound (o : Outcome) (h : proxyHeadersAsked Q ty scheme client headers = some o)
    (hA : Agrees Q P) : proxyHeaders P ty scheme client headers = o := by
  obtain ⟨hT, hAd⟩ := hA
  unfold proxyHeadersAsked at h
  unfold proxyHeaders
  split at h
  · simp only [Option.some.injEq] at h
    rename_i hl
    simp only [hl, ite_true, h]
  · rename_i hl
    simp only [hl, ite_false]
    split at h
    · exact absurd h (by simp)
    · rename_i hq
      rw [hT _ _ hq]
      simp only [Option.some.injEq] at h
      simp only [Bool.false_eq_true, ite_false, h]
    · rename_i hq
      rw [hT _ _ hq]
      simp only [ite_true]
      split at h
      · simp only [Option.some.injEq] at h
        exact h
      · split at h
        · exact absurd h (by simp)
        · rename_i a ha
          rw [hAd _ _ ha]
          simp only [Option.some.injEq] at h
          exact h

theorem proxyHeadersAsked_total :
    proxyHeadersAsked P.asks ty scheme client headers = some (proxyHeaders P ty scheme client headers) := by
  unfold proxyHeadersAsked proxyHeaders Params.asks
  split
  · rfl
  · simp only []
    cases P.trusts (clientHost client) with
    | false => rfl
    | true =>
      simp only [ite_true]
      split <;> rfl

/-- A table: the first row whose key equals the question; no row, no answer. -/
def ask {K A : Type} [DecidableEq K] : List (K × A) → K → Option A
  | [], _ => none
  | (k', a) :: r, k => if k' = k then some a else ask r k

-- a helper for proxyHeadersRun_sound: an answer the table gives is one of its rows
theorem ask_mem {K A : Type} [DecidableEq K] (t : List (K × A)) (k : K) (a : A) (h : ask t k = some a) :
    (k, a) ∈ t := by
  induction t with
  | nil => simp [ask] at h
  | cons hd r ih =>
    obtain ⟨k', b⟩ := hd
    by_cases e : k' = k
    · simp only [ask, e, ite_true, Option.some.injEq] at h
      rw [e, h]; exact List.mem_cons_self
    · simp only [ask, e, ite_false] at h
      exact List.mem_cons_of_mem _ (ih h)

def proxyHeadersRun (ty : List Nat) (scheme : Option (List Nat)) (client : Client)
    (headers : List (List UInt8 × List UInt8)) (trusts : List (Option (List Nat) × Bool))
    (address : List (List Nat × (List Nat × Int))) : Option Outcome :=
  proxyHeadersAsked { trusts := ask trusts, address := ask address } ty scheme client headers

/-- P gives each row's answer. -/
def Covers (trusts : List (Option (List Nat) × Bool)) (address : List (List Nat × (List Nat × Int)))
    (P : Params) : Prop :=
  (∀ h a, (h, a) ∈ trusts → P.trusts h = a) ∧ (∀ x a, (x, a) ∈ address → P.address x = a)

theorem proxyHeadersRun_sound (trusts : List (Option (List Nat) × Bool))
    (address : List (List Nat × (List Nat × Int))) (o : Outcome)
    (h : proxyHeadersRun ty scheme client headers trusts address = some o) (hC : Covers trusts address P) :
    proxyHeaders P ty scheme client headers = o := by
  obtain ⟨hT, hAd⟩ := hC
  exact proxyHeadersAsked_sound P { trusts := ask trusts, address := ask address } ty scheme client headers o h
    ⟨fun k a hk => hT k a (ask_mem trusts k a hk), fun k a hk => hAd k a (ask_mem address k a hk)⟩

-- clause 1 on the entry point: a lifespan scope is handed on as it was with no question asked, on any tables
theorem proxyHeadersRun_lifespan (trusts : List (Option (List Nat) × Bool))
    (address : List (List Nat × (List Nat × Int))) :
    proxyHeadersRun lifespanName scheme client headers trusts address =
      some (Outcome.lifespan scheme client true true true) := by
  simp only [proxyHeadersRun, proxyHeadersAsked, ite_true]

/-! ## The domain -/

/-- The domain: the inputs for which agreement with the library is claimed and on which a counterexample counts.
    Read from the input alone. The type, the scheme and the client's host are texts whose code points are at
    most 1114111; the scope holds at most 64 headers, and each name and each value is at most 8192 bytes. The
    client's port is not bounded. -/
def inDomain (ty : List Nat) (scheme : Option (List Nat)) (client : Client)
    (headers : List (List UInt8 × List UInt8)) : Bool :=
  ty.all (fun c => decide (c ≤ 1114111)) &&
  (match scheme with
   | some s => s.all (fun c => decide (c ≤ 1114111))
   | none => true) &&
  (match client with
   | Client.addr h _ => h.all (fun c => decide (c ≤ 1114111))
   | _ => true) &&
  decide (headers.length ≤ 64) &&
  headers.all (fun p => decide (p.1.length ≤ 8192) && decide (p.2.length ≤ 8192))

/-! ## The named theorems -/

theorem lifespan_iff :
    proxyHeaders P ty scheme client headers = Outcome.lifespan scheme client true true true ↔ ty = lifespanName := by
  constructor
  · intro h
    unfold proxyHeaders at h
    by_cases hl : ty = lifespanName
    · exact hl
    · simp only [hl, ite_false] at h
      split at h
      · split at h <;> exact absurd h (by simp)
      · exact absurd h (by simp)
  · intro hl
    simp only [proxyHeaders, hl, ite_true]

theorem untrusted_unchanged (hl : ty ≠ lifespanName) (ht : P.trusts (clientHost client) = false) :
    proxyHeaders P ty scheme client headers = Outcome.passed scheme client true true true := by
  simp only [proxyHeaders, hl, ht, Bool.false_eq_true, ite_false]

theorem protoValue_none (hs : List (List UInt8 × List UInt8)) (hn : ∀ n v, (n, v) ∈ hs → n ≠ protoName) :
    protoValue hs = none := by
  induction hs with
  | nil => rfl
  | cons hd r ih =>
    obtain ⟨n, v⟩ := hd
    have hr : protoValue r = none := ih (fun n' v' hm => hn n' v' (List.mem_cons_of_mem _ hm))
    have h1 : n ≠ protoName := hn n v List.mem_cons_self
    simp only [protoValue, hr, h1, ite_false]

theorem forwardedFor_nil (hs : List (List UInt8 × List UInt8)) (hn : ∀ n v, (n, v) ∈ hs → n ≠ forName) :
    forwardedFor hs = [] := by
  induction hs with
  | nil => rfl
  | cons hd r ih =>
    obtain ⟨n, v⟩ := hd
    have hr : forwardedFor r = [] := ih (fun n' v' hm => hn n' v' (List.mem_cons_of_mem _ hm))
    have h1 : n ≠ forName := hn n v List.mem_cons_self
    unfold forwardedFor at hr ⊢
    simp only [List.filterMap_cons, h1, ite_false, hr]

theorem no_forwarded_unchanged (hl : ty ≠ lifespanName)
    (hn : ∀ n v, (n, v) ∈ headers → n ≠ protoName ∧ n ≠ forName) :
    proxyHeaders P ty scheme client headers = Outcome.passed scheme client true true true := by
  have hp : protoValue headers = none := protoValue_none headers (fun n v hm => (hn n v hm).1)
  have hf : forwardedFor headers = [] := forwardedFor_nil headers (fun n v hm => (hn n v hm).2)
  unfold proxyHeaders
  rw [scan_eq, hp, hf]
  cases P.trusts (clientHost client) <;> simp [hl, schemeAfter]

theorem schemeAfter_cases (pv : Option (List UInt8)) :
    schemeAfter ty scheme pv = scheme ∨ schemeAfter ty scheme pv = some schemeHttp ∨
      schemeAfter ty scheme pv = some schemeHttps ∨ schemeAfter ty scheme pv = some schemeWs ∨
      schemeAfter ty scheme pv = some schemeWss := by
  have hso := schemeAfter_out ty scheme pv
  generalize schemeAfter ty scheme pv = x at hso ⊢
  cases hso with
  | noProto => exact Or.inl rfl
  | wsHttp v hv hw => exact Or.inr (Or.inr (Or.inr (Or.inl rfl)))
  | wsHttps v hv hw => exact Or.inr (Or.inr (Or.inr (Or.inr rfl)))
  | wsWs v hv hw => exact Or.inr (Or.inr (Or.inr (Or.inl rfl)))
  | wsWss v hv hw => exact Or.inr (Or.inr (Or.inr (Or.inr rfl)))
  | plain v hv hw =>
    rcases hv with h | h | h | h <;> rw [h] <;> simp
  | other v h1 h2 h3 h4 => exact Or.inl rfl

theorem scheme_cases (s : Option (List Nat)) (c : Client) (g r w : Bool)
    (h : proxyHeaders P ty scheme client headers = Outcome.passed s c g r w) :
    s = scheme ∨ s = some schemeHttp ∨ s = some schemeHttps ∨ s = some schemeWs ∨ s = some schemeWss := by
  unfold proxyHeaders at h
  split at h
  · exact absurd h (by simp)
  · split at h
    · split at h
      · simp only [Outcome.passed.injEq] at h
        rw [← h.1]; exact schemeAfter_cases ty scheme _
      · simp only [Outcome.passed.injEq] at h
        rw [← h.1]; exact schemeAfter_cases ty scheme _
    · simp only [Outcome.passed.injEq] at h
      exact Or.inl h.1.symm

-- the `scope`, the `receive` and the `send` of every outcome the program gives are the call's own
-- (lines 30 and 63)
theorem handsOn_same (s : Option (List Nat)) (c : Client) (g r w : Bool) :
    (proxyHeaders P ty scheme client headers = Outcome.lifespan s c g r w →
      g = true ∧ r = true ∧ w = true) ∧
    (proxyHeaders P ty scheme client headers = Outcome.passed s c g r w →
      g = true ∧ r = true ∧ w = true) := by
  constructor
  · intro h
    unfold proxyHeaders at h
    split at h
    · simp only [Outcome.lifespan.injEq] at h
      exact ⟨h.2.2.1.symm, h.2.2.2.1.symm, h.2.2.2.2.symm⟩
    · split at h
      · split at h <;> exact absurd h (by simp)
      · exact absurd h (by simp)
  · intro h
    unfold proxyHeaders at h
    split at h
    · exact absurd h (by simp)
    · split at h
      · split at h
        · simp only [Outcome.passed.injEq] at h
          exact ⟨h.2.2.1.symm, h.2.2.2.1.symm, h.2.2.2.2.symm⟩
        · simp only [Outcome.passed.injEq] at h
          exact ⟨h.2.2.1.symm, h.2.2.2.1.symm, h.2.2.2.2.symm⟩
      · simp only [Outcome.passed.injEq] at h
        exact ⟨h.2.2.1.symm, h.2.2.2.1.symm, h.2.2.2.2.symm⟩

-- stretch
theorem client_cases (s : Option (List Nat)) (c : Client) (g r w : Bool)
    (h : proxyHeaders P ty scheme client headers = Outcome.passed s c g r w) :
    c = client ∨ (P.trusts (clientHost client) = true ∧ forwardedFor headers ≠ [] ∧
      ∃ hst prt, hst ≠ [] ∧ c = Client.addr hst prt ∧
        P.address (latin1 (joinComma (forwardedFor headers))) = (hst, prt)) := by
  unfold proxyHeaders at h
  rw [scan_eq] at h
  split at h
  · exact absurd h (by simp)
  · rename_i hl
    cases ht : P.trusts (clientHost client) with
    | false =>
      simp only [ht, Bool.false_eq_true, ite_false, Outcome.passed.injEq] at h
      exact Or.inl h.2.1.symm
    | true =>
      simp only [ht, ite_true] at h
      cases hf : forwardedFor headers with
      | nil =>
        simp only [hf, Outcome.passed.injEq] at h
        exact Or.inl h.2.1.symm
      | cons v vs =>
        simp only [hf, Outcome.passed.injEq] at h
        cases ha : P.address (latin1 (joinComma (v :: vs))) with
        | mk host port =>
          rw [ha] at h
          by_cases hh : host = []
          · simp only [clientAfter, hh, ite_true] at h
            exact Or.inl h.2.1.symm
          · simp only [clientAfter, hh, ite_false] at h
            exact Or.inr ⟨rfl, List.cons_ne_nil v vs, host, port, hh, h.2.1.symm, rfl⟩

end Assure.UvicornProxyHeaders
