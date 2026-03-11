# Lezione 6 — Pipeline Funzionale

> **Concetti:** composizione di funzioni, `let*` come pipeline, `flet`, funzioni pure  
> **File del progetto:** [`core/formatter.lisp`](../../core/formatter.lisp), [`core/scoring.lisp`](../../core/scoring.lisp)  
> **Tempo stimato:** 75 minuti

[← Lezione 5](./Lezione-05-Hash-Table.md) · [Home](./Home.md) · [Lezione 7 →](./Lezione-07-IO-e-Stringhe.md)

---

## 6.1 — Il pattern Pipeline

Il cuore di CV Engine è una **pipeline funzionale**: ogni stadio è una funzione pura che riceve dati e restituisce dati trasformati, senza effetti collaterali.

```
raw-data
   ↓  apply-optimizer    (pulisce, deduplica)
optimized
   ↓  apply-scoring      (ordina per rilevanza settore)
scored
   ↓  apply-summarizer   (tronca per livello short/normal/full)
summarized
   ↓  dispatch-format    (genera PDF / ATS / Markdown)
output
```

In Lisp, una pipeline si scrive naturalmente con `let*`:

```lisp
;; Da formatter.lisp
(defun run-pipeline (profile-config &key (level :normal) (verbose nil))
  (let* ((sector    (cdr (assoc :sector profile-config)))
         (raw-data  (assemble-raw-data))        ; stadio 0: assembla
         (validated (validate-data raw-data))   ; stadio 1: valida
         (optimized (apply-optimizer validated)) ; stadio 2: ottimizza
         (scored    (apply-scoring optimized sector)) ; stadio 3: scoring
         (summarized (apply-summarizer scored level))) ; stadio 4: sintetizza
    summarized))   ; ← restituisce il risultato finale
```

> 💡 **`let*` come pipeline:** ogni variabile può usare le precedenti. I dati fluiscono attraverso le trasformazioni in modo leggibile — come una catena di pipe Unix.

---

## 6.2 — Funzioni pure

Una **funzione pura**:
1. Non modifica mai i dati in input
2. Non ha effetti collaterali (no stampa, no scrittura file, no modifica globali)
3. Dato lo stesso input, restituisce sempre lo stesso output

Tutti gli stadi della pipeline di CV Engine sono funzioni pure.

```lisp
;; apply-optimizer è pura: riceve una alist, ne restituisce una nuova
;; I dati originali NON vengono mai modificati
(defun apply-optimizer (data &key (min-skill-level 1))
  (let ((experiences (cdr (assoc :experiences data)))
        (skills      (cdr (assoc :skills data))))
    ;; list + cons COSTRUISCE una nuova alist
    ;; non modifica quella in input
    (list
     (cons :personal    (cdr (assoc :personal data)))
     (cons :experiences (filter-empty-experiences
                          (clean-experiences experiences)))
     (cons :skills      (deduplicate-skills
                          (filter-skills-by-level skills min-skill-level)))
     (cons :education   (cdr (assoc :education data)))
     (cons :languages   (cdr (assoc :languages data))))))
```

---

## 6.3 — `apply-scoring`: il ranking spiegato

```lisp
;; scoring.lisp — flusso dati esplicito

;; 1. Calcola lo score di una lista di tag per un settore
(defun score-tags (tags sector)
  ;; mapcar: ogni tag → il suo peso numerico
  ;; reduce: somma tutti i pesi
  (reduce #'+
          (mapcar (lambda (tag) (keyword-weight tag sector))
                  tags)
          :initial-value 0))

;; Esempio:
;; tags   = (:it-support :networking :helpdesk)  [settore :it-support]
;; pesi   = (10 8 9)
;; score  = 27

;; 2. Score di una skill: peso × livello
(defun score-skill (skill sector)
  (let* ((tags  (cdr (assoc :tags skill)))
         (level (cdr (assoc :level skill)))
         (base  (score-tags tags sector)))
    (* base level)))  ; skill esperta vale di più

;; 3. Funzione generica di ranking (riusabile per tutto)
(defun rank-by-score (items score-fn)
  (sort (copy-list items) #'> :key score-fn))

;; 4. Applica il ranking a tutte le sezioni
(defun apply-scoring (data sector)
  (list
   (cons :personal    (cdr (assoc :personal data)))
   (cons :experiences (rank-experiences (cdr (assoc :experiences data)) sector))
   (cons :skills      (rank-skills      (cdr (assoc :skills data))      sector))
   (cons :education   (rank-education   (cdr (assoc :education data))   sector))
   (cons :languages   (cdr (assoc :languages data)))))
```

