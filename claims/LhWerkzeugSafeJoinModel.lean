/-
SPDX-License-Identifier: Apache-2.0
Symbolia, OpenPremise formal corpus. Source model top50/werkzeug.
Dataset revision 9f7946fb979154433c375a062040ef366fdf737e. Source SHA-256
c88f4b342f749e4a2545fbc3ff912e4efdfbf79ac1e59f4f75b5cea0f4099356.
Adapted for the core module namespace and import policy. The executable
entry point, where present, is omitted. Proof selection and scope are
recorded with the corresponding differential in the premise ledger.
-/
namespace LhWerkzeugSafeJoinModel

-- Werkzeug 3.1.3 (pinned commit 6389612f): three security helpers.
--   * security.safe_join over posixpath.normpath: each untrusted filename
--     is normalised and rejected when absolute or climbing above its start
--     ('..' or '../...'); the parts are joined under the directory.
--   * security.generate_password_hash / check_password_hash: the stored
--     form method$salt$hash and its split("$", 2) on checking.
--   * middleware.proxy_fix.ProxyFix: _get_real_value picks the value
--     `trusted` places from the right of a list header; X-Forwarded-Host is
--     split into name and port at the last colon unless it ends with ']'.
-- Path components, characters and header values are numbers ('$' is 36,
-- ':' is 58, ']' is 93). posixpath.normpath is the standard library's and
-- is transcribed here as a premise, from knowledge of the routine and not
-- from a pinned source; the key derivation is an abstract
-- function; hmac.compare_digest is equality.

/-- One component of a '/'-separated path: '' (from '//'), '.', '..', or
a name. -/
inductive t50_werkzeug_Tok where
  | empty
  | dot
  | up
  | name (n : Nat)
  deriving DecidableEq, Repr

def t50_werkzeug_Tok.isName : t50_werkzeug_Tok → Bool
  | t50_werkzeug_Tok.name _ => true
  | _ => false

/-- One step of posixpath.normpath's loop over comps, new_comps kept
newest first: skip '' and '.'; keep '..' at a relative start or after
'..'; otherwise '..' pops (and is dropped at an absolute root). -/
def t50_werkzeug_normStep (abs : Bool) : List t50_werkzeug_Tok → t50_werkzeug_Tok → List t50_werkzeug_Tok
  | acc, t50_werkzeug_Tok.empty => acc
  | acc, t50_werkzeug_Tok.dot => acc
  | acc, t50_werkzeug_Tok.name n => t50_werkzeug_Tok.name n :: acc
  | [], t50_werkzeug_Tok.up => if abs then [] else [t50_werkzeug_Tok.up]
  | t50_werkzeug_Tok.up :: rest, t50_werkzeug_Tok.up => t50_werkzeug_Tok.up :: t50_werkzeug_Tok.up :: rest
  | _ :: rest, t50_werkzeug_Tok.up => rest

/-- posixpath.normpath's components (the leading '/' is the abs flag; an
empty result stands for '.'). -/
def t50_werkzeug_norm (abs : Bool) (ts : List t50_werkzeug_Tok) : List t50_werkzeug_Tok :=
  (ts.foldl (t50_werkzeug_normStep abs) []).reverse

-- footing: F1
/-- The check safe_join makes on one filename (abs flag, components):
'' is kept as is; otherwise normalise and reject an absolute result, '..'
and '../...'. The alternative-separator test is empty on POSIX. -/
def t50_werkzeug_part (f : Bool × List t50_werkzeug_Tok) : Option (List t50_werkzeug_Tok) :=
  if !f.1 && f.2.isEmpty then some []
  else if f.1 then none
  else
    let n := t50_werkzeug_norm false f.2
    if n.head? = some t50_werkzeug_Tok.up then none else some n

-- footing: F1
/-- The loop over pathnames, returning None at the first rejected one. -/
def t50_werkzeug_joinLoop : List t50_werkzeug_Tok → List (Bool × List t50_werkzeug_Tok) → Option (List t50_werkzeug_Tok)
  | acc, [] => some acc
  | acc, f :: fs =>
    match t50_werkzeug_part f with
    | none => none
    | some n => t50_werkzeug_joinLoop (acc ++ n) fs

