# Porting Emacs Lisp to Novacs

Novacs changes the Lisp core of GNU Emacs: libraries are removed,
compatibility code is dropped and APIs are simplified.  Code written
for GNU Emacs, whether a library that Novacs removed or a third-party
package, has to be translated before it runs well in Novacs.  This file
lists the rules for that translation.

The rules start at the fork point, GNU Emacs commit `00792d2bfdf`
(version 32.0.50).  Code written for that version or earlier needs
every rule.

## Keeping this file current

Every change to the core that affects Lisp code outside it adds or
updates a rule here, in the same commit.  Examples are a function,
variable, macro, feature or library that is removed or renamed, a
changed signature or behavior, a dropped compatibility alias, or a new
preferred idiom.  A change that only touches the internals of a
library, with no visible effect on its callers, needs no rule.

Each rule has these fields:

- **Since**: the subject of the commit that made the change.
- **Kind**: one of
  - *Removed*: old code fails, so it must be translated;
  - *Changed*: old code runs, but behaves differently;
  - *Renamed*: the old name is gone and a new name replaces it;
  - *Dead code*: old code still works, but a branch can never run, so
    it should be folded away.
- **Old → New**: the forms before and after.
- **Find**: a pattern for `git grep -nE` that finds the old forms.
- **Rewrite**: how to translate, and the script that does it if there
  is one.
- **Notes**: exceptions and the decisions behind the rule.

Rules are numbered in the order they are added, and numbers are never
reused.  When a rule is replaced by a later one, mark it *Superseded by
Pn* and leave it in place.

## How to port a library

1. Run the **Find** pattern of every rule over the library and list the
   hits.
2. Apply *Removed* and *Renamed* rules first, then *Changed*, then
   *Dead code*.
3. Byte-compile the library, and treat every warning about a free
   variable or an unknown function as a missed rule.  If no rule
   explains the warning, the rules are incomplete: add one.
4. Port the library's tests with it, and run them.

## Rules

### P1. Unsupported platforms

- **Since**: Remove GUI; Remove Windows, MS-DOS and Android remnants.
- **Kind**: Dead code.
- **Old → New**: `(eq system-type 'windows-nt)`, `ms-dos`, `cygwin`
  and `android` → `nil`.  `(featurep 'w32)`, `(featurep 'android)` and
  `w32notify` → `nil`.  `w32-*`, `dos-*` and `android-*` functions and
  variables are gone.
- **Find**: `system-type|windows-nt|ms-dos|cygwin|android|\bw32-|\bdos-`
- **Rewrite**: fold each condition, then simplify the `if`, `cond`,
  `and`, `or` or `when` that contained it.  The rewriter
  `deadplat.el` does this for `system-type` checks.
- **Notes**: `system-type` is always a Unix: `gnu/linux`, `darwin`,
  `berkeley-unix` and the like.  macOS keeps working in a terminal, so
  keep `darwin` branches.  Do not reindent whole `defun`s in
  `emacs -Q`: test macros lose their indent specs.

### P2. Graphical displays

- **Since**: Remove GUI.
- **Kind**: Dead code.
- **Old → New**: `window-system` and `(display-graphic-p)` → `nil`.
  `(featurep 'x)`, `ns`, `pgtk` and `haiku` → `nil`.  `x-*` display
  functions that only work on a window system are gone.
- **Find**: `window-system|display-graphic-p|featurep '(x|ns|pgtk|haiku)\b|\(x-`
- **Rewrite**: fold to the terminal branch.
- **Notes**: Tool bars, scroll bars, fringes and tooltips still have
  Lisp code in the core (`tool-bar.el`, `scroll-bar.el`, `fringe.el`,
  `tooltip.el`).  That code is a target for the core cleanup, and it
  will get its own rule when it is removed.

### P3. Images

