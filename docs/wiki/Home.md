# CV Engine Lisp — Wiki & Mini-corso

Benvenuto nella documentazione didattica di **CV Engine Lisp** — un sistema modulare scritto in Common Lisp per generare CV professionali in formato PDF, ATS e Markdown.

Questa wiki serve doppio scopo: è la **documentazione tecnica** del progetto *e* un **mini-corso pratico** di Common Lisp basato sul metodo *learning by doing*.

---

## 📚 Percorso di apprendimento

Il corso è strutturato in 8 lezioni progressive. Ogni lezione introduce nuovi concetti del linguaggio e li applica direttamente a una parte reale del progetto.

| Lezione | Argomento | File del progetto |
|---------|-----------|-------------------|
| [Lezione 1](./Lezione-01-REPL-e-Sintassi.md) | REPL, sintassi, atomi, liste | primo contatto |
| [Lezione 2](./Lezione-02-Variabili-e-Dati.md) | `defparameter`, `let`, alist | `data.lisp` |
| [Lezione 3](./Lezione-03-Funzioni.md) | `defun`, `lambda`, `&key`, predicati | `core/validator.lisp` |
| [Lezione 4](./Lezione-04-Liste-e-HOF.md) | `mapcar`, `remove-if`, `reduce`, `sort` | `core/scoring.lisp`, `core/optimizer.lisp` |
| [Lezione 5](./Lezione-05-Hash-Table.md) | `hash-table`, `remove-duplicates` | `core/keywords.lisp`, `profiles/` |
| [Lezione 6](./Lezione-06-Pipeline-Funzionale.md) | pipeline, `flet`, composizione | `core/formatter.lisp` |
| [Lezione 7](./Lezione-07-IO-e-Stringhe.md) | `format`, `with-open-file`, errori | `formats/` |
| [Lezione 8](./Lezione-08-Progetto-Completo.md) | package, ASDF, macro, estensioni | tutto il progetto |
| [Appendice](./Appendice-Quick-Reference.md) | Quick reference Common Lisp | — |

> 💾 Il corso è disponibile anche in formato Word: [`docs/assets/corso_lisp_cv_engine.docx`](../assets/corso_lisp_cv_engine.docx)

---

## 🗂 Documentazione tecnica

- [Architettura del progetto](./Architettura.md)
- [Installazione e setup](./Installazione.md)
- [Come personalizzare i dati](./Personalizzazione.md)
- [Come aggiungere nuovi profili](./Profili.md)
- [Come aggiungere nuovi formati](./Formati.md)

---

## 🚀 Quickstart

```bash
# 1. Installa SBCL
sudo apt install sbcl

# 2. Genera un CV ATS in testo puro
sbcl --script cv.lisp -- --profile=it-support --format=cv-ats

# 3. Genera un PDF
sbcl --script cv.lisp -- --profile=it-support --format=pdf --template=professional
```

---

## 🏗 Struttura del repository

```
cv-engine-lisp/
├── cv.lisp                  ← CLI principale
├── cv-engine.asd            ← Build system ASDF
├── package.lisp             ← Namespace
├── data.lisp                ← I tuoi dati (modifica questo!)
├── core/                    ← Logica del motore
│   ├── keywords.lisp
│   ├── scoring.lisp
│   ├── optimizer.lisp
│   ├── summarizer.lisp
│   ├── validator.lisp
│   └── formatter.lisp
├── formats/                 ← Moduli di output
│   ├── cv_ats.lisp
│   ├── zola.lisp
│   └── cv_pdf.lisp
├── profiles/                ← Profili di candidatura
│   └── profiles.lisp
├── styles/                  ← CSS per i template PDF
│   ├── professional.css
│   ├── modern.css
│   └── classic.css
└── docs/
    ├── wiki/                ← Questa wiki (mini-corso)
    └── assets/              ← Risorse (versione .docx del corso)
```
