(defun c:area1 (/ ent obj area area-sqm pts vertices centroidX centroidY textObj total-area insert-point)
  ;; Initialize total area variable
  (setq total-area 0.0)
  (while (setq ent (car (entsel "\nSelect a polygon (Press Enter to finish): "))) ; Allow multiple selections
    ;; (princ ent)
    (progn
      ;; Get the object from the selected entity
      (setq obj (vlax-ename->vla-object ent))
      ;; (princ obj)
      ;; Get the area in square millimeters and convert to square meters
      (setq area (vla-get-Area obj))
      (setq area-sqm (/ area 1000000.0)) ; Conversion to square meters
      ;; Add the area of the current polygon to the total
      (setq total-area (+ total-area area-sqm))
      ;; Retrieve vertices of the polygon
      (setq pts (vlax-safearray->list (vlax-variant-value (vla-get-coordinates obj))))
      (setq vertices '())
      (while pts
        (setq vertices (append vertices (list (list (car pts) (cadr pts)))))
        (setq pts (cddr pts))
      )
      ;; Calculate the centroid
      (setq centroidX 0.0)
      (setq centroidY 0.0)
      (setq n (length vertices))
      (foreach pt vertices
        (setq centroidX (+ centroidX (car pt)))
        (setq centroidY (+ centroidY (cadr pt)))
      )
      (setq centroidX (/ centroidX n))
      (setq centroidY (/ centroidY n))
      ;; Display the area at the centroid
      (setq textObj (vla-addMText
                      (vla-get-ModelSpace (vla-get-ActiveDocument (vlax-get-acad-object)))
                      (vlax-3d-point (list centroidX centroidY 0.0))
                      50.0 ; Text width
                      (strcat "Area: " (rtos area-sqm 2 2) " m²")
                    ))
      ;; Set additional properties for the text
      (vla-put-Height textObj 500) ; Text height
      (vla-put-AttachmentPoint textObj acAttachmentPointMiddleCenter) ; Centered text
      ;; Notify the user
      (princ (strcat "\nArea of the polygon: " (rtos area-sqm 2 2) " square meters"))
      (princ (strcat "\nCentroid: (" (rtos centroidX 2 3) ", " (rtos centroidY 2 3) ")"))
    )
  )
  ;; Prompt the user for a point to display the total area
  (setq insert-point (getpoint "\nSpecify a point to display the total area: "))
  ;; Display the total area as text at the specified location
  (setq textObj (vla-addMText
                  (vla-get-ModelSpace (vla-get-ActiveDocument (vlax-get-acad-object)))
                  (vlax-3d-point (list (car insert-point) (cadr insert-point) 0.0))
                  100.0 ; Text width
                  (strcat "Total Area: " (rtos total-area 2 2) " m²")
                ))
  ;; Set additional properties for the text
  (vla-put-Height textObj 500) ; Text height
  (vla-put-AttachmentPoint textObj acAttachmentPointMiddleCenter) ; Centered text
  ;; Notify the user about the total area
  (princ (strcat "\nTotal area of all polygons: " (rtos total-area 2 2) " square meters"))
  (princ "\nFinished processing polygons.") ; Notify user when done
  (princ) ; Exit the function
)