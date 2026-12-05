/-
M-GIN-CLIENTIP: gin's choice of the client address, `(*gin.Context).ClientIP` of the Go package
`github.com/gin-gonic/gin` at release v1.10.0.

Text is its bytes (`List Nat`). An IPv4 address is a `Nat` below 2 to the 32, the first byte the highest; a network
is a pair of an address and a prefix length. The node has no parameter. Of the eleven Go standard-library calls
the cited lines make, the file defines eight, each exact on the domain `inDomain`: the method Get of http.Header
(`headerGet`, with `canonicalKey` for textproto.CanonicalMIMEHeaderKey), strings.TrimSpace (`trimSpace`),
strings.Split (`splitOn`), net.SplitHostPort (`splitHostPort`), net.ParseIP (`parseIPv4`), the method String of
net.IP (`ipString`), net.ParseCIDR (`parseCIDR`) and the method Contains of net.IPNet (`inNet`). Of the other three,
log.Println has no definition here, strings.Contains is the library's own list function `List.contains`, and the
four-byte conversion net.IP.To4 is inside `parseIPv4`. `ClientIPs` is the Prop, `clientIP` the program, and
`clientIP_iff` joins them.
-/

namespace Assure.GinClientIP

/-- The settings of the engine that `ClientIP` reads, as the caller sets them on the engine `New` returns. -/
structure Engine where
  trustedPlatform : List Nat                    -- the field TrustedPlatform, its bytes
  appEngine : Bool                              -- the field AppEngine
  forwardedByClientIP : Bool                    -- the field ForwardedByClientIP
  remoteIPHeaders : Option (List (List Nat))    -- the field RemoteIPHeaders; none where it is nil
  trustedProxies : Option (List (List Nat))     -- the argument of the one call of SetTrustedProxies; none where there is no call
  deriving Repr, DecidableEq

/-- The two fields of the request that `ClientIP` reads. -/
structure Request where
  remoteAddr : List Nat                         -- the field RemoteAddr, its bytes
  header : List (List Nat × List (List Nat))    -- the map Header: each key's bytes with its values
  deriving Repr, DecidableEq

/-! ## The standard-library definitions -/

/-- A lookup: the first row whose key equals the question; no row, no answer. This node has no recorded
    table; `headerGet` reads the request's header map through it. -/
def ask {K A : Type} [DecidableEq K] : List (K × A) → K → Option A
  | [], _ => none
  | (k', a) :: r, k => if k' = k then some a else ask r k

/-- The bytes strings.TrimSpace drops from either end of ASCII text: tab, line feed, vertical tab, form feed,
    carriage return and space. -/
def isSpace (b : Nat) : Bool := b == 32 || (9 ≤ b && b ≤ 13)

/-- strings.TrimSpace on ASCII text. -/
def trimSpace (s : List Nat) : List Nat :=
  ((s.dropWhile isSpace).reverse.dropWhile isSpace).reverse

/-- strings.Split with a one-byte separator: the parts between the separators, in order; the empty text
    gives one empty part. -/
def splitOn (sep : Nat) : List Nat → List (List Nat)
  | [] => [[]]
  | b :: r =>
    match splitOn sep r with
    | [] => [[b]]
    | w :: ws => if b = sep then [] :: w :: ws else (b :: w) :: ws

/-- An ASCII decimal digit. -/
def isDigit (b : Nat) : Bool := 48 ≤ b && b ≤ 57

/-- The value of decimal digits, read from the left onto an accumulator. -/
def decValue : List Nat → Nat → Nat
  | [], acc => acc
  | b :: r, acc => decValue r (acc * 10 + (b - 48))

/-- One field of an IPv4 address as net.ParseIP reads it: one or more digits, no leading zero unless the field
    is the one digit 0, and a value of at most 255. -/
def octet (f : List Nat) : Option Nat :=
  if f ≠ [] ∧ f.all isDigit = true ∧ (f.length = 1 ∨ f.head? ≠ some 48) ∧ decValue f 0 ≤ 255 then
    some (decValue f 0)
  else none

/-- net.ParseIP on text that holds no ':': four fields split at '.', each an `octet`; the address as a
    32-bit number, or none where net.ParseIP returns nil. -/
def parseIPv4 (s : List Nat) : Option Nat :=
  match splitOn 46 s with
  | [a, b, c, d] =>
    match octet a, octet b, octet c, octet d with
    | some a, some b, some c, some d => some (((a * 256 + b) * 256 + c) * 256 + d)
    | _, _, _, _ => none
  | _ => none

/-- A number in decimal, as ASCII bytes. -/
def decimal (n : Nat) : List Nat := (Nat.toDigits 10 n).map Char.toNat

/-- The method String of an IPv4 address: its four bytes in decimal, joined by '.'. -/
def ipString (n : Nat) : List Nat :=
  decimal (n / 16777216 % 256) ++ [46] ++ decimal (n / 65536 % 256) ++ [46] ++
  decimal (n / 256 % 256) ++ [46] ++ decimal (n % 256)

/-- textproto.CanonicalMIMEHeaderKey on letters, digits and '-': a letter at the start or after '-' upper
    case, every other letter lower case. The flag says the next letter is upper case. -/
def canonStep : Bool → List Nat → List Nat
  | _, [] => []
  | up, c :: r =>
    let c' := if up && 97 ≤ c && c ≤ 122 then c - 32 else if !up && 65 ≤ c && c ≤ 90 then c + 32 else c
    c' :: canonStep (c' == 45) r

/-- The canonical form of a header name. -/
def canonicalKey (k : List Nat) : List Nat := canonStep true k

/-- http.Header's method Get: the first value under the canonical form of the name, or the empty text where
    the map has no such key or the key has no value. -/
def headerGet (h : List (List Nat × List (List Nat))) (name : List Nat) : List Nat :=
  match ask h (canonicalKey name) with
  | some (v :: _) => v
  | _ => []

/-- net.SplitHostPort on text that holds no '[' and no ']': the host before the last ':' and the port after
    it; none, the split's error, where there is no ':' or the host holds one. -/
def splitHostPort (s : List Nat) : Option (List Nat × List Nat) :=
  match splitOn 58 s with
  | [h, p] => some (h, p)
  | _ => none

