;;; wh-eshell.el --- -*- lexical-binding: t -*-

;;; Commentary:

;;; Code:

(require 'magit)

(defun wh-eshell--prompt-colors ()
  "Return prompt colors for the current Modus theme or derivative, or nil.
Keys are `nix', `cwd', `branch', `mark', and `error'."
  (when (require 'modus-themes nil t)
    (modus-themes-with-colors
      `((nix . ,cyan)
        (cwd . ,blue-warmer)
        (branch . ,blue)
        (mark . ,yellow)
        (error . ,red-cooler)))))

(defun wh-eshell--color (colors key)
  "Return KEY from COLORS, or `unspecified'."
  (or (alist-get key colors) 'unspecified))

(defun wh-eshell--branch (branch dirty branch-color mark-color)
  "Return \" (BRANCH)\" or \" (BRANCH*)\" when BRANCH is non-nil.
Parentheses wrap the branch name and, when DIRTY, the asterisk.
BRANCH-COLOR faces the name and parentheses; MARK-COLOR faces the asterisk."
  (when branch
    (let ((face `(:foreground ,branch-color)))
      (concat " "
              (propertize "(" 'face face)
              (propertize branch 'face face)
              (when dirty
                (propertize "*" 'face `(:weight bold :foreground ,mark-color)))
              (propertize ")" 'face face)))))

(defun wh-eshell-prompt-function ()
  "Eshell prompt colored from the current Modus theme or derivative.
Looks like \"<nix> ~/p (branch*) >\"."
  (let* ((colors (wh-eshell--prompt-colors))
         (cwd (wh-pwd-shorten-dirs (wh-pwd-replace-home (eshell/pwd)) 1))
         (branch (magit-get-current-branch))
         (dirty (and branch (length> (magit-file-status) 0)))
         (suffix (if (= (file-user-uid) 0) "#" ">"))
         (nix-shell? (getenv "IN_NIX_SHELL"))
         (mark (wh-eshell--color colors 'mark)))
    (format "%s%s%s%s "
            (if nix-shell?
                (propertize "<nix> " 'face `(:foreground ,(wh-eshell--color colors 'nix)))
              "")
            (propertize cwd 'face `(:weight bold :foreground ,(wh-eshell--color colors 'cwd)))
            (or (wh-eshell--branch branch dirty
                                   (wh-eshell--color colors 'branch)
                                   mark)
                "")
            (propertize suffix 'face
                        `(:weight bold :foreground
                          ,(if (eshell-exit-success-p)
                               mark
                             (wh-eshell--color colors 'error)))))))

(setq eshell-prompt-function #'wh-eshell-prompt-function)

(provide 'wh-eshell)

;;; wh-eshell.el ends here
