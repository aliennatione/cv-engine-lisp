# Come aggiungere nuovi formati di output

[← Home](./Home.md) · [Vedere anche: Profili →](./Profili.md)

Vedi la guida completa nella pagina [Profili e Formati](./Profili.md#come-aggiungere-nuovi-formati).

## Formati disponibili

| Formato | Flag | Dipendenze | Output |
|---------|------|------------|--------|
| ATS | `--format=cv-ats` | nessuna | file `.txt` |
| Zola/Markdown | `--format=zola` | nessuna | file `.md` |
| PDF | `--format=pdf` | Pandoc + WeasyPrint | file `.pdf` |

## Template disponibili

| Template | Flag | Descrizione |
|----------|------|-------------|
| Professional | `--template=professional` | Pulito e formale, serif |
| Modern | `--template=modern` | Sidebar blu, 2 colonne |
| Classic | `--template=classic` | Tipografico europeo, accenti rosso scuro |

I file CSS dei template sono in `styles/`.