---

## 6.4 — `flet`: funzioni locali

`flet` definisce funzioni visibili solo nel corpo del blocco — utile per evitare di inquinare il namespace globale.

```lisp
;; Da cv_ats.lisp — flet per funzione di rendering locale
(defun format-ats (data output-path verbose)
  ;; write-cv è visibile SOLO dentro questo defun
  (flet ((write-cv (stream)
           (render-personal-ats    (cdr (assoc :personal data))    stream)
           (render-experiences-ats (cdr (assoc :experiences data)) stream)
           (render-skills-ats      (cdr (assoc :skills data))      stream)
           (render-education-ats   (cdr (assoc :education data))   stream)))

    ;; Usa write-cv con stdout o con file
    (if (null output-path)
        (write-cv *standard-output*)
        (with-open-file (stream output-path
                                :direction :output
                                :if-exists :supersede)
          (write-cv stream)))))
```

---

## ✏ Esercizi

### Esercizio 11 — Esplora la pipeline nel REPL

```lisp
(asdf:load-system :cv-engine)
(in-package :cv-engine)

;; Esegui ogni stadio manualmente e osserva la trasformazione
(let* ((raw  (assemble-raw-data))
       (opt  (apply-optimizer raw))
       (sc   (apply-scoring opt :it-support))
       (sum  (apply-summarizer sc :normal)))

  ;; Confronta: l'ordine delle esperienze è cambiato?
  (format t "~%Dopo scoring:~%")
  (dolist (e (cdr (assoc :experiences sc)))
    (format t "  ~A~%" (cdr (assoc :title e))))

  ;; Quante esperienze rimangono dopo la sintesi?
  (format t "~%Dopo summarizer (normal): ~A esperienze~%"
          (length (cdr (assoc :experiences sum)))))
```

### Esercizio 12 — Aggiungi uno stadio alla pipeline

Crea `core/tagger.lisp` con uno stadio che aggiunge il punteggio a ogni esperienza:

```lisp
(defun apply-tagger (data sector)
  "Aggiunge :score a ogni esperienza per renderlo visibile nell'output."
  (let ((experiences (cdr (assoc :experiences data))))
    (list
     (cons :personal    (cdr (assoc :personal data)))
     (cons :experiences
           (mapcar (lambda (exp)
                     ;; Aggiunge il campo :score alla alist dell'esperienza
                     (cons (cons :score (score-experience exp sector))
                           exp))
                   experiences))
     (cons :skills    (cdr (assoc :skills data)))
     (cons :education (cdr (assoc :education data)))
     (cons :languages (cdr (assoc :languages data))))))
```

Inserisci `apply-tagger` nella pipeline di `formatter.lisp` tra `scoring` e `summarizer`.

---

## 📌 Takeaway

| Concetto | In pratica |
|----------|------------|
| Pipeline con `let*` | ogni binding usa il precedente — dati che fluiscono |
| Funzione pura | riceve dati → restituisce dati nuovi, non modifica mai l'input |
| `list` + `cons` | pattern per ricostruire una alist con campi trasformati |
| `flet` | funzioni locali, non inquinano il namespace globale |
| Composizione | funzioni semplici componibili → sistemi complessi e testabili |

[← Lezione 5](./Lezione-05-Hash-Table.md) · [Home](./Home.md) · [Lezione 7 →](./Lezione-07-IO-e-Stringhe.md)
