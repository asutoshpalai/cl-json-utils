(in-package #:utils/common)

(defmacro skip-empty-fields-in-json (class-name)
  "Define a coerced-fields method for CLASS-NAME that filters out empty fields."
  `(defmethod com.inuoe.jzon:coerced-fields ((s ,class-name))
     (remove-if (lambda (f)
                  (zerop (utils/common:lengthx (cadr f))))
                (call-next-method s))))

(defgeneric lengthx (obj)
  (:documentation "returns the lenght of object.")
  (:method ((obj sequence))
    (length obj))
  (:method ((obj hash-table))
    (hash-table-count obj))
  (:method ((obj symbol))
    (length (symbol-name obj)))
  (:method (obj) ; for objects without lengths
    1))
