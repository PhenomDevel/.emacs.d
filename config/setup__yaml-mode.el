;; -*- lexical-binding: t -*-
;; Fallback when yaml-ts-mode isn't available (see setup__treesit)

(unless (my/treesit-ready-p 'yaml)
  (use-package yaml-mode
    :defer t))

(provide 'setup__yaml-mode)
