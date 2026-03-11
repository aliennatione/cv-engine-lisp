# Lezione 3 — Funzioni

> **Concetti:** `defun`, condizionali, `&key`, `&optional`, `lambda`, `#'`, predicati  
> **File del progetto:** [`core/validator.lisp`](../../core/validator.lisp)  
> **Tempo stimato:** 60 minuti

[← Lezione 2](./Lezione-02-Variabili-e-Dati.md) · [Home](./Home.md) · [Lezione 4 →](./Lezione-04-Liste-e-HOF.md)

---

## 3.1 — Definire funzioni: `defun`

`defun` è il costrutto fondamentale per definire funzioni. Ogni funzione Lisp restituisce il valore dell'**ultima espressione valutata** — non c'è `return`.

```lisp
;; Sintassi
(defun nome-funzione (parametri)
  "Docstring opzionale — descrive la funzione."
  corpo)

;; Esempio da optimizer.lisp
(defun clean-bullet (bullet)
  "Pulisce un bullet point: rimuove spazi, normalizza punteggiatura."
  (let ((trimmed (string-trim '(#\Space #\Tab #\Newline) bullet)))
    ;; if restituisce uno dei due rami — è il valore finale della funzione
    (if (and (> (length trimmed) 0)
             (char= (char trimmed (1- (length trimmed))) #\.))
        (subseq trimmed 0 (1- (length trimmed)))  ; rimuove il punto finale
        trimmed)))

* (clean-bullet "  Gestione ticket.  ")
"Gestione ticket"
```

> 💡 **Valori di ritorno impliciti:** Non esiste `return`. La funzione restituisce automaticamente il valore dell'ultima espressione. In `clean-bullet` il valore restituito è il risultato dell'`if`.

---

## 3.2 — Condizionali: `if`, `when`, `unless`, `cond`, `case`

```lisp
;; if: (if condizione allora altrimenti)
(if (> 5 3)
    "cinque è maggiore"    ; ramo vero
    "tre è maggiore")      ; ramo falso

;; when: solo il ramo vero (nessun else)
(when verbose
  (format t "Pipeline avviata~%"))

;; unless: solo il ramo falso (= "if not")
(unless (pandoc-available-p)
  (error "Pandoc non trovato!"))

;; cond: catena di condizioni (come if-elif-else)
(cond
  ((eq format :pdf)    (format-pdf data))
  ((eq format :zola)   (format-zola data))
  ((eq format :cv-ats) (format-ats data))
  (t (error "Formato sconosciuto")))  ; t = default

;; case: dispatch su valori (come switch)
(case livello
  (:short  2)
  (:normal 3)
  (:full   nil)
  (otherwise (error "Livello non valido")))
```

---

## 3.3 — Parametri opzionali: `&key` e `&optional`

Common Lisp supporta parametri con nome (keyword) e opzionali con default — usati estensivamente in CV Engine.

```lisp
;; &key: parametri con nome, ordine libero, con default
(defun generate-cv (profile format
                    &key (template :professional)
                         (level    :normal)
                         (verbose  nil))
  ; corpo...
  )

;; Tutte queste chiamate sono valide:
(generate-cv :it-support :pdf)
(generate-cv :it-support :pdf :level :short)
(generate-cv :it-support :pdf :verbose t :template :modern)

;; &optional: parametri posizionali opzionali
(defun separator (&optional (char #\-) (width 60))
  (make-string width :initial-element char))

* (separator)          ; → "----...----"  (60 trattini, default)
* (separator #\= 40)   ; → "====...===="  (40 uguale, personalizzato)
```

---

## 3.4 — Funzioni anonime: `lambda`

`lambda` crea una funzione senza nome. È fondamentale per passare funzioni come argomenti — il cuore della programmazione funzionale.

```lisp
;; Sintassi: (lambda (parametri) corpo)

;; Funzione anonima che raddoppia un numero
* ((lambda (x) (* x 2)) 5)
10

;; Più spesso: passata come argomento ad altre funzioni
* (mapcar (lambda (n) (* n n)) '(1 2 3 4 5))
(1 4 9 16 25)

;; Da scoring.lisp — lambda dentro mapcar dentro reduce
(defun score-tags (tags sector)
  (reduce #'+
          (mapcar (lambda (tag) (keyword-weight tag sector))
                  tags)
          :initial-value 0))
```

> 💡 **`#'nome`** è la sintassi per "passa questa funzione come valore".
>
> | Scrittura | Significato |
> |-----------|-------------|
> | `+` | cerca il *valore* della variabile `+` |
> | `#'+` | prende la *funzione* chiamata `+` ✓ |
>
> Regola pratica: quando passi una funzione come argomento, usa `#'`.

---

## 3.5 — Predicati e convenzioni di naming

Le funzioni che restituiscono vero/falso si chiamano **predicati** e per convenzione terminano con `-p`:

```lisp
;; Da validator.lisp
(defun valid-experience-p (exp)
  "T se l'esperienza ha titolo e almeno un bullet."
  (and (cdr (assoc :title exp))
       (cdr (assoc :bullets exp))))

;; Da cv_pdf.lisp
(defun pandoc-available-p ()
  "T se pandoc è installato nel sistema."
  (ignore-errors
    (zerop (nth-value 2
             (uiop:run-program '("pandoc" "--version")
                               :ignore-error-status t)))))

;; Uso naturale con unless/when:
(unless (valid-experience-p exp)
  (format t "Esperienza incompleta, saltata~%"))
```

---

## ✏ Esercizi

### Esercizio 5 — Funzioni di accesso per `data.lisp`

Crea `helpers.lisp`:

```lisp
;; 1. Restituisce il nome dai dati personali
(defun get-name ()
  (cdr (assoc :name *personal-info*)))

;; 2. Restituisce l'email
(defun get-email () ...)

;; 3. Titolo di una esperienza
(defun exp-title (exp)
  (cdr (assoc :title exp)))

;; 4. Bullet di una esperienza
(defun exp-bullets (exp) ...)
```

Testa nel REPL:
```lisp
(load "data.lisp")
(load "helpers.lisp")
(exp-title (first *experiences*))
```

### Esercizio 6 — Predicati di validazione

Aggiungi a `helpers.lisp`:

```lisp
;; 1. T se *personal-info* ha :github non nil
(defun has-github-p () ...)

;; 2. T se la skill ha livello >= 4
(defun senior-skill-p (skill) ...)

;; 3. T se l'esperienza è quella corrente (:current . T)
(defun current-job-p (exp) ...)
```

Testa:
```lisp
;; Quante skill sono "senior"?
(length (remove-if-not #'senior-skill-p *skills*))
```

---

## 📌 Takeaway

| Concetto | Sintassi | Note |
|----------|----------|------|
| Definisci funzione | `(defun f (a b) corpo)` | restituisce l'ultima espressione |
| If-else | `(if c allora altrimenti)` | |
| Solo-se | `(when c corpo)` / `(unless c corpo)` | |
| Switch | `(case x (:k v) (otherwise d))` | |
| Parametri opzionali | `&key (param default)` | ordine libero |
| Funzione anonima | `(lambda (x) corpo)` | |
| Riferimento funzione | `#'nome` | per passarla come argomento |
| Predicati | `(defun valido-p (x) ...)` | convenzionalmente terminano con `-p` |

[← Lezione 2](./Lezione-02-Variabili-e-Dati.md) · [Home](./Home.md) · [Lezione 4 →](./Lezione-04-Liste-e-HOF.md)
