;;;; profiles/profiles.lisp — Profili di candidatura
;;;;
;;;; NOTA LISP: mostra l'uso di defun per costruire configurazioni,
;;;; e del pattern "registry" con hash-table per lookup O(1).
;;;;
;;;; Un profilo definisce:
;;;;   - :sector         → keyword settore per scoring
;;;;   - :min-skill-level → livello minimo skill da includere
;;;;   - :description    → descrizione testuale del profilo

(in-package :cv-engine)

;; ─────────────────────────────────────────────
;; REGISTRO PROFILI
;; ─────────────────────────────────────────────

(defparameter *profiles*
  (let ((table (make-hash-table)))

    ;; ── Profilo IT Support ──────────────────
    (setf (gethash :it-support table)
          '((:sector          . :it-support)
            (:min-skill-level . 2)
            (:description     . "Profilo ottimizzato per ruoli di supporto IT, helpdesk e sistemistica")
            (:name            . "IT Support")))

    ;; ── Profilo Educatore ───────────────────
    (setf (gethash :educatore table)
          '((:sector          . :educazione)
            (:min-skill-level . 1)
            (:description     . "Profilo ottimizzato per ruoli educativi e del sociale")
            (:name            . "Educatore Professionale")))

    ;; ── Profilo Generico ────────────────────
    (setf (gethash :generico table)
          '((:sector          . :generico)
            (:min-skill-level . 1)
            (:description     . "Profilo bilanciato per candidature generiche o esplorative")
            (:name            . "Generico")))

    table))

;; ─────────────────────────────────────────────
;; FUNZIONI DI ACCESSO AI PROFILI
;; ─────────────────────────────────────────────

(defun get-profile-config (profile-key)
  "Restituisce la configurazione del profilo.
   Segnala errore se il profilo non esiste."
  (or (gethash profile-key *profiles*)
      (error "Profilo non trovato: ~A~%Profili disponibili: ~{~A~^, ~}"
             profile-key (available-profiles))))

(defun available-profiles ()
  "Lista dei profili disponibili."
  (loop for key being the hash-keys of *profiles*
        collect key))

(defun describe-profiles ()
  "Stampa la lista dei profili con le loro descrizioni."
  (format t "~%Profili disponibili:~%~%")
  (loop for key being the hash-keys of *profiles*
        for config = (gethash key *profiles*)
        do (format t "  ~A~%    ~A~%~%"
                   key
                   (cdr (assoc :description config)))))
