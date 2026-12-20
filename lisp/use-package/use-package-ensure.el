;;; use-package-ensure.el --- Support for the :ensure keyword  -*- lexical-binding: t; -*-

;; Copyright (C) 2012-2026 Free Software Foundation, Inc.

;; Author: John Wiegley <johnw@newartisans.com>
;; Maintainer: John Wiegley <johnw@newartisans.com>

;; This file is part of GNU Emacs.

;; GNU Emacs is free software: you can redistribute it and/or modify
;; it under the terms of the GNU General Public License as published by
;; the Free Software Foundation, either version 3 of the License, or
;; (at your option) any later version.

;; GNU Emacs is distributed in the hope that it will be useful,
;; but WITHOUT ANY WARRANTY; without even the implied warranty of
;; MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
;; GNU General Public License for more details.

;; You should have received a copy of the GNU General Public License
;; along with GNU Emacs.  If not, see <https://www.gnu.org/licenses/>.

;;; Commentary:

;; Provides support for the :ensure keyword, which is made available
;; by default by requiring `use-package'.  It calls
;; `use-package-ensure-function', which does nothing by default.
;;
;; See the `use-package' info manual for more information.

;;; Code:

(require 'cl-lib)
(require 'use-package-core)

(defvar use-package-ensure-install-during-compile nil
  "If non-nil, `:ensure' causes installation during compilation (deprecated).
If nil, package installation happens only at run-time, which is much more
sane since compilation is usually presumed to be a \"pure function\"
with no other side-effects than saving the resulting `.elc' file.")

;;;; :ensure

;;;###autoload
(defun use-package-normalize/:ensure (_name keyword args)
  (if (null args)
      (list t)
    (use-package-only-one (symbol-name keyword) args
      #'(lambda (_label arg)
          (cond
           ((symbolp arg)
            (list arg))
           (t
            (use-package-error
             ":ensure wants an optional package name (an unquoted symbol name)")))))))

;;;###autoload
(defun use-package-handler/:ensure (name _keyword ensure rest state)
  (let ((body (use-package-process-keywords name rest state)))
    (if (and use-package-ensure-install-during-compile
             (use-package--macroexp-compiling-p))
        ;; Eval when byte-compiling,
        (funcall use-package-ensure-function name ensure state)
      ;;  or else wait until runtime.
      (push `(,use-package-ensure-function ',name ',ensure ',state)
            body))
    body))

(provide 'use-package-ensure)

;;; use-package-ensure.el ends here
