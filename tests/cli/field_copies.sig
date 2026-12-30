claim clear(clear b)
claim empty(out b, untracked) -> owned
claim tested(out b, untracked) -> owned
claim zeros(out b, untracked) -> owned
claim moving(out b, untracked) -> owned
claim copied(out b, borrow s, untracked) -> owned
claim nested(out o, untracked) -> owned
claim both(out p) -> owned
claim renewed(update b, untracked)
claim grown(update b, untracked)
claim stale(update b, untracked)
claim late(out b, untracked) -> owned
claim cleared(out b, untracked) -> owned
claim second_copy(update b, untracked)
claim in_loop(out b, untracked) -> owned
