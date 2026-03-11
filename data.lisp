;;;; data.lisp — Dataset principale: info personali, esperienze, skills, formazione
;;;; Modifica questo file con i tuoi dati reali.
;;;;
;;;; NOTA LISP: usiamo defparameter per dati globali modificabili,
;;;; e liste associative (alist) per strutturare i dati.
;;;; Una alist è una lista di coppie (chiave . valore).

(in-package :cv-engine)

;; ─────────────────────────────────────────────
;; DATI PERSONALI
;; ─────────────────────────────────────────────
;; defparameter crea una variabile globale dinamica.
;; La convenzione Lisp usa *earmuffs* per le variabili globali.

(defparameter *personal-info*
  '((:name    . "Mario Rossi")
    (:email   . "mario.rossi@email.com")
    (:phone   . "+39 333 1234567")
    (:city    . "Milano, Italia")
    (:github  . "github.com/mariorossi")
    (:linkedin . "linkedin.com/in/mariorossi")
    (:summary . "Professionista versatile con esperienza in supporto IT e ambito educativo.")))

;; ─────────────────────────────────────────────
;; ESPERIENZE LAVORATIVE
;; ─────────────────────────────────────────────
;; Lista di alist. Ogni esperienza ha campi standard.
;; :bullets è una lista di punti descrittivi.
;; :tags sono le keyword di settore associate all'esperienza.

(defparameter *experiences*
  '(((:title   . "IT Support Specialist")
     (:company . "Acme Srl")
     (:start   . "2021-03")
     (:end     . "2024-12")
     (:current . nil)
     (:tags    . (:it-support :networking :helpdesk :windows :linux))
     (:bullets . ("Gestione e risoluzione ticket helpdesk (50+ al giorno)"
                  "Configurazione e manutenzione reti LAN/WAN"
                  "Installazione e aggiornamento sistemi Windows e Linux"
                  "Supporto utenti remoti via VPN e RDP"
                  "Documentazione procedure tecniche interne")))

    ((:title   . "Educatore Professionale")
     (:company . "Cooperativa Sociale Beta")
     (:start   . "2018-09")
     (:end     . "2021-02")
     (:current . nil)
     (:tags    . (:educazione :sociale :comunicazione :teamwork :project-management))
     (:bullets . ("Progettazione e conduzione attività educative per minori 6-18 anni"
                  "Coordinamento con famiglie, scuole e servizi sociali"
                  "Redazione relazioni periodiche e documentazione educativa"
                  "Gestione gruppi fino a 15 utenti")))

    ((:title   . "Tecnico Informatico Freelance")
     (:company . "Autonomo")
     (:start   . "2015-01")
     (:end     . "2018-08")
     (:current . nil)
     (:tags    . (:it-support :networking :web :linux :windows))
     (:bullets . ("Assistenza tecnica a PMI e privati"
                  "Configurazione server, NAS, firewall"
                  "Sviluppo siti web statici con HTML/CSS"
                  "Gestione backup e sicurezza dati")))))

;; ─────────────────────────────────────────────
;; COMPETENZE (SKILLS)
;; ─────────────────────────────────────────────
;; :level va da 1 (base) a 5 (esperto).
;; :category raggruppa le skill per tipo.

(defparameter *skills*
  '(((:name . "Linux/Unix")        (:level . 5) (:category . :tecnico) (:tags . (:linux :it-support)))
    ((:name . "Windows Server")    (:level . 4) (:category . :tecnico) (:tags . (:windows :it-support)))
    ((:name . "Networking TCP/IP") (:level . 4) (:category . :tecnico) (:tags . (:networking :it-support)))
    ((:name . "Python")            (:level . 3) (:category . :tecnico) (:tags . (:programmazione :linux)))
    ((:name . "Bash/Shell")        (:level . 4) (:category . :tecnico) (:tags . (:linux :it-support)))
    ((:name . "Helpdesk/ITSM")     (:level . 5) (:category . :tecnico) (:tags . (:helpdesk :it-support)))
    ((:name . "VirtualBox/VMware") (:level . 3) (:category . :tecnico) (:tags . (:linux :windows :it-support)))
    ((:name . "Comunicazione")     (:level . 5) (:category . :soft)    (:tags . (:educazione :sociale :teamwork)))
    ((:name . "Lavoro di squadra") (:level . 5) (:category . :soft)    (:tags . (:educazione :teamwork)))
    ((:name . "Project Management")(:level . 3) (:category . :soft)    (:tags . (:project-management :educazione)))
    ((:name . "Empatia/Ascolto")   (:level . 5) (:category . :soft)    (:tags . (:educazione :sociale)))
    ((:name . "Documentazione")    (:level . 4) (:category . :soft)    (:tags . (:it-support :educazione)))))

;; ─────────────────────────────────────────────
;; FORMAZIONE
;; ─────────────────────────────────────────────

(defparameter *education*
  '(((:degree  . "Laurea Triennale in Scienze dell'Educazione")
     (:school  . "Università degli Studi di Milano")
     (:year    . "2018")
     (:grade   . "108/110")
     (:tags    . (:educazione :sociale)))

    ((:degree  . "Diploma Tecnico Informatico")
     (:school  . "ITIS Enrico Fermi, Milano")
     (:year    . "2014")
     (:grade   . "85/100")
     (:tags    . (:it-support :networking :programmazione)))

    ((:degree  . "CompTIA A+ Certification")
     (:school  . "CompTIA")
     (:year    . "2020")
     (:grade   . nil)
     (:tags    . (:it-support :networking :windows :linux)))))

;; ─────────────────────────────────────────────
;; LINGUE
;; ─────────────────────────────────────────────

(defparameter *languages*
  '(((:name . "Italiano")  (:level . "Madrelingua"))
    ((:name . "Inglese")   (:level . "B2 - Intermedio Superiore"))
    ((:name . "Spagnolo")  (:level . "A2 - Base"))))
