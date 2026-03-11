# Lezione 1 — Il REPL e la Sintassi

> **Concetti:** parentesi, atomi, liste, notazione prefissa, valutazione  
> **Tempo stimato:** 45 minuti

← [Home](./Home.md) · [Lezione 2 →](./Lezione-02-Variabili-e-Dati.md)

---

## 1.1 — Il REPL: il tuo laboratorio interattivo

Lisp nasce nel 1958 e introduce il **REPL** (Read-Eval-Print Loop): scrivi un'espressione, Lisp la valuta e stampa il risultato immediatamente. È il modo più efficace per imparare.

```bash
# Avvia SBCL
$ sbcl

# Vedrai:
This is SBCL 2.x.x
*
```

Il `*` è il prompt. Prova subito:

```lisp
* (+ 1 2)
3

* (* 3 4)
12

;; Le espressioni si annidano liberamente
* (+ (* 2 3) (- 10 4))
12

;; Una stringa
* "ciao"
"ciao"

;; Esci con:
* (quit)
```

> 💡 **Nota:** In Lisp l'operatore viene **prima** degli operandi: `(+ 1 2)` non `1 + 2`.  
> Questa regola vale per tutto — funzioni, operatori, macro — una sola regola per tutto il linguaggio.

---

## 1.2 — Atomi e Liste

In Lisp esistono solo due tipi fondamentali di espressioni: gli **atomi** e le **liste**.

```lisp
;; ATOMI: valori indivisibili
42          ; numero intero
3.14        ; virgola mobile
"ciao"      ; stringa
T           ; vero (true)
NIL         ; falso E lista vuota
:nome       ; keyword (simbolo con :)
variabile   ; simbolo (nome di variabile o funzione)

;; LISTE: sequenze tra parentesi
(1 2 3)             ; lista di numeri
("a" "b" "c")       ; lista di stringhe
(:nome "Mario")     ; lista mista
()                  ; lista vuota = NIL
```

> 💡 **Le keyword** (simboli che iniziano con `:`) si valutano da sole: `:pdf` vale `:pdf`, non cerca nessuna variabile chiamata `pdf`. In CV Engine le usiamo ovunque: `:it-support`, `:normal`, `:pdf`.

---

## 1.3 — Valutazione: come Lisp legge il codice

Quando Lisp vede una lista come `(+ 1 2)`:

1. Il **primo elemento** è il nome della funzione: `+`
2. Gli **altri elementi** sono gli argomenti: `1` e `2`
3. Chiama la funzione con quegli argomenti e restituisce il risultato

```lisp
* (list 1 2 3)          ; crea una lista
(1 2 3)

* (length (list 1 2 3)) ; lunghezza
3

;; car = primo elemento, cdr = resto della lista
* (car (list 10 20 30))
10

* (cdr (list 10 20 30))
(20 30)

;; cons aggiunge un elemento in testa
* (cons 0 (list 1 2 3))
(0 1 2 3)
```

> 💡 **Homoiconicità:** In Lisp il codice e i dati hanno la stessa struttura (liste). Puoi trattare il codice come dato — è la fonte del potere delle macro Lisp.

---

## 1.4 — Il primo file: `hello_cv.lisp`

Crea un file `hello_cv.lisp`:

```lisp
;;;; hello_cv.lisp — primo programma

;; defun definisce una funzione
(defun saluta-cv (nome)
  (format t "Benvenuto in CV Engine, ~A!~%" nome))

(saluta-cv "Mario")
```

Carica ed esegui:

```bash
$ sbcl --load hello_cv.lisp
Benvenuto in CV Engine, Mario!

;; Oppure dal REPL interattivo:
* (load "hello_cv.lisp")
```

---

## ✏ Esercizi

### Esercizio 1 — Il REPL come calcolatrice

Apri il REPL con `sbcl` e prova:

1. Calcola 2⁸ usando solo Lisp: `(* 2 2 2 2 2 2 2 2)`
2. Trova la lunghezza di una lista con 5 nomi di CV: `(length (list "cv1" "cv2" "cv3" "cv4" "cv5"))`
3. Estrai il primo elemento con `(car ...)`
4. Crea una lista con i 3 formati di CV Engine: `(list :pdf :zola :cv-ats)`

### Esercizio 2 — Il tuo primo `defun`

Crea `hello_cv.lisp` e scrivi:

1. Una funzione `(descrivi-formato fmt)` che stampa `"Il formato X genera un file Y"`:
   - `:pdf` → `"Il formato PDF genera un file .pdf"`
   - `:zola` → `"Il formato Zola genera un file .md"`
   - `:cv-ats` → `"Il formato ATS genera un file .txt"`

2. Suggerimento: usa `cond`:
   ```lisp
   (cond ((eq fmt :pdf)    "...")
         ((eq fmt :zola)   "...")
         (t                "formato sconosciuto"))
   ```

---

## 📌 Takeaway

| Concetto | Sintassi |
|----------|----------|
| Espressione | `(funzione arg1 arg2)` |
| Atomi | numeri, stringhe, simboli, keyword (`:k`), `T`, `NIL` |
| Lista | `(list a b c)` oppure `'(a b c)` |
| Primo elemento | `(car lista)` |
| Resto | `(cdr lista)` |
| Aggiungi in testa | `(cons x lista)` |
| Output | `(format t "~A~%" valore)` |

← [Home](./Home.md) · [Lezione 2 →](./Lezione-02-Variabili-e-Dati.md)