-- footing: F1
/-- safe_join(directory, *pathnames); an empty directory becomes '.'. -/
def t50_werkzeug_safeJoin (dir : List t50_werkzeug_Tok) (fs : List (Bool × List t50_werkzeug_Tok)) : Option (List t50_werkzeug_Tok) :=
  t50_werkzeug_joinLoop (if dir.isEmpty then [t50_werkzeug_Tok.dot] else dir) fs

/-- Read the components left to right with a depth counter: a name goes
down one level, '..' up one; false if it ever climbs above the start. -/
def t50_werkzeug_bal : List t50_werkzeug_Tok → Nat → Bool
  | [], _ => true
  | t50_werkzeug_Tok.name _ :: ts, d => t50_werkzeug_bal ts (d + 1)
  | t50_werkzeug_Tok.up :: ts, d => if d = 0 then false else t50_werkzeug_bal ts (d - 1)
  | _ :: ts, d => t50_werkzeug_bal ts d

-- ------------------------------------------------------------ passwords

/-- str.split("$", 2): exactly three fields, or none (ValueError). -/
def t50_werkzeug_cut (c : Nat) : List Nat → Option (List Nat × List Nat)
  | [] => none
  | x :: xs =>
    if x = c then some ([], xs)
    else match t50_werkzeug_cut c xs with
      | some r => some (x :: r.1, r.2)
      | none => none

def t50_werkzeug_split3 (w : List Nat) : Option (List Nat × List Nat × List Nat) :=
  match t50_werkzeug_cut 36 w with
  | none => none
  | some (m, rest) =>
    match t50_werkzeug_cut 36 rest with
    | none => none
    | some (s, h) => some (m, s, h)

-- footing: F2
/-- generate_password_hash with the salt already drawn:
f"{method}${salt}${h}". kdf method salt password is _hash_internal's hex
digest. -/
def t50_werkzeug_genHash (kdf : List Nat → List Nat → List Nat → List Nat) (m s p : List Nat) : List Nat :=
  m ++ 36 :: s ++ 36 :: kdf m s p

-- footing: F3
/-- check_password_hash: split("$", 2), False on ValueError, then
compare_digest of the recomputed digest with the stored one. -/
def t50_werkzeug_checkHash (kdf : List Nat → List Nat → List Nat → List Nat) (w p : List Nat) : Bool :=
  match t50_werkzeug_split3 w with
  | none => false
  | some (m, s, h) => kdf m s p == h

-- ------------------------------------------------------------ proxy fix

-- footing: F4
/-- _get_real_value: None unless trusted and value; values[-trusted] when
there are at least trusted values. -/
def t50_werkzeug_getReal (trusted : Nat) (vals : List Nat) : Option Nat :=
  if trusted = 0 || vals.isEmpty then none
  else if trusted ≤ vals.length then (vals.drop (vals.length - trusted)).head?
  else none

/-- x_host.rsplit(":", 1) on a value known to hold a colon. -/
def t50_werkzeug_rsplit (h : List Nat) : List Nat × List Nat :=
  match t50_werkzeug_cut 58 h.reverse with
  | some (port, name) => (name.reverse, port.reverse)
  | none => (h, [])

-- footing: F5
/-- ProxyFix.__call__ on X-Forwarded-Host x: SERVER_NAME and, when x holds
a colon and does not end with ']', SERVER_PORT. -/
def t50_werkzeug_hostSplit (x : List Nat) : List Nat × Option (List Nat) :=
  if x.contains 58 && x.getLast? != some 93 then
    ((t50_werkzeug_rsplit x).1, some (t50_werkzeug_rsplit x).2)
  else (x, none)

namespace Result1

theorem t50_werkzeug_absolute_part_rejects_all : ∀ (dir ts : List t50_werkzeug_Tok) (fs : List (Bool × List t50_werkzeug_Tok)), (true, ts) ∈ fs → t50_werkzeug_safeJoin dir fs = none := by
  intro dir ts fs hmem
  have key : ∀ (l : List (Bool × List t50_werkzeug_Tok)) (acc : List t50_werkzeug_Tok), (true, ts) ∈ l → t50_werkzeug_joinLoop acc l = none := by
    intro l
    induction l with
    | nil => intro acc h; simp at h
    | cons f fs ih =>
      intro acc h
      simp only [t50_werkzeug_joinLoop]
      rcases List.mem_cons.mp h with h | h
      · subst h
        simp [t50_werkzeug_part]
      · cases hp : t50_werkzeug_part f with
        | none => rfl
        | some n => exact ih (acc ++ n) h
  exact key fs _ hmem

