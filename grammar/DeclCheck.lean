import grammar.K1Json

/-! The declaration check over the kernel's JSON value (`Assure.K1Json.Value`): the rows of a schema
(`Row`, `Keyword`, `Step`), the 24 named patterns (`Pattern.admits`), the places of a row in a declaration
(`places`), what a keyword finds at a place (`hits`), one refusal per hit (`refusalOf`, `DRefusal`), the record
the order reads (`keyedOf`, `DKeyed`), the order (`refusalLe`, `ordered`) and the checker (`check`).

The statements: `check_sound`, `check_complete`, `check_perm`, `check_nil_iff`, `check_sorted`, `check_total`,
`copy_bounded`, `names_schema`, `check_antisymm`, `check_order_unique`, `rank_above_seventeen`, `ofFile_rank_seventeen` and
`ofFile_tails_distinct`. The examples at the end are checked by the kernel.
Their rows are written for them (`exRows`, `exShared` and the rows written inline): none is a row of a pinned
rows file. -/

namespace Assure.DeclCheck
open Assure.K1Json

/-- The six JSON types a refusal names (`typeOf`). -/
inductive JType where
  | null | boolean | integer | string | array | object
deriving DecidableEq, Repr

def typeOf : Value → JType
  | .null => .null
  | .bool _ => .boolean
  | .int _ => .integer
  | .str _ => .string
  | .arr _ => .array
  | .obj _ => .object

/-- `String.toInt?`, and `0` where that is `none`. -/
def intOf (s : String) : Int := (s.toInt?).getD 0

