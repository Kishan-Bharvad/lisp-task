
(defun c:AP1 (/ ent obj area area-sqm)
  (setq ent (car (entsel "\nSelect a polygon: ")))
  (setq obj (vlax-ename->vla-object ent))
  (setq area (vla-get-area obj))
  (setq area-sqm (/ area 1000000.0)) ; Convert square millimeters to square meters
  (princ (strcat "\nThe area of the polygon is: " (rtos area-sqm 2 2) " square meters"))
  (princ)
)