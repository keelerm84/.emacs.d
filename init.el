;;; init.el --- Generated from config.org; edit that instead -*- lexical-binding: t -*-

(defvar keelerm/default-font-size 150)
(defvar keelerm/default-variable-font-size 128) ; 17px
(defvar keelerm/org-directory "~/Documents/Dropbox/OrgFiles/")

;; early-init.el disables GC during startup.  Once startup is done,
;; dial the threshold back down so collections are frequent but short.
(add-hook 'emacs-startup-hook
          (lambda () (setq gc-cons-threshold (* 2 1000 1000))))

(defun keelerm/display-startup-time ()
  (message "Emacs loaded in %s with %d garbage collections."
	       (format "%.2f seconds"
		       (float-time
			(time-subtract after-init-time before-init-time)))
	       gcs-done))

(add-hook 'emacs-startup-hook #'keelerm/display-startup-time)

(defun keelerm/hsplit-last-buffer (prefix)
  "Split the window vertically and display the previous buffer.
With PREFIX, keep showing the current buffer in the new window."
  (interactive "P")
  (split-window-vertically)
  (other-window 1 nil)
  (unless prefix
	 (switch-to-next-buffer)))

(defun keelerm/vsplit-last-buffer (prefix)
  "Split the window horizontally and display the previous buffer.
With PREFIX, keep showing the current buffer in the new window."
  (interactive "P")
  (split-window-horizontally)
  (other-window 1 nil)
  (unless prefix (switch-to-next-buffer)))

(defun keelerm/delete-current-buffer-file ()
  "Removes file connected to current buffer and kills buffer."
  (interactive)
  (let ((filename (buffer-file-name))
	     (buffer (current-buffer)))
	 (if (not (and filename (file-exists-p filename)))
	     (kill-current-buffer)
	   (when (yes-or-no-p "Are you sure you want to remove this file? ")
	     (delete-file filename)
	     (kill-buffer buffer)
	     (message "File '%s' successfully removed" filename)))))

;; Initialize package sources
(require 'package)

(setq package-archives '(("melpa" . "https://melpa.org/packages/")
("elpa" . "https://elpa.gnu.org/packages/")))

(package-initialize)
(unless package-archive-contents
(package-refresh-contents))

(require 'use-package)
(setq use-package-always-ensure t)

;; Lazy-load everything by default.  Packages that must be active at
;; startup opt back in with `:demand t'; everything else loads via
;; `:bind', `:hook', `:mode', `:commands' or package autoloads.
(setq use-package-always-defer t)

;; Emacs 31 warns when it loads a file without a `lexical-binding'
;; cookie.  For installed packages (ob-swift, say) that's the author's
;; to fix, and any local fix is lost on the next update, so drop
;; the warning.
(require 'warnings)
(add-to-list 'warning-suppress-log-types '(files missing-lexbind-cookie))

(setopt package-native-compile t)

(use-package exec-path-from-shell
  :demand t
  :config
  (add-to-list 'exec-path-from-shell-variables "TODOIST_TOKEN")
  (when (memq window-system '(mac ns x))
	 (exec-path-from-shell-initialize))
  (when (daemonp)
	 (exec-path-from-shell-initialize)))

;; NOTE: If you want to move everything out of the ~/.emacs.d folder
;; reliably, set `user-emacs-directory` before loading no-littering!
					    ;(setq user-emacs-directory "~/.cache/emacs")

(use-package no-littering
  :demand t)

;; init.el is generated from config.org, so anything Customize
;; wrote there would be overwritten on the next tangle.  Keep it in
;; its own file instead.
(setq custom-file (no-littering-expand-etc-file-name "custom.el"))
(load custom-file 'noerror 'nomessage)

;; no-littering doesn't set this by default so we must place
;; auto save files in the same path as it uses for sessions
(setq auto-save-file-name-transforms
	  `((".*" ,(no-littering-expand-var-file-name "auto-save/") t)))

(setq inhibit-startup-message t)

(scroll-bar-mode -1)
(tool-bar-mode -1)
(tooltip-mode -1)
(set-fringe-mode 10)
(setq-default indent-tabs-mode nil)

(menu-bar-mode -1)

(column-number-mode)
(global-display-line-numbers-mode t)

