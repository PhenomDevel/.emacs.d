;; -*- lexical-binding: t -*-
;; Fallback when lua-ts-mode isn't available (Emacs 29, or no grammar)

(unless (and (fboundp 'lua-ts-mode) (my/treesit-ready-p 'lua))
  (use-package lua-mode
    :mode ("\\.lua\\'" . lua-mode)))

(provide 'setup__lua-mode)
