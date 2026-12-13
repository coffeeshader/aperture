;;; -*- lexical-binding: t; -*-

(require 'xdg)

;;;; Indentation
(setq-default indent-tabs-mode nil
              tab-always-indent 'complete)

;;;; Save information across sessions
(save-place-mode 1)
(savehist-mode 1)

(global-auto-revert-mode 1)

(use-package recentf
  :config
  (add-to-list 'recentf-exclude
               (lambda (file)
                 (and (not (file-remote-p file))
                      (file-in-directory-p file "~/Notes"))))
  (setopt recentf-autosave-interval 300
          recentf-show-messages nil)
  (recentf-mode 1))

(use-package ws-butler
  :config
  (ws-butler-global-mode 1))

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
  (setq vundo-glyph-alist vundo-unicode-symbols)
  (with-eval-after-load 'catppuccin-theme
    (let ((accent (catppuccin-get-color (if (boundp 'aperture-accent) aperture-accent 'mauve))))
      (set-face-attribute 'vundo-default nil     :foreground (catppuccin-get-color 'subtext0))
      (set-face-attribute 'vundo-node nil        :foreground (catppuccin-get-color 'subtext1))
      (set-face-attribute 'vundo-stem nil        :foreground (catppuccin-get-color 'surface2))
      (set-face-attribute 'vundo-branch-stem nil :foreground (catppuccin-get-color 'overlay1))
      (set-face-attribute 'vundo-highlight nil   :foreground accent :weight 'bold)
      (set-face-attribute 'vundo-saved nil       :foreground (catppuccin-get-color 'yellow))
      (set-face-attribute 'vundo-last-saved nil  :foreground (catppuccin-get-color 'green) :weight 'bold))))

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
