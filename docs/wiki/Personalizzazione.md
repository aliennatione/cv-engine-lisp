# Come personalizzare i dati

[← Home](./Home.md)

---

## Il file `data.lisp`

**`data.lisp` è l'unico file che devi modificare** per usare CV Engine con i tuoi dati reali.

---

## Dati personali

```lisp
(defparameter *personal-info*
  '((:name     . "Il Tuo Nome")
    (:email    . "tua@email.com")
    (:phone    . "+39 333 1234567")
    (:city     . "Città, Paese")
    (:github   . "github.com/tuonome")     ; opzionale, rimuovi se non hai
    (:linkedin . "linkedin.com/in/tuonome") ; opzionale
    (:summary  . "Una frase che ti descrive professionalmente.")))
```

---

## Esperienze lavorative

Ogni esperienza è una alist. I campi `:tags` determinano come viene classificata dal motore di scoring.

```lisp
(defparameter *experiences*
  '(
    ;; Esperienza più recente per prima
    ((:title   . "Titolo del Ruolo")
     (:company . "Nome Azienda")
     (:start   . "2022-03")       ; formato YYYY-MM
     (:end     . "2024-12")       ; oppure nil se attuale
     (:current . nil)             ; T se lavoro attuale
     (:tags    . (:it-support :networking))  ; keyword di settore
     (:bullets . ("Prima responsabilità"
                  "Seconda responsabilità"
                  "Terza responsabilità")))

    ;; Altra esperienza...
    ))
```

### Tag disponibili

Scegli i tag che meglio descrivono l'esperienza:

| Tag | Settore principale |
|-----|--------------------|
| `:it-support` | IT Support |
| `:helpdesk` | IT Support |
| `:networking` | IT Support |
| `:linux` | IT Support / DevOps |
| `:windows` | IT Support |
| `:programmazione` | Sviluppo |
| `:web` | Sviluppo Web |
| `:educazione` | Educazione |
| `:sociale` | Sociale |
| `:comunicazione` | Soft skill |
| `:teamwork` | Soft skill |
| `:project-management` | Management |

Puoi aggiungere nuovi tag in [`core/keywords.lisp`](../../core/keywords.lisp).

---

## Competenze (Skills)

```lisp
(defparameter *skills*
  '(
    ;; :level da 1 (base) a 5 (esperto)
    ;; :category → :tecnico o :soft
    ((:name . "Python")    (:level . 4) (:category . :tecnico) (:tags . (:programmazione)))
    ((:name . "Linux")     (:level . 5) (:category . :tecnico) (:tags . (:linux :it-support)))
    ((:name . "Team Work") (:level . 4) (:category . :soft)    (:tags . (:teamwork)))
    ))
```

---

## Formazione

```lisp
(defparameter *education*
  '(
    ((:degree . "Laurea in Informatica")
     (:school . "Università degli Studi di Milano")
     (:year   . "2020")
     (:grade  . "110/110")   ; nil se non vuoi mostrarlo
     (:tags   . (:programmazione :linux)))
    ))
```

---

## Lingue

```lisp
(defparameter *languages*
  '(((:name . "Italiano")  (:level . "Madrelingua"))
    ((:name . "Inglese")   (:level . "B2"))
    ((:name . "Francese")  (:level . "A1"))))
```

---

## Verifica i dati nel REPL

```lisp
$ sbcl
* (load "data.lisp")

;; Verifica nome
* (cdr (assoc :name *personal-info*))

;; Conta le esperienze
* (length *experiences*)

;; Prima esperienza
* (first *experiences*)

;; Skill di livello 5
* (remove-if-not (lambda (s) (= (cdr (assoc :level s)) 5)) *skills*)
```
