;;; check-startup.el --- CI: load the config like a regular start -*- lexical-binding: t -*-
;; emacs --batch --init-directory=<repo> -l test/check-startup.el
;; --batch implies -q, so early-init, package activation and init are replayed here.

(load (locate-user-emacs-file "early-init.el") nil t)
(package-activate-all)
(load (locate-user-emacs-file "init.el") nil t)

;; Visit one file per configured mode so mode hooks and deferred packages load
(let ((dir (make-temp-file "emacs-ci" t)))
  (dolist (f '("a.clj" "b.cljs" "c.ts" "d.scss" "e.sass" "f.lua" "g.el"
               "h.yml" "README.md" "i.org" "Jenkinsfile"))
    (let ((path (expand-file-name f dir)))
      (write-region (pcase (file-name-extension f)
                      ("ts" "interface A { x: number }\nconst f = (a: A) => a.x;\n")
                      ("yml" "key: value\nlist:\n  - a\n  - b: 1\n")
                      ("lua" "local function f(x)\n  return x + 1\nend\n")
                      ("clj" "(ns a.core)\n(defn f [x] (inc x))\n")
                      (_ ""))
                    nil path nil 'silent)
      (with-current-buffer (find-file-noselect path)
        ;; Grammar/mode mismatches only surface when fontifying
        (condition-case err
            (font-lock-ensure)
          (error (display-warning 'ci (format "font-lock in %s: %S" f err))))
        (message "ci: %-12s %s" f major-mode)))))

(message "ci: startup ok (Emacs %s, %s)" emacs-version system-type)
