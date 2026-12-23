;;; -*- lexical-binding: t; -*-

;;;; Language Modes / LSP / Code editing stuff

(defvar aperture-comment-tag nil
  "Name in TODO and NOTE comments, or nil for bare tags.")
(put 'aperture-comment-tag 'safe-local-variable
     (lambda (value)
       (or (null value)
           (and (stringp value) (string-match-p "\\`[[:alnum:]_.@ -]+\\'" value)))))

(defun aperture--comment-abbrev-p ()
  "Allow comment tags in programming buffers outside strings."
  (and (derived-mode-p 'prog-mode)
       comment-start
       (not (nth 3 (syntax-ppss)))))

(defun aperture--insert-comment-tag (tag)
  "Insert TAG, starting a comment if needed."
  (unless (nth 4 (syntax-ppss))
    (cond
     ((derived-mode-p 'lisp-data-mode) (insert ";; "))
     ((and comment-start-skip (string-match-p comment-start-skip "// "))
      (insert "// "))
     (t
      (insert (string-trim-right comment-start) " ")
      (unless (string-empty-p comment-end)
        (save-excursion (insert " " (string-trim-left comment-end)))))))
  (insert tag)
  (when aperture-comment-tag
    (insert "(" aperture-comment-tag ")"))
  (insert ":"))

(use-package abbrev
  :hook (prog-mode . abbrev-mode)
  :config
  (pcase-dolist (`(,key . ,tag) '(("ttt" . "TODO") ("nnn" . "NOTE")))
    (define-abbrev global-abbrev-table key ""
      (lambda () (aperture--insert-comment-tag tag))
      :system t :case-fixed t :enable-function #'aperture--comment-abbrev-p)))

(use-package eglot
  :hook ((rust-ts-mode
          java-ts-mode
          zig-mode
          python-ts-mode
          c-ts-mode
          c++-ts-mode
          nix-mode
          typst-ts-mode
          ) . eglot-ensure)
  :config
  (setq eglot-autoshutdown t
        eglot-events-buffer-config '(:size 0 :format short)
        eglot-ignored-server-capabilities '(:documentOnTypeFormattingProvider
                                            :semanticTokensProvider)
        eglot-code-action-indications nil)
  (add-to-list 'eglot-server-programs
               '(python-ts-mode "ty" "server"))
  (add-to-list 'eglot-server-programs
               '(typst-ts-mode "tinymist"
                 :initializationOptions (:formatterMode "typstyle"))))

(use-package eldoc-box
  :commands eldoc-box-help-at-point)

(defun aperture-compilation-buffer-name (mode)
  "Separate builds by project root and Typst watchers by document."
  (when (and (equal (downcase mode) "compilation")
             (not (eq major-mode 'compilation-mode)))
    (if (and buffer-file-name (derived-mode-p 'typst-ts-mode)
             (stringp compile-command) (string-prefix-p "typst watch " compile-command))
        (format "*typst: %s*" (abbreviate-file-name buffer-file-name))
      (when-let* ((project (project-current))
                  (root (directory-file-name (project-root project))))
        (format "*compilation: %s*" (abbreviate-file-name root))))))

(defun aperture-compile-save-project-files (fn &rest args)
  "Limit pre-build saves to the current project, or just the invoking file."
  (let* ((source (current-buffer))
         (root (when-let* ((project (project-current))) (project-root project)))
         (compilation-save-buffers-predicate
          (lambda ()
            (and buffer-file-name
                 (if root
                     (file-in-directory-p buffer-file-name root)
                   (eq (current-buffer) source))))))
    (apply fn args)))

(use-package compile
  :config
  (advice-add 'compile :around #'aperture-compile-save-project-files)
  (advice-add 'recompile :around #'aperture-compile-save-project-files)
  (add-function :before-until compilation-buffer-name-function
                #'aperture-compilation-buffer-name)
  (setopt compilation-ask-about-save nil
          compilation-scroll-output t
          compilation-max-output-line-length nil
          compile-command ""))

(add-hook 'compilation-filter-hook #'ansi-color-compilation-filter)

(add-hook 'compilation-mode-hook
          (lambda () (setq-local process-connection-type nil)))

(use-package flymake
  :defer t
  :config
  (setopt flymake-indicator-type 'margins
          flymake-margin-indicators-string '((error "x" compilation-error)
                                             (warning "!" compilation-warning)
                                             (note "!" compilation-info)))
  (put 'eglot-flymake-backend 'flymake-always-safe t))

(use-package rust-mode
  :init
  (setq rust-mode-treesitter-derive t))

(use-package typst-ts-mode
  :mode "\\.typ\\'"
  :hook (typst-ts-mode . aperture-typst-watch-command))

(defun aperture-typst-watch-command ()
  "Make `compile' run typst watch on the current file."
  (when buffer-file-name
    (setq-local compilation-directory (file-name-directory buffer-file-name)
                compile-command (concat "typst watch "
                                        (shell-quote-argument (file-local-name buffer-file-name))))))

(add-to-list 'major-mode-remap-alist '(c-mode . c-ts-mode))
(add-to-list 'major-mode-remap-alist '(c++-mode . c++-ts-mode))
(add-to-list 'major-mode-remap-alist '(java-mode . java-ts-mode))
(add-to-list 'major-mode-remap-alist '(python-mode . python-ts-mode))

(setq-default c-ts-mode-indent-style 'bsd
              c-ts-indent-offset 4)

(provide 'aperture-prog)
