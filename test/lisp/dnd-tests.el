;;; dnd-tests.el --- Tests for window system independent DND support -*- lexical-binding: t; -*-

;; Copyright (C) 2022-2026 Free Software Foundation, Inc.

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

;; Tests for stuff in dnd.el that doesn't require a window system.

;; The drag API tests only check the behavior of the simplified drag
;; APIs in dnd.el.  Actual drags are not performed during the
;; automated testing process (make check), but some of the tests can
;; also be run under X.

;;; Code:

(require 'dnd)
(require 'cl-lib)
(require 'select)
(require 'ert-x)
(require 'browse-url)

(defvar dnd-tests-selection-table nil
  "Alist of selection names to their values.")

(defvar x-treat-local-requests-remotely)
(defvar x-dnd-preserve-selection-data)

;; Define some replacements for functions used by the drag-and-drop
;; code on X when running under something else.
(unless (eq window-system 'x)
  ;; Substitute for x-begin-drag, which isn't present on all systems.
  (defalias 'x-begin-drag
    (lambda (_targets &optional action frame &rest _)
      ;; Verify that frame is either nil or a valid frame.
      (when (and frame (not (frame-live-p frame)))
        (signal 'wrong-type-argument frame))
      ;; Verify that the action is valid and pretend the drag succeeded
      ;; (by returning the action).
      (cl-ecase action
        (XdndActionCopy action)
        (XdndActionMove action)
        (XdndActionLink action)
        ;; These two are not technically valid, but x-begin-drag accepts
        ;; them anyway.
        (XdndActionPrivate action)
        (XdndActionAsk 'XdndActionPrivate))))

  ;; This doesn't work during tests.
  (defalias 'gui-set-selection
    (lambda (type data)
      (or (gui--valid-simple-selection-p data)
          (and (vectorp data)
	       (let ((valid t))
	         (dotimes (i (length data))
	           (or (gui--valid-simple-selection-p (aref data i))
		       (setq valid nil)))
	         valid))
          (signal 'error (list "invalid selection" data)))
      (setf (alist-get type dnd-tests-selection-table) data))))

(declare-function x-get-selection-internal "xselect.c")

(defun dnd-tests-verify-selection-data (type)
  "Return the data of the drag-and-drop selection converted to TYPE."
  (if (eq window-system 'x)
      (let ((x-treat-local-requests-remotely t))
        (x-get-selection-internal 'XdndSelection type))
    (let* ((basic-value (cdr (assq 'XdndSelection
                                   dnd-tests-selection-table)))
           (local-value (if (stringp basic-value)
                            (or (get-text-property 0 type basic-value)
                                basic-value)
                          basic-value))
           (converter-list (cdr (assq type selection-converter-alist)))
           (converter (if (consp converter-list)
                          (cdr converter-list)
                        converter-list)))
      (if (and local-value converter)
          (funcall converter 'XdndSelection type local-value)
        (error "No selection converter or local value: %s" type)))))

(defun dnd-tests-parse-tt-netfile (netfile)
  "Parse NETFILE and return its components.
NETFILE should be a canonicalized ToolTalk file name.
Return a list of its hostname, real path, and local path."
  (save-match-data
    (when (string-match (concat "HOST=0-\\([[:digit:]]+\\),RPATH=\\([[:digit:]]+\\)-"
                                "\\([[:digit:]]+\\),LPATH=\\([[:digit:]]+\\)-"
                                "\\([[:digit:]]+\\)\\(:\\)")
                        netfile)
      (let ((beg (match-end 6)))
        (list (substring netfile beg
                         (+ beg 1
                            (string-to-number (match-string 1 netfile))))
              (substring netfile
                         (+ beg
                            (string-to-number (match-string 2 netfile)))
                         (+ beg 1
                            (string-to-number (match-string 3 netfile))))
              (substring netfile
                         (+ beg
                            (string-to-number (match-string 4 netfile)))
                         (+ beg 1
                            (string-to-number (match-string 5 netfile)))))))))

(defun dnd-tests-extract-selection-data (selection expect-cons)
  "Return the selection data in SELECTION.
SELECTION can either be the value of `gui-get-selection', or the
return value of a selection converter.

If EXPECT-CONS, then expect SELECTION to be a cons (when not
running under X).

This function only tries to handle strings."
  (when (and expect-cons (not (eq window-system 'x)))
    (should (and (consp selection)
                 (stringp (cdr selection)))))
  (if (stringp selection)
      selection
    (cdr selection)))

(ert-deftest dnd-tests-begin-text-drag ()
  ;; When running this test under X, please make sure to drop onto a
  ;; program with reasonably correct behavior, such as dtpad, gedit,
  ;; or Mozilla.
  ;;                ASCII            Latin-1       UTF-8
  (let ((test-text "hello, everyone! sæl öllsömul! всем привет")
        (x-dnd-preserve-selection-data t))
    ;; Verify that dragging works.
    (should (eq (dnd-begin-text-drag test-text) 'copy))
    (should (eq (dnd-begin-text-drag test-text nil 'move) 'move))
    ;; Verify that the important data types are converted correctly.
    (let ((string-data (dnd-tests-verify-selection-data 'STRING)))
      ;; Check that the Latin-1 target is converted correctly.
      (should (equal (dnd-tests-extract-selection-data string-data t)
                     (encode-coding-string test-text
                                           'iso-8859-1))))
    ;; And that UTF8_STRING and the Xdnd UTF8 string are as well.
    (let* ((string-data (dnd-tests-verify-selection-data
                         'UTF8_STRING))
           (string-data-1 (dnd-tests-verify-selection-data
                           'text/plain\;charset=utf-8))
           (extracted-1 (dnd-tests-extract-selection-data string-data-1 t))
           (extracted (dnd-tests-extract-selection-data string-data t)))
      (should (and (stringp extracted) (stringp extracted-1)))
      (should (equal extracted extracted-1)))
    ;; Now check text/plain.
    (let ((string-data (dnd-tests-verify-selection-data
                        'text/plain)))
      (should (equal (dnd-tests-extract-selection-data string-data t)
                     (encode-coding-string test-text 'ascii))))))

(ert-deftest dnd-tests-get-local-file-uri ()
  ;; 'dnd-get-local-file-uri' always returns nil on MS-Windows
  (unless (eq system-type 'windows-nt)
    (should (equal (dnd-get-local-file-uri "file://localhost/path/to/foo")
                   "file:///path/to/foo"))
    (should (equal (dnd-get-local-file-uri
                    (format "file://%s/path/to/" (system-name)))
                   "file:///path/to/")))
  (should-not (dnd-get-local-file-uri "file://some-remote-host/path/to/foo"))
  (should-not (dnd-get-local-file-uri "file:///path/to/foo")))

(ert-deftest dnd-tests-direct-save ()
  ;; This test just verifies that a direct save works; the window
  ;; system specific test is in x-dnd-tests.el.  When running this
  ;; interactively, keep in mind that there are only two file managers
  ;; which are known to implement XDS correctly: System G (see
  ;; https://nps-systemg.sourceforge.net), and Emacs itself.  GTK file
  ;; managers such as Nautilus will not work, since they prefer the
  ;; `text/uri-list' selection target to `XdndDirectSave0', contrary
  ;; to the XDS specification.
  (let ((window-system window-system)
        (normal-temp-file (expand-file-name (make-temp-name "dnd-test")
                                            temporary-file-directory)))
    (unwind-protect
        (progn
          (unless (file-exists-p normal-temp-file)
            (write-region "" 0 normal-temp-file))
          (unless (eq window-system 'x)
            ;; Use a window system that isn't X, since we only want to test
            ;; the fallback code when run non-interactively.
            (setq window-system 'haiku))
          (should (eq (dnd-direct-save normal-temp-file
                                       (make-temp-name "target-file-name"))
                      'copy)))
      (ignore-errors
        (delete-file normal-temp-file)))))



(defvar dnd-tests-list-1 '("file:///usr/openwin/include/pixrect/pr_impl.h"
                           "file:///usr/openwin/include/pixrect/pr_io.h")
  "Sample data for tests concerning the treatment of drag-and-drop URLs.")

(defvar dnd-tests-list-2 '("file:///usr/openwin/include/pixrect/pr_impl.h"
                           "file://remote/usr/openwin/include/pixrect/pr_io.h")
  "Sample data for tests concerning the treatment of drag-and-drop URLs.")

(defvar dnd-tests-list-3 (append dnd-tests-list-2 '("http://example.com"))
  "Sample data for tests concerning the treatment of drag-and-drop URLs.")

(defvar dnd-tests-list-4 (append dnd-tests-list-3 '("scheme1://foo.bar"
                                                    "scheme2://foo.bar"))
  "Sample data for tests concerning the treatment of drag-and-drop URLs.")

(defun dnd-tests-local-file-function (urls _action)
  "Signal an error if URLS doesn't match `dnd-tests-list-1'.
ACTION is ignored.  Return the symbol `copy' otherwise."
  (should (equal urls dnd-tests-list-1))
  'copy)

(put 'dnd-tests-local-file-function 'dnd-multiple-handler t)

(defun dnd-tests-remote-file-function (urls _action)
  "Signal an error if URLS doesn't match `dnd-tests-list-2'.
ACTION is ignored.  Return the symbol `copy' otherwise."
  (should (equal urls dnd-tests-list-2))
  'copy)

(put 'dnd-tests-remote-file-function 'dnd-multiple-handler t)

(defun dnd-tests-http-scheme-function (url _action)
  "Signal an error if URLS doesn't match `dnd-tests-list-3''s third element.
ACTION is ignored.  Return the symbol `private' otherwise."
  (should (equal url (car (last dnd-tests-list-3))))
  'private)

(defun dnd-tests-browse-url-handler (url &rest _ignored)
  "Verify URL is `dnd-tests-list-4''s fourth element."
  (should (equal url (nth 3 dnd-tests-list-4))))

(put 'dnd-tests-browse-url-handler 'browse-url-browser-kind 'internal)

(ert-deftest dnd-tests-receive-multiple-urls ()
  (let ((dnd-protocol-alist '(("^file:///" . dnd-tests-local-file-function)
                              ("^file:" . error)
                              ("^unrelated-scheme:" . error)))
        (browse-url-handlers nil))
    ;; Check that the order of the alist is respected when the
    ;; precedences of two handlers are equal.
    (should (equal (dnd-handle-multiple-urls (selected-window)
                                             (copy-sequence
                                              dnd-tests-list-1)
                                             'copy)
                   'copy))
    ;; Check that sorting handlers by precedence functions correctly.
    (setq dnd-protocol-alist '(("^file:///" . error)
                               ("^file:" . dnd-tests-remote-file-function)
                               ("^unrelated-scheme:" . error)))
    (should (equal (dnd-handle-multiple-urls (selected-window)
                                             (copy-sequence
                                              dnd-tests-list-2)
                                             'copy)
                   'copy))
    ;; Check that multiple handlers can be called at once, and actions
    ;; are properly "downgraded" to private when multiple handlers
    ;; return inconsistent values.
    (setq dnd-protocol-alist '(("^file:" . dnd-tests-remote-file-function)
                               ("^file:///" . error)
                               ("^http://" . dnd-tests-http-scheme-function)))
    (should (equal (dnd-handle-multiple-urls (selected-window)
                                             (copy-sequence
                                              dnd-tests-list-3)
                                             'copy)
                   'private))
    ;; Now verify that the function's documented fallback behavior
    ;; functions correctly.  Set browse-url-handlers to an association
    ;; list incorporating a test function, then guarantee that is
    ;; called.
    (setq browse-url-handlers '(("^scheme1://" . dnd-tests-browse-url-handler)))
    ;; Furthermore, guarantee the fifth argument of the test data is
    ;; inserted, for no apposite handler exists.
    (save-window-excursion
      (set-window-buffer nil (get-buffer-create " *dnd-tests*"))
      (set-buffer (get-buffer-create " *dnd-tests*"))
      (erase-buffer)
      (should (equal (dnd-handle-multiple-urls (selected-window)
                                               (copy-sequence
                                                dnd-tests-list-4)
                                               'copy)
                     'private))
      (should (equal (buffer-string) (nth 4 dnd-tests-list-4))))
    ;; Check that a handler enumerated twice in the handler list
    ;; receives URIs assigned to it only once.
    (let* ((received-p nil)
           (lambda (lambda (uri _action)
                     (should (equal uri "scheme1://test"))
                     (should (null received-p))
                     (setq received-p 'copy))))
      (setq dnd-protocol-alist (list (cons "scheme1://" lambda)
                                     (cons "scheme1://" lambda)))
      (should (equal (dnd-handle-multiple-urls (selected-window)
                                               (list "scheme1://test")
                                               'copy)
                     'copy)))))

(ert-deftest dnd-tests-default-file-name-handlers ()
  (let* ((local-files-opened nil)
         (remote-files-opened nil)
         (function-1 (lambda (file _uri)
                       (push file local-files-opened)
                       'copy))
         (function-2 (lambda (file _uri)
                       (push file remote-files-opened)
                       'copy)))
    (unwind-protect
        (progn
          (advice-add #'dnd-open-local-file :override
                      function-1)
          (advice-add #'dnd-open-file :override
                      function-2)
          ;; Guarantee that file names are properly categorized as either
          ;; local or remote by the default dnd-protocol-alist.
          (dnd-handle-multiple-urls
           (selected-window)
           (list
            ;; These are run-of-the-mill local file URIs.
            "file:///usr/include/sys/acct.h"
            "file:///usr/include/sys/acctctl.h"
            ;; These URIs incorporate a host; they should match
            ;; function-2 but never function-1.
            "file://remotehost/usr/src/emacs/configure.ac"
            "file://remotehost/usr/src/emacs/configure"
            ;; These URIs are generated by drag-and-drop event
            ;; handlers from local file names alone; they are not
            ;; echt URIs in and of themselves, but a product of our
            ;; drag and drop code.
            "file:/etc/vfstab"
            "file:/etc/dfs/sharetab"
            ;; These URIs are generated under MS-Windows.
            "file:c:/path/to/file/name"
            "file:d:/path/to/file/name")
           'copy)
          (should (equal (sort local-files-opened #'string<)
                         '("file:///usr/include/sys/acct.h"
                           "file:///usr/include/sys/acctctl.h"
                           "file:/etc/dfs/sharetab"
                           "file:/etc/vfstab"
                           "file:c:/path/to/file/name"
                           "file:d:/path/to/file/name")))
          (should (equal (sort remote-files-opened #'string<)
                         '("file://remotehost/usr/src/emacs/configure"
                           "file://remotehost/usr/src/emacs/configure.ac"))))
      (advice-remove #'dnd-open-local-file function-2))))

(provide 'dnd-tests)
;;; dnd-tests.el ends here
