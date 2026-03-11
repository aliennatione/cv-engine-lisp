;;;; core/optimizer.lisp — Deduplication, cleanup, filtri
;;;;
;;;; NOTA LISP: mostra l'uso di remove-if, remove-duplicates,
;;;; e funzioni di manipolazione liste.

(in-package :cv-engine)

;; ─────────────────────────────────────────────
;; FILTRI SKILL
;; ─────────────────────────────────────────────

(defun filter-skills-by-level (skills min-level)
  "Rimuove le skill sotto il livello minimo.
   NOTA: remove-if rimuove elementi che soddisfano il predicato."
  (remove-if (lambda (skill)
               (< (cdr (assoc :level skill)) min-level))
             skills))

(defun deduplicate-skills (skills)
  "Rimuove skill duplicate per nome (case-insensitive).
   NOTA: remove-duplicates con :test e :key per confronto personalizzato."
  (remove-duplicates skills
                     :test #'string-equal
                     :key  (lambda (s) (cdr (assoc :name s)))
                     :from-end t))  ;; :from-end t mantiene la prima occorrenza

;; ─────────────────────────────────────────────
;; CLEANUP BULLETS
;; ─────────────────────────────────────────────

(defun clean-bullet (bullet)
  "Pulisce un bullet point: rimuove spazi, normalizza punteggiatura.
   NOTA: string-trim rimuove caratteri agli estremi della stringa."
  (let ((trimmed (string-trim '(#\Space #\Tab #\Newline) bullet)))
    ;; Assicura che il bullet finisca senza punto (stile CV)
    (if (and (> (length trimmed) 0)
             (char= (char trimmed (1- (length trimmed))) #\.))
        (subseq trimmed 0 (1- (length trimmed)))
        trimmed)))

(defun clean-bullets (bullets)
  "Pulisce tutti i bullet di un'esperienza."
  ;; mapcar applica clean-bullet a ogni elemento
  (remove-if #'(lambda (b) (string= b ""))
             (mapcar #'clean-bullet bullets)))

(defun clean-experience (exp)
  "Pulisce i bullet di una singola esperienza."
  ;; Ricostruiamo la alist con i bullet puliti
  (mapcar (lambda (pair)
            (if (eq (car pair) :bullets)
                (cons :bullets (clean-bullets (cdr pair)))
                pair))
          exp))

(defun clean-experiences (experiences)
  "Pulisce tutti i bullet di tutte le esperienze."
  (mapcar #'clean-experience experiences))

;; ─────────────────────────────────────────────
;; FILTRO ESPERIENZE VUOTE
;; ─────────────────────────────────────────────

(defun valid-experience-p (exp)
  "Predicato: vero se l'esperienza ha titolo e almeno un bullet.
   NOTA: i predicati in Lisp per convenzione terminano con -p."
  (and (cdr (assoc :title exp))
       (cdr (assoc :company exp))
       (cdr (assoc :bullets exp))))

(defun filter-empty-experiences (experiences)
  "Rimuove esperienze incomplete."
  ;; remove-if-not è il contrario di remove-if (mantiene chi passa il predicato)
  (remove-if-not #'valid-experience-p experiences))

;; ─────────────────────────────────────────────
;; PIPELINE PRINCIPALE
;; ─────────────────────────────────────────────

(defun apply-optimizer (data &key (min-skill-level 1))
  "Applica tutte le ottimizzazioni ai dati del CV.
   
   NOTA: &key introduce parametri keyword opzionali con default."
  (let ((experiences (cdr (assoc :experiences data)))
        (skills      (cdr (assoc :skills data))))
    (list
     (cons :personal    (cdr (assoc :personal data)))
     (cons :experiences (filter-empty-experiences
                         (clean-experiences experiences)))
     (cons :skills      (deduplicate-skills
                         (filter-skills-by-level skills min-skill-level)))
     (cons :education   (cdr (assoc :education data)))
     (cons :languages   (cdr (assoc :languages data))))))
