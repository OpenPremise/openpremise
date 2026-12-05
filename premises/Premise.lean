/-! Premises as data: the pins a machine cites, each by its id, the sha256 of its canonical registry row, and the
vendor major versions it holds for. A premise becomes an admitted fact only through premises/MANIFEST.json, a later
unit; here it is only named and pinned, so a cache key can say which premises a reading rested on. -/

namespace Assure.Premise

/-- One premise pin as a model's MACHINE.json records it: the premise id, the sha256 (hex) of its canonical registry
row, and the major versions the premise's quote holds for. -/
structure Pin where
  id : String
  rowSha256 : String
  majors : List Nat
  deriving DecidableEq, Repr

/-- Pin order: by id, then by row digest, then by majors (lexicographic), so any two different pins have a fixed
order and `canonical` does not depend on the order the pins are listed in. -/
def Pin.before (a b : Pin) : Bool :=
  decide (a.id < b.id) || (a.id == b.id && (decide (a.rowSha256 < b.rowSha256) ||
    (a.rowSha256 == b.rowSha256 && decide (a.majors < b.majors))))

/-- Insert a pin into a list already in `before` order. -/
def insert (p : Pin) : List Pin → List Pin
  | [] => [p]
  | q :: qs => if Pin.before p q then p :: q :: qs else q :: insert p qs

/-- The pins in canonical order. Structural recursion, so the kernel decides it on any finite instance. -/
def canonical : List Pin → List Pin
  | [] => []
  | p :: ps => insert p (canonical ps)

/-- A field written with its length first, so no two field sequences share an encoding. -/
def field (s : String) : String := toString s.length ++ ":" ++ s

/-- One pin's encoding: id, row digest, then the majors in the order recorded, with their count first and each one
framed on its own (no collection is printed as one string). -/
def Pin.encode (p : Pin) : String :=
  field p.id ++ field p.rowSha256 ++ field (toString p.majors.length) ++
    String.join (p.majors.map (fun n => field (toString n)))

/-- A pin list's encoding, in canonical order and with the count first. -/
def encode (ps : List Pin) : String :=
  field (toString ps.length) ++ String.join ((canonical ps).map Pin.encode)

/-- The encoding sees a pin list only through its canonical order and its length: two lists with the same canonical
order and length encode alike. Proved from the definition, with no evaluation. -/
theorem encode_eq_of_canonical {ps qs : List Pin} (hc : canonical ps = canonical qs) (hl : ps.length = qs.length) :
    encode ps = encode qs := by
  unfold encode
  rw [hc, hl]

end Assure.Premise
