(in-package :dsl-quote)

(defmacro compile-progn (&body body)
  (with-gensyms (name)
    `(macrolet ((,name () ,@body))
       (,name))))

(defmacro define-dsl (name lambda-list &body body)
  (let ((macro-name (symbolicate 'dsl- name))
	(package (symbolicate 'dsl- name '-package))
	(defname (symbolicate 'def name)))
    `(progn
       (defpackage ,package)
       (defmacro ,macro-name ,lambda-list
	 `(macrolet ,(loop for sym being the symbols in ',package
			   collect `(,(intern (symbol-name sym))
				     (&body body &environment env)
				     (macroexpand-1 (cons ',sym body) env)))
	    ,(progn ,@body)))
       (defmacro ,defname (name lambda-list &body body)
	 `(eval-when (:compile-toplevel :load-toplevel :execute)
	    (defmacro ,(intern (symbol-name name) ',package)
	      ,lambda-list ,@body)
	    ',name))
       ',name)))

(defmacro with-dsl-combination (dsl-lst &body body)
  (flet ((-> (outer inner)
	   `(compile-progn
	      `(,@',(ensure-cons outer) ,,inner))))
    (reduce #'-> dsl-lst :from-end t
			 :initial-value `'(progn ,@body))))

(defmacro dslexpand-1 (form &environment env)
  (multiple-value-bind (result expand-p)
      (macroexpand-1 form env)
    `(values ',result ',expand-p)))

(defmacro dslexpand (form &environment env)
  (multiple-value-bind (result expand-p)
      (macroexpand form env)
    `(values ',result ',expand-p)))
