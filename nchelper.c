/* Helper to bridge HolyC with ncurses globals.
   HolyC-lang can't declare extern variables, so we wrap them as functions.
   Compile: gcc -shared -fPIC -o /tmp/libnchelper.so nchelper.c -lncurses
*/
#include <ncurses.h>

int get_lines(void)  { return LINES; }
int get_cols(void)   { return COLS; }
int get_color_green(void)  { return COLOR_GREEN; }
int get_color_white(void)  { return COLOR_WHITE; }
int get_color_red(void)    { return COLOR_RED; }
int get_color_blue(void)   { return COLOR_BLUE; }
int get_color_cyan(void)   { return COLOR_CYAN; }
int get_color_magenta(void) { return COLOR_MAGENTA; }
int get_color_yellow(void) { return COLOR_YELLOW; }
int get_a_bold(void)       { return A_BOLD; }