end Result1

namespace Result2

theorem t50_werkzeug_join_stays_under_dir : ∀ (dir r : List t50_werkzeug_Tok) (fs : List (Bool × List t50_werkzeug_Tok)), dir ≠ [] → dir.all (fun t => t.isName) = true → t50_werkzeug_safeJoin dir fs = some r → t50_werkzeug_norm false r = r ∧ r.take dir.length = dir := by
  have names_nil : ∀ t : t50_werkzeug_Tok, t ∈ ([] : List t50_werkzeug_Tok) → t.isName = true := by
    intro t ht
    simp at ht
  have names_append : ∀ (a b : List t50_werkzeug_Tok),
      (∀ t ∈ a, t.isName = true) → (∀ t ∈ b, t.isName = true) →
      ∀ t ∈ a ++ b, t.isName = true := by
    intro a b ha hb t ht
    simp only [List.mem_append] at ht
    cases ht with
    | inl h => exact ha t h
    | inr h => exact hb t h
  have all_names : ∀ l : List t50_werkzeug_Tok,
      l.all (fun t => t.isName) = true → ∀ t ∈ l, t.isName = true := by
    intro l
    induction l with
    | nil =>
        intro _h t ht
        simp at ht
    | cons x xs ih =>
        intro h t ht
        simp only [List.all_cons, Bool.and_eq_true] at h
        rcases h with ⟨hx, hxs⟩
        simp only [List.mem_cons] at ht
        rcases ht with rfl | ht
        · exact hx
        · exact ih hxs t ht
  have fold_shape : ∀ (l acc : List t50_werkzeug_Tok),
      (∃ (a : List t50_werkzeug_Tok) (k : Nat),
        acc = a ++ List.replicate k t50_werkzeug_Tok.up ∧
        ∀ t ∈ a, t.isName = true) →
      ∃ (a : List t50_werkzeug_Tok) (k : Nat),
        l.foldl (t50_werkzeug_normStep false) acc =
          a ++ List.replicate k t50_werkzeug_Tok.up ∧
        ∀ t ∈ a, t.isName = true := by
    intro l
    induction l with
    | nil =>
        intro acc h
        simpa using h
    | cons x xs ih =>
        intro acc h
        simp only [List.foldl_cons]
        apply ih
        rcases h with ⟨a, k, rfl, ha⟩
        cases x with
        | empty => exact ⟨a, k, rfl, ha⟩
        | dot => exact ⟨a, k, rfl, ha⟩
        | name n =>
            refine ⟨t50_werkzeug_Tok.name n :: a, k, rfl, ?_⟩
            intro t ht
            simp only [List.mem_cons] at ht
            cases ht with
            | inl h =>
                cases h
                rfl
            | inr h => exact ha t h
        | up =>
            cases a with
            | nil =>
                cases k with
                | zero =>
                    refine ⟨[], 1, ?_, names_nil⟩
                    simp [t50_werkzeug_normStep]
                | succ k =>
                    refine ⟨[], Nat.succ (Nat.succ k), ?_, names_nil⟩
                    simp [t50_werkzeug_normStep, List.replicate_succ]
            | cons y a' =>
                have hy : y.isName = true := ha y (by simp)
                have ha' : ∀ t ∈ a', t.isName = true := by
                  intro t ht
                  exact ha t (by simp [ht])
                cases y with
                | empty => simp [t50_werkzeug_Tok.isName] at hy
                | dot => simp [t50_werkzeug_Tok.isName] at hy
                | up => simp [t50_werkzeug_Tok.isName] at hy
                | name n => exact ⟨a', k, rfl, ha'⟩
  have norm_shape : ∀ ts : List t50_werkzeug_Tok,
      ∃ (a : List t50_werkzeug_Tok) (k : Nat),
        t50_werkzeug_norm false ts = List.replicate k t50_werkzeug_Tok.up ++ a ∧
        ∀ t ∈ a, t.isName = true := by
    intro ts
    have h := fold_shape ts [] ⟨[], 0, rfl, names_nil⟩
    rcases h with ⟨a, k, hk, ha⟩
    refine ⟨a.reverse, k, ?_, ?_⟩
    · simp only [t50_werkzeug_norm, hk, List.reverse_append, List.reverse_replicate]
    · intro t ht
      exact ha t (by simpa only [List.mem_reverse] using ht)
  have accepted_names : ∀ ts : List t50_werkzeug_Tok,
      (t50_werkzeug_norm false ts).head? ≠ some t50_werkzeug_Tok.up →
      ∀ t ∈ t50_werkzeug_norm false ts, t.isName = true := by
    intro ts hh
    rcases norm_shape ts with ⟨a, k, hk, ha⟩
    have hk0 : k = 0 := by
      cases k with
      | zero => rfl
      | succ _ =>
          have hhead : (t50_werkzeug_norm false ts).head? = some t50_werkzeug_Tok.up := by
            rw [hk]
            simp [List.replicate_succ]
          exact False.elim (hh hhead)
    rw [hk, hk0]
    simpa using ha
  have reassoc_cons : ∀ (l : List t50_werkzeug_Tok) (x : t50_werkzeug_Tok)
      (r : List t50_werkzeug_Tok), l ++ (x :: r) = (l ++ [x]) ++ r := by
    intro l x r
    induction l with
    | nil => rfl
    | cons y ys ih =>
        change y :: (ys ++ (x :: r)) = y :: ((ys ++ [x]) ++ r)
        rw [ih]
  have fold_names : ∀ (l acc : List t50_werkzeug_Tok),
      (∀ t ∈ l, t.isName = true) →
      l.foldl (t50_werkzeug_normStep false) acc = l.reverse ++ acc := by
    intro l
    induction l with
    | nil =>
        intro acc _hl
        rfl
    | cons x xs ih =>
        intro acc hl
        have hx : x.isName = true := hl x (by simp)
        have hxs : ∀ t ∈ xs, t.isName = true := by
          intro t ht
          exact hl t (by simp [ht])
        cases x with
        | empty => simp [t50_werkzeug_Tok.isName] at hx
        | dot => simp [t50_werkzeug_Tok.isName] at hx
        | up => simp [t50_werkzeug_Tok.isName] at hx
        | name n =>
            calc
              (t50_werkzeug_Tok.name n :: xs).foldl
                    (t50_werkzeug_normStep false) acc =
                  xs.foldl (t50_werkzeug_normStep false)
                    (t50_werkzeug_Tok.name n :: acc) := rfl
              _ = xs.reverse ++ (t50_werkzeug_Tok.name n :: acc) :=
                  ih (t50_werkzeug_Tok.name n :: acc) hxs
              _ = (xs.reverse ++ [t50_werkzeug_Tok.name n]) ++ acc :=
                  reassoc_cons xs.reverse (t50_werkzeug_Tok.name n) acc
              _ = (t50_werkzeug_Tok.name n :: xs).reverse ++ acc := by
                  rw [List.reverse_cons]
  have norm_names : ∀ l : List t50_werkzeug_Tok,
      (∀ t ∈ l, t.isName = true) → t50_werkzeug_norm false l = l := by
    intro l hl
    unfold t50_werkzeug_norm
    rw [fold_names l [] hl]
    simp
  have join_inv : ∀ (fs : List (Bool × List t50_werkzeug_Tok)) (acc r : List t50_werkzeug_Tok),
      (∀ t ∈ acc, t.isName = true) →
      t50_werkzeug_joinLoop acc fs = some r →
      ∃ out : List t50_werkzeug_Tok, r = acc ++ out ∧ ∀ t ∈ out, t.isName = true := by
    intro fs
    induction fs with
    | nil =>
        intro acc r _hacc h
        simp only [t50_werkzeug_joinLoop] at h
        injection h with h'
        cases h'
        exact ⟨[], by simp, names_nil⟩
    | cons f fs ih =>
        intro acc r hacc h
        simp only [t50_werkzeug_joinLoop] at h
        cases hp : t50_werkzeug_part f with
        | none =>
            rw [hp] at h
            contradiction
        | some n =>
            rw [hp] at h
            have hn : ∀ t ∈ n, t.isName = true := by
              rcases f with ⟨b, ts⟩
              cases b with
              | false =>
                  cases he : ts.isEmpty with
                  | false =>
                      by_cases hh : (t50_werkzeug_norm false ts).head? = some t50_werkzeug_Tok.up
                      · simp [t50_werkzeug_part, he, hh] at hp
                      · simp [t50_werkzeug_part, he, hh] at hp
                        cases hp
                        exact accepted_names ts hh
                  | true =>
                      simp [t50_werkzeug_part, he] at hp
                      cases hp
                      exact names_nil
              | true =>
                  simp [t50_werkzeug_part] at hp
            have hacc' : ∀ t ∈ acc ++ n, t.isName = true := names_append acc n hacc hn
            rcases ih (acc ++ n) r hacc' h with ⟨out, hr, hout⟩
            refine ⟨n ++ out, ?_, ?_⟩
            · rw [hr, List.append_assoc]
            · exact names_append n out hn hout
  intro dir r fs hne hall hjoin
  have hdir : ∀ t ∈ dir, t.isName = true := all_names dir hall
  have hstart : (if dir.isEmpty then [t50_werkzeug_Tok.dot] else dir) = dir := by
    cases dir with
    | nil => exact (hne rfl).elim
    | cons _ _ => rfl
  have hj : t50_werkzeug_joinLoop dir fs = some r := by
    unfold t50_werkzeug_safeJoin at hjoin
    rw [hstart] at hjoin
    exact hjoin
  rcases join_inv fs dir r hdir hj with ⟨out, hr, hout⟩
  have hrn : ∀ t ∈ r, t.isName = true := by
    rw [hr]
    exact names_append dir out hdir hout
  constructor
  · exact norm_names r hrn
  · rw [hr]
    simp

