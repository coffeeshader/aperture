;;; -*- lexical-binding: t; -*-

(load (locate-user-emacs-file "font") 'noerror)

(use-package catppuccin-theme
  :config
  (load (locate-user-emacs-file "theme") 'noerror)
  (defvar aperture-accent 'mauve)
  (defvar aperture-oled nil)
  (load-theme 'catppuccin :no-confirm))

(with-eval-after-load 'whitespace
  (let ((color (catppuccin-get-color (if aperture-oled 'surface0 'surface2))))
    (dolist (face '(whitespace-space whitespace-tab))
      (set-face-attribute face nil :foreground color))))

(with-eval-after-load 'nerd-icons
  (pcase-dolist (`(,name . ,color)
                 '((red . red) (maroon . maroon) (orange . peach) (yellow . yellow)
                   (green . green) (cyan . teal) (blue . blue) (purple . mauve)
                   (pink . pink) (silver . overlay2)))
    (dolist (prefix '("" "l" "d"))
      (dolist (suffix '("" "-alt"))
        (let ((face (intern (format "nerd-icons-%s%s%s" prefix name suffix))))
          (when (facep face)
            (set-face-attribute face nil :foreground (catppuccin-get-color color))))))))

(with-eval-after-load 'doom-modeline
  (let ((accent (catppuccin-get-color aperture-accent)))
    (set-face-attribute 'doom-modeline-project-dir nil :foreground accent :inherit 'bold)
    (set-face-attribute 'doom-modeline-bar nil :background accent)
    (set-face-attribute 'doom-modeline-vcs-default nil :foreground accent))
  (set-face-attribute 'doom-modeline-meow-normal-state nil
                      :foreground (catppuccin-get-color 'blue))
  (define-advice doom-modeline-vcs-icon (:filter-args (args) aperture-recolor)
    "Draw the git icon in the branch name's face instead of `doom-modeline-info'."
    (pcase args
      (`(,icon ,unicode ,text doom-modeline-info . ,rest)
       `(,icon ,unicode ,text doom-modeline-vcs-default ,@rest))
      (_ args))))

(with-eval-after-load 'vundo
  (let ((accent (catppuccin-get-color aperture-accent)))
    (set-face-attribute 'vundo-default nil     :foreground (catppuccin-get-color 'subtext0))
    (set-face-attribute 'vundo-node nil        :foreground (catppuccin-get-color 'subtext1))
    (set-face-attribute 'vundo-stem nil        :foreground (catppuccin-get-color 'surface2))
    (set-face-attribute 'vundo-branch-stem nil :foreground (catppuccin-get-color 'overlay1))
    (set-face-attribute 'vundo-highlight nil   :foreground accent :weight 'bold)
    (set-face-attribute 'vundo-saved nil       :foreground (catppuccin-get-color 'yellow))
    (set-face-attribute 'vundo-last-saved nil  :foreground (catppuccin-get-color 'green) :weight 'bold)))

(with-eval-after-load 'org
  (setf (plist-get org-format-latex-options :foreground)
        (catppuccin-get-color 'rosewater))
  (pcase-dolist (`(,face . ,color)
                 `((org-document-title . ,aperture-accent)
                   (org-level-1        . ,aperture-accent)
                   (org-level-2        . blue)
                   (org-level-3        . lavender)
                   (org-level-4        . sapphire)
                   (org-code           . teal)
                   (org-verbatim       . teal)))
    (set-face-attribute face nil :foreground (catppuccin-get-color color)))
  (let ((crust    (catppuccin-get-color 'crust))
        (surface0 (catppuccin-get-color 'surface0))
        (overlay1 (catppuccin-get-color 'overlay1))
        (accent   (catppuccin-get-color aperture-accent)))
    (setq org-todo-keyword-faces
          `(("TODO"      :background ,(catppuccin-get-color 'peach)  :foreground ,crust    :weight bold)
            ("NEXT"      :background ,accent                         :foreground ,crust    :weight bold)
            ("WAIT"      :background ,(catppuccin-get-color 'yellow) :foreground ,crust    :weight bold)
            ("DONE"      :background ,surface0 :foreground ,(catppuccin-get-color 'green) :weight bold)
            ("CANCELLED" :background ,surface0 :foreground ,overlay1 :weight bold)))))

(with-eval-after-load 'org-modern
  (let ((crust    (catppuccin-get-color 'crust))
        (surface0 (catppuccin-get-color 'surface0))
        (surface1 (catppuccin-get-color 'surface1))
        (overlay2 (catppuccin-get-color 'overlay2))
        (subtext0 (catppuccin-get-color 'subtext0))
        (subtext1 (catppuccin-get-color 'subtext1))
        (text     (catppuccin-get-color 'text))
        (accent   (catppuccin-get-color aperture-accent)))
    (set-face-attribute 'org-modern-date-active nil :background surface0 :foreground text)
    (set-face-attribute 'org-modern-time-active nil :background accent :foreground crust :weight 'semibold)
    (set-face-attribute 'org-modern-date-inactive nil :background surface0 :foreground overlay2)
    (set-face-attribute 'org-modern-time-inactive nil :background surface1 :foreground subtext0)
    (set-face-attribute 'org-modern-done nil :background surface0 :foreground (catppuccin-get-color 'green))
    (set-face-attribute 'org-modern-tag nil :background surface0 :foreground subtext1 :inverse-video nil)
    (setq org-modern-todo-faces org-todo-keyword-faces)))

(provide 'aperture-theme)
