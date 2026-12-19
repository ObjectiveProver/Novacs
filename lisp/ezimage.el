;;; ezimage.el --- Generalized Image management  -*- lexical-binding: t -*-

;; Copyright (C) 1999-2026 Free Software Foundation, Inc.

;; Author: Eric M. Ludlam <zappo@gnu.org>
;; Keywords: file, tags, tools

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
;;
;; Text-only remnant of the former image API used by speedbar and
;; Semantic.  This build has no image support, so the functions here
;; leave the text representation of GUI elements (trees, buttons,
;; etc.) untouched.  They are kept so that callers need not change.

;;; Code:

(defvar ezimage-use-images nil
  "Always nil: this build cannot display images.")

(defmacro defezimage (variable _imagespec docstring)
  "Define VARIABLE as nil, documented by DOCSTRING.
Images are not supported, so the image specification is ignored."
  (declare (indent defun))
  `(progn
     (defvar ,variable nil ,docstring)
     (put (quote ,variable) 'ezimage t)))

(defvar ezimage-expand-image-button-alist nil
  "List of text and image associations.  Unused in this build.")

(defun ezimage-insert-image-button-maybe (_start _length &optional string)
  "Return STRING unchanged; images are not supported."
  string)

(defun ezimage-image-over-string (string &optional _alist)
  "Return STRING unchanged; images are not supported."
  string)

(defun ezimage-insert-over-text (_image _start _end &optional string)
  "Return STRING unchanged; images are not supported."
  string)

(provide 'ezimage)

;;; ezimage.el ends here
