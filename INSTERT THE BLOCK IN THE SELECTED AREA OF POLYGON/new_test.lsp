;; ;; (defun line ( / p1 p2 c)
;; ;;   (entmake
;; ;;     (list
;; ;;       (cons 0 "LINE")      ; Entity type
;; ;;       (cons 10 p1)         ; Start point
;; ;;       (cons 11 p2)         ; End point
;; ;;       (cons 8 "0")         ; Layer
;; ;;       (cons 62 c)          ; Color (Red)
;; ;;     )
;; ;;   )
;; ;; )

;; ;; (defun C:GET ()
;; ;;   ;; Select the first block
;; ;;   (setq blk (car (entsel "\nSelect a block reference: ")))
;; ;;   ;; (setq blk2 (car (entsel "\nSelect a block reference to add after the circle: ")))
;; ;;   ;; Process the first block selection
;; ;;   (if blk
;; ;;     (progn
;; ;;       (setq blkname (cdr (assoc 2 (entget blk))))
;; ;;       ;; Get all blocks in the drawing
;; ;;       (setq ssb (ssget '((0 . "INSERT"))))
;; ;;       (if ssb
;; ;;         (progn
;; ;;           ;; Initialize variables
;; ;;           (setq i 0 midpoints1 '() horiz-midpoints '() horiz '())
;; ;;           ;; Loop through the selection set
;; ;;           (while (< i (sslength ssb))
;; ;;             (setq blk (ssname ssb i))
;; ;;             (setq blkobj (vlax-ename->vla-object blk))
;; ;;             ;; Check if the block name matches the first block
;; ;;             (if (= (vla-get-effectivename blkobj) blkname)
;; ;;               (progn
;; ;;                 ;; Get the bounding box of the block
;; ;;                 (vla-getboundingbox blkobj 'MinPt 'MaxPt)
;; ;;                 (setq pt1 (vlax-safearray->list MinPt))
;; ;;                 (setq pt2 (vlax-safearray->list MaxPt))

;; ;;                 ;; Calculate the midpoint
;; ;;                 (setq midpt (list (/ (+ (car pt1) (car pt2)) 2) (/ (+ (cadr pt1) (cadr pt2)) 2)))
;; ;;                 ;; Add midpoint to the list
;; ;;                 (setq midpoints1 (append midpoints1 (list midpt)))
;; ;;                 ;; Insert the second block at the midpoint using entmake
;; ;;                 (entmake
;; ;;                   (list
;; ;;                     (cons 0 "INSERT")           ; Entity type
;; ;;                     (cons 2 "UPRIGHT SP") ; Block name
;; ;;                     (cons 10 midpt)            ; Insertion point
;; ;;                     (cons 41 1.0)             ; Scale X
;; ;;                     (cons 42 1.0)             ; Scale Y
;; ;;                     (cons 43 1.0)             ; Scale Z
;; ;;                     (cons 50 0.0)             ; Rotation angle
;; ;;                     (cons 8 "0")              ; Layer
;; ;;                   )
;; ;;                 )
;; ;;               )
;; ;;             )
;; ;;             ;; Increment the loop counter
;; ;;             (setq i (1+ i))
;; ;;           )
;; ;;           (princ "\nMidpoints: ")(princ midpoints1)(princ "\n")
;; ;;         )
;; ;;         (princ "\nNo blocks selected.")
;; ;;       )
;; ;;     )
;; ;;     (princ "\nNo first block selected.")
;; ;;   )
;; ;;   (princ) ; Clean exit
;; ;; )



;; (defun line (p1 p2 c)
;;   ;; Function to draw a line between two points with a specific color
;;   (entmake
;;     (list
;;       (cons 0 "LINE")      ; Entity type
;;       (cons 10 p1)         ; Start point
;;       (cons 11 p2)         ; End point
;;       (cons 8 "0")         ; Layer
;;       (cons 62 c)          ; Color (Red)
;;     )
;;   )
;; )

;; (defun C:GET ()
;;   ;; Select the first block
;;   (setq blk (car (entsel "\nSelect a block reference: ")))
;;   ;; Process the first block selection
;;   (if blk
;;     (progn
;;       (setq blkname (cdr (assoc 2 (entget blk))))
;;       ;; Get all blocks in the drawing
;;       (setq ssb (ssget '((0 . "INSERT"))))
;;       (if ssb
;;         (progn
;;           ;; Initialize variables
;;           (setq i 0 midpoints1 '())
;;           ;; Loop through the selection set
;;           (while (< i (sslength ssb))
;;             (setq blk (ssname ssb i))
;;             (setq blkobj (vlax-ename->vla-object blk))
;;             ;; Check if the block name matches the first block
;;             (if (= (vla-get-effectivename blkobj) blkname)
;;               (progn
;;                 ;; Get the bounding box of the block
;;                 (vla-getboundingbox blkobj 'MinPt 'MaxPt)
;;                 (setq pt1 (vlax-safearray->list MinPt))
;;                 (setq pt2 (vlax-safearray->list MaxPt))

;;                 ;; Calculate the midpoint
;;                 (setq midpt (list (/ (+ (car pt1) (car pt2)) 2) (/ (+ (cadr pt1) (cadr pt2)) 2)))
;;                 ;; Add midpoint to the list
;;                 (setq midpoints1 (append midpoints1 (list midpt)))
;;               )
;;             )
;;             ;; Increment the loop counter
;;             (setq i (1+ i))
;;           )
;;           (foreach p1 midpoints1
;;             (foreach p2 midpoints1
;;               (cond
;;                 ;; Horizontal line (same Y value, different X)
;;                 ((and (not (equal p1 p2))
;;                       (equal (cadr p1) (cadr p2))) ; Same Y value
                      
;;                  (progn
;;                    (setq horiz (append horiz (list (list p1 p2))))
;;                    ;; Calculate and store the midpoint of the horizontal line
;;                    (setq horiz-midpt (list (/ (+ (car p1) (car p2)) 2) (cadr p1)))
;;                    (setq horiz-midpoints (append horiz-midpoints (list horiz-midpt)))

;;                    ;; Draw the horizontal line in red
;;                     (line p1 p2 1)
;;                  )
;;                 )
;;                 ;; Vertical line (same X value, different Y)
;;                 ((and (not (equal p1 p2))
;;                       (equal (car p1) (car p2))) ; Same X value
;;                   (line p1 p2 2) ; Draw the vertical line in green
;;                 )
;;               )
;;             )
;;           )
;;           (princ "\nMidpoints processed and lines drawn where applicable.")
;;         )
;;         (princ "\nNo blocks selected.")
;;       )
;;     )
;;     (princ "\nNo first block selected.")
;;   )
;;   (princ) ; Clean exit
;; )
















(defun C:GET200 ()
  ;; Select the first block
  (setq blk (car (entsel "\nSelect a block reference: ")))
  (setq blk2 (car (entsel "\nSelect a block reference to add after the circle: ")))
  ;; Process the first block selection
  (if blk
    (progn
      (setq blkname (cdr (assoc 2 (entget blk))))
      ;; Get all blocks in the drawing
      (setq ssb (ssget '((0 . "INSERT"))))
      (if ssb
        (progn
          ;; Initialize variables
          (setq i 0 midpoints1 '() horiz-midpoints '() vert-midpoints '() )
          ;; Loop through the selection set
          (while (< i (sslength ssb))
            (setq blk (ssname ssb i))
            (setq blkobj (vlax-ename->vla-object blk))
            ;; Check if the block name matches the first block
            (if (= (vla-get-effectivename blkobj) blkname)
              (progn
                ;; Get the bounding box of the block
                (vla-getboundingbox blkobj 'MinPt 'MaxPt)
                (setq pt1 (vlax-safearray->list MinPt))
                (setq pt2 (vlax-safearray->list MaxPt))

                ;; Calculate the midpoint
                (setq midpt (list (/ (+ (car pt1) (car pt2)) 2) (/ (+ (cadr pt1) (cadr pt2)) 2)))
                ;; Add midpoint to the list
                (setq midpoints1 (append midpoints1 (list midpt)))
                ;; Insert the second block at the midpoint using entmake
                (entmake
                  (list
                    (cons 0 "INSERT")           ; Entity type
                    (cons 2 (cdr (assoc 2 (entget blk2)))) ; Block name
                    (cons 10 midpt)            ; Insertion point
                    (cons 41 1.0)             ; Scale X
                    (cons 42 1.0)             ; Scale Y
                    (cons 43 1.0)             ; Scale Z
                    (cons 50 0.0)             ; Rotation angle
                    (cons 8 "0")              ; Layer
                  )
                )
              )
            )
            ;; Increment the loop counter
            (setq i (1+ i))
          )

          ;; Classify midpoints into horizontal and vertical groups
          (foreach p1 midpoints1
            (foreach p2 midpoints1
              (cond
                ;; Horizontal pair
                ((and (not (equal p1 p2))
                      (equal (cadr p1) (cadr p2))) ; Same Y value
                      (progn
                        ;; (setq horiz-midpoints (append horiz-midpoints (list p1 p2)))
                        ;; (setq midpoint_sprinck_horiz (append midpoint_sprinck_horiz (list (/ (+ (car p1) (car p2)) 2) (cadr p1))))
                        (setq horiz-midpt (list (/ (+ (car p1) (car p2)) 2) (cadr p1)))
                        (setq horiz-midpoints (append horiz-midpoints (list horiz-midpt)))
                      )
                        
                )
                 ;(setq horiz-midpoints (append horiz-midpoints (list p1 p2))))
                ;; Vertical pair
                ((and (not (equal p1 p2))
                      (equal (car p1) (car p2))) ; Same X value
                  (progn
                    ;; (setq vert-midpoints (append vert-midpoints (list p1 p2)))
                    ;; (setq midpoint_sprinck_vert (append midpoint_sprinck_vert (list (car p1) (/ (+ (cadr p1) (cadr p2)) 2))))
                    (setq vert-midpt (list (car p1) (/ (+ (cadr p1) (cadr p2)) 2)))
                    (setq vert-midpoints (append vert-midpoints (list vert-midpt)))
                  )
                )  
              )
            )
          )

          ;; Ensure unique points in the horizontal and vertical midpoint lists

          ;; (setq horiz-midpoints (unique-values horiz-midpt))
          (princ "horiz-midpoints : ")(princ horiz-midpoints)(princ "\n")
          ;; (setq vert-midpoints (unique-values vert-midpt))
          (princ "vert-midpoints : ")(princ vert-midpoints)(princ "\n")

          ;; Decide whether to draw horizontal or vertical lines
          (if (> (length horiz-midpoints) (length vert-midpoints))
            (progn
              (princ "\nDrawing horizontal lines...\n")
              (foreach p1 horiz-midpoints
                (foreach p2 horiz-midpoints
                  (if (and (not (equal p1 p2))
                           (equal (cadr p1) (cadr p2))) ; Same Y value
                    (entmake
                      (list
                        (cons 0 "LINE")      ; Entity type
                        (cons 10 p1)         ; Start point
                        (cons 11 p2)         ; End point
                        (cons 8 "0")         ; Layer
                        (cons 62 1)          ; Color (Red)
                      )
                    )
                  )
                )
              )
              (princ "midpoint_sprinck_horiz : ")(princ midpoint_sprinck_horiz)(princ "\n")
              (if (> (length horiz-midpoints) 1)
                (foreach p1 horiz-midpoints
                  (foreach p2 horiz-midpoints
                  ;; (princ "p1 : ")(princ p1)(princ "\n")
                  ;; (princ "p2 : ")(princ p2)(princ "\n") 
                    (if (not (equal p1 p2))
                      (entmake
                        (list
                          (cons 0 "LINE")      ; Entity type
                          (cons 10 p1)         ; Start point
                          (cons 11 p2)         ; End point
                          (cons 8 "0")         ; Layer
                          (cons 62 3)          ; Color (Green)
                        )
                      )
                    )
                  )
                )
              )
            )
            (progn
              (princ "\nDrawing vertical lines...\n")
              (foreach p1 vert-midpoints
                (foreach p2 vert-midpoints
                  ;; (princ "p1 : ")(princ p1)(princ "\n")
                  ;; (princ "p2 : ")(princ p2)(princ "\n") 
                  (if (and (not (equal p1 p2))
                           (equal (car p1) (car p2))) ; Same X value
                    (entmake
                      (list
                        (cons 0 "LINE")      ; Entity type
                        (cons 10 p1)         ; Start point
                        (cons 11 p2)         ; End point
                        (cons 8 "0")         ; Layer
                        (cons 62 2)          ; Color (Yellow)
                      )
                    )
                  )
                )
              )
              (if (> (length vert-midpoints) 1)
                (foreach p1 vert-midpoints
                  (foreach p2 vert-midpoints
                    (if (not (equal p1 p2))
                      (entmake
                        (list
                          (cons 0 "LINE")      ; Entity type
                          (cons 10 p1)         ; Start point
                          (cons 11 p2)         ; End point
                          (cons 8 "0")         ; Layer
                          (cons 62 3)          ; Color (Green)
                        )
                      )
                    )
                  )
                )
              )
            )
          )

          ;; Message to indicate processing is complete
          (princ "\nAll matching blocks processed and lines drawn.")
        )
        (princ "\nNo blocks selected.")
      )
    )
    (princ "\nNo first block selected.")
  )
  (princ) ; Clean exit
)


(defun unique-values (lst)
  (if lst
    (cons
      (car lst)
      (unique-values
        (vl-remove (car lst) lst) ; Remove all occurrences of the first element
      )
    )
    nil
  )
)