# Come contribuire

Grazie per l'interesse nel progetto!

## Segnalare bug

Apri una issue su GitHub con:
- Versione SBCL: `sbcl --version`
- Comando che ha causato l'errore
- Output completo dell'errore

## Aggiungere funzionalità

Le estensioni suggerite sono descritte in [docs/wiki/Lezione-08-Progetto-Completo.md](docs/wiki/Lezione-08-Progetto-Completo.md).

### Workflow

1. Fork del repository
2. Crea un branch: `git checkout -b feature/nome-funzionalita`
3. Scrivi il codice (vedi le convenzioni sotto)
4. Testa: `sbcl --script cv.lisp -- --help`
5. Pull request

## Convenzioni di codice

- Ogni file inizia con `(in-package :cv-engine)`
- Documenta ogni `defun` con una docstring
- I predicati terminano con `-p`: `valid-experience-p`
- Le variabili globali usano `*earmuffs*`: `*personal-info*`
- Commenta il "perché", non il "cosa" — il codice Lisp ben scritto è auto-documentante
- Funzioni pure dove possibile — nessun effetto collaterale nascosto

## Aggiungere un nuovo formato

Vedi [docs/wiki/Profili.md](docs/wiki/Profili.md) per la guida passo-passo.

## Aggiungere una lezione al corso

Le lezioni sono in `docs/wiki/`. Segui la struttura delle lezioni esistenti:
- Intestazione con concetti, file del progetto, tempo stimato
- Sezioni teoria + codice annotato
- Esercizi pratici sul progetto reale
- Takeaway finale con tabella riassuntiva
