/-
SPDX-License-Identifier: Apache-2.0
Symbolia, OpenPremise formal corpus. Source model top50/redis.
Dataset revision 9f7946fb979154433c375a062040ef366fdf737e. Source SHA-256
b6c6c031d593c97e82521a0523fcbe18685c557a1ef1221c359042f1a2b90383.
Adapted for the core module namespace and import policy. The executable
entry point, where present, is omitted. Proof selection and scope are
recorded with the corresponding differential in the premise ledger.
-/
namespace LhRedisAclKeysModel

-- Redis 7.4.2 ACL: selector rules, command and key permission, the
-- multi-selector decision, and password comparison.
--
-- A command is its id; subcommand containers, channel permissions, module
-- commands and the command_rules text are abstracted away. Key patterns are
-- matched by an arbitrary glob function gm (stringmatchlen), so every
-- statement holds for any matcher and none says which keys a pattern
-- admits: the set is about ACL rule bookkeeping and selector order, not
-- key-pattern meaning. First arguments (+cmd|arg) are compared by exact
-- equality where the server uses strcasecmp (src/acl.c:948 on adding,
-- src/acl.c:1698 in ACLSelectorCheckCmd). tiStrcmp on lists shorter than len compares only
-- the common prefix, which has no counterpart in the server; the rows that
-- use it carry length hypotheses. Key access is given directly as the
-- permission bits it needs: 1 = read (CMD_KEY_ACCESS), 2 = write
-- (CMD_KEY_INSERT / DELETE / UPDATE). Return codes: 0 ACL_OK,
-- 1 ACL_DENIED_CMD, 2 ACL_DENIED_KEY.

/-- One ACL rule as ACLSetSelector reads it. key f p is ~p (f = 3) or
%R~p, %W~p, %RW~p (f = 1, 2, 3; f = 0 is a malformed % rule). -/
inductive t50_redis_Op where
  | allkeys
  | resetkeys
  | allcommands
  | nocommands
  | key (f : Nat) (p : List Nat)
  | plus (id : Nat)
  | minus (id : Nat)
  | firstarg (id : Nat) (arg : List Nat)
  | cat (ids : List Nat) (allow : Bool)
  deriving DecidableEq, Repr

/-- An aclSelector: ALLCOMMANDS flag, allowed_commands bitmap, allowed
first arguments per command, ALLKEYS flag, key patterns (flags, pattern). -/
structure t50_redis_Sel where
  allcmds : Bool
  bits : Nat → Bool
  firstargs : Nat → List (List Nat)
  allkeys : Bool
  pats : List (Nat × List Nat)

/-- A fresh selector: no command, no key. -/
def t50_redis_newSel : t50_redis_Sel :=
  { allcmds := false, bits := fun _ => false, firstargs := fun _ => [], allkeys := false, pats := [] }

-- footing: F1
/-- ACLSetSelectorCommandBit: clearing a bit also clears ALLCOMMANDS. -/
def t50_redis_setBit (s : t50_redis_Sel) (id : Nat) (v : Bool) : t50_redis_Sel :=
  { s with bits := fun j => if j == id then v else s.bits j,
           allcmds := if v then s.allcmds else false }

-- footing: F1
/-- ACLChangeSelectorPerm: set the bit and reset the command's first args. -/
def t50_redis_changePerm (s : t50_redis_Sel) (id : Nat) (v : Bool) : t50_redis_Sel :=
  let s1 := t50_redis_setBit s id v
  { s1 with firstargs := fun j => if j == id then [] else s1.firstargs j }

-- footing: F1
/-- ACLSetSelectorCommandBitsForCategory over the category's commands. -/
def t50_redis_changeAll (s : t50_redis_Sel) (v : Bool) : List Nat → t50_redis_Sel
  | [] => s
  | id :: ids => t50_redis_changeAll (t50_redis_changePerm s id v) v ids

