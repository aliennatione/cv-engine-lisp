;;;; cv-engine.asd — Definizione del sistema ASDF
;;;;
;;;; NOTA LISP: ASDF (Another System Definition Facility) è il build system
;;;; standard di Common Lisp. È equivalente a package.json o Cargo.toml.
;;;;
;;;; Ogni :file deve essere caricato nell'ordine giusto (dipendenze).

(asdf:defsystem "cv-engine"
  :description "Sistema modulare per la generazione automatica di CV in PDF, ATS e Markdown"
  :version "2.0.0"
  :author "cv-engine"
  :license "MIT"
  :depends-on (:uiop)   ;; uiop è incluso con ASDF/SBCL, gestisce OS calls
  :components
  ;; I file sono caricati nell'ordine definito qui
  ((:file "package")            ;; 1. Definizione package (deve essere primo)
   (:file "data"                ;; 2. Dataset (non dipende da niente)
    :depends-on ("package"))
   (:module "core"              ;; 3. Moduli core (ordine importante)
    :depends-on ("package" "data")
    :components
    ((:file "keywords")         ;;    3a. Keywords (base, non dipende da altri core)
     (:file "validator"         ;;    3b. Validator
      :depends-on ("keywords"))
     (:file "optimizer"         ;;    3c. Optimizer
      :depends-on ("keywords"))
     (:file "scoring"           ;;    3d. Scoring (usa keywords)
      :depends-on ("keywords"))
     (:file "summarizer"        ;;    3e. Summarizer
      :depends-on ())
     (:file "formatter"         ;;    3f. Formatter (usa tutti gli altri)
      :depends-on ("keywords" "validator" "optimizer" "scoring" "summarizer"))))
   (:module "profiles"          ;; 4. Profili
    :depends-on ("package" "core")
    :components
    ((:file "profiles")))
   (:module "formats"           ;; 5. Formati output
    :depends-on ("package" "core" "profiles")
    :components
    ((:file "cv_ats")
     (:file "zola")
     (:file "cv_pdf")))))
