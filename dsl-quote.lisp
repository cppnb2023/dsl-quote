(in-package :dsl-quote)

(defmacro compile-progn (&body body)
  (with-gensyms (name)
    `(macrolet ((,name () ,@body))
       (,name))))

(defmacro define-dsl (name lambda-list &body body)
  (let ((macro-name (symbolicate 'dsl- name))
	(hash (symbolicate '* name '-hash*))
	(defname (symbolicate 'def name)))
    `(progn
       (eval-when (:compile-toplevel :load-toplevel :execute)
	 (defparameter ,hash (make-hash-table)))
       (defmacro ,macro-name ,lambda-list
	 `(macrolet ,(loop for k being the hash-keys in ,hash
			     using (hash-value v)
			   collect `(,k ,@v))
	    ,(progn ,@body)))
       (defmacro ,defname (name lambda-list &body body)
	 `(eval-when (:compile-toplevel :load-toplevel :execute)
	    (setf (gethash ',name ,',hash) `(,',lambda-list ,@',body))
	    ',name))
       ',name)))

(defmacro with-dsl-combination (dsl-lst &body body)
  (flet ((-> (outer inner)
	   `(compile-progn
	      `(,@',(ensure-cons outer) ,,inner))))
    (reduce #'-> dsl-lst :from-end t
			 :initial-value `'(progn ,@body))))
