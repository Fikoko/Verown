# What the functions of other_fields.c say.
claim new_text(untracked) -> owned
claim take(drop s)
claim make(out, untracked) -> owned
claim count(untracked)
trust fill(out) -> owned
claim ok_test(untracked)
claim ok_made(untracked) -> owned
claim ok_passed(untracked)
claim ok_inside(untracked) -> owned
claim ok_part(untracked) -> owned
claim ok_taken_out(untracked) -> owned
claim ok_right(untracked) -> owned
claim ok_union(untracked) -> owned
claim ok_variable() -> owned
claim ok_variable_test()
claim leak_test(untracked)
claim leak_made(untracked) -> owned
claim leak_inside(untracked) -> owned
claim leak_part(untracked) -> owned
claim leak_other_field(untracked) -> owned
claim leak_union(untracked) -> owned
claim leak_variable() -> owned
