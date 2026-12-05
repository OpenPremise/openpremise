import grammar.footing.Neutral

namespace Assure.Footing

theorem value_equal_decide : decide ((Value.list [Value.object [([107, 101, 121], Value.list [Value.int 1, Value.int 2])], Value.str [97]]) = (Value.list [Value.object [([107, 101, 121], Value.list [Value.int 1, Value.int 2])], Value.str [97]])) = true := by decide +kernel

theorem value_equal_unfold : decide ((Value.list [Value.object [([107, 101, 121], Value.list [Value.int 1, Value.int 2])], Value.str [97]]) = (Value.list [Value.object [([107, 101, 121], Value.list [Value.int 1, Value.int 2])], Value.str [97]])) = true := by with_unfolding_all rfl

theorem value_differ_decide : decide ((Value.list [Value.object [([107, 101, 121], Value.list [Value.int 1, Value.int 2])], Value.str [97]]) = (Value.list [Value.object [([107, 101, 121], Value.list [Value.int 1, Value.int 3])], Value.str [97]])) = false := by decide +kernel

theorem value_differ_unfold : decide ((Value.list [Value.object [([107, 101, 121], Value.list [Value.int 1, Value.int 2])], Value.str [97]]) = (Value.list [Value.object [([107, 101, 121], Value.list [Value.int 1, Value.int 3])], Value.str [97]])) = false := by with_unfolding_all rfl

theorem arg_equal_decide : decide ((Arg.kw "limit" (Value.list [Value.int 1, Value.int 2])) = (Arg.kw "limit" (Value.list [Value.int 1, Value.int 2]))) = true := by decide +kernel

theorem arg_equal_unfold : decide ((Arg.kw "limit" (Value.list [Value.int 1, Value.int 2])) = (Arg.kw "limit" (Value.list [Value.int 1, Value.int 2]))) = true := by with_unfolding_all rfl

theorem arg_differ_decide : decide ((Arg.kw "limit" (Value.list [Value.int 1, Value.int 2])) = (Arg.kw "limit" (Value.list [Value.int 1, Value.int 5]))) = false := by decide +kernel

theorem arg_differ_unfold : decide ((Arg.kw "limit" (Value.list [Value.int 1, Value.int 2])) = (Arg.kw "limit" (Value.list [Value.int 1, Value.int 5]))) = false := by with_unfolding_all rfl

theorem raise_equal_decide : decide ((Raise.mk "ExampleError" [Value.int 1, Value.list [Value.bool true]] [("code", Value.int 7)] (some 0)) = (Raise.mk "ExampleError" [Value.int 1, Value.list [Value.bool true]] [("code", Value.int 7)] (some 0))) = true := by decide +kernel

theorem raise_equal_unfold : decide ((Raise.mk "ExampleError" [Value.int 1, Value.list [Value.bool true]] [("code", Value.int 7)] (some 0)) = (Raise.mk "ExampleError" [Value.int 1, Value.list [Value.bool true]] [("code", Value.int 7)] (some 0))) = true := by with_unfolding_all rfl

theorem raise_differ_decide : decide ((Raise.mk "ExampleError" [Value.int 1, Value.list [Value.bool true]] [("code", Value.int 7)] (some 0)) = (Raise.mk "ExampleError" [Value.int 1, Value.list [Value.bool false]] [("code", Value.int 7)] (some 0))) = false := by decide +kernel

theorem raise_differ_unfold : decide ((Raise.mk "ExampleError" [Value.int 1, Value.list [Value.bool true]] [("code", Value.int 7)] (some 0)) = (Raise.mk "ExampleError" [Value.int 1, Value.list [Value.bool false]] [("code", Value.int 7)] (some 0))) = false := by with_unfolding_all rfl

theorem form_equal_decide : decide ((Form.raised (Raise.mk "ExampleError" [Value.int 1, Value.list [Value.bool true]] [("code", Value.int 7)] (some 0))) = (Form.raised (Raise.mk "ExampleError" [Value.int 1, Value.list [Value.bool true]] [("code", Value.int 7)] (some 0)))) = true := by decide +kernel

theorem form_equal_unfold : decide ((Form.raised (Raise.mk "ExampleError" [Value.int 1, Value.list [Value.bool true]] [("code", Value.int 7)] (some 0))) = (Form.raised (Raise.mk "ExampleError" [Value.int 1, Value.list [Value.bool true]] [("code", Value.int 7)] (some 0)))) = true := by with_unfolding_all rfl

theorem form_differ_decide : decide ((Form.raised (Raise.mk "ExampleError" [Value.int 1, Value.list [Value.bool true]] [("code", Value.int 7)] (some 0))) = (Form.raised (Raise.mk "ExampleError" [Value.int 1, Value.list [Value.bool false]] [("code", Value.int 7)] (some 0)))) = false := by decide +kernel

theorem form_differ_unfold : decide ((Form.raised (Raise.mk "ExampleError" [Value.int 1, Value.list [Value.bool true]] [("code", Value.int 7)] (some 0))) = (Form.raised (Raise.mk "ExampleError" [Value.int 1, Value.list [Value.bool false]] [("code", Value.int 7)] (some 0)))) = false := by with_unfolding_all rfl

theorem warning_equal_decide : decide ((Warning.mk "ExampleWarning" [104, 105]) = (Warning.mk "ExampleWarning" [104, 105])) = true := by decide +kernel

theorem warning_equal_unfold : decide ((Warning.mk "ExampleWarning" [104, 105]) = (Warning.mk "ExampleWarning" [104, 105])) = true := by with_unfolding_all rfl

theorem warning_differ_decide : decide ((Warning.mk "ExampleWarning" [104, 105]) = (Warning.mk "ExampleWarning" [104, 106])) = false := by decide +kernel

theorem warning_differ_unfold : decide ((Warning.mk "ExampleWarning" [104, 105]) = (Warning.mk "ExampleWarning" [104, 106])) = false := by with_unfolding_all rfl

theorem record_equal_decide : decide ((Record.mk (Form.returned (Value.int 1)) [Warning.mk "ExampleWarning" [104]]) = (Record.mk (Form.returned (Value.int 1)) [Warning.mk "ExampleWarning" [104]])) = true := by decide +kernel

theorem record_equal_unfold : decide ((Record.mk (Form.returned (Value.int 1)) [Warning.mk "ExampleWarning" [104]]) = (Record.mk (Form.returned (Value.int 1)) [Warning.mk "ExampleWarning" [104]])) = true := by with_unfolding_all rfl

theorem record_differ_decide : decide ((Record.mk (Form.returned (Value.int 1)) [Warning.mk "ExampleWarning" [104]]) = (Record.mk (Form.returned (Value.int 2)) [Warning.mk "ExampleWarning" [104]])) = false := by decide +kernel

theorem record_differ_unfold : decide ((Record.mk (Form.returned (Value.int 1)) [Warning.mk "ExampleWarning" [104]]) = (Record.mk (Form.returned (Value.int 2)) [Warning.mk "ExampleWarning" [104]])) = false := by with_unfolding_all rfl

end Assure.Footing
