(defun c:PrintPolylineLengths ()
  (vl-load-com)
  (setq ent (car (ssget "\nSelect a polyline: "))) ; `entsel` prompts the user to select an entity and returns a list containing the entity name and the point selected
  (if (and ent (eq (cdr (assoc 0 (entget ent))) "LWPOLYLINE")) ; Check if it's a lightweight polyline
    (progn
      (setq vlaPoly (vlax-ename->vla-object ent)) ; Convert entity to VLA object
      (setq vert-count (vlax-get-property vlaPoly 'Coordinates)) ; Get vertices
      (setq coords (vlax-safearray->list vert-count)) ; Convert coordinates to a list
      (setq num-points (/ (length coords) 2)) ; Get the number of points
      (setq i 0 total-length 0)
      (while (< i (- num-points 1))
        (setq p1 (list (nth (* 2 i) coords) (nth (+ 1 (* 2 i)) coords))) ; Point 1
        (setq p2 (list (nth (* 2 (+ i 1)) coords) (nth (+ 1 (* 2 (+ i 1))) coords))) ; Point 2
        (setq length (distance p1 p2)) ; Calculate length of the segment
        (setq total-length (+ total-length length)) ; Accumulate total length
        (princ (strcat "\nLength of side " (itoa (+ i 1)) ": " (rtos length 2 2))) ; Print length
        (setq i (+ i 1)) ; Increment counter
      )
      (if (vlax-get-property vlaPoly 'Closed) ; Check if the polyline is closed
        (progn
          (setq p1 (nth 0 coords) (nth 1 coords)) ; First point
          (setq p2 (nth (- (length coords) 2) coords) (nth (- (length coords) 1) coords)) ; Last point
          (setq length (distance p1 p2)) ; Calculate length of the closing segment
          (setq total-length (+ total-length length)) ; Add to total length
          (princ (strcat "\nLength of side " (itoa num-points) ": " (rtos length 2 2))) ; Print length
        )
      )
      (princ (strcat "\nTotal polyline length: " (rtos total-length 2 2))) ; Print total length
    )
    (princ "\nSelected object is not a polyline.") ; Error message for non-polyline
  )
  (princ)
)

(defun distance (p1 p2) ; Helper function to calculate distance between two points
  (let ((x1 (car p1)) (y1 (cadr p1)) (x2 (car p2)) (y2 (cadr p2)))
    (sqrt (+ (expt (- x2 x1) 2) (expt (- y2 y1) 2))))
)