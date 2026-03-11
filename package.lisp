;;;; package.lisp — Definizione del package cv-engine
;;;;
;;;; NOTA LISP: in Common Lisp, i "package" sono namespace che raggruppano simboli.
;;;; defpackage dichiara il package, in-package lo attiva.
;;;; :use importa i simboli esportati da altri package.
;;;; :export rende i simboli pubblici e usabili da altri package.

(defpackage :cv-engine
  (:use :cl          ;; Common Lisp standard (funzioni base)
        :uiop)       ;; Portability layer (run-program, ecc.)
  (:export
   ;; Funzioni pubbliche principali
   #:generate-cv
   #:describe-profiles
   #:available-profiles
   ;; Dati configurabili dall'utente
   #:*personal-info*
   #:*experiences*
   #:*skills*
   #:*education*
   #:*languages*))
