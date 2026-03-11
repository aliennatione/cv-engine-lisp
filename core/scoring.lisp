;;;; core/scoring.lisp — Ranking esperienze, skills, formazione per settore
;;;;
;;;; NOTA LISP: questo modulo mostra l'uso di funzioni di ordine superiore
;;;; come mapcar, sort, reduce — il cuore del paradigma funzionale.

(in-package :cv-engine)

;; ─────────────────────────────────────────────
;; CALCOLO SCORE
;; ─────────────────────────────────────────────

(defun score-tags (tags sector)
  "Calcola lo score totale di una lista di tag per un settore.
   NOTA: reduce somma tutti i valori; #'+ è la funzione somma passata come valore."
  (reduce #'+
          ;; mapcar applica una funzione a ogni elemento della lista
          (mapcar (lambda (tag) (keyword-weight tag sector))
                  tags)
          :initial-value 0))

(defun score-experience (exp sector)
  "Calcola lo score di una singola esperienza.
   NOTA: cdr restituisce il valore di una coppia alist."
  (let ((tags (cdr (assoc :tags exp))))
    (score-tags tags sector)))

(defun score-skill (skill sector)
  "Calcola lo score di una skill combinando tag e livello.
   Il livello (1-5) moltiplica il base score per premiare le skill elevate."
  (let* ((tags  (cdr (assoc :tags skill)))
         (level (cdr (assoc :level skill)))
         (base  (score-tags tags sector)))
    ;; let* permette di usare variabili precedenti nella stessa form
    (* base level)))

(defun score-education (edu sector)
  "Calcola lo score di un titolo di studio."
  (let ((tags (cdr (assoc :tags edu))))
    (score-tags tags sector)))

;; ─────────────────────────────────────────────
;; ORDINAMENTO PER RILEVANZA
;; ─────────────────────────────────────────────

(defun rank-by-score (items score-fn)
  "Ordina una lista di item dal più rilevante al meno rilevante.
   score-fn è una funzione che riceve un item e restituisce un numero.
   
   NOTA: sort in CL è distruttivo (modifica la lista originale),
   quindi passiamo una copia con copy-list."
  (sort (copy-list items)
        #'>  ;; #'> è la funzione 'maggiore di' passata come valore
        :key score-fn))

(defun rank-experiences (experiences sector)
  "Ordina le esperienze per rilevanza nel settore dato."
  (rank-by-score experiences
                 ;; lambda crea una funzione anonima (closure)
                 (lambda (exp) (score-experience exp sector))))

(defun rank-skills (skills sector)
  "Ordina le skill per rilevanza nel settore dato."
  (rank-by-score skills
                 (lambda (skill) (score-skill skill sector))))

(defun rank-education (education sector)
  "Ordina la formazione per rilevanza nel settore dato."
  (rank-by-score education
                 (lambda (edu) (score-education edu sector))))

;; ─────────────────────────────────────────────
;; FUNZIONE PRINCIPALE DI SCORING
;; ─────────────────────────────────────────────

(defun apply-scoring (data sector)
  "Applica il ranking a tutti i dati del CV per il settore dato.
   Restituisce una nuova alist con i dati ordinati.
   
   NOTA: list crea una lista, cons crea una coppia (key . value)."
  (list
   (cons :personal   (cdr (assoc :personal data)))
   (cons :experiences (rank-experiences (cdr (assoc :experiences data)) sector))
   (cons :skills      (rank-skills      (cdr (assoc :skills data))      sector))
   (cons :education   (rank-education   (cdr (assoc :education data))   sector))
   (cons :languages   (cdr (assoc :languages data)))))
