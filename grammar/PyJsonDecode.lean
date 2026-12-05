import grammar.PyJsonLoads

/-! The bytes-to-text step of M-PY-JSON's loads: on well-formed UTF-8, the `utf-8` codec with `surrogatepass`
(`decodeSP`) decodes to the code points `String.fromUTF8?` (json.rs's `from_utf8`, M-UTF8) gives. -/

namespace Assure.PyJson

open Assure.K1Json

/-- **`decodeSP_encode`**: `decodeSP` reads one scalar value's UTF-8 form (M-UTF8's `encode`, RFC 3629 §3) back
to that value, over every scalar value and every rest. -/
theorem decodeSP_encode (c : Nat) (hc : Utf8.IsScalar c) (rest : List Nat) :
    decodeSP (Utf8.encode c ++ rest) = (decodeSP rest).map (c :: ·) := by
  unfold Utf8.IsScalar at hc
  unfold Utf8.encode
  by_cases h1 : c < 0x80
  · rw [ite_eq_left h1, List.cons_append, List.nil_append, decodeSP.eq_def]
    simp only [h1, ite_true]
  by_cases h2 : c < 0x800
  · rw [ite_eq_right h1, ite_eq_left h2]
    have e1 : ¬ (0xC0 + c / 64 < 0x80) := by omega
    have e2 : 0xC2 ≤ 0xC0 + c / 64 ∧ 0xC0 + c / 64 < 0xE0 := by omega
    have e3 : isCont (0x80 + c % 64) = true := by simp [isCont]; omega
    have e4 : (0xC0 + c / 64 - 0xC0) * 64 + (0x80 + c % 64 - 0x80) = c := by omega
    simp only [List.cons_append, List.nil_append]
    rw [decodeSP.eq_def]
    simp only [e1, e2, e3, ite_true, ite_false, e4, and_self]
  by_cases h3 : c < 0x10000
  · rw [ite_eq_right h1, ite_eq_right h2, ite_eq_left h3]
    have e1 : ¬ (0xE0 + c / 4096 < 0x80) := by omega
    have e2 : ¬ (0xC2 ≤ 0xE0 + c / 4096 ∧ 0xE0 + c / 4096 < 0xE0) := by omega
    have e3 : 0xE0 ≤ 0xE0 + c / 4096 ∧ 0xE0 + c / 4096 < 0xF0 := by omega
    have e4 : isCont (0x80 + c / 64 % 64) = true := by simp [isCont]; omega
    have e5 : isCont (0x80 + c % 64) = true := by simp [isCont]; omega
    have e6 : 0xE0 + c / 4096 = 0xE0 → 0xA0 ≤ 0x80 + c / 64 % 64 := by omega
    have e7 : ((0xE0 + c / 4096 - 0xE0) * 64 + (0x80 + c / 64 % 64 - 0x80)) * 64 + (0x80 + c % 64 - 0x80) = c := by
      omega
    simp only [List.cons_append, List.nil_append]
    rw [decodeSP.eq_def]
    simp only [e1, e2, e3, e4, e5, ite_true, ite_false, true_and]
    rw [ite_eq_left e6, e7]
  · rw [ite_eq_right h1, ite_eq_right h2, ite_eq_right h3]
    have e1 : ¬ (0xF0 + c / 262144 < 0x80) := by omega
    have e2 : ¬ (0xC2 ≤ 0xF0 + c / 262144 ∧ 0xF0 + c / 262144 < 0xE0) := by omega
    have e3 : ¬ (0xE0 ≤ 0xF0 + c / 262144 ∧ 0xF0 + c / 262144 < 0xF0) := by omega
    have e3' : 0xF0 ≤ 0xF0 + c / 262144 ∧ 0xF0 + c / 262144 < 0xF5 := by omega
    have e4 : isCont (0x80 + c / 4096 % 64) = true := by simp [isCont]; omega
    have e5 : isCont (0x80 + c / 64 % 64) = true := by simp [isCont]; omega
    have e6 : isCont (0x80 + c % 64) = true := by simp [isCont]; omega
    have e7 : 0xF0 + c / 262144 = 0xF0 → 0x90 ≤ 0x80 + c / 4096 % 64 := by omega
    have e8 : 0xF0 + c / 262144 = 0xF4 → 0x80 + c / 4096 % 64 < 0x90 := by omega
    have e9 : (((0xF0 + c / 262144 - 0xF0) * 64 + (0x80 + c / 4096 % 64 - 0x80)) * 64 + (0x80 + c / 64 % 64 - 0x80)) * 64 +
        (0x80 + c % 64 - 0x80) = c := by omega
    simp only [List.cons_append, List.nil_append]
    rw [decodeSP.eq_def]
    simp only [e1, e2, e3, e3', e4, e5, e6, ite_true, ite_false, true_and]
    rw [ite_eq_left ⟨e7, e8⟩, e9]

theorem decodeSP_flatten (cs : List Nat) (hc : ∀ c ∈ cs, Utf8.IsScalar c) :
    decodeSP (cs.map Utf8.encode).flatten = some cs := by
  induction cs with
  | nil => simp [decodeSP]
  | cons c cs ih =>
    simp only [List.map_cons, List.flatten_cons]
    rw [decodeSP_encode c (hc c (by simp)), ih (fun x hx => hc x (by simp [hx]))]
    rfl

/-- **`decodeBytes_utf8`**: on bytes json.rs's `from_utf8` accepts, and which `detect_encoding` reads as `utf-8`,
`bytes.decode('utf-8', 'surrogatepass')` gives the same code points. -/
theorem decodeBytes_utf8 (d : ByteArray) (s : String) (h : String.fromUTF8? d = some s)
    (he : detectEncoding (d.toList.map UInt8.toNat) = .utf8) :
    decodeBytes (d.toList.map UInt8.toNat) = .ok (pyText s) := by
  obtain ⟨hsc, hfl⟩ := Utf8.fromUTF8?_chars d s h
  unfold decodeBytes
  rw [he]
  show (match decodeSP (d.toList.map UInt8.toNat) with
    | some s => Except.ok s | none => Except.error PyErr.unicodeDecode) = _
  rw [← hfl, decodeSP_flatten _ hsc]
  rfl

end Assure.PyJson
