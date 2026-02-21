(asdf:defsystem #:cl-json-utils
  :description "JSON utilities for Common Lisp - decoding to CLOS objects and JSON schema generation"
  :author ""
  :license "MIT"
  :version "0.1.0"
  :depends-on (#:com.inuoe.jzon
               #:closer-mop
               #:alexandria)
  :pathname "src"
  :components ((:file "package")
               (:file "common" :depends-on ("package"))
               (:file "json-decode" :depends-on ("package"))
               (:file "json-schema" :depends-on ("json-decode" "common"))))
