# Trusted functions of switches.c that do something else.
trust t_init(out, untracked) -> owned
trust w_keep(borrow, untracked)
trust w_drop(drop, untracked)
trust w_clear(clear n)
trust w_after(borrow p, untracked) -> borrow p
trust w_init1(out, untracked) -> owned
trust w_init2(out, untracked) -> owned
trust w_init3(out, untracked) -> owned
