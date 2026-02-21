(defpackage #:utils/common
  (:use #:cl)
  (:export #:skip-empty-fields-in-json
           #:lengthx))

(defpackage #:utils/json-decode
  (:use #:cl #:closer-mop)
  (:export #:decode
           #:typed-list-class
           #:slot-element-type))

(defpackage #:utils/json-schema
  (:use #:cl)
  (:export #:from-type
           #:json-schema))
