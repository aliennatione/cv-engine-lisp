;;;; formats/cv_ats.lisp — Output testo puro ATS-friendly
;;;;
;;;; NOTA LISP: mostra l'uso intensivo di format per generare testo,
;;;; with-output-to-string per bufferizzare, e with-open-file per I/O su file.

(in-package :cv-engine)

;; ─────────────────────────────────────────────
;; HELPER DI FORMATTAZIONE TESTO
;; ─────────────────────────────────────────────

(defun separator (&optional (char #\-) (width 60))
  "Genera una linea separatrice.
   NOTA: make-string crea una stringa di caratteri ripetuti."
  (make-string width :initial-element char))

(defun section-header (title)
  "Formatta l'intestazione di una sezione."
  (format nil "~%~A~%~A~%" (string-upcase title) (separator)))

(defun field (label value)
  "Formatta un campo label: valore. Ritorna stringa vuota se valore assente."
  (if value
      (format nil "~A: ~A~%" label value)
      ""))

;; ─────────────────────────────────────────────
;; SEZIONI DEL CV
;; ─────────────────────────────────────────────

(defun render-personal-ats (personal stream)
  "Scrive la sezione dati personali nello stream.
   NOTA: write-string scrive su uno stream (file, stdout, stringa)."
  (write-string (section-header "CURRICULUM VITAE") stream)
  (write-string (field "Nome"     (cdr (assoc :name personal)))    stream)
  (write-string (field "Email"    (cdr (assoc :email personal)))   stream)
  (write-string (field "Telefono" (cdr (assoc :phone personal)))   stream)
  (write-string (field "Città"    (cdr (assoc :city personal)))    stream)
  (write-string (field "GitHub"   (cdr (assoc :github personal)))  stream)
  (write-string (field "LinkedIn" (cdr (assoc :linkedin personal))) stream)
  (when (cdr (assoc :summary personal))
    (format stream "~%~A~%" (cdr (assoc :summary personal)))))

(defun render-experience-ats (exp stream)
  "Scrive una singola esperienza lavorativa."
  (format stream "~%~A — ~A~%"
          (cdr (assoc :title exp))
          (cdr (assoc :company exp)))
  (format stream "~A → ~A~%"
          (cdr (assoc :start exp))
          (or (cdr (assoc :end exp)) "Presente"))
  ;; dolist itera sui bullet e li stampa con prefisso •
  (dolist (bullet (cdr (assoc :bullets exp)))
    (format stream "  • ~A~%" bullet)))

(defun render-experiences-ats (experiences stream)
  "Scrive tutte le esperienze."
  (write-string (section-header "ESPERIENZE LAVORATIVE") stream)
  (dolist (exp experiences)
    (render-experience-ats exp stream)))

(defun render-skills-ats (skills stream)
  "Scrive le competenze, raggruppate per categoria."
  (write-string (section-header "COMPETENZE") stream)
  ;; Raggruppa per categoria con remove-duplicates + loop
  (let ((categories (remove-duplicates
                     (mapcar (lambda (s) (cdr (assoc :category s))) skills))))
    (dolist (cat categories)
      (let ((cat-skills (remove-if-not
                         (lambda (s) (eq (cdr (assoc :category s)) cat))
                         skills)))
        (format stream "~%[~A]~%" (string-capitalize (symbol-name cat)))
        (dolist (skill cat-skills)
          (format stream "  ~A (~A/5)~%"
                  (cdr (assoc :name skill))
                  (cdr (assoc :level skill))))))))

(defun render-education-ats (education stream)
  "Scrive la formazione."
  (write-string (section-header "FORMAZIONE") stream)
  (dolist (edu education)
    (format stream "~%~A~%" (cdr (assoc :degree edu)))
    (format stream "~A~%" (cdr (assoc :school edu)))
    (format stream "Anno: ~A" (cdr (assoc :year edu)))
    (when (cdr (assoc :grade edu))
      (format stream " | Voto: ~A" (cdr (assoc :grade edu))))
    (terpri stream)))  ;; terpri scrive un newline

(defun render-languages-ats (languages stream)
  "Scrive le lingue."
  (write-string (section-header "LINGUE") stream)
  (dolist (lang languages)
    (format stream "  ~A: ~A~%"
            (cdr (assoc :name lang))
            (cdr (assoc :level lang)))))

;; ─────────────────────────────────────────────
;; FUNZIONE PRINCIPALE ATS
;; ─────────────────────────────────────────────

(defun format-ats (data output-path verbose)
  "Genera il CV in formato ATS testo puro.
   Se output-path è nil o :stdout, stampa su stdout."
  (when verbose (format t "[ATS] Generazione testo puro...~%"))

  ;; with-output-to-string crea un buffer stringa come stream
  ;; poi decidiamo dove scrivere il risultato
  (flet ((write-cv (stream)
           ;; flet definisce funzioni locali (come let ma per funzioni)
           (render-personal-ats    (cdr (assoc :personal data))    stream)
           (render-experiences-ats (cdr (assoc :experiences data)) stream)
           (render-skills-ats      (cdr (assoc :skills data))      stream)
           (render-education-ats   (cdr (assoc :education data))   stream)
           (render-languages-ats   (cdr (assoc :languages data))   stream)
           (format stream "~%~A~%" (separator #\= 60))))

    (if (or (null output-path) (eq output-path :stdout))
        ;; Stampa su stdout
        (write-cv *standard-output*)
        ;; Scrive su file
        ;; with-open-file gestisce apertura/chiusura automatica del file
        (with-open-file (stream output-path
                                :direction :output
                                :if-exists :supersede
                                :if-does-not-exist :create)
          (write-cv stream)
          (when verbose
            (format t "[ATS] Scritto su: ~A~%" output-path))))))