/-- The text before the first occurrence of a byte, and the text after it. -/
def cutFirst (sep : Nat) : List Nat → List Nat × List Nat
  | [] => ([], [])
  | b :: r =>
    if b = sep then ([], r)
    else
      match cutFirst sep r with
      | (x, y) => (b :: x, y)

/-- net.ParseCIDR on text that holds no ':': an IPv4 address before the first '/', and after it one or more
    digits whose value is at most 32 (a leading zero allowed); the address and the prefix length, or none
    where it returns an error. -/
def parseCIDR (s : List Nat) : Option (Nat × Nat) :=
  if s.contains 47 then
    match parseIPv4 (cutFirst 47 s).1 with
    | some n =>
      if (cutFirst 47 s).2 ≠ [] ∧ (cutFirst 47 s).2.all isDigit = true ∧ decValue (cutFirst 47 s).2 0 ≤ 32 then
        some (n, decValue (cutFirst 47 s).2 0)
      else none
    | none => none
  else none

/-- The method Contains of the IPv4 network that net.ParseCIDR made, on an IPv4 address: the two agree in the
    first bits the prefix length counts. -/
def inNet (ip : Nat) (p : Nat × Nat) : Bool :=
  ip / 2 ^ (32 - p.2) == p.1 / 2 ^ (32 - p.2)

/-- The suffix `/32` that prepareTrustedCIDRs appends to an IPv4 entry, as bytes. -/
def suffix32 : List Nat := [47, 51, 50]

/-- Clause 6 as a function: one entry of the argument of SetTrustedProxies as prepareTrustedCIDRs reads it. -/
def parseEntry (e : List Nat) : Option (Nat × Nat) :=
  -- gin.go 410: an entry holding no '/' is an address
  if e.contains 47 then
    -- gin.go 423-426: an entry holding a '/' goes to net.ParseCIDR as it is
    parseCIDR e
  else
    -- gin.go 411-414 and 494-504: parseIP, whose nil is the parse error
    match parseIPv4 e with
    | none => none
    -- gin.go 416-418: a 4-byte address gains the suffix /32, then net.ParseCIDR reads it (423-426)
    | some _ => parseCIDR (e ++ suffix32)

/-- Clause 6 as a function: the networks prepareTrustedCIDRs leaves set, in order, up to the first entry that
    does not parse. -/
def trustedNets : List (List Nat) → List (Nat × Nat)
  | [] => []
  | e :: rest =>
    match parseEntry e with
    -- gin.go 413 and 425: the error returns the networks appended so far, and 452-453 stores them
    | none => []
    -- gin.go 427: the network is appended and the loop goes on
    | some n => n :: trustedNets rest

/-- Clause 5 as a function: whether isTrustedProxy holds of an IPv4 address. With no call of
    SetTrustedProxies the engine keeps New's two default networks, the first of which holds every IPv4
    address. -/
def isTrusted (proxies : Option (List (List Nat))) (ip : Nat) : Bool :=
  match proxies with
  -- gin.go 33-42 and 211: 0.0.0.0/0 contains every IPv4 address
  | none => true
  -- gin.go 440-443, 451-455 and 458-468: some stored network contains the address
  | some ps => (trustedNets ps).any (inNet ip)

/-- The header name of the AppEngine branch, X-Appengine-Remote-Addr, as bytes. -/
def appEngineHeader : List Nat :=
  [88, 45, 65, 112, 112, 101, 110, 103, 105, 110, 101, 45, 82, 101, 109, 111, 116, 101, 45, 65, 100, 100, 114]

/-! ## The program, from the control flow of context.go 802-846 and gin.go 471-490 -/

/-- `(*Context).RemoteIP` (context.go 840-846): the host of the trimmed remote address, or the empty text where
    the split fails. -/
def remoteIP (r : Request) : List Nat :=
  match splitHostPort (trimSpace r.remoteAddr) with
  | some (h, _) => h
  | none => []

/-- The loop of `validateHeader` (gin.go 476-488), over the items reversed: the head is the item read now, and
    the one item left is the first item of the value. -/
def readItems (proxies : Option (List (List Nat))) : List (List Nat) → Option (List Nat)
  | [] => none
  | [x] =>
    match parseIPv4 (trimSpace x) with
    | none => none
    | some _ => some (trimSpace x)
  | x :: y :: rest =>
    match parseIPv4 (trimSpace x) with
    | none => none
    | some a => if isTrusted proxies a then readItems proxies (y :: rest) else some (trimSpace x)

/-- `validateHeader` (gin.go 471-490): none for not valid, else the valid item's trimmed text. -/
def validateHeader (proxies : Option (List (List Nat))) (v : List Nat) : Option (List Nat) :=
  match v with
  | [] => none
  | _ :: _ => readItems proxies (splitOn 44 v).reverse

/-- The loop over `RemoteIPHeaders` (context.go 829-834): the first valid header's item. -/
def firstValid (proxies : Option (List (List Nat))) (h : List (List Nat × List (List Nat))) :
    List (List Nat) → Option (List Nat)
  | [] => none
  | n :: ns =>
    match validateHeader proxies (headerGet h n) with
    | some s => some s
    | none => firstValid proxies h ns

/-- context.go 804-809: the trusted platform's header, where the name is set and the value is not empty. -/
def platformAddr (e : Engine) (r : Request) : Option (List Nat) :=
  if e.trustedPlatform = [] then none
  else if headerGet r.header e.trustedPlatform = [] then none
  else some (headerGet r.header e.trustedPlatform)

/-- context.go 812-817: the AppEngine header, where the flag is set and the value is not empty. -/
def appEngineAddr (e : Engine) (r : Request) : Option (List Nat) :=
  if e.appEngine = true then
    if headerGet r.header appEngineHeader = [] then none
    else some (headerGet r.header appEngineHeader)
  else none

/-- `(*Context).ClientIP` (context.go 802-837). -/
def clientIP (e : Engine) (r : Request) : List Nat :=
  match platformAddr e r with
  | some a => a
  | none =>
    match appEngineAddr e r with
    | some a => a
    | none =>
      match parseIPv4 (remoteIP r) with
      | none => []
      | some ip =>
        if isTrusted e.trustedProxies ip && e.forwardedByClientIP then
          match e.remoteIPHeaders with
          | none => ipString ip
          | some ns =>
            match firstValid e.trustedProxies r.header ns with
            | some s => s
            | none => ipString ip
        else ipString ip

