# Architettura di CV Engine Lisp

[← Home](./Home.md)

---

## Panoramica

CV Engine Lisp è costruito attorno a una **pipeline funzionale**: i dati grezzi entrano da una parte, vengono trasformati da stadi successivi, e escono come file formattato dall'altra.

```
┌─────────────┐
│  data.lisp  │  ← modifica qui i tuoi dati
└──────┬──────┘
       │
       ▼
┌─────────────┐
│  optimizer  │  pulisce bullet, deduplicata skill, filtra per livello minimo
└──────┬──────┘
       │
       ▼
┌─────────────┐
│   scoring   │  ordina esperienze, skill, formazione per rilevanza di settore
└──────┬──────┘   (usa il dizionario keywords.lisp)
       │
       ▼
┌─────────────┐
│ summarizer  │  tronca i contenuti secondo il livello (short/normal/full)
└──────┬──────┘
       │
       ▼
┌─────────────┐
│  formatter  │  dispatcher → invia al modulo output corretto
└──────┬──────┘
       │
  ┌────┴────┐
  ▼         ▼    ▼
 ATS      Zola  PDF
```

---

## Moduli

### `data.lisp`
Dataset principale. Contiene `defparameter` per:
- `*personal-info*` — dati personali (alist)
- `*experiences*` — esperienze lavorative (lista di alist)
- `*skills*` — competenze (lista di alist con `:level` 1-5)
- `*education*` — formazione (lista di alist)
- `*languages*` — lingue

### `core/keywords.lisp`
Dizionario settori → pesi. Ogni settore mappa keyword a pesi numerici (1-10). Più alto il peso, più rilevante quella keyword in quel settore.

### `core/optimizer.lisp`
Primo stadio della pipeline. Operazioni:
1. Rimuove esperienze senza titolo o bullet
2. Pulisce i bullet (rimuove spazi, normalizza punteggiatura)
3. Filtra skill sotto il livello minimo del profilo
4. Deduplica skill per nome

### `core/scoring.lisp`
Secondo stadio. Calcola uno score numerico per ogni elemento in base al settore del profilo, poi ordina per score decrescente. Algoritmo:
- `score-tags(tags, sector)` = Σ peso(tag, sector) per ogni tag
- `score-skill(skill, sector)` = score-tags × level (livello skill)

### `core/summarizer.lisp`
Terzo stadio. Tronca i contenuti in base al livello richiesto:

| Livello | Esperienze | Bullet | Skill | Formazione |
|---------|------------|--------|-------|------------|
| `:short` | 2 | 2 | 6 | 1 |
| `:normal` | 3 | 3 | 10 | 2 |
| `:full` | tutte | tutti | tutte | tutte |

### `core/validator.lisp`
Valida i parametri CLI (formato, template, livello, profilo) e i dati in `data.lisp` prima di avviare la pipeline.

### `core/formatter.lisp`
Orchestratore della pipeline. Assembla i dati, li passa attraverso gli stadi, poi fa dispatch al modulo output corretto in base al formato scelto.

### `formats/cv_ats.lisp`
Output testo puro, ottimizzato per i sistemi ATS (Applicant Tracking System). Nessuna formattazione grafica, solo testo strutturato con separatori ASCII.

### `formats/zola.lisp`
Output Markdown con frontmatter TOML, compatibile con il generatore di siti statici [Zola](https://www.getzola.org/).

### `formats/cv_pdf.lisp`
Genera HTML con CSS inline, poi invoca Pandoc + WeasyPrint per convertire in PDF.

### `profiles/profiles.lisp`
Registro dei profili di candidatura. Ogni profilo specifica:
- `:sector` — settore per lo scoring
- `:min-skill-level` — livello minimo skill da includere

---

## Flusso di una chiamata tipica

```bash
sbcl --script cv.lisp -- --profile=it-support --format=pdf --level=normal
```

1. `cv.lisp` parse gli argomenti CLI → `{profile: :it-support, format: :pdf, level: :normal}`
2. `validator.lisp` valida i parametri
3. `formatter.lisp / generate-cv` avvia la pipeline
4. `assemble-raw-data` assembla `*personal-info*`, `*experiences*`, ecc. in una alist
5. `apply-optimizer` pulisce e deduplicata
6. `apply-scoring` con settore `:it-support` dal profilo → riordina per rilevanza
7. `apply-summarizer` con `:normal` → tronca a 3 esperienze, 3 bullet, 10 skill
8. `dispatch-format :pdf` → `format-pdf`
9. `cv_pdf.lisp` genera HTML temporaneo, invoca Pandoc, produce `cv_it-support.pdf`
