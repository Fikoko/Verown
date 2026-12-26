# <stdio.h>, with open files as resources, and the functions that end a program.
# `...` stands for any more arguments: they are borrowed, as in printf("%s", s).

trust fopen(borrow, borrow) -> owned readonly
trust tmpfile() -> owned
trust fclose(drop)
trust fflush(borrow) readonly
trust fread(borrow, untracked, untracked, borrow)
trust fwrite(borrow, untracked, untracked, borrow) readonly
trust fgetc(borrow)
trust fgets(borrow s, untracked, borrow) -> borrow s
trust fputc(untracked, borrow) readonly
trust fputs(borrow, borrow) readonly
trust fseek(borrow, untracked, untracked) readonly
trust ftell(borrow) readonly
trust rewind(borrow) readonly
trust feof(borrow) readonly
trust ferror(borrow) readonly
trust remove(borrow) readonly
trust rename(borrow, borrow) readonly
trust printf(borrow, ...) readonly
trust fprintf(borrow, borrow, ...) readonly
trust snprintf(borrow, untracked, borrow, ...)
trust sprintf(borrow, borrow, ...)
trust vsnprintf(borrow, untracked, borrow, borrow)
trust vsprintf(borrow, borrow, borrow)
trust vprintf(borrow, borrow)
trust vfprintf(borrow, borrow, borrow)
trust puts(borrow) readonly
trust putchar(untracked) readonly
trust perror(borrow) readonly
trust abort()
trust exit(untracked)
trust _Exit(untracked)
trust _exit(untracked)
trust quick_exit(untracked)

# What <assert.h> and <errno.h> are made of, with the GNU C library.
trust __assert_fail(borrow, borrow, untracked, borrow)
trust __errno_location()
