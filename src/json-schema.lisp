(in-package #:utils/json-schema)

(defclass json-schema ()
  ((type :initarg :type :initform "" :type string :accessor json-schema-type)
   (title :initarg :title :initform "" :type string)
   (description :initarg :description :initform "" :type string)
   (properties :initarg :properties :initform (make-hash-table) :type hash-table :element-type json-schema)
   (|additionalProperties| :initarg :additional-properties :initform nil :type boolean)
   (items :initarg :items :initform nil :type (or null json-schema))
   (|anyOf| :initarg any-of :type list :element-type json-schema)
   (required :initarg :required :type list :element-type string)
   (default :initform nil))
  (:metaclass utils/json-decode:typed-list-class))

(defun from-type (type &optional (description "") list-element-type)
  (cond ((eq type 'number)
         (make-instance 'json-schema :type "number" :description description))
        ((eq type 'integer)
         (make-instance 'json-schema :type "integer" :description description))
        ((eq type 'string)
         (make-instance 'json-schema :type "string"  :description description))
        ((eq type 'boolean)
         (make-instance 'json-schema :type "boolean"  :description description))
	((eq type 'list)
	 (if (not list-element-type)
	     (error "need element-type specified for list slots"))
	 (make-instance 'json-schema
	  :type "array"
	  :description description
	  :items (from-type list-element-type)))
        ((or (class-symbol-p type)
             (typep type 'standard-class))
         (make-instance 'json-schema
          :type "object"
          :properties (properties-for-class type)
          :description description))
        (t (error (format nil "type ~a is not handled" type)))))

(defun properties-for-class (class)
  (let* ((class (if (symbolp class)
                   (find-class class)
                   class))
         (slots (progn
                  (closer-mop:ensure-finalized class)
                  (closer-mop:class-slots class)))
         (properties (make-hash-table))
	 (typed-list-p (typep class 'utils/json-decode:typed-list-class)))
    (loop for slot in slots
          for slot-name = (string-downcase (symbol-name
                                              (closer-mop:slot-definition-name slot)))
          for slot-schema = (from-type (closer-mop:slot-definition-type slot)
				     (slot-documentation slot)
				     (if typed-list-p (utils/json-decode:slot-element-type slot)))
      do (setf (gethash slot-name properties) slot-schema))
      properties))

(defun class-symbol-p (type)
  (typep (find-class type nil) 'standard-class))

(defun slot-documentation (slot)
  (alexandria:if-let (doc (documentation slot t))
    doc
    ""))

(defmethod com.inuoe.jzon:coerced-fields ((js json-schema))
  (remove-if (lambda (f)
               (or (and (equalp (car f) 'items)
			(null (cadr f)))
		   (equalp (car f) 'default)
		   (and (equalp (car f) '|anyOf|)
			(or (equalp (json-schema-type js) "string")
			    (equalp (json-schema-type js) "integer")))
		   (and (equalp (car f) '|additionalProperties|)
			(not (equalp (json-schema-type js) "object")))
		   (and (not
			 (and (equalp (json-schema-type js) "object")
			      (equalp (car f) 'properties)))
			(and (not (equalp (car f) 'items))
			     (zerop (utils/common:lengthx (cadr f)))))))
             
             (call-next-method js)))
