claim one_init(out b) -> owned
claim chain_init(out b) -> owned
claim cap_init(out b, untracked) -> owned
claim doc_init(out d, untracked) -> owned
claim both_init(out b) -> owned
claim full_init(out b) -> owned
claim late_init(out b) -> owned
claim buf_set(update b, untracked)
claim buf_clear(clear b)
claim doc_clear(clear d)
claim ok_one(untracked)
claim ok_chain(untracked)
claim ok_cap(untracked)
claim ok_doc(untracked)
claim ok_both(untracked)
claim ok_inside(untracked)
claim ok_again(untracked)
claim leak_set(untracked)
claim leak_again(untracked)
claim leak_full(untracked)
claim leak_late(untracked)
