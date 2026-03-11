;;;; formats/cv_pdf.lisp — Generazione PDF via Pandoc + CSS
;;;;
;;;; NOTA LISP: mostra uiop:run-program per eseguire comandi di sistema,
;;;; e pathname per gestione percorsi file.

(in-package :cv-engine)

;; ─────────────────────────────────────────────
;; GENERAZIONE HTML INTERMEDIO
;; ─────────────────────────────────────────────

(defun skill-bar (level)
  "Genera una barra visuale ASCII per il livello (1-5)."
  ;; make-string crea stringhe di caratteri ripetuti
  (format nil "[~A~A]"
          (make-string level      :initial-element #\█)
          (make-string (- 5 level) :initial-element #\░)))

(defun render-personal-html (personal stream)
  "Sezione dati personali in HTML."
  (format stream "<header class='cv-header'>~%")
  (format stream "  <h1>~A</h1>~%" (cdr (assoc :name personal)))
  (format stream "  <div class='contact'>~%")
  (when (cdr (assoc :email personal))
    (format stream "    <span>✉ ~A</span>~%" (cdr (assoc :email personal))))
  (when (cdr (assoc :phone personal))
    (format stream "    <span>☎ ~A</span>~%" (cdr (assoc :phone personal))))
  (when (cdr (assoc :city personal))
    (format stream "    <span>⌂ ~A</span>~%" (cdr (assoc :city personal))))
  (when (cdr (assoc :github personal))
    (format stream "    <span>⌥ ~A</span>~%" (cdr (assoc :github personal))))
  (format stream "  </div>~%")
  (when (cdr (assoc :summary personal))
    (format stream "  <p class='summary'>~A</p>~%"
            (cdr (assoc :summary personal))))
  (format stream "</header>~%~%"))

(defun render-experience-html (exp stream)
  "Una singola esperienza in HTML."
  (format stream "<div class='experience'>~%")
  (format stream "  <h3>~A</h3>~%" (cdr (assoc :title exp)))
  (format stream "  <div class='exp-meta'>~%")
  (format stream "    <span class='company'>~A</span>~%" (cdr (assoc :company exp)))
  (format stream "    <span class='period'>~A – ~A</span>~%"
          (cdr (assoc :start exp))
          (or (cdr (assoc :end exp)) "Presente"))
  (format stream "  </div>~%")
  (format stream "  <ul>~%")
  (dolist (bullet (cdr (assoc :bullets exp)))
    (format stream "    <li>~A</li>~%" bullet))
  (format stream "  </ul>~%")
  (format stream "</div>~%"))

(defun render-skills-html (skills stream template)
  "Sezione skills in HTML. Il template influenza il layout."
  (format stream "<section class='skills'>~%")
  (format stream "<h2>Competenze</h2>~%")
  ;; Layout a due colonne per template 'modern'
  (when (eq template :modern)
    (format stream "<div class='skills-grid'>~%"))
  (let ((categories (remove-duplicates
                     (mapcar (lambda (s) (cdr (assoc :category s))) skills))))
    (dolist (cat categories)
      (let ((cat-skills (remove-if-not
                         (lambda (s) (eq (cdr (assoc :category s)) cat))
                         skills)))
        (format stream "<div class='skill-group'>~%")
        (format stream "<h4>~A</h4>~%"
                (string-capitalize (symbol-name cat)))
        (dolist (skill cat-skills)
          (format stream "<div class='skill-item'>~%")
          (format stream "  <span class='skill-name'>~A</span>~%"
                  (cdr (assoc :name skill)))
          (format stream "  <span class='skill-bar' data-level='~A'>~A</span>~%"
                  (cdr (assoc :level skill))
                  (skill-bar (cdr (assoc :level skill))))
          (format stream "</div>~%"))
        (format stream "</div>~%"))))
  (when (eq template :modern)
    (format stream "</div>~%"))
  (format stream "</section>~%"))

(defun render-html-document (data template stream)
  "Genera il documento HTML completo."
  (format stream "<!DOCTYPE html>~%<html lang='it'>~%<head>~%")
  (format stream "<meta charset='UTF-8'>~%")
  (format stream "<title>~A — CV</title>~%"
          (cdr (assoc :name (cdr (assoc :personal data)))))
  ;; Il CSS verrà letto dal file corrispondente al template
  (format stream "<style>~%")
  (write-string (read-css-file template) stream)
  (format stream "~%</style>~%</head>~%<body>~%")
  (format stream "<div class='cv-container template-~(~A~)'>~%" template)
  (render-personal-html (cdr (assoc :personal data)) stream)
  (format stream "<section class='experiences'>~%<h2>Esperienze</h2>~%")
  (dolist (exp (cdr (assoc :experiences data)))
    (render-experience-html exp stream))
  (format stream "</section>~%")
  (render-skills-html (cdr (assoc :skills data)) stream template)
  (format stream "</div>~%</body>~%</html>~%"))

;; ─────────────────────────────────────────────
;; LETTURA CSS
;; ─────────────────────────────────────────────

(defun read-css-file (template)
  "Legge il file CSS per il template dato.
   NOTA: with-open-file + read-sequence per leggere file interi."
  (let ((css-path (format nil "styles/~(~A~).css" template)))
    (if (probe-file css-path)  ;; probe-file controlla se il file esiste
        (with-open-file (f css-path :direction :input)
          (let ((content (make-string (file-length f))))
            (read-sequence content f)
            content))
        ;; CSS minimale di fallback se il file non esiste
        "body { font-family: sans-serif; max-width: 800px; margin: 2em auto; }")))

;; ─────────────────────────────────────────────
;; INVOCAZIONE PANDOC
;; ─────────────────────────────────────────────

(defun pandoc-available-p ()
  "Controlla se pandoc è installato."
  ;; ignore-errors cattura qualsiasi errore e restituisce nil
  (ignore-errors
    (zerop (nth-value 2 (uiop:run-program '("pandoc" "--version")
                                          :ignore-error-status t)))))

(defun html->pdf-via-pandoc (html-path pdf-path)
  "Converte HTML in PDF usando Pandoc + WeasyPrint."
  (uiop:run-program
   (list "pandoc" html-path
         "-o" pdf-path
         "--pdf-engine=weasyprint")
   :output *standard-output*
   :error-output *error-output*))

;; ─────────────────────────────────────────────
;; FUNZIONE PRINCIPALE PDF
;; ─────────────────────────────────────────────

(defun format-pdf (data template output-path verbose)
  "Genera il CV in formato PDF tramite HTML + Pandoc."
  (when verbose (format t "[PDF] Generazione PDF...~%"))

  (unless (pandoc-available-p)
    (error "Pandoc non trovato. Installalo con: sudo apt install pandoc"))

  ;; File HTML temporaneo
  (let ((html-tmp (format nil "/tmp/cv_tmp_~A.html" (get-universal-time))))
    (unwind-protect  ;; unwind-protect garantisce cleanup anche in caso di errore
        (progn
          ;; Genera HTML
          (with-open-file (stream html-tmp
                                  :direction :output
                                  :if-exists :supersede
                                  :if-does-not-exist :create)
            (render-html-document data template stream))
          (when verbose (format t "[PDF] HTML intermedio: ~A~%" html-tmp))

          ;; Converti in PDF
          (html->pdf-via-pandoc html-tmp output-path)
          (when verbose (format t "[PDF] Scritto su: ~A~%" output-path)))

      ;; Cleanup: rimuove file temporaneo
      ;; delete-file rimuove un file dal filesystem
      (when (probe-file html-tmp)
        (delete-file html-tmp)))))
