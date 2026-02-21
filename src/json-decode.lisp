(in-package #:utils/json-decode)

(defclass typed-list-slot-definition (standard-slot-definition)
  ((element-type :initarg :element-type
                 :accessor slot-element-type
                 :initform nil)))

(defclass typed-list-direct-slot-definition (typed-list-slot-definition standard-direct-slot-definition)
  ())

(defclass typed-list-effective-slot-definition (typed-list-slot-definition standard-effective-slot-definition)
  ())

(defclass typed-list-class (standard-class)
  ())

(defmethod direct-slot-definition-class ((class typed-list-class) &rest initargs)
  (declare (ignore initargs))
  (find-class 'typed-list-direct-slot-definition))

(defmethod effective-slot-definition-class ((class typed-list-class) &rest initargs)
  (declare (ignore initargs))
  (find-class 'typed-list-effective-slot-definition))

(defmethod compute-effective-slot-definition ((class typed-list-class) name direct-slots)
  (let ((effective-slot (call-next-method)))
    (setf (slot-element-type effective-slot)
          (slot-element-type (first direct-slots)))
    effective-slot))

(defmethod validate-superclass ((class typed-list-class) (super standard-class))
  t)

(defun decode (in class &key (allow-unknown-keys nil))
  (labels ((setf-using-slot (slot obj value)
             (setf (slot-value obj
                               (slot-definition-name slot))
                   value))
           (for-obj (parser class)
             (let* ((class (if (typep class 'standard-class)
                               class
                               (find-class class)))
                    (obj (make-instance class))
                    (slots (class-slots class))
                    (names-to-slots (mapcar (lambda (slot)
                                              (cons (string-downcase
                                                     (symbol-name
                                                      (slot-definition-name slot)))
                                                    slot)) slots))
                    key-slot)
               (loop
                 (multiple-value-bind (event value) (com.inuoe.jzon:parse-next parser)
                   (ecase event
                     (:begin-object (let* ((type (slot-definition-type key-slot))
					  (element-type (if (eql type 'hash-table)
							    (slot-element-type key-slot)))
					  (slot-name (slot-definition-name key-slot)))
				     
				     (setf (slot-value obj slot-name)
					   (if (eql type 'hash-table)
					       (for-hash-table parser element-type)
					       (for-obj parser type)))))

                     (:end-object (return obj))
                     (:object-key (let ((slot (cdr
					      (assoc (string-downcase value)
						     names-to-slots
						     :test #'string=))))
                                    (if (not slot)
                                        (if (and (not allow-unknown-keys) (< 0 (length value)))
                                            (error "object key ~a doesn't map to a slot" value)
                                            (com.inuoe.jzon:parse-next-element parser)))
                                    (setf key-slot slot)))
                     (:begin-array (let ((element-type (slot-element-type key-slot)))
                                     (if (not element-type)
                                         (error "can not determine the element type for slot ~a"
                                                (slot-definition-name key-slot)))
                                     (setf-using-slot key-slot obj (for-list parser element-type))))
                     (:value (if key-slot
				(setf-using-slot key-slot obj value))))))))
	  
	  (for-hash-table (parser type)
	    (let ((ht (make-hash-table :test #'equal))
		  current-key)
	      (loop
		(multiple-value-bind (event value) (com.inuoe.jzon:parse-next parser)
		  (ecase event
		    (:object-key (setf current-key value))
		    (:begin-object (setf (gethash current-key ht)
					 (for-obj parser (if type type
							     (error "element-type not set for hash-table")))))
		    (:value (setf (gethash current-key ht) value))
		    (:end-object (return ht)))))))
	  
           (for-list (parser type)
             (loop
               collect (multiple-value-bind (event value) (com.inuoe.jzon:parse-next parser)
                         (ecase event
                           (:begin-object (for-obj parser type))
                           (:value value)
                           (:end-array (return results))))
                 into results)))
    
    (let ((parser (com.inuoe.jzon:make-parser in)))
      (multiple-value-bind (event value) (com.inuoe.jzon:parse-next parser)
        (declare (ignore value))
        (ecase event
          (:begin-object (for-obj parser class))
          (:begin-array (for-list parser class)))))))
