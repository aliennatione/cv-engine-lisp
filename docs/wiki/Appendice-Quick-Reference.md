# Appendice — Quick Reference Common Lisp

> Tieni questa pagina aperta mentre lavori al progetto.

[← Lezione 8](./Lezione-08-Progetto-Completo.md) · [Home](./Home.md)

---

## Sintassi essenziale

```lisp
;; Variabili
(defparameter *x* 42)            ; globale (rivaluta sempre)
(defvar *y* 0)                   ; globale (assegna solo se non esiste)
(let ((a 1) (b 2)) ...)          ; locali parallele
(let* ((a 1) (b (+ a 1))) ...)   ; locali sequenziali
(setf *x* 99)                    ; modifica

;; Funzioni
(defun f (a b &key (c 0)) ...)   ; con parametri keyword
(defun g (&optional (x 1)) ...)  ; con parametri opzionali
(lambda (x) (* x 2))             ; funzione anonima
#'funzione                       ; riferimento a funzione

;; Condizionali
(if condizione allora altrimenti)
(when condizione corpo)
(unless condizione corpo)
(cond ((test1) expr1) ((test2) expr2) (t default))
(case variabile (:k1 v1) (:k2 v2) (otherwise default))

;; Iterazione
(dolist (x lista) corpo)
(dotimes (i 10) corpo)
(loop for x in lista collect (f x))
(loop for i from 1 to n do (f i))
(loop for k being the hash-keys of ht collect k)
```

---

## Liste

```lisp
;; Creazione
(list a b c)          ; crea lista
'(a b c)              ; lista letterale (non valutata)
(cons x lst)          ; aggiungi in testa → (x . lst)

;; Accesso
(car lst)             ; primo elemento (alias: first)
(cdr lst)             ; resto (alias: rest)
(nth n lst)           ; n-esimo (base 0)
(last lst)            ; ultimo elemento — restituisce una lista!

;; Operazioni
(length lst)          ; numero elementi
(append l1 l2)        ; concatena (non distruttivo)
(reverse lst)         ; inverte
(subseq lst 0 3)      ; sottosequenza
(copy-list lst)       ; copia (per sort!)
(member x lst)        ; cerca → resto della lista o NIL
```

---

## Association List (alist)

```lisp
;; Struttura
'((:chiave . valore) (:chiave2 . valore2))

;; Accesso
(assoc :k alist)                ; → coppia (:k . v) o NIL
(cdr (assoc :k alist))          ; → valore (pattern principale)

;; Costruzione
(cons '(:nuova . val) alist)    ; aggiunge in testa (non modifica)
(list (cons :k1 v1) (cons :k2 v2))  ; costruisce da zero
```

---

## Funzioni di ordine superiore

```lisp
(mapcar #'f lst)                          ; trasforma ogni elemento → nuova lista
(mapcar (lambda (x) ...) lst)             ; con funzione anonima
(remove-if #'pred lst)                    ; rimuovi se pred è T
(remove-if-not #'pred lst)                ; mantieni se pred è T
(reduce #'+ lst :initial-value 0)         ; aggrega → valore singolo
(sort (copy-list lst) #'>)                ; ordina ← SEMPRE copy-list!
(sort (copy-list lst) #'> :key #'f)       ; ordina per campo estratto da f
(find-if #'pred lst)                      ; primo che soddisfa pred
(count-if #'pred lst)                     ; conta quanti soddisfano
(remove-duplicates lst :test #'equal)     ; deduplica
(remove-duplicates lst :test #'equal :key #'f :from-end t)
```

---

## Hash Table

```lisp
(make-hash-table :test #'equal)           ; crea
(setf (gethash k ht) v)                  ; scrivi
(gethash k ht)                           ; leggi → (values v found?)
(gethash k ht "default")                 ; leggi con default
(remhash k ht)                           ; elimina
(hash-table-count ht)                    ; numero di chiavi
```

---

## Stringhe

```lisp
(string-trim '(#\Space #\Tab) str)        ; rimuovi caratteri agli estremi
(string-upcase str)                       ; MAIUSCOLO
(string-downcase str)                     ; minuscolo
(string= "a" "a")                         ; confronto case-sensitive
(string-equal "a" "A")                    ; confronto case-insensitive
(concatenate 'string "a" "b" "c")        ; unisci
(subseq str 0 3)                          ; sottostringa [0, 3)
(length str)                              ; lunghezza
(char str 0)                              ; carattere alla posizione n
(char= #\a #\a)                           ; confronto carattere
(symbol-name :pdf)                        ; keyword → stringa → "PDF"
(intern (string-upcase "pdf") :keyword)   ; stringa → keyword → :PDF
```

