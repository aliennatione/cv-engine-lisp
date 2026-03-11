;;;; core/validator.lisp — Validazione dati e parametri
;;;;
;;;; NOTA LISP: mostra l'uso di conditions/errors (il sistema di eccezioni di CL),
;;;; di assert, e di funzioni predicato.

(in-package :cv-engine)

;; ─────────────────────────────────────────────
;; VALORI VALIDI
;; ─────────────────────────────────────────────

(defparameter *valid-formats*   '(:pdf :zola :cv-ats))
(defparameter *valid-templates* '(:professional :modern :classic))
(defparameter *valid-levels*    '(:short :normal :full))

;; ─────────────────────────────────────────────
;; VALIDAZIONE PARAMETRI CLI
;; ─────────────────────────────────────────────

(defun validate-format (format)
  "Valida il formato di output.
   NOTA: error segnala una condizione di errore (come throw in altri linguaggi).
   ~A nel format string è il placeholder per argomenti (come %s in C)."
  (unless (member format *valid-formats*)
    (error "Formato non valido: ~A~%Formati disponibili: ~{~A~^, ~}"
           format *valid-formats*))
  format)

(defun validate-template (template)
  "Valida il template scelto."
  (unless (member template *valid-templates*)
    (error "Template non valido: ~A~%Template disponibili: ~{~A~^, ~}"
           template *valid-templates*))
  template)

(defun validate-level (level)
  "Valida il livello di dettaglio."
  (unless (member level *valid-levels*)
    (error "Livello non valido: ~A~%Livelli disponibili: ~{~A~^, ~}"
           level *valid-levels*))
  level)

(defun validate-profile (profile available-profiles)
  "Valida che il profilo richiesto esista."
  (unless (member profile available-profiles)
    (error "Profilo non valido: ~A~%Profili disponibili: ~{~A~^, ~}"
           profile available-profiles))
  profile)

;; ─────────────────────────────────────────────
;; VALIDAZIONE DATI CV
;; ─────────────────────────────────────────────

(defun validate-personal-info (info)
  "Valida che i campi obbligatori dei dati personali siano presenti."
  (let ((required '(:name :email)))
    (dolist (field required)
      ;; dolist itera su una lista (come for-each)
      (unless (cdr (assoc field info))
        (error "Campo obbligatorio mancante nei dati personali: ~A" field))))
  info)

(defun validate-experience (exp index)
  "Valida una singola esperienza."
  (let ((required '(:title :company :start)))
    (dolist (field required)
      (unless (cdr (assoc field exp))
        (error "Esperienza #~A: campo obbligatorio mancante: ~A" index field))))
  exp)

(defun validate-all-experiences (experiences)
  "Valida tutte le esperienze."
  ;; loop con contatore — alternativa funzionale a dolist
  (loop for exp in experiences
        for i from 1
        do (validate-experience exp i))
  experiences)

;; ─────────────────────────────────────────────
;; VALIDAZIONE COMPLETA DEL DATASET
;; ─────────────────────────────────────────────

(defun validate-data (data)
  "Esegue la validazione completa dei dati del CV.
   Restituisce i dati se validi, segnala errore altrimenti."
  (validate-personal-info (cdr (assoc :personal data)))
  (validate-all-experiences (cdr (assoc :experiences data)))
  ;; Se arriviamo qui senza errori, i dati sono validi
  data)

;; ─────────────────────────────────────────────
;; NORMALIZZAZIONE PARAMETRI STRING→KEYWORD
;; ─────────────────────────────────────────────

(defun string->keyword (str)
  "Converte una stringa in keyword Lisp.
   Es: \"pdf\" → :PDF, \"cv-ats\" → :CV-ATS
   
   NOTA: intern con package KEYWORD crea una keyword symbol."
  (intern (string-upcase
           ;; Sostituisce underscore con trattino per uniformità
           (substitute #\- #\_ str))
          :keyword))
