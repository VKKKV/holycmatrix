/* holycmatrix.HC
   cmatrix reimplemented in HolyC for Linux
   Compile: hcc holycmatrix.HC -o holycmatrix -clibs="-L/tmp -lncurses -lnchelper"
*/

/* ---- libc / ncurses extern functions ---- */
public extern "c" I64 rand();
public extern "c" U0  srand(I64 seed);
public extern "c" I64 time(I64 *t);
public extern "c" I64 exit(I64 code);

/* ncurses functions */
public extern "c" I64 initscr();
public extern "c" I64 endwin();
public extern "c" I64 cbreak();
public extern "c" I64 noecho();
public extern "c" I64 curs_set(I64 vis);
public extern "c" I64 timeout(I64 delay);
public extern "c" I64 leaveok(I64 *win, I64 bf);
public extern "c" I64 erase();
public extern "c" I64 refresh();
public extern "c" I64 move(I64 y, I64 x);
public extern "c" I64 addch(I64 ch);
public extern "c" I64 addstr(U8 *str);
public extern "c" I64 attron(I64 attrs);
public extern "c" I64 attroff(I64 attrs);
public extern "c" I64 has_colors();
public extern "c" I64 start_color();
public extern "c" I64 use_default_colors();
public extern "c" I64 init_pair(I64 pair, I64 fg, I64 bg);
public extern "c" I64 getch();
public extern "c" I64 napms(I64 ms);

/* Helper wrappers (nchelper.c) for globals HolyC can't declare */
public extern "c" I64 get_lines();
public extern "c" I64 get_cols();
public extern "c" I64 get_color_green();
public extern "c" I64 get_color_white();
public extern "c" I64 get_color_red();
public extern "c" I64 get_color_blue();
public extern "c" I64 get_color_cyan();
public extern "c" I64 get_color_magenta();
public extern "c" I64 get_color_yellow();
public extern "c" I64 get_a_bold();

/* COLOR_PAIR(n) = (n) << 8  -- use a function because #define + class crashes the compiler */
I64 cpair(I64 n) { return n << 8; }

/* sizeof assumptions — holyc-lang targets x86_64; sizeof(I64)==8, sizeof(ptr)==8 */
#define SZ_PTR 8
#define SZ_I64 8


/* ---- matrix cell ---- */
class cmatrix {
    I64 val;
    I64 is_head;
};

/* ---- globals ---- */
cmatrix **matrix;
I64 *lengths;
I64 *spaces;
I64 *updates;
I64 nlines;
I64 ncols;
I64 A_BOLD_VAL;

/* render mode state */
I64 mcolor;
I64 rainbow;
I64 lambda;
I64 bold;
I64 oldstyle;


/* ---- helpers ---- */
U0 *nmalloc(I64 size) {
    U0 *r = MAlloc(size);
    if (!r) {
        "\nOut of memory!\n";
        endwin();
        exit(1);
    }
    return r;
}


U0 var_init() {
    I64 i;
    I64 j;

    // Guard against tiny terminals — rand() % negative is UB
    if (nlines < 5) nlines = 5;

    // Called once at startup — globals start at NULL, no cleanup needed.
    matrix     = nmalloc(SZ_PTR * (nlines + 1));
    matrix[0]  = nmalloc(sizeof(cmatrix) * (nlines + 1) * ncols);
    for (i = 1; i <= nlines; i++)
        matrix[i] = matrix[i - 1] + ncols;

    lengths = nmalloc(ncols * SZ_I64);
    spaces  = nmalloc(ncols * SZ_I64);
    updates = nmalloc(ncols * SZ_I64);

    for (i = 0; i <= nlines; i++)
        for (j = 0; j < ncols; j++)
            matrix[i][j].val = -1;

    for (j = 0; j < ncols; j++) {
        spaces[j]  = rand() % nlines + 1;
        lengths[j]  = rand() % (nlines - 3) + 3;  // safe: nlines >= 5
        updates[j] = rand() % 3 + 1;
        matrix[1][j].val = ' ';
    }
}


U0 render() {
    I64 i, j, y, z;
    erase();
    for (j = 0; j < ncols; j++) {
        if (oldstyle) { y = 0; z = nlines - 1; }
        else          { y = 1; z = nlines; }

        for (i = y; i <= z; i++) {
            move(i - y, j);

            if (matrix[i][j].val == 0 || (matrix[i][j].is_head && !rainbow)) {
                attron(cpair(2));
                if (bold) attron(A_BOLD_VAL);
                if (matrix[i][j].val == 0)
                    addch('&');
                else
                    addch(matrix[i][j].val);
                if (bold) attroff(A_BOLD_VAL);
                attroff(cpair(2));

            } else if (matrix[i][j].val == -1 || matrix[i][j].val == ' ') {
                addch(' ');
            } else {
                if (rainbow)
                    mcolor = 1 + rand() % 6;

                attron(cpair(mcolor));

                if (matrix[i][j].val == 1) {
                    if (bold) attron(A_BOLD_VAL);
                    addch('|');
                    if (bold) attroff(A_BOLD_VAL);
                } else {
                    if (bold == 2 || (bold == 1 && matrix[i][j].val % 2 == 0))
                        attron(A_BOLD_VAL);
                    if (lambda && matrix[i][j].val != ' ')
                        addstr("λ");
                    else
                        addch(matrix[i][j].val);
                    if (bold == 2 || (bold == 1 && matrix[i][j].val % 2 == 0))
                        attroff(A_BOLD_VAL);
                }
                attroff(cpair(mcolor));
            }
        }
    }
    refresh();
}