---

## Format: direttive principali

```lisp
;; Dove scrivere:
(format t ...)                 ; → stdout
(format nil ...)               ; → stringa
(format stream ...)            ; → stream (file, buffer...)

;; Direttive:
;; ~A    → stampa "come sembra" (leggibile)
;; ~S    → stampa "come si legge" (con virgolette, escapata)
;; ~%    → newline
;; ~&    → newline condizionale (solo se non già a inizio riga)
;; ~T    → tab
;; ~nA   → padding a sinistra su n caratteri
;; ~(~)  → converte in minuscolo
;; ~:@(~)→ converte in MAIUSCOLO
;; ~{~}  → itera su una lista: (format t "~{~A~^, ~}" '(1 2 3)) → "1, 2, 3"
;; ~^    → dentro ~{~}, termina all'ultimo elemento (per separatori)
;; ~[~]  → condizionale su numero: (format t "~[zero~;uno~;due~]" 1) → "uno"
```

---

## I/O e File

```lisp
;; Scrivi file
(with-open-file (s path :direction :output
                        :if-exists :supersede
                        :if-does-not-exist :create)
  (format s "contenuto~%"))

;; Leggi file riga per riga
(with-open-file (s path :direction :input)
  (loop for line = (read-line s nil nil)
        while line collect line))

;; Controlla esistenza
(probe-file "path.txt")         ; → pathname o NIL

;; Elimina file
(delete-file "path.txt")
```

---

## Gestione Errori

```lisp
(error "messaggio ~A" arg)                ; segnala errore
(warn  "avviso ~A" arg)                   ; avviso (non interrompe)
(assert condizione)                       ; assertion

;; Cattura errori
(handler-case (codice-rischioso)
  (error (e) (format t "Errore: ~A" e)))

;; Ignora errori → NIL
(ignore-errors codice)

;; Cleanup garantito (come finally)
(unwind-protect corpo-principale
  codice-cleanup)                         ; eseguito sempre
```

---

## Predicati utili

```lisp
(null x)       ; T se x è NIL
(atom x)       ; T se x non è una lista
(listp x)      ; T se x è una lista
(numberp x)    ; T se x è un numero
(stringp x)    ; T se x è una stringa
(symbolp x)    ; T se x è un simbolo
(keywordp x)   ; T se x è una keyword (:k)
(zerop x)      ; T se x = 0
(plusp x)      ; T se x > 0
(minusp x)     ; T se x < 0
(oddp x)       ; T se x è dispari
(evenp x)      ; T se x è pari
(eq a b)       ; T se a e b sono lo stesso oggetto (identità)
(equal a b)    ; T se a e b hanno lo stesso valore (strutturale)
(string= a b)  ; T se le stringhe sono uguali (case-sensitive)
```

---

## Package e ASDF

```lisp
;; Definisci package
(defpackage :nome
  (:use :cl :uiop)
  (:export #:funzione-pubblica #:*variabile-pubblica*))

;; Attiva package
(in-package :nome)

;; Carica sistema ASDF
(asdf:load-system :cv-engine)
(asdf:load-system :cv-engine :force t)    ; forza ricaricamento

;; Quicklisp
(ql:quickload :cl-json)                   ; installa e carica
```

---

## Cheat sheet: CV Engine patterns

```lisp
;; Leggi un campo da *personal-info*
(cdr (assoc :name *personal-info*))

;; Titolo della prima esperienza
(cdr (assoc :title (first *experiences*)))

;; Filtra skill per livello
(remove-if-not (lambda (s) (>= (cdr (assoc :level s)) 4)) *skills*)

;; Estrai tutti i titoli delle esperienze
(mapcar (lambda (e) (cdr (assoc :title e))) *experiences*)

;; Calcola lo score di un'esperienza per un settore
(score-experience (first *experiences*) :it-support)

;; Esegui la pipeline manualmente
(let* ((raw (assemble-raw-data))
       (opt (apply-optimizer raw))
       (sc  (apply-scoring opt :it-support))
       (sum (apply-summarizer sc :normal)))
  sum)

;; Genera un CV ATS su stdout
(generate-cv :it-support :cv-ats :level :short)
```

[← Lezione 8](./Lezione-08-Progetto-Completo.md) · [Home](./Home.md)
