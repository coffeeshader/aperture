;;; -*- lexical-binding: t; -*-

(require 'xdg)

;;;; org-mode

(defvar aperture-accent)
(defvar org-directory)
(declare-function consult-ripgrep "consult")

(defun aperture-notes-search ()
  "Search across `org-directory' with `consult-ripgrep'."
  (interactive)
  (consult-ripgrep org-directory))

(defun aperture-org-todo ()
  "Change TODO state in org buffers and the agenda."
  (interactive)
  (call-interactively
   (if (derived-mode-p 'org-agenda-mode) #'org-agenda-todo #'org-todo)))

(defun aperture-org-agenda-title ()
  "Note title for agenda lines, padded to a fixed width."
  (truncate-string-to-width
   (or (and (derived-mode-p 'org-mode)
            (or (org-get-title) (org-get-category)))
       "")
   12 nil ?\s))

(use-package org
  :defer t
  :commands (org-store-link org-link-preview org-refile
             org-time-stamp org-time-stamp-inactive org-schedule org-deadline)
  :init
  (setq org-directory "~/Notes")
  :config
  (setq org-element-cache-persistent t
        org-return-follows-link t
        org-hide-emphasis-markers t
        org-startup-indented t
        org-startup-with-link-previews t
        org-startup-with-latex-preview t
        org-startup-folded 'overview
        org-edit-src-content-indentation 0
        org-yank-image-save-method "images"
        org-preview-latex-default-process 'dvisvgm
        org-preview-latex-image-directory
        (expand-file-name "emacs/ltximg/" (xdg-cache-home)))
  (setf (plist-get org-format-latex-options :scale) 3.1
        (plist-get org-format-latex-options :background) "Transparent")
  (setq org-latex-default-packages-alist
        (seq-remove (lambda (pkg) (and (consp pkg) (equal (cadr pkg) "amssymb")))
                    org-latex-default-packages-alist))
  (add-to-list 'org-latex-packages-alist '("" "newtxmath" t))
  (define-advice org--make-preview-overlay (:after (beg &rest _) aperture-hidpi)
    "Draw LaTeX previews at half size so they're sharp on scaled displays."
    (dolist (ov (overlays-at beg))
      (when (eq (overlay-get ov 'org-overlay-type) 'org-latex-overlay)
        (overlay-put ov 'display
                     (append (overlay-get ov 'display) '(:scale 0.5))))))

  (setq org-todo-keywords
        '((sequence "TODO(t)" "NEXT(n)" "WAIT(w@)" "|" "DONE(d)" "CANCELLED(c@)"))
        org-log-done 'time
        org-log-into-drawer t)

  (setq org-agenda-files '("~/Notes" "~/Notes/daily")
        org-agenda-skip-unavailable-files t
        org-agenda-span 'week
        org-agenda-start-on-weekday 1
        org-agenda-skip-scheduled-if-done t
        org-agenda-skip-deadline-if-done t
        org-deadline-warning-days 7
        org-agenda-prefix-format
        '((agenda . " %i %(aperture-org-agenda-title) %?-12t% s")
          (todo   . " %i %(aperture-org-agenda-title) ")
          (tags   . " %i %(aperture-org-agenda-title) ")
          (search . " %i %(aperture-org-agenda-title) "))
        org-agenda-tags-column 0
        org-agenda-block-separator ?─
        org-agenda-time-grid
        '((daily today require-timed)
          (800 1000 1200 1400 1600 1800 2000)
          " ┄┄┄┄┄ " "┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄")
        org-agenda-current-time-string
        "◀── now ─────────────────────────────────────────────────"
        org-agenda-custom-commands
        '(("d" "Dashboard"
           ((agenda "" ((org-agenda-span 'day)
                        (org-agenda-overriding-header "Today")))
            (todo "NEXT" ((org-agenda-overriding-header "Next")))
            (todo "TODO|WAIT" ((org-agenda-overriding-header "Other tasks")))))))

  (setq org-capture-templates
        '(("t" "Task" entry (file "~/Notes/inbox.org")
           "* TODO %?\n%U" :empty-lines 1)
          ("l" "Task with link" entry (file "~/Notes/inbox.org")
           "* TODO %?\n%U\n%a" :empty-lines 1))
        org-refile-targets '((org-agenda-files :maxlevel . 2))
        org-refile-use-outline-path 'file
        org-outline-path-complete-in-steps nil)

  (with-eval-after-load 'catppuccin-theme
    (setf (plist-get org-format-latex-options :foreground)
          (catppuccin-get-color 'rosewater))
    (when (boundp 'aperture-accent)
      (pcase-dolist (`(,face . ,color)
                     `((org-document-title . ,aperture-accent)
                       (org-level-1        . ,aperture-accent)
                       (org-level-2        . blue)
                       (org-level-3        . lavender)
                       (org-level-4        . sapphire)
                       (org-code           . teal)
                       (org-verbatim       . teal)))
        (set-face-attribute face nil :foreground (catppuccin-get-color color))))
    (let ((crust    (catppuccin-get-color 'crust))
          (surface0 (catppuccin-get-color 'surface0))
          (overlay1 (catppuccin-get-color 'overlay1))
          (accent   (catppuccin-get-color (if (boundp 'aperture-accent) aperture-accent 'mauve))))
      (setq org-todo-keyword-faces
            `(("TODO"      :background ,(catppuccin-get-color 'peach)  :foreground ,crust    :weight bold)
              ("NEXT"      :background ,accent                         :foreground ,crust    :weight bold)
              ("WAIT"      :background ,(catppuccin-get-color 'yellow) :foreground ,crust    :weight bold)
              ("DONE"      :background ,surface0 :foreground ,(catppuccin-get-color 'green)  :weight bold)
              ("CANCELLED" :background ,surface0 :foreground ,overlay1 :weight bold))))))

(use-package ox-latex
  :defer t
  :config
  (setcar (cdr (assoc "article" org-latex-classes))
          "\\documentclass[11pt,a4paper]{article}"))

(use-package calendar
  :defer t
  :config
  (setq calendar-week-start-day 1))

(use-package org-roam
  :after org
  :init
  (setq org-roam-directory (file-truename "~/Notes")
        org-roam-db-location
        (expand-file-name "emacs/org-roam.db" (xdg-cache-home)))

  :config
  (setq org-roam-list-files-commands '(fd rg find)
        org-roam-completion-everywhere t
        org-roam-dailies-directory "daily/"
        org-roam-dailies-capture-templates
        '(("d" "default" entry "* %<%H:%M> %?"
           :target (file+head "%<%Y-%m-%d>.org" "#+title: %<%Y-%m-%d>\n"))))
  (org-roam-db-autosync-mode))

(use-package org-modern
  :hook ((org-mode . org-modern-mode)
         (org-agenda-finalize . org-modern-agenda))
  :config
  (setq org-modern-star 'replace)
  (with-eval-after-load 'catppuccin-theme
    (let ((crust    (catppuccin-get-color 'crust))
          (surface0 (catppuccin-get-color 'surface0))
          (surface1 (catppuccin-get-color 'surface1))
          (overlay2 (catppuccin-get-color 'overlay2))
          (subtext0 (catppuccin-get-color 'subtext0))
          (subtext1 (catppuccin-get-color 'subtext1))
          (text     (catppuccin-get-color 'text))
          (accent   (catppuccin-get-color (if (boundp 'aperture-accent) aperture-accent 'mauve))))
      (set-face-attribute 'org-modern-date-active nil :background surface0 :foreground text)
      (set-face-attribute 'org-modern-time-active nil :background accent :foreground crust :weight 'semibold)
      (set-face-attribute 'org-modern-date-inactive nil :background surface0 :foreground overlay2)
      (set-face-attribute 'org-modern-time-inactive nil :background surface1 :foreground subtext0)
      (set-face-attribute 'org-modern-done nil :background surface0 :foreground (catppuccin-get-color 'green))
      (set-face-attribute 'org-modern-tag nil :background surface0 :foreground subtext1 :inverse-video nil)
      (setq org-modern-todo-faces org-todo-keyword-faces))))

(use-package org-appear
  :hook (org-mode . org-appear-mode))

(use-package org-fragtog
  :hook (org-mode . org-fragtog-mode))

(provide 'aperture-org)