-- footing: F3
/-- ACLStringHasSpaces: isspace or NUL anywhere. -/
def t50_redis_hasSpaces (p : List Nat) : Bool :=
  p.any (fun c => c == 32 || (9 ≤ c && c ≤ 13) || c == 0)

-- footing: F2
/-- Add a key pattern, or OR its flags into the same pattern already there. -/
def t50_redis_addPat (f : Nat) (p : List Nat) : List (Nat × List Nat) → List (Nat × List Nat)
  | [] => [(f, p)]
  | q :: qs => if q.2 == p then (q.1 ||| f, q.2) :: qs else q :: t50_redis_addPat f p qs

-- footing: F2
/-- ACLAddAllowedFirstArg: append unless already listed. -/
def t50_redis_addFirstArg (s : t50_redis_Sel) (id : Nat) (a : List Nat) : t50_redis_Sel :=
  if (s.firstargs id).contains a then s
  else { s with firstargs := fun j => if j == id then s.firstargs id ++ [a] else s.firstargs j }

-- footing: F2
/-- ACLSetSelector: one rule; none is C_ERR. -/
def t50_redis_setSel (s : t50_redis_Sel) : t50_redis_Op → Option t50_redis_Sel
  | t50_redis_Op.allkeys => some { s with allkeys := true, pats := [] }
  | t50_redis_Op.resetkeys => some { s with allkeys := false, pats := [] }
  | t50_redis_Op.allcommands =>
    some { s with bits := fun _ => true, allcmds := true, firstargs := fun _ => [] }
  | t50_redis_Op.nocommands =>
    some { s with bits := fun _ => false, allcmds := false, firstargs := fun _ => [] }
  | t50_redis_Op.key f p =>
    if s.allkeys then none
    else if f == 0 then none
    else if t50_redis_hasSpaces p then none
    else some { s with pats := t50_redis_addPat f p s.pats, allkeys := false }
  | t50_redis_Op.plus id => some (t50_redis_changePerm s id true)
  | t50_redis_Op.minus id => some (t50_redis_changePerm s id false)
  | t50_redis_Op.firstarg id a => some (t50_redis_addFirstArg s id a)
  | t50_redis_Op.cat ids v => some (t50_redis_changeAll s v ids)

-- footing: F8
/-- ACL SETUSER applies the rules in order and keeps nothing on an error. -/
def t50_redis_apply (s : t50_redis_Sel) : List t50_redis_Op → Option t50_redis_Sel
  | [] => some s
  | o :: os =>
    match t50_redis_setSel s o with
    | none => none
    | some s1 => t50_redis_apply s1 os

-- footing: F4
/-- ACLSelectorCheckKey: ALLKEYS, else the first pattern whose flags cover
the needed ones and whose glob matches. -/
def t50_redis_checkKey (gm : List Nat → List Nat → Bool) (s : t50_redis_Sel) (k : List Nat)
    (need : Nat) : Nat :=
  if s.allkeys then 0
  else
    match s.pats.find? (fun q => (q.1 &&& need) == need && gm q.2 k) with
    | some _ => 0
    | none => 2

-- footing: F4
/-- The key loop of ACLSelectorCheckCmd: the first denied key stops it and
reports its argv position. Keys are (position, name, needed bits). -/
def t50_redis_checkKeys (gm : List Nat → List Nat → Bool) (s : t50_redis_Sel) :
    List (Nat × List Nat × Nat) → Nat × Option Nat
  | [] => (0, none)
  | k :: ks =>
    if t50_redis_checkKey gm s k.2.1 k.2.2 != 0 then (2, some k.1)
    else t50_redis_checkKeys gm s ks

/-- A command: id and CMD_NO_AUTH. -/
structure t50_redis_Cmd where
  id : Nat
  noauth : Bool
  deriving DecidableEq, Repr

