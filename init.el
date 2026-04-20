;;; init-file --- Summary
;;; Commentary: nothing

;;; Code:
(setq straight-check-for-modifications '(check-on-save find-when-checking))

(defvar base-directory
  (expand-file-name "/Users/smartepsh/Library/Mobile Documents/com~apple~CloudDocs/KentonBase/")
  "Root of the knowledge base on iCloud. Declared early so :tangle headers in configs/base.org can reference it.")

(defvar bootstrap-version)
(let ((bootstrap-file
       (expand-file-name
        "straight/repos/straight.el/bootstrap.el"
        (or (bound-and-true-p straight-base-dir)
            user-emacs-directory)))
      (bootstrap-version 7))
  (unless (file-exists-p bootstrap-file)
    (with-current-buffer
        (url-retrieve-synchronously
         "https://raw.githubusercontent.com/radian-software/straight.el/develop/install.el"
         'silent 'inhibit-cookies)
      (goto-char (point-max))
      (eval-print-last-sexp)))
  (load bootstrap-file nil 'nomessage))

(setq use-package-expand-minimally t
      straight-use-package-by-default t)
(use-package org
  :straight (org :type git
                 :host nil
                 :repo "https://git.savannah.gnu.org/git/emacs/org-mode.git"
                 :branch "bugfix"))
(org-babel-load-file
 (expand-file-name "config.org" user-emacs-directory))

(provide 'init)
;;; init.el ends here