- **Since**: Remove GUI; Remove image leftovers.
- **Kind**: Removed.
- **Old → New**: `create-image`, `insert-image`, `put-image`,
  `find-image`, `image-type-available-p` and the libraries `image`,
  `image-mode`, `image-file`, `iimage`, `ezimage`, `svg`, `doc-view`
  and `xwidget` → gone.  `(display-images-p)` → `nil`.
- **Find**: `image|svg|doc-view|xwidget`
- **Rewrite**: take the branch that a `--without-x` build took: show
  the alt text, or nothing.

### P4. Package manager

- **Since**: Remove package manager.
- **Kind**: Removed.
- **Old → New**: `package.el` and `package-vc` → gone, so are
  `package-initialize`, `package-install`, `package-installed-p`,
  `package-user-dir` and `package-desc-*`.  In `use-package`, `:pin`
  and `:vc` are gone, and `:ensure` calls `use-package-ensure-function`,
  which is `ignore` by default.
- **Find**: `\bpackage-|:pin|:vc|:ensure`
- **Rewrite**: drop package setup code.  To test whether a library is
  available, use `(locate-library "name")` or
  `(require 'name nil t)`.
- **Notes**: third-party packages go in the User Lisp directory.
  Finder (`C-h p`) still lists built-in packages; it uses
  `finder-commentary` where code used `describe-package`.

### P5. Tree-sitter grammar installer

- **Since**: Remove the tree-sitter grammar installer.
- **Kind**: Removed.
- **Old → New**: `treesit-install-language-grammar`,
  `treesit-language-source-alist`, `treesit-ensure-installed` and
  `treesit-auto-install-grammar` → gone.  Modes call
  `(treesit-ready-p 'LANG)` directly.
- **Find**: `treesit-install-language-grammar|treesit-language-source-alist|treesit-ensure-installed|treesit-auto-install-grammar`
- **Rewrite**: replace the install-or-fail logic with
  `treesit-ready-p`; users install grammars from their system.

### P6. Web and URL retrieval

- **Since**: Remove email, news and the web browser.
- **Kind**: Removed.
- **Old → New**: `url-retrieve`, `url-retrieve-synchronously`,
  `url-http`, `url-handler-mode`, EWW and SHR → gone.  Still
  available: `url-parse`, `url-util`, `url-domsuf` and a trimmed
  `url-vars`.
- **Find**: `url-retrieve|url-http|url-handler|\beww|\bshr-`
- **Rewrite**: there is no HTTP client in the core.  Call an external
  program such as `curl` through `make-process`, or open a network
  stream with `open-network-stream`.  Render HTML as plain text, or
  hand it to `browse-url`.

### P7. Mail and news

- **Since**: Remove MH-E; Remove Rmail; Remove email, news and the web
  browser.
- **Kind**: Removed.
- **Old → New**: Gnus, Message, Mail mode, Rmail, MH-E, `sendmail`,
  `smtpmail`, `compose-mail`, `mail-user-agent`, EUDC, Sieve, supercite
  and `report-emacs-bug` → gone.  Still available: `mail-parse`,
  `mail-prsvr`, `ietf-drums`, `rfc2045`, `rfc2047`, `rfc2231`, `rfc6068`,
  `mail-extr`, `qp`, `mailcap` and `mm-util` (moved to `lisp/mail`).
- **Find**: `\b(gnus|message|mail|rmail|mh|smtpmail|sendmail|eudc)-`
- **Rewrite**: drop mail integration.  For a `mailto:` link, call
  `browse-url`, which hands it to the browser.

### P8. Remote files

- **Since**: Remove remote file access.
- **Kind**: Removed.
- **Old → New**: Tramp, Ange-FTP and `shadowfile` → gone, so `tramp-*`
  functions are too.  Kept: the file name handler API, `file-remote-p`,
  connection-local variables and the `remote-file-name-*` options.
- **Find**: `tramp|ange-ftp|shadow`
- **Rewrite**: keep `file-remote-p` checks (a third-party handler can
  still make them true) and drop direct calls to Tramp.

### P9. Org, Calendar and Calc

