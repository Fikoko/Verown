# For --functions-only. list_append loses what list_add leaves with it, and strict_field cannot be checked.
claim give(borrow l, untracked)
claim list_append(borrow l, drop n)
claim ok_two()
claim strict_field()
