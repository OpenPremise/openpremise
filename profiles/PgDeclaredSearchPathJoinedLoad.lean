import profiles.PgDeclaredSearchPathRules
import profiles.PgDeclaredSuperuserRules

/-! The search-path run uses both complete printed groups. The loader places search-path before superuser.
The scheduled proof checks the positions below against the model's scheduler. The relationship to the
larger profile schedule is a separate check over the loader's full rule list. -/

namespace Assure.PgDeclaredSearchPathJoinedLoad

open Assure.Ops Assure.RuleSet

/-- The printed groups in their relative loader order. -/
def joinedTerms : List EachRule :=
  PgDeclaredSearchPathRules.rules ++ PgDeclaredSuperuserRules.rules

/-- The scheduled positions of every row of the two groups. -/
def runPlaces : List Nat :=
  [36, 37, 38, 39, 40, 41, 42, 43, 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13,
   44, 45, 46, 47, 14, 15, 16, 17, 18, 19, 21, 22, 23, 24, 25, 26, 28, 29, 30, 32, 33, 34,
   48, 20, 27, 31, 35]

/-- Look up each scheduled position in the original joined list. -/
def joinedRun : List EachRule := runPlaces.filterMap (fun i => joinedTerms[i]?)

def searchPathRowIds : List String := PgDeclaredSearchPathRules.rules.map (fun r => r.row.rule_id)

/-- The search-path rules retain their schedule order when selected by rule ID. -/
def joinedOwn : List EachRule :=
  joinedRun.filter (fun r => searchPathRowIds.contains r.row.rule_id)

/-- All lookups from both printed terms in the relative order of the loader. -/
def joinedLookups : List Lookup :=
  PgDeclaredSearchPathRules.lookups ++ PgDeclaredSuperuserRules.lookups

def joinedMembers : List Member :=
  PgDeclaredSearchPathRules.members ++ PgDeclaredSuperuserRules.members

/-- Both terms carry the same declarations of `pda.premr_part` and `pda.obligation`.
Keep the first declaration of each repeated full record. -/
def joinedDecls : List KindDecl :=
  PgDeclaredSearchPathRules.makerKinds ++ PgDeclaredSuperuserRules.makerKinds ++
    (PgDeclaredSearchPathRules.answerKinds ++ PgDeclaredSuperuserRules.answerKinds).eraseDups

/-- The groups share the profile's words and precedence. -/
def joinedWords : Fold.WordsFile := PgDeclaredSearchPathRules.words

theorem joinedRun_length : joinedRun.length = 49 := by decide +kernel

theorem joinedRules_unique : (joinedRun.map (fun r => r.row.rule_id)).Nodup := by decide +kernel

theorem joinedDecls_unique : (joinedDecls.map (fun k => k.kind)).Nodup := by decide +kernel

theorem joinedLookups_members : joinedLookups.length = 60 ∧ memberships joinedLookups = joinedMembers := by
  decide +kernel

theorem words_agree : joinedWords = PgDeclaredSuperuserRules.words := rfl

/-- The one release-conflict producer runs at index 1. Each SD release-conflict fold follows it and
names its answer as the expected `pda.premr_part`. -/
theorem release_conflict_dependency :
    (joinedRun[1]?.map (fun r => (r.row.rule_id, r.row.emit))) = some ("premrelease", "pda.premr_part") ∧
    ∀ id ∈ ["fold.sd-1.premr", "fold.sd-3.premr", "fold.sd-2.premr", "fold.sd-4.premr"],
      ∃ r ∈ joinedRun.drop 2, r.row.rule_id = id ∧ r.relation = "pda.premr_part" ∧
        r.expects.map (fun x => x.rule_id) = ["premrelease"] := by
  decide +kernel

end Assure.PgDeclaredSearchPathJoinedLoad
