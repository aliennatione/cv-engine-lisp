# Lezione 5 — Hash Table e Strutture Dati Avanzate

> **Concetti:** `make-hash-table`, `gethash`, `setf`, `loop` su hash-table, `remove-duplicates`  
> **File del progetto:** [`core/keywords.lisp`](../../core/keywords.lisp), [`profiles/profiles.lisp`](../../profiles/profiles.lisp)  
> **Tempo stimato:** 60 minuti

[← Lezione 4](./Lezione-04-Liste-e-HOF.md) · [Home](./Home.md) · [Lezione 6 →](./Lezione-06-Pipeline-Funzionale.md)

---

## 5.1 — Hash Table: dizionari in Common Lisp

Una hash table è una struttura dati chiave/valore con accesso O(1). In CV Engine la usiamo per il dizionario delle keyword per settore e per il registro dei profili.

```lisp
;; Crea una hash table
;; :test specifica come confrontare le chiavi
(defparameter *tabella*
  (make-hash-table :test #'equal))

;; Scrivi con setf + gethash
(setf (gethash :pdf *tabella*) "Portable Document Format")
(setf (gethash :zola *tabella*) "Markdown per Zola SSG")

;; Leggi con gethash
;; Restituisce due valori: (values valore trovato?)
* (gethash :pdf *tabella*)
"Portable Document Format"
T

;; Valore di default se la chiave non esiste
* (gethash :xyz *tabella* "non trovato")
"non trovato"
NIL

;; Rimuovi una chiave
(remhash :pdf *tabella*)

;; Numero di chiavi
(hash-table-count *tabella*)
```

> **`:test #'equal` vs `:test #'eq`**
> - `#'eq` → confronta per identità (puntatori in memoria)
> - `#'equal` → confronta per valore — funziona con stringhe e simboli ✓
> - `#'eql` → default, funziona bene con numeri e simboli keyword
>
> Per chiavi keyword (`:pdf`, `:zola`) usa `#'equal` per sicurezza.

---

## 5.2 — `keywords.lisp`: il dizionario dei settori

Analizza [`core/keywords.lisp`](../../core/keywords.lisp): usa una hash table dove ogni chiave è un settore e ogni valore è una alist di pesi.

```lisp
;; Pattern "costruttore con let"
;; La hash table viene costruita dentro un let e restituita
(defparameter *sector-keywords*
  (let ((table (make-hash-table :test #'equal)))

    (setf (gethash :it-support table)
          '((:it-support  . 10)
            (:helpdesk    . 9)
            (:networking  . 8)
            (:linux       . 8)
            (:windows     . 7)))

    (setf (gethash :educazione table)
          '((:educazione  . 10)
            (:sociale     . 9)
            (:comunicazione . 8)))

    table))  ; ← let restituisce la tabella costruita

;; Funzioni di accesso
(defun get-sector-weights (sector)
  ;; or: restituisce il primo valore non-NIL
  (or (gethash sector *sector-keywords*)
      (gethash :generico *sector-keywords*)))  ; fallback

(defun keyword-weight (keyword sector)
  (let ((entry (assoc keyword (get-sector-weights sector))))
    (if entry (cdr entry) 0)))
```

> 💡 **Pattern let-come-costruttore:** La hash table viene costruita inline dentro `let` e poi restituita come valore di `defparameter`. È un pattern comune in Lisp: inizializza strutture dati complesse con espressioni, non con istruzioni imperativa.

---

## 5.3 — Iterare su hash table con `loop`

```lisp
;; Itera su tutte le chiavi
(loop for key being the hash-keys of *sector-keywords*
      collect key)
;; → (:IT-SUPPORT :EDUCAZIONE :GENERICO)

;; Itera su coppie chiave/valore
(loop for key being the hash-keys of *sector-keywords*
      for val = (gethash key *sector-keywords*)
      do (format t "Settore ~A: ~A keyword~%" key (length val)))

;; Da keywords.lisp
(defun available-sectors ()
  (loop for key being the hash-keys of *sector-keywords*
        collect key))
```

---

## 5.4 — `remove-duplicates`: deduplicazione avanzata

`optimizer.lisp` usa `remove-duplicates` con `:test` e `:key` per eliminare skill duplicate per nome:

```lisp
;; Base: rimuove duplicati per uguaglianza
* (remove-duplicates '(1 2 3 2 1))
(3 2 1)    ; mantiene l'ultimo (from-end nil di default)

;; :from-end t → mantiene il primo
* (remove-duplicates '(1 2 3 2 1) :from-end t)
(1 2 3)

;; :test → funzione di uguaglianza personalizzata
* (remove-duplicates '("linux" "Linux" "LINUX")
                     :test #'string-equal)
("LINUX")

;; Da optimizer.lisp — deduplicazione skill per nome
(defun deduplicate-skills (skills)
  (remove-duplicates skills
                     :test #'string-equal
                     :key  (lambda (s) (cdr (assoc :name s)))
                     :from-end t))   ; mantiene la prima occorrenza
```

---

## ✏ Esercizi

### Esercizio 9 — Aggiungi il settore `:dev-web`

Apri [`core/keywords.lisp`](../../core/keywords.lisp) e aggiungi:

```lisp
(setf (gethash :dev-web table)
      '((:programmazione . 10)
        (:web            . 9)
        (:linux          . 6)
        (:comunicazione  . 4)
        (:teamwork       . 3)))
```

Testa nel REPL:
```lisp
(load "core/keywords.lisp")
(get-sector-weights :dev-web)          ; → la tua alist
(keyword-weight :programmazione :dev-web)  ; → 10
(available-sectors)                    ; → include :dev-web
```

### Esercizio 10 — Statistiche del CV

Scrivi `(cv-stats)` che stampa:

```lisp
(defun cv-stats ()
  ;; 1. Numero esperienze
  (format t "Esperienze: ~A~%" (length *experiences*))

  ;; 2. Skill per categoria
  (let ((categorie (remove-duplicates
                    (mapcar (lambda (s) (cdr (assoc :category s))) *skills*))))
    (dolist (cat categorie)
      (let ((n (length (remove-if-not
                        (lambda (s) (eq (cdr (assoc :category s)) cat))
                        *skills*))))
        (format t "  ~A: ~A skill~%" cat n))))

  ;; 3. Skill più alta
  (let ((top (first (sort (copy-list *skills*)
                          #'>
                          :key (lambda (s) (cdr (assoc :level s)))))))
    (format t "Skill top: ~A (livello ~A)~%"
            (cdr (assoc :name top))
            (cdr (assoc :level top)))))
```

---

## 📌 Takeaway

| Operazione | Sintassi |
|------------|----------|
| Crea hash table | `(make-hash-table :test #'equal)` |
| Scrivi | `(setf (gethash k ht) v)` |
| Leggi | `(gethash k ht)` / `(gethash k ht default)` |
| Elimina | `(remhash k ht)` |
| Dimensione | `(hash-table-count ht)` |
| Itera chiavi | `(loop for k being the hash-keys of ht collect k)` |
| Deduplica | `(remove-duplicates lst :test #'equal :key #'f)` |

[← Lezione 4](./Lezione-04-Liste-e-HOF.md) · [Home](./Home.md) · [Lezione 6 →](./Lezione-06-Pipeline-Funzionale.md)
