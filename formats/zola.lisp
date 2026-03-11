;;;; formats/zola.lisp — Output Markdown compatibile Zola (frontmatter TOML)
;;;;
;;;; NOTA LISP: mostra l'uso di with-output-to-string come buffer,
;;;; e la generazione di testo strutturato con format.

(in-package :cv-engine)

;; ─────────────────────────────────────────────
;; FRONTMATTER TOML (per Zola)
;; ─────────────────────────────────────────────

(defun render-toml-frontmatter (personal template stream)
  "Genera il frontmatter TOML per Zola."
  (format stream "+++~%")
  (format stream "title = ~S~%" (cdr (assoc :name personal)))
  (format stream "template = ~S~%" (format nil "~(~A~).html" template))
  (format stream "description = ~S~%"
          (or (cdr (assoc :summary personal)) "Curriculum Vitae"))
  (format stream "[extra]~%")
  (format stream "email = ~S~%"    (or (cdr (assoc :email personal)) ""))
  (format stream "phone = ~S~%"    (or (cdr (assoc :phone personal)) ""))
  (format stream "city = ~S~%"     (or (cdr (assoc :city personal)) ""))
  (format stream "github = ~S~%"   (or (cdr (assoc :github personal)) ""))
  (format stream "linkedin = ~S~%" (or (cdr (assoc :linkedin personal)) ""))
  (format stream "+++~%~%"))

;; ─────────────────────────────────────────────
;; SEZIONI MARKDOWN
;; ─────────────────────────────────────────────

(defun render-personal-md (personal stream)
  "Intestazione e summary in Markdown."
  (format stream "# ~A~%~%" (cdr (assoc :name personal)))
  (when (cdr (assoc :summary personal))
    (format stream "> ~A~%~%" (cdr (assoc :summary personal)))))

(defun render-experience-md (exp stream)
  "Una singola esperienza in Markdown."
  (format stream "### ~A — ~A~%"
          (cdr (assoc :title exp))
          (cdr (assoc :company exp)))
  (format stream "_~A → ~A_~%~%"
          (cdr (assoc :start exp))
          (or (cdr (assoc :end exp)) "Presente"))
  (dolist (bullet (cdr (assoc :bullets exp)))
    (format stream "- ~A~%" bullet))
  (terpri stream))

(defun render-experiences-md (experiences stream)
  "Sezione esperienze in Markdown."
  (format stream "## Esperienze Lavorative~%~%")
  (dolist (exp experiences)
    (render-experience-md exp stream)))

(defun render-skills-md (skills stream)
  "Sezione competenze in Markdown con raggruppamento per categoria."
  (format stream "## Competenze~%~%")
  (let ((categories (remove-duplicates
                     (mapcar (lambda (s) (cdr (assoc :category s))) skills))))
    (dolist (cat categories)
      (let ((cat-skills (remove-if-not
                         (lambda (s) (eq (cdr (assoc :category s)) cat))
                         skills)))
        (format stream "**~A**~%~%"
                (string-capitalize (symbol-name cat)))
        ;; Stampa come lista inline separata da virgole
        (format stream "~{~A~^, ~}~%~%"
                ;; ~{ ~} in format itera su una lista
                ;; ~^ è condizionale: omette il separatore all'ultimo elemento
                (mapcar (lambda (s)
                          (format nil "~A (~A/5)"
                                  (cdr (assoc :name s))
                                  (cdr (assoc :level s))))
                        cat-skills))))))

(defun render-education-md (education stream)
  "Sezione formazione in Markdown."
  (format stream "## Formazione~%~%")
  (dolist (edu education)
    (format stream "### ~A~%"  (cdr (assoc :degree edu)))
    (format stream "~A — ~A"
            (cdr (assoc :school edu))
            (cdr (assoc :year edu)))
    (when (cdr (assoc :grade edu))
      (format stream " | ~A" (cdr (assoc :grade edu))))
    (format stream "~%~%")))

(defun render-languages-md (languages stream)
  "Sezione lingue in Markdown."
  (format stream "## Lingue~%~%")
  (dolist (lang languages)
    (format stream "- **~A**: ~A~%"
            (cdr (assoc :name lang))
            (cdr (assoc :level lang))))
  (terpri stream))

;; ─────────────────────────────────────────────
;; FUNZIONE PRINCIPALE ZOLA
;; ─────────────────────────────────────────────

(defun format-zola (data template output-path verbose)
  "Genera il CV in formato Markdown compatibile Zola."
  (when verbose (format t "[Zola] Generazione Markdown...~%"))

  (flet ((write-cv (stream)
           (render-toml-frontmatter (cdr (assoc :personal data)) template stream)
           (render-personal-md      (cdr (assoc :personal data))    stream)
           (render-experiences-md   (cdr (assoc :experiences data)) stream)
           (render-skills-md        (cdr (assoc :skills data))      stream)
           (render-education-md     (cdr (assoc :education data))   stream)
           (render-languages-md     (cdr (assoc :languages data))   stream)))

    (if (or (null output-path) (eq output-path :stdout))
        (write-cv *standard-output*)
        (with-open-file (stream output-path
                                :direction :output
                                :if-exists :supersede
                                :if-does-not-exist :create)
          (write-cv stream)
          (when verbose
            (format t "[Zola] Scritto su: ~A~%" output-path))))))
