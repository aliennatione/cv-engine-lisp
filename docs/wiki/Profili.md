# Come aggiungere nuovi profili

[← Home](./Home.md) · [Vedere anche: Formati →](./Formati.md)

---

## Aggiungere un profilo

I profili sono definiti in [`profiles/profiles.lisp`](../../profiles/profiles.lisp).  
Ogni profilo specifica il settore e il livello minimo delle skill da includere.

```lisp
;; In profiles/profiles.lisp, aggiungi nella hash table *profiles*:

(setf (gethash :dev-backend table)
      '((:sector          . :programmazione)
        (:min-skill-level . 3)            ; esclude skill di livello 1 e 2
        (:description     . "Profilo ottimizzato per ruoli Backend Developer")
        (:name            . "Backend Developer")))
```

Poi aggiungi il settore corrispondente in [`core/keywords.lisp`](../../core/keywords.lisp):

```lisp
(setf (gethash :programmazione table)
      '((:programmazione  . 10)
        (:linux           . 7)
        (:web             . 5)
        (:teamwork        . 3)))
```

### Testa il nuovo profilo

```bash
sbcl --script cv.lisp -- --profile=dev-backend --format=cv-ats --verbose
```

---

# Come aggiungere nuovi formati

---

## Struttura di un modulo formato

Ogni formato è un file in `formats/` che esporta una funzione con questa firma:

```lisp
(defun format-NOMEFMT (data template output-path verbose)
  "Genera il CV nel formato NOMEFMT."
  ...)
```

- `data` — alist con `:personal`, `:experiences`, `:skills`, `:education`, `:languages`
- `template` — keyword del template (`:professional`, `:modern`, `:classic`)
- `output-path` — stringa path file, oppure `nil` per stdout
- `verbose` — booleano

## Passi per aggiungere un formato

### 1. Crea il file `formats/cv_NOMEFMT.lisp`

```lisp
;;;; formats/cv_json.lisp — Output JSON

(in-package :cv-engine)

(defun format-json (data template output-path verbose)
  "Genera il CV in formato JSON."
  (declare (ignore template))  ; JSON non usa template visuale
  (when verbose (format t "[JSON] Generazione...~%"))

  (flet ((write-cv (stream)
           (let ((p (cdr (assoc :personal data))))
             (format stream "{~%")
             (format stream "  \"name\": ~S,~%"  (cdr (assoc :name p)))
             (format stream "  \"email\": ~S~%"  (cdr (assoc :email p)))
             (format stream "}~%"))))

    (if (null output-path)
        (write-cv *standard-output*)
        (with-open-file (s output-path
                           :direction :output
                           :if-exists :supersede
                           :if-does-not-exist :create)
          (write-cv s)))))
```

### 2. Aggiungi `:json` a `*valid-formats*` in `core/validator.lisp`

```lisp
(defparameter *valid-formats* '(:pdf :zola :cv-ats :json))
```

### 3. Aggiungi il caso in `core/formatter.lisp`

```lisp
(defun dispatch-format (format data template output-path verbose)
  (case format
    (:cv-ats  (format-ats  data output-path verbose))
    (:zola    (format-zola data template output-path verbose))
    (:pdf     (format-pdf  data template output-path verbose))
    (:json    (format-json data template output-path verbose))  ; ← aggiunto
    (otherwise (error "Formato non supportato: ~A" format))))
```

### 4. Aggiungi il file al sistema ASDF in `cv-engine.asd`

```lisp
(:module "formats"
 :components
 ((:file "cv_ats")
  (:file "zola")
  (:file "cv_pdf")
  (:file "cv_json")))  ; ← aggiunto
```

### 5. Testa

```bash
sbcl --script cv.lisp -- --format=json --profile=it-support
```