(setopt use-short-answers t)
(set-default 'truncate-lines t)

;; Reload files changed on disk (git checkouts, edits by agents).
(global-auto-revert-mode 1)
;; Insert the closing bracket/quote automatically.
(electric-pair-mode 1)
;; Smooth pixel-based scrolling.
(pixel-scroll-precision-mode 1)

(set-frame-parameter (selected-frame) 'fullscreen 'maximized)
(add-to-list 'default-frame-alist '(fullscreen . maximized))

;; Disable line numbers for some modes
(dolist (mode '(org-mode-hook
		    term-mode-hook
		    shell-mode-hook
		    eshell-mode-hook
		    treemacs-mode-hook))
  (add-hook mode (lambda () (display-line-numbers-mode 0))))

;; Use :family/:weight rather than :font.  A :font spec has to be
;; resolved against a graphical frame, and the daemon starts without
;; one, so new frames silently fell back to the system monospace font.
(set-face-attribute 'default nil :family "JetBrains Mono" :weight 'medium :height keelerm/default-font-size)

;; Set the fixed pitch face
(set-face-attribute 'fixed-pitch nil :family "JetBrains Mono" :weight 'medium :height keelerm/default-font-size)

;; Set the variable pitch face
;; Proportional font for prose in Org (see mixed-pitch below):
;; from pacman -S ttf-fira-sans.
(set-face-attribute 'variable-pitch nil :family "Fira Sans" :weight 'regular :height keelerm/default-variable-font-size)

