# Novacs

Copyright (C) 2001-2026 Free Software Foundation, Inc.
See the end of the file for license conditions.

Novacs is a simplified and customized GNU Emacs.  Rather than
configuring a stock Emacs with Lisp packages, it changes Emacs at the
source level: the C core, the Lisp libraries, the build system and the
manuals are modified directly.  It was forked from the GNU Emacs
development sources (version 32.0.50) and has been modified since
2026.

## Simplifications

The simplifications made so far:

- **Terminal only.**  All graphical display support has been removed
  (X11, PGTK, macOS/GNUstep, MS-Windows, Haiku and Android).  Novacs
  runs in a text terminal, either directly or as a daemon that serves
  `emacsclient -t` frames.

- **Unix only.**  The MS-DOS, MS-Windows and Cygwin ports have been
  removed.

- **No images.**  Image display and the libraries built on it have
  been removed.

- **No obsolete libraries.**  The libraries that GNU Emacs had moved to
  `lisp/obsolete` have been removed.

- **No games.**  The games and other amusements in `lisp/play` have
  been removed.

- **No ChangeLog history.**  The `ChangeLog.N` files and the news of
  older Emacs versions have been removed; the git history is the record
  of past changes.

- **No EDT emulation.**  The emulation of DEC's EDT editor has been
  removed.

- **Fewer terminal types.**  The support for old hardware terminals and
  consoles (AT386, Bobcat, SGI, Sony NEWS, Sun, TeleVideo 970 and Wyse
  50) has been removed; current terminal emulators and the DEC VT100
  family are still supported.

- **No MS-Windows or Android leftovers.**  The scripts, manuals and
  notes that were only for the MS-Windows and Android ports have been
  removed.

- **No MH-E.**  The Emacs interface to the MH mail system has been
  removed; Gnus can still read MH mail directories.

- **No IRC clients.**  ERC and rcirc have been removed.

- **No feed reader.**  Newsticker, the RSS and Atom reader, has been
  removed.

- **One mail reader.**  Rmail has been removed; Gnus reads mail and
  news.  Sending mail and `movemail` are unchanged.

- **No Viper.**  The vi emulation package has been removed.

- **No CUA mode.**  The C-x/C-c/C-v emulation has been removed; Emacs
  keeps its standard key bindings.

- **Fewer language modes.**  The modes for ANTLR, Cfengine, DCL, Icon,
  MIXAL, Modula-2, Octave, Prolog, Simula, Vera, Verilog and VHDL have
  been removed.

- **No PostScript printing.**  ps-print, the printing package and
  ebnf2ps have been removed; Emacs, Gnus and Todo mode print plain text
  through `lpr`.

- **No obsolete leftovers.**  Packages superseded by other parts of
  Emacs (texinfmt, refer, WoMan, Emerge, dynamic completion, electric
  help, two-column editing and others) have been removed.

- **No obsolete version control systems.**  VC supports Git, Mercurial
  and Subversion.  CVS (with PCL-CVS), RCS, SCCS, SRC and Bazaar
  support, and the `rcs2log` script, have been removed.

- **No CEDET, Speedbar or niche language modes.**  Semantic, EDE,
  SRecode, Speedbar and Ebrowse have been removed, along with the modes
  for Fortran, Pascal, assembler, M4, nroff, C#, PHP, Elixir, Lua,
  Markdown and a few others.  Xref finds references with Grep.

- **No niche applications.**  The MPD client, the SES spreadsheet, the
  simple calculator, Picture and Artist modes, text-based tables and
  Htmlfontify have been removed.

- **No Calc.**  The Emacs Calculator and its manual have been removed.

- **No package manager.**  `package.el`, `package-vc` and package
  activation at startup are gone.  Third-party packages go in the User
  Lisp directory; `C-h p` still browses the built-in packages.

- **No grammar downloads.**  Emacs no longer downloads and compiles
  tree-sitter grammars; install them from your system's packages.

- **No Org mode or Calendar.**  Org mode, the Calendar and Diary,
  appointments, iCalendar, Todo mode and Timeclock are gone.  `.org`
  files open in Outline mode.

## Code size

The size of the source tree after each simplification, counted as the
lines in its tracked text files.  "Other" covers everything else, such
as build files, data files under `etc/` and the ChangeLogs.  "Change"
is the change in the total from the previous stage, and "Since fork"
the change from the forked GNU Emacs sources.

