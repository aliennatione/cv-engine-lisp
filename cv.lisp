;;;; cv.lisp — CLI principale
;;;;
;;;; NOTA LISP: mostra il parsing degli argomenti da riga di comando,
;;;; la gestione delle eccezioni con handler-case, e sb-ext:exit per SBCL.
;;;;
;;;; Utilizzo:
;;;;   sbcl --script cv.lisp -- [opzioni]
;;;;   sbcl --load cv.lisp --eval "(cv-engine:generate-cv :it-support :pdf)" --quit

;;; ── Bootstrap del sistema ───────────────────────────────────────────────────
;;; Carica ASDF e il sistema cv-engine

(require :asdf)

;; Aggiunge la directory corrente al path ASDF
;; *load-truename* è il path del file corrente
(pushnew (make-pathname :directory (pathname-directory
                                     (or *load-truename* *default-pathname-defaults*)))
         asdf:*central-registry*
         :test #'equal)

;; Carica il sistema
(asdf:load-system :cv-engine)

;; Attiva il package
(in-package :cv-engine)

;;; ── Parsing argomenti CLI ───────────────────────────────────────────────────

(defun parse-arg (args flag &optional default)
  "Estrae il valore di un flag da una lista di argomenti.
   Es: (parse-arg '(\"--profile=pdf\") \"--profile\") → \"pdf\"
   
   NOTA: find-if cerca il primo elemento che soddisfa il predicato."
  (let ((entry (find-if (lambda (arg)
                          ;; search trova una sottostringa
                          (let ((prefix (concatenate 'string flag "=")))
                            (and (>= (length arg) (length prefix))
                                 (string= (subseq arg 0 (length prefix)) prefix))))
                        args)))
    (if entry
        ;; Estrae la parte dopo "="
        (subseq entry (1+ (position #\= entry)))
        default)))

(defun flag-present-p (args flag)
  "Verifica se un flag booleano è presente (es: --verbose)."
  (member flag args :test #'string=))

(defun print-help ()
  "Stampa il messaggio di help."
  (format t "~%CV Engine Lisp v2.0~%")
  (format t "~%Utilizzo:~%")
  (format t "  sbcl --script cv.lisp -- [opzioni]~%~%")
  (format t "Opzioni:~%")
  (format t "  --profile=PROFILO    Profilo: it-support, educatore, generico  [default: generico]~%")
  (format t "  --format=FORMATO     Formato: pdf, zola, cv-ats                [default: cv-ats]~%")
  (format t "  --template=TEMPLATE  Template: professional, modern, classic   [default: professional]~%")
  (format t "  --level=LIVELLO      Dettaglio: short, normal, full            [default: normal]~%")
  (format t "  --output=FILE        File di output (default: nome automatico)~%")
  (format t "  --verbose            Output diagnostico~%")
  (format t "  --help               Mostra questo messaggio~%")
  (format t "  --profiles           Elenca profili disponibili~%")
  (format t "~%Esempi:~%")
  (format t "  sbcl --script cv.lisp -- --profile=it-support --format=pdf~%")
  (format t "  sbcl --script cv.lisp -- --profile=educatore --format=cv-ats --level=short~%")
  (format t "  sbcl --script cv.lisp -- --format=zola --template=modern --output=about.md~%~%"))

;;; ── Punto di ingresso principale ────────────────────────────────────────────

(defun main ()
  "Funzione principale CLI."
  ;; sb-ext:*posix-argv* sono gli argomenti da riga di comando in SBCL
  ;; Il primo elemento è il nome dello script, skippiamo con cdr
  (let ((args (or (ignore-errors (cdr sb-ext:*posix-argv*)) '())))

    (cond
      ;; Mostra help
      ((or (flag-present-p args "--help")
           (flag-present-p args "-h"))
       (print-help))

      ;; Elenca profili
      ((flag-present-p args "--profiles")
       (describe-profiles))

      ;; Genera CV
      (t
       (let* ((profile-str  (parse-arg args "--profile" "generico"))
              (format-str   (parse-arg args "--format"  "cv-ats"))
              (template-str (parse-arg args "--template" "professional"))
              (level-str    (parse-arg args "--level"    "normal"))
              (output       (parse-arg args "--output"   nil))
              (verbose      (flag-present-p args "--verbose"))

              ;; Converte stringhe in keyword Lisp
              ;; string->keyword è definito in validator.lisp
              (profile  (string->keyword profile-str))
              (format   (string->keyword format-str))
              (template (string->keyword template-str))
              (level    (string->keyword level-str)))

         ;; handler-case cattura le eccezioni (come try/catch)
         (handler-case
             (generate-cv profile format
                          :template template
                          :level    level
                          :output   output
                          :verbose  verbose)
           ;; Cattura errori generici
           (error (e)
             (format *error-output* "~%Errore: ~A~%~%" e)
             (format *error-output* "Usa --help per la lista delle opzioni.~%")
             ;; Esce con codice errore 1
             (sb-ext:exit :code 1))))))))

;; Esegui main quando lo script viene invocato
(main)
