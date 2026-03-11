# Lezione 7 — I/O, Stringhe e Gestione Errori

> **Concetti:** `format`, `with-open-file`, stringhe, `error`/`handler-case`, `unwind-protect`  
> **File del progetto:** [`formats/cv_ats.lisp`](../../formats/cv_ats.lisp), [`formats/cv_pdf.lisp`](../../formats/cv_pdf.lisp)  
> **Tempo stimato:** 60 minuti

[← Lezione 6](./Lezione-06-Pipeline-Funzionale.md) · [Home](./Home.md) · [Lezione 8 →](./Lezione-08-Progetto-Completo.md)

---

## 7.1 — `format`: output potente e flessibile

`format` è la funzione di output principale di Common Lisp. Il primo argomento determina la destinazione:

| Destinazione | Effetto |
|---|---|
| `t` | stampa su stdout |
| `nil` | restituisce una stringa (non stampa) |
| `stream` | scrive sullo stream (file, buffer…) |
| `*error-output*` | scrive su stderr |

```lisp
;; format t → stampa su stdout
* (format t "Ciao ~A!~%" "Mario")
Ciao Mario!

;; format nil → restituisce una stringa
* (format nil "cv_~A.pdf" "it-support")
"cv_it-support.pdf"

;; Principali direttive:
;; ~A   → stampa "come sembra" (senza virgolette)
;; ~S   → stampa "come si legge" (con virgolette, escapata)
;; ~%   → newline
;; ~&   → newline solo se non già a inizio riga
;; ~{~} → itera su una lista
;; ~^   → termina l'iterazione all'ultimo elemento (separatore!)
;; ~(~) → converte in minuscolo

;; Esempi dal progetto:
(format t "Settore: ~A | Livello: ~A~%" sector level)

;; ~( abbassa maiuscole: :IT-SUPPORT → it-support
(format nil "cv_~(~A~).pdf" :it-support)
;; → "cv_it-support.pdf"

;; ~{~} itera, ~^ omette il separatore all'ultimo elemento
(format t "~{~A~^, ~}" '(:pdf :zola :cv-ats))
;; → "PDF, ZOLA, CV-ATS"

;; Padding: ~10A allinea a sinistra su 10 caratteri
(format t "~10A: ~A~%" "Nome" "Mario Rossi")
;; → "Nome      : Mario Rossi"
```

---

## 7.2 — I/O su file: `with-open-file`

`with-open-file` apre un file, esegue il corpo, e lo chiude automaticamente — anche in caso di errore.

```lisp
;; Scrittura su file
(with-open-file (stream "output.txt"
                        :direction :output
                        :if-exists :supersede       ; sovrascrive
                        :if-does-not-exist :create)
  (format stream "Prima riga~%")
  (format stream "Seconda riga~%"))

;; Lettura da file riga per riga
(with-open-file (stream "input.txt" :direction :input)
  (loop for line = (read-line stream nil nil)  ; nil = EOF value, nil = no error
        while line
        do (format t "~A~%" line)))

;; Lettura intera stringa (usato in cv_pdf.lisp per leggere i CSS)
(with-open-file (f css-path :direction :input)
  (let ((content (make-string (file-length f))))
    (read-sequence content f)
    content))

;; Opzioni :if-exists:
;; :supersede   → sovrascrive completamente ← usato in CV Engine
;; :append      → aggiunge in fondo al file
;; :error       → segnala errore se il file esiste (default)

;; Verifica se un file esiste:
(probe-file "cv.txt")   ; → pathname se esiste, NIL altrimenti
```

---

## 7.3 — Stringhe: operazioni principali

```lisp
;; Rimuovi caratteri agli estremi
* (string-trim '(#\Space #\Newline) "  ciao  ")
"ciao"

;; Maiuscolo / minuscolo
* (string-upcase "mario")    → "MARIO"
* (string-downcase "MARIO")  → "mario"

;; Concatena stringhe
* (concatenate 'string "cv_" "mario" ".pdf")
"cv_mario.pdf"

;; Sottostringa
* (subseq "cv_mario.pdf" 3 8)
"mario"

;; Lunghezza
* (length "ciao")
4

;; Accesso ai caratteri
* (char "ciao" 0)
#\c
* (char= #\c #\c)
T

;; Keyword → stringa
* (symbol-name :pdf)
"PDF"

;; Stringa → keyword (usato in validator.lisp per il CLI)
* (intern (string-upcase "pdf") :keyword)
:PDF
```

