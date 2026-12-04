;; -*- lexical-binding: t -*-
;; TypeScript via lsp-mode (typescript-language-server); typescript-ts-mode
;; comes from setup__treesit, the package is only the fallback

(unless (my/treesit-ready-p 'typescript)
  (use-package typescript-mode
    :mode ("\\.tsx?\\'" . typescript-mode)))

(provide 'setup__typescript)
