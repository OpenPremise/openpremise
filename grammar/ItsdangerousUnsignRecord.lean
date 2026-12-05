/- The statement of record of the library row M-ITSDANGEROUS-UNSIGN.

   One definition and nothing else: a proposition over a function that stands for the library. Nothing here
   defines that function and nothing assumes anything of it: it is a parameter of the definition. Nothing is
   proved in this file. -/
import grammar.ItsdangerousUnsign

namespace Assure.ItsdangerousUnsign

/- The statement of record. `lib` stands for one call of `Signer.unsign` of one release of itsdangerous, as a
    function of what the five outside functions answer (the text encoder, the decoder, the digest, the HMAC of
    the salted derivation and the MAC), of the instance's derivation name, salt, separator and base keys, and of
    the call's argument, given as the entry point `unsignTable` takes it: the text when one is given, else the
    bytes. The proposition: on every input in the model's domain `inDomain`, that call ends as the model's
    function `unsign` says. -/
def LibraryUnsignAgrees
    (lib : (List Nat → Option (List UInt8)) → (List UInt8 → Option (List UInt8)) →
      (List UInt8 → List UInt8) → (List UInt8 → List UInt8 → List UInt8) →
      (List UInt8 → List UInt8 → List UInt8) →
      String → List UInt8 → List UInt8 → List (List UInt8) → Option (List Nat) → List UInt8 → Outcome) :
    Prop :=
  ∀ (utf8 : List Nat → Option (List UInt8)) (dec : List UInt8 → Option (List UInt8))
    (dig : List UInt8 → List UInt8) (hmacSalt mac : List UInt8 → List UInt8 → List UInt8)
    (name : String) (salt sep : List UInt8) (keys : List (List UInt8))
    (text : Option (List Nat)) (bytes : List UInt8),
    inDomain name salt sep keys text bytes = true →
    lib utf8 dec dig hmacSalt mac name salt sep keys text bytes =
      unsign utf8 dec dig hmacSalt mac name salt sep keys
        (match text with
         | some cps => Input.text cps
         | none => Input.bytes bytes)

end Assure.ItsdangerousUnsign
