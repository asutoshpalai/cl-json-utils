(defpackage #:utils/common
  (:use #:cl)
  (:export #:skip-empty-fields-in-json
           #:lengthx))

(defpackage #:utils/json-decode
  (:use #:cl)
  (:import-from #:closer-mop
                #:standard-class
                #:standard-direct-slot-definition
                #:standard-effective-slot-definition
                #:standard-slot-definition
                #:direct-slot-definition-class
                #:effective-slot-definition-class
                #:compute-effective-slot-definition
                #:class-slots
                #:slot-definition-name
                #:slot-definition-type
                #:validate-superclass)
  (:export #:decode
           #:typed-list-class
           #:slot-element-type))

(defpackage #:utils/json-schema
  (:use #:cl)
  (:export #:from-type
           #:json-schema))
