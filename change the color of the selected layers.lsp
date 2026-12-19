;; (defun c:PrintEntitiesOnCurrentLayer ()
;;   (setq currentLayer (getvar "CLAYER")) ; Get the name of the current layer
;;   (setq ss (ssget "X" (list (cons 8 currentLayer)))) ; Select all entities on the current layer
  
;;   (if ss
;;     (progn
;;       (setq totalEnts (sslength ss)) ; Get the total number of selected entities
;;       (setq i 0)
      
;;       (while (< i totalEnts)
;;         (setq ent (ssname ss i)) ; Get the entity name
;;         ;; (setq entType (cdr (assoc 0 (entget ent)))) ; Get the type of entity
        
;;         ;; (princ (strcat "Entity Name: " (vla-get-ObjectName (vlax-ename->vla-object ent)) ", Type: " entType)) ; Print entity name and type
;;         ;; (terpri) ; Move to the next line
        
;;         ;; Get and print the DXF information of the entity
;;         (setq dxfData (entget ent))
;;         ;; (princ "DXF Data:")
;;         ;; (terpri)
;;         ;; (foreach pair dxfData
;;         ;;   (princ (strcat "  " (car pair) ": " (cdr pair)))
;;         ;;   (terpri)
;;         ;; )
        
;;         ;; Change the color code value
;;         (setq newColorCode 0) ; Change this to the desired color code
;;         (setq modifiedDXFData (subst (cons 62 newColorCode) (assoc 62 dxfData) dxfData))
        
;;         ;; Apply the modified DXF data to the entity
;;         (entmod modifiedDXFData)
        
;;         (terpri)
        
;;         (setq i (1+ i))
;;       )
;;     )
;;     (princ "No entities found on the current layer.") ; Print if no entities are found
;;   )
;;   (princ)
;; )


(defun c:PrintEntitiesOnCurrentLayer ()
  (setq currentLayer (getvar "CLAYER")) ; Get the name of the current layer
  (setq ss (ssget "X" (list (cons 8 currentLayer)))) ; Select all entities on the current layer
  
  (if ss
    (progn
      (setq totalEnts (sslength ss)) ; Get the total number of selected entities
      (setq i 0)
      
      (while (< i totalEnts)
        (setq ent (ssname ss i)) ; Get the entity name
        
        ;; Get the DXF information of the entity
        (setq dxfData (entget ent))
        
        ;; Change the color code value
        (setq newColorCode 1) ; Change this to the desired color code (1 to 10)
        (setq modifiedDXFData (subst (cons 62 newColorCode) (assoc 62 dxfData) dxfData))
        
        ;; Apply the modified DXF data to the entity
        (entmod modifiedDXFData)
        
        (setq i (1+ i))
      )
    )
    (princ "No entities found on the current layer.") ; Print if no entities are found
  )
  (princ)
)
