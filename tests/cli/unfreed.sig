# For unfreed.c.

trust keep(move b)
trust wrap(out, move b) -> move b
trust unwrap(move o) -> move o
trust discard(drop o)

claim box_new(untracked value) -> owned
claim box_free(drop b)
claim box_same(move b) -> move b
