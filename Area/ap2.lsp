(defun c:AP2 (/ ent obj area area-sqm areas total-area)  ; Declare local variables
  (setq areas '()) ; Initialize an empty list to store areas
  (while (setq ent (car (entsel "\nSelect a polygon (Press Enter to finish): "))) ; Loop until the user presses Enter
    (setq obj (vlax-ename->vla-object ent)) ; Get the object from the selected entity
    (setq area (vla-get-area obj)) ; Get the area in square millimeters
    (setq area-sqm (/ area 1000000.0)) ; Convert square millimeters to square meters
    (setq areas (cons area-sqm areas)) ; Add the area to the list
    (princ (strcat "\nArea of the selected polygon: " (rtos area-sqm 2 2) " square meters"))
  )
  (setq total-area (apply '+ areas)) ; Calculate the sum of all areas
  (princ "\nAll areas (in square meters):")
  (foreach a (reverse areas) ; Display the areas in the order selected
    (princ (strcat "\n" (rtos a 2 2)))
  )
  (princ (strcat "\nTotal area: " (rtos total-area 2 2) " square meters")) ; Display the total area
  (princ) ; End the function
)