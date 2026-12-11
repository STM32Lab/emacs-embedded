;;; embedded.el --- Warm Embedded C environment -*- lexical-binding: t; -*-
(require 'cl-lib)
(require 'project)
(require 'compile)
(require 'eglot)
(require 'subr-x)
(require 'use-package)

;; Warm colours, also in a true-colour terminal.
(deftheme ember-embedded "Espresso, apricot and gold.")
(custom-theme-set-faces
 'ember-embedded
 '(default ((t (:background "#211c19" :foreground "#ead8c0"))))
 '(cursor ((t (:background "#f0b48a"))))
 '(region ((t (:background "#514034"))))
 '(highlight ((t (:background "#342b27"))))
 '(fringe ((t (:background "#211c19"))))
 '(minibuffer-prompt ((t (:foreground "#f0b48a" :weight bold))))
 '(font-lock-keyword-face ((t (:foreground "#d98b70" :weight bold))))
 '(font-lock-type-face ((t (:foreground "#e6be87"))))
 '(font-lock-function-name-face ((t (:foreground "#f0b48a"))))
 '(font-lock-variable-name-face ((t (:foreground "#ead8c0"))))
 '(font-lock-constant-face ((t (:foreground "#d6a2a2"))))
 '(font-lock-string-face ((t (:foreground "#b8c596"))))
 '(font-lock-comment-face ((t (:foreground "#9b8272" :slant italic))))
 '(font-lock-preprocessor-face ((t (:foreground "#e6be87"))))
 '(mode-line ((t (:background "#514034" :foreground "#fff0dc" :box nil))))
 '(mode-line-inactive ((t (:background "#342b27" :foreground "#bba493" :box nil))))
 '(line-number ((t (:background "#211c19" :foreground "#9b8272"))))
 '(line-number-current-line ((t (:foreground "#f0b48a" :weight bold))))
 '(corfu-default ((t (:background "#302824" :foreground "#ead8c0"))))
 '(corfu-current ((t (:background "#574135" :foreground "#fff0dc"))))
 '(completions-common-part ((t (:foreground "#e6be87" :weight bold))))
 '(error ((t (:foreground "#e58b7c" :weight bold))))
 '(warning ((t (:foreground "#e6be87"))))
 '(success ((t (:foreground "#b8c596"))))
 '(flymake-error ((t (:underline (:style wave :color "#e58b7c")))))
 '(flymake-warning ((t (:underline (:style wave :color "#e6be87"))))))
(enable-theme 'ember-embedded)
(when (fboundp 'tool-bar-mode) (tool-bar-mode -1))
(when (fboundp 'scroll-bar-mode) (scroll-bar-mode -1))
(setq inhibit-startup-screen t
      compilation-scroll-output 'first-error
      compilation-ask-about-save t
      tab-always-indent 'complete)
(column-number-mode 1)
(show-paren-mode 1)
(add-hook 'prog-mode-hook #'display-line-numbers-mode)

;; clangd queries only the compiler paths explicitly allowed by the user.
(let ((drivers (getenv "EMACS_CLANGD_QUERY_DRIVER")))
  (add-to-list 'eglot-server-programs
               `((c-mode c-ts-mode c++-mode c++-ts-mode)
                 . ("clangd" "--background-index" "--clang-tidy"
                    "--header-insertion=never"
                    ,@(when (and drivers (not (string-empty-p drivers)))
                        (list (concat "--query-driver=" drivers)))))))

(defun ember-c-setup ()
  "Enable semantic C/C++ suggestions and diagnostics."
  (setq-local indent-tabs-mode nil)
  (setq-local c-basic-offset 4)
  (when (executable-find "clangd") (eglot-ensure)))
(dolist (hook '(c-mode-hook c-ts-mode-hook c++-mode-hook c++-ts-mode-hook))
  (add-hook hook #'ember-c-setup))

(use-package corfu
  :ensure t
  :custom (corfu-auto t)
  :init (global-corfu-mode 1))

(global-set-key (kbd "C-c SPC") #'completion-at-point)
(global-set-key (kbd "C-c d") #'xref-find-definitions)
(global-set-key (kbd "C-c r") #'xref-find-references)

(defvar-local ember-build-command nil "Build command remembered for this buffer.")
(defun ember-project-root ()
  "Find the project root or the nearest build-system marker."
  (or (locate-dominating-file
       default-directory
       (lambda (dir)
         (cl-some (lambda (name) (file-exists-p (expand-file-name name dir)))
                  '("platformio.ini" "CMakeLists.txt" "Makefile" "makefile" "compile_commands.json"))))
      (when-let* ((project (project-current nil))) (project-root project))
      default-directory))
(defun ember-default-build-command (root)
  "Suggest a command for an already configured project at ROOT."
  (cond
   ((local-variable-p 'compile-command) compile-command)
   ((file-exists-p (expand-file-name "platformio.ini" root)) "pio run")
   ((file-exists-p (expand-file-name "build/CMakeCache.txt" root)) "cmake --build build")
   ((or (file-exists-p (expand-file-name "Makefile" root))
        (file-exists-p (expand-file-name "makefile" root))) "make")
   (t nil)))
(defun ember-build (edit)
  "Build at project root; ask for a command once. Prefix EDIT changes it."
  (interactive "P")
  (let* ((default-directory (file-name-as-directory (ember-project-root)))
         (suggested (ember-default-build-command default-directory))
         (command (if (or edit (null ember-build-command))
                      (read-shell-command "Build-Befehl: " (or ember-build-command suggested ""))
                    ember-build-command)))
    (when (string-empty-p command) (user-error "Bitte einen Build-Befehl angeben"))
    (setq-local ember-build-command command)
    (compile command)))
(global-set-key (kbd "<f5>") #'ember-build)
(global-set-key (kbd "C-c b") #'ember-build)
(global-set-key (kbd "<f6>") #'next-error)
(global-set-key (kbd "<f7>") #'previous-error)
(add-to-list 'display-buffer-alist
             '("\\*compilation\\*"
               (display-buffer-reuse-window display-buffer-at-bottom)
               (window-height . 0.28)))
(provide 'ember-embedded)
;;; embedded.el ends here
