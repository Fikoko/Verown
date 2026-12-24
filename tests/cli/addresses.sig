# For addresses.c. bad_keeps, bad_returns and bad_releases do not do what these say, and bad_order reads too late.

trust buffer_new(out, untracked) -> owned
trust buffer_free(clear b)
trust buffer_start(borrow b) -> borrow b
trust bad_keeps(borrow b)
trust bad_returns(borrow b)
trust bad_releases(borrow b)
trust bad_order(drop p)
