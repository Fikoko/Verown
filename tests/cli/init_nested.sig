claim buf_init(out b) -> owned
claim doc_init(out d) -> owned
claim doc_place(out d, untracked) -> owned
claim shelf_init(out s, untracked) -> owned
claim doc_reset(out d) -> owned
claim buf_full(out b) -> owned
claim doc_full(out d) -> owned
claim point_init(borrow p, untracked, untracked)
claim buf_clear(clear b)
claim doc_clear(clear d)
claim shelf_clear(clear s)
claim ok_doc(untracked)
claim ok_place(untracked)
claim ok_shelf(untracked)
claim ok_reset(untracked)
claim ok_inside(untracked)
claim ok_filled(untracked)
claim leak_full(untracked)
claim leak_filled(untracked)
claim leak_again(untracked)
