import grammar.PyJsonDecode

/-! The string step of M-PY-JSON's loads agreement: on every string body json.rs's reader accepts,
`scanstring_unicode` (`pstr`) returns the same code points and the same rest. -/

namespace Assure.PyJson

open Assure.K1Json

theorem hexV_toNat (c : Char) : hexV c.toNat = hexVal c := by
  simp only [hexV, hexVal, ← char_le_iff]
  rfl

theorem hex4_toNat (a b c d : Char) : hex4 a.toNat b.toNat c.toNat d.toNat = hexQuad a b c d := by
  simp only [hex4, hexQuad, hexV_toNat]

theorem ofNat_toNat_valid (n : Nat) (h : validCp n = true) : (Char.ofNat n).toNat = n := by
  simp only [validCp, decide_eq_true_eq] at h
  have hv : n.isValidChar := by unfold Nat.isValidChar; omega
  simp [Char.ofNat, Char.ofNatAux, hv, Char.toNat]

theorem toNat_ne {c d : Char} (h : ¬ c = d) : ¬ c.toNat = d.toNat := fun e => h (Char.toNat_inj.mp e)

/-- **`pstr_strBody`**: what json.rs's string reader accepts, `scanstring_unicode` reads to the same code points
and the same rest. -/
theorem pstr_strBody (acc l : List Char) (s : String) (r : List Char) (h : strBody acc l = .ok (s, r)) :
    pstr (acc.map Char.toNat) none (l.map Char.toNat) = .ok (pyText s, r.map Char.toNat) := by
  induction acc, l using strBody.induct generalizing s r
  case case1 acc => simp [strBody] at h
  case case2 acc r' =>
    unfold strBody at h
    simp only [ite_true, Except.ok.injEq, Prod.mk.injEq] at h
    obtain ⟨rfl, rfl⟩ := h
    simp [pstr_quote, flush, pyText]
  case case3 acc r' _ ih => simp [strBody] at h; rw [← ih s r h]; simp [pstr, flush]
  case case4 acc r' _ ih => simp [strBody] at h; rw [← ih s r h]; simp [pstr, flush]
  case case5 acc r' _ ih => simp [strBody] at h; rw [← ih s r h]; simp [pstr, flush]
  case case6 acc r' _ ih => simp [strBody] at h; rw [← ih s r h]; simp [pstr, flush]
  case case7 acc r' _ ih => simp [strBody] at h; rw [← ih s r h]; simp [pstr, flush]
  case case8 acc r' _ ih => simp [strBody] at h; rw [← ih s r h]; simp [pstr, flush]
  case case9 acc r' _ ih => simp [strBody] at h; rw [← ih s r h]; simp [pstr, flush]
  case case10 acc r' _ ih => simp [strBody] at h; rw [← ih s r h]; simp [pstr, flush]
  all_goals first
    | (unfold strBody at h; simp_all; done)
    | (unfold strBody at h; simp_all [validCp]; done)
    | skip
  case case13 acc a b c d lo hq hh e f g k r' lo2 hq2 hl cp hv _ ih =>
    unfold strBody at h
    simp only [hq, hh, hq2, hl, and_self, ite_true] at h
    simp only [cp] at hv ih
    simp only [hv, ite_true] at h
    have := ih s r h
    simp only [List.map_cons, ofNat_toNat_valid _ hv] at this
    simp [pstr, hex4_toNat, hq, hh, hq2, hl]
    exact this
  case case14 acc a b c d lo hq hh e f g k r' lo2 hq2 hl cp hv _ =>
    unfold strBody at h
    simp only [cp] at hv
    simp [hq, hh, hq2, hl, hv] at h
  case case15 acc a b c d lo hq hh e f g k r' lo2 hq2 hl _ =>
    unfold strBody at h
    simp [hq, hh, hq2, hl] at h
  case case18 acc a b c d r' lo hq hh hl _ =>
    unfold strBody at h
    simp [hq, hh, hl] at h
  case case19 acc a b c d r' lo hq hh hl hv _ ih =>
    unfold strBody at h
    simp only [hq, hh, hl, hv, ite_false, ite_true] at h
    have := ih s r h
    simp only [List.map_cons, ofNat_toNat_valid _ hv] at this
    simp [pstr, hex4_toNat, hq, hh]
    exact this
  case case20 acc a b c d r' lo hq hh hl hv _ =>
    unfold strBody at h
    simp [hq, hh, hl, hv] at h
  case case23 acc c r' h1 h2 h3 ih =>
    unfold strBody at h
    simp only [h1, h2, h3, ite_false] at h
    have := ih s r h
    simp only [List.map_cons] at this
    have n1 : ¬ c.toNat = 0x22 := toNat_ne h1
    have n2 : ¬ c.toNat = 0x5C := toNat_ne h2
    rw [List.map_cons, pstr.eq_def]
    simp only [n1, n2, h3, ite_false, flush]
    exact this

end Assure.PyJson
