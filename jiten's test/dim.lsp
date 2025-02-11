;; (defun c:PolyDim ( / ent ename verts data pt1 pt2)
;;   ;; Prompt user to select a polygon
;;   (setq ent (entsel "\nSelect a polygon: "))
;;   (if (and ent (setq ename (car ent)))
;;     (progn
;;       ;; Get the entity's data
;;       (setq data (entget ename)
;;             verts nil)
;;       (princ "data : ")(princ data)(princ "\n")
;;       ;; Extract vertices from group 10 codes
;;       (foreach x data
;;         (princ "x : ")(princ x) (princ "\n")
;;         (if (= (car x) 10)
;;           (setq verts (append verts (list (cdr x))))
;;         )
;;         (princ "varts : ")(princ verts)(princ "\n")
;;       )
;;       ;; Loop through vertices and add dimensions
;;       (if (> (length verts) 1)
;;         (progn
;;           (setq pt1 (car verts)) ; Start with the first vertex
;;           (princ "\n")(princ "pt1 : ")(princ pt1)(princ "\n")
;;           (foreach pt2 (append (cdr verts) (list pt1)) ; Loop through each edge
;;             (princ "\n")(princ "pt2 : ")(princ pt2)(princ "\n")
;;             (progn
;;               ;; Determine if the edge is horizontal or vertical
;;               (if (equal (cadr pt1) (cadr pt2) 0.001) ; Same Y, horizontal edge
;;                 (command "_DIMLINEAR" pt1 pt2 pt1) ; Use DIMLINEAR
;;                 (if (equal (car pt1) (car pt2) 0.001) ; Same X, vertical edge
;;                   (command "_DIMLINEAR" pt1 pt2 pt2) ; Use DIMLINEAR
;;                   (command "_DIMALIGNED" pt1 pt2 pt2) ; Use DIMALIGNED for angled edge
;;                 )
;;               )
;;               (setq pt1 pt2) ; Update for the next edge
;;             )
;;           )
;;         )
;;         (princ "\nNot enough vertices to add dimensions.")
;;       )
;;     )
;;     (princ "\nInvalid selection.")
;;   )
;;   (princ)
;; )

(defun c:Poly_Dim ( / sel ename data verts pt1 pt2 i)
  ;; Prompt user to select multiple lines or polylines using ssget
  (setq sel (ssget ":S" '((0 . "LINE,LWPOLYLINE,POLYLINE"))))
  (if sel
    (progn
      ;; Iterate through each selected entity
      (setq i 0)
      (setq a (sslength sel))
      (princ "\n")(princ a)(princ "\n")
      (repeat (sslength sel)
        (setq ename (ssname sel i)) ; Get the entity's name
        (setq data (entget ename)
              verts nil)
        
        (cond
          ;; Handle LWPOLYLINE or POLYLINE
          ((or (= (cdr (assoc 0 data)) "LWPOLYLINE")
               (= (cdr (assoc 0 data)) "POLYLINE"))
           (princ (strcat "\nEntity " (itoa (1+ i)) " is a POLYLINE."))
           ;; Extract vertices for LWPOLYLINE
           (foreach x data
             (if (= (car x) 10)
               (setq verts (append verts (list (cdr x))))))
          )
          
          ;; Handle LINE
          ((= (cdr (assoc 0 data)) "LINE")
           (princ (strcat "\nEntity " (itoa (1+ i)) " is a LINE."))
           (setq verts (list (cdr (assoc 10 data)) (cdr (assoc 11 data)))))
          
          ;; Unsupported entity (this should not happen due to ssget filter)
          (t (princ "\nInvalid entity type. Only LINE and POLYLINE are supported."))
        )

        ;; Add dimensions if vertices are valid
        (if (> (length verts) 1)
          (progn
            (setq pt1 (car verts)) ; Start with the first vertex
            (foreach pt2 (append (cdr verts) (list pt1)) ; Loop through each edge
              (progn
                ;; Determine if the edge is horizontal or vertical
                (if (equal (cadr pt1) (cadr pt2) 0.001) ; Same Y, horizontal edge
                  (command "_DIMLINEAR" pt1 pt2 pt1) ; Use DIMLINEAR
                  (if (equal (car pt1) (car pt2) 0.001) ; Same X, vertical edge
                    (command "_DIMLINEAR" pt1 pt2 pt2) ; Use DIMLINEAR
                    (command "_DIMALIGNED" pt1 pt2 pt2) ; Use DIMALIGNED for angled edge
                  )
                )
                (setq pt1 pt2) ; Update for the next edge
              )
            )
          )
          (princ "\nNot enough vertices to add dimensions.")
        )
        (setq i (1+ i)) ; Increment the index to select the next entity
      )
    )
    (princ "\nInvalid selection or no entity selected.")
  )
  (princ)
)

(defun calculate-offset (pt1 pt2 offset)
  (let* ((dx (- (car pt2) (car pt1)))
         (dy (- (cadr pt2) (cadr pt1)))
         (length (sqrt (+ (* dx dx) (* dy dy))))
         (nx (/ (- dy) length)) ; Normalized perpendicular vector (X)
         (ny (/ dx length)))   ; Normalized perpendicular vector (Y)
    (list (+ (car pt1) (* nx offset))
          (+ (cadr pt1) (* ny offset))))
)

(setq ht  (* 1.0 (getvar 'dimtxt) (if (= 0 (getvar 'dimanno)) (getvar 'dimscale) (/ 1.0 (getvar 'cannoscalevalue))))
        )