/-! ## The Prop, from the statement -/

/-- The networks a call of SetTrustedProxies leaves stored, for its argument, in order. -/
inductive StoredNets : List (List Nat) → List (Nat × Nat) → Prop
  /-- Clause 6: the empty argument stores no network. -/
  | nil : StoredNets [] []
  /-- Clause 6: an entry holding a '/' that net.ParseCIDR reads stores its network before the rest. -/
  | cidr (e : List Nat) (rest : List (List Nat)) (n : Nat × Nat) (ns : List (Nat × Nat)) :
      e.contains 47 = true → parseCIDR e = some n → StoredNets rest ns → StoredNets (e :: rest) (n :: ns)
  /-- Clause 6: an entry holding a '/' that net.ParseCIDR refuses ends the list. -/
  | cidrFails (e : List Nat) (rest : List (List Nat)) :
      e.contains 47 = true → parseCIDR e = none → StoredNets (e :: rest) []
  /-- Clause 6: an entry holding no '/' that parses as an IPv4 address is given the suffix /32, and the network
      net.ParseCIDR reads from that is stored before the rest. -/
  | addr (e : List Nat) (rest : List (List Nat)) (a : Nat) (n : Nat × Nat) (ns : List (Nat × Nat)) :
      e.contains 47 = false → parseIPv4 e = some a → parseCIDR (e ++ [47, 51, 50]) = some n →
      StoredNets rest ns → StoredNets (e :: rest) (n :: ns)
  /-- Clause 6: an entry holding no '/' that does not parse as an address ends the list. -/
  | addrFails (e : List Nat) (rest : List (List Nat)) :
      e.contains 47 = false → parseIPv4 e = none → StoredNets (e :: rest) []
  /-- Clause 6: an address whose /32 form net.ParseCIDR refuses ends the list. -/
  | addrCidrFails (e : List Nat) (rest : List (List Nat)) (a : Nat) :
      e.contains 47 = false → parseIPv4 e = some a → parseCIDR (e ++ [47, 51, 50]) = none →
      StoredNets (e :: rest) []

/-- When `isTrustedProxy` holds of an IPv4 address. -/
inductive Trusted : Option (List (List Nat)) → Nat → Prop
  /-- Clause 5: with no call of SetTrustedProxies, New's network 0.0.0.0/0 contains every IPv4 address. -/
  | noCall (ip : Nat) : Trusted none ip
  /-- Clause 5: after the call, an address is trusted when a stored network contains it. -/
  | stored (ps : List (List Nat)) (ns : List (Nat × Nat)) (n : Nat × Nat) (ip : Nat) :
      StoredNets ps ns → n ∈ ns → inNet ip n = true → Trusted (some ps) ip

/-- The reading of a header value's items, from the last to the first; the list is the items reversed, so its
    last element is the value's first item. `none` is not valid. -/
inductive Items (proxies : Option (List (List Nat))) : List (List Nat) → Option (List Nat) → Prop
  /-- Clause 10: the first item of the value, when it parses, is valid as its trimmed text. -/
  | oneParses (x : List Nat) (a : Nat) :
      parseIPv4 (trimSpace x) = some a → Items proxies [x] (some (trimSpace x))
  /-- Clause 9: the first item of the value, when it does not parse, ends the reading as not valid. -/
  | oneFails (x : List Nat) :
      parseIPv4 (trimSpace x) = none → Items proxies [x] none
  /-- Clause 9: a later item that does not parse ends the reading as not valid. -/
  | laterFails (x y : List Nat) (rest : List (List Nat)) :
      parseIPv4 (trimSpace x) = none → Items proxies (x :: y :: rest) none
  /-- Clause 10: a later item that parses and is not trusted is valid as its trimmed text. -/
  | laterUntrusted (x y : List Nat) (rest : List (List Nat)) (a : Nat) :
      parseIPv4 (trimSpace x) = some a → ¬ Trusted proxies a → Items proxies (x :: y :: rest) (some (trimSpace x))
  /-- Clause 10: a later item that parses and is trusted moves the reading to the item before it. -/
  | laterTrusted (x y : List Nat) (rest : List (List Nat)) (a : Nat) (o : Option (List Nat)) :
      parseIPv4 (trimSpace x) = some a → Trusted proxies a → Items proxies (y :: rest) o →
      Items proxies (x :: y :: rest) o

/-- What `validateHeader` gives for one header's value; `none` is not valid. -/
inductive HeaderValue (proxies : Option (List (List Nat))) : List Nat → Option (List Nat) → Prop
  /-- Clause 8: the empty text is not valid. -/
  | empty : HeaderValue proxies [] none
  /-- Clause 9: other text is split at every ',' and its items are read from the last to the first. -/
  | items (v : List Nat) (o : Option (List Nat)) :
      v ≠ [] → Items proxies (splitOn 44 v).reverse o → HeaderValue proxies v o

/-- The names in `RemoteIPHeaders`, tried in order; `none` where no listed header is valid. -/
inductive Names (proxies : Option (List (List Nat))) (h : List (List Nat × List (List Nat))) :
    List (List Nat) → Option (List Nat) → Prop
  /-- Clause 7: no name is left, and no header was valid. -/
  | nil : Names proxies h [] none
  /-- Clause 7: a valid header gives its address. -/
  | valid (n : List Nat) (ns : List (List Nat)) (s : List Nat) :
      HeaderValue proxies (headerGet h n) (some s) → Names proxies h (n :: ns) (some s)
  /-- Clause 7: a header that is not valid passes to the names after it. -/
  | next (n : List Nat) (ns : List (List Nat)) (o : Option (List Nat)) :
      HeaderValue proxies (headerGet h n) none → Names proxies h ns o → Names proxies h (n :: ns) o

/-- The remote host of clause 3. -/
inductive RemoteHost (r : Request) : List Nat → Prop
  /-- Clause 3: the host part of the trimmed remote address. -/
  | split (h p : List Nat) : splitHostPort (trimSpace r.remoteAddr) = some (h, p) → RemoteHost r h
  /-- Clause 3: the empty text where the split fails. -/
  | fails : splitHostPort (trimSpace r.remoteAddr) = none → RemoteHost r []

