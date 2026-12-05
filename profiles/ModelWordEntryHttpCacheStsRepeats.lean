import profiles.HttpObservedCacheStsRules
import profiles.HttpObservedNosniffRules

/-! THE REPEATS OF THE `cache-sts` ENTRY ARE EQUAL: the kinds and member lookups that observed HTTP's `cache-sts`
term (profiles/HttpObservedCacheStsRules.lean) repeats from its `nosniff` term (profiles/HttpObservedNosniffRules.lean)
are the `nosniff` term's, declaration for declaration. The `cache-sts` entry's member lookups and kinds'
declarations are the two terms' joined (profiles/ModelWordEntryHttpCacheSts.lean, `httpCacheStsEntry`), so these
stand twice there; the lines here say that each repeat is the same value as the declaration it repeats.

THE LINES, each decided over the two printed terms: the first five makers' kinds of `cache-sts` are the first five of
`nosniff` (`httpCacheSts_makers_repeat`); its first four member lookups are the four of `nosniff`
(`httpCacheSts_members_repeat`); and each of the three answer kinds both terms declare, `hoa.admission_part`,
`hoa.doc_part` and `hoa.obligation`, has one declaration in both (`httpCacheSts_answers_repeat`).

NOT ESTABLISHED HERE: that the evaluator, which refuses such a repeat across the files it is handed, reads the two
groups' files as the model's entry joins them; and anything of a run. -/

namespace Assure.ModelWord

open Assure.Ops Assure.RuleSet

/-- The first declaration of a kind in a list of kinds' declarations, found by the kind's name. -/
def declOf (kind : String) (decls : List KindDecl) : Option KindDecl :=
  decls.find? (fun (d : KindDecl) => d.kind == kind)

/-- THE MAKERS' KINDS REPEATED: the first five makers' kinds of the `cache-sts` term are the first five of the
`nosniff` term, declaration for declaration. -/
theorem httpCacheSts_makers_repeat :
    HttpObservedCacheStsRules.makerKinds.take 5 = HttpObservedNosniffRules.makerKinds.take 5 := by
  decide

/-- THE MEMBER LOOKUPS REPEATED: the first four member lookups of the `cache-sts` term are the four member
lookups of the `nosniff` term, lookup for lookup. -/
theorem httpCacheSts_members_repeat :
    HttpObservedCacheStsRules.members.take 4 = HttpObservedNosniffRules.members := by
  decide

/-- THE ANSWER KINDS REPEATED: for each of `hoa.admission_part`, `hoa.doc_part` and `hoa.obligation`, both terms
declare the kind, and its declaration in the `cache-sts` term is its declaration in the `nosniff` term. -/
theorem httpCacheSts_answers_repeat : ∀ k ∈ ["hoa.admission_part", "hoa.doc_part", "hoa.obligation"],
    (declOf k HttpObservedCacheStsRules.answerKinds).isSome = true ∧
      declOf k HttpObservedCacheStsRules.answerKinds = declOf k HttpObservedNosniffRules.answerKinds := by
  decide

end Assure.ModelWord
