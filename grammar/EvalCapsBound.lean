import grammar.Vocab
import grammar.Ops

/-! The evaluator's caps of grammar/Vocab.lean tied to the read's bound, `Value.inBounds` of grammar/Ops.lean: for
every string and every integer, the bound is the decision by the cap's own definition. -/

theorem Assure.EvalCapsBound.inBounds_str (s : String) :
    Assure.Ops.Value.inBounds (Assure.Ops.Value.str s) = decide (s.utf8ByteSize ≤ Assure.Vocab.valueStringBytes) :=
  rfl

theorem Assure.EvalCapsBound.inBounds_int (n : Int) :
    Assure.Ops.Value.inBounds (Assure.Ops.Value.int n) =
      decide (n.natAbs < Assure.Vocab.valueIntegerMagnitude + 1) :=
  rfl
