;;; init.el --- Sleman's Emacs configuration -*- lexical-binding: t; -*-

;; ── Bootstrap straight.el ─────────────────────────────────────────────────────
(defvar bootstrap-version)
(let ((bootstrap-file
       (expand-file-name "straight/repos/straight.el/bootstrap.el"
                         user-emacs-directory))
      (bootstrap-version 7))
  (unless (file-exists-p bootstrap-file)
    (with-current-buffer
        (url-retrieve-synchronously
         "https://raw.githubusercontent.com/radian-software/straight.el/develop/install.el"
         'silent 'inhibit-cookies)
      (goto-char (point-max))
      (eval-print-last-sexp)))
  (load bootstrap-file nil 'nomessage))

(straight-use-package 'use-package)
(setq straight-use-package-by-default t)

;; ── Nano Emacs ────────────────────────────────────────────────────────────────
(straight-use-package
  '(nano :type git :host github :repo "rougier/nano-emacs"))

(setq nano-font-family-monospaced "Fira Code"
      nano-font-family-proportional nil
      nano-font-size 14)

(require 'nano-base-colors)
(require 'nano-faces)
(require 'nano-theme-dark)
(require 'nano-theme)
(require 'nano-layout)
(require 'nano-modeline)
(require 'nano-defaults)
(require 'nano-splash)
(require 'nano-bindings)

;; ── Terminal Emacs essentials ─────────────────────────────────────────────────
(menu-bar-mode -1)
(when (display-graphic-p)
  (tool-bar-mode -1)
  (scroll-bar-mode -1))
(setq visible-bell t)

;; Mouse in terminal (ratty supports mouse)
(unless (display-graphic-p)
  (xterm-mouse-mode 1))

;; Line numbers
(global-display-line-numbers-mode 1)
(setq display-line-numbers-type 'relative)
(global-hl-line-mode 1)

;; Smart cursor in terminal
(setq x-select-enable-clipboard t
      select-enable-clipboard t
      save-interprogram-paste-before-kill t)

;; Persistence
(recentf-mode 1)
(savehist-mode 1)
(save-place-mode 1)
(setq recentf-max-saved-items 200
      history-length 200)

;; ── God Mode ──────────────────────────────────────────────────────────────────
(use-package god-mode
  :config
  (define-key god-local-mode-map (kbd ".") 'god-mode-repeat)
  (god-mode-all))

;; ── Which-key ─────────────────────────────────────────────────────────────────
(use-package which-key
  :config
  (which-key-mode 1)
  (setq which-key-idle-delay 0.5
        which-key-min-display-lines 4))

;; ── Editor ────────────────────────────────────────────────────────────────────
(use-package editorconfig
  :config (editorconfig-mode 1))

(use-package direnv
  :config (direnv-mode 1))

(setq-default tab-width 4
              indent-tabs-mode nil
              truncate-lines t)

(global-auto-revert-mode 1)

;; ── Word wrap for prose ───────────────────────────────────────────────────────
(add-hook 'text-mode-hook 'visual-line-mode)
(add-hook 'prog-mode-hook
          (lambda () (setq-local word-wrap nil)))

;; ── Misc ──────────────────────────────────────────────────────────────────────
(setq create-lockfiles nil
      auto-save-default nil
      make-backup-files nil)

;; ═══════════════════════════════════════════════════════════════════════════════
;; ── Phase 2: Core Packages ────────────────────────────────────────────────────
;; ═══════════════════════════════════════════════════════════════════════════════

;; ── Completion: Vertico + Orderless + Marginalia ──────────────────────────────
(use-package vertico
  :config
  (vertico-mode 1)
  (setq vertico-cycle t))

(use-package orderless
  :config
  (setq completion-styles '(orderless basic)
        completion-category-defaults nil
        completion-category-overrides '((file (styles partial-completion)))))

(use-package marginalia
  :config
  (marginalia-mode 1))

;; ── Consult: Enhanced commands ────────────────────────────────────────────────
(use-package consult
  :bind (("C-x b" . consult-buffer)
         ("C-x C-r" . consult-recent-file)
         ("M-y" . consult-yank-pop)
         ("M-g g" . consult-ripgrep)
         ("M-g f" . consult-find)
         ("M-s l" . consult-line)
         ("C-c h" . consult-org-agenda))
  :config
  (setq consult-narrow-key ">"
        consult-project-function (lambda () (project-root (project-current t)))))

;; ── Cape: In-buffer completion (terminal-safe) ───────────────────────────────
(use-package cape
  :bind (("C-c p p" . completion-at-point)
         ("C-c p t" . complete-tag)
         ("C-c p d" . cape-dabbrev)
         ("C-c p f" . cape-file)
         ("C-c p k" . cape-keyword)
         ("C-c p l" . cape-line))
  :config
  (add-to-list 'completion-at-point-functions #'cape-dabbrev)
  (add-to-list 'completion-at-point-functions #'cape-file)
  (add-to-list 'completion-at-point-functions #'cape-keyword))

;; ── Eglot: LSP client ─────────────────────────────────────────────────────────
(use-package eglot
  :straight (:type built-in)
  :bind (:map eglot-mode-map
              ("C-c e f" . eglot-format)
              ("C-c e r" . eglot-rename)
              ("C-c e a" . eglot-code-actions)
              ("C-c e d" . xref-find-definitions)
              ("C-c e R" . xref-find-references)
              ("C-c e h" . eldoc-box-help-at-point))
  :config
  (setq eglot-events-buffer-size 0
        eglot-autoshutdown t
        eglot-confirm-server-initiated-edits nil)
  ;; Python: prefer basedpyright if available, fall back to pyright
  (add-to-list 'eglot-server-programs
               '(python-mode . ("basedpyright-langserver" "--stdio")))
  (add-to-list 'eglot-server-programs
               '(python-ts-mode . ("basedpyright-langserver" "--stdio"))))

;; ── Vterm: Terminal inside Emacs ──────────────────────────────────────────────
(use-package vterm
  :commands vterm
  :bind ("C-c v" . vterm)
  :config
  (setq vterm-max-scrollback 10000
        vterm-shell (or (executable-find "zsh") shell-file-name)))

;; ── Magit: Git porcelain ──────────────────────────────────────────────────────
(use-package magit
  :bind ("C-x g" . magit-status))

;; ═══════════════════════════════════════════════════════════════════════════════
;; ── Phase 3: Org-mode Suite ───────────────────────────────────────────────────
;; ═══════════════════════════════════════════════════════════════════════════════

;; ── Org-mode ──────────────────────────────────────────────────────────────────
(use-package org
  :straight (:type built-in)
  :bind (("C-c l" . org-store-link)
         ("C-c a" . org-agenda)
         ("C-c c" . org-capture))
  :config
  (setq org-directory "~/Documents/org/"
        org-agenda-files '("~/Documents/org/")
        org-log-done 'time
        org-log-into-drawer t
        org-startup-indented t
        org-startup-folded 'content
        org-ellipsis " ▾"
        org-hide-emphasis-markers t
        org-imenu-depth 3
        org-use-speed-commands t
        org-startup-with-inline-images t)

  ;; Capture templates
  (setq org-capture-templates
        '(("t" "Task" entry (file+headline "~/Documents/org/inbox.org" "Tasks")
           "* TODO %?\n  %U\n  %a")
          ("n" "Note" entry (file+headline "~/Documents/org/inbox.org" "Notes")
           "* %?\n  %U")
          ("j" "Journal" entry (file+datetree "~/Documents/org/journal.org")
           "* %?\n  %U")
          ("p" "Project Task" entry (file+headline "~/Documents/org/inbox.org" "Tasks")
           "* TODO %?\n  %U\n  %a\n  :PROPERTIES:\n  :PROJECT: %^{Project}\n  :END:")))

  ;; Agenda
  (setq org-agenda-span 'week
        org-agenda-start-on-weekday 1   ; Monday
        org-deadline-warning-days 7
        org-agenda-window-setup 'current-window
        org-agenda-start-with-log-mode t)

  ;; Babel
  (org-babel-do-load-languages
   'org-babel-load-languages
   '((emacs-lisp . t)
     (python . t)
     (shell . t)
     (dot . t)
     (plantuml . t)))

  ;; Dependencies
  (require 'org-tempo))

;; ── Org-roam: Knowledge graph ─────────────────────────────────────────────────
(use-package org-roam
  :after org
  :bind (("C-c n f" . org-roam-node-find)
         ("C-c n i" . org-roam-node-insert)
         ("C-c n c" . org-roam-capture)
         ("C-c n t" . org-roam-tag-add)
         ("C-c n l" . org-roam-buffer-toggle))
  :config
  (setq org-roam-directory (file-truename "~/Documents/org/roam")
        org-roam-db-location (expand-file-name "org-roam.db" user-emacs-directory))
  (org-roam-db-autosync-mode 1))

;; ── Org-modern: Styled checkboxes, blocks ─────────────────────────────────────
(use-package org-modern
  :after org
  :config
  (setq org-modern-star 'replace
        org-modern-checkbox '((?X . #("☑" 0 1 (display (raise -0.1))))
                              (?- . #("◐" 0 1 (display (raise -0.1))))
                              (?\s . #("☐" 0 1 (display (raise -0.1))))))
  (global-org-modern-mode 1))

;; ── PlantUML: Diagram rendering ───────────────────────────────────────────────
(use-package plantuml-mode
  :mode "\\.puml\\'"
  :config
  (setq plantuml-default-exec-mode 'jar
        plantuml-jar-path (expand-file-name "~/bin/plantuml.jar"))
  (add-hook 'plantuml-mode-hook #'nano-refresh-faces))

;; ═══════════════════════════════════════════════════════════════════════════════
;; ── Phase 4: AI Hub (gptel as the center) ─────────────────────────────────────
;; ═══════════════════════════════════════════════════════════════════════════════

;; ── gptel: Multi-backend LLM chat ─────────────────────────────────────────────
(use-package gptel
  :bind (("C-c RET" . gptel-send)
         ("C-c '"   . gptel)
         :map gptel-mode-map
         ("C-c C-c" . gptel-send)
         ("C-c C-k" . gptel-abort))
  :config
  ;; Claude (Anthropic) — primary
  (setq gptel-model 'claude-3-5-sonnet-20241022
        gptel-backend
        (gptel-make-anthropic "Claude"
          :stream t
          :key (lambda () (getenv "ANTHROPIC_API_KEY"))))

  ;; Ollama — local, interchangeable with Claude
  (gptel-make-ollama "Ollama"
    :host "localhost:11434"
    :stream t
    :models '("llama3.2:latest" "codellama:latest" "mistral:latest"))

  (setq gptel-default-mode 'org-mode
        gptel-prompt-prefix-alist '((markdown-mode . "## ")
                                    (org-mode . "** ")
                                    (text-mode . "## "))))

;; ── org-ai: AI blocks inside org documents ────────────────────────────────────
(use-package org-ai
  :after org
  :config
  (setq org-ai-default-chat-model "claude-3-5-sonnet-20241022"
        org-ai-openai-api-token (lambda () (getenv "OPENAI_API_KEY")))
  (org-ai-mode 1))

;; ── aider.el: AI pair programming ─────────────────────────────────────────────
(use-package aider
  :straight (aider :type git :host github :repo "tninja/aider.el")
  :config
  (setq aider-args '("--model" "claude-3-5-sonnet-20241022"))
  (setenv "ANTHROPIC_API_KEY" (or (getenv "ANTHROPIC_API_KEY") "")))

;; ── opencode: CLI AI agent integration ───────────────────────────────────────
(defun opencode-ask (prompt)
  "Send PROMPT to opencode CLI and display result in a buffer."
  (interactive "sopencode> ")
  (let ((buffer (get-buffer-create "*opencode-output*"))
        (context (when (use-region-p)
                   (buffer-substring-no-properties (region-beginning) (region-end)))))
    (with-current-buffer buffer
      (read-only-mode -1)
      (erase-buffer)
      (org-mode)
      (insert (format "* Query: %s\n\n" prompt))
      (when context
        (insert (format "#+begin_src\n%s\n#+end_src\n\n" context))))
    (display-buffer buffer)
    (let ((proc (start-process "opencode" buffer
                               "opencode" "ask" prompt)))
      (set-process-sentinel
       proc
       (lambda (_ event)
         (when (string-match-p "finished" event)
           (with-current-buffer buffer
             (goto-char (point-min))
             (read-only-mode 1)
             (message "opencode finished"))))))))

(defun opencode-review-region ()
  "Send region to opencode for review."
  (interactive)
  (if (use-region-p)
      (let ((text (buffer-substring-no-properties (region-beginning) (region-end))))
        (opencode-ask (format "Review this and suggest improvements:\n%s" text)))
    (user-error "No region selected")))

;; ── AI keybindings (prefix C-c ;) ─────────────────────────────────────────────
;; C-c a is reserved for org-agenda. Use C-c ; for AI.
(when (executable-find "opencode")
  (global-set-key (kbd "C-c ; x") 'opencode-ask)
  (global-set-key (kbd "C-c ; r") 'opencode-review-region))
(global-set-key (kbd "C-c ; a") 'aider-transient-menu)
(global-set-key (kbd "C-c ; ;") 'gptel)
(global-set-key (kbd "C-c ; s") 'gptel-send)
