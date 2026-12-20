;;; vc-test-helper.el --- VC test suite helpers  -*- lexical-binding:t -*-

;; Copyright (C) 2014-2026 Free Software Foundation, Inc.

;; Author: Michael Albinus <michael.albinus@gmx.de>
;;         Sean Whitton <spwhitton@spwhitton.name>

;; This file is part of GNU Emacs.
;;
;; GNU Emacs is free software: you can redistribute it and/or
;; modify it under the terms of the GNU General Public License as
;; published by the Free Software Foundation, either version 3 of the
;; License, or (at your option) any later version.
;;
;; GNU Emacs is distributed in the hope that it will be useful, but
;; WITHOUT ANY WARRANTY; without even the implied warranty of
;; MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the GNU
;; General Public License for more details.
;;
;; You should have received a copy of the GNU General Public License
;; along with GNU Emacs.  If not, see <https://www.gnu.org/licenses/>.

;;; Commentary:

;;; Code:

(defun vc-test--create-repo-function (backend)
  "Run the `vc-create-repo' backend function."
  (vc-create-repo backend))

(defvar vc-hg-global-switches)

(defmacro vc-test--with-author-identity (backend &rest body)
  (declare (indent 1) (debug t))
  `(let ((process-environment process-environment)
         (vc-hg-global-switches (bound-and-true-p vc-hg-global-switches)))
     (pcase ,backend
       ;; Git tries various approaches to guess a user name and email,
       ;; which can fail depending on how the system is configured.
       ;; Eg if the user account has no GECOS, Git commit can fail with
       ;; status 128 "fatal: empty ident name".
       ;; Use GIT_*_EMAIL instead of EMAIL in case the Git config
       ;; contains user.useConfigOnly=true, which disables EMAIL.
       ('Git (setq process-environment
                   (append '("GIT_AUTHOR_NAME=A"
                             "GIT_COMMITTER_NAME=C"
                             "GIT_AUTHOR_EMAIL=a@example.com"
                             "GIT_COMMITTER_EMAIL=c@example.com")
                           process-environment)))
       ;; Mercurial fails to autodetect an identity on MS-Windows.
       ('Hg
        (push "--config=ui.username=john@doe.ee"
              vc-hg-global-switches)))
     ,@body))

(provide 'vc-tests-helpers)