def lookup (k : String) : List (String × Value) → Option Value
  | [] => none
  | (k', v) :: r => if k' = k then some v else lookup k r

mutual
/-- JSON equality, with `arrEq` and `objSub`: one type; integers by `intOf`; strings by `=`; arrays item by item in
    order; objects of one length whose members each have a `jsonEq` value under one name in the other. -/
def jsonEq : Value → Value → Bool
  | .null, .null => true
  | .bool a, .bool b => a == b
  | .int a, .int b => intOf a == intOf b
  | .str a, .str b => a == b
  | .arr a, .arr b => arrEq a b
  | .obj m, .obj n => m.length == n.length && objSub m n
  | _, _ => false
def arrEq : List Value → List Value → Bool
  | [], [] => true
  | x :: xs, y :: ys => jsonEq x y && arrEq xs ys
  | _, _ => false
def objSub : List (String × Value) → List (String × Value) → Bool
  | [], _ => true
  | (k, v) :: r, n => (match lookup k n with
                       | some w => jsonEq v w
                       | none => false) && objSub r n
end

def pairwiseDistinct : List Value → Bool
  | [] => true
  | x :: r => !(r.any (jsonEq x)) && pairwiseDistinct r

/-- A segment of a refusal's pointer: an array's index, the every-member step (`*`), or a name. Which names stand
    in a pointer of `check` is `copy_bounded`. -/
inductive Seg where
  | index (n : Nat)
  | member
  | name (s : String)
deriving DecidableEq, Repr
abbrev Ptr := List Seg

/-- A step of a row's `at`. -/
inductive Step where
  | name (s : String)
  | everyItem
  | everyMember

/-- What one keyword finds at one place: the segments added to the place's pointer, the member name it carries,
    and the actual value (`none` is absent). -/
structure Hit where
  tail : List Seg
  member : Option String
  actual : Option Value

def hit (v : Value) : List Hit := [⟨[], none, some v⟩]

def places : List Step → Ptr → Option String → Value → List (Ptr × Option String × Value)
  | [], p, nm, v => [(p, nm, v)]
  | .name k :: r, p, nm, .obj m =>
      match lookup k m with
      | some x => places r (p ++ [.name k]) nm x
      | none => []
  | .everyItem :: r, p, nm, .arr a =>
      (List.range a.length).zip a |>.flatMap (fun (i, x) => places r (p ++ [.index i]) nm x)
  | .everyMember :: r, p, _, .obj m =>
      m.flatMap (fun (k, x) => places r (p ++ [.member]) (some k) x)
  | _, _, _, _ => []

def takeBytes : Nat → List Char → List Char
  | _, [] => []
  | n, c :: r => if c.utf8Size ≤ n then c :: takeBytes (n - c.utf8Size) r else []

def cap : Nat := 64

/-- The copy and whether it was cut: the whole text when it is at most `cap` bytes of UTF-8, else the characters
    `takeBytes` keeps, and `true`. Its bound is `cut_bound`. -/
def cut (s : String) : String × Bool :=
  if s.utf8ByteSize ≤ cap then (s, false) else (String.ofList (takeBytes cap s.toList), true)

structure DRefusal where
  pointer : Ptr
  rank : Nat                    -- the row's rank (`rowOf_row`)
  keyword : String
  expected : String             -- the row's `expected` text
  actualType : Option JType
  member : Option String
  memberCut : Bool
deriving DecidableEq, Repr

def refusalOf (kwName : String) (rank : Nat) (lit : String) (p : Ptr) (placeMember : Option String) (h : Hit) : DRefusal :=
  let nm := match h.member with
            | some k => some k
            | none => placeMember
  let m := nm.map cut
  { pointer := p ++ h.tail, rank := rank, keyword := kwName, expected := lit,
    actualType := h.actual.map typeOf,
    member := m.map Prod.fst, memberCut := (m.map Prod.snd).getD false }

/-- A refusal with the whole member name, which `refusalLe` reads; `check` hands on the `refusal` alone. -/
structure DKeyed where
  refusal : DRefusal
  memberWhole : Option String
deriving DecidableEq, Repr

def keyedOf (kwName : String) (rank : Nat) (lit : String) (p : Ptr) (placeMember : Option String) (h : Hit) : DKeyed :=
  { refusal := refusalOf kwName rank lit p placeMember h,
    memberWhole := match h.member with
                   | some k => some k
                   | none => placeMember }

def isLetter (c : Char) : Bool := ('A' ≤ c && c ≤ 'Z') || ('a' ≤ c && c ≤ 'z')
def isDigit (c : Char) : Bool := '0' ≤ c && c ≤ '9'
def isLower (c : Char) : Bool := 'a' ≤ c && c ≤ 'z'
def isUpper (c : Char) : Bool := 'A' ≤ c && c ≤ 'Z'
def inStr (set : String) (c : Char) : Bool := set.toList.contains c
/-- The white space of `rooted_no_space_256`: the code points this definition lists. -/
def isSpace (c : Char) : Bool :=
  let n := c.toNat
  (0x09 ≤ n && n ≤ 0x0D) || (0x1C ≤ n && n ≤ 0x20) || n == 0x85 || n == 0xA0 || n == 0x1680 ||
  (0x2000 ≤ n && n ≤ 0x200A) || n == 0x2028 || n == 0x2029 || n == 0x202F || n == 0x205F || n == 0x3000

/-- A first character from `first`, then `lo - 1` to `hi - 1` characters from `rest`. -/
def headRest (first rest : Char → Bool) (lo hi : Nat) (s : String) : Bool :=
  match s.toList with
  | [] => false
  | c :: r => first c && r.all rest && lo ≤ r.length + 1 && r.length + 1 ≤ hi
/-- `lo` to `hi` characters, all from `set`. -/
def runOf (set : Char → Bool) (lo hi : Nat) (s : String) : Bool :=
  s.toList.all set && lo ≤ s.length && s.length ≤ hi
def identStart (c : Char) : Bool := isLetter c || c == '_'
def identRest (c : Char) : Bool := isLetter c || isDigit c || c == '_'
def identifier (s : String) : Bool := headRest identStart identRest 1 s.length s && s.length ≥ 1
def hyphenHead (s : String) : Bool := headRest identStart (fun c => identRest c || c == '-') 1 s.length s && s.length ≥ 1
/-- `lo` to `hi` segments joined by `.`, the first passing `head` and the rest `tailSeg`. -/
def dotted (head tailSeg : String → Bool) (lo hi : Nat) (s : String) : Bool :=
  match s.splitOn "." with
  | [] => false
  | h :: r => head h && r.all tailSeg && lo ≤ r.length + 1 && r.length + 1 ≤ hi
def pathChar (c : Char) : Bool := isLetter c || isDigit c || inStr "_.-/" c
def relPath (n : Nat) (s : String) : Bool :=
  runOf pathChar 1 n s && s.toList.head? != some '/' && (s.splitOn "..").length ≤ 1
def labelStart (c : Char) : Bool := isLetter c || isDigit c
def lowerPart (s : String) : Bool := runOf (fun c => isLower c || isDigit c || c == '-') 1 s.length s
def versionClause (c : String) : Bool :=
  ["===", "==", "!=", "~=", ">=", "<=", ">", "<"].any (fun o =>
    c.startsWith o && headRest isDigit (fun x => isLetter x || isDigit x || inStr ".*+!-" x) 1 32 (String.ofList (c.toList.drop o.length)))

inductive Pattern where
  | dotted_name_16 | identifier_64 | identifier_128 | text_colon_line | relative_path_256_line_7
  | qualified_name_hyphen_head | name_dot_hyphen_64 | relative_path_256 | label_128 | unrooted_no_backslash
  | starts_with_slash | label_64 | label_plus_64 | lower_pair_after_fixed_prefix | digits | version_text_64
  | version_range_8 | rooted_no_space_256 | name_dot_hyphen_1_64 | name_colon_64 | dotted_name_hyphen_head_16
  | lower_identifier_32 | upper_identifier_64 | python_file_line

def Pattern.admits : Pattern → String → Bool
  | .dotted_name_16, s => dotted identifier identifier 1 16 s
  | .identifier_64, s => identifier s && s.length ≤ 64
  | .identifier_128, s => identifier s && s.length ≤ 128
  | .text_colon_line, s =>
      match (s.splitOn ":").reverse with
      | d :: a :: r => runOf isDigit 1 d.length d && d.length ≥ 1 &&
                       let lhs := ":".intercalate (a :: r).reverse
                       lhs.length ≥ 1 && lhs.toList.all (fun c => c != '\\')
      | _ => false
  | .relative_path_256_line_7, s =>
      match s.splitOn ":" with
      | [r, d] => relPath 256 r && runOf isDigit 1 7 d
      | _ => false
  | .qualified_name_hyphen_head, s => dotted hyphenHead identifier 2 16 s
  | .name_dot_hyphen_64, s => headRest identStart (fun c => identRest c || inStr ".-" c) 1 64 s
  | .relative_path_256, s => relPath 256 s
  | .label_128, s => headRest labelStart (fun c => labelStart c || inStr "_.-" c) 1 128 s
  | .unrooted_no_backslash, s =>
      s.length ≥ 1 && s.toList.head? != some '/' && s.toList.all (fun c => c != '\\') && !s.endsWith "\n"
  | .starts_with_slash, s => s.startsWith "/" && !s.endsWith "\n"
  | .label_64, s => headRest labelStart (fun c => labelStart c || inStr "_.-" c) 1 64 s
  | .label_plus_64, s => headRest labelStart (fun c => labelStart c || inStr "_.+-" c) 1 64 s
  | .lower_pair_after_fixed_prefix, s =>
      s.startsWith "codeauth." &&
      match (String.ofList (s.toList.drop 9)).splitOn "." with
      | [a, b] => lowerPart a && lowerPart b
      | _ => false
  | .digits, s => runOf isDigit 1 s.length s && s.length ≥ 1
  | .version_text_64, s => headRest isDigit (fun c => isLetter c || isDigit c || inStr ".+!-" c) 1 64 s
  | .version_range_8, s =>
      let cs := s.splitOn ","
      1 ≤ cs.length && cs.length ≤ 8 && cs.all versionClause
  | .rooted_no_space_256, s => headRest (· == '/') (fun c => !isSpace c) 1 256 s
  | .name_dot_hyphen_1_64, s => runOf (fun c => isLetter c || isDigit c || inStr "_.-" c) 1 64 s
  | .name_colon_64, s => headRest identStart (fun c => identRest c || inStr ".:-" c) 1 64 s
  | .dotted_name_hyphen_head_16, s => dotted hyphenHead identifier 1 16 s
  | .lower_identifier_32, s => headRest isLower (fun c => isLower c || isDigit c || c == '_') 1 32 s
  | .upper_identifier_64, s => headRest isUpper (fun c => isUpper c || isDigit c || c == '_') 1 64 s
  | .python_file_line, s =>
      match s.splitOn ":" with
      | [x, n] => x.endsWith ".py" &&
                  headRest (fun c => labelStart c || inStr "_." c) (fun c => labelStart c || inStr "_.-/" c) 1 255 (String.ofList (x.toList.take (x.length - 3))) &&
                  headRest (fun c => '1' ≤ c && c ≤ '9') isDigit 1 6 n
      | _ => false

inductive Keyword where
  | jsonType (ts : List JType)
  | equals (c : Value)
  | memberOf (cs : List Value)
  | hasKey (k : String)
  | keysWithin (ks : List String)
  | mapNames (n : Nat)
  | keysByValueOf (tag : String) (table : List (String × (List String × List String)))  -- value ↦ (required, admitted)
  | nullOnlyWhenEquals (a : String) (b : String) (lit : Value)
  | minLength (n : Nat)
  | maxLength (n : Nat)
  | matches (p : Pattern)
  | minItems (n : Nat)
  | maxItems (n : Nat)
  | uniqueItems
  | minInteger (i : Int)
  | maxInteger (i : Int)
  | maxMembers (n : Nat)
  | itemsWithinMember (ps : List (String × String))   -- (list, of), in the order written
  | itemsApart (a : String) (c : String) (bs : List String)   -- list, within, apart (in the order written)
  | nonemptyWhenNonempty (a : String) (b : String)   -- member, when
  | oneKeyOf (ks : List String)
  | fixedOrOneList (s : String) (k : String) (lo : Nat) (hi : Nat)   -- fixed, member, min, max

/-- The items of a member that is an array, and none where the member is absent or of another type. -/
def arrItems : Option Value → List Value
  | some (.arr ys) => ys
  | _ => []

/-- The values `items_apart` holds an item apart from, for one member: an array's items, any other value itself,
    and none where the member is absent. -/
def apartValues : Option Value → List Value
  | some (.arr ys) => ys
  | some y => [y]
  | none => []

/-- One hit at each item of the array member `a` of `m` that `bad` holds of, at `a` and the item's index, in the
    order of the indexes; none where `a` is absent or not an array. -/
def itemHits (a : String) (m : List (String × Value)) (bad : Value → Bool) : List Hit :=
  match lookup a m with
  | some (.arr xs) => ((List.range xs.length).zip xs).filterMap (fun (i, x) =>
      if bad x then some ⟨[.name a, .index i], none, some x⟩ else none)
  | _ => []

/-- The values `fixed_or_one_list` admits: of strings, the string `s`; of objects, an object whose one member is
    `k`, an array of `lo` to `hi` items; every value of another type (left to a `json_type` row at the place, where the rows file holds one). -/
def fixedOrOneListOk (s k : String) (lo hi : Nat) : Value → Bool
  | .str t => t == s
  | .obj [(k', .arr xs)] => k' == k && lo ≤ xs.length && xs.length ≤ hi
  | .obj _ => false
  | _ => true

def hits : Keyword → Value → List Hit
  | .jsonType ts, v => if ts.contains (typeOf v) then [] else hit v
  | .equals c, v => if jsonEq v c then [] else hit v
  | .memberOf cs, v => if cs.any (jsonEq v) then [] else hit v
  | .hasKey k, .obj m => if (lookup k m).isSome then [] else [⟨[.name k], none, none⟩]
  | .hasKey _, _ => []
  | .keysWithin ks, .obj m => m.filterMap (fun (k, x) => if ks.contains k then none else some ⟨[], some k, some x⟩)
  | .keysWithin _, _ => []
  | .mapNames n, .obj m => m.filterMap (fun (k, x) => if k.utf8ByteSize ≤ n then none else some ⟨[], some k, some x⟩)
  | .mapNames _, _ => []
  | .keysByValueOf tag table, .obj m => (match lookup tag m with
    | some (.str t) => (match table.lookup t with
      | some (req, adm) => req.filterMap (fun k => if (lookup k m).isSome then none else some ⟨[.name k], none, none⟩) ++ m.filterMap (fun (k, x) => if adm.contains k then none else some ⟨[], some k, some x⟩)
      | none => [])
    | _ => [])
  | .keysByValueOf _ _, _ => []
  | .nullOnlyWhenEquals a b lit, .obj m => (match lookup a m with
    | some .null => (match lookup b m with
      | some w => if jsonEq w lit then [] else [⟨[.name a], none, some .null⟩]
      | none => [⟨[.name a], none, some .null⟩])
    | _ => [])
  | .nullOnlyWhenEquals _ _ _, _ => []
  | .minLength n, .str s => if s.length < n then hit (.str s) else []
  | .minLength _, _ => []
  | .maxLength n, .str s => if s.length > n then hit (.str s) else []
  | .maxLength _, _ => []
  | .matches p, .str s => if Pattern.admits p s then [] else hit (.str s)
  | .matches _, _ => []
  | .minItems n, .arr a => if a.length < n then hit (.arr a) else []
  | .minItems _, _ => []
  | .maxItems n, .arr a => if a.length > n then hit (.arr a) else []
  | .maxItems _, _ => []
  | .uniqueItems, .arr a => if pairwiseDistinct a then [] else hit (.arr a)
  | .uniqueItems, _ => []
  | .minInteger i, .int s => if intOf s < i then hit (.int s) else []
  | .minInteger _, _ => []
  | .maxInteger i, .int s => if intOf s > i then hit (.int s) else []
  | .maxInteger _, _ => []
  | .maxMembers n, .obj m => if m.length > n then hit (.obj m) else []
  | .maxMembers _, _ => []
  | .itemsWithinMember ps, .obj m =>
      ps.flatMap (fun (a, c) => itemHits a m (fun x => !(arrItems (lookup c m)).any (jsonEq x)))
  | .itemsWithinMember _, _ => []
  | .itemsApart a c bs, .obj m =>
      itemHits a m (fun x => (arrItems (lookup c m)).any (jsonEq x) && bs.any (fun b => (apartValues (lookup b m)).any (jsonEq x)))
  | .itemsApart _ _ _, _ => []
  | .nonemptyWhenNonempty a b, .obj m => (match lookup b m, lookup a m with
    | some (.arr (_ :: _)), some (.arr []) => [⟨[.name a], none, some (.arr [])⟩]
    | _, _ => [])
  | .nonemptyWhenNonempty _ _, _ => []
  | .oneKeyOf ks, .obj m => if (ks.filter (fun k => (lookup k m).isSome)).length = 1 then [] else hit (.obj m)
  | .oneKeyOf _, _ => []
  | .fixedOrOneList s k lo hi, v => if fixedOrOneListOk s k lo hi v then [] else hit v

structure Row where
  steps : List Step   -- the row's `at`
  kw : Keyword
  name : String
  rank : Nat
  expected : String

def segLt : Seg → Seg → Bool
  | .index a, .index b => a < b
  | .index _, _ => true
  | .member, .name _ => true
  | .name a, .name b => a.toUTF8.toList < b.toUTF8.toList   -- bytewise, lexicographic
  | _, _ => false
def ptrLt : Ptr → Ptr → Bool
  | [], [] => false
  | [], _ :: _ => true
  | _ :: _, [] => false
  | a :: r, b :: s => segLt a b || (!segLt b a && ptrLt r s)
def memLt : Option String → Option String → Bool
  | none, some _ => true
  | some a, some b => a.toUTF8.toList < b.toUTF8.toList
  | _, _ => false
def refusalLe (x y : DKeyed) : Bool :=
  ptrLt x.refusal.pointer y.refusal.pointer ||
  (!ptrLt y.refusal.pointer x.refusal.pointer && (x.refusal.rank < y.refusal.rank ||
    (x.refusal.rank == y.refusal.rank && (memLt x.memberWhole y.memberWhole || !memLt y.memberWhole x.memberWhole))))

def ordered (D : Value) (S : List Row) : List DKeyed :=
  (S.flatMap (fun r => (places r.steps [] none D).flatMap (fun (p, nm, v) =>
      (hits r.kw v).map (keyedOf r.name r.rank r.expected p nm)))).mergeSort refusalLe

def check (D : Value) (S : List Row) : List DRefusal := (ordered D S).map DKeyed.refusal


/-! ## Definitions the statements name -/

/-- The keyword's rank, 1 to 22, which `refusalLe` reads through a row's `rank`. `items_within_member` to
    `fixed_or_one_list` have 18 to 22, above the other seventeen (`rank_above_seventeen`). -/
def Keyword.rank : Keyword → Nat
  | .jsonType _ => 1 | .equals _ => 2 | .memberOf _ => 3 | .hasKey _ => 4 | .keysWithin _ => 5
  | .mapNames _ => 6 | .keysByValueOf _ _ => 7 | .nullOnlyWhenEquals _ _ _ => 8 | .minLength _ => 9
  | .maxLength _ => 10 | .matches _ => 11 | .minItems _ => 12 | .maxItems _ => 13 | .uniqueItems => 14
  | .minInteger _ => 15 | .maxInteger _ => 16 | .maxMembers _ => 17
  | .itemsWithinMember _ => 18 | .itemsApart _ _ _ => 19 | .nonemptyWhenNonempty _ _ => 20 | .oneKeyOf _ => 21
  | .fixedOrOneList _ _ _ _ => 22

/-- The keyword's name. -/
def Keyword.name : Keyword → String
  | .jsonType _ => "json_type" | .equals _ => "equals" | .memberOf _ => "member_of" | .hasKey _ => "has_key"
  | .keysWithin _ => "keys_within" | .mapNames _ => "map_names" | .keysByValueOf _ _ => "keys_by_value_of"
  | .nullOnlyWhenEquals _ _ _ => "null_only_when_equals" | .minLength _ => "min_length"
  | .maxLength _ => "max_length" | .matches _ => "matches" | .minItems _ => "min_items"
  | .maxItems _ => "max_items" | .uniqueItems => "unique_items" | .minInteger _ => "min_integer"
  | .maxInteger _ => "max_integer" | .maxMembers _ => "max_members"
  | .itemsWithinMember _ => "items_within_member" | .itemsApart _ _ _ => "items_apart"
  | .nonemptyWhenNonempty _ _ => "nonempty_when_nonempty" | .oneKeyOf _ => "one_key_of"
  | .fixedOrOneList _ _ _ _ => "fixed_or_one_list"

/-- A row of a rows file: the form's four members, in its order, `at` as `steps` and `from` as `origin`. -/
structure FileRow where
  steps : List Step
  keyword : String
  literal : Value
  origin : String

/-- The literal's canonical JSON text: the characters of `Assure.K1Json.canonical` (`canonicalText_toUTF8`). -/
def canonicalText (v : Value) : String := String.ofList (write (sortRec v))

theorem canonicalText_toUTF8 (v : Value) : (canonicalText v).toUTF8 = canonical v := rfl

def JType.ofName : String → Option JType
  | "null" => some .null | "boolean" => some .boolean | "integer" => some .integer | "string" => some .string
  | "array" => some .array | "object" => some .object | _ => none

def Pattern.ofName : String → Option Pattern
  | "dotted_name_16" => some .dotted_name_16
  | "identifier_64" => some .identifier_64
  | "identifier_128" => some .identifier_128
  | "text_colon_line" => some .text_colon_line
  | "relative_path_256_line_7" => some .relative_path_256_line_7
  | "qualified_name_hyphen_head" => some .qualified_name_hyphen_head
  | "name_dot_hyphen_64" => some .name_dot_hyphen_64
  | "relative_path_256" => some .relative_path_256
  | "label_128" => some .label_128
  | "unrooted_no_backslash" => some .unrooted_no_backslash
  | "starts_with_slash" => some .starts_with_slash
  | "label_64" => some .label_64
  | "label_plus_64" => some .label_plus_64
  | "lower_pair_after_fixed_prefix" => some .lower_pair_after_fixed_prefix
  | "digits" => some .digits
  | "version_text_64" => some .version_text_64
  | "version_range_8" => some .version_range_8
  | "rooted_no_space_256" => some .rooted_no_space_256
  | "name_dot_hyphen_1_64" => some .name_dot_hyphen_1_64
  | "name_colon_64" => some .name_colon_64
  | "dotted_name_hyphen_head_16" => some .dotted_name_hyphen_head_16
  | "lower_identifier_32" => some .lower_identifier_32
  | "upper_identifier_64" => some .upper_identifier_64
  | "python_file_line" => some .python_file_line
  | _ => none

def strOf : Value → Option String
  | .str s => some s
  | _ => none
def listOf : Value → Option (List Value)
  | .arr a => some a
  | _ => none
def strsOf (v : Value) : Option (List String) := (listOf v).bind (fun a => a.mapM strOf)
def intLit : Value → Option Int
  | .int s => s.toInt?
  | _ => none
def natOf (v : Value) : Option Nat := (intLit v).bind (fun i => if 0 ≤ i then some i.toNat else none)
def field (k : String) : Value → Option Value
  | .obj m => lookup k m
  | _ => none
def keysByValueOfLit (lit : Value) : Option Keyword := do
  let tag ← (field "tag" lit).bind strOf
  let m ← (match field "table" lit with
    | some (.obj m) => some m
    | _ => none)
  let table ← m.mapM (fun (t, e) => do
    let req ← (field "required" e).bind strsOf
    let adm ← (field "admitted" e).bind strsOf
    pure (t, (req, adm)))
  pure (.keysByValueOf tag table)
def nullOnlyWhenEqualsLit (lit : Value) : Option Keyword := do
  let a ← (field "member" lit).bind strOf
  let b ← (field "when" lit).bind strOf
  let c ← field "equals" lit
  pure (.nullOnlyWhenEquals a b c)
/-- The keyword of an `items_within_member` literal: its pairs `(list, of)` in the order written; none where a
    `list` name stands twice. -/
def itemsWithinMemberLit (lit : Value) : Option Keyword := do
  let a ← listOf lit
  let ps ← a.mapM (fun e => do
    let l ← (field "list" e).bind strOf
    let o ← (field "of" e).bind strOf
    pure (l, o))
  if (ps.map Prod.fst).Nodup then pure (.itemsWithinMember ps) else none
def itemsApartLit (lit : Value) : Option Keyword := do
  let a ← (field "list" lit).bind strOf
  let c ← (field "within" lit).bind strOf
  let bs ← (field "apart" lit).bind strsOf
  pure (.itemsApart a c bs)
def nonemptyWhenNonemptyLit (lit : Value) : Option Keyword := do
  let a ← (field "member" lit).bind strOf
  let b ← (field "when" lit).bind strOf
  pure (.nonemptyWhenNonempty a b)
/-- The keyword of a `one_key_of` literal: its names in the order written; none where it holds fewer than two
    names or a name stands twice. -/
def oneKeyOfLit (lit : Value) : Option Keyword := do
  let ks ← strsOf lit
  if 2 ≤ ks.length ∧ ks.Nodup then pure (.oneKeyOf ks) else none
/-- The keyword of a `fixed_or_one_list` literal: an object of the four members `fixed`, `member`, `min` and `max`
    and no other, `fixed` and `member` strings, `min` and `max` naturals; none where a member is not of that form,
    another member stands, or `min` is above `max`. -/
def fixedOrOneListLit (lit : Value) : Option Keyword := do
  let s ← (field "fixed" lit).bind strOf
  let k ← (field "member" lit).bind strOf
  let lo ← (field "min" lit).bind natOf
  let hi ← (field "max" lit).bind natOf
  let m ← (match lit with
    | .obj m => some m
    | _ => none)
  if m.length = 4 ∧ lo ≤ hi then pure (.fixedOrOneList s k lo hi) else none

/-- The keyword of a rows file's `keyword` and `literal`. -/
def Keyword.ofFile (kw : String) (lit : Value) : Option Keyword :=
  match kw with
  | "json_type" => (listOf lit).bind (fun a => (a.mapM (fun t => (strOf t).bind JType.ofName)).map .jsonType)
  | "equals" => some (.equals lit)
  | "member_of" => (listOf lit).map .memberOf
  | "has_key" => (strOf lit).map .hasKey
  | "keys_within" => (strsOf lit).map .keysWithin
  | "map_names" => (natOf lit).map .mapNames
  | "keys_by_value_of" => keysByValueOfLit lit
  | "null_only_when_equals" => nullOnlyWhenEqualsLit lit
  | "min_length" => (natOf lit).map .minLength
  | "max_length" => (natOf lit).map .maxLength
  | "matches" => ((strOf lit).bind Pattern.ofName).map .matches
  | "min_items" => (natOf lit).map .minItems
  | "max_items" => (natOf lit).map .maxItems
  | "unique_items" => (match lit with
      | .bool true => some .uniqueItems
      | _ => none)
  | "min_integer" => (intLit lit).map .minInteger
  | "max_integer" => (intLit lit).map .maxInteger
  | "max_members" => (natOf lit).map .maxMembers
  | "items_within_member" => itemsWithinMemberLit lit
  | "items_apart" => itemsApartLit lit
  | "nonempty_when_nonempty" => nonemptyWhenNonemptyLit lit
  | "one_key_of" => oneKeyOfLit lit
  | "fixed_or_one_list" => fixedOrOneListLit lit
  | _ => none

/-- The checker's row of a rows file's row: the file's `at` becomes the row's `steps` unchanged; the keyword is
    `Keyword.ofFile` of the `keyword` and `literal`; `name` and `rank` are that keyword's; `expected` is the literal's
    `canonicalText`. `none` where `Keyword.ofFile` is `none`. -/
def rowOf (f : FileRow) : Option Row :=
  (Keyword.ofFile f.keyword f.literal).map (fun k =>
    { steps := f.steps, kw := k, name := k.name, rank := k.rank, expected := canonicalText f.literal })

/-- `rowOf_row`: a row `rowOf` gives has the file row's `steps`, its keyword's `rank` and `name`, the literal's
    `canonicalText` as `expected`, and the keyword `Keyword.ofFile` gives. -/
theorem rowOf_row (f : FileRow) (r : Row) (h : rowOf f = some r) :
    r.steps = f.steps ∧ r.rank = r.kw.rank ∧ r.name = r.kw.name ∧ r.expected = canonicalText f.literal ∧
      Keyword.ofFile f.keyword f.literal = some r.kw := by
  simp only [rowOf, Option.map_eq_some_iff] at h
  obtain ⟨k, hk, rfl⟩ := h
  exact ⟨rfl, rfl, rfl, rfl, hk⟩

/-- `keys_within`, `map_names` and `keys_by_value_of`: the keywords `hits_member_none` leaves out. -/
def Keyword.carriesMember : Keyword → Bool
  | .keysWithin _ | .mapNames _ | .keysByValueOf _ _ => true
  | _ => false

def Step.isEveryMember : Step → Bool
  | .everyMember => true
  | _ => false

/-- The conditions on a rows list that `check_antisymm` takes beside `rowOf`: an `at` holds at most one every-member
    step; no row under an every-member step has a keyword that carries a member
    name; two rows with one `at` and one rank are one row, but two `has_key` rows with different names. -/
def wellFormed (S : List Row) : Prop :=
  (∀ r ∈ S, (r.steps.filter Step.isEveryMember).length ≤ 1) ∧
  (∀ r ∈ S, r.steps.any Step.isEveryMember = true → r.kw.carriesMember = false) ∧
  (∀ r₁ ∈ S, ∀ r₂ ∈ S, r₁.steps = r₂.steps → r₁.kw.rank = r₂.kw.rank →
    (∀ k₁ k₂, r₁.kw = .hasKey k₁ → r₂.kw = .hasKey k₂ → k₁ = k₂) → r₁ = r₂)

/-- The names a keyword adds to a pointer (`has_key`'s name, `keys_by_value_of`'s required names,
    `null_only_when_equals`'s member, each `list` of `items_within_member`, the `list` of `items_apart`, the
    `member` of `nonempty_when_nonempty`). -/
def Keyword.tailNames : Keyword → List String
  | .hasKey k => [k]
  | .keysByValueOf _ table => table.flatMap (fun e => e.2.1)
  | .nullOnlyWhenEquals a _ _ => [a]
  | .itemsWithinMember ps => ps.map Prod.fst
  | .itemsApart a _ _ => [a]
  | .nonemptyWhenNonempty a _ => [a]
  | _ => []

def stepNames : List Step → List String
  | [] => []
  | .name k :: r => k :: stepNames r
  | _ :: r => stepNames r

def Row.names (r : Row) : List String := stepNames r.steps ++ r.kw.tailNames

/-- The refusals `check` hands on, unsorted: one per row of `S`, place of the row and hit at the place, in that
    order. -/
def allRefusals (D : Value) (S : List Row) : List DRefusal :=
  S.flatMap (fun r => (places r.steps [] none D).flatMap (fun (p, nm, v) =>
      (hits r.kw v).map (refusalOf r.name r.rank r.expected p nm)))

/-- The records `ordered` sorts: `allRefusals`, each with the whole member name `refusalLe` reads. -/
def allKeyed (D : Value) (S : List Row) : List DKeyed :=
  S.flatMap (fun r => (places r.steps [] none D).flatMap (fun (p, nm, v) =>
      (hits r.kw v).map (keyedOf r.name r.rank r.expected p nm)))

/-! ## The statements of the claim, proved -/

theorem ordered_eq_mergeSort (D : Value) (S : List Row) : ordered D S = (allKeyed D S).mergeSort refusalLe := rfl

theorem allKeyed_refusal (D : Value) (S : List Row) : (allKeyed D S).map DKeyed.refusal = allRefusals D S := by
  simp only [allKeyed, allRefusals, List.map_flatMap, List.map_map]
  rfl

theorem mem_check (D : Value) (S : List Row) (x : DRefusal) : x ∈ check D S ↔ x ∈ allRefusals D S := by
  simp only [check, ← allKeyed_refusal, List.mem_map, ordered_eq_mergeSort, List.mem_mergeSort]

/-- `check_sound`: every member of `check D S` comes from a row of `S`, a place of the row in `D` and a hit there. -/
theorem check_sound (D : Value) (S : List Row) :
    ∀ x ∈ check D S, ∃ r ∈ S, ∃ pv ∈ places r.steps [] none D, ∃ h ∈ hits r.kw pv.2.2,
      x = refusalOf r.name r.rank r.expected pv.1 pv.2.1 h := by
  intro x hx
  rw [mem_check] at hx
  simp only [allRefusals, List.mem_flatMap, List.mem_map] at hx
  obtain ⟨r, hr, ⟨p, nm, v⟩, hpv, h, hh, rfl⟩ := hx
  exact ⟨r, hr, (p, nm, v), hpv, h, hh, rfl⟩

/-- `check_complete`: every row of `S`, place of the row in `D` and hit there gives a member of `check D S`. -/
theorem check_complete (D : Value) (S : List Row) :
    ∀ r ∈ S, ∀ pv ∈ places r.steps [] none D, ∀ h ∈ hits r.kw pv.2.2,
      refusalOf r.name r.rank r.expected pv.1 pv.2.1 h ∈ check D S := by
  intro r hr pv hpv h hh
  rw [mem_check]
  simp only [allRefusals, List.mem_flatMap, List.mem_map]
  exact ⟨r, hr, pv, hpv, h, hh, rfl⟩

/-- `check_perm`: `check D S` holds each refusal of `allRefusals D S` as many times as that list does. -/
theorem check_perm (D : Value) (S : List Row) : (check D S).Perm (allRefusals D S) := by
  rw [← allKeyed_refusal]
  exact (List.mergeSort_perm _ _).map _

/-- `check_nil_iff`: the list is empty exactly when no row of `S` has a hit at any of its places in `D`. -/
theorem check_nil_iff (D : Value) (S : List Row) :
    check D S = [] ↔ ∀ r ∈ S, ∀ pv ∈ places r.steps [] none D, hits r.kw pv.2.2 = [] := by
  constructor
  · intro h r hr pv hpv
    cases hh : hits r.kw pv.2.2 with
    | nil => rfl
    | cons x xs =>
      have := check_complete D S r hr pv hpv x (by simp [hh])
      simp [h] at this
  · intro h
    apply List.eq_nil_iff_forall_not_mem.mpr
    intro x hx
    obtain ⟨r, hr, pv, hpv, y, hy, _⟩ := check_sound D S x hx
    simp [h r hr pv hpv] at hy

/-! The order's facts. -/

theorem bytes_inj {a b : String} (h : a.toUTF8.toList = b.toUTF8.toList) : a = b := by
  have loop : ∀ (bs : ByteArray) (n i : Nat) (r : List UInt8), bs.data.size - i = n →
      ByteArray.toList.loop bs i r = r.reverse ++ bs.data.toList.drop i := by
    intro bs n
    induction n with
    | zero =>
      intro i r hn
      rw [ByteArray.toList.loop.eq_1]
      have : ¬ i < bs.size := by rw [← ByteArray.size_data]; omega
      rw [ite_eq_right this]
      have : bs.data.toList.length ≤ i := by rw [Array.length_toList]; omega
      rw [List.drop_eq_nil_of_le this, List.append_nil]
    | succ n ih =>
      intro i r hn
      rw [ByteArray.toList.loop.eq_1]
      have hi : i < bs.size := by rw [← ByteArray.size_data]; omega
      rw [ite_eq_left hi, ih (i + 1) _ (by omega)]
      have hi' : i < bs.data.toList.length := by rw [Array.length_toList]; omega
      rw [List.drop_eq_getElem_cons hi']
      have hg : bs.get! i = bs.data.toList[i] := by
        cases bs with
        | mk d => simp only [ByteArray.get!, Array.getElem_toList]; exact getElem!_pos d i _
      rw [hg]; simp
  have tl : ∀ bs : ByteArray, bs.toList = bs.data.toList := fun bs => by
    rw [ByteArray.toList, loop bs _ 0 [] rfl]; simp
  rw [tl, tl, Array.toList_inj, ← ByteArray.ext_iff, String.toUTF8_eq_toByteArray,
    String.toUTF8_eq_toByteArray, String.toByteArray_inj] at h
  exact h

theorem blt_irrefl (a : List UInt8) : ¬ a < a := List.lt_irrefl a
theorem blt_trans {a b c : List UInt8} (h1 : a < b) (h2 : b < c) : a < c := List.lt_trans h1 h2
theorem blt_tri {a b : List UInt8} (h1 : ¬ a < b) (h2 : ¬ b < a) : a = b :=
  List.le_antisymm (List.not_lt.mp h2) (List.not_lt.mp h1)

theorem segLt_irrefl (a : Seg) : segLt a a = false := by
  cases a <;> simp [segLt, blt_irrefl]

theorem segLt_trans {a b c : Seg} (h1 : segLt a b = true) (h2 : segLt b c = true) : segLt a c = true := by
  cases a <;> cases b <;> cases c <;> simp_all [segLt] <;> first | omega | exact blt_trans h1 h2

theorem segLt_tri {a b : Seg} (h1 : segLt a b = false) (h2 : segLt b a = false) : a = b := by
  cases a <;> cases b <;> simp_all [segLt]
  · omega
  · exact bytes_inj (blt_tri h1 h2)

theorem ptrLt_irrefl (p : Ptr) : ptrLt p p = false := by
  induction p with
  | nil => simp [ptrLt]
  | cons a r ih => simp [ptrLt, segLt_irrefl, ih]

theorem ptrLt_cons (a b : Seg) (r t : Ptr) :
    ptrLt (a :: r) (b :: t) = true ↔ segLt a b = true ∨ (a = b ∧ ptrLt r t = true) := by
  simp only [ptrLt, Bool.or_eq_true, Bool.and_eq_true, Bool.not_eq_true']
  constructor
  · rintro (h | ⟨h1, h2⟩)
    · exact Or.inl h
    · cases hab : segLt a b
      · exact Or.inr ⟨segLt_tri hab h1, h2⟩
      · exact Or.inl rfl
  · rintro (h | ⟨rfl, h2⟩)
    · exact Or.inl h
    · exact Or.inr ⟨segLt_irrefl a, h2⟩

theorem ptrLt_trans : ∀ {p q s : Ptr}, ptrLt p q = true → ptrLt q s = true → ptrLt p s = true
  | [], [], _, h, _ => by simp [ptrLt] at h
  | [], _ :: _, [], _, h => by simp [ptrLt] at h
  | [], _ :: _, _ :: _, _, _ => by simp [ptrLt]
  | _ :: _, [], _, h, _ => by simp [ptrLt] at h
  | _ :: _, _ :: _, [], _, h => by simp [ptrLt] at h
  | a :: r, b :: t, c :: u, h1, h2 => by
    rw [ptrLt_cons] at h1 h2 ⊢
    rcases h1 with h1 | ⟨rfl, h1⟩ <;> rcases h2 with h2 | ⟨rfl, h2⟩
    · exact Or.inl (segLt_trans h1 h2)
    · exact Or.inl h1
    · exact Or.inl h2
    · exact Or.inr ⟨rfl, ptrLt_trans h1 h2⟩

theorem ptrLt_tri : ∀ {p q : Ptr}, ptrLt p q = false → ptrLt q p = false → p = q
  | [], [], _, _ => rfl
  | [], _ :: _, h, _ => by simp [ptrLt] at h
  | _ :: _, [], _, h => by simp [ptrLt] at h
  | a :: r, b :: t, h1, h2 => by
    have e1 : ¬ (segLt a b = true ∨ (a = b ∧ ptrLt r t = true)) := by rw [← ptrLt_cons]; simp [h1]
    have e2 : ¬ (segLt b a = true ∨ (b = a ∧ ptrLt t r = true)) := by rw [← ptrLt_cons]; simp [h2]
    have hab : a = b := segLt_tri (by simpa using (not_or.mp e1).1) (by simpa using (not_or.mp e2).1)
    subst hab
    have := ptrLt_tri (p := r) (q := t) (by simpa using (not_or.mp e1).2) (by simpa using (not_or.mp e2).2)
    rw [this]

theorem memLt_irrefl (a : Option String) : memLt a a = false := by
  cases a <;> simp [memLt, blt_irrefl]

theorem memLt_trans {a b c : Option String} (h1 : memLt a b = true) (h2 : memLt b c = true) : memLt a c = true := by
  cases a <;> cases b <;> cases c <;> simp_all [memLt]
  exact blt_trans h1 h2

theorem memLt_tri {a b : Option String} (h1 : memLt a b = false) (h2 : memLt b a = false) : a = b := by
  cases a <;> cases b <;> simp_all [memLt]
  exact bytes_inj (blt_tri h1 h2)

/-- `refusalLe` read as the order of three keys: the pointer, the rank, the whole member name. -/
theorem refusalLe_iff (x y : DKeyed) : refusalLe x y = true ↔
    ptrLt x.refusal.pointer y.refusal.pointer = true ∨ (x.refusal.pointer = y.refusal.pointer ∧
      (x.refusal.rank < y.refusal.rank ∨
      (x.refusal.rank = y.refusal.rank ∧ memLt y.memberWhole x.memberWhole = false))) := by
  unfold refusalLe
  cases h1 : ptrLt x.refusal.pointer y.refusal.pointer <;> cases h2 : ptrLt y.refusal.pointer x.refusal.pointer <;>
    cases h3 : memLt x.memberWhole y.memberWhole <;> cases h4 : memLt y.memberWhole x.memberWhole <;>
    simp_all
  all_goals first
    | (have hm := memLt_trans h3 h4; rw [memLt_irrefl] at hm; exact absurd hm (by simp))
    | (intro h; rw [h, ptrLt_irrefl] at h2; exact absurd h2 (by simp))
    | (have hp := ptrLt_tri h1 h2; simp_all; done)
theorem memLt_not_trans {a b c : Option String} (h1 : memLt b a = false) (h2 : memLt c b = false) :
    memLt c a = false := by
  cases hca : memLt c a
  · rfl
  · cases hbc : memLt b c
    · have := memLt_tri hbc h2; subst this; rw [h1] at hca; exact hca.symm
    · rw [memLt_trans hbc hca] at h1; exact h1

theorem refusalLe_trans (x y z : DKeyed) (h1 : refusalLe x y = true) (h2 : refusalLe y z = true) :
    refusalLe x z = true := by
  rw [refusalLe_iff] at h1 h2 ⊢
  rcases h1 with h1 | ⟨e1, h1⟩ <;> rcases h2 with h2 | ⟨e2, h2⟩
  · exact Or.inl (ptrLt_trans h1 h2)
  · exact Or.inl (e2 ▸ h1)
  · exact Or.inl (e1 ▸ h2)
  · refine Or.inr ⟨e1.trans e2, ?_⟩
    rcases h1 with h1 | ⟨r1, m1⟩ <;> rcases h2 with h2 | ⟨r2, m2⟩
    · exact Or.inl (by omega)
    · exact Or.inl (by omega)
    · exact Or.inl (by omega)
    · exact Or.inr ⟨r1.trans r2, memLt_not_trans m1 m2⟩

theorem refusalLe_total (x y : DKeyed) : (refusalLe x y || refusalLe y x) = true := by
  cases h : refusalLe x y
  · simp only [Bool.false_or]
    have h' : ¬ (refusalLe x y = true) := by simp [h]
    rw [refusalLe_iff] at h'
    rw [refusalLe_iff]
    cases hp : ptrLt y.refusal.pointer x.refusal.pointer
    · cases hq : ptrLt x.refusal.pointer y.refusal.pointer
      · have e := ptrLt_tri hq hp
        refine Or.inr ⟨e.symm, ?_⟩
        have hr0 : ¬ x.refusal.rank < y.refusal.rank := fun hr => h' (Or.inr ⟨e, Or.inl hr⟩)
        cases hm : memLt x.memberWhole y.memberWhole
        · by_cases hr : y.refusal.rank < x.refusal.rank
          · exact Or.inl hr
          · exact Or.inr ⟨by omega, rfl⟩
        · have hm' : memLt y.memberWhole x.memberWhole = false := by
            cases hh : memLt y.memberWhole x.memberWhole
            · rfl
            · have := memLt_trans hm hh; rw [memLt_irrefl] at this; exact this.symm
          by_cases hr : x.refusal.rank = y.refusal.rank
          · exact absurd (Or.inr ⟨e, Or.inr ⟨hr, hm'⟩⟩) h'
          · exact Or.inl (by omega)
      · exact absurd (Or.inl hq) h'
    · exact Or.inl rfl
  · rfl

/-- `check_sorted`: `check D S` is the refusals of `ordered D S`, which is in the order `refusalLe`. -/
theorem check_sorted (D : Value) (S : List Row) :
    check D S = (ordered D S).map DKeyed.refusal ∧ (ordered D S).Pairwise (fun a b => refusalLe a b = true) :=
  ⟨rfl, List.pairwise_mergeSort refusalLe_trans refusalLe_total _⟩

/-- `check_total`: `refusalLe` is total on `ordered D S` (it is total on every two records). -/
theorem check_total (D : Value) (S : List Row) :
    ∀ x ∈ ordered D S, ∀ y ∈ ordered D S, (refusalLe x y || refusalLe y x) = true :=
  fun x _ y _ => refusalLe_total x y

theorem utf8ByteSize_ofList (l : List Char) : (String.ofList l).utf8ByteSize = (l.map Char.utf8Size).sum := by
  induction l with
  | nil => simp only [String.ofList_nil, String.utf8ByteSize_empty, List.map_nil, List.sum_nil]
  | cons c l ih => simp only [String.ofList_cons, String.utf8ByteSize_append, String.utf8ByteSize_singleton, ih,
      List.map_cons, List.sum_cons]

theorem takeBytes_bound : ∀ (n : Nat) (l : List Char), ((takeBytes n l).map Char.utf8Size).sum ≤ n
  | _, [] => by simp [takeBytes]
  | n, c :: r => by
    unfold takeBytes
    split
    · have := takeBytes_bound (n - c.utf8Size) r
      simp only [List.map_cons, List.sum_cons]; omega
    · simp

theorem cut_bound (s : String) : (cut s).1.utf8ByteSize ≤ cap := by
  unfold cut
  split
  · assumption
  · simp only [utf8ByteSize_ofList]; exact takeBytes_bound _ _

theorem lookup_mem {t : String} : ∀ {table : List (String × (List String × List String))} {x},
    table.lookup t = some x → (t, x) ∈ table
  | [], _, h => by simp [List.lookup] at h
  | (k, y) :: es, x, h => by
    unfold List.lookup at h
    split at h
    · rename_i he; simp at h; subst h; simp at he; subst he; simp
    · exact List.mem_cons_of_mem _ (lookup_mem h)

theorem places_names : ∀ (st : List Step) (p : Ptr) (nm : Option String) (v : Value),
    ∀ pv ∈ places st p nm v, ∀ n, Seg.name n ∈ pv.1 → Seg.name n ∈ p ∨ n ∈ stepNames st
  | [], p, nm, v, pv, h, n, hn => by simp [places] at h; subst h; exact Or.inl hn
  | .name k :: r, p, nm, .obj m, pv, h, n, hn => by
    simp only [places] at h
    split at h
    · rcases places_names r _ _ _ pv h n hn with h1 | h1
      · simp at h1; rcases h1 with h1 | h1
        · exact Or.inl h1
        · subst h1; exact Or.inr (by simp [stepNames])
      · exact Or.inr (by simp [stepNames, h1])
    · simp at h
  | .everyItem :: r, p, nm, .arr a, pv, h, n, hn => by
    simp only [places, List.mem_flatMap] at h
    obtain ⟨⟨i, x⟩, _, h⟩ := h
    rcases places_names r _ _ _ pv h n hn with h1 | h1
    · simp at h1; exact Or.inl h1
    · exact Or.inr (by simp [stepNames, h1])
  | .everyMember :: r, p, nm, .obj m, pv, h, n, hn => by
    simp only [places, List.mem_flatMap] at h
    obtain ⟨⟨k, x⟩, _, h⟩ := h
    rcases places_names r _ _ _ pv h n hn with h1 | h1
    · simp at h1; exact Or.inl h1
    · exact Or.inr (by simp [stepNames, h1])
  | .name _ :: _, _, _, .null, _, h, _, _ | .name _ :: _, _, _, .bool _, _, h, _, _
  | .name _ :: _, _, _, .int _, _, h, _, _ | .name _ :: _, _, _, .str _, _, h, _, _
  | .name _ :: _, _, _, .arr _, _, h, _, _ => by simp [places] at h
  | .everyItem :: _, _, _, .null, _, h, _, _ | .everyItem :: _, _, _, .bool _, _, h, _, _
  | .everyItem :: _, _, _, .int _, _, h, _, _ | .everyItem :: _, _, _, .str _, _, h, _, _
  | .everyItem :: _, _, _, .obj _, _, h, _, _ => by simp [places] at h
  | .everyMember :: _, _, _, .null, _, h, _, _ | .everyMember :: _, _, _, .bool _, _, h, _, _
  | .everyMember :: _, _, _, .int _, _, h, _, _ | .everyMember :: _, _, _, .str _, _, h, _, _
  | .everyMember :: _, _, _, .arr _, _, h, _, _ => by simp [places] at h

/-- A hit of `itemHits` stands at an item of the array member `a`: at `a` and the item's index, with no member
    name and the item as its value. -/
theorem mem_itemHits {a : String} {m : List (String × Value)} {bad : Value → Bool} {h : Hit}
    (hh : h ∈ itemHits a m bad) : ∃ xs i x, lookup a m = some (.arr xs) ∧ (i, x) ∈ (List.range xs.length).zip xs ∧
      h = ⟨[.name a, .index i], none, some x⟩ := by
  unfold itemHits at hh
  split at hh
  · rename_i xs e
    rw [List.mem_filterMap] at hh
    obtain ⟨⟨i, x⟩, hm, hx⟩ := hh
    by_cases hb : bad x
    · simp only [hb, ite_true, Option.some.injEq] at hx; exact ⟨xs, i, x, e, hm, hx.symm⟩
    · simp [hb] at hx
  · simp at hh

theorem mem_hits_itemsWithinMember {ps : List (String × String)} {v : Value} {h : Hit}
    (hh : h ∈ hits (.itemsWithinMember ps) v) : ∃ a c, (a, c) ∈ ps ∧ ∃ m, v = .obj m ∧ ∃ xs i x,
      lookup a m = some (.arr xs) ∧ (i, x) ∈ (List.range xs.length).zip xs ∧ h = ⟨[.name a, .index i], none, some x⟩ := by
  cases v <;> simp only [hits, List.not_mem_nil] at hh
  rename_i m
  rw [List.mem_flatMap] at hh
  obtain ⟨⟨a, c⟩, hp, hh⟩ := hh
  exact ⟨a, c, hp, m, rfl, mem_itemHits hh⟩

theorem mem_hits_itemsApart {a c : String} {bs : List String} {v : Value} {h : Hit}
    (hh : h ∈ hits (.itemsApart a c bs) v) : ∃ m, v = .obj m ∧ ∃ xs i x,
      lookup a m = some (.arr xs) ∧ (i, x) ∈ (List.range xs.length).zip xs ∧ h = ⟨[.name a, .index i], none, some x⟩ := by
  cases v <;> simp only [hits, List.not_mem_nil] at hh
  exact ⟨_, rfl, mem_itemHits hh⟩

theorem mem_hits_nonemptyWhenNonempty {a b : String} {v : Value} {h : Hit}
    (hh : h ∈ hits (.nonemptyWhenNonempty a b) v) : h = ⟨[.name a], none, some (.arr [])⟩ := by
  cases v <;> simp only [hits, List.not_mem_nil] at hh
  split at hh
  · simpa using hh
  · simp at hh

theorem mem_hits_oneKeyOf {ks : List String} {v : Value} {h : Hit}
    (hh : h ∈ hits (.oneKeyOf ks) v) : h = ⟨[], none, some v⟩ := by
  cases v <;> simp only [hits, hit, List.not_mem_nil] at hh
  split at hh
  · simp at hh
  · simpa using hh

theorem mem_hits_fixedOrOneList {s k : String} {lo hi : Nat} {v : Value} {h : Hit}
    (hh : h ∈ hits (.fixedOrOneList s k lo hi) v) : h = ⟨[], none, some v⟩ := by
  simp only [hits, hit] at hh
  split at hh
  · simp at hh
  · simpa using hh

theorem hits_names (kw : Keyword) (v : Value) : ∀ h ∈ hits kw v, ∀ n, Seg.name n ∈ h.tail → n ∈ kw.tailNames := by
  intro h hh n hn
  cases kw
  case itemsWithinMember ps =>
    obtain ⟨a, c, hp, -, -, -, i, x, -, -, rfl⟩ := mem_hits_itemsWithinMember hh
    simp at hn; subst hn
    exact List.mem_map.mpr ⟨(n, c), hp, rfl⟩
  case itemsApart a c bs =>
    obtain ⟨-, -, -, i, x, -, -, rfl⟩ := mem_hits_itemsApart hh
    simp at hn; subst hn; simp [Keyword.tailNames]
  case nonemptyWhenNonempty a b =>
    rw [mem_hits_nonemptyWhenNonempty hh] at hn; simp at hn; subst hn; simp [Keyword.tailNames]
  case oneKeyOf ks => rw [mem_hits_oneKeyOf hh] at hn; simp at hn
  case fixedOrOneList s k lo hi => rw [mem_hits_fixedOrOneList hh] at hn; simp at hn
  all_goals (cases v <;> simp only [hits, hit, List.not_mem_nil] at hh <;>
    (try split at hh) <;> (try split at hh) <;> (try split at hh) <;>
    simp_all [Keyword.tailNames, List.mem_filterMap, List.mem_append])
  all_goals first
    | (rename_i heq
       rcases hh with ⟨a, ha, -, rfl⟩ | ⟨a, b, -, -, rfl⟩
       · simp at hn; subst hn; exact ⟨_, _, ⟨_, lookup_mem heq⟩, ha⟩
       · simp at hn
       done)
    | (obtain ⟨a, b, -, -, rfl⟩ := hh; simp at hn; done)



/-- `copy_bounded`: in each member of `check D S`, `member` is at most 64 bytes of UTF-8, and every `Seg.name` of
    its pointer is a name some row of `S` writes (`Row.names`). -/
theorem copy_bounded (D : Value) (S : List Row) : ∀ x ∈ check D S,
    (∀ s, x.member = some s → s.utf8ByteSize ≤ 64) ∧
    (∀ n, Seg.name n ∈ x.pointer → ∃ r ∈ S, n ∈ r.names) := by
  intro x hx
  obtain ⟨r, hr, ⟨p, nm, v⟩, hpv, h, hh, rfl⟩ := check_sound D S x hx
  refine ⟨?_, ?_⟩
  · intro s hs
    simp only [refusalOf, Option.map_map] at hs
    obtain ⟨t, -, rfl⟩ := Option.map_eq_some_iff.mp hs
    exact cut_bound t
  · intro n hn
    simp only [refusalOf, List.mem_append] at hn
    refine ⟨r, hr, ?_⟩
    simp only [Row.names, List.mem_append]
    rcases hn with hn | hn
    · rcases places_names r.steps [] none D _ hpv n hn with h1 | h1
      · simp at h1
      · exact Or.inl h1
    · exact Or.inr (hits_names r.kw v h hh n hn)

/-- `names_schema`: in each member of `check D S`, the keyword, the expected text and every `Seg.name` of its pointer
    are one row's of `S`. -/
theorem names_schema (D : Value) (S : List Row) : ∀ x ∈ check D S, ∃ r ∈ S,
    x.keyword = r.name ∧ x.expected = r.expected ∧ (∀ n, Seg.name n ∈ x.pointer → n ∈ r.names) := by
  intro x hx
  obtain ⟨r, hr, ⟨p, nm, v⟩, hpv, h, hh, rfl⟩ := check_sound D S x hx
  refine ⟨r, hr, rfl, rfl, ?_⟩
  intro n hn
  simp only [refusalOf, List.mem_append] at hn
  simp only [Row.names, List.mem_append]
  rcases hn with hn | hn
  · rcases places_names r.steps [] none D _ hpv n hn with h1 | h1
    · simp at h1
    · exact Or.inl h1
  · exact Or.inr (hits_names r.kw v h hh n hn)


/-- A list in the order `refusalLe`, holding each record as many times as another in that order, on whose members the order
    is antisymmetric, is that list. -/
theorem eq_of_perm_of_pairwise : ∀ {l₁ l₂ : List DKeyed}, l₁.Perm l₂ →
    l₁.Pairwise (fun a b => refusalLe a b = true) → l₂.Pairwise (fun a b => refusalLe a b = true) →
    (∀ x ∈ l₁, ∀ y ∈ l₁, refusalLe x y = true → refusalLe y x = true → x = y) → l₁ = l₂
  | [], l₂, hp, _, _, _ => List.Perm.nil_eq hp
  | a :: t, [], hp, _, _, _ => absurd hp.length_eq (by simp)
  | a :: t, b :: u, hp, h1, h2, ha => by
    have hb : b ∈ a :: t := hp.symm.subset (List.mem_cons_self)
    have ha' : a ∈ b :: u := hp.subset (List.mem_cons_self)
    have hab : a = b := by
      rcases List.mem_cons.mp hb with e | hb
      · exact e.symm
      · rcases List.mem_cons.mp ha' with e | ha'
        · exact e
        · exact ha a List.mem_cons_self b (List.mem_cons_of_mem _ hb) (List.rel_of_pairwise_cons h1 hb)
            (List.rel_of_pairwise_cons h2 ha')
    subst hab
    have := eq_of_perm_of_pairwise (List.Perm.cons_inv hp) (List.pairwise_cons.mp h1).2 (List.pairwise_cons.mp h2).2
      (fun x hx y hy => ha x (List.mem_cons_of_mem _ hx) y (List.mem_cons_of_mem _ hy))
    rw [this]

/-- How an evaluated example is checked by the kernel: `E`, each refusal with the whole member name `w` gives it,
    holds each of the unsorted records as many times, is in the order, and the order is antisymmetric on it. -/
theorem check_eq_of (D : Value) (S : List Row) (w : DRefusal → Option String) (E : List DRefusal)
    (hp : (allKeyed D S).Perm (E.map (fun r => ⟨r, w r⟩)))
    (hs : (E.map (fun r => (⟨r, w r⟩ : DKeyed))).Pairwise (fun a b => refusalLe a b = true))
    (ha : ∀ x ∈ E.map (fun r => (⟨r, w r⟩ : DKeyed)), ∀ y ∈ E.map (fun r => (⟨r, w r⟩ : DKeyed)),
      refusalLe x y = true → refusalLe y x = true → x = y) : check D S = E := by
  have hP : (ordered D S).Perm (E.map (fun r => (⟨r, w r⟩ : DKeyed))) := (List.mergeSort_perm _ _).trans hp
  have e := eq_of_perm_of_pairwise hP (check_sorted D S).2 hs (fun x hx y hy => ha x (hP.subset hx) y (hP.subset hy))
  rw [check, e, List.map_map]
  exact List.map_id' E |>.symm ▸ (by simp)


/-! ## The order is antisymmetric on the list -/

theorem lookup_mem' {k : String} : ∀ {m : List (String × K1Json.Value)} {x : K1Json.Value}, lookup k m = some x → (k, x) ∈ m
  | [], _, h => by simp [lookup] at h
  | (k', y) :: r, x, h => by
    unfold lookup at h
    split at h
    · rename_i he; simp at h; subst h; subst he; simp
    · exact List.mem_cons_of_mem _ (lookup_mem' h)

/-- The segments a row's `at` gives a place, step for step. -/
inductive Shape : List Step → Ptr → Prop
  | nil : Shape [] []
  | name (k : String) {r q} : Shape r q → Shape (.name k :: r) (.name k :: q)
  | item (i : Nat) {r q} : Shape r q → Shape (.everyItem :: r) (.index i :: q)
  | member {r q} : Shape r q → Shape (.everyMember :: r) (.member :: q)

theorem Shape.length : ∀ {st q}, Shape st q → q.length = st.length
  | _, _, .nil => rfl
  | _, _, .name _ h => by simp [h.length]
  | _, _, .item _ h => by simp [h.length]
  | _, _, .member h => by simp [h.length]

theorem Shape.unique : ∀ {st₁ st₂ q}, Shape st₁ q → Shape st₂ q → st₁ = st₂
  | _, _, _, .nil, .nil => rfl
  | _, _, _, .name _ h₁, .name _ h₂ => by rw [Shape.unique h₁ h₂]
  | _, _, _, .item _ h₁, .item _ h₂ => by rw [Shape.unique h₁ h₂]
  | _, _, _, .member h₁, .member h₂ => by rw [Shape.unique h₁ h₂]

theorem places_shape : ∀ (st : List Step) (p : Ptr) (nm : Option String) (v : Value),
    ∀ pv ∈ places st p nm v, ∃ q, pv.1 = p ++ q ∧ Shape st q
  | [], p, nm, v, pv, h => by simp [places] at h; subst h; exact ⟨[], by simp, .nil⟩
  | .name k :: r, p, nm, .obj m, pv, h => by
    simp only [places] at h
    split at h
    · obtain ⟨q, e, hs⟩ := places_shape r _ _ _ pv h
      exact ⟨.name k :: q, by simp [e], .name k hs⟩
    · simp at h
  | .everyItem :: r, p, nm, .arr a, pv, h => by
    simp only [places, List.mem_flatMap] at h
    obtain ⟨⟨i, x⟩, _, h⟩ := h
    obtain ⟨q, e, hs⟩ := places_shape r _ _ _ pv h
    exact ⟨.index i :: q, by simp [e], .item i hs⟩
  | .everyMember :: r, p, nm, .obj m, pv, h => by
    simp only [places, List.mem_flatMap] at h
    obtain ⟨⟨k, x⟩, _, h⟩ := h
    obtain ⟨q, e, hs⟩ := places_shape r _ _ _ pv h
    exact ⟨.member :: q, by simp [e], .member hs⟩
  | .name _ :: _, _, _, .null, _, h | .name _ :: _, _, _, .bool _, _, h
  | .name _ :: _, _, _, .int _, _, h | .name _ :: _, _, _, .str _, _, h
  | .name _ :: _, _, _, .arr _, _, h => by simp [places] at h
  | .everyItem :: _, _, _, .null, _, h | .everyItem :: _, _, _, .bool _, _, h
  | .everyItem :: _, _, _, .int _, _, h | .everyItem :: _, _, _, .str _, _, h
  | .everyItem :: _, _, _, .obj _, _, h => by simp [places] at h
  | .everyMember :: _, _, _, .null, _, h | .everyMember :: _, _, _, .bool _, _, h
  | .everyMember :: _, _, _, .int _, _, h | .everyMember :: _, _, _, .str _, _, h
  | .everyMember :: _, _, _, .arr _, _, h => by simp [places] at h

/-- With no every-member step, every place keeps the member name it was given. -/
theorem places_nm : ∀ (st : List Step) (p : Ptr) (nm : Option String) (v : Value),
    st.any Step.isEveryMember = false → ∀ pv ∈ places st p nm v, pv.2.1 = nm
  | [], p, nm, v, _, pv, h => by simp [places] at h; subst h; rfl
  | .name k :: r, p, nm, .obj m, hn, pv, h => by
    simp only [places] at h
    split at h
    · exact places_nm r _ _ _ (by simpa [Step.isEveryMember] using hn) pv h
    · simp at h
  | .everyItem :: r, p, nm, .arr a, hn, pv, h => by
    simp only [places, List.mem_flatMap] at h
    obtain ⟨⟨i, x⟩, _, h⟩ := h
    exact places_nm r _ _ _ (by simpa [Step.isEveryMember] using hn) pv h
  | .everyMember :: r, p, nm, .obj m, hn, pv, h => by simp [Step.isEveryMember] at hn
  | .name _ :: _, _, _, .null, _, _, h | .name _ :: _, _, _, .bool _, _, _, h
  | .name _ :: _, _, _, .int _, _, _, h | .name _ :: _, _, _, .str _, _, _, h
  | .name _ :: _, _, _, .arr _, _, _, h => by simp [places] at h
  | .everyItem :: _, _, _, .null, _, _, h | .everyItem :: _, _, _, .bool _, _, _, h
  | .everyItem :: _, _, _, .int _, _, _, h | .everyItem :: _, _, _, .str _, _, _, h
  | .everyItem :: _, _, _, .obj _, _, _, h => by simp [places] at h
  | .everyMember :: _, _, _, .null, _, _, h | .everyMember :: _, _, _, .bool _, _, _, h
  | .everyMember :: _, _, _, .int _, _, _, h | .everyMember :: _, _, _, .str _, _, _, h
  | .everyMember :: _, _, _, .arr _, _, _, h => by simp [places] at h

theorem zip_range_mem {α : Type} {a : List α} {i : Nat} {x : α} (h : (i, x) ∈ (List.range a.length).zip a) :
    a[i]? = some x := by
  rw [List.mem_iff_getElem] at h
  obtain ⟨j, hj, e⟩ := h
  simp at e hj
  obtain ⟨rfl, rfl⟩ := e
  exact List.getElem?_eq_getElem hj
theorem nodup_mem {α : Type} : ∀ {m : List (String × α)} {k : String} {x y : α}, (m.map Prod.fst).Nodup →
    (k, x) ∈ m → (k, y) ∈ m → x = y
  | [], _, _, _, _, h1, _ => by simp at h1
  | e :: r, k, x, y, hn, h1, h2 => by
    simp only [List.map_cons, List.nodup_cons] at hn
    rcases List.mem_cons.mp h1 with ha | hb <;> rcases List.mem_cons.mp h2 with hc | hd
    · rw [← ha] at hc; simp at hc; exact hc.symm
    · subst ha; exact absurd (List.mem_map.mpr ⟨(k, y), hd, rfl⟩ : (k, x).fst ∈ r.map Prod.fst) hn.1
    · subst hc; exact absurd (List.mem_map.mpr ⟨(k, x), hb, rfl⟩ : (k, y).fst ∈ r.map Prod.fst) hn.1
    · exact nodup_mem hn.2 hb hd

theorem places_uk : ∀ (st : List Step) (p : Ptr) (nm : Option String) (v : Value), KeysDistinct v →
    ∀ pv ∈ places st p nm v, KeysDistinct pv.2.2
  | [], p, nm, v, hu, pv, h => by simp [places] at h; subst h; exact hu
  | .name k :: r, p, nm, .obj m, hu, pv, h => by
    simp only [places] at h
    split at h
    · rename_i x hx
      cases hu with
      | obj _ hall _ => exact places_uk r _ _ x (hall _ (lookup_mem' hx)) pv h
    · simp at h
  | .everyItem :: r, p, nm, .arr a, hu, pv, h => by
    simp only [places, List.mem_flatMap] at h
    obtain ⟨⟨i, x⟩, hix, h⟩ := h
    cases hu with
    | arr _ hall => exact places_uk r _ _ x (hall x (List.of_mem_zip hix).2) pv h
  | .everyMember :: r, p, nm, .obj m, hu, pv, h => by
    simp only [places, List.mem_flatMap] at h
    obtain ⟨⟨k, x⟩, hkx, h⟩ := h
    cases hu with
    | obj _ hall _ => exact places_uk r _ _ x (hall _ hkx) pv h
  | .name _ :: _, _, _, .null, _, _, h | .name _ :: _, _, _, .bool _, _, _, h
  | .name _ :: _, _, _, .int _, _, _, h | .name _ :: _, _, _, .str _, _, _, h
  | .name _ :: _, _, _, .arr _, _, _, h => by simp [places] at h
  | .everyItem :: _, _, _, .null, _, _, h | .everyItem :: _, _, _, .bool _, _, _, h
  | .everyItem :: _, _, _, .int _, _, _, h | .everyItem :: _, _, _, .str _, _, _, h
  | .everyItem :: _, _, _, .obj _, _, _, h => by simp [places] at h
  | .everyMember :: _, _, _, .null, _, _, h | .everyMember :: _, _, _, .bool _, _, _, h
  | .everyMember :: _, _, _, .int _, _, _, h | .everyMember :: _, _, _, .str _, _, _, h
  | .everyMember :: _, _, _, .arr _, _, _, h => by simp [places] at h


theorem any_of_filter {st : List Step} (h : (st.filter Step.isEveryMember).length = 0) :
    st.any Step.isEveryMember = false := by
  rw [List.length_eq_zero_iff, List.filter_eq_nil_iff] at h
  simpa using h

theorem places_unique : ∀ (st : List Step) (p : Ptr) (nm : Option String) (v : Value),
    (st.filter Step.isEveryMember).length ≤ 1 → KeysDistinct v →
    ∀ a ∈ places st p nm v, ∀ b ∈ places st p nm v, a.1 = b.1 → a.2.1 = b.2.1 → a = b
  | [], p, nm, v, _, _, a, ha, b, hb, _, _ => by
    simp [places] at ha hb; rw [ha, hb]
  | .name k :: r, p, nm, .obj m, hc, hu, a, ha, b, hb, e1, e2 => by
    simp only [places] at ha hb
    split at ha
    · rename_i x hx
      rw [hx] at hb
      cases hu with
      | obj _ hall _ =>
        exact places_unique r _ _ x (by simpa [Step.isEveryMember] using hc) (hall _ (lookup_mem' hx)) a ha b hb e1 e2
    · simp at ha
  | .everyItem :: r, p, nm, .arr xs, hc, hu, a, ha, b, hb, e1, e2 => by
    simp only [places, List.mem_flatMap] at ha hb
    obtain ⟨⟨i, x⟩, hix, ha⟩ := ha
    obtain ⟨⟨j, y⟩, hjy, hb⟩ := hb
    obtain ⟨q₁, f1, -⟩ := places_shape r _ _ _ a ha
    obtain ⟨q₂, f2, -⟩ := places_shape r _ _ _ b hb
    have e0 := e1
    rw [f1, f2] at e1
    simp only [List.append_assoc, List.append_cancel_left_eq, List.singleton_append, List.cons.injEq,
      Seg.index.injEq] at e1
    obtain ⟨rfl, -⟩ := e1
    have hxy : x = y := by
      have h1 := zip_range_mem hix; have h2 := zip_range_mem hjy; rw [h1] at h2; exact Option.some.inj h2
    subst hxy
    cases hu with
    | arr _ hall =>
      exact places_unique r _ _ x (by simpa [Step.isEveryMember] using hc) (hall x (List.of_mem_zip hix).2)
        a ha b hb e0 e2
  | .everyMember :: r, p, nm, .obj m, hc, hu, a, ha, b, hb, e1, e2 => by
    simp only [places, List.mem_flatMap] at ha hb
    obtain ⟨⟨k, x⟩, hkx, ha⟩ := ha
    obtain ⟨⟨k', y⟩, hky, hb⟩ := hb
    have h0 : (r.filter Step.isEveryMember).length = 0 := by
      rw [List.filter_cons_of_pos (by rfl), List.length_cons] at hc; omega
    have n1 := places_nm r _ _ _ (any_of_filter h0) a ha
    have n2 := places_nm r _ _ _ (any_of_filter h0) b hb
    rw [n1, n2] at e2
    obtain rfl := Option.some.inj e2
    cases hu with
    | obj _ hall hn =>
      obtain rfl := nodup_mem hn hkx hky
      exact places_unique r _ _ x (by omega) (hall _ hkx) a ha b hb e1 (by rw [n1, n2])
  | .name _ :: _, _, _, .null, _, _, _, h, _, _, _, _ | .name _ :: _, _, _, .bool _, _, _, _, h, _, _, _, _
  | .name _ :: _, _, _, .int _, _, _, _, h, _, _, _, _ | .name _ :: _, _, _, .str _, _, _, _, h, _, _, _, _
  | .name _ :: _, _, _, .arr _, _, _, _, h, _, _, _, _ => by simp [places] at h
  | .everyItem :: _, _, _, .null, _, _, _, h, _, _, _, _ | .everyItem :: _, _, _, .bool _, _, _, _, h, _, _, _, _
  | .everyItem :: _, _, _, .int _, _, _, _, h, _, _, _, _ | .everyItem :: _, _, _, .str _, _, _, _, h, _, _, _, _
  | .everyItem :: _, _, _, .obj _, _, _, _, h, _, _, _, _ => by simp [places] at h
  | .everyMember :: _, _, _, .null, _, _, _, h, _, _, _, _ | .everyMember :: _, _, _, .bool _, _, _, _, h, _, _, _, _
  | .everyMember :: _, _, _, .int _, _, _, _, h, _, _, _, _ | .everyMember :: _, _, _, .str _, _, _, _, h, _, _, _, _
  | .everyMember :: _, _, _, .arr _, _, _, _, h, _, _, _, _ => by simp [places] at h


theorem hits_member_none (kw : Keyword) (v : Value) (hk : kw.carriesMember = false) :
    ∀ h ∈ hits kw v, h.member = none := by
  intro h hh
  cases kw
  case itemsWithinMember ps => obtain ⟨-, -, -, -, -, -, -, -, -, -, rfl⟩ := mem_hits_itemsWithinMember hh; rfl
  case itemsApart a c bs => obtain ⟨-, -, -, -, -, -, -, rfl⟩ := mem_hits_itemsApart hh; rfl
  case nonemptyWhenNonempty a b => rw [mem_hits_nonemptyWhenNonempty hh]
  case oneKeyOf ks => rw [mem_hits_oneKeyOf hh]
  case fixedOrOneList s k lo hi => rw [mem_hits_fixedOrOneList hh]
  all_goals (simp [Keyword.carriesMember] at hk <;> cases v <;>
    simp only [hits, hit, List.not_mem_nil] at hh <;>
    (try split at hh) <;> (try split at hh) <;> (try split at hh) <;> simp_all)

/-- What a hit adds to the place's pointer, by keyword. -/
def TailOK : Keyword → Hit → Prop
  | .hasKey k, h => h.tail = [.name k]
  | .nullOnlyWhenEquals a _ _, h => h.tail = [.name a]
  | .keysByValueOf _ _, h => (h.member = none ∧ ∃ k, h.tail = [.name k]) ∨ (h.member ≠ none ∧ h.tail = [])
  | .itemsWithinMember _, h => ∃ a i, h.tail = [.name a, .index i]
  | .itemsApart a _ _, h => ∃ i, h.tail = [.name a, .index i]
  | .nonemptyWhenNonempty a _, h => h.tail = [.name a]
  | _, h => h.tail = []

theorem hits_tail (kw : Keyword) (v : Value) : ∀ h ∈ hits kw v, TailOK kw h := by
  intro h hh
  cases kw
  case itemsWithinMember ps =>
    obtain ⟨a, -, -, -, -, -, i, -, -, -, rfl⟩ := mem_hits_itemsWithinMember hh; exact ⟨a, i, rfl⟩
  case itemsApart a c bs => obtain ⟨-, -, -, i, -, -, -, rfl⟩ := mem_hits_itemsApart hh; exact ⟨i, rfl⟩
  case nonemptyWhenNonempty a b => obtain rfl := mem_hits_nonemptyWhenNonempty hh; exact rfl
  case oneKeyOf ks => obtain rfl := mem_hits_oneKeyOf hh; exact rfl
  case fixedOrOneList s k lo hi => obtain rfl := mem_hits_fixedOrOneList hh; exact rfl
  all_goals cases v <;>
    simp only [hits, hit, List.not_mem_nil] at hh <;>
    (try split at hh) <;> (try split at hh) <;> (try split at hh) <;>
    simp_all [TailOK, List.mem_filterMap, List.mem_append]
  all_goals first
    | (rcases hh with ⟨a, -, -, rfl⟩ | ⟨a, b, -, -, rfl⟩ <;> simp; done)
    | (obtain ⟨a, b, -, -, rfl⟩ := hh; rfl)

theorem hits_unique (kw : Keyword) (v : Value) (hu : KeysDistinct v) :
    ∀ h₁ ∈ hits kw v, ∀ h₂ ∈ hits kw v, h₁.tail = h₂.tail → h₁.member = h₂.member → h₁ = h₂ := by
  intro h₁ hh₁ h₂ hh₂ et em
  cases kw
  case itemsWithinMember ps =>
    obtain ⟨a, -, -, m, rfl, xs, i, x, hl, hz, rfl⟩ := mem_hits_itemsWithinMember hh₁
    obtain ⟨a', -, -, m', e, xs', i', x', hl', hz', rfl⟩ := mem_hits_itemsWithinMember hh₂
    cases e
    simp only [List.cons.injEq, Seg.name.injEq, Seg.index.injEq, and_true] at et
    obtain ⟨rfl, rfl⟩ := et
    rw [hl] at hl'; cases hl'
    have e2 := zip_range_mem hz'; rw [zip_range_mem hz] at e2; cases e2; rfl
  case itemsApart a c bs =>
    obtain ⟨m, rfl, xs, i, x, hl, hz, rfl⟩ := mem_hits_itemsApart hh₁
    obtain ⟨m', e, xs', i', x', hl', hz', rfl⟩ := mem_hits_itemsApart hh₂
    cases e
    simp only [List.cons.injEq, Seg.index.injEq, and_true, true_and] at et
    subst et
    rw [hl] at hl'; cases hl'
    have e2 := zip_range_mem hz'; rw [zip_range_mem hz] at e2; cases e2; rfl
  case nonemptyWhenNonempty a b => rw [mem_hits_nonemptyWhenNonempty hh₁, mem_hits_nonemptyWhenNonempty hh₂]
  case oneKeyOf ks => rw [mem_hits_oneKeyOf hh₁, mem_hits_oneKeyOf hh₂]
  case fixedOrOneList s k lo hi => rw [mem_hits_fixedOrOneList hh₁, mem_hits_fixedOrOneList hh₂]
  all_goals cases v <;>
    simp only [hits, hit, List.not_mem_nil] at hh₁ hh₂ <;>
    (try split at hh₁) <;> (try split at hh₁) <;> (try split at hh₁) <;>
    simp_all [List.mem_filterMap, List.mem_append]
  all_goals cases hu
  all_goals first
    | (rename_i _ hn
       rcases hh₁ with ⟨a, -, -, rfl⟩ | ⟨a, b, hab, -, rfl⟩ <;> rcases hh₂ with ⟨c, -, -, rfl⟩ | ⟨c, d, hcd, -, rfl⟩
       · simp at et; rw [et]
       · simp at et
       · simp at et
       · simp at em; subst em; rw [nodup_mem hn hab hcd]
       done)
    | (rename_i _ hn
       obtain ⟨a, b, hab, -, rfl⟩ := hh₁; obtain ⟨c, d, hcd, -, rfl⟩ := hh₂
       simp at em; subst em; rw [nodup_mem hn hab hcd]
       done)


theorem refusalLe_keys {x y : DKeyed} (h1 : refusalLe x y = true) (h2 : refusalLe y x = true) :
    x.refusal.pointer = y.refusal.pointer ∧ x.refusal.rank = y.refusal.rank ∧ x.memberWhole = y.memberWhole := by
  rw [refusalLe_iff] at h1 h2
  have hp : x.refusal.pointer = y.refusal.pointer := by
    rcases h1 with h1 | ⟨e, -⟩
    · rcases h2 with h2 | ⟨e, -⟩
      · have := ptrLt_trans h1 h2; rw [ptrLt_irrefl] at this; exact absurd this (by simp)
      · rw [e, ptrLt_irrefl] at h1; exact absurd h1 (by simp)
    · exact e
  rcases h1 with h1 | ⟨-, h1⟩
  · rw [hp, ptrLt_irrefl] at h1; exact absurd h1 (by simp)
  rcases h2 with h2 | ⟨-, h2⟩
  · rw [hp, ptrLt_irrefl] at h2; exact absurd h2 (by simp)
  refine ⟨hp, ?_, ?_⟩
  · omega
  · rcases h1 with h1 | ⟨r1, m1⟩ <;> rcases h2 with h2 | ⟨r2, m2⟩
    · omega
    · omega
    · omega
    · exact memLt_tri m2 m1

/-- The member name a refusal of a hit at a place is ordered by. -/
theorem keyedOf_memberWhole (n : String) (k : Nat) (e : String) (p : Ptr) (nm : Option String) (h : Hit) :
    (keyedOf n k e p nm h).memberWhole = (match h.member with | some k => some k | none => nm) := rfl

theorem mem_ordered (D : Value) (S : List Row) : ∀ x ∈ ordered D S, ∃ r ∈ S, ∃ pv ∈ places r.steps [] none D,
    ∃ h ∈ hits r.kw pv.2.2, x = keyedOf r.name r.rank r.expected pv.1 pv.2.1 h := by
  intro x hx
  rw [ordered_eq_mergeSort, List.mem_mergeSort] at hx
  simp only [allKeyed, List.mem_flatMap, List.mem_map] at hx
  obtain ⟨r, hr, ⟨p, nm, v⟩, hpv, h, hh, rfl⟩ := hx
  exact ⟨r, hr, (p, nm, v), hpv, h, hh, rfl⟩

def tailLen : Nat → Option String → Nat
  | 4, _ => 1
  | 8, _ => 1
  | 7, none => 1
  | 18, _ => 2
  | 19, _ => 2
  | 20, _ => 1
  | _, _ => 0

theorem tail_length (r : Row) (D : Value)
    (hm : r.steps.any Step.isEveryMember = true → r.kw.carriesMember = false) :
    ∀ pv ∈ places r.steps [] none D, ∀ h ∈ hits r.kw pv.2.2,
      h.tail.length = tailLen r.kw.rank (match h.member with | some k => some k | none => pv.2.1) := by
  intro pv hpv h hh
  have ht := hits_tail r.kw pv.2.2 h hh
  cases hk : r.kw <;> rw [hk] at ht <;> simp only [TailOK] at ht <;>
    simp only [Keyword.rank, tailLen, ht, List.length_cons, List.length_nil]
  case itemsWithinMember => obtain ⟨_, _, e⟩ := ht; simp [e]
  case itemsApart => obtain ⟨_, e⟩ := ht; simp [e]
  case keysByValueOf tag table =>
    have hn : r.steps.any Step.isEveryMember = false := by
      cases e : r.steps.any Step.isEveryMember
      · rfl
      · have := hm e; rw [hk] at this; simp [Keyword.carriesMember] at this
    have := places_nm r.steps [] none D hn pv hpv
    rcases ht with ⟨h0, k, ht⟩ | ⟨h0, ht⟩
    · rw [h0, this, ht]; rfl
    · rw [ht]; cases e : h.member with
      | none => exact absurd e h0
      | some k => rfl

/-- `check_antisymm`: for a rows list of rows `rowOf` gives, with `wellFormed`, and a declaration with
    `KeysDistinct` (`Assure.K1Json.parseWith_keysDistinct`), `refusalLe` is antisymmetric on `ordered D S`. -/
theorem check_antisymm (D : Value) (S : List Row) (hB : ∀ r ∈ S, ∃ f, rowOf f = some r) (hS : wellFormed S)
    (hD : KeysDistinct D) :
    ∀ x ∈ ordered D S, ∀ y ∈ ordered D S, refusalLe x y = true → refusalLe y x = true → x = y := by
  intro x hx y hy hxy hyx
  obtain ⟨hS2, hS3, hS4⟩ := hS
  obtain ⟨ep, er, em⟩ := refusalLe_keys hxy hyx
  obtain ⟨r₁, hr₁, pv₁, hpv₁, h₁, hh₁, rfl⟩ := mem_ordered D S x hx
  obtain ⟨r₂, hr₂, pv₂, hpv₂, h₂, hh₂, rfl⟩ := mem_ordered D S y hy
  rw [keyedOf_memberWhole, keyedOf_memberWhole] at em
  simp only [keyedOf, refusalOf] at ep er
  have rk₁ : r₁.rank = r₁.kw.rank := by obtain ⟨f, hf⟩ := hB r₁ hr₁; exact (rowOf_row f r₁ hf).2.1
  have rk₂ : r₂.rank = r₂.kw.rank := by obtain ⟨f, hf⟩ := hB r₂ hr₂; exact (rowOf_row f r₂ hf).2.1
  have tl₁ := tail_length r₁ D (hS3 r₁ hr₁) pv₁ hpv₁ h₁ hh₁
  have tl₂ := tail_length r₂ D (hS3 r₂ hr₂) pv₂ hpv₂ h₂ hh₂
  have hl : h₁.tail.length = h₂.tail.length := by rw [tl₁, tl₂, em, ← rk₁, ← rk₂, er]
  obtain ⟨ep1, ep2⟩ := List.append_inj' ep hl
  obtain ⟨q₁, f₁, s₁⟩ := places_shape r₁.steps [] none D pv₁ hpv₁
  obtain ⟨q₂, f₂, s₂⟩ := places_shape r₂.steps [] none D pv₂ hpv₂
  simp only [List.nil_append] at f₁ f₂
  have est : r₁.steps = r₂.steps := Shape.unique s₁ (by rw [← f₂, ← ep1, f₁] at s₂; exact s₂)
  have err : r₁ = r₂ := hS4 r₁ hr₁ r₂ hr₂ est (by rw [← rk₁, ← rk₂, er]) (by
    intro k₁ k₂ e₁ e₂
    have t₁ := hits_tail r₁.kw pv₁.2.2 h₁ hh₁
    have t₂ := hits_tail r₂.kw pv₂.2.2 h₂ hh₂
    rw [e₁] at t₁; rw [e₂] at t₂
    simp only [TailOK] at t₁ t₂
    rw [t₁, t₂] at ep2
    simpa using ep2)
  subst err
  -- one row: the places and then the hits are one
  have enm : pv₁.2.1 = pv₂.2.1 ∧ h₁.member = h₂.member := by
    cases e : r₁.steps.any Step.isEveryMember
    · have n₁ := places_nm r₁.steps [] none D e pv₁ hpv₁
      have n₂ := places_nm r₁.steps [] none D e pv₂ hpv₂
      rw [n₁, n₂] at em ⊢
      refine ⟨rfl, ?_⟩
      cases a : h₁.member <;> cases b : h₂.member <;> simp_all
    · have c := hS3 r₁ hr₁ e
      have m₁ := hits_member_none r₁.kw pv₁.2.2 c h₁ hh₁
      have m₂ := hits_member_none r₁.kw pv₂.2.2 c h₂ hh₂
      rw [m₁, m₂] at em ⊢
      exact ⟨em, rfl⟩
  have epv : pv₁ = pv₂ := places_unique r₁.steps [] none D (hS2 r₁ hr₁) hD pv₁ hpv₁ pv₂ hpv₂ ep1 enm.1
  subst epv
  have ehh : h₁ = h₂ := hits_unique r₁.kw pv₁.2.2 (places_uk r₁.steps [] none D hD pv₁ hpv₁) h₁ hh₁ h₂ hh₂ ep2 enm.2
  subst ehh
  rfl


/-- `check_order_unique`: for a well-formed rows list of rows `rowOf` gives and a declaration whose objects hold each
    name once, the list in the order `refusalLe` that is a `Perm` of `allKeyed D S` is one list, `ordered D S`. -/
theorem check_order_unique (D : Value) (S : List Row) (hB : ∀ r ∈ S, ∃ f, rowOf f = some r) (hS : wellFormed S)
    (hD : KeysDistinct D) (l : List DKeyed)
    (hp : l.Perm (allKeyed D S)) (hs : l.Pairwise (fun a b => refusalLe a b = true)) : l = ordered D S :=
  (eq_of_perm_of_pairwise ((List.mergeSort_perm _ _).trans hp.symm) (check_sorted D S).2 hs
    (check_antisymm D S hB hS hD)).symm

/-! ## The keywords of rank 18 to 22 -/

/-- The keywords of rank 18 to 22: `items_within_member` to `fixed_or_one_list`. -/
def Keyword.aboveSeventeen : Keyword → Bool
  | .itemsWithinMember _ | .itemsApart _ _ _ | .nonemptyWhenNonempty _ _ | .oneKeyOf _ | .fixedOrOneList _ _ _ _ => true
  | _ => false

/-- `rank_above_seventeen`: each keyword `Keyword.aboveSeventeen` holds of has a rank of 18 to 22; every other keyword has a
    rank of at most 17. -/
theorem rank_above_seventeen (k : Keyword) :
    (k.aboveSeventeen = true → 18 ≤ k.rank ∧ k.rank ≤ 22) ∧ (k.aboveSeventeen = false → k.rank ≤ 17) := by
  cases k <;> simp [Keyword.aboveSeventeen, Keyword.rank]

/-- `ofFile_rank_seventeen`: a rows file's row whose `keyword` is none of the five names of rank 18 to 22 gives, where
    `Keyword.ofFile` gives a keyword, one of rank at most 17. -/
theorem ofFile_rank_seventeen (kw : String) (lit : Value) (k : Keyword) (h : Keyword.ofFile kw lit = some k)
    (h1 : kw ≠ "items_within_member") (h2 : kw ≠ "items_apart") (h3 : kw ≠ "nonempty_when_nonempty")
    (h4 : kw ≠ "one_key_of") (h5 : kw ≠ "fixed_or_one_list") : k.rank ≤ 17 := by
  refine (rank_above_seventeen k).2 ?_
  cases k <;> (try rfl) <;> (exfalso; unfold Keyword.ofFile at h; split at h <;> (try split at h) <;>
    simp_all [Option.bind_eq_some_iff, nullOnlyWhenEqualsLit, keysByValueOfLit])

/-- `itemHits_increasing`: the hits of `itemHits` stand at `a` and indexes that increase along the list. -/
theorem itemHits_increasing (a : String) (m : List (String × Value)) (bad : Value → Bool) :
    (itemHits a m bad).Pairwise (fun x y => ∃ i j, i < j ∧ x.tail = [.name a, .index i] ∧ y.tail = [.name a, .index j]) := by
  unfold itemHits
  split
  · rename_i xs e
    have hz : ((List.range xs.length).zip xs).Pairwise (fun p q => p.1 < q.1) := by
      rw [← List.pairwise_map (f := Prod.fst) (R := fun a b => a < b)]
      rw [List.map_fst_zip (by simp)]
      exact List.pairwise_lt_range
    refine List.Pairwise.filterMap _ ?_ hz
    intro p q hpq x hx y hy
    split at hx <;> simp at hx
    split at hy <;> simp at hy
    obtain ⟨-, rfl⟩ := hx; obtain ⟨-, rfl⟩ := hy; exact ⟨_, _, hpq, rfl, rfl⟩
  · exact List.Pairwise.nil

/-- No two hits of `itemHits` have one tail. -/
theorem itemHits_tails (a : String) (m : List (String × Value)) (bad : Value → Bool) :
    (itemHits a m bad).Pairwise (fun x y => x.tail ≠ y.tail) := by
  refine (itemHits_increasing a m bad).imp ?_
  rintro x y ⟨i, j, hij, hx, hy⟩ e
  rw [hx, hy] at e
  simp only [List.cons.injEq, Seg.index.injEq, and_true, true_and] at e
  omega

/-- Where the `list` names of its pairs are distinct, no two hits of an `items_within_member` keyword on one value
    have one tail. -/
theorem hits_itemsWithinMember_tails (ps : List (String × String)) (v : Value) (hn : (ps.map Prod.fst).Nodup) :
    (hits (.itemsWithinMember ps) v).Pairwise (fun x y => x.tail ≠ y.tail) := by
  cases v <;> simp only [hits, List.Pairwise.nil]
  rename_i m
  rw [List.pairwise_flatMap]
  refine ⟨fun p _ => itemHits_tails _ _ _, ?_⟩
  have hp : ps.Pairwise (fun p q => p.1 ≠ q.1) := by
    rw [List.Nodup, List.pairwise_map] at hn; exact hn
  refine hp.imp ?_
  rintro ⟨a, c⟩ ⟨b, d⟩ hab x hx y hy e
  obtain ⟨_, i, _, _, _, rfl⟩ := mem_itemHits hx
  obtain ⟨_, j, _, _, _, rfl⟩ := mem_itemHits hy
  simp only [List.cons.injEq, Seg.name.injEq] at e
  exact hab e.1

/-- An `items_within_member` keyword that `itemsWithinMemberLit` gives has distinct `list` names. -/
theorem itemsWithinMemberLit_nodup {lit : Value} {ps : List (String × String)}
    (h : itemsWithinMemberLit lit = some (.itemsWithinMember ps)) : (ps.map Prod.fst).Nodup := by
  unfold itemsWithinMemberLit at h
  simp only [Option.bind_eq_bind, Option.bind_eq_some_iff] at h
  obtain ⟨_, -, ps', -, h⟩ := h
  split at h
  · simp only [Option.pure_def, Option.some.injEq, Keyword.itemsWithinMember.injEq] at h
    subst h; assumption
  · simp at h

/-- An `items_within_member` keyword that `Keyword.ofFile` gives is `itemsWithinMemberLit`'s. -/
theorem ofFile_itemsWithinMember {kw : String} {lit : Value} {ps : List (String × String)}
    (h : Keyword.ofFile kw lit = some (.itemsWithinMember ps)) : itemsWithinMemberLit lit = some (.itemsWithinMember ps) := by
  unfold Keyword.ofFile at h
  split at h <;> (try split at h) <;>
    simp_all [Option.bind_eq_some_iff, nullOnlyWhenEqualsLit, keysByValueOfLit, itemsApartLit,
      nonemptyWhenNonemptyLit, fixedOrOneListLit, oneKeyOfLit]

/-- `ofFile_tails_distinct`: no two hits on one value of a keyword of rank 18 to 22 that `Keyword.ofFile` gives have
    one tail; so at one place a row of such a keyword gives no refusal twice. -/
theorem ofFile_tails_distinct (kw : String) (lit : Value) (k : Keyword) (h : Keyword.ofFile kw lit = some k)
    (hk : k.aboveSeventeen = true) (v : Value) : (hits k v).Pairwise (fun x y => x.tail ≠ y.tail) := by
  cases k
  case itemsWithinMember ps =>
    exact hits_itemsWithinMember_tails ps v (itemsWithinMemberLit_nodup (ofFile_itemsWithinMember h))
  case itemsApart a c bs =>
    cases v <;> simp only [hits, List.Pairwise.nil]
    exact itemHits_tails _ _ _
  case nonemptyWhenNonempty a b =>
    cases v <;> simp only [hits, List.Pairwise.nil]
    split <;> simp
  case oneKeyOf ks =>
    cases v <;> simp only [hits, hit, List.Pairwise.nil]
    split <;> simp
  case fixedOrOneList s k lo hi =>
    simp only [hits, hit]
    split <;> simp
  all_goals simp [Keyword.aboveSeventeen] at hk

/-! ## Evaluated examples, checked by the kernel -/

/-- Five rows of the examples. -/
def exRows : List Row :=
  [⟨[], .jsonType [.object], "json_type", 1, "[\"object\"]"⟩,
   ⟨[], .hasKey "app", "has_key", 4, "\"app\""⟩,
   ⟨[], .keysWithin ["app", "items", "mode"], "keys_within", 5, "[\"app\",\"items\",\"mode\"]"⟩,
   ⟨[.name "mode"], .memberOf [.str "a", .str "b"], "member_of", 3, "[\"a\",\"b\"]"⟩,
   ⟨[.name "items", .everyItem], .matches .identifier_64, "matches", 11, "\"identifier_64\""⟩]

/-- A declaration that meets every row of `exRows`. -/
def exGood : Value := .obj [("app", .str "x"), ("mode", .str "a"), ("items", .arr [.str "f", .str "g"])]

example : wellFormed exRows := by
  refine ⟨?_, ?_, ?_⟩ <;> simp [exRows, Keyword.rank, Step.isEveryMember]

/-- Each row of `exRows` is `rowOf` of a rows file's row: the file's `at` becomes `steps` (the last row's `items`
    and every item), the keyword gives `name` and `rank`, the literal's canonical text is `expected`. -/
example : rowOf ⟨[], "json_type", .arr [.str "object"], "x"⟩ = some (exRows[0]'(by decide)) ∧
    rowOf ⟨[], "has_key", .str "app", "x"⟩ = some (exRows[1]'(by decide)) ∧
    rowOf ⟨[], "keys_within", .arr [.str "app", .str "items", .str "mode"], "x"⟩ = some (exRows[2]'(by decide)) ∧
    rowOf ⟨[.name "mode"], "member_of", .arr [.str "a", .str "b"], "x"⟩ = some (exRows[3]'(by decide)) ∧
    rowOf ⟨[.name "items", .everyItem], "matches", .str "identifier_64", "x"⟩ = some (exRows[4]'(by decide)) :=
  ⟨rfl, rfl, rfl, rfl, rfl⟩

example : check exGood exRows = [] :=
  check_eq_of _ _ (fun _ => none) _ (by decide +kernel) (by decide +kernel) (by decide +kernel)

/-- `exGood` without its required member `app`. -/
example : check (.obj [("mode", .str "a"), ("items", .arr [.str "f", .str "g"])]) exRows =
    [{ pointer := [.name "app"], rank := 4, keyword := "has_key", expected := "\"app\"", actualType := none,
       member := none, memberCut := false }] :=
  check_eq_of _ _ (fun _ => none) _ (by decide +kernel) (by decide +kernel) (by decide +kernel)

/-- `exGood` with `mode` outside its member set. -/
example : check (.obj [("app", .str "x"), ("mode", .str "c"), ("items", .arr [.str "f", .str "g"])]) exRows =
    [{ pointer := [.name "mode"], rank := 3, keyword := "member_of", expected := "[\"a\",\"b\"]",
       actualType := some .string, member := none, memberCut := false }] :=
  check_eq_of _ _ (fun _ => none) _ (by decide +kernel) (by decide +kernel) (by decide +kernel)

/-- `exGood` with a final newline on the second item, which `identifier_64` refuses. -/
example : check (.obj [("app", .str "x"), ("mode", .str "a"), ("items", .arr [.str "f", .str "g\n"])]) exRows =
    [{ pointer := [.name "items", .index 1], rank := 11, keyword := "matches", expected := "\"identifier_64\"",
       actualType := some .string, member := none, memberCut := false }] :=
  check_eq_of _ _ (fun _ => none) _ (by decide +kernel) (by decide +kernel) (by decide +kernel)

/-- The two refusals of the long-name example. -/
def exLong : List DRefusal :=
  [{ pointer := [], rank := 5, keyword := "keys_within", expected := "[\"app\",\"items\",\"mode\"]",
     actualType := some .null, member := some (String.ofList (List.replicate 64 'z')), memberCut := true },
   { pointer := [.name "app"], rank := 4, keyword := "has_key", expected := "\"app\"", actualType := none,
     member := none, memberCut := false }]

/-- An unknown member with a name of 70 bytes and a missing member, in the order: the pointer, then the rank; the
    name is cut to 64 bytes in `member`. -/
example : check (.obj [("mode", .str "a"), (String.ofList (List.replicate 70 'z'), .null)]) exRows = exLong :=
  check_eq_of _ _ (fun r => if r.memberCut then some (String.ofList (List.replicate 70 'z')) else none) _
    (by decide +kernel) (by decide +kernel) (by decide +kernel)

/-- A pointer name of `keys_by_value_of` that no step of the row's `at` holds (`Keyword.tailNames`). -/
example : check (.obj [("t", .str "v")]) [⟨[], .keysByValueOf "t" [("v", (["q"], ["t", "q"]))], "keys_by_value_of", 7, "x"⟩] =
    [{ pointer := [.name "q"], rank := 7, keyword := "keys_by_value_of", expected := "x", actualType := none,
       member := none, memberCut := false }] :=
  check_eq_of _ _ (fun _ => none) _ (by decide +kernel) (by decide +kernel) (by decide +kernel)

/-- A pointer name of `null_only_when_equals` that no step of the row's `at` holds (`Keyword.tailNames`). -/
example : check (.obj [("a", .null)]) [⟨[], .nullOnlyWhenEquals "a" "b" (.str "z"), "null_only_when_equals", 8, "x"⟩] =
    [{ pointer := [.name "a"], rank := 8, keyword := "null_only_when_equals", expected := "x", actualType := some .null,
       member := none, memberCut := false }] :=
  check_eq_of _ _ (fun _ => none) _ (by decide +kernel) (by decide +kernel) (by decide +kernel)

/-- Two records of one row at one object holding the name `k` twice. -/
def exTwice1 : DKeyed :=
  { refusal := { pointer := [], rank := 5, keyword := "keys_within", expected := "[]", actualType := some .integer,
                 member := some "k", memberCut := false },
    memberWhole := some "k" }
def exTwice2 : DKeyed := { exTwice1 with refusal := { exTwice1.refusal with actualType := some .string } }

/-- Without `KeysDistinct`, `check_antisymm` does not hold: an object holding the name `k` twice gives two records
    of one row with one pointer, one rank and one member name that differ in `actualType`. -/
example : ¬ (∀ x ∈ ordered (.obj [("k", .int "1"), ("k", .str "s")]) [⟨[], .keysWithin [], "keys_within", 5, "[]"⟩],
    ∀ y ∈ ordered (.obj [("k", .int "1"), ("k", .str "s")]) [⟨[], .keysWithin [], "keys_within", 5, "[]"⟩],
    refusalLe x y = true → refusalLe y x = true → x = y) := by
  intro h
  have := h exTwice1 (by rw [ordered_eq_mergeSort, List.mem_mergeSort]; decide +kernel)
    exTwice2 (by rw [ordered_eq_mergeSort, List.mem_mergeSort]; decide +kernel) (by decide +kernel) (by decide +kernel)
  exact absurd this (by decide +kernel)

/-- For 15 of the 24 named patterns (those whose definition uses no `String.splitOn`), one string it admits. -/
def exSamples : List (Pattern × String) :=
  [(.identifier_64, "a"), (.identifier_128, "a"), (.name_dot_hyphen_64, "a"), (.label_128, "a"),
   (.unrooted_no_backslash, "a"), (.starts_with_slash, "/"), (.label_64, "a"), (.label_plus_64, "a"),
   (.digits, "1"), (.version_text_64, "1"), (.rooted_no_space_256, "/"), (.name_dot_hyphen_1_64, "a"),
   (.name_colon_64, "a"), (.lower_identifier_32, "a"), (.upper_identifier_64, "A")]

/-- Each pattern of `exSamples` admits its string and refuses it with a final newline. -/
example : exSamples.all (fun (p, s) => p.admits s && !p.admits (s ++ "\n")) = true := by decide +kernel

/-- Five rows of the examples below, one of each keyword of rank 18 to 22. -/
def exShared : List Row :=
  [⟨[], .itemsWithinMember [("session_elevation_keys", "session_state_keys"), ("second_factor_keys", "session_state_keys")], "items_within_member", 18, "[{\"list\":\"session_elevation_keys\",\"of\":\"session_state_keys\"},{\"list\":\"second_factor_keys\",\"of\":\"session_state_keys\"}]"⟩,
   ⟨[], .itemsApart "second_factor_keys" "session_state_keys" ["session_identity_key", "session_elevation_keys"], "items_apart", 19, "{\"apart\":[\"session_identity_key\",\"session_elevation_keys\"],\"list\":\"second_factor_keys\",\"within\":\"session_state_keys\"}"⟩,
   ⟨[], .nonemptyWhenNonempty "elevation_writers" "session_elevation_keys", "nonempty_when_nonempty", 20, "{\"member\":\"elevation_writers\",\"when\":\"session_elevation_keys\"}"⟩,
   ⟨[.name "guards", .everyItem, .name "library"], .oneKeyOf ["version", "range"], "one_key_of", 21, "[\"version\",\"range\"]"⟩,
   ⟨[.name "declared_handoffs", .everyItem, .name "effect"], .fixedOrOneList "no_routes" "routes" 1 3, "fixed_or_one_list", 22, "{\"fixed\":\"no_routes\",\"max\":3,\"member\":\"routes\",\"min\":1}"⟩]

/-- The fourth row of `exShared` is `rowOf` of a rows file's row: the literal's canonical text is `expected`. For the
    first three, `Keyword.ofFile` gives the row's keyword and `rowOf` its name and rank; their `expected` is written
    for the examples and not stated to be `rowOf`'s, since `rfl` does not reduce the canonical text of an object of
    two or more members (its sort). The fifth's literal holds two integers, read by `String.toInt?`, which `rfl` does
    not reduce either, so the fifth row is written for the examples whole. -/
example : Keyword.ofFile "items_within_member" (.arr [.obj [("list", .str "session_elevation_keys"), ("of", .str "session_state_keys")], .obj [("list", .str "second_factor_keys"), ("of", .str "session_state_keys")]]) = some (exShared[0]'(by decide)).kw ∧
    Keyword.ofFile "items_apart" (.obj [("list", .str "second_factor_keys"), ("within", .str "session_state_keys"), ("apart", .arr [.str "session_identity_key", .str "session_elevation_keys"])]) = some (exShared[1]'(by decide)).kw ∧
    Keyword.ofFile "nonempty_when_nonempty" (.obj [("member", .str "elevation_writers"), ("when", .str "session_elevation_keys")]) = some (exShared[2]'(by decide)).kw ∧
    rowOf ⟨[.name "guards", .everyItem, .name "library"], "one_key_of", .arr [.str "version", .str "range"], "x"⟩ = some (exShared[3]'(by decide)) :=
  ⟨rfl, rfl, rfl, rfl⟩

/-- The name and the rank `rowOf` gives for the first three rows of `exShared`. -/
example : (rowOf ⟨[], "items_within_member", .arr [.obj [("list", .str "session_elevation_keys"), ("of", .str "session_state_keys")], .obj [("list", .str "second_factor_keys"), ("of", .str "session_state_keys")]], "x"⟩).map (fun r => (r.name, r.rank)) = some ("items_within_member", 18) ∧
    (rowOf ⟨[], "items_apart", .obj [("list", .str "second_factor_keys"), ("within", .str "session_state_keys"), ("apart", .arr [.str "session_identity_key", .str "session_elevation_keys"])], "x"⟩).map (fun r => (r.name, r.rank)) = some ("items_apart", 19) ∧
    (rowOf ⟨[], "nonempty_when_nonempty", .obj [("member", .str "elevation_writers"), ("when", .str "session_elevation_keys")], "x"⟩).map (fun r => (r.name, r.rank)) = some ("nonempty_when_nonempty", 20) :=
  ⟨rfl, rfl, rfl⟩

/-- The three conditions hold of the five rows: one row of each rank at each `at`, no every-member step. -/
example : wellFormed exShared := by
  refine ⟨?_, ?_, ?_⟩ <;> simp [exShared, Keyword.rank, Step.isEveryMember]

/-- `items_within_member` and `items_apart` at the root: an item outside `session_state_keys` is refused by the
    first; an item inside it that equals `session_identity_key` or an item of `session_elevation_keys` by the second,
    once. In `check` the refusals stand in the order `refusalLe`: the pointer first, so the list's second pair
    (`second_factor_keys`) comes before its first. -/
example : check (.obj [("session_identity_key", .str "b"), ("session_state_keys", .arr [.str "a", .str "b"]), ("session_elevation_keys", .arr [.str "a", .str "c"]), ("second_factor_keys", .arr [.str "b", .str "d", .str "a"])]) exShared =
    [{ pointer := [.name "second_factor_keys", .index 0], rank := 19, keyword := "items_apart", expected := "{\"apart\":[\"session_identity_key\",\"session_elevation_keys\"],\"list\":\"second_factor_keys\",\"within\":\"session_state_keys\"}", actualType := some .string, member := none, memberCut := false },
     { pointer := [.name "second_factor_keys", .index 1], rank := 18, keyword := "items_within_member", expected := "[{\"list\":\"session_elevation_keys\",\"of\":\"session_state_keys\"},{\"list\":\"second_factor_keys\",\"of\":\"session_state_keys\"}]", actualType := some .string, member := none, memberCut := false },
     { pointer := [.name "second_factor_keys", .index 2], rank := 19, keyword := "items_apart", expected := "{\"apart\":[\"session_identity_key\",\"session_elevation_keys\"],\"list\":\"second_factor_keys\",\"within\":\"session_state_keys\"}", actualType := some .string, member := none, memberCut := false },
     { pointer := [.name "session_elevation_keys", .index 1], rank := 18, keyword := "items_within_member", expected := "[{\"list\":\"session_elevation_keys\",\"of\":\"session_state_keys\"},{\"list\":\"second_factor_keys\",\"of\":\"session_state_keys\"}]", actualType := some .string, member := none, memberCut := false }] :=
  check_eq_of _ _ (fun _ => none) _ (by decide +kernel) (by decide +kernel) (by decide +kernel)

/-- `items_apart` gives no refusal for an item outside its `within` list: the value of `session_identity_key`
    is not among `session_state_keys`, and `second_factor_keys` holds that one value. The first keyword refuses the
    item (it is outside the list it must be within); `items_apart` does not, though the item equals
    `session_identity_key`, since it is outside `session_state_keys`. The one refusal is the first keyword's. -/
example : check (.obj [("session_identity_key", .str "b"), ("session_state_keys", .arr [.str "a"]), ("second_factor_keys", .arr [.str "b"])]) exShared =
    [{ pointer := [.name "second_factor_keys", .index 0], rank := 18, keyword := "items_within_member", expected := "[{\"list\":\"session_elevation_keys\",\"of\":\"session_state_keys\"},{\"list\":\"second_factor_keys\",\"of\":\"session_state_keys\"}]", actualType := some .string, member := none, memberCut := false }] :=
  check_eq_of _ _ (fun _ => none) _ (by decide +kernel) (by decide +kernel) (by decide +kernel)

/-- `nonempty_when_nonempty`: `session_elevation_keys` with an item and `elevation_writers` empty. -/
example : check (.obj [("session_state_keys", .arr [.str "a"]), ("session_elevation_keys", .arr [.str "a"]), ("elevation_writers", .arr [])]) exShared =
    [{ pointer := [.name "elevation_writers"], rank := 20, keyword := "nonempty_when_nonempty", expected := "{\"member\":\"elevation_writers\",\"when\":\"session_elevation_keys\"}", actualType := some .array, member := none, memberCut := false }] :=
  check_eq_of _ _ (fun _ => none) _ (by decide +kernel) (by decide +kernel) (by decide +kernel)

/-- `nonempty_when_nonempty`: `session_elevation_keys` and `elevation_writers` both empty; no refusal, since the
    `when` list holds no item. -/
example : check (.obj [("session_elevation_keys", .arr []), ("elevation_writers", .arr [])]) exShared = [] :=
  check_eq_of _ _ (fun _ => none) _ (by decide +kernel) (by decide +kernel) (by decide +kernel)

/-- `one_key_of` at each guard's `library`: neither name and both names refused; one of them admitted. -/
example : check (.obj [("guards", .arr [.obj [("library", .obj [("name", .str "x")])], .obj [("library", .obj [("name", .str "x"), ("version", .str "1"), ("range", .str ">=1")])], .obj [("library", .obj [("name", .str "x"), ("version", .str "1")])], .obj [("library", .obj [("name", .str "x"), ("range", .str ">=1")])]])]) exShared =
    [{ pointer := [.name "guards", .index 0, .name "library"], rank := 21, keyword := "one_key_of", expected := "[\"version\",\"range\"]", actualType := some .object, member := none, memberCut := false },
     { pointer := [.name "guards", .index 1, .name "library"], rank := 21, keyword := "one_key_of", expected := "[\"version\",\"range\"]", actualType := some .object, member := none, memberCut := false }] :=
  check_eq_of _ _ (fun _ => none) _ (by decide +kernel) (by decide +kernel) (by decide +kernel)

/-- `fixed_or_one_list` at each hand-off's `effect`, each test of the keyword shown by an item that fails that test
    alone: admitted are the fixed string and an object whose one member is `routes`, an array of 1 to 3 items
    (shown by one item and by three); refused are another string, an object whose `routes` holds one item and that
    has a second member (the second member alone), an object whose one member has another name and is an array of
    one item (the name alone), an object whose `routes` is empty (the lower bound alone) and one whose `routes`
    holds four items (the upper bound alone); null is in no refusal, not being this keyword's (left to a
    `json_type` row at the place, where the rows file holds one). -/
example : check (.obj [("declared_handoffs", .arr [.obj [("effect", .str "no_routes")], .obj [("effect", .obj [("routes", .arr [.int "1"])])], .obj [("effect", .obj [("routes", .arr [.int "1", .int "2", .int "3"])])], .obj [("effect", .str "other")], .obj [("effect", .obj [("routes", .arr [.int "1"]), ("x", .int "1")])], .obj [("effect", .obj [("x", .arr [.int "1"])])], .obj [("effect", .obj [("routes", .arr [])])], .obj [("effect", .obj [("routes", .arr [.int "1", .int "2", .int "3", .int "4"])])], .obj [("effect", .null)]])]) exShared =
    [{ pointer := [.name "declared_handoffs", .index 3, .name "effect"], rank := 22, keyword := "fixed_or_one_list", expected := "{\"fixed\":\"no_routes\",\"max\":3,\"member\":\"routes\",\"min\":1}", actualType := some .string, member := none, memberCut := false },
     { pointer := [.name "declared_handoffs", .index 4, .name "effect"], rank := 22, keyword := "fixed_or_one_list", expected := "{\"fixed\":\"no_routes\",\"max\":3,\"member\":\"routes\",\"min\":1}", actualType := some .object, member := none, memberCut := false },
     { pointer := [.name "declared_handoffs", .index 5, .name "effect"], rank := 22, keyword := "fixed_or_one_list", expected := "{\"fixed\":\"no_routes\",\"max\":3,\"member\":\"routes\",\"min\":1}", actualType := some .object, member := none, memberCut := false },
     { pointer := [.name "declared_handoffs", .index 6, .name "effect"], rank := 22, keyword := "fixed_or_one_list", expected := "{\"fixed\":\"no_routes\",\"max\":3,\"member\":\"routes\",\"min\":1}", actualType := some .object, member := none, memberCut := false },
     { pointer := [.name "declared_handoffs", .index 7, .name "effect"], rank := 22, keyword := "fixed_or_one_list", expected := "{\"fixed\":\"no_routes\",\"max\":3,\"member\":\"routes\",\"min\":1}", actualType := some .object, member := none, memberCut := false }] :=
  check_eq_of _ _ (fun _ => none) _ (by decide +kernel) (by decide +kernel) (by decide +kernel)

/-- `items_apart` refuses an item only where it equals a value of an `apart` member: the root of the example above
    with one more item, "e", in `session_state_keys` and in `second_factor_keys`. "e" is inside the `within` list and
    equals neither `session_identity_key` nor an item of `session_elevation_keys`, so it is in no refusal, and the four
    refusals are those of the example above. -/
example : check (.obj [("session_identity_key", .str "b"), ("session_state_keys", .arr [.str "a", .str "b", .str "e"]), ("session_elevation_keys", .arr [.str "a", .str "c"]), ("second_factor_keys", .arr [.str "b", .str "d", .str "a", .str "e"])]) exShared =
    [{ pointer := [.name "second_factor_keys", .index 0], rank := 19, keyword := "items_apart", expected := "{\"apart\":[\"session_identity_key\",\"session_elevation_keys\"],\"list\":\"second_factor_keys\",\"within\":\"session_state_keys\"}", actualType := some .string, member := none, memberCut := false },
     { pointer := [.name "second_factor_keys", .index 1], rank := 18, keyword := "items_within_member", expected := "[{\"list\":\"session_elevation_keys\",\"of\":\"session_state_keys\"},{\"list\":\"second_factor_keys\",\"of\":\"session_state_keys\"}]", actualType := some .string, member := none, memberCut := false },
     { pointer := [.name "second_factor_keys", .index 2], rank := 19, keyword := "items_apart", expected := "{\"apart\":[\"session_identity_key\",\"session_elevation_keys\"],\"list\":\"second_factor_keys\",\"within\":\"session_state_keys\"}", actualType := some .string, member := none, memberCut := false },
     { pointer := [.name "session_elevation_keys", .index 1], rank := 18, keyword := "items_within_member", expected := "[{\"list\":\"session_elevation_keys\",\"of\":\"session_state_keys\"},{\"list\":\"second_factor_keys\",\"of\":\"session_state_keys\"}]", actualType := some .string, member := none, memberCut := false }] :=
  check_eq_of _ _ (fun _ => none) _ (by decide +kernel) (by decide +kernel) (by decide +kernel)

/-- `items_within_member` where the `of` member is absent: every item of the `list` is refused. `items_apart` gives
    no refusal there, since no item is inside an absent `within` list. -/
example : check (.obj [("second_factor_keys", .arr [.str "a", .str "b"])]) exShared =
    [{ pointer := [.name "second_factor_keys", .index 0], rank := 18, keyword := "items_within_member", expected := "[{\"list\":\"session_elevation_keys\",\"of\":\"session_state_keys\"},{\"list\":\"second_factor_keys\",\"of\":\"session_state_keys\"}]", actualType := some .string, member := none, memberCut := false },
     { pointer := [.name "second_factor_keys", .index 1], rank := 18, keyword := "items_within_member", expected := "[{\"list\":\"session_elevation_keys\",\"of\":\"session_state_keys\"},{\"list\":\"second_factor_keys\",\"of\":\"session_state_keys\"}]", actualType := some .string, member := none, memberCut := false }] :=
  check_eq_of _ _ (fun _ => none) _ (by decide +kernel) (by decide +kernel) (by decide +kernel)

/-- `fixed_or_one_list`: an object whose one member has the name given and a value that is not an array is refused
    (the array test alone). -/
example : check (.obj [("declared_handoffs", .arr [.obj [("effect", .obj [("routes", .int "1")])]])]) exShared =
    [{ pointer := [.name "declared_handoffs", .index 0, .name "effect"], rank := 22, keyword := "fixed_or_one_list", expected := "{\"fixed\":\"no_routes\",\"max\":3,\"member\":\"routes\",\"min\":1}", actualType := some .object, member := none, memberCut := false }] :=
  check_eq_of _ _ (fun _ => none) _ (by decide +kernel) (by decide +kernel) (by decide +kernel)

/-- A literal of `items_within_member` in which a `list` name stands twice gives no keyword, so no row. -/
example : Keyword.ofFile "items_within_member" (.arr [.obj [("list", .str "a"), ("of", .str "s")], .obj [("list", .str "b"), ("of", .str "s")], .obj [("list", .str "a"), ("of", .str "t")]]) = none ∧
    rowOf ⟨[], "items_within_member", .arr [.obj [("list", .str "a"), ("of", .str "s")], .obj [("list", .str "b"), ("of", .str "s")], .obj [("list", .str "a"), ("of", .str "t")]], "x"⟩ = none := by
  decide +kernel

/-- REQUIRED of a `one_key_of` row, as the distinct `list` names of `items_within_member` are: the keyword
    `Keyword.ofFile` gives holds at least two names and no name twice; a literal with one name, or a name twice,
    gives no keyword, so no row. -/
example (lit : Value) (ks : List String) (h : Keyword.ofFile "one_key_of" lit = some (.oneKeyOf ks)) :
    2 ≤ ks.length ∧ ks.Nodup := by
  simp only [Keyword.ofFile, oneKeyOfLit, bind, Option.bind_eq_some_iff] at h
  obtain ⟨a, -, h⟩ := h
  by_cases c : 2 ≤ a.length ∧ a.Nodup
  · simp only [c, and_self, ite_true, pure, Option.some.injEq, Keyword.oneKeyOf.injEq] at h; subst h; exact c
  · simp [c] at h
example : Keyword.ofFile "one_key_of" (.arr [.str "a"]) = none ∧
    rowOf ⟨[], "one_key_of", .arr [.str "a", .str "b", .str "a"], "x"⟩ = none := by
  decide +kernel

/-- REQUIRED of a `fixed_or_one_list` row, as the distinct `list` names of `items_within_member` are: the keyword
    `Keyword.ofFile` gives comes from an object of four members and has `min` at most `max`; a literal with another
    member, or `min` above `max`, gives no keyword, so no row. -/
example (lit : Value) (s k : String) (lo hi : Nat)
    (h : Keyword.ofFile "fixed_or_one_list" lit = some (.fixedOrOneList s k lo hi)) :
    lo ≤ hi ∧ ∃ m, lit = .obj m ∧ m.length = 4 := by
  simp only [Keyword.ofFile, fixedOrOneListLit, bind, Option.bind_eq_some_iff] at h
  obtain ⟨s', -, k', -, lo', -, hi', -, m, hm, h⟩ := h
  by_cases c : m.length = 4 ∧ lo' ≤ hi'
  · simp only [c, and_self, ite_true] at h
    simp only [pure, Option.some.injEq, Keyword.fixedOrOneList.injEq] at h
    obtain ⟨-, -, rfl, rfl⟩ := h
    refine ⟨c.2, m, ?_, c.1⟩
    cases lit <;> simp_all
  · simp [c] at h

end Assure.DeclCheck
