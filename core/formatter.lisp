;;;; core/formatter.lisp — Router output: pipeline + dispatch formato
;;;;
;;;; NOTA LISP: mostra il pattern di dispatch con cond/case,
;;;; e l'integrazione della pipeline completa.

(in-package :cv-engine)

;; ─────────────────────────────────────────────
;; ASSEMBLAGGIO DATI GREZZI
;; ─────────────────────────────────────────────

(defun assemble-raw-data ()
  "Assembla tutti i dati globali in una singola alist strutturata.
   Questa è la fonte dati per tutta la pipeline."
  (list
   (cons :personal    *personal-info*)
   (cons :experiences *experiences*)
   (cons :skills      *skills*)
   (cons :education   *education*)
   (cons :languages   *languages*)))

;; ─────────────────────────────────────────────
;; PIPELINE COMPLETA
;; ─────────────────────────────────────────────
;;
;; La pipeline trasforma i dati attraverso stadi successivi:
;;
;;   raw-data → optimizer → scoring → summarizer → formatter
;;
;; Ogni stadio prende una alist e restituisce una alist.
;; È il cuore funzionale del sistema.

(defun run-pipeline (profile-config &key (level :normal) (verbose nil))
  "Esegue la pipeline completa di trasformazione dati.
   
   profile-config è una alist con :sector e :min-skill-level.
   
   NOTA: &key introduce parametri opzionali con nome e default."
  (let* ((sector         (cdr (assoc :sector profile-config)))
         (min-skill-lvl  (or (cdr (assoc :min-skill-level profile-config)) 1))
         (raw-data       (assemble-raw-data)))

    (when verbose
      ;; format t scrive su stdout; ~% è newline
      (format t "~%[Pipeline] Settore: ~A | Livello: ~A~%" sector level))

    ;; Validazione
    (validate-data raw-data)
    (when verbose (format t "[Pipeline] Validazione OK~%"))

    ;; Stadio 1: Optimizer
    (let* ((optimized (apply-optimizer raw-data :min-skill-level min-skill-lvl)))
      (when verbose (format t "[Pipeline] Optimizer completato~%"))

      ;; Stadio 2: Scoring (ranking per settore)
      (let* ((scored (apply-scoring optimized sector)))
        (when verbose (format t "[Pipeline] Scoring completato~%"))

        ;; Stadio 3: Summarizer (taglia per livello)
        (let* ((summarized (apply-summarizer scored level)))
          (when verbose (format t "[Pipeline] Summarizer completato~%"))
          summarized)))))

;; ─────────────────────────────────────────────
;; DISPATCH FORMATO OUTPUT
;; ─────────────────────────────────────────────

(defun dispatch-format (format data template output-path verbose)
  "Seleziona e invoca il modulo di output corretto.
   
   NOTA: case è come switch/match su simboli Lisp."
  (when verbose
    (format t "[Formatter] Formato: ~A | Template: ~A~%" format template))

  (case format
    (:cv-ats
     (format-ats data output-path verbose))
    (:zola
     (format-zola data template output-path verbose))
    (:pdf
     (format-pdf data template output-path verbose))
    (otherwise
     (error "Formato non supportato: ~A" format))))

;; ─────────────────────────────────────────────
;; FUNZIONE PRINCIPALE DI GENERAZIONE CV
;; ─────────────────────────────────────────────

(defun generate-cv (profile format
                    &key (template :professional)
                         (level :normal)
                         (output nil)
                         (verbose nil))
  "Funzione principale: genera il CV completo.
   
   Parametri:
     profile  — keyword del profilo (:it-support, :educatore, :generico)
     format   — keyword formato (:cv-ats, :zola, :pdf)
     template — keyword template (:professional, :modern, :classic)
     level    — keyword livello (:short, :normal, :full)
     output   — stringa path file di output (nil = stdout o default)
     verbose  — boolean per output diagnostico"

  ;; Validazione parametri in ingresso
  (validate-format format)
  (validate-template template)
  (validate-level level)

  ;; Carica la configurazione del profilo
  (let* ((profile-config (get-profile-config profile))
         ;; Esegue la pipeline
         (data           (run-pipeline profile-config
                                       :level level
                                       :verbose verbose))
         ;; Determina il path di output
         (out-path       (or output
                             (default-output-path profile format))))

    ;; Dispatch al formato scelto
    (dispatch-format format data template out-path verbose)

    ;; Messaggio finale
    (if (and out-path (not (eq out-path :stdout)))
        (format t "~%✓ CV generato: ~A~%" out-path)
        (format t "~%✓ CV generato su stdout~%"))))

(defun default-output-path (profile format)
  "Genera il nome file di output di default.
   NOTA: format nil restituisce una stringa invece di stampare."
  (case format
    (:cv-ats (format nil "cv_~(~A~).txt"  profile))
    (:zola   (format nil "cv_~(~A~).md"   profile))
    (:pdf    (format nil "cv_~(~A~).pdf"  profile))
    (otherwise :stdout)))
