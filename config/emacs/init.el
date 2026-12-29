;;; init.el --- Wadii's Emacs configuration -*- lexical-binding: t; -*-

;;; Commentary:

;;; Code:

;; Local variables:
;; outline-minor-mode: t
;; End:

(column-number-mode 1)
(line-number-mode 1)
(tool-bar-mode -1)
(scroll-bar-mode -1)
(menu-bar-mode 1)

(global-visual-line-mode)
(global-visual-wrap-prefix-mode)

;; Show stray whitespace.
(setopt indicate-empty-lines t)
(setopt indicate-buffer-boundaries 'left)
(setopt require-final-newline t)

;; Remove message in scratch buffer.
(setopt initial-scratch-message nil)

;; Consider a period followed by a single space to be end of sentence.
(setopt sentence-end-double-space nil)

;; Use spaces, not tabs, for indentation.
(setopt indent-tabs-mode nil)

;; Display the distance between two tab stops as 4 characters wide.
(setopt tab-width 4)

(setopt enable-recursive-minibuffers t)

(setopt view-read-only t)

;; Do not move the current file while creating backup.
(setopt backup-by-copying t)

;; Disable lockfiles.
(setopt create-lockfiles nil)
(setopt remote-file-name-inhibit-cache t)
(setopt remote-file-name-inhibit-locks t)
(setopt remote-file-name-inhibit-auto-save-visited t)

(desktop-save-mode 1)

(setopt nnrss-directory (expand-file-name "news/rss" user-emacs-directory))

(setq-default bidi-display-reordering 'left-to-right
              bidi-paragraph-direction 'left-to-right)
(setq bidi-inhibit-bpa t)

(setq redisplay-skip-fontification-on-input t)

(tab-bar-mode 1)

(delete-selection-mode 1)

(setopt echo-keystrokes 1e-6)

(setopt extended-command-suggest-shorter nil)

(setopt suggest-key-bindings 0)

(setopt user-full-name "Wadii Hajji"
        user-mail-address "wadii.hajji@proton.me")

(setopt truncate-string-ellipsis "…")

(setopt uniquify-buffer-name-style 'forward)

(setopt confirm-nonexistent-file-or-buffer nil)

(setopt auto-save-no-message t)

(setopt mode-line-right-align-edge 'right-margin)

(add-to-list 'load-path (concat user-emacs-directory "lisp"))
(add-to-list 'trusted-content (concat user-emacs-directory "user-lisp/"))
(add-to-list 'trusted-content (concat user-emacs-directory "lisp/"))
(add-to-list 'trusted-content (concat user-emacs-directory "early-init.el"))

(defvar-keymap wh-notes-map
  :doc "Keymap for my notes commands.")
(defvar-keymap wh-map
  :doc "Keymap for my commands."
  "r" wh-notes-map
  "b" #'scratch-buffer
  "D" #'wh-insert-date)

(require 'package)
(unless package-archive-contents
  (package-refresh-contents))

(use-package no-littering
  :ensure t
  :custom
  (custom-file (no-littering-expand-etc-file-name "custom.el"))
  :config
  (no-littering-theme-backups))
(use-package elisp-mode
  :ensure nil
  :custom (elisp-fontify-semantically t))
(use-package package
  :ensure nil
  :bind
  (:map wh-map ("p" . list-packages))
  :custom
  (package-autosuggest-mode t)
  (package-menu-use-current-if-no-marks nil))
(use-package find-file
  :ensure nil
  :custom
  (find-file-visit-truename t))
(use-package vc
  :ensure nil
  :custom
  (vc-use-incoming-outgoing-prefixes t)
  (vc-deduce-backend-nonvc-modes t)
  (vc-follow-symlinks t))
(use-package imenu
  :ensure nil
  :custom
  (imenu-auto-rescan t)
  (imenu-max-item-length 160))
(use-package goto-addr
  :ensure nil
  :commands (goto-address-mode)
  :hook (prog-mode . goto-address-prog-mode))
(use-package xref
  :ensure nil
  :config (global-xref-mouse-mode +1)
  :custom
  (xref-search-program 'ripgrep)
  (xref-show-xrefs-function #'consult-xref)
  (xref-show-definitions-function #'consult-xref))
(use-package display-fill-column-indicator
  :ensure nil
  :hook ((text-mode prog-mode) . display-fill-column-indicator-mode))
(use-package tramp
  :ensure nil
  :config
  (unless (string-search tramp-file-name-regexp vc-ignore-dir-regexp)
    (setq vc-ignore-dir-regexp
          (format "\\(?:%s\\)\\|\\(?:%s\\)"
                  vc-ignore-dir-regexp tramp-file-name-regexp)))
  :custom
  (tramp-default-method "scp")
  (tramp-use-scp-direct-remote-copying t)
  (tramp-copy-size-limit (* 1024 1024)) ;; 1MB
  (tramp-verbose 1)
  (tramp-direct-async-process t)
  (tramp-use-connection-share t))
(use-package isearch
  :ensure nil
  :custom
  (isearch-allow-motion t)
  (isearch-allow-scroll 'unlimited)
  (isearch-repeat-on-direction-change t)
  (isearch-wrap-pause 'no)
  (isearch-lazy-count t)
  (search-default-mode #'char-fold-to-regexp))
(use-package ibuffer
  :ensure nil
  :custom
  (ibuffer-human-readable-size t)
  :bind ([remap list-buffers] . ibuffer))
(use-package hippie-expand
  :ensure nil
  :bind ([remap dabbrev-expand] . hippie-expand))
(use-package diminish
  :ensure t)
(use-package minions
  :ensure t
  :config
  (minions-mode)
  :custom
  (minions-mode-line-lighter "…")
  (minions-prominent-modes '(flymake-mode lsp-mode)))
(use-package dired
  :ensure nil
  :bind (:map dired-mode-map
              ("_" . dired-create-empty-file))
  :custom
  (dired-dwim-target t)
  (dired-listing-switches "-vhalgo --group-directories-first")
  (dired-mouse-drag-files t)
  (dired-use-ls-dired t)
  (dired-recursive-copies 'always)
  (dired-recursive-deletes 'always)
  (dired-create-destination-dirs 'ask)
  (dired-create-destination-dirs-on-trailing-dirsep t)
  (dired-kill-when-opening-new-dired-buffer t)
  (dired-auto-revert-buffer t)
  (insert-directory-program (if (eq system-type 'darwin) "gls" "ls"))
  (delete-by-moving-to-trash nil))
(use-package dired-x
  :ensure nil
  :after dired
  :hook
  (dired-mode . dired-omit-mode)
  (dired-mode . dired-hide-details-mode)
  (dired-mode . hl-line-mode)
  :custom
  (dired-omit-size-limit 60000)
  (dired-omit-verbose nil))
(use-package dired-filter
  :after dired
  :ensure t
  :bind (:map dired-mode-map ("/" . dired-filter-map)))
(use-package dired-rsync
  :ensure t
  :after dired
  :bind (:map dired-mode-map ("C-c C-r" . dired-rsync))
  :custom
  (dired-rsync-command (if (eq system-type 'darwin) "/opt/homebrew/bin/rsync" "rsync")))
(use-package hl-line
  :ensure nil
  :hook ((fundamental-mode text-mode prog-mode tabulated-list-mode) . hl-line-mode))
(use-package hl-todo
  :ensure t)
(use-package dired-aux
  :ensure nil
  :custom
  (dired-vc-rename-file t))
(use-package nerd-icons
  :ensure t
  :config
  (add-to-list 'nerd-icons-mode-icon-alist '(ghostel-mode nerd-icons-mdicon "nf-md-ghost" :face nerd-icons-purple))
  (add-to-list 'nerd-icons-mode-icon-alist '(gleam-ts-mode nerd-icons-devicon "nf-dev-gleam" :face nerd-icons-pink))
  (add-to-list 'nerd-icons-extension-icon-alist '("gleam" nerd-icons-devicon "nf-dev-gleam" :face nerd-icons-pink))
  :custom
  (nerd-icons-font-family "Symbols Nerd Font Mono"))
(use-package nerd-icons-dired
  :ensure t
  :hook
  (dired-mode . nerd-icons-dired-mode))
(use-package nerd-icons-completion
  :ensure t
  :hook (marginalia-mode . nerd-icons-completion-marginalia-setup))
(use-package fish-completion
  :ensure t
  :hook
  (eshell-mode . fish-completion-mode)
  (shell-mode . fish-completion-mode))
(use-package rainbow-mode
  :ensure t
  :custom
  (rainbow-ansi-colors nil)
  (rainbow-x-colors nil)
  :bind (:map ctl-x-x-map
              ("c" . rainbow-mode)))
(use-package tab-bar
  :ensure nil
  :bind ("s-t" . tab-new)
  :custom
  (tab-bar-auto-width nil)
  (tab-bar-new-button-show t)
  (tab-bar-close-button-show t))
(use-package winner
  :ensure nil
  :init (winner-mode))
(use-package paren
  :ensure nil
  :custom
  (show-paren-delay 0.1)
  (show-paren-highlight-openparen t)
  (show-paren-when-point-inside-paren t)
  (show-paren-when-point-in-periphery t)
  :config
  (show-paren-mode))
(use-package windsize
  :ensure t
  :hook (after-init . windsize-default-keybindings))
(use-package window
  :ensure nil
  :config
  (add-to-list 'display-buffer-alist
               '("\\*Help"
                 (display-buffer-same-window)))
  (add-to-list 'display-buffer-alist
               '("\\*info"
                 (display-buffer-same-window)))
  (add-to-list 'display-buffer-alist
               '("\\*helpful"
                 (display-buffer-same-window)))
  :bind
  (:map window-prefix-map ("R" . unbury-buffer))
  :custom
  (window-combination-resize nil)
  (quit-restore-window-no-switch t)
  (switch-to-buffer-obey-display-actions t))
(use-package repeat
  :ensure nil
  :hook (after-init . repeat-mode))
(use-package mb-depth
  :ensure nil
  :init (minibuffer-depth-indicate-mode 1))
(use-package emacs
  :config
  (defun wh-simple-keyboard-quit-dwim ()
    "Do-What-I-Mean behaviour for a general `keyboard-quit'.

The generic `keyboard-quit' does not do the expected thing when
the minibuffer is open.  Whereas we want it to close the
minibuffer, even without explicitly focusing it.

The DWIM behaviour of this command is as follows:

- When the region is active, disable it.
- When a minibuffer is open, but not focused, close the minibuffer.
- When the Completions buffer is selected, close it.
- In every other case use the regular `keyboard-quit'."
    (interactive)
    (cond
     ((region-active-p)
      (keyboard-quit))
     ((derived-mode-p 'completion-list-mode)
      (delete-completion-window))
     ((> (minibuffer-depth) 0)
      (abort-recursive-edit))
     (t
      (keyboard-quit))))
  (dolist (bind '("C-<wheel-down>" "C-<wheel-up>" "C-<mouse-4>" "C-<mouse-5>"))
    (define-key global-map (kbd bind) nil))
  :init
  (add-hook 'minibuffer-setup-hook #'cursor-intangible-mode)
  (add-hook 'after-save-hook
            'executable-make-buffer-file-executable-if-script-p)
  :bind
  ("C-g" . wh-simple-keyboard-quit-dwim)
  ("M-z" . zap-up-to-char)
  ("M-Z" . zap-to-char)
  ("C-M-z" . delete-pair)
  ("C-M-j" . duplicate-dwim)
  ("M-u" . upcase-dwim)
  ("M-l" . downcase-dwim)
  ("M-c" . capitalize-dwim)
  ("M-=" . count-words)
  ("C-x O" . (lambda ()
               (interactive)
               (setq repeat-map 'other-window-repeat-map)
               (other-window -1)))
  ("M-g M-c" . switch-to-minibuffer)
  ("C-x C-#" . server-edit-abort)
  :bind-keymap ("C-c w" . wh-map)
  :custom
  (confirm-kill-emacs 'yes-or-no-p)
  (minibuffer-prompt-properties
   '(read-only t intangible t cursor-intangible t face minibuffer-prompt))
  (tab-always-indent t)
  (default-transient-input-method "latin-1-prefix")
  (text-mode-ispell-word-completion nil)
  (read-extended-command-predicate #'command-completion-default-include-p)
  (comment-fill-column 80)
  (x-underline-at-descent-line t)
  (auto-revert-avoid-polling t)
  (custom-safe-themes t)
  (set-mark-command-repeat-pop t)
  (save-interprogram-paste-before-kill t)
  (kill-do-not-save-duplicates t)
  (mouse-yank-at-point t)
  (yank-excluded-properties t)
  (exchange-point-and-mark-highlight-region nil))
(use-package autorevert
  :ensure nil
  :config
  (setq auto-revert-interval 1)
  (global-auto-revert-mode +1)
  :custom
  (global-auto-revert-non-file-buffers t))
(use-package whitespace
  :ensure nil
  :hook
  ((prog-mode text-mode) . whitespace-mode)
  :custom
  (whitespace-style '(face trailing empty tabs)))
(use-package simple
  :ensure nil
  :custom
  (visual-line-fringe-indicators '(left-curly-arrow nil))
  (visual-wrap-extra-indent 2))
(use-package time
  :ensure nil
  :custom
  (world-clock-list '(("America/Chicago" "Chicago")
                      ("America/Montreal" "Montreal")
                      ("Europe/Paris" "Paris")
                      ("Africa/Casablanca" "Rabat"))))
(use-package async
  :ensure t
  :config (dired-async-mode 1))
(use-package which-func
  :ensure nil
  :custom
  (which-func-update-delay 1.0))
(use-package project
  :ensure nil
  :bind
  (:map project-prefix-map ("C-f" . project-root-find-file))
  :custom
  (project-vc-extra-root-markers '(".project"))
  (project-list-exclude '("~/dev/sources/*"))
  (project-switch-commands #'project-prefix-or-any-command))
(use-package savehist
  :ensure nil
  :custom
  (history-length 1000)
  (history-delete-duplicates t)
  (savehist-save-minibuffer-history t)
  (savehist-additional-variables nil)
  :init
  (savehist-mode 1))
(use-package undo-fu-session
  :ensure t
  :config (undo-fu-session-global-mode))
(use-package minibuffer
  :ensure nil
  :custom
  (read-file-name-completion-ignore-case t)
  (read-buffer-completion-ignore-case t)
  (completion-cycle-threshold nil)
  (completion-ignore-case t)
  (completion-styles '(orderless basic))
  (completion-category-overrides '((file (styles basic partial-completion)))))
(use-package vertico
  :ensure t
  :custom
  (vertico-cycle t)
  :bind
  (:map vertico-map
        ("RET" . vertico-directory-enter)
        ("DEL" . vertico-directory-delete-char)
        ("M-DEL" . vertico-directory-delete-word))
  :init
  (vertico-mode +1)
  (vertico-reverse-mode +1)
  (vertico-mouse-mode -1))
(use-package vertico-repeat
  :after vertico
  :ensure nil
  :bind
  ("M-R" . vertico-repeat-select)
  :hook
  (minibuffer-setup . vertico-repeat-save))
(use-package tmm
  :ensure nil
  :config
  (advice-add #'tmm-add-prompt :after #'minibuffer-hide-completions))
(use-package ffap
  :ensure nil
  :custom
  (ffap-machine-p-known 'reject)
  (ffap-prefer-remote-file t)
  :config
  (advice-add #'ffap-menu-ask :around
              (lambda (&rest args)
                (cl-letf (((symbol-function #'minibuffer-completion-help)
                           #'ignore))
                  (apply args)))))
(use-package markdown-mode
  :ensure t
  :custom
  (markdown-command "pandoc")
  (markdown-fontify-code-blocks-natively nil)
  (markdown-xhtml-header-content "<meta name=\"color-scheme\" content=\"light dark\">"))
(use-package rainbow-delimiters
  :ensure t
  :hook ((emacs-lisp-mode ielm-mode lisp-interaction-mode lisp-mode) . rainbow-delimiters-mode))
(use-package magit
  :ensure t
  :after transient
  :pin releases
  :bind
  (:map project-prefix-map
        ("m" . magit-project-status)
        ("M" . magit-project-dispatch))
  :config
  (magit-add-section-hook 'magit-status-sections-hook #'magit-insert-worktrees nil t)
  (magit-add-section-hook 'magit-status-sections-hook #'magit-insert-modules nil t)
  :custom
  (magit-define-global-key-bindings 'recommended)
  (magit-display-buffer-function 'magit-display-buffer-same-window-except-diff-v1)
  (magit-format-file-function 'magit-format-file-nerd-icons)
  (magit-save-repository-buffers nil)
  (magit-process-apply-ansi-colors t)
  (magit-repository-directories '(("~/dev/sources". 1)))
  (magit-tramp-pipe-stty-settings 'pty)
  (magit-diff-refine-hunk t)
  (magit-diff-fontify-hunk nil)
  (magit-diff-specify-hunk-foreground t)
  (magit-diff-use-indicator-faces t)
  (magit-delete-by-moving-to-trash nil)
  (magit-branch-name-suggestions '("wh/"))
  (magit-prefer-remote-upstream t)
  (magit-diff-extra-stat-arguments
   '("--stat-width=250" "--stat-name-width=200" "--stat-graph-width=20")))
(use-package forge
  :ensure t
  :after magit
  :pin releases
  :custom
  (forge-owned-accounts '(("hwadii"))))
(use-package git-modes
  :ensure t)
(use-package transient
  :pin melpa
  :ensure t)
(use-package doc-view
  :ensure nil
  :custom
  (doc-view-resolution 300))
(use-package emureader
  :if (eq system-type 'darwin)
  :ensure t)
(use-package org
  :ensure t
  :pin gnu
  :init
  (require 'ox-md)
  :config
  (org-babel-do-load-languages
   'org-babel-load-languages
   '((shell . t)
     (emacs-lisp . t)
     (sql . t)))
  :custom
  (org-hide-emphasis-markers nil)
  (org-pretty-entities t)
  (org-agenda-tags-column 0)
  (org-tags-column 0)
  (org-insert-heading-respect-content t)
  (org-fold-catch-invisible-edits 'smart)
  (org-ellipsis "…")
  (org-auto-align-tags nil)
  (org-special-ctrl-a/e t)
  :hook
  (org-mode . auto-fill-mode))
(use-package org-agenda
  :ensure nil
  :custom
  (org-agenda-files '("~/dev/notes/docket.org"))
  (org-agenda-skip-scheduled-if-done t)
  :bind
  (:map wh-map ("a" . org-agenda)))
(use-package org-modern
  :ensure t
  :custom
  (org-modern-star 'fold)
  :hook
  (org-mode . org-modern-mode)
  (org-agenda-finalize-hook . org-modern-agenda))
(use-package outline
  :ensure nil
  :custom
  (outline-minor-mode-cycle t))
(use-package verb
  :ensure t
  :after org
  :config (keymap-set org-mode-map "C-c C-r" verb-command-map))
(use-package re-builder
  :ensure nil
  :custom
  (reb-re-syntax 'string))
(use-package diff-hl
  :ensure t
  :hook ((magit-post-refresh . diff-hl-magit-post-refresh)
         (magit-pre-refresh . diff-hl-magit-pre-refresh)
         (dired-mode . diff-hl-dired-mode-unless-remote))
  :config (global-diff-hl-mode)
  :custom
  (diff-hl-flydiff-mode t)
  (diff-hl-draw-borders t)
  (diff-hl-show-staged-changes nil))
(use-package ediff
  :ensure nil
  :init
  (defvar ue-ediff-window-config nil "Window config before ediffing")
  :hook
  ((ediff-before-setup . (lambda ()
                           (setq ue-ediff-window-config (current-window-configuration))))
   ((ediff-suspend ediff-quit) . (lambda () (set-window-configuration ue-ediff-window-config)))
   (ediff-cleanup . (lambda () (ediff-janitor t nil))))
  :custom
  (ediff-window-setup-function 'ediff-setup-windows-plain)
  (ediff-split-window-function 'split-window-horizontally))
(use-package diff
  :ensure nil
  :custom
  (diff-font-lock-syntax nil)
  (diff-font-lock-prettify t))
(use-package shr
  :ensure nil
  :custom
  (shr-use-colors nil)
  (shr-use-fonts nil))
(use-package treesit
  :ensure nil
  :custom
  (treesit-enabled-modes t)
  (treesit-auto-install-grammar 'ask))
(use-package rust-mode :ensure t)
(use-package json-mode :ensure t)
(use-package zig-mode :ensure t)
(use-package zig-ts-mode
  :ensure t
  :mode "\\.zig\\'")
(use-package ruby-mode
  :ensure t
  :config
  :hook (ruby-ts-mode . (lambda ()
                          (setq fill-column 140)))
  :custom
  (ruby-method-call-indent nil)
  (ruby-method-params-indent nil)
  (ruby-bracketed-args-indent nil)
  (ruby-flymake-use-rubocop-if-available t))
(use-package scala-ts-mode
  :ensure t
  :mode "\\.scala'")
(use-package apheleia
  :ensure t
  :config
  (add-to-list 'apheleia-formatters '(csharpier "dotnet" "csharpier" "--write-stdout"))
  :bind ("C-c l f" . apheleia-format-buffer))
(use-package remember
  :ensure nil
  :config
  (defun wh-find-notes-file ()
    "Find notes file from notes directory."
    (interactive)
    (find-file "~/code/notes/notes"))
  :bind (:map wh-notes-map
              ("r" . remember)
              ("o" . remember-notes)
              ("n" . wh-find-notes-file))
  :custom
  (remember-notes-initial-major-mode 'org-mode)
  (remember-in-new-frame t)
  (remember-data-file "~/code/notes/remember"))
(use-package completion-preview
  :ensure nil
  :custom (global-completion-preview-modes '(prog-mode)))
(use-package corfu
  :ensure t
  :after orderless
  :init
  (global-corfu-mode)
  (add-hook 'completion-at-point-functions #'cape-dabbrev)
  (add-hook 'completion-at-point-functions #'cape-file)
  :custom
  (corfu-auto nil)
  (corfu-cycle t)
  :hook
  (corfu-mode . (lambda ()
                  (setq-local completion-styles '(orderless-literal-only basic)
                              completion-category-overrides nil
                              completion-category-defaults nil))))
(use-package corfu-popupinfo
  :ensure nil
  :after corfu
  :custom
  (corfu-popupinfo-delay '(1.25 . 0.5))
  (corfu-popupinfo-hide t)
  (corfu-preview-current nil)
  :config
  (corfu-popupinfo-mode 1))
(use-package cape
  :ensure t
  :bind ("C-c p" . cape-prefix-map))
(use-package ghostel
  :ensure t
  :pin melpa
  :bind
  ("M-#" . ghostel-shell-command)
  (:map project-prefix-map ("t" . ghostel-project))
  :config
  (setopt ghostel-keymap-exceptions
          (append ghostel-keymap-exceptions '("M-o" "C-S-<right>"
                                              "C-S-<left>" "C-S-<up>"
                                              "C-S-<down>" "M-s" "M-!" "M-&")))
  :custom
  (ghostel-module-auto-install 'download)
  (ghostel-status-mode-line-labels 'words))
(use-package ghostel-eshell
  :ensure nil
  :hook (eshell-load . ghostel-eshell-visual-command-mode)
  :custom
  (ghostel-eshell-track-title t))
(use-package ghostel-compile
  :ensure nil
  :config
  (ghostel-compile-global-mode)
  :custom
  (ghostel-compile-global-mode-excluded-modes '(grep-mode rg-mode)))
(use-package ghostel-comint
  :ensure nil
  :hook
  (shell-mode . ghostel-comint-mode))
(use-package consult-ghostel
  :after (ghostel consult)
  :ensure t
  :bind (:map project-prefix-map
              ("T" . consult-ghostel-project)
              :map ghostel-semi-char-mode-map
              ("C-c h" . consult-ghostel-history)))
(use-package which-key
  :ensure nil
  :pin gnu
  :custom
  (which-key-echo-keystrokes echo-keystrokes)
  (which-key-show-early-on-C-h t)
  (which-key-idle-delay 10000.1)
  (which-key-idle-secondary-delay 0.05)
  :config (which-key-mode))
(use-package compile
  :ensure nil
  :custom
  (compilation-scroll-output 'first-error)
  (compilation-max-output-line-length nil))
(use-package fish-mode
  :ensure t)
(use-package jinx
  :ensure t
  :hook ((markdown-mode org-mode tex-mode) . jinx-mode)
  :bind
  ("M-$" . jinx-correct)
  ("C-M-$" . jinx-languages))
(use-package password-store
  :pin melpa
  :ensure t)
(use-package rg
  :ensure t
  :config (rg-enable-default-bindings)
  :custom
  (rg-executable "rg"))
(use-package rg-isearch
  :ensure nil
  :after rg
  :bind (:map isearch-mode-map ("M-s R" . rg-isearch-menu)))
(use-package grep
  :ensure nil
  :custom
  (grep-use-headings t))
(use-package eshell
  :ensure nil
  :bind
  ("C-x C-z" . eshell)
  :hook
  (eshell-mode . abbrev-mode)
  (eshell-mode . goto-address-mode)
  :config
  (defalias 'eshell/v 'eshell/ghostel)
  (defun wh-eshell-send-input-under-ghostel ()
    "Send the current Eshell input, running it under ghostel.
Prefixes the input with the `ghostel' built-in so full-screen
programs get a real terminal.  With point on old input, that input
is reused."
    (interactive)
    (let ((input (string-trim
                  (if (< (point) eshell-last-output-end)
                      (eshell-get-old-input)
                    (buffer-substring-no-properties
                     eshell-last-output-end (point-max))))))
      (goto-char (point-max))
      (delete-region eshell-last-output-end (point-max))
      (unless (or (string-empty-p input)
                  (string-match-p "\\`\\(?:v\\|ghostel\\)\\(?:[[:space:]]\\|\\'\\)" input))
        (setq input (concat "ghostel " input)))
      (insert input))
    (eshell-send-input))
  :custom
  (eshell-prefer-lisp-functions t)
  (eshell-scroll-to-bottom-on-output nil)
  (eshell-scroll-show-maximum-output nil)
  (eshell-banner-message "")
  (eshell-history-size (* 1024 256))
  (eshell-history-append t)
  (eshell-hist-ignoredups t)
  (eshell-buffer-maximum-lines 4096)
  (eshell-history-isearch 'dwim))
(use-package esh-mode
  :ensure nil
  :after eshell
  :bind (:map eshell-mode-map
              ("C-<return>" . wh-eshell-send-input-under-ghostel)))
(use-package em-hist
  :ensure nil
  :after consult
  :bind
  (:map eshell-hist-mode-map
        ("M-s" . nil)
        ("M-r" . nil)))
(use-package marginalia
  :ensure t
  :custom (marginalia-mode 1))
(use-package orderless
  :ensure t
  :after vertico
  :config
  (orderless-define-completion-style orderless-literal-only
    (orderless-style-dispatchers nil)
    (orderless-matching-styles '(orderless-literal)))
  :custom
  (orderless-matching-styles '(orderless-literal orderless-regexp)))
(use-package casual-avy
  :ensure t
  :custom
  (casual-avy-keybinding "s-:"))
(use-package casual
  :ensure t
  :after casual-avy
  :init (casual-init)
  :bind (:map dired-mode-map ("s" . casual-dired-sort-by-tmenu))
  :custom
  (casual-init-hook
   '(casual-agenda-init casual-calc-init casual-calendar-init
                        casual-eshell-init casual-eww-init
                        casual-ibuffer-init casual-image-init
                        casual-info-init casual-compile-init
                        casual-man-init casual-org-init casual-re-builder-init
                        casual-avy-init casual-agenda-init))
  (casual-lib-use-unicode nil)
  :bind
  (:map wh-map ("t" . casual-timezone-tmenu))
  (:map project-prefix-map ("?" . casual-editkit-project-tmenu)))
(use-package ef-themes
  :after modus-themes
  :ensure t)
(use-package au-themes
  :after modus-themes
  :pin nongnu)
(use-package envrc
  :ensure t
  :hook (after-init . envrc-global-mode)
  :bind ("C-c e" . envrc-command-map))
(use-package helpful
  :ensure t
  :bind (([remap describe-command] . helpful-command)
         ([remap describe-function] . helpful-callable)
         ([remap describe-key] . helpful-key)
         ([remap describe-symbol] . helpful-symbol)
         ([remap describe-variable] . helpful-variable)
         ("C-h F" . helpful-function)
         ("C-h K" . describe-keymap)
         :map helpful-mode-map
         ([remap revert-buffer] . helpful-update)))
(use-package operate-on-number
  :ensure t
  :config
  (defvar-keymap operate-on-number-repeat-map
    :repeat t
    "+" #'apply-operation-to-number-at-point
    "-" #'apply-operation-to-number-at-point)
  (define-key global-map (kbd "C-c n") operate-on-number-repeat-map))
(use-package webjump
  :ensure nil
  :bind (:map wh-map ("w" . webjump))
  :custom
  (webjump-sites '(("DuckDuckGo"
                    . [simple-query "https://lite.duckduckgo.com"
                                    "https://lite.duckduckgo.com/lite/?q=" ""])
                   ("Wikipedia"
                    . [simple-query "https://wikipedia.org"
                                    "https://wikipedia.org/w/?search=" ""])
                   ("Nixpkgs"
                    . [simple-query "https://search.nixos.org"
                                    "https://search.nixos.org/packages?channel=unstable&query=" ""])
                   ("Homebrew"
                    . [simple-query "https://brew.sh"
                                    "https://formulae.brew.sh/formula/" ""])
                   )))
(use-package embark
  :ensure t
  :config
  (defun wh-embark-webjump (term)
    "Open a WebJump site using TERM as its query."
    (require 'webjump)
    (require 'cl-lib)
    (cl-letf (((symbol-function 'webjump-read-string)
               (lambda (_prompt) term)))
      (webjump)))
  :bind
  ("C-." . embark-act)
  ("C-;" . embark-dwim)
  ("C-h B" . embark-bindings)
  (:map embark-general-map
        ("W" . dictionary-search)
        ("G" . wh-embark-webjump))
  :custom
  (embark-indicators
   '(embark-minimal-indicator  ; default is embark-mixed-indicator
     embark-highlight-indicator
     embark-isearch-highlight-indicator))
  (embark-quit-after-action t))
(use-package dictionary
  :ensure nil
  :bind
  (:map wh-map ("d" . dictionary-search))
  :custom
  (dictionary-server "dict.org"))
(use-package server
  :ensure nil
  :defer 1
  :custom
  (server-client-instructions nil)
  :config
  (unless (server-running-p)
    (server-start)))
(use-package so-long
  :ensure nil
  :config (global-so-long-mode))
(use-package avy
  :ensure t
  :config
  (defun avy-action-embark (pt)
    (unwind-protect
        (save-excursion
          (goto-char pt)
          (embark-act))
      (select-window
       (cdr (ring-ref avy-ring 0))))
    t)
  (setf (alist-get ?. avy-dispatch-alist) 'avy-action-embark))
(use-package ace-window
  :ensure t
  :custom
  (aw-keys '(?a ?s ?d ?f ?g ?h ?j ?k ?l))
  :bind
  ("M-o" . ace-window))
(use-package calendar
  :ensure nil
  :bind (:map wh-map ("c" . calendar))
  :custom
  (calendar-week-start-day 1)
  (calendar-latitude [48 51 24 north])
  (calendar-longitude [2 21 07 east])
  (calendar-location-name "Paris, FR")
  (calendar-mark-holidays t)
  (calendar-date-style 'european)
  (calendar-mark-diary-entries-flag t))
(use-package consult
  :bind
  ("C-c M-x" . consult-mode-command)
  ("C-c h" . consult-history)
  ("C-c m" . consult-man)
  ("C-c i" . consult-info)
  ("C-x b" . consult-buffer)
  ("C-x 4 b" . consult-buffer-other-window)
  ("C-x 5 b" . consult-buffer-other-frame)
  ("C-x t b" . consult-buffer-other-tab)
  ("C-x r b" . consult-bookmark)
  ("C-x p b" . consult-project-buffer)
  ("C-x M-:" . consult-complex-command)
  ("C-x r b" . consult-bookmark)
  ("M-g M-e" . consult-compile-error)
  ("M-g M-f" . consult-flymake)
  ("M-g M-g" . consult-goto-line)
  ("M-g M-o" . consult-outline)
  ("M-g M-i" . consult-imenu)
  ("M-g M-m" . consult-mark)
  ("M-g M-SPC" . consult-global-mark)
  ("M-s M-y" . consult-yank-pop)
  ("M-s M-d" . consult-fd)
  ("M-s M-r" . consult-ripgrep)
  ("M-s M-l" . consult-line)
  ("M-g M-r" . consult-grep-match)
  (:map isearch-mode-map ("M-s l" . consult-line))
  :init
  (setq register-preview-delay 0.5
        register-preview-function #'consult-register-format)
  :custom
  (consult-narrow-key "<")
  (consult-man-args "man -k"))
(use-package embark-consult
  :ensure t
  :after (embark consult))
(use-package mouse
  :ensure nil
  :config
  (context-menu-mode)
  (mouse-shift-adjust-mode)
  :custom
  (mouse-drag-mode-line-buffer t)
  (mouse-drag-and-drop-region t)
  (mouse-drag-and-drop-region-cross-program t))
(use-package mwheel
  :ensure nil
  :custom
  (mouse-wheel-tilt-scroll t)
  (mouse-wheel-flip-direction t))
(use-package ultra-scroll
  :ensure t
  :config
  (ultra-scroll-mode 1)
  :custom
  (scroll-conservatively 3)
  (scroll-margin 0))
(use-package go-ts-mode
  :ensure nil
  :config
  (add-to-list 'auto-mode-alist '("/go\\.mod\\'" . go-mod-ts-mode))
  (add-to-list 'auto-mode-alist '("/go\\.work\\'" . go-work-ts-mode))
  :custom
  (go-ts-mode-indent-offset 4))
(use-package nushell-ts-mode
  :ensure t)
(use-package git-link
  :ensure t
  :bind (:map wh-map ("g" . git-link-dispatch)))
(use-package modus-themes
  :ensure t
  :init
  (modus-themes-include-derivatives-mode)
  :custom
  (modus-themes-mixed-fonts t)
  (modus-themes-variable-pitch-ui t)
  (modus-themes-italic-constructs t)
  (modus-themes-bold-constructs t))
(use-package smtpmail
  :ensure nil
  :custom
  (smtpmail-smtp-server "127.0.0.1")
  (smtpmail-smtp-service 1025)
  (smtpmail-stream-type 'starttls)
  (smtpmail-smtp-user "wadii.hajji@proton.me"))
(use-package sendmail
  :ensure nil
  :custom
  (send-mail-function #'smtpmail-send-it))
(use-package gnus
  :ensure nil
  :custom
  (gnus-select-method '(nnnil ""))
  (gnus-secondary-select-methods
   '((nnimap "proton"
             (nnimap-address "127.0.0.1")
             (nnimap-server-port 1143)
             (nnimap-stream starttls)
             (nnimap-authenticator login))))
  (gnus-permanently-visible-groups "INBOX\\|Sent\\|Archive")
  (message-send-mail-function #'smtpmail-send-it))
(use-package eldoc-box
  :ensure t
  :hook
  (eglot-managed-mode . eldoc-box-hover-mode)
  (eldoc-box-buffer-setup-hook . eldoc-box-prettify-ts-errors)
  :config
  (set-face-attribute 'eldoc-box-body nil :inherit 'variable-pitch)
  :custom
  (eldoc-box-clear-with-C-g t))
(use-package eldoc
  :ensure nil
  :custom
  (eldoc-echo-area-prefer-doc-buffer t)
  (eldoc-echo-area-use-multiline-p nil))
(use-package transpose-frame
  :ensure t)
(use-package editorconfig
  :ensure nil
  :pin gnu
  :init
  (editorconfig-mode 1))
(use-package exec-path-from-shell
  :ensure t
  :if (eq system-type 'darwin)
  :init
  (exec-path-from-shell-initialize)
  (exec-path-from-shell-copy-envs '("PASSWORD_STORE_DIR" "BROWSER" "COMPOSE_BAKE" "XDG_CONFIG_HOME" "RIPGREP_CONFIG_PATH"
                                    "EDITOR" "VISUAL" "PRE_COMMIT_COLOR" "LSP_USE_PLISTS" "LESS" "LS_COLORS" "LANG" "LC_ALL"
                                    "LANGUAGE" "HOMEBREW_NO_EMOJI" "DOTNET_WATCH_SUPPRESS_EMOJIS" "SSH_AUTH_SOCK")))
(use-package jq-mode
  :ensure t
  :commands jq-interactively
  :bind (:map json-mode-map
              ("C-c C-j" . jq-interactively)))
(use-package kdl-mode
  :mode "\\.kdl\\'"
  :ensure t)
(use-package expreg
  :ensure t
  :config
  (defvar-keymap expreg-repeat-map
    :repeat t
    "=" #'expreg-expand
    "-" #'expreg-contract)
  :bind (("C-=" . expreg-expand)
         ("C--" . expreg-contract)))
(use-package surround
  :ensure t
  :bind-keymap ("M-+" . surround-keymap))
(use-package csv-mode
  :ensure t)
(use-package just-ts-mode
  :ensure t)
(use-package nix-ts-mode
  :mode "\\.nix\\'"
  :ensure t)
(use-package gleam-ts-mode
  :ensure t)
(use-package substitute
  :ensure t
  :config
  :bind (:map wh-map ("s" . substitute-prefix-map))
  :hook (substitute-post-replace-functions . substitute-report-operation))
(use-package doom-modeline
  :ensure t
  :pin melpa
  :init (doom-modeline-mode 1)
  :custom
  (doom-modeline-minor-modes t)
  (doom-modeline-vcs-max-length 15)
  (doom-modeline-workspace-name nil)
  (doom-modeline-column-zero-based nil)
  (doom-modeline-total-line-number t)
  (doom-modeline-env-enable-ruby nil)
  (doom-modeline-icon t)
  (doom-modeline-lsp t)
  (doom-modeline-check 'simple)
  (doom-modeline-env-version nil)
  (doom-modeline-display-misc-in-all-mode-lines nil))
(use-package man
  :ensure nil
  :custom
  (Man-switches "-a")
  (Man-notify-method 'pushy))
(use-package info
  :ensure nil
  :if (eq system-type 'darwin)
  :custom
  (Info-additional-directory-list '("/opt/homebrew/share/info")))
(use-package stillness-mode
  :disabled
  :ensure t)
  ;; :init (stillness-mode))
(use-package request
  :ensure t)
(use-package elfeed
  :pin melpa
  :ensure t
  :commands elfeed
  :custom
  (elfeed-feeds '(("fever+https://wadii@feed.exondation.com"
                   :api-url "https://feed.exondation.com/fever/"
                   :use-authinfo t))))
(use-package elfeed-protocol
  :ensure t
  :after elfeed
  :config
  (elfeed-protocol-enable)
  :custom
  (elfeed-protocol-fever-update-unread-only t)
  (elfeed-protocol-fever-fetch-category-as-tag t))
(use-package ns-auto-titlebar
  :ensure t
  :if (eq system-type 'darwin)
  :config (ns-auto-titlebar-mode))
(use-package doric-themes
  :ensure t
  :vc (:url "https://github.com/protesilaos/doric-themes" :rev "main"))
(use-package posframe
  :ensure t
  :pin gnu)
(use-package htmlize
  :ensure t)
(use-package python
  :ensure nil
  :interpreter ("uv" . python-ts-mode)
  :custom
  (python-indent-guess-indent-offset-verbose nil))
(use-package css-mode
  :ensure nil
  :custom
  (css-indent-offset 2))
(use-package typst-ts-mode
  :ensure t)
(use-package typescript-ts-mode
  :ensure nil
  :mode ("\\.[cm]ts\\'" . typescript-ts-mode-maybe))
(use-package gleam-ts-mode
  :ensure t)
(use-package tempel
  :ensure t
  :bind ("M-*" . tempel-complete))
(use-package sql
  :ensure nil
  :custom
  (sql-postgres-login-params '(user password server database port)))
(use-package js
  :ensure nil
  :custom
  (js-indent-level 2)
  :mode
  ("\\.[cm]js\\'" . javascript-mode))
(use-package fontaine
  :ensure t
  :init (fontaine-mode 1)
  :config (fontaine-set-preset t)
  :bind (:map wh-map ("f" . fontaine-set-preset))
  :custom
  (fontaine-presets
   '((t
      :default-family "DejaVuSansM Nerd Font"
      :default-height 110
      :default-weight regular
      :default-width normal
      :fixed-pitch-weight regular
      :variable-pitch-family "Work Sans"
      :variable-pitch-weight regular
      :variable-pitch-height 120)
     (macos
      :default-height 130
      :fixed-pitch-height 130
      :variable-pitch-height 140))))
(set-fontset-font t nil "DejaVuSansM Nerd Font" nil 'append)
(set-fontset-font t 'symbol "DejaVuSansM Nerd Font" nil 'prepend)
(set-fontset-font t nil "Symbols Nerd Font" nil 'append)
(set-fontset-font t 'emoji (font-spec :family "Noto Color Emoji"))

;;; LSP
(use-package eglot
  :ensure t
  :custom
  (eglot-autoshutdown t)
  (eglot-autoreconnect t)
  (eglot-sync-connect nil)
  (eglot-events-buffer-config '(:size 0 :format short))
  (eglot-confirm-server-edits nil)
  (eglot-extend-to-xref t)
  (eglot-connection-timeout 60)
  (eglot-code-action-indications '(eldoc-hint mode-line))
  (eglot-code-action-indicator "✓")
  (eglot-documentation-renderer #'markdown-ts-view-mode)
  :bind
  ("C-c l c" . eglot-reconnect)
  ("C-c l l" . eglot)
  ("C-c l r" . eglot-rename)
  ("C-c l s" . eglot-shutdown)
  ("C-c l i" . eglot-find-implementation)
  ("C-c l a" . eglot-code-actions)
  ("C-c l o" . eglot-code-action-organize-imports)
  ("C-c l m" . flymake-show-buffer-diagnostics)
  ("C-c l x" . eglot-reconnect)
  :hook
  (eglot-managed-mode . wh-disable-eglot-semantic-tokens)
  :config
  (defun wh-disable-eglot-semantic-tokens ()
    (eglot-semantic-tokens-mode -1))
  (add-to-list 'eglot-server-programs '((ruby-mode ruby-ts-mode) . ("ruby-lsp")))
  (add-to-list 'eglot-server-programs '(scala-ts-mode . ("metals")) t)
  (add-to-list 'eglot-server-programs '(zig-ts-mode . ("zls")) t)
  (add-to-list 'eglot-server-programs '(nix-ts-mode . ("nil")) t)
  (add-to-list 'eglot-server-programs '((tsx-mode tsx-ts-mode) . ("tailwindcss-language-server" "--stdio")) t)
  (add-to-list 'eglot-ignored-server-capabilities :documentOnTypeFormattingProvider)
  (add-to-list 'eglot-ignored-server-capabilities :inlayHintProvider)
  (add-to-list 'eglot-ignored-server-capabilities :semanticTokensProvider))

(use-package breadcrumb
  :ensure t
  :bind
  ("C-c l b" . breadcrumb-local-mode))

(use-package lsp-mode
  :disabled
  :ensure t
  :diminish (lsp-mode . "LSP")
  :custom
  (lsp-eldoc-render-all t)
  (lsp-headerline-breadcrumb-enable nil)
  (lsp-modeline-code-actions-enable nil)
  (lsp-modeline-diagnostics-enable nil)
  (lsp-enable-snippet nil)
  (lsp-enable-suggest-server-download nil)
  (lsp-auto-guess-root t)
  (lsp-progress-prefix nil)
  (lsp-disabled-clients '(ruby-ls rubocop-ls angular-ls tailwindcss))
  (lsp-enable-indentation nil)
  :hook
  (lsp-mode . lsp-enable-which-key-integration))

(use-package flymake
  :ensure nil
  :hook (prog-mode . flymake-mode)
  :config
  (defvar-keymap flymake-goto-repeat-map
    :repeat t
    "n" #'flymake-goto-next-error
    "p" #'flymake-goto-prev-error)
  :bind
  (:map flymake-mode-map
        ("C-c ! n" . flymake-goto-next-error)
        ("C-c ! p" . flymake-goto-prev-error))
  :custom
  (flymake-show-diagnostics-at-end-of-line nil)
  (flymake-no-changes-timeout 0.5))

;;; Work laptop
(when (string-equal (system-name) 'silverwing)
  (use-package sql
    :ensure nil
    :config
    (add-to-list 'sql-connection-alist '("tenderbolt-dev"
                                         (sql-product 'postgres)
                                         (sql-server "127.0.0.1")
                                         (sql-port 54322)
                                         (sql-user "postgres")
                                         (sql-password "postgres")
                                         (sql-database "postgres")))
    (add-to-list 'sql-connection-alist '("tenderbolt-test"
                                         (sql-product 'postgres)
                                         (sql-server "127.0.0.1")
                                         (sql-port 5432)
                                         (sql-user "postgres")
                                         (sql-password "postgres")
                                         (sql-database "postgres"))))
  (use-package mise
    :commands (global-mise-mode mise-update-dir)
    :ensure t)
  (use-package magit
    :config
    (add-to-list 'magit-repository-directories '("~/dev/tenderbolt" . 1)))
  (use-package fontaine
    :ensure nil
    :config (fontaine-set-preset 'macos))
  (use-package wh-watch
    :ensure nil
    :defer t
    :custom
    (wh-watch-player "iina")
    (wh-watch-player-args '("--no-stdin"))))
(use-package ledger-mode
  :ensure t
  :custom
  (ledger-binary-path "hledger")
  (ledger-mode-should-check-version nil))
(use-package comint
  :ensure nil
  :custom
  (comint-prompt-read-only t)
  (comint-process-echoes t)
  (comint-buffer-maximum-size 4096))
(use-package shell
  :ensure nil
  :custom
  (shell-command-prompt-show-cwd t)
  (shell-completion-execonly nil)
  (async-shell-command-buffer 'rename-buffer))
(use-package kirigami
  :ensure t
  :hook ((prog-mode yaml-ts-mode) . hs-minor-mode)
  :bind
  ("C-c z o" . kirigami-open-fold)
  ("C-c z O" . kirigami-open-fold-rec)
  ("C-c z r" . kirigami-open-folds)
  ("C-c z c" . kirigami-close-fold)
  ("C-c z m" . kirigami-close-folds)
  ("C-c z a" . kirigami-toggle-fold))

(setopt disabled-command-function nil)

(load custom-file t)
(require 'wh-eshell)
(require 'wh-gptel)

(provide 'init)

;;; init.el ends here
