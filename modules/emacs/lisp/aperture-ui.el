;;; -*- lexical-binding: t; -*-

;;;; UI / Theme

(load (locate-user-emacs-file "font") 'noerror)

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
(pixel-scroll-precision-mode 1)

(add-hook 'prog-mode-hook #'display-line-numbers-mode)
(add-hook 'text-mode-hook #'visual-line-mode)

(setq-default display-line-numbers-type 'relative)

(use-package catppuccin-theme
  :config
  (load (locate-user-emacs-file "theme") 'noerror)
  (defvar aperture-accent 'mauve)
  (load-theme 'catppuccin :no-confirm))

(use-package ligature
  :config
  (ligature-set-ligatures t '("->" "=>"))
  (global-ligature-mode 1))

(use-package nerd-icons
  :custom (nerd-icons-font-family "Symbols Nerd Font Mono")
  :config
  (pcase-dolist (`(,name . ,color)
                 '((red . red) (maroon . maroon) (orange . peach) (yellow . yellow)
                   (green . green) (cyan . teal) (blue . blue) (purple . mauve)
                   (pink . pink) (silver . overlay2)))
    (dolist (prefix '("" "l" "d"))
      (dolist (suffix '("" "-alt"))
        (let ((face (intern (format "nerd-icons-%s%s%s" prefix name suffix))))
          (when (facep face)
            (set-face-attribute face nil
                                :foreground (catppuccin-get-color color))))))))

(use-package doom-modeline
  :custom
  (doom-modeline-height 28)
  (doom-modeline-buffer-file-name-style 'truncate-with-project)
  :config
  (let ((accent (catppuccin-get-color aperture-accent)))
    (set-face-attribute 'doom-modeline-project-dir nil :foreground accent :inherit 'bold)
    (set-face-attribute 'doom-modeline-bar nil :background accent))
  (set-face-attribute 'doom-modeline-meow-normal-state nil
                      :foreground (catppuccin-get-color 'blue))
  (set-face-attribute 'doom-modeline-vcs-default nil
                      :foreground (catppuccin-get-color aperture-accent))
  (define-advice doom-modeline-vcs-icon (:filter-args (args) aperture-recolor)
    "Draw the git icon in the branch name's face instead of `doom-modeline-info'."
    (pcase-let ((`(,icon ,unicode ,text ,face ,icon-set) args))
      (list icon unicode text
            (if (eq face 'doom-modeline-info) 'doom-modeline-vcs-default face)
            icon-set)))
  (doom-modeline-mode 1))

;;;; Images
(add-hook
 'image-mode-hook
 (lambda ()
   (face-remap-add-relative 'default :background "white")))

(provide 'aperture-ui)