/-- Clauses 1 and 2 have not ended the call. -/
def Passed (e : Engine) (r : Request) : Prop :=
  (e.trustedPlatform = [] ∨ headerGet r.header e.trustedPlatform = []) ∧   -- clause 1
  (e.appEngine = false ∨ headerGet r.header appEngineHeader = [])          -- clause 2

/-- The text `ClientIP` returns, in eight constructors: `platform` for clause 1, `appEngine` for clause 2,
    `refused` for clauses 3 and 4, `forwarded` for clauses 7 to 10, and `untrusted`, `noForward`, `nilHeaders`
    and `noValidHeader` for the four cases of clause 11. -/
inductive ClientIPs (e : Engine) (r : Request) : List Nat → Prop
  /-- Clause 1: the trusted platform's header value. -/
  | platform :
      e.trustedPlatform ≠ [] → headerGet r.header e.trustedPlatform ≠ [] →
      ClientIPs e r (headerGet r.header e.trustedPlatform)
  /-- Clause 2: the AppEngine header's value. -/
  | appEngine :
      (e.trustedPlatform = [] ∨ headerGet r.header e.trustedPlatform = []) →
      e.appEngine = true → headerGet r.header appEngineHeader ≠ [] →
      ClientIPs e r (headerGet r.header appEngineHeader)
  /-- Clauses 3 and 4: a remote host that does not parse gives the empty text. -/
  | refused (h : List Nat) :
      Passed e r → RemoteHost r h → parseIPv4 h = none → ClientIPs e r []
  /-- Clauses 7 to 10: a trusted peer, the headers read, and a valid one found. -/
  | forwarded (h : List Nat) (ip : Nat) (ns : List (List Nat)) (s : List Nat) :
      Passed e r → RemoteHost r h → parseIPv4 h = some ip → Trusted e.trustedProxies ip →
      e.forwardedByClientIP = true → e.remoteIPHeaders = some ns →
      Names e.trustedProxies r.header ns (some s) → ClientIPs e r s
  /-- Clause 11: the remote address not trusted. -/
  | untrusted (h : List Nat) (ip : Nat) :
      Passed e r → RemoteHost r h → parseIPv4 h = some ip → ¬ Trusted e.trustedProxies ip →
      ClientIPs e r (ipString ip)
  /-- Clause 11: ForwardedByClientIP false. -/
  | noForward (h : List Nat) (ip : Nat) :
      Passed e r → RemoteHost r h → parseIPv4 h = some ip → Trusted e.trustedProxies ip →
      e.forwardedByClientIP = false → ClientIPs e r (ipString ip)
  /-- Clause 11: RemoteIPHeaders nil. -/
  | nilHeaders (h : List Nat) (ip : Nat) :
      Passed e r → RemoteHost r h → parseIPv4 h = some ip → Trusted e.trustedProxies ip →
      e.forwardedByClientIP = true → e.remoteIPHeaders = none → ClientIPs e r (ipString ip)
  /-- Clause 11: no listed header valid. -/
  | noValidHeader (h : List Nat) (ip : Nat) (ns : List (List Nat)) :
      Passed e r → RemoteHost r h → parseIPv4 h = some ip → Trusted e.trustedProxies ip →
      e.forwardedByClientIP = true → e.remoteIPHeaders = some ns →
      Names e.trustedProxies r.header ns none → ClientIPs e r (ipString ip)

/-- The one entry point: the call's arguments as plain data, and the text the call returns, which is all a
    caller sees. This node has no parameter, so the entry point is `some` of the program. -/
def clientIPRun (trustedPlatform : List Nat) (appEngine forwardedByClientIP : Bool)
    (remoteIPHeaders trustedProxies : Option (List (List Nat))) (remoteAddr : List Nat)
    (header : List (List Nat × List (List Nat))) : Option (List Nat) :=
  some (clientIP { trustedPlatform := trustedPlatform, appEngine := appEngine,
                   forwardedByClientIP := forwardedByClientIP, remoteIPHeaders := remoteIPHeaders,
                   trustedProxies := trustedProxies }
                 { remoteAddr := remoteAddr, header := header })

/-! ## The domain -/

/-- A header name whose canonical form the model states: ASCII letters, digits and '-' only. -/
def nameForm (s : List Nat) : Bool :=
  s.all (fun b => (48 ≤ b && b ≤ 57) || (65 ≤ b && b ≤ 90) || (97 ≤ b && b ≤ 122) || b == 45)

/-- ASCII text with no ':'. -/
def asciiNoColon (s : List Nat) : Bool := s.all (fun b => b < 128 && b != 58)

/-- No key of the header map stands twice, as in a Go map. -/
def keysDistinct : List (List Nat × List (List Nat)) → Bool
  | [] => true
  | (k, _) :: r => !(r.any (fun kv => decide (kv.1 = k))) && keysDistinct r

/-- The domain: the inputs for which agreement with the library is claimed and on which a counterexample counts.
    Read from the input alone. The trusted platform's name and each listed header name are ASCII letters, digits
    and '-'; each entry given to SetTrustedProxies is ASCII with no ':'; the remote address is ASCII with no '['
    and no ']'; no header key stands twice and each is bytes; every header value is ASCII with no ':'. The two
    flags are not bounded, and no length is. -/
def inDomain (trustedPlatform : List Nat) (_appEngine _forwardedByClientIP : Bool)
    (remoteIPHeaders trustedProxies : Option (List (List Nat))) (remoteAddr : List Nat)
    (header : List (List Nat × List (List Nat))) : Bool :=
  nameForm trustedPlatform &&
  (match remoteIPHeaders with
   | none => true
   | some ns => ns.all nameForm) &&
  (match trustedProxies with
   | none => true
   | some ps => ps.all asciiNoColon) &&
  remoteAddr.all (fun b => b < 128 && b != 91 && b != 93) &&
  keysDistinct header && header.all (fun kv => kv.1.all (fun b => b < 256)) &&
  header.all (fun kv => kv.2.all asciiNoColon)

