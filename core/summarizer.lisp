;;;; core/summarizer.lisp — Sintesi adattiva: short / normal / full
;;;;
;;;; NOTA LISP: mostra l'uso di case, butlast, subseq
;;;; e il pattern di dispatch su simboli.

(in-package :cv-engine)

;; ─────────────────────────────────────────────
;; CONFIGURAZIONE LIMITI PER LIVELLO
;; ─────────────────────────────────────────────
;; Usiamo una alist come tabella di configurazione.
;; I valori nil significano "nessun limite".

(defparameter *level-config*
  '((:short  . ((:max-experiences . 2)
                (:max-bullets     . 2)
                (:max-skills      . 6)
                (:max-education   . 1)))
    (:normal . ((:max-experiences . 3)
                (:max-bullets     . 3)
                (:max-skills      . 10)
                (:max-education   . 2)))
    (:full   . ((:max-experiences . nil)
                (:max-bullets     . nil)
                (:max-skills      . nil)
                (:max-education   . nil)))))

(defun level-param (level param)
  "Legge un parametro dalla configurazione del livello."
  (let ((config (cdr (assoc level *level-config*))))
    (cdr (assoc param config))))

;; ─────────────────────────────────────────────
;; FUNZIONI DI TRONCATURA
;; ─────────────────────────────────────────────

(defun take (n list)
  "Prende i primi N elementi di una lista. Se N è nil, ritorna tutta la lista.
   NOTA: subseq funziona su sequenze (liste, vettori, stringhe)."
  (if (or (null n) (>= n (length list)))
      list
      (subseq list 0 n)))

(defun truncate-bullets (exp max-bullets)
  "Limita i bullet di un'esperienza a max-bullets."
  (mapcar (lambda (pair)
            (if (eq (car pair) :bullets)
                (cons :bullets (take max-bullets (cdr pair)))
                pair))
          exp))

;; ─────────────────────────────────────────────
;; APPLICAZIONE PER SEZIONE
;; ─────────────────────────────────────────────

(defun summarize-experiences (experiences level)
  "Tronca esperienze e bullet per il livello dato."
  (let* ((max-exp     (level-param level :max-experiences))
         (max-bullets (level-param level :max-bullets))
         (truncated   (take max-exp experiences)))
    (mapcar (lambda (exp) (truncate-bullets exp max-bullets))
            truncated)))

(defun summarize-skills (skills level)
  "Tronca la lista skills per il livello dato."
  (take (level-param level :max-skills) skills))

(defun summarize-education (education level)
  "Tronca la lista formazione per il livello dato."
  (take (level-param level :max-education) education))

;; ─────────────────────────────────────────────
;; PIPELINE PRINCIPALE
;; ─────────────────────────────────────────────

(defun apply-summarizer (data level)
  "Applica i limiti di sintesi a tutti i dati del CV.
   
   NOTA: caso tipico di 'pipeline funzionale' — ogni funzione
   prende dati e restituisce dati trasformati, senza effetti collaterali."
  ;; Validiamo il livello con check esplicito
  (unless (member level '(:short :normal :full))
    (error "Livello non valido: ~A. Usa :short, :normal o :full." level))

  (list
   (cons :personal    (cdr (assoc :personal data)))
   (cons :experiences (summarize-experiences
                       (cdr (assoc :experiences data)) level))
   (cons :skills      (summarize-skills
                       (cdr (assoc :skills data)) level))
   (cons :education   (summarize-education
                       (cdr (assoc :education data)) level))
   (cons :languages   (cdr (assoc :languages data)))))
