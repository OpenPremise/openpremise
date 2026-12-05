import profiles.ModelWordTable

/-! THE KERNEL'S PROFILE WORDS, one list, and the closed line that every entry of the table of
profiles/ModelWordTable.lean is listed under one of them.

`kernelProfileWords` is a copy, written here by hand, of the `word` of each item of the list `words` of
kernel/lists/PROFILE-WORDS.json, in that file's order; the row `kernel/profile-words` of the vocabulary-agreement
gate (ci/spec/vocab/ROWS.json) holds it to that file, so a change on either side alone fails the gate.

NOT ESTABLISHED HERE: that a word the kernel lists has a profile any run reads (the list is read as texts); that an
entry listed under a word holds rules of that word's profile (nothing in Lean holds a word to a profile). This file is
no part of the pinned program of profiles/ModelWordMain.lean: nothing that file imports imports it. -/

namespace Assure.ModelWord

/-- The words of kernel/lists/PROFILE-WORDS.json, member `word` of each item of `words`, in the file's order. -/
def kernelProfileWords : List String :=
  ["pg-declared", "python/fastapi", "python/django", "python/flask", "python/stdlib-http", "http-observed",
    "pg-observed", "mysql-declared", "javascript/express", "javascript/nextjs"]

/-- EVERY KEY OF THE TABLE NAMES A WORD THE KERNEL LISTS: if this were false, an entry could be keyed on a word the
kernel has no profile for, and no run would ever reach it. -/
theorem entries_words_listed : ∀ k ∈ entries.flatMap keysOf, k.1 ∈ kernelProfileWords := by
  have listed : ∀ word ∈ entries.map Prod.fst, word ∈ kernelProfileWords := by decide
  intro k hk
  obtain ⟨entry, hentry, hkey⟩ := List.mem_flatMap.mp hk
  rw [keysOf] at hkey
  obtain ⟨_, _, rfl⟩ := List.mem_map.mp hkey
  exact listed _ (List.mem_map.mpr ⟨entry, hentry, rfl⟩)

end Assure.ModelWord
