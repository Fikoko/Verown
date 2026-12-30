claim empty(out b, untracked) -> owned
claim zeros(out c, untracked) -> owned
claim copied(out b, borrow s, untracked) -> owned
claim nested(out o, untracked) -> owned
claim renewed(update b, untracked)
claim released_later(out b, untracked, untracked) -> owned
claim not_set(out b, untracked) -> owned
claim set_sometimes(out b, untracked, untracked) -> owned
claim after_release(out b, untracked) -> owned
claim in_loop(out b, untracked) -> owned
claim old_memory(update b)
claim nested_after(out o, untracked) -> owned
claim nested_twice(out o, untracked) -> owned
claim same_twice(out b, untracked) -> owned
claim nested_left(out o, untracked) -> owned
