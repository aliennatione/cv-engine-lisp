;;;; core/keywords.lisp — Dizionario keyword per settore + pesi di scoring
;;;;
;;;; NOTA LISP: hash-table è la struttura dati chiave/valore di Common Lisp.
;;;; Usiamo anche defun per definire funzioni e let per variabili locali.

(in-package :cv-engine)

;; ─────────────────────────────────────────────
;; DEFINIZIONE SETTORI
;; ─────────────────────────────────────────────
;; Ogni settore ha una lista di keyword con peso (1-10).
;; Maggiore il peso, più rilevante la keyword per quel settore.
;;
;; NOTA: usiamo una alist di coppie (keyword . peso)

(defparameter *sector-keywords*
  ;; make-hash-table crea una tabella hash vuota
  ;; :test #'equal permette chiavi simbolo/stringa comparabili
  (let ((table (make-hash-table :test #'equal)))

    ;; Settore IT Support
    (setf (gethash :it-support table)
          '((:it-support      . 10)
            (:helpdesk        . 9)
            (:networking      . 8)
            (:linux           . 8)
            (:windows         . 7)
            (:programmazione  . 5)
            (:web             . 4)
            (:comunicazione   . 3)
            (:teamwork        . 3)
            (:project-management . 2)))

    ;; Settore Educazione / Sociale
    (setf (gethash :educazione table)
          '((:educazione      . 10)
            (:sociale         . 9)
            (:comunicazione   . 8)
            (:teamwork        . 7)
            (:project-management . 6)
            (:it-support      . 2)
            (:helpdesk        . 1)
            (:linux           . 1)
            (:windows         . 1)))

    ;; Settore Generico (pesi bilanciati)
    (setf (gethash :generico table)
          '((:comunicazione   . 6)
            (:teamwork        . 6)
            (:project-management . 6)
            (:it-support      . 5)
            (:networking      . 5)
            (:linux           . 5)
            (:windows         . 5)
            (:educazione      . 5)
            (:sociale         . 5)
            (:programmazione  . 4)
            (:helpdesk        . 4)
            (:web             . 3)))

    table))

;; ─────────────────────────────────────────────
;; FUNZIONI DI ACCESSO
;; ─────────────────────────────────────────────

(defun get-sector-weights (sector)
  "Restituisce la alist di pesi per il settore dato.
   NOTA: gethash restituisce (values valore trovato?)"
  (or (gethash sector *sector-keywords*)
      (gethash :generico *sector-keywords*)))

(defun keyword-weight (keyword sector)
  "Restituisce il peso di una keyword in un dato settore.
   NOTA: assoc cerca nella alist, cdr ottiene il valore."
  (let ((entry (assoc keyword (get-sector-weights sector))))
    ;; se trovato restituisce il peso, altrimenti 0
    (if entry
        (cdr entry)
        0)))

(defun available-sectors ()
  "Restituisce la lista dei settori disponibili."
  ;; loop è il costrutto di iterazione principale in Common Lisp
  (loop for key being the hash-keys of *sector-keywords*
        collect key))
