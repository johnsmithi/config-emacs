;;; init.el --- минимальный стартовый конфиг

;; Убрать визуальный шум
(menu-bar-mode -1)      ; верхнее меню
(tool-bar-mode -1)      ; тулбар с кнопками
(scroll-bar-mode -1)    ; полосы прокрутки
(setq inhibit-startup-message t) ; без стартового буфера
(setq ring-bell-function 'ignore) ; без "звонка"

;; Нормальные yes/no → y/n
(fset 'yes-or-no-p 'y-or-n-p)

;; Показывать номера строк
(global-display-line-numbers-mode 1)

;; Не плодить backup-файлы (можно потом настроить аккуратнее)
(setq make-backup-files nil)
(setq auto-save-default nil)

;; ----------------------------------------------------------------------------
;; Пакеты
;; ----------------------------------------------------------------------------
(require 'package)

(setq package-archives
      '(("gnu"   . "https://elpa.gnu.org/packages/")
        ("melpa" . "https://melpa.org/packages/")))

(package-initialize)

(unless package-archive-contents
  (package-refresh-contents))

;; use-package — удобный способ описывать плагины
(unless (package-installed-p 'use-package)
  (package-install 'use-package))

(require 'use-package)
(setq use-package-always-ensure t)

;; ----------------------------------------------------------------------------
;; Минимальные полезные пакеты
;; ----------------------------------------------------------------------------

;; Подсказка по доступным клавишам (очень помогает)
(use-package which-key
  :config
  (which-key-mode 1))

;; Дерево проекта
(use-package neotree
  :bind
  ([f1] . neotree-toggle)   ; F8 открывает/закрывает дерево
  :config
  ;; Ширина
  (setq neo-theme 'arrow
        neo-smart-open t
        neo-window-width 45)
  ;; Простая тема без иконок, чтобы не париться с шрифтами
  (setq neo-theme 'arrow
        neo-smart-open t))  ; открывать дерево на текущем файле

;; Можно открыть папку как «проект»: M-x neotree-dir RET
;; или просто F1, если директория уже открыта в Emacs

;; ----------------------------------------------------------------------------
;; Визуальный перенос по ширине 90 символов (без изменения файла)
;; ----------------------------------------------------------------------------
(setq-default fill-column 90)

(use-package visual-fill-column
  :hook (visual-line-mode . visual-fill-column-mode)
  :config
  (setq visual-fill-column-width 90
        visual-fill-column-center-text nil))

(global-visual-line-mode 1)

;; ----------------------------------------------------------------------------
;; Projectile — работа с проектами
;; ----------------------------------------------------------------------------
(use-package projectile
  :diminish projectile-mode
  :config
  (projectile-mode 1)
  ;; Каталог, где хранится список известных проектов
  (setq projectile-known-projects-file
        (expand-file-name "projectile-bookmarks.eld" user-emacs-directory))
  ;; удобный префикс для команд проекта: C-c p
  (define-key projectile-mode-map (kbd "C-c p") 'projectile-command-map))

;; ----------------------------------------------------------------------------
;; Tree-sitter (Emacs 29+): использовать *-ts-mode там, где доступно
;; ----------------------------------------------------------------------------
(when (and (fboundp 'treesit-available-p) (treesit-available-p))
  (setq major-mode-remap-alist
        '((bash-mode . bash-ts-mode)
          (js-mode   . js-ts-mode)
          (json-mode . json-ts-mode)
          (css-mode  . css-ts-mode)
          (python-mode . python-ts-mode)
          (go-mode   . go-ts-mode)
          ;; ocaml-ts-mode появится, если у тебя есть грамматика OCaml и Emacs его знает
          (tuareg-mode . tuareg-mode))))

(use-package kotlin-ts-mode
  :mode (("\\.kt\\'" . kotlin-ts-mode)
         ("\\.kts\\'" . kotlin-ts-mode)
         ("\\.gradle\\.kts\\'" . kotlin-ts-mode)))

;; Tree-sitter grammar for Kotlin
(with-eval-after-load 'treesit
  (add-to-list 'treesit-language-source-alist
               '(kotlin . ("https://github.com/fwcd/tree-sitter-kotlin"))))


;; ----------------------------------------------------------------------------
;; Go: режим + LSP через eglot
;; ----------------------------------------------------------------------------
(use-package go-mode
  :mode "\\.go\\'")

;; Опционально: чтобы форматировать gofmt/goimports при сохранении
;;(defun my/go-mode-setup ()
;;  (add-hook 'before-save-hook #'eglot-format-buffer nil t))
;; 
;;(add-hook 'go-mode-hook #'my/go-mode-setup)


(use-package jsonrpc
  :ensure nil ;; jsonrpc встроен в Emacs 27+
  :config
  ;; опционально — увеличить таймаут, чтобы не было ложных timeout'ов
  (setq jsonrpc-default-request-timeout 30))


(add-to-list 'load-path (expand-file-name "lisp" user-emacs-directory))
(require 'analyzer-mode)

;; Пример: включать analyzer-mode для какого-то типа файлов,
;; или включать вручную через M-x analyzer-mode
;; (add-to-list 'auto-mode-alist '("\\.mycode\\'" . analyzer-mode))



(custom-set-variables
 ;; custom-set-variables was added by Custom.
 ;; If you edit it by hand, you could mess it up, so be careful.
 ;; Your init file should contain only one such instance.
 ;; If there is more than one, they won't work right.
 '(package-selected-packages
   '(dune exec-path-from-shell go-mode kotlin-ts-mode neotree ocaml-eglot ocamlformat
	  projectile utop visual-fill-column)))
(custom-set-faces
 ;; custom-set-faces was added by Custom.
 ;; If you edit it by hand, you could mess it up, so be careful.
 ;; Your init file should contain only one such instance.
 ;; If there is more than one, they won't work right.
 )

;; ----------------------------------------------------------------------------
;; OCaml: tuareg + LSP (eglot) + ocamlformat + utop
;; ----------------------------------------------------------------------------
(use-package exec-path-from-shell
  :if (memq window-system '(mac ns x))
  :config
  (exec-path-from-shell-initialize))

(use-package tuareg
  :mode (("\\.ml\\'"  . tuareg-mode)
         ("\\.mli\\'" . tuareg-mode)
         ("\\.mll\\'" . tuareg-mode)
         ("\\.mly\\'" . tuareg-mode)))

;; Eglot встроен в Emacs 29+. Если у тебя Emacs старше и eglot ставился пакетом —
;; use-package eglot можно оставить и без :ensure.
(use-package eglot
  :ensure nil
  :hook ((tuareg-mode . eglot-ensure)))

;; Важно: запускать ocamllsp через opam, чтобы Emacs всегда видел правильный switch
(with-eval-after-load 'eglot
  (add-to-list 'eglot-server-programs
               '(tuareg-mode . ("opam" "exec" "--" "ocamllsp"))))

;; Форматирование: самый ровный вариант — через LSP (ocaml-lsp умеет format)
(add-hook 'tuareg-mode-hook
          (lambda ()
            (add-hook 'before-save-hook #'eglot-format-buffer nil t)))

;; utop REPL
(use-package utop
  :hook ((tuareg-mode . utop-minor-mode)))

;; Файлы dune — хотя бы в conf-mode, этого достаточно
(add-to-list 'auto-mode-alist '("\\`dune\\'" . conf-mode))
(add-to-list 'auto-mode-alist '("\\`dune-project\\'" . conf-mode))
(add-to-list 'auto-mode-alist '("\\.dune\\'" . conf-mode))


(provide 'init)
;;; init.el ends here
