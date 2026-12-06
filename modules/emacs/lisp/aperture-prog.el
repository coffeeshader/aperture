;;; -*- lexical-binding: t; -*-

;;;; Language Modes / LSP / Code editing stuff

(use-package eglot
  :hook ((rust-ts-mode
          java-ts-mode
          zig-mode
          python-mode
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
               '(typst-ts-mode "tinymist"
                 :initializationOptions (:formatterMode "typstyle"))))

(use-package eldoc-box
  :commands eldoc-box-help-at-point)

(use-package treesit-fold
  :config
  (global-treesit-fold-mode 1))

(use-package compile
  :defer t
  :config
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
    (setq-local compile-command
                (concat "typst watch "
                        (shell-quote-argument
                         (file-name-nondirectory buffer-file-name))))))

(add-to-list 'major-mode-remap-alist '(c-mode . c-ts-mode))
(add-to-list 'major-mode-remap-alist '(c++-mode . c++-ts-mode))
(add-to-list 'major-mode-remap-alist '(java-mode . java-ts-mode))

(setq-default c-ts-mode-indent-style 'bsd
              c-ts-indent-offset 4)

(provide 'aperture-prog)
