;; Copilot
(use-package copilot
  :straight (:host github :repo "zerolfx/copilot.el" :files ("dist" "*.el"))
  :diminish
  :general
  (general-define-key
    :states '(insert)
    :keymaps 'override
    "TAB" 'cat/copilot-tab)
  :hook
  (prog-mode . (lambda ()
                "only set initial-major-mode after loading org"
                (copilot-mode 1)))
  :config
  (setq copilot-indent-offset-warning-disable t)
  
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
  (global-copilot-mode 0) ;; wanted to 1, but infinite loop for some reason in the initial scratch buffer
  :init
  (defun cat/copilot-tab ()
    "Tab command that will complet with copilot if a completion is
available. Otherwise will try company, yasnippet or normal
tab-indent."
    (interactive)
    (or (copilot-accept-completion)
        (indent-for-tab-command)))
  )


;; GIT
(use-package magit
  :general
  (cat/leader-keys
    "g b" 'magit-blame
    "g s" 'magit-status
    "g g" 'magit-status
    "g G" 'magit-status-here
    "g L" 'magit-log)
  (general-nmap
    :keymaps '(magit-status-mode-map
               magit-stash-mode-map
               magit-revision-mode-map
               magit-process-mode-map
               magit-hunk-section-map
               magit-diff-mode-map)
    "TAB" #'magit-section-toggle
    "<escape>" #'transient-quit-one
    "s" #'magit-stage)
  (cat/local-leader-keys
    :keymaps 'with-editor-mode-map
    :states '(normal motion)
    "," #'with-editor-finish
    "c" #'with-editor-finish
    "a" #'with-editor-cancel
    "k" #'with-editor-cancel)
  (cat/local-leader-keys
    :states '(normal motion)
    :keymaps 'magit-log-select-mode-map
    "," #'magit-log-select-pick
    "c" #'magit-log-select-pick
    "a" #'magit-log-select-quit
    "k" #'magit-log-select-quit)
  :init
  (setq magit-display-buffer-function 'magit-display-buffer-traditional)
  (setq magit-log-arguments '("--graph" "--decorate" "--color"))
  (setq git-commit-fill-column 72)
  (setq magit-hunk-section-map (make-sparse-keymap))
  (define-key magit-hunk-section-map "s" 'magit-stage)
  :config
  (setq magit-buffer-name-format (concat "*" magit-buffer-name-format "*"))
  (evil-define-key* '(normal visual) magit-mode-map
    "zz" #'evil-scroll-line-to-center)
  )

(use-package git-link
  :general
  (cat/leader-keys
    "gl" '(:ignore t :which-key "Links")
    "gl l" 'git-link)
  :init
  (setq git-link-use-commit t))

(provide 'init-programming)
