import profiles.ModelWordEntry

/-! The line `reads` of `LookupLines` (profiles/ModelWordEntry.lean) from three parts, for an entry whose rows test
so many names that the line is too deep for one `decide`: the names each row keys on, the names its table's rows test
and the names its expected entries stamp, each part decided over the entry's run on its own, with no list of names
made whole. It states nothing the line does not state; it only lets an entry decide the line in parts.

NOT ESTABLISHED HERE: anything of an entry; each entry that takes this proves its three parts of itself. -/

namespace Assure.ModelWord

open Assure.Ops Assure.RuleSet

/-- A row's names are read as the line `reads` asks, where its keys are taken and every name its table's rows test
and every name its expected entries stamp is written on its relation's facts. -/
theorem reads_of_parts {e : Entry} {r : EachRule} (hk : ∀ n ∈ keyNames r, KeyTaken e r.relation n)
    (ht : ∀ pr ∈ r.table.rows, ∀ p ∈ pr.«when», NameWritten e r.relation p.field.name)
    (hs : ∀ x ∈ r.expects, ∀ p ∈ x.stamp, NameWritten e r.relation p.1) :
    (∀ n ∈ keyNames r, KeyTaken e r.relation n) ∧ ∀ n ∈ readNames r, NameWritten e r.relation n := by
  refine ⟨hk, ?_⟩
  intro n hn
  simp only [readNames, List.mem_append, List.mem_flatMap, List.mem_map] at hn
  rcases hn with ⟨pr, hpr, p, hp, rfl⟩ | ⟨x, hx, p, hp, rfl⟩
  · exact ht pr hpr p hp
  · exact hs x hx p hp

end Assure.ModelWord