-- footing: F4
/-- ACLSelectorCheckCmd: command bit or allowed first argument (fa is
argv[1], none when argc < 2), then the keys. -/
def t50_redis_checkCmd (gm : List Nat → List Nat → Bool) (s : t50_redis_Sel) (c : t50_redis_Cmd)
    (fa : Option (List Nat)) (keys : List (Nat × List Nat × Nat)) : Nat × Option Nat :=
  if !s.allcmds && !c.noauth && !s.bits c.id &&
      !(match fa with
        | none => false
        | some a => (s.firstargs c.id).contains a) then (1, none)
  else if s.allkeys then (0, none)
  else t50_redis_checkKeys gm s keys

-- footing: F5
/-- The selector loop of ACLCheckAllUserCommandPerm: the first selector
that allows wins; otherwise the largest error, ties broken by the larger
key position. loc is local_idxptr, which a selector failing on the command
does not overwrite. Returns (code, idx). -/
def t50_redis_checkAllGo (gm : List Nat → List Nat → Bool) (c : t50_redis_Cmd)
    (fa : Option (List Nat)) (keys : List (Nat × List Nat × Nat)) :
    List t50_redis_Sel → Nat → Nat → Nat → Nat × Nat
  | [], rel, _, last => (rel, last)
  | s :: ss, rel, loc, last =>
    let r := t50_redis_checkCmd gm s c fa keys
    let loc' := r.2.getD loc
    if r.1 == 0 then (0, last)
    else if r.1 > rel || (r.1 == rel && loc' > last) then
      t50_redis_checkAllGo gm c fa keys ss r.1 loc' loc'
    else t50_redis_checkAllGo gm c fa keys ss rel loc' last

-- footing: F5
def t50_redis_checkAll (gm : List Nat → List Nat → Bool) (sels : List t50_redis_Sel)
    (c : t50_redis_Cmd) (fa : Option (List Nat)) (keys : List (Nat × List Nat × Nat)) : Nat × Nat :=
  t50_redis_checkAllGo gm c fa keys sels 1 0 0

-- footing: F6
/-- time_independent_strcmp(a, b, len): OR of the XORs of the first len
characters; zero when they agree. -/
def t50_redis_tiStrcmp : List Nat → List Nat → Nat → Nat
  | a :: as, b :: bs, n + 1 => (a ^^^ b) ||| t50_redis_tiStrcmp as bs n
  | _, _, _ => 0

/-- The user flags and stored password hashes. -/
structure t50_redis_User where
  disabled : Bool
  nopass : Bool
  passwords : List (List Nat)
  deriving DecidableEq, Repr

-- footing: F7
/-- ACLCheckUserCredentials after hashing: disabled refuses, nopass
accepts, else some stored hash equal on HASH_PASSWORD_LEN = 64 characters. -/
def t50_redis_checkCreds (u : t50_redis_User) (hashed : List Nat) : Bool :=
  if u.disabled then false
  else if u.nopass then true
  else u.passwords.any (fun p => t50_redis_tiStrcmp hashed p 64 == 0)

-- Specification helpers.

/-- The effective command permission of a selector (bit or ALLCOMMANDS). -/
def t50_redis_cmdAllowed (s : t50_redis_Sel) (id : Nat) : Bool :=
  s.allcmds || s.bits id

/-- The command permission the last rule touching id leaves, if any. -/
def t50_redis_lastTouch : List t50_redis_Op → Nat → Option Bool
  | [], _ => none
  | o :: os, id =>
    match t50_redis_lastTouch os id with
    | some v => some v
    | none =>
      match o with
      | t50_redis_Op.allcommands => some true
      | t50_redis_Op.nocommands => some false
      | t50_redis_Op.plus j => if j == id then some true else none
      | t50_redis_Op.minus j => if j == id then some false else none
      | t50_redis_Op.cat ids v => if ids.contains id then some v else none
      | _ => none

/-- The rule mentions command id at all. -/
def t50_redis_touches (id : Nat) : t50_redis_Op → Bool
  | t50_redis_Op.allcommands => true
  | t50_redis_Op.plus j => j == id
  | t50_redis_Op.minus j => j == id
  | t50_redis_Op.firstarg j _ => j == id
  | t50_redis_Op.cat ids _ => ids.contains id
  | _ => false

/-- The rule can grant write access to keys. -/
def t50_redis_grantsWrite : t50_redis_Op → Bool
  | t50_redis_Op.allkeys => true
  | t50_redis_Op.key f _ => (f &&& 2) != 0
  | _ => false

namespace Result1

theorem t50_redis_allkeys_clears_patterns : ∀ (rules : List t50_redis_Op), (t50_redis_apply t50_redis_newSel rules).all (fun s => !s.allkeys || s.pats.isEmpty) = true := by
  have hca : ∀ (ids : List Nat) (s : t50_redis_Sel) (v : Bool), (t50_redis_changeAll s v ids).allkeys = s.allkeys ∧ (t50_redis_changeAll s v ids).pats = s.pats := by
    intro ids
    induction ids with
    | nil => intro s v; exact ⟨rfl, rfl⟩
    | cons id ids ih => intro s v; exact ih _ v
  have hstep : ∀ (s : t50_redis_Sel) (o : t50_redis_Op), (!s.allkeys || s.pats.isEmpty) = true → (t50_redis_setSel s o).all (fun s1 => !s1.allkeys || s1.pats.isEmpty) = true := by
    intro s o h
    cases o with
    | allkeys => rfl
    | resetkeys => rfl
    | allcommands => exact h
    | nocommands => exact h
    | key f p =>
      simp only [t50_redis_setSel]
      split <;> (try split) <;> (try split) <;> simp
    | plus id => exact h
    | minus id => exact h
    | firstarg id a =>
      simp only [t50_redis_setSel, t50_redis_addFirstArg]
      split <;> exact h
    | cat ids v =>
      simp only [t50_redis_setSel, Option.all, (hca ids s v).1, (hca ids s v).2]
      exact h
  have hgen : ∀ (rules : List t50_redis_Op) (s : t50_redis_Sel), (!s.allkeys || s.pats.isEmpty) = true → (t50_redis_apply s rules).all (fun s1 => !s1.allkeys || s1.pats.isEmpty) = true := by
    intro rules
    induction rules with
    | nil => intro s h; exact h
    | cons o os ih =>
      intro s h
      have h1 := hstep s o h
      simp only [t50_redis_apply]
      cases hs : t50_redis_setSel s o with
      | none => rfl
      | some s1 =>
        rw [hs] at h1
        exact ih s1 h1
  intro rules
  exact hgen rules t50_redis_newSel rfl

end Result1

namespace Result2

theorem t50_redis_first_refused_key_reported : ∀ (gm : List Nat → List Nat → Bool) (s : t50_redis_Sel) (keys : List (Nat × List Nat × Nat)) (n : Nat) (k : Nat × List Nat × Nat), keys[n]? = some k → (keys.take n).all (fun x => t50_redis_checkKey gm s x.2.1 x.2.2 == 0) = true → t50_redis_checkKey gm s k.2.1 k.2.2 ≠ 0 → t50_redis_checkKeys gm s keys = (2, some k.1) := by
  intro gm s keys
  induction keys with
  | nil =>
      intro n k hidx
      simp at hidx
  | cons a ks ih =>
      intro n k hidx htake hbad
      cases n with
      | zero =>
          simp only [List.getElem?_cons_zero, Option.some.injEq] at hidx
          subst k
          have hcond : (t50_redis_checkKey gm s a.2.1 a.2.2 != 0) = true := by
            simpa using hbad
          simp [t50_redis_checkKeys, hcond]
      | succ n =>
          simp only [List.getElem?_cons_succ] at hidx
          have htake' := htake
          simp only [List.take_succ_cons, List.all_cons, Bool.and_eq_true] at htake'
          obtain ⟨ha, hrest⟩ := htake'
          have ha0 : t50_redis_checkKey gm s a.2.1 a.2.2 = 0 := by
            simpa using ha
          have hrec := ih n k hidx hrest hbad
          have hcond : (t50_redis_checkKey gm s a.2.1 a.2.2 != 0) = false := by
            simp [ha0]
          simpa [t50_redis_checkKeys, hcond] using hrec

end Result2

namespace Result3

theorem t50_redis_key_rule_appended_keeps_access : ∀ (gm : List Nat → List Nat → Bool) (rules : List t50_redis_Op) (k : List Nat) (need f : Nat) (p : List Nat), (t50_redis_apply t50_redis_newSel rules).all (fun s => t50_redis_checkKey gm s k need == 0) = true → (t50_redis_apply t50_redis_newSel (rules ++ [t50_redis_Op.key f p])).all (fun s => t50_redis_checkKey gm s k need == 0) = true := by
  have bool_eq_false : ∀ (b : Bool), ¬ b = true → b = false := by
    intro b h
    cases b with
    | false => rfl
    | true => simp at h
  have option_cases : ∀ (o : Option t50_redis_Sel), o = none ∨ ∃ s, o = some s := by
    intro o
    cases o with
    | none => exact Or.inl rfl
    | some s => exact Or.inr ⟨s, rfl⟩
  have apply_app : ∀ (s : t50_redis_Sel) (l1 l2 : List t50_redis_Op),
      t50_redis_apply s (l1 ++ l2) =
        (t50_redis_apply s l1).bind (fun s' => t50_redis_apply s' l2) := by
    intro s l1
    induction l1 generalizing s with
    | nil =>
      intro l2
      rfl
    | cons o os ih =>
      intro l2
      simp only [List.cons_append, t50_redis_apply]
      generalize hr : t50_redis_setSel s o = r
      cases r with
      | none => rfl
      | some s1 => exact ih s1 l2
  have all_bind : ∀ (P : t50_redis_Sel → Bool) (o : Option t50_redis_Sel)
      (g : t50_redis_Sel → Option t50_redis_Sel),
      o.all P = true →
      (∀ s, P s = true → (g s).all P = true) →
      (o.bind g).all P = true := by
    intro P o g h hg
    cases o with
    | none => rfl
    | some s =>
      change P s = true at h
      change (g s).all P = true
      exact hg s h
  have hcov : ∀ (a b n : Nat), a &&& n = n → (a ||| b) &&& n = n := by
    intro a b n h
    apply Nat.eq_of_testBit_eq
    intro i
    have hi := congrArg (fun x => Nat.testBit x i) h
    simp only [Nat.testBit_and, Nat.testBit_or] at hi ⊢
    cases hta : Nat.testBit a i <;>
      cases htn : Nat.testBit n i <;>
      cases htb : Nat.testBit b i <;>
      simp_all
  have find_some : ∀ (l : List (Nat × List Nat)) (Q : (Nat × List Nat) → Bool),
      (∃ q ∈ l, Q q = true) → ∃ q, l.find? Q = some q := by
    intro l Q h
    induction l with
    | nil =>
      obtain ⟨q, hq, hQ⟩ := h
      simp at hq
    | cons a as ih =>
      obtain ⟨q, hq, hQ⟩ := h
      by_cases hQa : Q a = true
      · exact ⟨a, by simp [List.find?, hQa]⟩
      · have hQa' : Q a = false := bool_eq_false (Q a) hQa
        have hex : ∃ q ∈ as, Q q = true := by
          rcases List.mem_cons.mp hq with rfl | hmem
          · rw [hQa'] at hQ
            simp at hQ
          · exact ⟨q, hmem, hQ⟩
        obtain ⟨q', hq'⟩ := ih hex
        exact ⟨q', by simp [List.find?, hQa', hq']⟩
  have find_match_zero : ∀ (l : List (Nat × List Nat)) (Q : (Nat × List Nat) → Bool),
      (match l.find? Q with
       | some _ => 0
       | none => 2) = 0 →
      ∃ q ∈ l, Q q = true := by
    intro l Q h
    induction l with
    | nil =>
      simp [List.find?] at h
    | cons a as ih =>
      by_cases hQa : Q a = true
      · exact ⟨a, by simp, hQa⟩
      · have hQa' : Q a = false := bool_eq_false (Q a) hQa
        have h' : (match as.find? Q with
                   | some _ => 0
                   | none => 2) = 0 := by
          simpa [List.find?, hQa'] using h
        obtain ⟨q, hq, hQ⟩ := ih h'
        exact ⟨q, by simp [hq], hQ⟩
  have setSel_key_inv : ∀ (s : t50_redis_Sel) (f : Nat) (p : List Nat) (s1 : t50_redis_Sel),
      t50_redis_setSel s (t50_redis_Op.key f p) = some s1 →
      s.allkeys = false ∧ s1.allkeys = false ∧ s1.pats = t50_redis_addPat f p s.pats := by
    intro s f p s1 hs
    by_cases ha : s.allkeys = true
    · simp [t50_redis_setSel, ha] at hs
    · have ha' : s.allkeys = false := bool_eq_false s.allkeys ha
      by_cases hf : (f == 0) = true
      · simp [t50_redis_setSel, ha', hf] at hs
      · have hf' : (f == 0) = false := bool_eq_false (f == 0) hf
        by_cases hp : t50_redis_hasSpaces p = true
        · simp [t50_redis_setSel, ha', hf', hp] at hs
        · have hp' : t50_redis_hasSpaces p = false := bool_eq_false _ hp
          simp [t50_redis_setSel, ha', hf', hp'] at hs
          cases hs
          exact ⟨ha', rfl, rfl⟩
  intro gm rules k need f p h
  have hmono : ∀ (fl : Nat) (pat : List Nat),
      ((fl &&& need) == need && gm pat k) = true →
      (((fl ||| f) &&& need) == need && gm pat k) = true := by
    intro fl pat hQ
    have hQ' : (fl &&& need) = need ∧ gm pat k = true := by
      simpa only [Bool.and_eq_true, beq_iff_eq] using hQ
    have hc : (fl ||| f) &&& need = need := hcov fl f need hQ'.1
    simp only [Bool.and_eq_true, beq_iff_eq]
    exact ⟨hc, hQ'.2⟩
  have checkKey_find : ∀ (s : t50_redis_Sel),
      s.allkeys = false →
      t50_redis_checkKey gm s k need = 0 →
      ∃ q ∈ s.pats, ((q.1 &&& need) == need && gm q.2 k) = true := by
    intro s ha hck
    simp [t50_redis_checkKey, ha] at hck
    exact find_match_zero s.pats (fun q => (q.1 &&& need) == need && gm q.2 k) hck
  have addPat_exists : ∀ (l : List (Nat × List Nat)) (q : Nat × List Nat),
      q ∈ l →
      ((q.1 &&& need) == need && gm q.2 k) = true →
      ∃ q' ∈ t50_redis_addPat f p l, ((q'.1 &&& need) == need && gm q'.2 k) = true := by
    intro l
    induction l with
    | nil =>
      intro q hq
      simp at hq
    | cons a as ih =>
      intro q hq hQ
      by_cases hcond : (a.2 == p) = true
      · simp only [t50_redis_addPat, hcond]
        change ∃ q' ∈ (a.1 ||| f, a.2) :: as,
          ((q'.1 &&& need) == need && gm q'.2 k) = true
        rcases List.mem_cons.mp hq with hqa | hmem
        · rw [hqa] at hQ
          exact ⟨(a.1 ||| f, a.2), by simp, hmono a.1 a.2 hQ⟩
        · exact ⟨q, by simp [hmem], hQ⟩
      · have hcond' : (a.2 == p) = false := bool_eq_false _ hcond
        simp only [t50_redis_addPat, hcond']
        change ∃ q' ∈ a :: t50_redis_addPat f p as,
          ((q'.1 &&& need) == need && gm q'.2 k) = true
        rcases List.mem_cons.mp hq with hqa | hmem
        · rw [hqa] at hQ
          exact ⟨a, by simp, hQ⟩
        · obtain ⟨q', hmem', hQ'⟩ := ih q hmem hQ
          exact ⟨q', by simp [hmem'], hQ'⟩
  rw [apply_app]
  refine all_bind (fun s => t50_redis_checkKey gm s k need == 0)
    (t50_redis_apply t50_redis_newSel rules)
    (fun s' => t50_redis_apply s' [t50_redis_Op.key f p]) h ?_
  intro s hs
  rcases option_cases (t50_redis_setSel s (t50_redis_Op.key f p)) with hsk | ⟨s1, hsk⟩
  · have ha : t50_redis_apply s [t50_redis_Op.key f p] = none := by
      simp [t50_redis_apply, hsk]
    rw [ha]
    rfl
  · have ha : t50_redis_apply s [t50_redis_Op.key f p] = some s1 := by
      simp [t50_redis_apply, hsk]
    rw [ha]
    change (t50_redis_checkKey gm s1 k need == 0) = true
    obtain ⟨ha0, ha1, hpats⟩ := setSel_key_inv s f p s1 hsk
    have h0 : t50_redis_checkKey gm s k need = 0 := (beq_iff_eq).mp hs
    obtain ⟨q, hqmem, hQq⟩ := checkKey_find s ha0 h0
    obtain ⟨q', hq'mem, hQq'⟩ := addPat_exists s.pats q hqmem hQq
    obtain ⟨q'', hq''⟩ := find_some (t50_redis_addPat f p s.pats)
      (fun q => (q.1 &&& need) == need && gm q.2 k) ⟨q', hq'mem, hQq'⟩
    have hck1 : t50_redis_checkKey gm s1 k need = 0 := by
      simp [t50_redis_checkKey, ha1, hpats, hq'']
    exact (beq_iff_eq).mpr hck1

end Result3

namespace Result4

theorem t50_redis_resetkeys_revokes : ∀ (gm : List Nat → List Nat → Bool) (rules : List t50_redis_Op) (k : List Nat) (need : Nat), (t50_redis_apply t50_redis_newSel (rules ++ [t50_redis_Op.resetkeys])).all (fun s => t50_redis_checkKey gm s k need == 2) = true := by
  intro gm rules k need
  have aux : ∀ (s : t50_redis_Sel) (rs : List t50_redis_Op),
      (t50_redis_apply s (rs ++ [t50_redis_Op.resetkeys])).all
        (fun s' => t50_redis_checkKey gm s' k need == 2) = true := by
    intro s rs
    induction rs generalizing s with
    | nil => rfl
    | cons r rs ih =>
      simp only [List.cons_append, t50_redis_apply]
      cases h : t50_redis_setSel s r with
      | none => rfl
      | some s' => exact ih s'
  exact aux t50_redis_newSel rules

end Result4

end LhRedisAclKeysModel

namespace LhRedisAclKeysModel.Check

abbrev Input := List t50_redis_Op

def compliant (input : Input) : Bool :=
  match t50_redis_apply t50_redis_newSel input with
  | none => false
  | some s => !s.allkeys && !s.pats.isEmpty && s.pats.all (fun p => p.1 == 1)

theorem resetting_blocks_reads (ops : Input) (gm : List Nat → List Nat → Bool)
    (key : List Nat) (s : t50_redis_Sel)
    (ok : t50_redis_apply t50_redis_newSel (ops ++ [.resetkeys]) = some s) :
    t50_redis_checkKey gm s key 1 = 2 := by
  have reset := Result4.t50_redis_resetkeys_revokes gm ops key 1
  rw [ok] at reset
  simpa using reset

end LhRedisAclKeysModel.Check
