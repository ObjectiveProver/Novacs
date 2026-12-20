# Novacs

Copyright (C) 2001-2026 Free Software Foundation, Inc.
See the end of the file for license conditions.

Novacs is a simplified and customized GNU Emacs.  Rather than
configuring a stock Emacs with Lisp packages, it changes Emacs at the
source level: the C core, the Lisp libraries, the build system and the
manuals are modified directly.  It was forked from the GNU Emacs
development sources (version 32.0.50) and has been modified since
2026.

## Goal

Novacs aims to be a minimal Emacs with a clean core, built in three
stages:

1. **Minimal.**  Remove everything that a terminal text editor does not
   need.
2. **Clean core.**  Simplify the C core and the core Lisp libraries,
   and drop compatibility code: obsolete aliases, branches for old
   Emacs versions and other platforms, and deprecated calling
   conventions.
3. **Modern packages.**  Add useful packages back, ported to the
   cleaned-up core so they can drop their own compatibility code.

Every core change that affects other Lisp code gets a translation rule
in [PORTING.md](PORTING.md), so that packages can be ported
mechanically.

## Simplifications

### Code size

The size of the source tree, counted as the lines in its tracked text
files, compared with the forked GNU Emacs sources.  "Other" covers
everything else, such as build files and data files under `etc/`.
[CODE-SIZE.md](CODE-SIZE.md) shows the size after each simplification.

| Stage | C | Lisp | Texinfo | Other | Total | Change |
|---|--:|--:|--:|--:|--:|--:|
| Forked (32.0.50) | 716,133 | 1,942,585 | 402,643 | 2,001,379 | 5,062,740 | — |
| Current | 410,332 | 785,078 | 224,074 | 510,693 | 1,930,177 | -61.87% |

### Changes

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

- **No MS-Windows, MS-DOS or Android leftovers.**  The scripts,
  manuals and notes that were only for those ports have been removed,
  and Lisp code and tests no longer carry branches for them.

- **No MH-E.**  The Emacs interface to the MH mail system has been
  removed.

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

- **No email, news or web browser.**  Gnus, Message and Mail modes,
  SMTP, EUDC, the EWW browser, SHR and most of the URL package are
  gone, and so is `M-x report-emacs-bug`: send bug reports with your
  own mail client.  `browse-url` hands links to an external browser.

- **No remote files.**  Tramp and Ange-FTP are gone, so names like
  `/ssh:host:file` and `/sudo::file` are ordinary file names.  Edit
  remote files over SSH with a terminal Novacs on the remote host.

- **Lisp and shell scripts only.**  CC Mode, Python, Ruby, JavaScript,
  Perl, SQL, the TeX, HTML and XML modes, the other language modes and
  their tree-sitter variants are gone, and so are Eglot, GUD and GDB,
  RefTeX and EditorConfig.  Novacs edits Emacs Lisp, Common Lisp and
  shell scripts; other languages will return as separate packages.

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
