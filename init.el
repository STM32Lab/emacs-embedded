;;; init.el --- Load the embedded development setup -*- lexical-binding: t; -*-

(setq custom-file (locate-user-emacs-file "custom.el"))
(load custom-file 'noerror 'nomessage)

(load (expand-file-name "embedded.el" (file-name-directory load-file-name))
      nil 'nomessage)

;;; init.el ends here
