;; -*- lexical-binding: t -*-
;; Use git with a graphical interface within emacs

(use-package magit
  :bind
  (("C-c ms" . magit-status)
   ("C-c ml" . magit-log-all)
   ("C-c mb" . magit-blame-addition)
   ("C-c mp" . magit-push)
   ("C-c mP" . magit-pull))

  :custom-face
  (magit-diff-added ((t (:background "#007700" :foreground "#FFFFFF"))))
  (magit-diff-added-highlight ((t (:background "#007700" :foreground "#FFFFFF"))))
  (magit-diff-removed ((t (:background "#770000" :foreground "#FFFFFF"))))
  (magit-diff-removed-highlight ((t (:background "#770000" :foreground "#FFFFFF"))))

  :config
  ;; Status buffer fills the frame, q restores the previous layout
  (setq magit-cygwin-mount-points nil
        magit-display-buffer-function #'magit-display-buffer-fullframe-status-v1
        magit-bury-buffer-function #'magit-restore-window-configuration))

(provide 'setup__magit)