(setq pt3 (if
              (or (equal rad 0.0 1e-8) (eq (cadr opt) "c2"))
              (if
                (eq (car opt) "b0")
                (polar pm (+ (atan (/ (sin u) (cos u))) (/ pi 2.0)) ht)
                (polar pm (- (atan (/ (sin u) (cos u))) (/ pi 2.0)) (* 1.75 ht))
                )
              (if
                (eq (cadr opt) "c0")
                (polar pm (angle pm pc) (if (<= 1e-4 (angle pc pm) pi) (* 1.75 ht) ht))
                (polar pm (angle pc pm) (if (<= 1e-4 (angle pc pm) pi) ht (* 1.75 ht)))
              )
            )
)

(defun c:PolyDim ( / sel ename data verts pt1 pt2 pt3 offset i)
  ;; Prompt user to select multiple lines or polylines using ssget
  (setq sel (ssget ":S" '((0 . "LINE,LWPOLYLINE,POLYLINE"))))
  (if sel
    (progn
      ;; Set the vertical offset for the dimension placement
      (setq offset 10000)  ; Adjust this value to control how far above the line the dimension will appear
      ;; Iterate through each selected entity
      (setq i 0)
      (repeat (sslength sel)
        (setq ename (ssname sel i)) ; Get the entity's name
        (setq data (entget ename)
              verts nil)
        
        (cond
          ;; Handle LWPOLYLINE or POLYLINE
          ((or (= (cdr (assoc 0 data)) "LWPOLYLINE")
               (= (cdr (assoc 0 data)) "POLYLINE"))
           (princ (strcat "\nEntity " (itoa (1+ i)) " is a POLYLINE."))
           ;; Extract vertices for LWPOLYLINE
           (foreach x data
             (if (= (car x) 10)
               (setq verts (append verts (list (cdr x))))))
          )
          
          ;; Handle LINE
          ((= (cdr (assoc 0 data)) "LINE")
           (princ (strcat "\nEntity " (itoa (1+ i)) " is a LINE."))
           (setq verts (list (cdr (assoc 10 data)) (cdr (assoc 11 data)))))
          
          ;; Unsupported entity (this should not happen due to ssget filter)
          (t (princ "\nInvalid entity type. Only LINE and POLYLINE are supported."))
        )

        ;; Add dimensions if vertices are valid
        (if (> (length verts) 1)
          (progn
            (setq pt1 (car verts)) ; Start with the first vertex
            (foreach pt2 (append (cdr verts) (list pt1)) ; Loop through each edge
              (progn
                ;; Determine if the edge is horizontal or vertical
                (if (equal (cadr pt1) (cadr pt2) 0.001) ; Same Y, horizontal edge
                    (setq pt3 (list (car pt1) (+ (cadr pt1) offset))) ; Offset above the line for horizontal dimension
                    (if (equal (car pt1) (car pt2) 0.001) ; Same X, vertical edge
                        (setq pt3 (list (+ (car pt1) offset) (cadr pt1))) ; Offset above the line for vertical dimension
                        (setq pt3 (list (+ (car pt1) offset) (+ (cadr pt1) offset))) ; Offset for angled dimension
                    )
                )
                
                ;; Use appropriate dimension type
                (if (equal (cadr pt1) (cadr pt2) 0.001) ; Same Y, horizontal edge
                  (command "_DIMLINEAR" pt1 pt2 pt3) ; Use DIMLINEAR with the offset point
                  (if (equal (car pt1) (car pt2) 0.001) ; Same X, vertical edge
                    (command "_DIMLINEAR" pt1 pt2 pt3) ; Use DIMLINEAR with the offset point
                    (command "_DIMALIGNED" pt1 pt2 pt3) ; Use DIMALIGNED for angled edge
                  )
                )
                
                (setq pt1 pt2) ; Update for the next edge
              )
            )
          )
          (princ "\nNot enough vertices to add dimensions.")
        )
        (setq i (1+ i)) ; Increment the index to select the next entity
      )
    )
    (princ "\nInvalid selection or no entity selected.")
  )
  (princ)
)