- **Since**: Remove calc; Remove Org mode and the Calendar.
- **Kind**: Removed.
- **Old → New**: `org-*`, `calendar-*`, `diary-*`, `appt-*`,
  `icalendar-*`, `todo-*`, `timeclock-*` and `calc-*` → gone.
  `parse-time` is still available.
- **Find**: `\b(org|calendar|diary|appt|icalendar|todo|timeclock|calc)-`
- **Rewrite**: use `decode-time`, `encode-time`, `format-time-string`
  and `parse-time-string` for date arithmetic.  `.org` files use
  `outline-mode`.

### P10. Other removed libraries

- **Since**: each "Remove …" commit since the fork point.
- **Kind**: Removed.
- **Old → New**: every library that Novacs deleted.  To list them all:

  ```
  git diff --diff-filter=D --name-only 00792d2bfdf HEAD -- 'lisp/*.el'
  ```

  The main groups are CEDET (Semantic, EDE, SRecode; EIEIO stays),
  Speedbar and `dframe`, Ebrowse, Viper, CUA, EDT, ERC and rcirc,
  Newsticker, ps-print, the games, `lisp/obsolete`, WoMan, SES and
  Htmlfontify.
- **Find**: a `require`, `declare-function`, `with-eval-after-load` or
  `featurep` that names a deleted feature.
- **Rewrite**: drop optional integrations.  For a hard dependency,
  either port the dependency too or remove the feature that needs it.

### P11. Language modes other than Lisp and shell

- **Since**: Remove language modes other than Lisp and shell.
- **Kind**: Removed.
- **Old → New**: CC Mode (`c-*`), `c-ts-mode` and the other `*-ts-mode`
  libraries except `bash-ts-mode`, `python-*`, `ruby-*`, `js-*`,
  `perl-*`, `cperl-*`, `tcl-*`, `scheme-*`, `sql-*`, `css-*`,
  `makefile-*`, `conf-*`, `tex-*`, `latex-*`, `texinfo-*`, `sgml-*`,
  `html-*`, `nxml-*`, `rng-*`, `bibtex-*`, `rst-*`, `enriched-*`,
  `reftex-*`, `tildify-*`, `remember-*`, `eglot-*`, `gud-*`, `gdb-*`,
  `editorconfig-*`, `inferior-lisp`/`run-lisp`, `flymake-proc-*`,
  `flymake-cc` and `define-treesit-generic-mode` → gone.  The modes
  that stay are `emacs-lisp-mode`, `lisp-interaction-mode`,
  `lisp-data-mode`, `lisp-mode`, `sh-mode`, `bash-ts-mode`, `text-mode`,
  `outline-mode` and the special modes (Dired, Help, Info, Compilation,
  Comint, Shell, Term and so on).  `smie`, `treesit` and `prog-mode`
  remain for language packages to build on.
- **Find**: `\b(c|c\+\+|python|ruby|js|perl|cperl|tcl|scheme|sql|css|makefile|conf|tex|latex|texinfo|sgml|html|nxml|bibtex|rst|eglot|gud|gdb|editorconfig)-(mode|ts-mode|hook)\b`
  and `\(require '(cc-|eglot|gud|python|sgml-mode|tex-mode)`.
- **Rewrite**: a language package must bring its own major mode,
  preferably on top of `treesit`.  Code that only adds optional
  support for a removed mode (an `auto-mode-alist` entry, an
  `info-lookup` spec, an `align` rule, a `with-eval-after-load` block,
  a `derived-mode-p` branch) is dropped.  A package that relied on
  Eglot or GUD needs a replacement package, not a rewrite.
- **Notes**: tests of kept libraries that used `c-mode`, `python-mode`
  or `nxml-mode` as sample modes now define a small local mode with
  `define-derived-mode` (see `electric-tests-mode` in
  `test/lisp/electric-tests.el`).  Do the same when porting tests.
  The Emacs manual no longer documents C modes, TeX, HTML, Enriched
  text, debuggers or EditorConfig.
