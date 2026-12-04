;; -*- lexical-binding: t -*-
;; Built-in tree-sitter modes for TypeScript/TSX, YAML and Lua.
;; Missing grammars are built once per Emacs version (needs git and a C
;; compiler); without them the classic major modes stay in place.

(require 'seq)

(defvar my/treesit-modes
  '((typescript . typescript-ts-mode)
    (tsx . tsx-ts-mode)
    (yaml . yaml-ts-mode)
    (lua . lua-ts-mode))        ; lua-ts-mode exists since Emacs 30
  "Grammar and the built-in mode that needs it.")

;; Emacs 31 pins these commits in its ts-mode files. Older versions clone by
;; branch/tag only; yaml v0.7.0 is the commit Emacs 31 pins (C scanner, unlike
;; the unmaintained ikatyang grammar whose C++ scanner often fails to load).
(defvar my/treesit-recipes
  (if (>= emacs-major-version 31)
      '((typescript "https://github.com/tree-sitter/tree-sitter-typescript"
                    :commit "8e13e1db35b941fc57f2bd2dd4628180448c17d5"
                    :source-dir "typescript/src")
        (tsx "https://github.com/tree-sitter/tree-sitter-typescript"
             :commit "8e13e1db35b941fc57f2bd2dd4628180448c17d5"
             :source-dir "tsx/src")
        (yaml "https://github.com/tree-sitter-grammars/tree-sitter-yaml"
              :commit "b733d3f5f5005890f324333dd57e1f0badec5c87")
        (lua "https://github.com/tree-sitter-grammars/tree-sitter-lua"
             :commit "db16e76558122e834ee214c8dc755b4a3edc82a9"))
    '((typescript "https://github.com/tree-sitter/tree-sitter-typescript"
                  "v0.23.2" "typescript/src")
      (tsx "https://github.com/tree-sitter/tree-sitter-typescript"
           "v0.23.2" "tsx/src")
      (yaml "https://github.com/tree-sitter-grammars/tree-sitter-yaml" "v0.7.0")
      (lua "https://github.com/tree-sitter-grammars/tree-sitter-lua" "v0.3.0"))))

(defun my/treesit-ready-p (lang)
  (and (fboundp 'treesit-language-available-p)
       (treesit-language-available-p lang)))

(defun my/treesit--wanted ()
  (seq-filter (lambda (e) (fboundp (cdr e))) my/treesit-modes))

(defun my/treesit-install-grammars ()
  "Build the missing tree-sitter grammars; takes effect after a restart."
  (interactive)
  (require 'treesit)
  (dolist (r my/treesit-recipes)
    (setf (alist-get (car r) treesit-language-source-alist) (cdr r)))
  (dolist (e (my/treesit--wanted))
    (unless (my/treesit-ready-p (car e))
      (condition-case err
          (treesit-install-language-grammar (car e))
        (error (message "tree-sitter: no %s grammar: %s"
                        (car e) (error-message-string err)))))))

;; Automatic attempt once per Emacs version, so a failing build (e.g. ABI
;; mismatch) doesn't slow down every start
(let ((marker (locate-user-emacs-file
               (format "tree-sitter/.attempted-%s" emacs-version))))
  (when (and (fboundp 'treesit-install-language-grammar)
             (not (file-exists-p marker))
             (executable-find "git")
             (seq-some #'executable-find '("cc" "gcc" "c99"))
             (seq-remove (lambda (e) (my/treesit-ready-p (car e)))
                         (my/treesit--wanted)))
    (message "tree-sitter: building grammars (once)...")
    (my/treesit-install-grammars)
    (make-directory (file-name-directory marker) t)
    (write-region "" nil marker nil 'silent)))

(dolist (e (my/treesit--wanted))
  (when (my/treesit-ready-p (car e))
    (add-to-list 'auto-mode-alist
                 (cons (pcase (car e)
                         ('typescript "\\.ts\\'")
                         ('tsx "\\.tsx\\'")
                         ('yaml "\\.ya?ml\\'")
                         ('lua "\\.lua\\'"))
                       (cdr e)))))

(provide 'setup__treesit)
