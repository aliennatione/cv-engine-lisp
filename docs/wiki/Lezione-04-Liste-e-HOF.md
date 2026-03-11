# Lezione 4 — Liste e Funzioni di Ordine Superiore

> **Concetti:** `mapcar`, `remove-if`, `reduce`, `sort`, `dolist`, `loop`  
> **File del progetto:** [`core/scoring.lisp`](../../core/scoring.lisp), [`core/optimizer.lisp`](../../core/optimizer.lisp)  
> **Tempo stimato:** 75 minuti

[← Lezione 3](./Lezione-03-Funzioni.md) · [Home](./Home.md) · [Lezione 5 →](./Lezione-05-Hash-Table.md)

---

## 4.1 — Operazioni fondamentali sulle liste

```lisp
;; Accesso
(first '(a b c))      ; → A
(last  '(a b c))      ; → (C)  ← attenzione: last restituisce una lista!
(nth 1 '(a b c))      ; → B    (indice base 0)

;; Dimensione e ricerca
(length '(a b c))                          ; → 3
(member :pdf '(:pdf :zola :cv-ats))        ; → (:PDF :ZOLA :CV-ATS) o NIL

;; Costruzione
(cons 0 '(1 2 3))                          ; → (0 1 2 3)
(append '(1 2) '(3 4))                     ; → (1 2 3 4)
(reverse '(1 2 3))                         ; → (3 2 1)
(subseq '(a b c d e) 1 3)                  ; → (B C)
```

---

## 4.2 — `mapcar`: trasforma ogni elemento

`mapcar` applica una funzione a ogni elemento di una lista e restituisce una **nuova lista** con i risultati. È l'operazione più usata in CV Engine.

```lisp
;; Sintassi: (mapcar funzione lista)

* (mapcar #'string-upcase '("mario" "rossi"))
("MARIO" "ROSSI")

* (mapcar (lambda (n) (* n 2)) '(1 2 3 4 5))
(2 4 6 8 10)

;; Da optimizer.lisp — pulisce tutti i bullet di un'esperienza
(defun clean-bullets (bullets)
  (mapcar #'clean-bullet bullets))

;; Da scoring.lisp — trasforma ogni tag nel suo peso numerico
(defun score-tags (tags sector)
  (reduce #'+
          (mapcar (lambda (tag) (keyword-weight tag sector))
                  tags)
          :initial-value 0))

;; Flusso dati visibile:
;; tags    = (:it-support :networking :helpdesk)
;; mapcar  → (10 8 9)       ← lista di pesi
;; reduce  → 27             ← somma totale
```

> 💡 **Immutabilità funzionale:** `mapcar` non modifica mai la lista originale — crea e restituisce sempre una lista nuova. Le funzioni non hanno effetti collaterali.

---

## 4.3 — `remove-if` e `remove-if-not`: filtra elementi

```lisp
;; remove-if: rimuovi gli elementi che soddisfano il predicato
* (remove-if #'oddp '(1 2 3 4 5 6))
(2 4 6)

;; remove-if-not: mantieni solo chi soddisfa il predicato (= "filter")
* (remove-if-not #'evenp '(1 2 3 4 5 6))
(2 4 6)

;; Da optimizer.lisp — filtra skill sotto il livello minimo
(defun filter-skills-by-level (skills min-level)
  (remove-if (lambda (skill)
               (< (cdr (assoc :level skill)) min-level))
             skills))

;; Da optimizer.lisp — rimuove esperienze incomplete
(defun filter-empty-experiences (experiences)
  (remove-if-not #'valid-experience-p experiences))
```

---

## 4.4 — `reduce`: aggrega una lista in un valore

```lisp
;; Sintassi: (reduce funzione lista :initial-value valore-iniziale)

* (reduce #'+ '(1 2 3 4 5) :initial-value 0)
15

* (reduce #'max '(3 1 4 1 5 9 2 6))
9

;; Da scoring.lisp — pattern mapcar+reduce molto comune
(defun score-tags (tags sector)
  (reduce #'+
          (mapcar (lambda (tag) (keyword-weight tag sector)) tags)
          :initial-value 0))
```