/-! ## The helper relations agree with the program's functions -/

theorem parseEntry_slash (e : List Nat) (hc : e.contains 47 = true) : parseEntry e = parseCIDR e := by
  simp only [parseEntry, hc, ite_true]

theorem parseEntry_noSlash (e : List Nat) (hc : e.contains 47 = false) :
    parseEntry e = (match parseIPv4 e with
      | none => none
      | some _ => parseCIDR (e ++ [47, 51, 50])) := by
  simp only [parseEntry, hc, Bool.false_eq_true, ite_false, suffix32]

theorem storedNets_iff (ps : List (List Nat)) (ns : List (Nat × Nat)) :
    StoredNets ps ns ↔ trustedNets ps = ns := by
  constructor
  · intro h
    induction h with
    | nil => rfl
    | cidr e rest n ns hc hp _ ih => simp [trustedNets, parseEntry_slash e hc, hp, ih]
    | cidrFails e rest hc hp => simp [trustedNets, parseEntry_slash e hc, hp]
    | addr e rest a n ns hc ha hp _ ih => simp [trustedNets, parseEntry_noSlash e hc, ha, hp, ih]
    | addrFails e rest hc ha => simp [trustedNets, parseEntry_noSlash e hc, ha]
    | addrCidrFails e rest a hc ha hp => simp [trustedNets, parseEntry_noSlash e hc, ha, hp]
  · intro h
    subst h
    induction ps with
    | nil => exact StoredNets.nil
    | cons e rest ih =>
      cases hc : e.contains 47 with
      | true =>
        cases hp : parseCIDR e with
        | none =>
          have : trustedNets (e :: rest) = [] := by simp [trustedNets, parseEntry_slash e hc, hp]
          rw [this]; exact StoredNets.cidrFails e rest hc hp
        | some n =>
          have : trustedNets (e :: rest) = n :: trustedNets rest := by
            simp [trustedNets, parseEntry_slash e hc, hp]
          rw [this]; exact StoredNets.cidr e rest n _ hc hp ih
      | false =>
        cases ha : parseIPv4 e with
        | none =>
          have : trustedNets (e :: rest) = [] := by simp [trustedNets, parseEntry_noSlash e hc, ha]
          rw [this]; exact StoredNets.addrFails e rest hc ha
        | some a =>
          cases hp : parseCIDR (e ++ [47, 51, 50]) with
          | none =>
            have : trustedNets (e :: rest) = [] := by
              simp [trustedNets, parseEntry_noSlash e hc, ha, hp]
            rw [this]; exact StoredNets.addrCidrFails e rest a hc ha hp
          | some n =>
            have : trustedNets (e :: rest) = n :: trustedNets rest := by
              simp [trustedNets, parseEntry_noSlash e hc, ha, hp]
            rw [this]; exact StoredNets.addr e rest a n _ hc ha hp ih

theorem trusted_iff (p : Option (List (List Nat))) (ip : Nat) :
    Trusted p ip ↔ isTrusted p ip = true := by
  constructor
  · intro h
    cases h with
    | noCall => rfl
    | stored ps ns n ip hs hm hn =>
      rw [storedNets_iff] at hs
      subst hs
      simp only [isTrusted, List.any_eq_true]
      exact ⟨n, hm, hn⟩
  · intro h
    cases p with
    | none => exact Trusted.noCall ip
    | some ps =>
      simp only [isTrusted, List.any_eq_true] at h
      obtain ⟨n, hm, hn⟩ := h
      exact Trusted.stored ps _ n ip ((storedNets_iff _ _).mpr rfl) hm hn

