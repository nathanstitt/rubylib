;;; $Id$

(defun my-save-and-compile ()
  (interactive "")
  (save-buffer 0)
  (compile "make -C /usr/local/lib/site_ruby/nas/payment/credit_card/charge"))

;;; end of emacs.el
