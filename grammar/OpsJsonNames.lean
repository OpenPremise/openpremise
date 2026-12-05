import grammar.OpsJson

/-! A rendering names one fact: the JSON value grammar/OpsJson.lean writes for a fact (`factJson`) is written for that
fact alone, and the value it writes for a document (`docJson`) for that document alone.

The statements are `statusText_injective`, `reasonText_injective`, `valueJson_injective`, `valuesJson_injective`,
`evidenceJson_injective`, `factJson_injective` and `docJson_injective`. Every other theorem of this file is a step
toward them.

The integer's half is the tree's own theorem: an integer's canonical decimal digits name one integer
(grammar/Ops.lean, `intDigits_injective`). This file uses it as given and proves nothing of digits.

NOT ESTABLISHED HERE: anything about the reading back (`docOf?`), about the printed bytes of a rendering
(grammar/K1Json.lean's writer), or about the kernel writing a fact as this rendering has it. -/

namespace Assure.OpsJson

open Assure.Vocab Assure.Ops

/-! ## Lists and optional values -/

/-- A list's image under a function that names its argument names the list. -/
theorem listMap_injective {α β : Type} {f : α → β} (hf : ∀ a b : α, f a = f b → a = b) :
    ∀ (u v : List α), List.map f u = List.map f v → u = v := by
  intro u
  induction u with
  | nil =>
    intro v h
    cases v with
    | nil => rfl
    | cons b w =>
      have h' : ([] : List β) = f b :: List.map f w := h
      cases h'
  | cons a u ih =>
    intro v h
    cases v with
    | nil =>
      have h' : f a :: List.map f u = ([] : List β) := h
      cases h'
    | cons b w =>
      have h' : f a :: List.map f u = f b :: List.map f w := h
      have hc := List.cons.inj h'
      have e1 : a = b := hf a b hc.1
      have e2 : u = w := ih w hc.2
      subst e1
      subst e2
      rfl

/-- An optional value's image under a function that names its argument names the optional value. -/
theorem optionMap_injective {α β : Type} {f : α → β} (hf : ∀ a b : α, f a = f b → a = b) :
    ∀ (x y : Option α), Option.map f x = Option.map f y → x = y := by
  intro x y h
  cases x with
  | none =>
    cases y with
    | none => rfl
    | some b =>
      have h' : (none : Option β) = some (f b) := h
      cases h'
  | some a =>
    cases y with
    | none =>
      have h' : some (f a) = (none : Option β) := h
      cases h'
    | some b =>
      have h' : some (f a) = some (f b) := h
      exact congrArg some (hf a b (Option.some.inj h'))

/-! ## The JSON value's own forms -/

/-- Two JSON strings that are one value hold one text. -/
theorem jsonStr_inj {s t : String} (h : K1Json.Value.str s = K1Json.Value.str t) : s = t := by
  first
    | exact K1Json.Value.str.inj h
    | (injection h with e; exact e)

/-- Two JSON integers that are one value hold one text. -/
theorem jsonInt_inj {s t : String} (h : K1Json.Value.int s = K1Json.Value.int t) : s = t := by
  first
    | exact K1Json.Value.int.inj h
    | (injection h with e; exact e)

/-- Two JSON booleans that are one value hold one boolean. -/
theorem jsonBool_inj {p q : Bool} (h : K1Json.Value.bool p = K1Json.Value.bool q) : p = q := by
  first
    | exact K1Json.Value.bool.inj h
    | (injection h with e; exact e)

/-- Two JSON arrays that are one value hold one list of entries. -/
theorem jsonArr_inj {a b : List K1Json.Value} (h : K1Json.Value.arr a = K1Json.Value.arr b) : a = b := by
  first
    | exact K1Json.Value.arr.inj h
    | (injection h with e; exact e)

/-- Two JSON objects that are one value hold one list of members. -/
theorem jsonObj_inj {m n : List (String × K1Json.Value)} (h : K1Json.Value.obj m = K1Json.Value.obj n) :
    m = n := by
  first
    | exact K1Json.Value.obj.inj h
    | (injection h with e; exact e)

/-! ## The words -/

/-- A status's word names one status. -/
theorem statusText_injective {a b : Status} (h : statusText a = statusText b) : a = b := by
  cases a <;> cases b <;> first
    | rfl
    | (simp [statusText] at h; done)
    | exact absurd h (by decide)

/-- A reason's word names one reason. -/
theorem reasonText_injective {a b : Reason} (h : reasonText a = reasonText b) : a = b := by
  cases a <;> cases b <;> first
    | rfl
    | (simp [reasonText] at h; done)
    | exact absurd h (by decide)

/-! ## The members of a fact -/

/-- A text a fact may lack is named by its rendering. -/
theorem optText_injective {a b : Option String} (h : optText a = optText b) : a = b := by
  cases a with
  | none =>
    cases b with
    | none => rfl
    | some _ => (first | injection h | cases h)
  | some s =>
    cases b with
    | none => (first | injection h | cases h)
    | some t =>
      have e : K1Json.Value.str s = K1Json.Value.str t := h
      exact congrArg some (jsonStr_inj e)

/-- One value of a fact is named by its rendering. -/
theorem valueJson_injective {x y : Ops.Value} (h : valueJson x = valueJson y) : x = y := by
  cases x with
  | str s =>
    cases y with
    | str t =>
      have e : K1Json.Value.str s = K1Json.Value.str t := h
      exact congrArg Ops.Value.str (jsonStr_inj e)
    | int _ => (first | injection h | cases h)
    | bool _ => (first | injection h | cases h)
    | null => (first | injection h | cases h)
  | int m =>
    cases y with
    | str _ => (first | injection h | cases h)
    | int n =>
      have e : K1Json.Value.int (String.ofList (intDigits m))
          = K1Json.Value.int (String.ofList (intDigits n)) := h
      have e1 : String.ofList (intDigits m) = String.ofList (intDigits n) := jsonInt_inj e
      have hm : (String.ofList (intDigits m)).toList = intDigits m := String.toList_ofList
      have hn : (String.ofList (intDigits n)).toList = intDigits n := String.toList_ofList
      have e2 : intDigits m = intDigits n := hm.symm.trans ((congrArg String.toList e1).trans hn)
      exact congrArg Ops.Value.int (intDigits_injective e2)
    | bool _ => (first | injection h | cases h)
    | null => (first | injection h | cases h)
  | bool p =>
    cases y with
    | str _ => (first | injection h | cases h)
    | int _ => (first | injection h | cases h)
    | bool q =>
      have e : K1Json.Value.bool p = K1Json.Value.bool q := h
      exact congrArg Ops.Value.bool (jsonBool_inj e)
    | null => (first | injection h | cases h)
  | null =>
    cases y with
    | str _ => (first | injection h | cases h)
    | int _ => (first | injection h | cases h)
    | bool _ => (first | injection h | cases h)
    | null => rfl

/-- One member of a fact's values, a name and a value, is named by its rendering. -/
theorem valueEntry_injective (a b : String × Ops.Value)
    (h : (a.1, valueJson a.2) = (b.1, valueJson b.2)) : a = b := by
  cases a with
  | mk k x =>
    cases b with
    | mk l y =>
      have h' : (k, valueJson x) = (l, valueJson y) := h
      have hp := Prod.mk.inj h'
      have e1 : k = l := hp.1
      have e2 : x = y := valueJson_injective hp.2
      subst e1
      subst e2
      rfl

/-- A fact's values are named by their rendering. -/
theorem valuesJson_injective {u v : List (String × Ops.Value)} (h : valuesJson u = valuesJson v) : u = v :=
  listMap_injective (f := fun p : String × Ops.Value => (p.1, valueJson p.2)) valueEntry_injective u v h

/-- One entry of a fact's evidence is named by its rendering. -/
theorem evidenceJson_injective {a b : NodeRef} (h : evidenceJson a = evidenceJson b) : a = b := by
  cases a with
  | mk i =>
    cases b with
    | mk j =>
      have h0 : K1Json.Value.obj [("id", K1Json.Value.str i)]
          = K1Json.Value.obj [("id", K1Json.Value.str j)] := h
      have c1 := List.cons.inj (jsonObj_inj h0)
      have e : i = j := jsonStr_inj (Prod.mk.inj c1.1).2
      subst e
      rfl

/-! ## The fact and the document -/

/-- A RENDERING NAMES ONE FACT. -/
theorem factJson_injective {f g : Fact} (h : factJson f = factJson g) : f = g := by
  cases f with
  | mk fid fkind fstatus freason fcert fev fprod fvals =>
    cases g with
    | mk gid gkind gstatus greason gcert gev gprod gvals =>
      have h0 :
          K1Json.Value.obj
            [("certificate", optText fcert),
             ("evidence", K1Json.Value.arr (List.map evidenceJson fev)),
             ("id", K1Json.Value.str fid),
             ("kind", K1Json.Value.str fkind),
             ("producer", K1Json.Value.str fprod),
             ("reason", optText (Option.map reasonText freason)),
             ("status", K1Json.Value.str (statusText fstatus)),
             ("values", K1Json.Value.obj (valuesJson fvals))]
          = K1Json.Value.obj
            [("certificate", optText gcert),
             ("evidence", K1Json.Value.arr (List.map evidenceJson gev)),
             ("id", K1Json.Value.str gid),
             ("kind", K1Json.Value.str gkind),
             ("producer", K1Json.Value.str gprod),
             ("reason", optText (Option.map reasonText greason)),
             ("status", K1Json.Value.str (statusText gstatus)),
             ("values", K1Json.Value.obj (valuesJson gvals))] := h
      have c1 := List.cons.inj (jsonObj_inj h0)
      have c2 := List.cons.inj c1.2
      have c3 := List.cons.inj c2.2
      have c4 := List.cons.inj c3.2
      have c5 := List.cons.inj c4.2
      have c6 := List.cons.inj c5.2
      have c7 := List.cons.inj c6.2
      have c8 := List.cons.inj c7.2
      have ecert : fcert = gcert := optText_injective (Prod.mk.inj c1.1).2
      have eev : fev = gev :=
        listMap_injective (f := evidenceJson) (fun _ _ hab => evidenceJson_injective hab) fev gev
          (jsonArr_inj (Prod.mk.inj c2.1).2)
      have eid : fid = gid := jsonStr_inj (Prod.mk.inj c3.1).2
      have ekind : fkind = gkind := jsonStr_inj (Prod.mk.inj c4.1).2
      have eprod : fprod = gprod := jsonStr_inj (Prod.mk.inj c5.1).2
      have ereason : freason = greason :=
        optionMap_injective (f := reasonText) (fun _ _ hab => reasonText_injective hab) freason greason
          (optText_injective (Prod.mk.inj c6.1).2)
      have estatus : fstatus = gstatus := statusText_injective (jsonStr_inj (Prod.mk.inj c7.1).2)
      have evals : fvals = gvals := valuesJson_injective (jsonObj_inj (Prod.mk.inj c8.1).2)
      subst ecert eev eid ekind eprod ereason estatus evals
      rfl

/-- A RENDERING NAMES ONE DOCUMENT. -/
theorem docJson_injective {d e : List Fact} (h : docJson d = docJson e) : d = e := by
  have h' : K1Json.Value.arr (List.map factJson d) = K1Json.Value.arr (List.map factJson e) := h
  exact listMap_injective (f := factJson) (fun _ _ hab => factJson_injective hab) d e (jsonArr_inj h')

end Assure.OpsJson
