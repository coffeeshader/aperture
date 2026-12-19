;;; -*- lexical-binding: t; -*-

;;;; UI

(use-package dashboard
  :config
  (setq dashboard-banner-logo-title "This was a triumph. I'm making a note here: HUGE SUCCESS."
        dashboard-startup-banner (locate-user-emacs-file "aperture.svg")
        dashboard-center-content t
        dashboard-projects-backend 'project-el
        dashboard-items '((projects  . 6)
                          (bookmarks . 5)
                          (recents   . 6)
                          (agenda    . 7))
        dashboard-agenda-prefix-format " %i %(aperture-org-agenda-title) %s ")
  ;; emacsclient frames (no file args) open on a freshly rendered dashboard
  (setq initial-buffer-choice
        (lambda ()
          (dashboard-open)
          (get-buffer dashboard-buffer-name)))
  (dashboard-setup-startup-hook))

(global-so-long-mode 1)

(use-package ultra-scroll
  :init
  (setq scroll-margin 3
        scroll-conservatively 3)
  :config
  (ultra-scroll-mode 1))

(add-hook 'prog-mode-hook #'display-line-numbers-mode)
(add-hook 'text-mode-hook #'visual-line-mode)

(setq-default display-line-numbers-type 'relative)

(use-package whitespace
  :hook ((prog-mode text-mode conf-mode) . whitespace-mode)
  :custom
  (whitespace-style '(face spaces space-mark tabs tab-mark))
  (whitespace-display-mappings '((space-mark ?\s [?·])
                                 (tab-mark ?\t [?» ?\t]))))

(use-package ligature
  :config
  (ligature-set-ligatures t '("->" "=>" ">=" "<=" "!=" "==" "===" "!=="))
  (global-ligature-mode 1))

(use-package nerd-icons
  :custom (nerd-icons-font-family "Symbols Nerd Font Mono"))

(use-package doom-modeline
  :custom
  (doom-modeline-height 28)
  (doom-modeline-buffer-file-name-style 'truncate-with-project)
  :config
  (doom-modeline-mode 1))

;;;; Images
(add-hook
 'image-mode-hook
 (lambda ()
   (face-remap-add-relative 'default :background "white")))

(provide 'aperture-ui)
