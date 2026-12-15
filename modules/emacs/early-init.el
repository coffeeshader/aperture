;;; -*- lexical-binding: t; -*-

;; Remove unwanted/unneeded UI elements

(push '(tool-bar-lines . 0) default-frame-alist)
(push '(menu-bar-lines . 0) default-frame-alist)
(push '(vertical-scroll-bars) default-frame-alist)

(setopt inhibit-startup-screen t
        initial-scratch-message nil
        use-dialog-box nil
        use-file-dialog nil)

;; Accept pixel-exact frame sizes
(setq frame-resize-pixelwise t)

(when (featurep 'pgtk)
  (setq pgtk-wait-for-event-timeout 0.001
        pgtk-use-im-context-on-new-connection nil))

;; Faster runtime

(setq read-process-output-max (* 4 1024 1024))

(setq bidi-inhibit-bpa t)
(setq-default bidi-paragraph-direction 'left-to-right)

;; Faster startup
(defvar old-file-name-handler file-name-handler-alist)

(setq file-name-handler-alist nil)

(add-hook 'emacs-startup-hook
          (lambda ()
            (setq file-name-handler-alist
                  (delete-dups (append file-name-handler-alist old-file-name-handler)))))

(provide 'early-init)
