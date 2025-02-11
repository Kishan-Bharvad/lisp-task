(defun C:spget ()
  ;; Select the first block
  (setq blk (car (entsel "\nSelect the first block reference: ")))
  (setq blk2 (car (entsel "\nSelect the second block reference to add after the circle: ")))


  ;; Process the first block selection
  ;; ( while blk
  (if blk
   
    (progn
      (setq blkname (cdr (assoc 2 (entget blk))))
      ;; Get all blocks in the drawing
      ( while blk
      (setq ssb (ssget '((0 . "INSERT"))))
      (if ssb
        (progn
          ;; Initialize variables
          (setq i 0 midpoints1 '() horiz-midpoints '() vert-midpoints '() line-midpoints '() single-midpoints '())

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

                ;; Insert the second block at the midpoint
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
                      (equal (cadr p1) (cadr p2) 2)) ; Same Y value
                 (setq horiz-midpoints (append horiz-midpoints (list p1 p2))))
                ;; Vertical pair
                ((and (not (equal p1 p2))
                      (equal (car p1) (car p2) 2)) ; Same X value
                 (setq vert-midpoints (append vert-midpoints (list p1 p2))))
                ;; both points are different
                ((and (not (equal p1 p2 1e-8))
                        (not (equal (car p1) (car p2) 1e-8))
                        (not (equal (cadr p1) (cadr p2) 1e-8))); Same X value
                 (setq single-midpoints (append single-midpoints (list p1 p2))))
              )
            )
          )
          (princ "horiz-midpoints: ")(princ horiz-midpoints)(princ "\n")
          (princ "vert-midpoints: ")(princ vert-midpoints)(princ "\n")
          (princ "single-midpoints: ")(princ single-midpoints)(princ "\n")
          (if (and (> (length horiz-midpoints) 1) (= (length vert-midpoints) 0))
              (foreach p1 horiz-midpoints
                (foreach p2 horiz-midpoints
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
          (if (and (> (length vert-midpoints) 1) (= (length horiz-midpoints) 0))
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
          (if (<= (length single-midpoints) 4)
              (foreach p1 single-midpoints
                (foreach p2 single-midpoints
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
          ;; Draw horizontal or vertical lines based on alignment
          (if (< (length horiz-midpoints) (length vert-midpoints))
            (progn
              (princ "\nDrawing horizontal lines...\n")
              (foreach p1 horiz-midpoints
                (foreach p2 horiz-midpoints
                  (if (and (not (equal p1 p2))
                           (equal (cadr p1) (cadr p2) 2)) ; Same Y value
                    (progn
                      ;; Draw the line
                      (setq line (entmake
                                    (list
                                      (cons 0 "LINE")      ; Entity type
                                      (cons 10 p1)         ; Start point
                                      (cons 11 p2)         ; End point
                                      (cons 8 "0")         ; Layer
                                      (cons 62 1)          ; Color (Red)
                                    )
                                  )
                      )
                      ;; Store the midpoint of this line
                      (setq midline (list (/ (+ (car p1) (car p2)) 2) (cadr p1)))
                      (setq line-midpoints (append line-midpoints (list midline)))
                    )
                  )
                )
              )
            )
            (progn
              (princ "\nDrawing vertical lines...\n")
              (foreach p1 vert-midpoints
                (foreach p2 vert-midpoints
                  (if (and (not (equal p1 p2))
                           (equal (car p1) (car p2) 2)) ; Same X value
                    (progn
                      ;; Draw the line
                      (setq line (entmake
                                    (list
                                      (cons 0 "LINE")      ; Entity type
                                      (cons 10 p1)         ; Start point
                                      (cons 11 p2)         ; End point
                                      (cons 8 "0")         ; Layer
                                      (cons 62 2)          ; Color (Yellow)
                                    )
                                  )
                      )
                      ;; Store the midpoint of this line
                      (setq midline (list (car p1) (/ (+ (cadr p1) (cadr p2)) 2)))
                      (setq line-midpoints (append line-midpoints (list midline)))
                    )
                  )
                )
              )
            )
          )
          
          (princ "line-midpoints: ")(princ line-midpoints)(princ "\n")
          ;; Now, connect the midpoints of the lines
          (foreach p1 line-midpoints
            (foreach p2 line-midpoints
              (if (and (not (equal p1 p2 1e-8)))
                (progn
                  ;; Draw a line between midpoints regardless of alignment
                  (entmake
                    (list
                      (cons 0 "LINE")      ; Entity type
                      (cons 10 p1)         ; Start point
                      (cons 11 p2)         ; End point
                      (cons 8 "0")         ; Layer
                      (cons 62 3)          ; Color (Blue)
                    )
                  )
                )
              )
            )
          )

          ;; Message to indicate processing is complete
          (princ "\nAll matching blocks processed, lines drawn, and midpoints connected.")
        )
        (princ "\nNo blocks found in the drawing.")
      )
    )
    (princ "\nNo first block selected.")
   )
 )
  (princ) ; Clean exit
)