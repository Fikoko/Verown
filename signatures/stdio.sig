# <stdio.h>, with open files as resources, and the functions that end a program.
# `...` stands for any more arguments: they are borrowed, as in printf("%s", s).

trust fopen(borrow, borrow) -> owned
trust tmpfile() -> owned
trust fclose(drop)
trust fflush(borrow)
trust fread(borrow, untracked, untracked, borrow)
trust fwrite(borrow, untracked, untracked, borrow)
trust fgetc(borrow)
trust fgets(borrow s, untracked, borrow) -> borrow s
trust fputc(untracked, borrow)
trust fputs(borrow, borrow)
trust fseek(borrow, untracked, untracked)
trust ftell(borrow)
trust rewind(borrow)
trust feof(borrow)
trust ferror(borrow)
trust remove(borrow)
trust rename(borrow, borrow)
trust printf(borrow, ...)
trust fprintf(borrow, borrow, ...)
trust snprintf(borrow, untracked, borrow, ...)
trust sprintf(borrow, borrow, ...)
trust vsnprintf(borrow, untracked, borrow, borrow)
trust vsprintf(borrow, borrow, borrow)
trust vprintf(borrow, borrow)
trust vfprintf(borrow, borrow, borrow)
trust puts(borrow)
trust putchar(untracked)
trust perror(borrow)
trust abort()
trust exit(untracked)
trust _Exit(untracked)
trust _exit(untracked)
trust quick_exit(untracked)

# What <assert.h> and <errno.h> are made of, with the GNU C library.
trust __assert_fail(borrow, borrow, untracked, borrow)
trust __errno_location()
