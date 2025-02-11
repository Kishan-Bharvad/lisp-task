(defun c:FindAndSumPolygonAreas ()
  (setq conversionFactor 1.0) ; Adjust this based on your drawing units
  (setq polygonAreas '())    ; Initialize an empty list to store areas
  (setq totalArea 0.0)       ; Initialize the total area
  (while
    (setq selectedObject (entsel "\nSelect a polygon (or press Enter to finish): "))
    (progn
      (setq obj (vlax-ename->vla-object (car selectedObject)))
      (if (and obj (vlax-property-available-p obj 'Area))
        (progn
          (setq area (vla-get-Area obj))
          (setq areaInMeters (* area conversionFactor))
          (setq polygonAreas (cons areaInMeters polygonAreas)) ; Add area to the list
          (setq totalArea (+ totalArea areaInMeters))          ; Accumulate total area
          (princ (strcat "\nArea added: " (rtos areaInMeters 2 2) " m²"))
        )
        (princ "\nSelected object does not have an area property.")
      )
    )
  )
  (princ (strcat "\nAll polygon areas (m²): " (apply 'strcat (mapcar (lambda (x) (strcat (rtos x 2 2) " ")) (reverse polygonAreas)))))
  (princ (strcat "\nTotal area of all polygons: " (rtos totalArea 2 2) " m²"))
  (princ)
)