---

## 4.5 — `sort`: ordina con funzione di confronto

```lisp
;; ATTENZIONE: sort è DISTRUTTIVO — modifica la lista originale!
;; Usa sempre copy-list per sicurezza.

* (sort (copy-list '(3 1 4 1 5 9)) #'<)
(1 1 3 4 5 9)

* (sort (copy-list '(3 1 4 1 5 9)) #'>)
(9 5 4 3 1 1)

;; :key — ordina confrontando un campo estratto da ogni elemento
* (sort (copy-list '((a . 3) (b . 1) (c . 2)))
        #'<
        :key #'cdr)
((B . 1) (C . 2) (A . 3))

;; Da scoring.lisp — cuore del ranking
(defun rank-by-score (items score-fn)
  "Ordina items dal più rilevante al meno rilevante."
  (sort (copy-list items)
        #'>
        :key score-fn))

(defun rank-experiences (experiences sector)
  (rank-by-score experiences
                 (lambda (exp) (score-experience exp sector))))
```

---

## 4.6 — `dolist` e `loop`: iterazione esplicita

```lisp
;; dolist: itera su una lista (come for-each)
(dolist (bullet bullets)
  (format t "  • ~A~%" bullet))

;; loop: molto potente, molte varianti

;; Raccoglie risultati con collect
(loop for exp in *experiences*
      collect (cdr (assoc :title exp)))

;; Con contatore
(loop for i from 1 to 5
      do (format t "~A~%" i))

;; Con condizione
(loop for skill in *skills*
      when (>= (cdr (assoc :level skill)) 4)
      collect (cdr (assoc :name skill)))
```

---

## ✏ Esercizi

### Esercizio 7 — Pipeline di trasformazione dati

Nel REPL dopo `(load "data.lisp")`:

```lisp
;; 1. Estrai tutti i titoli delle esperienze
(mapcar (lambda (e) (cdr (assoc :title e))) *experiences*)

;; 2. Filtra solo le skill di livello >= 4
(remove-if-not (lambda (s) (>= (cdr (assoc :level s)) 4)) *skills*)

;; 3. Calcola il livello medio delle skill
(/ (reduce #'+ (mapcar (lambda (s) (cdr (assoc :level s))) *skills*))
   (length *skills*))

;; 4. Estrai tutti i tag unici da tutte le esperienze
;; Suggerimento: usa mapcar per estrarre le liste di tag,
;; poi (apply #'append ...) per appiattire, poi remove-duplicates
```

### Esercizio 8 — Ranking semplice senza scoring.lisp

Crea `ranking.lisp`:

```lisp
;; 1. Ordina skill dal livello più alto al più basso
(defun sort-skills-by-level (skills)
  (sort (copy-list skills)
        #'>
        :key (lambda (s) (cdr (assoc :level s)))))

;; 2. Restituisce le prime n skill
(defun top-n-skills (skills n)
  (subseq (sort-skills-by-level skills) 0 (min n (length skills))))

;; 3. Testa:
;; (top-n-skills *skills* 3)
;; Quali sono le 3 skill con livello più alto?
```

---

## 📌 Takeaway

| Funzione | Cosa fa | Restituisce |
|----------|---------|-------------|
| `(mapcar f lst)` | applica `f` a ogni elemento | lista trasformata |
| `(remove-if p lst)` | rimuove chi soddisfa `p` | lista filtrata |
| `(remove-if-not p lst)` | mantiene chi soddisfa `p` | lista filtrata |
| `(reduce f lst :initial-value v)` | aggrega tutta la lista | valore singolo |
| `(sort (copy-list lst) #'>)` | ordina | lista ordinata (usa `copy-list`!) |
| `(dolist (x lst) corpo)` | itera su lista | `NIL` |
| `(loop for x in lst collect f(x))` | raccoglie risultati | lista |

> ⚠️ **`sort` è distruttivo:** usa sempre `(sort (copy-list lista) ...)` per non modificare l'originale.

[← Lezione 3](./Lezione-03-Funzioni.md) · [Home](./Home.md) · [Lezione 5 →](./Lezione-05-Hash-Table.md)