(bind-key "C-x 2" 'keelerm/hsplit-last-buffer)
(bind-key "C-x 3" 'keelerm/vsplit-last-buffer)
(bind-key "C-x C-k" 'keelerm/delete-current-buffer-file)

;; Make ESC quit prompts
(global-set-key (kbd "<escape>") 'keyboard-escape-quit)

(use-package general
  :after evil
  :demand t
  :config
  (general-create-definer keelerm/leader-keys
    :keymaps '(normal insert visual emacs)
    :prefix "SPC"
    :global-prefix "C-SPC")

  (keelerm/leader-keys
    "b" 'consult-buffer
    "w" 'save-buffer
    "v" 'keelerm/vsplit-last-buffer
    "h" 'keelerm/hsplit-last-buffer
    "nt" 'treemacs
    "nf" 'keelerm/treemacs-reveal
    "gs" 'magit-status
    "t"  '(:ignore t :which-key "toggles")
    "T" 'consult-imenu
    "sl" 'consult-line
    "sr" 'consult-ripgrep
    "." 'embark-act
    "fde" '(lambda () (interactive) (find-file (expand-file-name "~/.emacs.d/config.org")))
    "SPC b" 'evil-avy-goto-word-1-above
    "SPC w" 'evil-avy-goto-word-1-below
    "SPC F" 'evil-avy-goto-char-2-above
    "SPC f" 'evil-avy-goto-char-2-below
    ))

(use-package evil
  :demand t
  :init
  (setq evil-want-integration t)
  (setq evil-want-keybinding nil)
  (setq evil-want-C-u-scroll t)
  (setq evil-want-C-i-jump nil)
  (setq evil-undo-system 'undo-redo)
  :config
  (evil-mode 1)
  (define-key evil-insert-state-map (kbd "C-g") 'evil-normal-state)
  (define-key evil-insert-state-map (kbd "C-h") 'evil-delete-backward-char-and-join)

  (define-key evil-normal-state-map (kbd "C-h") 'evil-window-left)
  (define-key evil-normal-state-map (kbd "C-l") 'evil-window-right)
  (define-key evil-normal-state-map (kbd "C-j") 'evil-window-down)
  (define-key evil-normal-state-map (kbd "C-k") 'evil-window-up)
  (define-key evil-normal-state-map (kbd "z z") 'evil-save-modified-and-close)

  ;; Use visual line motions even outside of visual-line-mode buffers
  (evil-global-set-key 'motion "j" 'evil-next-visual-line)
  (evil-global-set-key 'motion "k" 'evil-previous-visual-line)

  (evil-set-initial-state 'messages-buffer-mode 'normal)
  (evil-set-initial-state 'dashboard-mode 'normal)
  (evil-set-initial-state 'term-mode 'emacs))

(use-package evil-collection
  :after evil
  :demand t
  :config
  (evil-collection-init))

(use-package evil-surround
  :after evil
  :demand t
  :config
  (global-evil-surround-mode 1))

(use-package evil-commentary
  :after evil
  :demand t
  :config
  (evil-commentary-mode))

;; A terminal frame ignores `cursor-type', so evil's per-state cursors
;; (box in normal, bar in insert) only show in the GUI.  This sends the
;; terminal the escape codes for them instead.
(use-package evil-terminal-cursor-changer
  :after evil
  :demand t
  :config
  (evil-terminal-cursor-changer-activate))

;; doom-gruvbox with gruvbox-material's softer colours, from themes/, to
;; match kitty and Neovim. Soft background (#32302f).
(use-package doom-themes
  :demand t
  :config
  (add-to-list 'custom-theme-load-path
               (expand-file-name "themes" user-emacs-directory))
  (setq doom-gruvbox-material-dark-variant "soft")
  (load-theme 'doom-gruvbox-material t))

(use-package doom-modeline
  :hook (after-init . doom-modeline-mode)
  :custom
  (doom-modeline-height 15))

(use-package which-key
  :defer 0
  :diminish which-key-mode
  :custom
  (which-key-idle-delay 1)
  :config
  (which-key-mode))

(defun keelerm/org-mode-setup ()
  (visual-line-mode 1)
  ;; A little more room between lines for reading.
  (setq-local line-spacing 0.2))

;; Prose in the proportional variable-pitch font; code blocks, tables,
;; dates and keywords stay fixed-pitch so they still line up.
(use-package mixed-pitch
  :hook (org-mode . mixed-pitch-mode)
  :custom
  ;; Use variable-pitch's height too, not only its family, so
  ;; keelerm/default-variable-font-size sizes the prose.
  (mixed-pitch-set-height t)
  :config
  ;; mixed-pitch keeps fixed-pitch text at the default face's height, which
  ;; is larger than the prose; give it the prose's height instead.
  (defun keelerm/mixed-pitch-match-height ()
    (when mixed-pitch-mode
      (dolist (face mixed-pitch-fixed-pitch-faces)
        ;; mixed-pitch removes the remaps in this list when it turns off.
        (push (face-remap-add-relative face :height keelerm/default-variable-font-size)
              mixed-pitch-fixed-cookie))))
  (add-hook 'mixed-pitch-mode-hook #'keelerm/mixed-pitch-match-height))

;; org-modern swaps raw markup for small labels: #+begin_src becomes a
;; dim "src sql", tables get drawn rules, TODOs and dates become pills.
(use-package org-modern
  :hook (org-mode . org-modern-mode)
  :custom
  (org-modern-star nil)                ; keep the heading stars
  (org-modern-hide-stars nil)
  ;; The fringe is far from the text in centred buffers, so no brackets.
  (org-modern-block-fringe nil)
  (org-modern-block-name '("" . ""))   ; hide #+begin_/#+end_ only
  (org-modern-checkbox '((?X . "☑") (?- . "◫") (?\s . "☐")))
  (org-modern-list '((?- . "•") (?+ . "◦")))
  :config
  ;; Keep the pills monospace under mixed-pitch.
  (with-eval-after-load 'mixed-pitch
    (dolist (face '(org-modern-label org-modern-tag org-modern-todo
                    org-modern-done org-modern-priority org-modern-statistics
                    org-modern-date-active org-modern-date-inactive
                    org-modern-time-active org-modern-time-inactive))
      (add-to-list 'mixed-pitch-fixed-pitch-faces face))))

;; Emphasis markers and link markup stay hidden except under the cursor,
;; so *bold* and [[links]] can still be edited.
(use-package org-appear
  :hook (org-mode . org-appear-mode)
  :custom
  (org-appear-autoemphasis t)
  (org-appear-autolinks t)
  (org-appear-autosubmarkers t))

(defun keelerm/org-capture-journal ()
  "Capture a timestamped entry into today's journal file."
  (interactive)
  (org-capture nil "jj"))

(defun keelerm/org-journal-file ()
  "Path of today's journal file, e.g. journal/20261218."
  (expand-file-name (format-time-string "journal/%Y%m%d")
                    keelerm/org-directory))

(use-package org
  :ensure nil
  :commands (org-capture org-agenda)
  :hook (org-mode . keelerm/org-mode-setup)
  :bind ("C-c j" . keelerm/org-capture-journal)
  ;; Journal files (journal/YYYYMMDD) have no .org extension.
  :mode ("/journal/[0-9]\\{8\\}\\'" . org-mode)
  :custom
  (org-adapt-indentation t)
  (org-hide-leading-stars nil)
  (org-ellipsis " ▾")
  (org-hide-emphasis-markers t)
  (org-return-follows-link t)
  (org-startup-folded t)

  (org-agenda-start-with-log-mode t)
  (org-log-done 'time)
  (org-log-into-drawer t)

  (org-fontify-quote-and-verse-blocks t)

  (org-agenda-files (list keelerm/org-directory))

  (org-habit-graph-column 60)

  (org-todo-keywords
   '((sequence "TODO(t)" "NEXT(n)" "|" "DONE(d!)")
     (sequence "BACKLOG(b)" "PLAN(p)" "READY(r)" "ACTIVE(a)" "REVIEW(v)" "WAIT(w@/!)" "HOLD(h)" "|" "COMPLETED(c)" "CANC(k@)")))

  (org-refile-targets
   '(("Archive.org" :maxlevel . 1)
     ("Tasks.org" :maxlevel . 1)))

  (org-tag-alist
   '((:startgroup)
     ;; Put mutually exclusive tags here
     (:endgroup)
     ("@errand" . ?E)
     ("@home" . ?H)
     ("@work" . ?W)
     ("agenda" . ?a)
     ("planning" . ?p)
     ("publish" . ?P)
     ("batch" . ?b)
     ("note" . ?n)
     ("idea" . ?i)))

  ;; Journal entries go to one file per day under journal/, in the
  ;; same layout as the existing entries there:
  ;;   * Thursday, 12/18/2026
  ;;   ** 09:30 What I did
  (org-capture-templates
   '(("j" "Journal")
     ("jj" "Journal entry" entry
      (file+headline keelerm/org-journal-file
                     (lambda () (format-time-string "%A, %m/%d/%Y")))
      "* %<%H:%M> %?"
      :empty-lines 1)))

  ;; Custom agenda views
  (org-agenda-custom-commands
   '(("d" "Dashboard"
      ((agenda "" ((org-deadline-warning-days 7)))
       (todo "NEXT"
             ((org-agenda-overriding-header "Next Tasks")))
       (tags-todo "agenda/ACTIVE" ((org-agenda-overriding-header "Active Projects")))))

     ("n" "Next Tasks"
      ((todo "NEXT"
             ((org-agenda-overriding-header "Next Tasks")))))

     ("W" "Work Tasks" tags-todo "+work-email")

     ;; Low-effort next actions
     ("e" tags-todo "+TODO=\"NEXT\"+Effort<15&+Effort>0"
      ((org-agenda-overriding-header "Low Effort Tasks")
       (org-agenda-max-todos 20)))

     ("w" "Workflow Status"
      ((todo "WAIT"
             ((org-agenda-overriding-header "Waiting on External")))
       (todo "REVIEW"
             ((org-agenda-overriding-header "In Review")))
       (todo "PLAN"
             ((org-agenda-overriding-header "In Planning")
              (org-agenda-todo-list-sublevels nil)))
       (todo "BACKLOG"
             ((org-agenda-overriding-header "Project Backlog")
              (org-agenda-todo-list-sublevels nil)))
       (todo "READY"
             ((org-agenda-overriding-header "Ready for Work")))
       (todo "ACTIVE"
             ((org-agenda-overriding-header "Active Projects")))
       (todo "COMPLETED"
             ((org-agenda-overriding-header "Completed Projects")))
       (todo "CANC"
             ((org-agenda-overriding-header "Cancelled Projects")))))))
  :config
  ;; Blocks sit on a darker panel. The begin line is a dim label and the
  ;; end line is drawn in the panel colour, so it reads as padding.
  (let ((panel "#2a2827") (dim "#7c6f64"))
    (set-face-attribute 'org-block nil :background panel :extend t)
    (set-face-attribute 'org-block-begin-line nil :foreground dim :background panel
                        :slant 'normal :extend t)
    (set-face-attribute 'org-block-end-line nil :foreground panel :background panel
                        :extend t)
    ;; Quotes read as prose: proportional italic in a softer colour.
    (set-face-attribute 'org-quote nil :inherit 'variable-pitch :slant 'italic
                        :foreground "#ddc7a1" :background panel :extend t))

  (require 'org-habit)
  (add-to-list 'org-modules 'org-habit)

  ;; Save Org buffers after refiling!
  (advice-add 'org-refile :after 'org-save-all-org-buffers))

(defun keelerm/org-mode-visual-fill ()
	(setq visual-fill-column-width 100
	      visual-fill-column-center-text t)
	(visual-fill-column-mode 1))

(use-package visual-fill-column
	:hook (org-mode . keelerm/org-mode-visual-fill))

(defun keelerm/org-cycle-width ()
	"Cycle this buffer's text width: 100 columns, 160, then the full window.
Widths the window has no room for are skipped."
	(interactive)
	(unless (derived-mode-p 'org-mode)
	  (user-error "Not an Org buffer"))
	(require 'visual-fill-column)
	(let* ((full 10000)			; wider than any window: no margins
	       (room (+ (window-width nil 'remap)
			(or (car (window-margins)) 0)
			(or (cdr (window-margins)) 0)))
	       (now (if visual-fill-column-mode
			(or visual-fill-column-width fill-column)
		      full))
	       (next (cond ((>= now room) 100)
			   ((and (< now 160) (< 160 room)) 160)
			   (t full))))
	  (setq visual-fill-column-width next)
	  (visual-fill-column-mode 1)
	  (visual-fill-column-adjust)
	  (message "Text width: %s" (if (< next room) next "full window"))))

(keelerm/leader-keys
	"tw" '(keelerm/org-cycle-width :which-key "text width"))

(defun keelerm/org-mode-diagrams ()
  (when (require 'weft-diagram nil t)
	 (weft-diagram-mode 1)))

(add-hook 'org-mode-hook #'keelerm/org-mode-diagrams)

(with-eval-after-load 'org
  (org-babel-do-load-languages
	'org-babel-load-languages
	'((emacs-lisp . t)
	  (python . t)
	  (swift . t)))

  (push '("conf-unix" . conf-unix) org-src-lang-modes))

;; Automatically tangle our Emacs.org config file when we save it
(defun keelerm/org-babel-tangle-config ()
  (when (string-equal (file-name-directory (buffer-file-name))
			   (expand-file-name user-emacs-directory))
	 ;; Dynamic scoping to the rescue
	 (let ((org-confirm-babel-evaluate nil))
	   (org-babel-tangle))))

(defun keelerm/enable-auto-tangle ()
  (add-hook 'after-save-hook #'keelerm/org-babel-tangle-config nil t))

(add-hook 'org-mode-hook #'keelerm/enable-auto-tangle)

(use-package hl-todo
  :hook (after-init . global-hl-todo-mode))

(setopt treesit-auto-install-grammar 'always)
(setopt treesit-enabled-modes
        '(bash-ts-mode
          csharp-ts-mode
          dockerfile-ts-mode
          go-ts-mode
          go-mod-ts-mode
          python-ts-mode
          ruby-ts-mode
          rust-ts-mode
          yaml-ts-mode))

(defun keelerm/lsp-mode-setup ()
  (setq lsp-headerline-breadcrumb-segments '(path-up-to-project file symbols))
  (lsp-headerline-breadcrumb-mode))

;; Completion UI is corfu (see In-Buffer Completion); make
;; lsp's completions use orderless matching like everything else.
(defun keelerm/lsp-mode-setup-completion ()
  (setf (alist-get 'styles (alist-get 'lsp-capf completion-category-defaults))
        '(orderless)))

(use-package lsp-mode
  :commands (lsp lsp-deferred)
  :hook ((lsp-mode . keelerm/lsp-mode-setup)
         (lsp-completion-mode . keelerm/lsp-mode-setup-completion)
         (sh-mode . lsp-deferred)
         (bash-ts-mode . lsp-deferred))
  :custom
  (lsp-completion-provider :none)
  :init
  ;; Language servers are installed once by hand, not on every
  ;; startup: M-x lsp-install-server RET bash-ls (or omnisharp,
  ;; dockerfile-ls, ...).
  (setq lsp-keymap-prefix "C-c l")  ;; Or 'C-l', 's-l'
  :config
  (lsp-enable-which-key-integration t))

(use-package lsp-ui
	 :hook (lsp-mode . lsp-ui-mode)
	 :custom
	 (lsp-ui-doc-position 'bottom))

(add-hook 'dockerfile-ts-mode-hook #'lsp-deferred)

(add-hook 'csharp-ts-mode-hook #'lsp-deferred)

(defun keelerm/go-ts-mode-setup ()
  (add-hook 'before-save-hook #'lsp-format-buffer nil t)
  (add-hook 'before-save-hook #'lsp-organize-imports nil t)
  (lsp-deferred))

(add-hook 'go-ts-mode-hook #'keelerm/go-ts-mode-setup)

;; Registers the Haskell client; load it whenever lsp-mode loads.
(use-package lsp-haskell
  :after lsp-mode
  :demand t)

(use-package haskell-mode
  :hook
  (haskell-mode . lsp-deferred)
  (haskell-literate-mode . lsp-deferred))

(use-package lsp-pyright
  :hook
  (python-ts-mode . (lambda ()
                   (require 'lsp-pyright)
                   (lsp-deferred))))

(add-hook 'ruby-ts-mode-hook #'lsp-deferred)

(add-hook 'rust-ts-mode-hook #'lsp-deferred)

(use-package swift-mode)

(use-package ob-swift)

(use-package markdown-mode
  :mode
  (("README\\.md\\'" . gfm-mode)
	("\\.mdx\\'" . markdown-mode))
  :custom (markdown-command "multimarkdown"))

;; Keep minibuffer history across restarts so recent picks sort first.
(use-package savehist
  :ensure nil
  :init (savehist-mode))

(use-package vertico
  :init (vertico-mode)
  :custom
  (vertico-cycle t))

(use-package orderless
  :demand t
  :custom
  (completion-styles '(orderless basic))
  (completion-category-defaults nil)
  ;; Let file paths complete by prefix per component (~/c/k/s -> ~/code/keelerm84/scry.el).
  (completion-category-overrides '((file (styles partial-completion)))))

(use-package marginalia
  :init (marginalia-mode))

(use-package consult
  :bind (("C-x b"   . consult-buffer)
         ("C-c h"   . consult-buffer)
         ("M-y"     . consult-yank-pop)
         ("M-g g"   . consult-goto-line)
         ("M-g i"   . consult-imenu)
         ("M-s r"   . consult-ripgrep)
         ("M-s l"   . consult-line))
  :custom
  (xref-show-xrefs-function #'consult-xref)
  (xref-show-definitions-function #'consult-xref))

(use-package embark
  :bind (("C-." . embark-act)
         ("C-h B" . embark-bindings)))

;; Lets embark export consult results (e.g. ripgrep hits) to a
;; grep buffer, and previews candidates in embark collect buffers.
(use-package embark-consult
  :hook (embark-collect-mode . consult-preview-at-point-mode))

;; TAB indents first, then completes.
(setopt tab-always-indent 'complete)

(use-package corfu
  :hook (prog-mode . corfu-mode)
  :custom
  (corfu-auto t)
  (corfu-auto-delay 0.0)
  (corfu-auto-prefix 1)
  (corfu-cycle t)
  (corfu-popupinfo-delay '(0.5 . 0.2))
  :config
  (corfu-popupinfo-mode))

(use-package cape
  :init
  (add-hook 'completion-at-point-functions #'cape-file)
  (add-hook 'completion-at-point-functions #'cape-dabbrev 90))

(use-package nerd-icons-corfu
  :after corfu
  :demand t
  :config
  (add-to-list 'corfu-margin-formatters #'nerd-icons-corfu-formatter))

(use-package project
  :ensure nil
  :init
  ;; project-prefix-map is defined at startup (it backs C-x p).
  (keymap-global-set "C-c p" project-prefix-map)
  :custom
  (project-switch-commands #'project-dired))

(use-package magit
  :commands magit-status
  :custom
  (magit-display-buffer-function #'magit-display-buffer-same-window-except-diff-v1))

;; NOTE: Make sure to configure a GitHub token before using this package!
;; - https://magit.vc/manual/forge/Token-Creation.html#Token-Creation
;; - https://magit.vc/manual/ghub/Getting-Started.html#Getting-Started
(use-package forge
  :after magit
  :demand t)

(defun keelerm/treemacs-reveal ()
  "Show the treemacs tree with the current file selected.
Opens the tree first if it isn't visible."
  (interactive)
  (unless (eq (treemacs-current-visibility) 'visible)
    (save-selected-window (treemacs)))
  (treemacs-find-file))

(use-package treemacs
  :commands (treemacs treemacs-find-file treemacs-current-visibility)
  :custom
  (treemacs-width 35)
  :config
  (treemacs-follow-mode t)
  (treemacs-filewatch-mode t)
  (treemacs-project-follow-mode t)
  ;; Asynchronous git status for the whole tree (uses python3).
  (treemacs-git-mode 'deferred))

(use-package treemacs-evil
  :after (treemacs evil)
  :demand t)

(use-package treemacs-nerd-icons
  :after treemacs
  :demand t
  :config
  (treemacs-load-theme "nerd-icons"))

;; Refresh git status in the tree after magit operations.
(use-package treemacs-magit
  :after (treemacs magit)
  :demand t)

(use-package avy)

(use-package rg)

(use-package todoist)

(let ((local (expand-file-name "~/.emacs.local.el")))
  (when (file-exists-p local)
    (load local nil 'nomessage)))
