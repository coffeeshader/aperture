;;; -*- lexical-binding: t; -*-

;;;; Git

(use-package auth-source
  :defer t
  :init
  (setq auth-sources '("secrets:Companion Cube")))

(use-package forge
  :defer t
  :init
  (add-hook 'magit-status-mode-hook
            (defun aperture-load-forge ()
              (remove-hook 'magit-status-mode-hook #'aperture-load-forge)
              (require 'forge)))
  :config
  (add-to-list 'forge-alist
               '("github-uni" "api.github.com" "github.com" forge-github-repository)))

(use-package diff-hl
  :demand t
  :custom
  (diff-hl-bmp-max-width 8)
  :hook ((magit-pre-refresh  . diff-hl-magit-pre-refresh)
         (magit-post-refresh . diff-hl-magit-post-refresh))
  :config
  (global-diff-hl-mode)
  (diff-hl-flydiff-mode))

(provide 'aperture-git)