U0 Main() {
    I64 i, j, y, z, keypress, firstcoldone, rnd;
    I64 randnum, randmin, highnum, running;
    I64 changes;
    I64 cnt, update_delay;

    srand(time(0));

    initscr();
    cbreak();
    noecho();
    timeout(0);
    curs_set(0);

    nlines = get_lines();
    ncols  = get_cols();
    A_BOLD_VAL = get_a_bold();

    if (has_colors()) {
        start_color();
        use_default_colors();
        init_pair(1, get_color_green(),  -1);
        init_pair(2, get_color_white(),  -1);
        init_pair(3, get_color_red(),    -1);
        init_pair(4, get_color_blue(),   -1);
        init_pair(5, get_color_cyan(),   -1);
        init_pair(6, get_color_magenta(),-1);
        init_pair(7, get_color_yellow(), -1);
    }

    mcolor       = 1;
    rainbow      = 0;
    lambda       = 0;
    bold         = 0;
    changes      = 0;
    cnt          = 0;
    update_delay = 4;
    oldstyle     = 0;

    randmin = 33;
    highnum = 126;
    randnum = highnum - randmin;

    var_init();
    running = 1;

    while (running) {
        cnt++;
        if (cnt > 4) cnt = 1;

        keypress = getch();
        if (keypress != -1) {
            if (keypress == 'q')      running = 0;
            else if (keypress == 'a') oldstyle = !oldstyle;
            else if (keypress == 'b') bold = 1;
            else if (keypress == 'B') bold = 2;
            else if (keypress == 'n') bold = 0;
            else if (keypress == 'r') rainbow = !rainbow;
            else if (keypress == 'm') lambda  = !lambda;
            else if (keypress == 'k') changes = !changes;
            else if (keypress >= '0' && keypress <= '9')
                update_delay = keypress - '0';
        }

        /* update columns */
        for (j = 0; j < ncols; j++) {
            if (cnt <= updates[j]) continue;

            if (oldstyle) {
                for (i = nlines - 1; i >= 1; i--)
                    matrix[i][j].val = matrix[i-1][j].val;

                rnd = rand() % (randnum + 8) + randmin;

                if (matrix[1][j].val == 0)
                    matrix[0][j].val = 1;
                else if (matrix[1][j].val == ' ' || matrix[1][j].val == -1) {
                    if (spaces[j] > 0) {
                        matrix[0][j].val = ' ';
                        spaces[j]--;
                    } else {
                        if (rand() % 3 == 1)
                            matrix[0][j].val = 0;
                        else
                            matrix[0][j].val = rand() % randnum + randmin;
                        spaces[j] = rand() % nlines + 1;
                    }
                } else if (rnd > highnum && matrix[1][j].val != 1)
                    matrix[0][j].val = ' ';
                else
                    matrix[0][j].val = rand() % randnum + randmin;

            } else {
                if (matrix[0][j].val == -1 && matrix[1][j].val == ' '
                    && spaces[j] > 0) {
                    spaces[j]--;
                } else if (matrix[0][j].val == -1
                           && matrix[1][j].val == ' ') {
                    lengths[j] = rand() % (nlines - 3) + 3;
                    matrix[0][j].val = rand() % randnum + randmin;
                    spaces[j] = rand() % nlines + 1;
                }

                i = 0;
                y = 0;
                firstcoldone = 0;
                while (i <= nlines) {
                    while (i <= nlines &&
                           (matrix[i][j].val == ' ' ||
                            matrix[i][j].val == -1))
                        i++;
                    if (i > nlines) break;

                    z = i;
                    y = 0;
                    while (i <= nlines &&
                           matrix[i][j].val != ' ' &&
                           matrix[i][j].val != -1) {
                        matrix[i][j].is_head = 0;
                        if (changes && rand() % 8 == 0)
                            matrix[i][j].val = rand() % randnum + randmin;
                        i++;
                        y++;
                    }

                    if (i > nlines) {
                        matrix[z][j].val = ' ';
                        continue;
                    }

                    matrix[i][j].val = rand() % randnum + randmin;
                    matrix[i][j].is_head = 1;

                    if (y > lengths[j] || firstcoldone) {
                        matrix[z][j].val = ' ';
                        matrix[0][j].val = -1;
                    }
                    firstcoldone = 1;
                    i++;
                }
            }
        }

        render();
        napms(update_delay * 10);
    }

    Free(matrix[0]);
    Free(matrix);
    Free(lengths);
    Free(spaces);
    Free(updates);
    curs_set(1);
    erase();
    refresh();
    endwin();
}
Main;