| Stage | C | Lisp | Texinfo | Other | Total | Change | Since fork |
|---|--:|--:|--:|--:|--:|--:|--:|
| Forked (32.0.50) | 716,133 | 1,942,585 | 402,643 | 2,001,379 | 5,062,740 | — | — |
| Terminal and Unix only | 418,049 | 1,912,104 | 397,324 | 1,887,234 | 4,614,711 | -8.85% | -8.85% |
| Obsolete libraries removed | 418,049 | 1,873,026 | 392,553 | 1,887,254 | 4,570,882 | -0.95% | -9.72% |
| Games removed | 417,532 | 1,854,790 | 392,391 | 1,886,265 | 4,550,978 | -0.44% | -10.11% |
| ChangeLogs removed | 417,532 | 1,854,758 | 392,366 | 657,351 | 3,322,007 | -27.00% | -34.38% |
| EDT emulation removed | 417,532 | 1,851,330 | 391,427 | 657,360 | 3,317,649 | -0.13% | -34.47% |
| Old terminals removed | 417,532 | 1,850,434 | 391,427 | 657,301 | 3,316,694 | -0.03% | -34.49% |
| Windows and Android leftovers removed | 417,532 | 1,849,895 | 389,012 | 654,881 | 3,311,320 | -0.16% | -34.59% |
| MH-E removed | 417,532 | 1,828,583 | 379,986 | 651,340 | 3,277,441 | -1.02% | -35.26% |
| IRC clients removed | 417,532 | 1,766,538 | 375,613 | 642,486 | 3,202,169 | -2.30% | -36.75% |
| Feed reader removed | 417,532 | 1,758,945 | 374,991 | 642,476 | 3,193,944 | -0.26% | -36.91% |
| Rmail removed | 417,532 | 1,742,112 | 373,057 | 642,486 | 3,175,187 | -0.59% | -37.28% |
| Viper removed | 417,532 | 1,729,000 | 368,487 | 641,729 | 3,156,748 | -0.58% | -37.65% |
| CUA mode removed | 417,532 | 1,725,527 | 368,421 | 641,739 | 3,153,219 | -0.11% | -37.72% |
| Niche language modes removed | 417,532 | 1,673,919 | 366,939 | 639,027 | 3,097,417 | -1.77% | -38.82% |
| PostScript printing removed | 417,532 | 1,647,681 | 366,679 | 638,003 | 3,069,895 | -0.89% | -39.36% |
| Obsolete leftovers removed | 417,532 | 1,623,155 | 364,655 | 638,014 | 3,043,356 | -0.86% | -39.89% |
| Dead version control systems removed | 417,525 | 1,612,051 | 362,786 | 637,201 | 3,029,563 | -0.45% | -40.16% |
| CEDET, Speedbar and niche language modes removed | 412,816 | 1,494,424 | 348,273 | 621,372 | 2,876,885 | -5.04% | -43.18% |
| Niche applications removed | 412,816 | 1,469,195 | 342,815 | 621,155 | 2,845,981 | -1.07% | -43.79% |
| Calc removed | 412,816 | 1,412,505 | 305,741 | 620,471 | 2,751,533 | -3.32% | -45.65% |
| Package manager removed | 412,816 | 1,402,241 | 304,268 | 619,935 | 2,739,260 | -0.45% | -45.89% |
| Grammar installer removed | 412,816 | 1,401,161 | 304,268 | 619,877 | 2,738,122 | -0.04% | -45.92% |
| Org and Calendar removed | 412,816 | 1,197,500 | 299,049 | 541,797 | 2,451,162 | -10.48% | -51.58% |

## Relationship to GNU Emacs

Novacs is an independent fork and makes no promise to stay compatible
with GNU Emacs.  It is not part of the GNU Project and is not developed
or endorsed by the Free Software Foundation.  Please do not report
problems with Novacs to the GNU Emacs maintainers.

Novacs is distributed under the same terms as GNU Emacs, the GNU
General Public License version 3 or later (see the file `COPYING`).
The copyright notices of the original GNU Emacs sources are retained.

## Note on copyright years

In copyright notices where the copyright holder is the Free Software
Foundation, then where a range of years appears, this is an inclusive
range that applies to every year in the range.  For example: 2005-2008
represents the years 2005, 2006, 2007, and 2008.

## License

This file is part of GNU Emacs.

GNU Emacs is free software: you can redistribute it and/or modify
it under the terms of the GNU General Public License as published by
the Free Software Foundation, either version 3 of the License, or
(at your option) any later version.

GNU Emacs is distributed in the hope that it will be useful,
but WITHOUT ANY WARRANTY; without even the implied warranty of
MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
GNU General Public License for more details.

You should have received a copy of the GNU General Public License
along with GNU Emacs.  If not, see <https://www.gnu.org/licenses/>.
