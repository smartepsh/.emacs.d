;;; early-init.el --- Pre-init settings -*- lexical-binding: t; -*-

;;; Commentary:
;; Runs before package.el activation and before the initial frame is drawn.
;; Keep this file plain elisp (no org tangle) so startup doesn't have to load
;; org just to get here.

;;; Code:

;; Disable package.el auto-activation — we use straight.el instead.
;; Without this, straight.el signals a warning and packages may load twice.
(setq package-enable-at-startup nil)

;; Suppress GC during startup; after-init-hook in config.org lowers it to 30MB.
;; Also raise subprocess read buffer for LSP throughput.
(setq gc-cons-threshold most-positive-fixnum
      read-process-output-max (* 1024 1024))

;; Native-compilation tuning — applies to the first batch of packages loaded.
;; Guarded because `comp-*' vars only exist when Emacs is built with native-comp.
(when (and (fboundp 'native-comp-available-p)
           (native-comp-available-p))
  (setq native-comp-async-jobs-number 5
        native-comp-async-report-warnings-errors nil))

;; Prevent UI chrome from flashing on GUI startup by suppressing it in the
;; initial frame spec, rather than toggling modes off after the frame paints.
(push '(menu-bar-lines . 0) default-frame-alist)
(push '(tool-bar-lines . 0) default-frame-alist)
(push '(vertical-scroll-bars) default-frame-alist)
(push '(undecorated-round . t) default-frame-alist)

(provide 'early-init)
;;; early-init.el ends here
