;; This buffer is for notes you don't want to save, and for Lisp evaluation.
;; If you want to create a file, first visit that file with C-x C-f,
;; then enter the text in that file's own buffer.


(defun my-save-and-compile ()
  (interactive "")
  (save-buffer 0)
  (compile "~/code/ruby/intranet-trans.rb"))

(setq compilation-window-height 15)

(defun my-save-and-compile ()
  (interactive "")
  (save-buffer 0)
  (compile "/usr/local/lib/site_ruby/nas/t/customer_pricelist_test.rb"))

(defun my-save-and-compile ()
  (interactive "")
  (save-buffer 0)
 (compile "/usr/local/lib/site_ruby/nas/t/test_fax_cover.rb"))

(defun my-save-and-compile ()
  (interactive "")
  (save-buffer 0)
  (compile "/usr/local/lib/site_ruby/nas/t/test_sales_report.rb"))

(defun my-save-and-compile ()
  (interactive "")
  (save-buffer 0)
  (compile "/usr/local/lib/site_ruby/nas/t/test_reorder_report.rb"))

;(defun my-full-save-and-compile ()
;  (interactive "")
;  (save-buffer 0)
;  (compile "cd ~/code/allmedweb/test && if [ ! `psql nas < ../lib/data-model.sql 2>&1 | grep  ERR` ]; then  ./test.rb; else echo 'SQL ERROR'; fi;"))
;(global-set-key "\C-c\C-d" 'my-full-save-and-compile)

(defun my-save-and-compile ()
  (interactive "")
  (save-buffer 0)
  (compile "curl -o /tmp/test.pdf -b Horde=1138ae63fd142946644251d07478f926 'http://talk.allmed.net/sales/quote.pdf?company=Air+Evac+Life+Team&days=30' && xpdf /tmp/test.pdf"))
(global-set-key "\C-c\C-v" 'my-save-and-compile)



;(defun my-limited-save-and-compile ()
;  (interactive "")
;  (save-buffer 0)
;  (compile "cd ~/code/allmedweb/test && ./test.rb"))
;(global-set-key "\C-c\C-v" 'my-limited-save-and-compile)




(setq compilation-window-height 1)


(defun my-limited-save-and-compile ()
  (interactive "")
  (save-buffer 0)
  (compile "cd /home/nas/code/test ; g++ -o lua lua.cc /usr/local/lib/libluabind.a /usr/local/lib/liblua.a /usr/local/lib/liblualib.a -Wall -g"))
(global-set-key "\C-c\C-v" 'my-limited-save-and-compile)
