# holycmatrix

cmatrix reimplemented in HolyC for Linux.

It's the classic Matrix digital rain, but written in Terry A. Davis's HolyC
programming language, compiled natively to x86_64 ELF via [holyc-lang](https://github.com/Jamesbarford/holyc-lang).

## Why?

Because "cmatrix in holyc" is a sentence I wanted to exist.

## Build

Requires:
- [holyc-lang](https://github.com/Jamesbarford/holyc-lang) (`hcc` compiler) 
- ncurses
- gcc (for the ncurses helper shim)

```sh
make
```

If `lib/libtos.a` is missing, build holyc-lang first and copy `tos.a` to `lib/`.

## Run

```sh
make run
```

Or directly:

```sh
LD_LIBRARY_PATH=./lib ./holycmatrix
```

## Controls

| Key | Action |
|-----|--------|
| q   | Quit |
| a   | Toggle async scroll |
| b   | Bold on |
| B   | All bold |
| n   | No bold |
| r   | Rainbow mode |
| m   | Lambda mode (λ instead of chars) |
| k   | Characters change while scrolling |
| 1-9 | Update speed |

## How it works

holycmatrix.HC is a direct port of the original cmatrix.c core algorithm. 
The ncurses rendering layer is bridged through a tiny C helper (`nchelper.c`)
because holyc-lang can't declare `extern` global variables (only functions).

The compiler chain:

    holycmatrix.HC --[hcc]--> x86_64 asm --[clang]--> ELF binary

## File structure

```
holycmatrix/
  holycmatrix.HC    # main HolyC source (~350 lines)
  nchelper.c        # C shim for ncurses globals
  Makefile
  lib/
    libtos.a        # holyc-lang standard library
    libnchelper.so  # ncurses helper
```
