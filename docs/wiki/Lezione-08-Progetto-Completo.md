# Lezione 8 — Progetto Completo: Estendi CV Engine

> **Concetti:** package, ASDF, macro, 5 estensioni pratiche  
> **File del progetto:** [`package.lisp`](../../package.lisp), [`cv-engine.asd`](../../cv-engine.asd)  
> **Tempo stimato:** 90 minuti

[← Lezione 7](./Lezione-07-IO-e-Stringhe.md) · [Home](./Home.md) · [Appendice →](./Appendice-Quick-Reference.md)

---

## 8.1 — Package e Namespace

I package in Common Lisp sono **namespace** che organizzano i simboli e controllano cosa è visibile dall'esterno.

```lisp
;; package.lisp — definisce il namespace del progetto
(defpackage :cv-engine
  (:use :cl          ; importa Common Lisp standard
        :uiop)       ; importa UIOP (portability layer)
  (:export           ; rende questi simboli accessibili dall'esterno
   #:generate-cv
   #:describe-profiles
   #:*personal-info*
   #:*experiences*))

;; in-package: attiva il package corrente (necessario in ogni file)
(in-package :cv-engine)

;; Dal REPL, due modi di usare il package:
(asdf:load-system :cv-engine)
(in-package :cv-engine)            ; cambia package corrente
(generate-cv :it-support :cv-ats)  ; simbolo non qualificato

;; Oppure dal package :cl-user (default):
(cv-engine:generate-cv :it-support :cv-ats)  ; simbolo qualificato
```

> 💡 **`#:simbolo` vs `:simbolo`:** nella lista `:export`, `#:generate-cv` crea un simbolo *uninterned* (senza package). È la convenzione corretta per export — evita ambiguità.

---

## 8.2 — ASDF: il build system di Common Lisp

`cv-engine.asd` definisce l'ordine di caricamento. ASDF garantisce che ogni file venga caricato solo dopo le sue dipendenze.

```lisp
;; cv-engine.asd
(asdf:defsystem "cv-engine"
  :description "Generatore di CV modulare in Common Lisp"
  :version "2.0.0"
  :depends-on (:uiop)
  :components
  ((:file "package")             ; 1. sempre primo
   (:file "data"
    :depends-on ("package"))     ; 2. dati
   (:module "core"
    :depends-on ("package" "data")
    :components
    ((:file "keywords")          ; 3a. keywords (nessuna dipendenza interna)
     (:file "scoring"
      :depends-on ("keywords"))  ; 3b. scoring dipende da keywords
     (:file "formatter"
      :depends-on ("keywords" "scoring" "optimizer" "summarizer"))))))

;; Comandi REPL
(asdf:load-system :cv-engine)            ; carica (solo modifiche)
(asdf:load-system :cv-engine :force t)   ; forza ricaricamento completo
```

**Come aggiungere un nuovo modulo:**

1. Crea il file (es. `core/tagger.lisp`)
2. Aggiungi `(:file "tagger" :depends-on ("scoring"))` nel modulo `core`
3. `(asdf:load-system :cv-engine :force t)` per ricaricare

---

## 8.3 — Un assaggio di Macro

Le **macro** sono il superpotere di Lisp: trasformano codice in codice a tempo di compilazione, permettendo di creare nuova sintassi e DSL.

```lisp
;; Esempio: macro per definire profili in modo conciso
(defmacro defprofile (name sector &rest options)
  "Macro DSL: definisce un profilo con sintassi compatta.
   Uso: (defprofile :dev-web :programmazione :min-skill-level 3)"
  ;; Il backtick ` costruisce un template di codice
  ;; La virgola , inserisce valori nel template
  `(setf (gethash ,name *profiles*)
         (list (cons :sector ,sector)
               ,@(loop for (k v) on options by #'cddr
                       collect `(cons ,k ,v)))))

;; Con la macro, sintassi compatta:
(defprofile :dev-web :programmazione :min-skill-level 3)

;; È equivalente a scrivere:
(setf (gethash :dev-web *profiles*)
      (list (cons :sector :programmazione)
            (cons :min-skill-level 3)))

