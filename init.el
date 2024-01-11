(setq delete-old-versions -1 )		; delete excess backup versions silently
(setq version-control t )					; use version control
(setq vc-make-backup-files t )		; make backups file even when in version controlled dir
(setq backup-directory-alist `(("." . "~/.emacs.d/backups")) ) ; which directory to put backups file
(setq vc-follow-symlinks t )				       ; don't ask for confirmation when opening symlinked file
(setq auto-save-file-name-transforms '((".*" "~/.emacs.d/auto-save-list/" t)) ) ; transform backups file name
(setq inhibit-startup-screen t )	; inhibit useless and old-school startup screen
(setq ring-bell-function 'ignore )	; silent bell when you make a mistake
(setq coding-system-for-read 'utf-8 )	; use utf-8 by default
(setq coding-system-for-write 'utf-8 )
(setq sentence-end-double-space nil)	; sentence SHOULD end with only a point.
(setq default-fill-column 120)				; toggle wrapping text at the 80th character
(setq initial-scratch-message "Welcome in Emacs") ; print a default message in the empty scratch buffer opened at startup
(setq show-trailing-whitespace t)
(defalias 'yes-or-no-p 'y-or-n-p)			; life is too short
(setq-default indent-tabs-mode nil
              tab-width 2)
(recentf-mode t)

(setq vc-follow-symlinks t)
;; clean up the mode line
(display-time-mode -1)
(setq column-number-mode t)

(set-frame-position nil 0 -24)
(add-to-list 'default-frame-alist '(fullscreen . maximized))
(tool-bar-mode -1) ;; disables toolbar
(scroll-bar-mode -1) ;; disables scrollbar

(setq inhibit-splash-screen t ;; no thanks
        use-file-dialog nil ;; don't use system file dialog
        tab-bar-new-button-show nil ;; don't show new tab button
        tab-bar-close-button-show nil ;; don't show tab close button
        tab-line-close-button-show nil) ;; don't show tab close button

(display-line-numbers-mode 1)

;; smooth scrolling
(pixel-scroll-precision-mode 1)
(setq scroll-preserve-screen-position t
      scroll-margin 5
      scroll-conservatively 101)

;; package management

(require 'package)

(setq package-enable-at-startup nil) ; tells emacs not to load any packages before starting up
(setq package-archives '(("org"       . "http://orgmode.org/elpa/")
                         ("gnu"       . "http://elpa.gnu.org/packages/")
                         ("melpa"     . "https://melpa.org/packages/"))
												 use-package-always-ensure t)
(package-initialize)

(unless (package-installed-p 'use-package)
  (package-refresh-contents)
  (package-install 'use-package))
(require 'use-package)

(defvar bootstrap-version)
(let ((bootstrap-file
       (expand-file-name
        "straight/repos/straight.el/bootstrap.el"
        (or (bound-and-true-p straight-base-dir)
            user-emacs-directory)))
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

;; Vim mode
(use-package evil
  :ensure t
  :init
  (setq evil-want-C-u-scroll t)
  (setq evil-want-integration t)
  :config
  (evil-mode 1)
  (evil-set-undo-system 'undo-redo)
  (setq-default evil-escape-delay 0.2))

(use-package evil-collection
  :ensure t
  :after evil
  :demand
  :init
  (setq evil-collection-magit-use-z-for-folds nil)
  :config
  (evil-collection-init))

(use-package evil-goggles
  :ensure t
  :after evil
  :demand
  :init
  (setq evil-goggles-duration 0.05)
  :config
  (push '(evil-operator-eval
          :face evil-goggles-yank-face
          :switch evil-goggles-enable-yank
          :advice evil-goggles--generic-async-advice)
        evil-goggles--commands)
  (evil-goggles-mode)
  (evil-goggles-use-diff-faces))

(use-package evil-snipe
  :ensure t
  :after evil
  :demand
  :config
  (evil-snipe-mode +1)
  (evil-snipe-override-mode +1))

(use-package evil-nerd-commenter
  :ensure t
  :general
  (general-nvmap
    "gc" 'evilnc-comment-operator
    "gC" 'evilnc-copy-and-comment-operator))

(use-package evil-surround
  :ensure t
  :general
  (:states 'operator
   "s" 'evil-surround-edit
   "S" 'evil-Surround-edit)
  (:states 'visual
   "s" 'evil-surround-region
   "gS" 'evil-Surround-region))

;; Themes
(use-package doom-themes
  :ensure t
  :config
  (load-theme 'doom-molokai t))

;; Copilot
(use-package copilot
  :straight (:host github :repo "zerolfx/copilot.el" :files ("dist" "*.el"))
  :ensure t
  :diminish
  :hook
  (prog-mode . (lambda ()
                "only set initial-major-mode after loading org"
                (copilot-mode 1)))
  :config
  (defun cat/no-copilot-mode ()
    (copilot-mode -1))

  (defvar cat/no-copilot-modes '(shell-mode
                                 inferior-python-mode
                                 eshell-mode
                                 term-mode
                                 vterm-mode
                                 comint-mode
                                 compilation-mode
                                 debugger-mode
                                 dired-mode-hook
                                 compilation-mode-hook
                                 flutter-mode-hook
                                 minibuffer-mode-hook)
    "Modes in which copilot is inconvenient.")

  (defun cat/copilot-disable-predicate ()
    "When copilot should not automatically show completions."
    (or (member major-mode cat/no-copilot-modes)))

  (add-to-list 'copilot-disable-predicates #'cat/copilot-disable-predicate)
  (global-copilot-mode 0)) ;; wanted to 1, but infinite loop for some reason in the initial scratch buffer

;; Which Key
(use-package which-key
  :ensure t
  :init
  (setq which-key-separator " ")
  (setq which-key-prefix-prefix "+")
  :config
  (which-key-mode))

;; Ivy & friends
(use-package ivy
  :ensure t)
(use-package counsel
  :ensure t)

;; Project management
(use-package projectile
  :ensure t
  :init
  (setq projectile-completion-system 'ivy)
  :config
  (projectile-mode))
(use-package counsel-projectile
  :ensure t
  :config
  (counsel-projectile-mode))

;; Workspaces
(use-package perspective
  :ensure t
  :config
  (persp-mode))
(use-package persp-projectile
  :ensure t)

(defun edit-emacs-config ()
  (interactive)
  (find-file "~/.emacs.d/init.el"))

(defun reload-emacs-config ()
  (interactive)
  (load user-init-file))

(defun switch-to-other-buffer ()
  (interactive)
  (switch-to-buffer nil))

(defun cat/copilot-tab ()
  "Tab command that will complet with copilot if a completion is
available. Otherwise will try company, yasnippet or normal
tab-indent."
  (interactive)
  (or (copilot-accept-completion)
      (indent-for-tab-command)))

;; Keybindings
(use-package key-chord
  :ensure t
  :config
  (key-chord-mode 1)
  (key-chord-define evil-insert-state-map "fd" 'evil-normal-state))

;;(use-package persistent-scratch
  ;;:ensure t
  ;;:hook
  ;;(org-mode . (lambda ()
                ;;"only set initial-major-mode after loading org"
                ;;(setq initial-major-mode 'org-mode)))
  ;;:general
  ;;(cat/leader-keys
    ;;"bs" '((lambda ()
             ;;"Load persistent-scratch if not already loaded"
             ;;(interactive)
             ;;(progn
               ;;(unless (boundp 'persistent-scratch-mode)
                 ;;(require 'persistent-scratch))
               ;;(pop-to-buffer "*scratch*")))
           ;;:wk "scratch"))
  ;;:init
  ;;(setq persistent-scratch-autosave-interval 60)
  ;;:config
  ;;(persistent-scratch-setup-default))

(use-package general :ensure t
  :config
  (general-evil-setup)

  (general-create-definer cat/leader-keys
    :states '(normal insert visual emacs)
    :keymaps 'override
    :prefix "SPC"
    :global-prefix "C-SPC")

  (general-create-definer cat/local-leader-keys
    :states '(normal visual)
    :keymaps 'override
    :prefix ","
    :global-prefix "SPC m")

  (general-define-key
    :states '(insert)
    :keymaps 'override
    "TAB" 'cat/copilot-tab)

  (cat/leader-keys
    ;; "/"   'counsel-ag
    "TAB" '(switch-to-other-buffer :which-key "prev buffer")
    "SPC" 'counsel-M-x
    "<escape>" 'keyboard-escape-quit

    ;; Buffers
    "b" '(:ignore t :which-key "Buffers")
    "bb" 'ivy-switch-buffer
    "bd" 'kill-current-buffer

    ;; Emacs
    "e" '(:ignore t :which-key "Emacs")
    "ee" 'edit-emacs-config
    "er" 'reload-emacs-config

		;; Files
		"f" '(:ignore t :which-key "Files")
		"ff" 'counsel-find-file
		"fs" 'save-buffer

    "g" '(:ignore t :which-key "git")

    ;; Project management
    "p" 'projectile-command-map
    "pp" 'projectile-persp-switch-project
    "pf" 'counsel-projectile
    "pl" 'test-counsel-describe-function

    "s" '(:ignore t :which-key "Search")
    "sf" 'counsel-rg

    "t"  '(:ignore t :which-key "toggle")
    "t d"  '(toggle-debug-on-error :which-key "debug on error")
    "t l" '(display-line-numbers-mode :wk "line numbers")
    "t w" '((lambda () (interactive) (toggle-truncate-lines)) :wk "word wrap")

    ;; Windows
		"w" '(:ignore t :which-key "Windows")
    "wd"  'delete-window
    "wl"  'windmove-right
    "wh"  'windmove-left
    "wk"  'windmove-up
    "wj"  'windmove-down
    "ws"  'split-window-below
    "wv"  'split-window-right

    ;; custom
    ;;";" '(:ignore t :which-key "Custom")
    ;;";;" 'evilnc-comment-operator
    ";"	'evilnc-comment-operator

    ;; Applications
    ;; "a" '(:ignore t :which-key "Applications")
    ;; "ar" 'ranger
    "ad" 'dired))
(custom-set-variables
 ;; custom-set-variables was added by Custom.
 ;; If you edit it by hand, you could mess it up, so be careful.
 ;; Your init file should contain only one such instance.
 ;; If there is more than one, they won't work right.
 '(package-selected-packages
   '(persistent-scratch evil-surround copilot editorconfig dash s quelpa-use-package quelpa evil-nerd-commenter evil-goggles evil-collection smooth-scrolling persp-projectile perspective counsel-projectile projectile general doom-themes evil)))
(custom-set-faces
 ;; custom-set-faces was added by Custom.
 ;; If you edit it by hand, you could mess it up, so be careful.
 ;; Your init file should contain only one such instance.
 ;; If there is more than one, they won't work right.
 '(evil-goggles-change-face ((t (:inherit diff-removed))))
 '(evil-goggles-delete-face ((t (:inherit diff-removed))))
 '(evil-goggles-paste-face ((t (:inherit diff-added))))
 '(evil-goggles-undo-redo-add-face ((t (:inherit diff-added))))
 '(evil-goggles-undo-redo-change-face ((t (:inherit diff-changed))))
 '(evil-goggles-undo-redo-remove-face ((t (:inherit diff-removed))))
 '(evil-goggles-yank-face ((t (:inherit diff-changed)))))
