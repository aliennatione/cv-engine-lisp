# CV Engine Lisp

> Sistema modulare Common Lisp per la generazione automatica di CV in formato **PDF**, **ATS** e **Markdown/Zola** — con ranking intelligente per settore, sintesi adattiva e template multipli.

---

## Quickstart

```bash
# Installa SBCL
sudo apt install sbcl

# CV in testo puro (ATS-friendly)
sbcl --script cv.lisp -- --profile=it-support --format=cv-ats

# PDF professionale
sbcl --script cv.lisp -- --profile=it-support --format=pdf --template=professional

# Markdown per Zola
sbcl --script cv.lisp -- --profile=it-support --format=zola --output=about.md

# Help
sbcl --script cv.lisp -- --help
```

---

## Parametri CLI

| Parametro | Valori | Default | Descrizione |
|-----------|--------|---------|-------------|
| `--profile` | `it-support`, `educatore`, `generico` | `generico` | Profilo candidatura |
| `--format` | `pdf`, `zola`, `cv-ats` | `cv-ats` | Formato output |
| `--template` | `professional`, `modern`, `classic` | `professional` | Template visuale |
| `--level` | `short`, `normal`, `full` | `normal` | Dettaglio contenuto |
| `--output` | path file | nome automatico | File di output |
| `--verbose` | flag | false | Diagnostica pipeline |

---

## Come iniziare

**1.** Modifica `data.lisp` con i tuoi dati personali, esperienze, skill e formazione.

**2.** Scegli il profilo:

```bash
sbcl --script cv.lisp -- --profile=it-support --format=pdf
sbcl --script cv.lisp -- --profile=educatore  --format=cv-ats
sbcl --script cv.lisp -- --profile=generico   --format=pdf --level=full
```

**3.** Documentazione completa → `docs/wiki/Home.md`

---

## Pipeline interna

```
data.lisp → optimizer → scoring → summarizer → formatter → output
               ↑             ↑          ↑
           profilo        settore     livello
```

1. **Optimizer** — pulisce bullet, deduplica skill, filtra per livello minimo
2. **Scoring** — ordina esperienze/skill/formazione per rilevanza nel settore
3. **Summarizer** — tronca i contenuti per livello `short`/`normal`/`full`
4. **Formatter** — dispatch al modulo output corretto (ATS / Zola / PDF)

---

## Struttura del repository

```
cv-engine-lisp/
├── cv.lisp                  ← CLI (entry point)
├── cv-engine.asd            ← Build system ASDF
├── package.lisp             ← Namespace
├── data.lisp                ← ✏ Modifica questo con i tuoi dati
├── core/                    ← Logica del motore
├── formats/                 ← Moduli di output
├── profiles/                ← Profili di candidatura
├── styles/                  ← CSS per i template PDF
└── docs/
    ├── wiki/                ← Documentazione + mini-corso Lisp
    └── assets/              ← Corso in formato .docx
```

---

## Documentazione e Mini-corso

`docs/wiki/` contiene un **mini-corso di Common Lisp** basato su *learning by doing* — ogni lezione introduce concetti Lisp applicandoli direttamente al progetto.

| Lezione | Argomento |
|---------|-----------|
| Lezione 1 | REPL, sintassi, atomi, liste |
| Lezione 2 | `defparameter`, alist, `data.lisp` |
| Lezione 3 | `defun`, `lambda`, `&key` |
| Lezione 4 | `mapcar`, `reduce`, `sort` |
| Lezione 5 | Hash table, `keywords.lisp` |
| Lezione 6 | Pipeline funzionale, `formatter.lisp` |
| Lezione 7 | `format`, I/O su file, errori |
| Lezione 8 | ASDF, macro, 5 estensioni pratiche |
| Appendice | Quick reference completa |

Disponibile anche in `docs/assets/corso_lisp_cv_engine.docx`

---

## Prerequisiti

- **SBCL** 2.x — `sudo apt install sbcl`
- **Per PDF**: `sudo apt install pandoc weasyprint`

---

## Licenza

MIT
