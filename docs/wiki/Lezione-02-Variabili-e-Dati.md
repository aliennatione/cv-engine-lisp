# Lezione 2 — Variabili e Strutture Dati

> **Concetti:** `defparameter`, `let`/`let*`, alist, `assoc`, `cdr`  
> **File del progetto:** [`data.lisp`](../../data.lisp)  
> **Tempo stimato:** 60 minuti

[← Lezione 1](./Lezione-01-REPL-e-Sintassi.md) · [Home](./Home.md) · [Lezione 3 →](./Lezione-03-Funzioni.md)

---

## 2.1 — Variabili globali: `defparameter`

`defparameter` crea una variabile globale dinamica. La convenzione Lisp usa gli **\*earmuffs\*** (asterischi) per le variabili globali — è solo stile, ma la comunità la rispetta sempre.

```lisp
;; Sintassi: (defparameter *nome* valore)

(defparameter *nome-app* "CV Engine")
(defparameter *versione* 2)
(defparameter *formati* (list :pdf :zola :cv-ats))

;; Accedi al valore usando il nome
* *nome-app*
"CV Engine"

;; Modifica con setf
* (setf *versione* 3)
* *versione*
3
```

> **`defparameter` vs `defvar`**
> - `defparameter` → rivaluta sempre il valore al ricaricamento del file ✓
> - `defvar` → assegna solo se la variabile non esiste già
>
> Per i dati del CV usiamo `defparameter`: vogliamo sempre i dati aggiornati.

---

## 2.2 — Variabili locali: `let` e `let*`

`let` crea variabili locali visibili solo all'interno del suo corpo.

```lisp
;; let: variabili parallele (non si vedono tra loro)
(let ((nome "Mario")
      (eta  30))
  (format t "~A ha ~A anni~%" nome eta))

;; let*: variabili sequenziali (ognuna può usare le precedenti)
(let* ((nome    "Mario")
       (saluto  (format nil "Ciao, ~A!" nome)))  ; usa nome!
  (format t "~A~%" saluto))

;; DIFFERENZA CHIAVE:
;; let  → (a ...) (b ...) NON si vedono tra loro
;; let* → (a ...) (b usa-a) è permesso
```

> 💡 **Scope lessicale:** Le variabili `let` esistono solo dentro le parentesi di quel `let`. Quando Lisp "chiude" quella parentesi, la variabile sparisce — nessun effetto collaterale indesiderato.

---

## 2.3 — Association List (alist): la struttura dati di CV Engine

Una **alist** è una lista di coppie `(chiave . valore)`. È la struttura dati principale di CV Engine — ogni record del CV è una alist.

```lisp
;; Creare una alist
;; La virgoletta ' dice: "non valutare, trattala come dato puro"
(defparameter *persona*
  '((:nome  . "Mario Rossi")
    (:email . "mario@email.com")
    (:citta . "Milano")))

;; Accedere a un campo con assoc
;; assoc restituisce la COPPIA trovata, non il valore
* (assoc :nome *persona*)
(:NOME . "Mario Rossi")

;; Per ottenere il valore, usiamo cdr
* (cdr (assoc :nome *persona*))
"Mario Rossi"

;; Pattern standard (usato ovunque in CV Engine):
(cdr (assoc :chiave mia-alist))

;; Aggiungere un campo (non modifica l'originale!)
* (cons '(:github . "github.com/mario") *persona*)
((:GITHUB . "github.com/mario") (:NOME . "Mario Rossi") ...)
```

> 💡 **La virgoletta `'`** è abbreviazione di `(quote ...)` e dice a Lisp: *"Non valutare questa lista, trattala come dato puro."*  
> Senza virgoletta, `'(:nome . "Mario")` sarebbe valutato come chiamata di funzione `:nome` e darebbe errore.

---

## 2.4 — `data.lisp`: analisi riga per riga

Apri [`data.lisp`](../../data.lisp) — ogni sezione usa la stessa struttura: `defparameter` con una lista di alist.

```lisp
;; ── Dati personali: alist semplice ────────────────────────────
(defparameter *personal-info*
  '((:name    . "Mario Rossi")
    (:email   . "mario.rossi@email.com")
    (:phone   . "+39 333 1234567")
    (:city    . "Milano, Italia")
    (:github  . "github.com/mariorossi")
    (:summary . "Professionista versatile...")))

;; ── Esperienze: lista di alist ────────────────────────────────
;; Ogni esperienza è essa stessa una alist.
;; :bullets è una lista di stringhe (non una coppia semplice).
(defparameter *experiences*
  '(((:title   . "IT Support Specialist")
     (:company . "Acme Srl")
     (:start   . "2021-03")
     (:end     . "2024-12")
     (:tags    . (:it-support :networking :helpdesk))  ; lista di keyword
     (:bullets . ("Gestione ticket helpdesk"           ; lista di stringhe
                  "Configurazione reti LAN/WAN"
                  "Supporto utenti remoti")))))

;; ── Come leggere i dati ───────────────────────────────────────

;; Nome dalla prima esperienza:
(cdr (assoc :title (first *experiences*)))
;; → "IT Support Specialist"

;; Lista dei bullet:
(cdr (assoc :bullets (first *experiences*)))
;; → ("Gestione ticket helpdesk" "Configurazione reti LAN/WAN" ...)

;; Primo bullet:
(first (cdr (assoc :bullets (first *experiences*))))
;; → "Gestione ticket helpdesk"
```

---

## ✏ Esercizi

### Esercizio 3 — Modifica `data.lisp` con i tuoi dati

Apri `data.lisp` e:

1. Modifica `*personal-info*`: cambia nome, email, città
2. Aggiungi una terza esperienza in `*experiences*` copiando la struttura esistente
3. Aggiungi una skill a `*skills*`:
   ```lisp
   ((:name . "Git") (:level . 4) (:category . :tecnico) (:tags . (:it-support)))
   ```
4. Nel REPL verifica:
   ```lisp
   (load "data.lisp")
   (cdr (assoc :name *personal-info*))
   ```

### Esercizio 4 — Naviga la struttura alist

Nel REPL, dopo `(load "data.lisp")`:

```lisp
;; 1. Titolo della prima esperienza
(cdr (assoc :title (first *experiences*)))

;; 2. Conta le esperienze
(length *experiences*)

;; 3. Bullet della prima esperienza
(cdr (assoc :bullets (first *experiences*)))

;; 4. Primo bullet
(first (cdr (assoc :bullets (first *experiences*))))

;; 5. Tutte le skill di categoria :tecnico
(remove-if-not
  (lambda (s) (eq (cdr (assoc :category s)) :tecnico))
  *skills*)
```

---

## 📌 Takeaway

| Concetto | Sintassi | Uso in CV Engine |
|----------|----------|------------------|
| Variabile globale | `(defparameter *x* val)` | `*personal-info*`, `*skills*` |
| Variabili locali | `(let ((a 1) (b 2)) ...)` | in ogni funzione |
| Variabili dipendenti | `(let* ((a 1) (b (f a))) ...)` | in `run-pipeline` |
| Alist | `'((:k . v) (:k2 . v2))` | ogni record del CV |
| Leggi campo | `(cdr (assoc :k alist))` | pattern usato ovunque |
| Modifica var | `(setf *x* nuovo-val)` | aggiornamenti runtime |

[← Lezione 1](./Lezione-01-REPL-e-Sintassi.md) · [Home](./Home.md) · [Lezione 3 →](./Lezione-03-Funzioni.md)
