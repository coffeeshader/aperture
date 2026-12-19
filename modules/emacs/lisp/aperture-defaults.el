;;; -*- lexical-binding: t; -*-

(require 'xdg)

;;;; Formatting
(setq-default indent-tabs-mode nil
              tab-always-indent 'complete)
(editorconfig-mode 1)

;;;; Save information across sessions
(save-place-mode 1)
(savehist-mode 1)

(global-auto-revert-mode 1)

(defvar org-directory)
(use-package recentf
  :config
  (add-to-list 'recentf-exclude
               (lambda (file)
                 (and (not (file-remote-p file))
                      (file-in-directory-p file org-directory))))
  (setopt recentf-autosave-interval 300
          recentf-show-messages nil)
  (recentf-mode 1))

(use-package ws-butler
  :config
  (ws-butler-global-mode 1))

(use-package dired
  :defer t
  :custom
  (dired-dwim-target t)
  (dired-kill-when-opening-new-dired-buffer t)
  (dired-listing-switches "-alhv --group-directories-first"))

(use-package vundo
  :commands vundo
  :bind (:map vundo-mode-map
              ("h" . vundo-backward)
              ("l" . vundo-forward)
              ("j" . vundo-next)
              ("k" . vundo-previous)
              ("H" . vundo-stem-root)
              ("L" . vundo-stem-end)
              ([remap meow-next] . vundo-next)
              ([remap meow-prev] . vundo-previous))
  :config
  (setq vundo-glyph-alist vundo-unicode-symbols))

;;;; etc
(setopt custom-file (expand-file-name "emacs/custom.el" (xdg-cache-home)))

(setopt use-short-answers t
        confirm-kill-processes nil
        electric-pair-mode t
        repeat-mode t
        view-read-only t
        make-backup-files nil)

(setq-default create-lockfiles nil
              auto-save-default nil)

(provide 'aperture-defaults)
