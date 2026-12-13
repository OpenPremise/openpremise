/-
SPDX-License-Identifier: Apache-2.0
Symbolia, OpenPremise formal corpus. Source model top50/nginx.
Dataset revision 9f7946fb979154433c375a062040ef366fdf737e. Source SHA-256
75aa5ce4f2f8935a2c7a4c799ebcf28b03f0c0fbbe556e8110708d3731c805b3.
Adapted for the core module namespace and import policy. The executable
entry point, where present, is omitted. Proof selection and scope are
recorded with the corresponding differential in the premise ledger.
-/
namespace LhNginxAccessOrderModel

-- nginx 1.28.0: URI normalisation, the access module's rule list, the
-- access phase (satisfy all / any) and limit_req's leaky bucket.
--
-- Bytes are Nat: 47 '/', 46 '.', 37 '%', 63 '?', 35 '#'. The Win32
-- backslash branches, uri_ext / plus_in_uri bookkeeping and the argument
-- scan after '?' are abstracted away. The output buffer is kept reversed
-- (its head is the byte before u). Handler return codes: 0 NGX_OK,
-- 1 NGX_DECLINED, 401, 403, any other value an error status.

/-- The path states of ngx_http_parse_complex_uri. -/
inductive t50_nginx_St where
  | usual
  | slash
  | dot
  | dotdot
  deriving DecidableEq, Repr

/-- The outcome of one byte in a path state. -/
inductive t50_nginx_Res where
  | cont (s : t50_nginx_St) (rb : List Nat)
  | stop (rb : List Nat)
  | quote (s : t50_nginx_St) (rb : List Nat)
  | bad
  deriving DecidableEq, Repr

-- footing: F1
/-- The ".." back-up: u -= 4, then back to the previous '/', which is kept;
running past the start of the buffer is NGX_HTTP_PARSE_INVALID_REQUEST. -/
def t50_nginx_back (rb : List Nat) : Option (List Nat) :=
  match (rb.drop 3).dropWhile (fun c => c != 47) with
  | [] => none
  | r => some r

-- footing: F1
/-- One byte in the states sw_usual, sw_slash, sw_dot, sw_dot_dot. -/
def t50_nginx_stepc (merge : Bool) (s : t50_nginx_St) (ch : Nat) (rb : List Nat) : t50_nginx_Res :=
  match s with
  | t50_nginx_St.usual =>
    if ch == 47 then t50_nginx_Res.cont t50_nginx_St.slash (47 :: rb)
    else if ch == 37 then t50_nginx_Res.quote t50_nginx_St.usual rb
    else if ch == 63 || ch == 35 then t50_nginx_Res.stop rb
    else t50_nginx_Res.cont t50_nginx_St.usual (ch :: rb)
  | t50_nginx_St.slash =>
    if ch == 47 then t50_nginx_Res.cont t50_nginx_St.slash (if merge then rb else 47 :: rb)
    else if ch == 46 then t50_nginx_Res.cont t50_nginx_St.dot (46 :: rb)
    else if ch == 37 then t50_nginx_Res.quote t50_nginx_St.slash rb
    else if ch == 63 || ch == 35 then t50_nginx_Res.stop rb
    else t50_nginx_Res.cont t50_nginx_St.usual (ch :: rb)
  | t50_nginx_St.dot =>
    if ch == 47 then t50_nginx_Res.cont t50_nginx_St.slash rb.tail
    else if ch == 46 then t50_nginx_Res.cont t50_nginx_St.dotdot (46 :: rb)
    else if ch == 37 then t50_nginx_Res.quote t50_nginx_St.dot rb
    else if ch == 63 || ch == 35 then t50_nginx_Res.stop rb.tail
    else t50_nginx_Res.cont t50_nginx_St.usual (ch :: rb)
  | t50_nginx_St.dotdot =>
    if ch == 47 then
      match t50_nginx_back rb with
      | some r => t50_nginx_Res.cont t50_nginx_St.slash r
      | none => t50_nginx_Res.bad
    else if ch == 63 || ch == 35 then
      match t50_nginx_back rb with
      | some r => t50_nginx_Res.stop r
      | none => t50_nginx_Res.bad
    else if ch == 37 then t50_nginx_Res.quote t50_nginx_St.dotdot rb
    else t50_nginx_Res.cont t50_nginx_St.usual (ch :: rb)