end Result2

namespace Result3

theorem t50_werkzeug_part_accepts_iff_balanced : ∀ (ts : List t50_werkzeug_Tok), (t50_werkzeug_part (false, ts)).isSome = t50_werkzeug_bal ts 0 := by
  have key : ∀ (ts : List t50_werkzeug_Tok) (ns : List t50_werkzeug_Tok) (k : Nat),
      (∀ t ∈ ns, t.isName = true) →
      ∃ ns' k', (∀ t ∈ ns', t.isName = true) ∧
        List.foldl (t50_werkzeug_normStep false) (ns ++ List.replicate k t50_werkzeug_Tok.up) ts
          = ns' ++ List.replicate k' t50_werkzeug_Tok.up ∧
        k ≤ k' ∧
        (t50_werkzeug_bal ts ns.length = true ↔ k' = k) := by
    intro ts
    induction ts with
    | nil =>
        intro ns k hns
        refine ⟨ns, k, hns, rfl, Nat.le_refl k, ?_⟩
        simp [t50_werkzeug_bal]
    | cons t ts ih =>
        intro ns k hns
        cases t with
        | empty =>
            simpa only [List.foldl_cons, t50_werkzeug_normStep, t50_werkzeug_bal] using ih ns k hns
        | dot =>
            simpa only [List.foldl_cons, t50_werkzeug_normStep, t50_werkzeug_bal] using ih ns k hns
        | name n =>
            have hns' : ∀ x ∈ t50_werkzeug_Tok.name n :: ns, x.isName = true := by
              intro x hx
              rcases List.mem_cons.mp hx with rfl | hx
              · rfl
              · exact hns x hx
            simpa only [List.cons_append, List.length_cons, List.foldl_cons,
              t50_werkzeug_normStep, t50_werkzeug_bal] using
              ih (t50_werkzeug_Tok.name n :: ns) k hns'
        | up =>
            cases ns with
            | nil =>
                have hstep : t50_werkzeug_normStep false (List.replicate k t50_werkzeug_Tok.up)
                    t50_werkzeug_Tok.up = List.replicate (k + 1) t50_werkzeug_Tok.up := by
                  cases k with
                  | zero => rfl
                  | succ k => simp [List.replicate_succ, t50_werkzeug_normStep]
                obtain ⟨ns', k', hns', hfold, hle, _⟩ :=
                  ih ([] : List t50_werkzeug_Tok) (k + 1) (by simp)
                refine ⟨ns', k', hns', ?_, ?_, ?_⟩
                · simpa only [List.nil_append, List.foldl_cons, hstep] using hfold
                · omega
                · have hne : k' ≠ k := by omega
                  simp [t50_werkzeug_bal, hne]
            | cons a ns' =>
                have hns_a : a.isName = true := hns a (by simp)
                have hns_tail : ∀ x ∈ ns', x.isName = true := by
                  intro x hx
                  exact hns x (by simp [hx])
                obtain ⟨n, rfl⟩ : ∃ n, a = t50_werkzeug_Tok.name n := by
                  cases a with
                  | name n => exact ⟨n, rfl⟩
                  | empty => simp [t50_werkzeug_Tok.isName] at hns_a
                  | dot => simp [t50_werkzeug_Tok.isName] at hns_a
                  | up => simp [t50_werkzeug_Tok.isName] at hns_a
                obtain ⟨ns'', k', hns'', hfold, hle, hbal⟩ := ih ns' k hns_tail
                refine ⟨ns'', k', hns'', ?_, hle, ?_⟩
                · simpa only [List.cons_append, List.foldl_cons, t50_werkzeug_normStep] using hfold
                · have hb_eq : t50_werkzeug_bal (t50_werkzeug_Tok.up :: ts)
                      (t50_werkzeug_Tok.name n :: ns').length = t50_werkzeug_bal ts ns'.length := by
                    simp [t50_werkzeug_bal]
                  rw [hb_eq]
                  exact hbal
  intro ts
  cases ts with
  | nil => simp [t50_werkzeug_part, t50_werkzeug_bal]
  | cons t ts =>
      obtain ⟨ns', k', hns', hfold, _, hbal⟩ := key (t :: ts) [] 0 (by simp)
      have hbal' : t50_werkzeug_bal (t :: ts) 0 = true ↔ k' = 0 := by
        simpa only [List.length_nil] using hbal
      have hfold' : List.foldl (t50_werkzeug_normStep false) [] (t :: ts)
          = ns' ++ List.replicate k' t50_werkzeug_Tok.up := by
        simpa only [List.nil_append, List.replicate_zero] using hfold
      have hnorm : t50_werkzeug_norm false (t :: ts)
          = List.replicate k' t50_werkzeug_Tok.up ++ ns'.reverse := by
        unfold t50_werkzeug_norm
        rw [hfold', List.reverse_append, List.reverse_replicate]
      cases k' with
      | zero =>
          have hb : t50_werkzeug_bal (t :: ts) 0 = true := hbal'.mpr rfl
          have hhead : (t50_werkzeug_norm false (t :: ts)).head? ≠ some t50_werkzeug_Tok.up := by
            rw [hnorm]
            simp only [List.replicate_zero, List.nil_append]
            intro hc
            cases hrev : ns'.reverse with
            | nil => simp [hrev] at hc
            | cons a l =>
                have ha : a = t50_werkzeug_Tok.up := by
                  simpa [hrev] using hc
                have hain : a ∈ ns' := by
                  have h1 : a ∈ ns'.reverse := by
                    rw [hrev]
                    simp
                  exact List.mem_reverse.mp h1
                have hisname := hns' a hain
                rw [ha] at hisname
                simp [t50_werkzeug_Tok.isName] at hisname
          simp [t50_werkzeug_part, hhead, hb]
      | succ k'' =>
          have hhead : (t50_werkzeug_norm false (t :: ts)).head? = some t50_werkzeug_Tok.up := by
            rw [hnorm]
            simp [List.replicate_succ]
          have hb : t50_werkzeug_bal (t :: ts) 0 = false := by
            cases hv : t50_werkzeug_bal (t :: ts) 0 with
            | false => rfl
            | true =>
                have hz : Nat.succ k'' = 0 := hbal'.mp hv
                exact absurd hz (Nat.succ_ne_zero k'')
          simp [t50_werkzeug_part, hhead, hb]

end Result3

end LhWerkzeugSafeJoinModel

namespace LhWerkzeugSafeJoinModel.Check

abbrev Input := List t50_werkzeug_Tok × List (Bool × List t50_werkzeug_Tok)

def compliant (i : Input) : Bool := (t50_werkzeug_safeJoin i.1 i.2).isSome

theorem directory_retained (i : Input) (ok : compliant i = true)
    (ne : i.1 ≠ []) (clean : i.1.all t50_werkzeug_Tok.isName = true) :
    ∃ out, t50_werkzeug_safeJoin i.1 i.2 = some out ∧ out.take i.1.length = i.1 := by
  unfold compliant at ok
  cases h : t50_werkzeug_safeJoin i.1 i.2 with
  | none => simp [h] at ok
  | some out =>
    exact ⟨out, rfl, (Result2.t50_werkzeug_join_stays_under_dir i.1 out i.2 ne clean h).2⟩

end LhWerkzeugSafeJoinModel.Check
