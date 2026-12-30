claim person_init(out p) -> owned
claim person_clear(clear p)
claim person_drop(clear p)
claim person_named(out p, untracked) -> owned
claim use(untracked)
claim use_init()
claim view_clear(clear v)
claim use_view(untracked)
claim wrong_twice(clear p)
claim wrong_kept(clear p)
claim letter_clear(clear l)
claim wrong_same(untracked)