---

## 7.4 — Gestione errori: `error`, `handler-case`, `unwind-protect`

```lisp
;; error: segnala un errore (come throw in altri linguaggi)
(defun validate-format (format)
  (unless (member format '(:pdf :zola :cv-ats))
    (error "Formato non valido: ~A~%Disponibili: pdf, zola, cv-ats" format))
  format)

;; handler-case: cattura errori (come try/catch)
;; Da cv.lisp:
(handler-case
    (generate-cv profile format :level level)
  ;; cattura l'errore specifico
  (error (e)
    (format *error-output* "~%Errore: ~A~%~%" e)
    (sb-ext:exit :code 1)))

;; ignore-errors: esegui e ignora l'errore (restituisce NIL)
(ignore-errors
  (/ 10 0))   ; → NIL  invece di segnalare division-by-zero

;; unwind-protect: garantisce il cleanup anche in caso di errore
;; (come finally in Java/Python)
;; Da cv_pdf.lisp:
(let ((html-tmp "/tmp/cv_temp.html"))
  (unwind-protect
      (progn
        ;; codice principale — può fallire
        (html->pdf-via-pandoc html-tmp output-path))
    ;; cleanup — eseguito SEMPRE
    (when (probe-file html-tmp)
      (delete-file html-tmp))))
```

---

## ✏ Esercizi

### Esercizio 13 — Nuovo formato JSON

Crea `formats/cv_json.lisp`:

```lisp
(defun format-json (data output-path verbose)
  "Genera il CV in formato JSON."
  (flet ((write-cv (stream)
           (let ((personal (cdr (assoc :personal data))))
             (format stream "{~%")
             (format stream "  \"name\": ~S,~%"
                     (cdr (assoc :name personal)))
             (format stream "  \"email\": ~S,~%"
                     (cdr (assoc :email personal)))
             (format stream "  \"experiences\": [~%")
             (dolist (exp (cdr (assoc :experiences data)))
               (format stream "    {\"title\": ~S, \"company\": ~S},~%"
                       (cdr (assoc :title exp))
                       (cdr (assoc :company exp))))
             (format stream "  ]~%")
             (format stream "}~%"))))
    (if (null output-path)
        (write-cv *standard-output*)
        (with-open-file (s output-path :direction :output :if-exists :supersede)
          (write-cv s)))))
```

Aggiungi `:json` come formato valido in `validator.lisp` e `formatter.lisp`.

### Esercizio 14 — Gestione errori migliorata

In `cv.lisp`, aggiungi un controllo all'avvio:

```lisp
;; Verifica che data.lisp abbia almeno nome ed email
(defun check-data-completeness ()
  (unless (cdr (assoc :name *personal-info*))
    (error "data.lisp: *personal-info* manca del campo :name"))
  (unless *experiences*
    (warn "data.lisp: nessuna esperienza trovata — il CV sarà vuoto")))
```

---

## 📌 Takeaway

| Funzione | Uso |
|----------|-----|
| `(format t "~A~%" val)` | stampa su stdout |
| `(format nil "~A_~A" a b)` | costruisce una stringa |
| `(with-open-file (s path ...) ...)` | I/O su file con chiusura garantita |
| `(probe-file path)` | controlla se il file esiste |
| `(error "msg ~A" arg)` | segnala un errore |
| `(handler-case corpo (error (e) ...))` | cattura errori |
| `(ignore-errors corpo)` | ignora errori → `NIL` |
| `(unwind-protect corpo cleanup)` | garantisce cleanup |

[← Lezione 6](./Lezione-06-Pipeline-Funzionale.md) · [Home](./Home.md) · [Lezione 8 →](./Lezione-08-Progetto-Completo.md)
