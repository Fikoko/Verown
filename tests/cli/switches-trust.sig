# Trusted functions of switches.c.
trust t_make(untracked) -> owned
trust t_drop(drop, untracked)
trust t_init(out, untracked) -> owned
trust t_clear(clear n)
trust t_grow(update n, untracked)
trust t_init2(out, untracked) -> owned
