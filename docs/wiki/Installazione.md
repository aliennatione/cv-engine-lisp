# Installazione e Setup

[← Home](./Home.md)

---

## Prerequisiti

### SBCL (obbligatorio)

```bash
# Debian / Ubuntu
sudo apt install sbcl

# macOS
brew install sbcl

# Windows
# Scarica l'installer da: http://www.sbcl.org/platform-table.html
```

Verifica:
```bash
sbcl --version
# SBCL 2.x.x
```

### Quicklisp (raccomandato)

Quicklisp è il gestore di pacchetti di Common Lisp.

```bash
# Scarica e installa
curl -O https://beta.quicklisp.org/quicklisp.lisp
sbcl --load quicklisp.lisp \
     --eval "(quicklisp-quickstart:install)" \
     --quit

# Aggiungi al profilo SBCL (una sola volta)
sbcl --eval "(ql:add-to-init-file)" --quit
```

### Pandoc + WeasyPrint (solo per formato PDF)

```bash
# Pandoc
sudo apt install pandoc

# WeasyPrint (motore PDF raccomandato)
sudo apt install weasyprint

# Oppure con pip:
pip install weasyprint
```

Verifica:
```bash
pandoc --version
weasyprint --version
```

---

## Utilizzo

```bash
cd cv-engine-lisp
```

### Formato ATS (testo puro) — non richiede dipendenze esterne

```bash
# Output su stdout
sbcl --script cv.lisp -- --profile=it-support --format=cv-ats

# Output su file
sbcl --script cv.lisp -- --profile=it-support --format=cv-ats --output=cv.txt

# Sintetico (2 esperienze, 2 bullet)
sbcl --script cv.lisp -- --profile=educatore --format=cv-ats --level=short
```

### Formato Markdown per Zola

```bash
sbcl --script cv.lisp -- --profile=it-support --format=zola --output=about.md
```

### Formato PDF

```bash
sbcl --script cv.lisp -- --profile=it-support --format=pdf --template=professional
```

### Tutti i parametri

```bash
sbcl --script cv.lisp -- --help
```

| Parametro | Valori | Default |
|-----------|--------|---------|
| `--profile` | `it-support`, `educatore`, `generico` | `generico` |
| `--format` | `pdf`, `zola`, `cv-ats` | `cv-ats` |
| `--template` | `professional`, `modern`, `classic` | `professional` |
| `--level` | `short`, `normal`, `full` | `normal` |
| `--output` | path file | nome automatico |
| `--verbose` | flag | false |

---

## Dal REPL interattivo

Per sviluppo e test, usa il REPL direttamente:

```lisp
$ sbcl

* (require :asdf)
* (push #p"/path/to/cv-engine-lisp/" asdf:*central-registry*)
* (asdf:load-system :cv-engine)
* (in-package :cv-engine)

;; Genera CV su stdout
* (generate-cv :it-support :cv-ats)

;; Genera con parametri
* (generate-cv :it-support :cv-ats :level :short :verbose t)

;; Esplora i profili
* (describe-profiles)

;; Vedi i tuoi dati
* *personal-info*
* (length *experiences*)
```

---

## Risoluzione problemi

**`SBCL: command not found`**
```bash
sudo apt install sbcl
```

**`pandoc: command not found` (solo PDF)**
```bash
sudo apt install pandoc weasyprint
```

**Errore al caricamento ASDF**  
Assicurati di trovarti nella directory del progetto, oppure specifica il path:
```lisp
(push #p"/path/assoluto/cv-engine-lisp/" asdf:*central-registry*)
```

**Le modifiche a `data.lisp` non si riflettono**  
Dal REPL, forza il ricaricamento:
```lisp
(asdf:load-system :cv-engine :force t)
```