;; Puoi vedere cosa genera una macro con macroexpand-1:
* (macroexpand-1 '(defprofile :test :generico :min-skill-level 2))
```

> ⚠️ **Le macro sono avanzate.** Per ora basta sapere che esistono e cosa fanno. Studia `defmacro` dopo aver solidificato il resto del linguaggio.  
> Risorsa: *On Lisp* di Paul Graham (gratuito online).

---

## 8.4 — Le 5 Estensioni: progetto finale

Hai tutti gli strumenti. Scegli una o più estensioni da implementare.

### 🔵 Estensione A — Formato HTML standalone

**Obiettivo:** generare un `.html` completo senza dipendere da Pandoc.

```
File da creare: formats/cv_html.lisp
Funzione: (format-html data template output-path)
Modifica: validator.lisp → aggiungi :html a *valid-formats*
Modifica: formatter.lisp → aggiungi caso :html nel dispatch
Test: sbcl --script cv.lisp -- --format=html --template=modern
```

**Suggerimento:** riusa `render-html-document` da `cv_pdf.lisp` — genera già HTML completo.

---

### 🟢 Estensione B — Statistiche con `--stats`

**Obiettivo:** aggiungere il flag `--stats` che stampa un report invece di generare il CV.

```
Modifica: cv.lisp → aggiungi (flag-present-p args "--stats")
Nuovo: (defun print-cv-stats (sector) ...)

Stampa:
  • Anni di esperienza totali
  • Skill per categoria con livello medio
  • Top 5 keyword per settore (score-tags su ogni tag)
  • Confronto punteggi tra profili disponibili
```

**Suggerimento per anni di esperienza:**
```lisp
;; Parsing semplice della data "YYYY-MM"
(defun parse-year (date-str)
  (parse-integer (subseq date-str 0 4)))
```

---

### 🟡 Estensione C — Supporto multi-lingua

**Obiettivo:** aggiungere `--lang=it|en` per CV in inglese.

```
File da creare: core/i18n.lisp
```

```lisp
(defparameter *strings*
  (let ((ht (make-hash-table :test #'equal)))
    (setf (gethash '(:it :experiences) ht) "Esperienze Lavorative")
    (setf (gethash '(:en :experiences) ht) "Work Experience")
    (setf (gethash '(:it :skills)      ht) "Competenze")
    (setf (gethash '(:en :skills)      ht) "Skills")
    ht))

(defun tr (key lang)
  "Traduce una chiave nella lingua specificata."
  (or (gethash (list lang key) *strings*)
      (gethash (list :it key) *strings*)  ; fallback italiano
      (symbol-name key)))
```

Modifica `cv_ats.lisp` e `zola.lisp` per usare `(tr :experiences lang)` invece di stringhe hardcoded.

---

### 🟠 Estensione D — Override settore da CLI

**Obiettivo:** `--sector=it-support` sovrascrive il settore del profilo scelto.

```lisp
;; In cv.lisp, parse del nuovo parametro:
(parse-arg args "--sector" nil)

;; In formatter.lisp, aggiungi :override-sector a run-pipeline:
(defun run-pipeline (profile-config &key level verbose override-sector)
  (let* ((sector (or override-sector
                     (cdr (assoc :sector profile-config))))
         ...)))
```

**Uso:**
```bash
# Vedi come cambia il ranking usando il settore educazione sul profilo generico
sbcl --script cv.lisp -- --profile=generico --sector=educazione --format=cv-ats
```

---

### 🔴 Estensione E — Template engine Lisp nativo

**Obiettivo:** rimpiazzare i template Mustache con template Lisp puri (s-expression).

```
File da creare: core/template_engine.lisp
```

L'idea: i template sono file `.lisp` che restituiscono una struttura dati, non HTML. Il motore li valuta con i dati del CV come contesto:

```lisp
;; templates/professional.lisp — template come s-expression
`(html
  (head (title ,(get-field :name data)))
  (body
   (h1 ,(get-field :name data))
   (p  ,(get-field :summary data))
   (ul ,@(mapcar (lambda (e) `(li ,(get-field :title e)))
                 (get-field :experiences data)))))
```

Scrivi una funzione `(sexp->html node)` che converte ricorsivamente questa struttura in HTML.

---

## 8.5 — Risorse per continuare

### Libri (gratuiti online)

| Libro | Link | Livello |
|-------|------|---------|
| **Practical Common Lisp** — Peter Seibel | [gigamonkeys.com](http://www.gigamonkeys.com/book/) | Principiante → Intermedio |
| **Common Lisp: A Gentle Introduction** — Touretzky | PDF gratuito | Principiante |
| **On Lisp** — Paul Graham | [paulgraham.com](http://www.paulgraham.com/onlisp.html) | Avanzato (macro) |
| **Land of Lisp** — Conrad Barski | — | Principiante (illustrato) |

### Strumenti

- **SLIME / SLY** — integrazione REPL per Emacs (ambiente professionale)
- **Quicklisp** — gestore pacchetti: `(ql:quickload :cl-json)`
- **Portacle** — IDE all-in-one Windows/Mac/Linux

### Librerie utili

- `cl-ppcre` — espressioni regolari
- `alexandria` — utility standard
- `cl-json` — JSON
- `dexador` — HTTP client
- `cl-who` — generazione HTML con s-expression

---

## 📌 Takeaway finale

Hai completato il percorso. I concetti coperti nell'intero corso:

| Area | Concetti |
|------|----------|
| **Sintassi** | s-expression, atomi, liste, notazione prefissa |
| **Dati** | `defparameter`, `let`/`let*`, alist, hash-table |
| **Funzioni** | `defun`, `lambda`, `#'`, `&key`, predicati |
| **Paradigma funzionale** | `mapcar`, `remove-if`, `reduce`, `sort` |
| **I/O** | `format`, `with-open-file`, `error`/`handler-case` |
| **Architettura** | package, ASDF, pipeline funzionale, funzioni pure |
| **Avanzato** | macro, DSL, template engine |

**Il prossimo passo:** leggi *Practical Common Lisp* (gratuito su gigamonkeys.com) — è il miglior libro per consolidare tutto quanto.

[← Lezione 7](./Lezione-07-IO-e-Stringhe.md) · [Home](./Home.md) · [Appendice →](./Appendice-Quick-Reference.md)