/-- Where the parser is: a path state, or the first or second hex digit
of a %XX escape (with quoted_state and the first digit's value). -/
inductive t50_nginx_Ph where
  | plain (s : t50_nginx_St)
  | q1 (s : t50_nginx_St)
  | q2 (s : t50_nginx_St) (d : Nat)
  deriving DecidableEq, Repr

-- footing: F2
/-- A hex digit: (value, true for 0-9, false for a-f / A-F). -/
def t50_nginx_hex (c : Nat) : Option (Nat × Bool) :=
  if 48 ≤ c && c ≤ 57 then some (c - 48, true)
  else if 97 ≤ (c ||| 32) && (c ||| 32) ≤ 102 then some ((c ||| 32) - 87, false)
  else none

-- footing: F1
/-- The end of the loop: a dangling escape is invalid, a trailing "." is
dropped, a trailing ".." backs up. -/
def t50_nginx_finish : t50_nginx_Ph → List Nat → Option (List Nat)
  | t50_nginx_Ph.plain t50_nginx_St.dot, rb => some rb.tail.reverse
  | t50_nginx_Ph.plain t50_nginx_St.dotdot, rb => (t50_nginx_back rb).map List.reverse
  | t50_nginx_Ph.plain _, rb => some rb.reverse
  | _, _ => none

-- footing: F1
/-- Apply the outcome of a byte (direct, or decoded and reprocessed). -/
def t50_nginx_after (r : t50_nginx_Res) (k : t50_nginx_Ph → List Nat → Option (List Nat)) :
    Option (List Nat) :=
  match r with
  | t50_nginx_Res.cont s rb => k (t50_nginx_Ph.plain s) rb
  | t50_nginx_Res.stop rb => some rb.reverse
  | t50_nginx_Res.quote s rb => k (t50_nginx_Ph.q1 s) rb
  | t50_nginx_Res.bad => none

-- footing: F1
/-- ngx_http_parse_complex_uri over the request target (merge_slashes as
merge); some uri on NGX_OK, none on NGX_HTTP_PARSE_INVALID_REQUEST. -/
def t50_nginx_go (merge : Bool) : t50_nginx_Ph → List Nat → List Nat → Option (List Nat)
  | ph, [], rb => t50_nginx_finish ph rb
  | t50_nginx_Ph.plain s, ch :: rest, rb =>
    t50_nginx_after (t50_nginx_stepc merge s ch rb) (fun ph rb' => t50_nginx_go merge ph rest rb')
  | t50_nginx_Ph.q1 s, ch :: rest, rb =>
    match t50_nginx_hex ch with
    | some (d, _) => t50_nginx_go merge (t50_nginx_Ph.q2 s d) rest rb
    | none => none
  | t50_nginx_Ph.q2 s d, ch :: rest, rb =>
    match t50_nginx_hex ch with
    | some (e, true) =>
      if d * 16 + e == 37 || d * 16 + e == 35 then
        t50_nginx_go merge (t50_nginx_Ph.plain t50_nginx_St.usual) rest ((d * 16 + e) :: rb)
      else if d * 16 + e == 0 then none
      else t50_nginx_after (t50_nginx_stepc merge s (d * 16 + e) rb)
        (fun ph rb' => t50_nginx_go merge ph rest rb')
    | some (e, false) =>
      if d * 16 + e == 63 then
        t50_nginx_go merge (t50_nginx_Ph.plain t50_nginx_St.usual) rest (63 :: rb)
      else t50_nginx_after (t50_nginx_stepc merge s (d * 16 + e) rb)
        (fun ph rb' => t50_nginx_go merge ph rest rb')
    | none => none

-- footing: F1
def t50_nginx_parse (merge : Bool) (uri : List Nat) : Option (List Nat) :=
  t50_nginx_go merge (t50_nginx_Ph.plain t50_nginx_St.usual) uri []

-- Access module

/-- An allow/deny rule: addr, mask (IPv4 as Nat), deny. -/
structure t50_nginx_Rule where
  addr : Nat
  mask : Nat
  deny : Bool
  deriving DecidableEq, Repr

-- footing: F3
/-- ngx_http_access_inet: the first rule with (addr & mask) == rule.addr
decides (403 for deny, 0 NGX_OK for allow); none matching is 1 (DECLINED). -/
def t50_nginx_access : List t50_nginx_Rule → Nat → Nat
  | [], _ => 1
  | r :: rs, a => if (a &&& r.mask) == r.addr then (if r.deny then 403 else 0) else t50_nginx_access rs a

-- footing: F4
/-- ngx_http_core_access_phase over the access handlers' return codes and
then ngx_http_core_post_access_phase. any = (satisfy any); acode is
r->access_code. Result 0: the request goes on to content; otherwise the
status it is finalized with. -/
def t50_nginx_phase (any : Bool) : List Nat → Nat → Nat
  | [], acode => acode
  | rc :: rest, acode =>
    if rc == 1 then t50_nginx_phase any rest acode
    else if !any then (if rc == 0 then t50_nginx_phase any rest acode else rc)
    else if rc == 0 then 0
    else if rc == 403 || rc == 401 then
      t50_nginx_phase any rest (if acode != 401 then rc else acode)
    else rc

-- limit_req

/-- A limit_req node: excess (in 1/1000 requests) and last (ms). -/
structure t50_nginx_Node where
  excess : Nat
  last : Nat
  deriving DecidableEq, Repr

-- footing: F5
/-- ngx_http_limit_req_lookup with account set, for one key: a new node is
created with excess 0; otherwise excess - rate * ms / 1000 + 1000 (at
least 0) against burst, last moved only when ms is non-zero. Clock steps
backwards are abstracted to ms = 0. Returns (accepted, node). -/
def t50_nginx_lookup (rate burst : Nat) (n : Option t50_nginx_Node) (now : Nat) :
    Bool × Option t50_nginx_Node :=
  match n with
  | none => (true, some ⟨0, now⟩)
  | some nd =>
    let ms := now - nd.last
    let e := nd.excess + 1000 - rate * ms / 1000
    if e > burst then (false, some nd)
    else (true, some ⟨e, if ms != 0 then now else nd.last⟩)

-- footing: F5
def t50_nginx_limit (rate burst : Nat) : Option t50_nginx_Node → List Nat → List Bool × Option t50_nginx_Node
  | n, [] => ([], n)
  | n, t :: ts =>
    let r := t50_nginx_lookup rate burst n t
    let rest := t50_nginx_limit rate burst r.2 ts
    (r.1 :: rest.1, rest.2)

-- Specification helpers.

/-- pat occurs in xs at some position. -/
def t50_nginx_occurs (pat xs : List Nat) : Bool :=
  (List.range (xs.length + 1)).any (fun i => (xs.drop i).take pat.length == pat)

/-- Times in non-decreasing order. -/
def t50_nginx_sorted : List Nat → Bool
  | a :: b :: rest => decide (a ≤ b) && t50_nginx_sorted (b :: rest)
  | _ => true

namespace Result1

theorem t50_nginx_access_deny_all_closes : ∀ (rules : List t50_nginx_Rule) (a : Nat), t50_nginx_access (rules ++ [⟨0, 0, true⟩]) a ≠ 1 := by
  have bool_cases : ∀ b : Bool, b = false ∨ b = true := by
    intro b
    cases b
    · exact Or.inl rfl
    · exact Or.inr rfl
  intro rules
  induction rules with
  | nil =>
      intro a
      rw [List.nil_append]
      have hb : ((a &&& (0 : Nat)) == 0) = true := by
        rw [Nat.and_zero]
        rfl
      have ht : ((true : Bool) = true) := rfl
      have hacc : t50_nginx_access [⟨0, 0, true⟩] a = 403 := by
        unfold t50_nginx_access
        rw [ite_eq_left hb]
        exact ite_eq_left ht
      rw [hacc]
      exact of_decide_eq_true rfl
  | cons r rs ih =>
      intro a
      change (if ((a &&& r.mask) == r.addr) then (if r.deny then 403 else 0)
        else t50_nginx_access (rs ++ [⟨0, 0, true⟩]) a) ≠ 1
      have hb := bool_cases ((a &&& r.mask) == r.addr)
      cases hb with
      | inl hb =>
          have hn : ¬ (((a &&& r.mask) == r.addr) = true) := by
            intro h
            rw [hb] at h
            exact Bool.noConfusion h
          rw [ite_eq_right hn]
          exact ih a
      | inr hb =>
          rw [ite_eq_left hb]
          have hd := bool_cases r.deny
          cases hd with
          | inl hd =>
              have hn : ¬ (r.deny = true) := by
                intro h
                rw [hd] at h
                exact Bool.noConfusion h
              rw [ite_eq_right hn]
              exact of_decide_eq_true rfl
          | inr hd =>
              rw [ite_eq_left hd]
              exact of_decide_eq_true rfl

end Result1

namespace Result2

theorem t50_nginx_access_shadowed_rule : ∀ (pre post : List t50_nginx_Rule) (q : t50_nginx_Rule) (a : Nat), (∃ r ∈ pre, r.mask &&& q.mask = r.mask ∧ q.addr &&& r.mask = r.addr) → t50_nginx_access (pre ++ q :: post) a = t50_nginx_access (pre ++ post) a := by
  have shadow_match : ∀ {r q : t50_nginx_Rule},
      r.mask &&& q.mask = r.mask →
      q.addr &&& r.mask = r.addr →
      ∀ a : Nat, ((a &&& q.mask) == q.addr) = true →
        ((a &&& r.mask) == r.addr) = true := by
    intro r q hmask haddr a hq
    apply beq_iff_eq.mpr
    have hq' : a &&& q.mask = q.addr := beq_iff_eq.mp hq
    calc
      a &&& r.mask = a &&& (q.mask &&& r.mask) := by
        rw [Nat.and_comm q.mask r.mask, hmask]
      _ = (a &&& q.mask) &&& r.mask := (Nat.and_assoc _ _ _).symm
      _ = q.addr &&& r.mask := by rw [hq']
      _ = r.addr := haddr
  have access_insert_of_not_match : ∀ (l post : List t50_nginx_Rule) (q : t50_nginx_Rule) (a : Nat),
      ¬ ((a &&& q.mask) == q.addr) = true →
      t50_nginx_access (l ++ q :: post) a = t50_nginx_access (l ++ post) a := by
    intro l
    induction l with
    | nil =>
        intro post q a hq
        by_cases h : ((a &&& q.mask) == q.addr) = true
        · exact False.elim (hq h)
        · simp [t50_nginx_access, h]
    | cons r l ih =>
        intro post q a hq
        by_cases hr : ((a &&& r.mask) == r.addr) = true
        · simp [t50_nginx_access, hr]
        · simpa [t50_nginx_access, hr] using ih post q a hq
  intro pre
  induction pre with
  | nil =>
      intro _ _ _ h
      simp at h
  | cons r pre ih =>
      intro post q a h
      simp only [List.cons_append, t50_nginx_access]
      by_cases hr : ((a &&& r.mask) == r.addr) = true
      · simp [hr]
      · rcases h with ⟨r', hr'mem, hmask, haddr⟩
        have hrec : t50_nginx_access (pre ++ q :: post) a =
            t50_nginx_access (pre ++ post) a := by
          rcases List.mem_cons.mp hr'mem with hhead | htail
          · subst r'
            have hq : ¬ ((a &&& q.mask) == q.addr) = true :=
              fun hq => hr (shadow_match hmask haddr a hq)
            exact access_insert_of_not_match pre post q a hq
          · exact ih post q a ⟨r', htail, hmask, haddr⟩
        simpa [hr] using hrec

end Result2

namespace Result3

theorem t50_nginx_access_swap_same_kind : ∀ (pre post : List t50_nginx_Rule) (q1 q2 : t50_nginx_Rule) (a : Nat), q1.deny = q2.deny → t50_nginx_access (pre ++ q1 :: q2 :: post) a = t50_nginx_access (pre ++ q2 :: q1 :: post) a := by
  intro pre
  induction pre with
  | nil =>
      intro post q1 q2 a h
      simp only [List.nil_append, t50_nginx_access]
      by_cases h1 : ((a &&& q1.mask) == q1.addr) = true
      · by_cases h2 : ((a &&& q2.mask) == q2.addr) = true
        · simp [h1, h2, h]
        · simp [h1, h2]
      · by_cases h2 : ((a &&& q2.mask) == q2.addr) = true
        · simp [h1, h2]
        · simp [h1, h2]
  | cons r pre ih =>
      intro post q1 q2 a h
      simp only [List.cons_append, t50_nginx_access]
      by_cases hr : ((a &&& r.mask) == r.addr) = true
      · simp [hr]
      · simpa [hr] using ih post q1 q2 a h

end Result3

end LhNginxAccessOrderModel

namespace LhNginxAccessOrderModel.Check

abbrev Input := List t50_nginx_Rule × Bool

def closed (rules : List t50_nginx_Rule) : List t50_nginx_Rule := rules ++ [⟨0, 0, true⟩]

def compliant (i : Input) : Bool :=
  i.2 && i.1.all (fun r =>
    if r.deny then t50_nginx_access (closed i.1) r.addr == 403
    else decide (0xffffff00 ≤ r.mask))

theorem no_decline (i : Input) (ok : compliant i = true) (addr : Nat) :
    i.2 = true ∧ t50_nginx_access (closed i.1) addr ≠ 1 := by
  simp only [compliant, Bool.and_eq_true] at ok
  exact ⟨ok.1, Result1.t50_nginx_access_deny_all_closes i.1 addr⟩

end LhNginxAccessOrderModel.Check