theorem items_of_read (p : Option (List (List Nat))) (l : List (List Nat)) (hl : l ≠ []) :
    Items p l (readItems p l) := by
  induction l with
  | nil => exact absurd rfl hl
  | cons x t ih =>
    cases t with
    | nil =>
      cases ha : parseIPv4 (trimSpace x) with
      | none =>
        have : readItems p [x] = none := by simp [readItems, ha]
        rw [this]; exact Items.oneFails x ha
      | some a =>
        have : readItems p [x] = some (trimSpace x) := by simp [readItems, ha]
        rw [this]; exact Items.oneParses x a ha
    | cons y rest =>
      cases ha : parseIPv4 (trimSpace x) with
      | none =>
        have : readItems p (x :: y :: rest) = none := by simp [readItems, ha]
        rw [this]; exact Items.laterFails x y rest ha
      | some a =>
        cases ht : isTrusted p a with
        | true =>
          have : readItems p (x :: y :: rest) = readItems p (y :: rest) := by simp [readItems, ha, ht]
          rw [this]
          exact Items.laterTrusted x y rest a _ ha ((trusted_iff p a).mpr ht) (ih (by simp))
        | false =>
          have : readItems p (x :: y :: rest) = some (trimSpace x) := by simp [readItems, ha, ht]
          rw [this]
          refine Items.laterUntrusted x y rest a ha ?_
          intro h'
          rw [trusted_iff] at h'
          rw [h'] at ht
          exact Bool.noConfusion ht

theorem read_of_items (p : Option (List (List Nat))) (l : List (List Nat)) (o : Option (List Nat))
    (h : Items p l o) : readItems p l = o := by
  induction h with
  | oneParses x a ha => simp [readItems, ha]
  | oneFails x ha => simp [readItems, ha]
  | laterFails x y rest ha => simp [readItems, ha]
  | laterUntrusted x y rest a ha ht =>
    have : isTrusted p a = false := by
      cases h' : isTrusted p a with
      | false => rfl
      | true => exact absurd ((trusted_iff p a).mpr h') ht
    simp [readItems, ha, this]
  | laterTrusted x y rest a o ha ht _ ih =>
    rw [trusted_iff] at ht
    simp [readItems, ha, ht, ih]

theorem splitOn_ne_nil (sep : Nat) (s : List Nat) : splitOn sep s ≠ [] := by
  cases s with
  | nil => simp [splitOn]
  | cons b r =>
    simp only [splitOn]
    split
    · simp
    · split <;> simp

theorem headerValue_iff (p : Option (List (List Nat))) (v : List Nat) (o : Option (List Nat)) :
    HeaderValue p v o ↔ validateHeader p v = o := by
  constructor
  · intro h
    cases h with
    | empty => rfl
    | items v o hv hi =>
      cases v with
      | nil => exact absurd rfl hv
      | cons b r => exact read_of_items p _ o hi
  · intro h
    subst h
    cases v with
    | nil => exact HeaderValue.empty
    | cons b r =>
      exact HeaderValue.items _ _ (by simp)
        (items_of_read p _ (by simpa using splitOn_ne_nil 44 (b :: r)))

theorem names_iff (p : Option (List (List Nat))) (h : List (List Nat × List (List Nat)))
    (ns : List (List Nat)) (o : Option (List Nat)) :
    Names p h ns o ↔ firstValid p h ns = o := by
  constructor
  · intro hn
    induction hn with
    | nil => rfl
    | valid n ns s hv =>
      rw [headerValue_iff] at hv
      simp [firstValid, hv]
    | next n ns o hv _ ih =>
      rw [headerValue_iff] at hv
      simp [firstValid, hv, ih]
  · intro hf
    subst hf
    induction ns with
    | nil => exact Names.nil
    | cons n ns ih =>
      cases hv : validateHeader p (headerGet h n) with
      | some s =>
        have : firstValid p h (n :: ns) = some s := by simp [firstValid, hv]
        rw [this]; exact Names.valid n ns s ((headerValue_iff p _ _).mpr hv)
      | none =>
        have : firstValid p h (n :: ns) = firstValid p h ns := by simp [firstValid, hv]
        rw [this]; exact Names.next n ns _ ((headerValue_iff p _ _).mpr hv) ih

theorem remoteHost_iff (r : Request) (h : List Nat) : RemoteHost r h ↔ remoteIP r = h := by
  constructor
  · intro hr
    cases hr with
    | split h p hs => simp [remoteIP, hs]
    | fails hs => simp [remoteIP, hs]
  · intro hr
    subst hr
    cases hs : splitHostPort (trimSpace r.remoteAddr) with
    | none =>
      have : remoteIP r = [] := by simp [remoteIP, hs]
      rw [this]; exact RemoteHost.fails hs
    | some hp =>
      obtain ⟨h, p⟩ := hp
      have : remoteIP r = h := by simp [remoteIP, hs]
      rw [this]; exact RemoteHost.split h p hs

/-! ## The join -/

theorem platformAddr_none (e : Engine) (r : Request) :
    platformAddr e r = none ↔ (e.trustedPlatform = [] ∨ headerGet r.header e.trustedPlatform = []) := by
  unfold platformAddr
  by_cases h1 : e.trustedPlatform = []
  · simp [h1]
  · by_cases h2 : headerGet r.header e.trustedPlatform = []
    · simp [h1, h2]
    · simp [h1, h2]

theorem appEngineAddr_none (e : Engine) (r : Request) :
    appEngineAddr e r = none ↔ (e.appEngine = false ∨ headerGet r.header appEngineHeader = []) := by
  unfold appEngineAddr
  cases h1 : e.appEngine with
  | false => simp
  | true =>
    by_cases h2 : headerGet r.header appEngineHeader = []
    · simp [h2]
    · simp [h2]

/-- The program's text satisfies the Prop. -/
theorem clientIPs_clientIP (e : Engine) (r : Request) : ClientIPs e r (clientIP e r) := by
  cases hp : platformAddr e r with
  | some a =>
    have hc : clientIP e r = a := by simp [clientIP, hp]
    rw [hc]
    unfold platformAddr at hp
    by_cases h1 : e.trustedPlatform = []
    · simp [h1] at hp
    · by_cases h2 : headerGet r.header e.trustedPlatform = []
      · simp [h1, h2] at hp
      · simp [h1, h2] at hp
        subst hp
        exact ClientIPs.platform h1 h2
  | none =>
    have hP1 := (platformAddr_none e r).mp hp
    cases ha : appEngineAddr e r with
    | some a =>
      have hc : clientIP e r = a := by simp [clientIP, hp, ha]
      rw [hc]
      unfold appEngineAddr at ha
      cases h1 : e.appEngine with
      | false => simp [h1] at ha
      | true =>
        by_cases h2 : headerGet r.header appEngineHeader = []
        · simp [h1, h2] at ha
        · simp [h1, h2] at ha
          subst ha
          exact ClientIPs.appEngine hP1 h1 h2
    | none =>
      have hP : Passed e r := ⟨hP1, (appEngineAddr_none e r).mp ha⟩
      have hR := (remoteHost_iff r (remoteIP r)).mpr rfl
      cases hip : parseIPv4 (remoteIP r) with
      | none =>
        have hc : clientIP e r = [] := by simp [clientIP, hp, ha, hip]
        rw [hc]; exact ClientIPs.refused _ hP hR hip
      | some ip =>
        cases ht : isTrusted e.trustedProxies ip with
        | false =>
          have hc : clientIP e r = ipString ip := by simp [clientIP, hp, ha, hip, ht]
          rw [hc]
          refine ClientIPs.untrusted _ ip hP hR hip ?_
          intro h'
          rw [trusted_iff, ht] at h'
          exact Bool.noConfusion h'
        | true =>
          have hT := (trusted_iff _ _).mpr ht
          cases hf : e.forwardedByClientIP with
          | false =>
            have hc : clientIP e r = ipString ip := by simp [clientIP, hp, ha, hip, ht, hf]
            rw [hc]; exact ClientIPs.noForward _ ip hP hR hip hT hf
          | true =>
            cases hn : e.remoteIPHeaders with
            | none =>
              have hc : clientIP e r = ipString ip := by simp [clientIP, hp, ha, hip, ht, hf, hn]
              rw [hc]; exact ClientIPs.nilHeaders _ ip hP hR hip hT hf hn
            | some ns =>
              have hN := (names_iff e.trustedProxies r.header ns _).mpr rfl
              cases hv : firstValid e.trustedProxies r.header ns with
              | some s =>
                have hc : clientIP e r = s := by simp [clientIP, hp, ha, hip, ht, hf, hn, hv]
                rw [hc]; rw [hv] at hN
                exact ClientIPs.forwarded _ ip ns s hP hR hip hT hf hn hN
              | none =>
                have hc : clientIP e r = ipString ip := by simp [clientIP, hp, ha, hip, ht, hf, hn, hv]
                rw [hc]; rw [hv] at hN
                exact ClientIPs.noValidHeader _ ip ns hP hR hip hT hf hn hN

/-- The Prop holds of the program's text alone. -/
theorem clientIP_of_clientIPs (e : Engine) (r : Request) (s : List Nat) (h : ClientIPs e r s) :
    clientIP e r = s := by
  cases h with
  | platform h1 h2 => simp [clientIP, platformAddr, h1, h2]
  | appEngine h1 h2 h3 =>
    have hp := (platformAddr_none e r).mpr h1
    simp [clientIP, hp, appEngineAddr, h2, h3]
  | refused h hP hR hip =>
    rw [remoteHost_iff] at hR
    subst hR
    simp [clientIP, (platformAddr_none e r).mpr hP.1, (appEngineAddr_none e r).mpr hP.2, hip]
  | forwarded h ip ns s hP hR hip hT hf hn hN =>
    rw [remoteHost_iff] at hR
    subst hR
    rw [trusted_iff] at hT
    rw [names_iff] at hN
    simp [clientIP, (platformAddr_none e r).mpr hP.1, (appEngineAddr_none e r).mpr hP.2, hip, hT, hf, hn,
      hN]
  | untrusted h ip hP hR hip hT =>
    rw [remoteHost_iff] at hR
    subst hR
    have : isTrusted e.trustedProxies ip = false := by
      cases h' : isTrusted e.trustedProxies ip with
      | false => rfl
      | true => exact absurd ((trusted_iff _ _).mpr h') hT
    simp [clientIP, (platformAddr_none e r).mpr hP.1, (appEngineAddr_none e r).mpr hP.2, hip, this]
  | noForward h ip hP hR hip hT hf =>
    rw [remoteHost_iff] at hR
    subst hR
    simp [clientIP, (platformAddr_none e r).mpr hP.1, (appEngineAddr_none e r).mpr hP.2, hip, hf]
  | nilHeaders h ip hP hR hip hT hf hn =>
    rw [remoteHost_iff] at hR
    subst hR
    rw [trusted_iff] at hT
    simp [clientIP, (platformAddr_none e r).mpr hP.1, (appEngineAddr_none e r).mpr hP.2, hip, hT, hf, hn]
  | noValidHeader h ip ns hP hR hip hT hf hn hN =>
    rw [remoteHost_iff] at hR
    subst hR
    rw [trusted_iff] at hT
    rw [names_iff] at hN
    simp [clientIP, (platformAddr_none e r).mpr hP.1, (appEngineAddr_none e r).mpr hP.2, hip, hT, hf, hn,
      hN]

/-- The join: the program computes the Prop, for every engine, request and text. -/
theorem clientIP_iff (e : Engine) (r : Request) (s : List Nat) :
    clientIP e r = s ↔ ClientIPs e r s := by
  constructor
  · intro h
    subst h
    exact clientIPs_clientIP e r
  · exact clientIP_of_clientIPs e r s

/-- The entry point's soundness. -/
theorem clientIPRun_sound (trustedPlatform : List Nat) (appEngine forwardedByClientIP : Bool)
    (remoteIPHeaders trustedProxies : Option (List (List Nat))) (remoteAddr : List Nat)
    (header : List (List Nat × List (List Nat))) (s : List Nat)
    (h : clientIPRun trustedPlatform appEngine forwardedByClientIP remoteIPHeaders trustedProxies remoteAddr header
      = some s) :
    clientIP { trustedPlatform := trustedPlatform, appEngine := appEngine,
               forwardedByClientIP := forwardedByClientIP, remoteIPHeaders := remoteIPHeaders,
               trustedProxies := trustedProxies }
             { remoteAddr := remoteAddr, header := header } = s := by
  simp only [clientIPRun, Option.some.injEq] at h
  exact h

/-! ## The named theorems -/

/-- A reading of items that gives an address gives a trimmed item that parses. -/
theorem readItems_some (p : Option (List (List Nat))) (l : List (List Nat)) (s : List Nat)
    (h : readItems p l = some s) : ∃ x ∈ l, s = trimSpace x ∧ ∃ a, parseIPv4 s = some a := by
  induction l generalizing s with
  | nil => simp [readItems] at h
  | cons x t ih =>
    cases t with
    | nil =>
      cases ha : parseIPv4 (trimSpace x) with
      | none => simp [readItems, ha] at h
      | some a =>
        simp [readItems, ha] at h
        subst h
        exact ⟨x, List.mem_cons_self, rfl, a, ha⟩
    | cons y rest =>
      cases ha : parseIPv4 (trimSpace x) with
      | none => simp [readItems, ha] at h
      | some a =>
        cases ht : isTrusted p a with
        | true =>
          simp only [readItems, ha, ht, ite_true] at h
          obtain ⟨z, hz, h1, h2⟩ := ih s h
          exact ⟨z, List.mem_cons_of_mem _ hz, h1, h2⟩
        | false =>
          simp [readItems, ha, ht] at h
          subst h
          exact ⟨x, List.mem_cons_self, rfl, a, ha⟩

/-- A valid header's address is a trimmed item of its value that parses. -/
theorem validateHeader_some (p : Option (List (List Nat))) (v s : List Nat) (h : validateHeader p v = some s) :
    ∃ x ∈ splitOn 44 v, s = trimSpace x ∧ ∃ a, parseIPv4 s = some a := by
  cases v with
  | nil => simp [validateHeader] at h
  | cons b t =>
    simp only [validateHeader] at h
    obtain ⟨x, hx, h1, h2⟩ := readItems_some p _ s h
    exact ⟨x, List.mem_reverse.mp hx, h1, h2⟩

/-- The loop over the names returns a trimmed item, that parses, of one listed name's header. -/
theorem firstValid_some (p : Option (List (List Nat))) (hd : List (List Nat × List (List Nat)))
    (ns : List (List Nat)) (s : List Nat) (h : firstValid p hd ns = some s) :
    ∃ n ∈ ns, ∃ x ∈ splitOn 44 (headerGet hd n), s = trimSpace x ∧ ∃ a, parseIPv4 s = some a := by
  induction ns with
  | nil => simp [firstValid] at h
  | cons n ns ih =>
    cases hv : validateHeader p (headerGet hd n) with
    | some t =>
      simp [firstValid, hv] at h
      subst h
      exact ⟨n, List.mem_cons_self, validateHeader_some p _ t hv⟩
    | none =>
      simp only [firstValid, hv] at h
      obtain ⟨m, hm, rest⟩ := ih h
      exact ⟨m, List.mem_cons_of_mem _ hm, rest⟩

variable (e : Engine) (r : Request)

-- with no platform header and no AppEngine branch, a remote address that is not trusted is returned, whatever
-- the headers hold
theorem untrusted_remote_wins (h p : List Nat) (ip : Nat) (hp : e.trustedPlatform = [])
    (ha : e.appEngine = false) (hs : splitHostPort (trimSpace r.remoteAddr) = some (h, p))
    (hr : parseIPv4 h = some ip) (ht : isTrusted e.trustedProxies ip = false) :
    clientIP e r = ipString ip := by
  have hR : remoteIP r = h := by simp [remoteIP, hs]
  simp [clientIP, (platformAddr_none e r).mpr (Or.inl hp), (appEngineAddr_none e r).mpr (Or.inl ha), hR, hr,
    ht]

-- with ForwardedByClientIP false, when clauses 1 and 2 do not end the call and the remote host parses, the
-- returned text is the remote address as text, whatever the listed headers hold
theorem noForward_never_forwarded (h p : List Nat) (ip : Nat) (hf : e.forwardedByClientIP = false)
    (hp : e.trustedPlatform = [] ∨ headerGet r.header e.trustedPlatform = [])
    (ha : e.appEngine = false ∨ headerGet r.header appEngineHeader = [])
    (hs : splitHostPort (trimSpace r.remoteAddr) = some (h, p)) (hr : parseIPv4 h = some ip) :
    clientIP e r = ipString ip := by
  have hR : remoteIP r = h := by simp [remoteIP, hs]
  simp [clientIP, (platformAddr_none e r).mpr hp, (appEngineAddr_none e r).mpr ha, hR, hr, hf]

-- with no platform name, AppEngine false, ForwardedByClientIP true and no call of SetTrustedProxies, a peer whose
-- address parses gets the one item of the first listed header's first value, trimmed, when that item parses
theorem trustAll_header_wins (h p : List Nat) (ip a : Nat) (n x : List Nat) (ns : List (List Nat))
    (hp : e.trustedPlatform = []) (ha : e.appEngine = false) (hx : e.trustedProxies = none)
    (hf : e.forwardedByClientIP = true) (hn : e.remoteIPHeaders = some (n :: ns))
    (hs : splitHostPort (trimSpace r.remoteAddr) = some (h, p)) (hr : parseIPv4 h = some ip)
    (hv : splitOn 44 (headerGet r.header n) = [x]) (hxv : parseIPv4 (trimSpace x) = some a) :
    clientIP e r = trimSpace x := by
  have hR : remoteIP r = h := by simp [remoteIP, hs]
  have hval : validateHeader none (headerGet r.header n) = some (trimSpace x) := by
    cases hg : headerGet r.header n with
    | nil =>
      rw [hg] at hv
      simp only [splitOn, List.cons.injEq, and_true] at hv
      subst hv
      simp [trimSpace, parseIPv4, splitOn] at hxv
    | cons b t =>
      rw [hg] at hv
      simp only [validateHeader]
      rw [hv]
      simp [readItems, hxv]
  have hfv : firstValid none r.header (n :: ns) = some (trimSpace x) := by simp [firstValid, hval]
  simp [clientIP, (platformAddr_none e r).mpr (Or.inl hp), (appEngineAddr_none e r).mpr (Or.inl ha), hR, hr,
    hx, isTrusted, hf, hn, hfv]

-- stretch: when clauses 1 and 2 do not end the call, the remote host parses and the returned text is not the
-- remote address as text, the returned text is a trimmed item of a listed header and an IPv4 address, and the
-- peer is trusted with ForwardedByClientIP true
theorem forwarded_is_listed_item (h p : List Nat) (ip : Nat)
    (hp : e.trustedPlatform = [] ∨ headerGet r.header e.trustedPlatform = [])
    (ha : e.appEngine = false ∨ headerGet r.header appEngineHeader = [])
    (hs : splitHostPort (trimSpace r.remoteAddr) = some (h, p)) (hr : parseIPv4 h = some ip)
    (hc : clientIP e r ≠ ipString ip) :
    isTrusted e.trustedProxies ip = true ∧ e.forwardedByClientIP = true ∧
      ∃ names, e.remoteIPHeaders = some names ∧
      ∃ n ∈ names, (∃ x ∈ splitOn 44 (headerGet r.header n), clientIP e r = trimSpace x) ∧
      ∃ a, parseIPv4 (clientIP e r) = some a := by
  have hR : remoteIP r = h := by simp [remoteIP, hs]
  have hP := (platformAddr_none e r).mpr hp
  have hA := (appEngineAddr_none e r).mpr ha
  cases ht : isTrusted e.trustedProxies ip with
  | false => exact absurd (by simp [clientIP, hP, hA, hR, hr, ht]) hc
  | true =>
    cases hf : e.forwardedByClientIP with
    | false => exact absurd (by simp [clientIP, hP, hA, hR, hr, hf]) hc
    | true =>
      cases hn : e.remoteIPHeaders with
      | none => exact absurd (by simp [clientIP, hP, hA, hR, hr, ht, hf, hn]) hc
      | some ns =>
        cases hv : firstValid e.trustedProxies r.header ns with
        | none => exact absurd (by simp [clientIP, hP, hA, hR, hr, ht, hf, hn, hv]) hc
        | some t =>
          have hct : clientIP e r = t := by simp [clientIP, hP, hA, hR, hr, ht, hf, hn, hv]
          obtain ⟨n, hmem, x, hx, h1, a, h2⟩ := firstValid_some _ _ _ _ hv
          refine ⟨rfl, rfl, ns, rfl, n, hmem, ⟨x, hx, ?_⟩, a, ?_⟩
          · rw [hct, h1]
          · rw [hct]; exact h2

end Assure.GinClientIP
