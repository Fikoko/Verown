# What the functions of nested.c say.
claim make_buf(out, untracked) -> owned
claim make_doc(out, untracked) -> owned
claim make_shelf(out, untracked) -> owned
trust fill_doc(out, untracked) -> owned
trust fill_two(out, untracked) -> owned
claim count(untracked)
claim ok_doc(untracked) -> owned
claim ok_shelf(untracked) -> owned
claim ok_filled(untracked) -> owned
claim ok_test(untracked)
claim ok_part(untracked) -> owned
claim ok_assembled(untracked) -> owned
claim ok_loop(untracked) -> owned
claim late_two(untracked) -> owned
claim leak_doc(untracked)
claim leak_shelf(untracked) -> owned
claim leak_test(untracked)
claim leak_part(untracked) -> owned
claim leak_early(untracked) -> owned
claim leak_again(untracked) -> owned
claim ok_start(out, untracked) -> owned
claim ok_moved(out, untracked) -> owned
claim leak_twice(out, untracked) -> owned
claim leak_unused(out, untracked) -> owned
claim bad_dangling(out, untracked) -> owned
claim bad_literal(out, untracked) -> owned
claim bad_middle(out, untracked) -> owned
claim bad_copy(out, untracked) -> owned
