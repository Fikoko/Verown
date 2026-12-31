claim text_make(out s) -> owned
claim text_replace(update s)
claim text_clear(clear s)
claim text_put(out s, move t) -> move t
claim make_field(out b) -> owned
claim replace_field(update b)
claim replace_rounds(update b, untracked)
claim clear_then_make(update b, untracked)
claim replace_inner(update d)
claim clear_field(clear b)
claim local_field(untracked)
claim local_inner()
claim local_put()
claim made_twice(out b) -> owned
claim old_lost(update b)
claim copy_used(update b)
claim released_after(update b)
claim local_leaks()
claim local_released_twice()
claim local_never_set()
claim put_next(out s, move t) -> move t
claim put_bytes_after(out s, move t) -> move t
claim put_at(out s, move t, untracked) -> move t
