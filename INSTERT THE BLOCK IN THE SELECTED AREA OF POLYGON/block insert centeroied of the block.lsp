;; (defun c:getc123 ()
;;   ;; Select the first block
;;   (setq blk (car (entsel "\nSelect a block reference: ")))
;;   (setq blk2 (car (entsel "\nSelect a block reference to add after the circle: ")))  
;;   ;; Process the first block selection
;;   (if blk
;;     (progn
;;       (setq blkname (cdr (assoc 2 (entget blk))))
;;       ;; Get all blocks in the drawing
;;       (setq ssb (ssget '((0 . "INSERT"))))
;;       (if ssb
;;         (progn
;;           ;; Loop through the selection set
;;           (setq i 0)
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
;;                 ;; Insert the second block at the midpoint using entmake
;;                 (entmake
;;                   (list
;;                     (cons 0 "INSERT")           ; Entity type
;;                     (cons 2 blkname_2)         ; Block name
;;                     (cons 10 midpt)            ; Insertion point
;;                     (cons 41 1.0)             ; Scale X
;;                     (cons 42 1.0)             ; Scale Y
;;                     (cons 43 1.0)             ; Scale Z
;;                     (cons 50 0.0)             ; Rotation angle
;;                     (cons 8 "0")              ; Layer
;;                   )
;;                 )
;;               )
;;             )
;;             ;; Increment the loop counter
;;             (setq i (1+ i))
;;           )
;;           (princ "\nAll matching blocks processed.")
;;         )
;;         (princ "\nNo blocks selected.")
;;       )
;;     )
;;     (princ "\nNo first block selected.")
;;   )
;;   (princ) ; Clean exit
;; )


;; (defun c:getc123 ()
;;   ;; Select the first block
;;   (setq blk (car (entsel "\nSelect a block reference: ")))
;;   (setq blk2 (car (entsel "\nSelect a block reference to add after the circle: ")))
;;   ;; Process the first block selection
;;   (if blk
;;     (progn
;;       (setq blkname (cdr (assoc 2 (entget blk))))
;;       ;; Get all blocks in the drawing
;;       (setq ssb (ssget '((0 . "INSERT"))))
;;       (if ssb
;;         (progn
;;           ;; Initialize variables
;;           (setq i 0 midpoints '())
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
;;                 (setq midpoints (append midpoints (list midpt)))
;;                 ;; Insert the second block at the midpoint using entmake
;;                 (entmake
;;                   (list
;;                     (cons 0 "INSERT")           ; Entity type
;;                     (cons 2 (cdr (assoc 2 (entget blk2)))) ; Block name
;;                     (cons 10 midpt)            ; Insertion point
;;                     (cons 41 1.0)             ; Scale X
;;                     (cons 42 1.0)             ; Scale Y
;;                     (cons 43 1.0)             ; Scale Z
;;                     (cons 50 0.0)             ; Rotation angle
;;                     (cons 8 "0")              ; Layer
;;                   )
;;                 )
;;               )
;;             )
;;             ;; Increment the loop counter
;;             (setq i (1+ i))
;;           )
;;           (princ "midpoints: ")(princ midpoints)(princ "\n")
;;           ;; Draw lines between consecutive midpoints
;;           (if (> (length midpoints) 1)
;;             (progn
;;               (setq prevpt (car midpoints))
;;               (foreach pt (cdr midpoints)
;;                 (princ "prevpt: ")(princ prevpt)(princ "\n")
;;                 (princ "pt: ")(princ pt)(princ "\n")
;;                 (entmake
;;                   (list
;;                     (cons 0 "LINE")      ; Entity type
;;                     (cons 10 prevpt)     ; Start point
;;                     (cons 11 pt)         ; End point
;;                     (cons 8 "0")         ; Layer
;;                     (cons 62 1)          ; Color
;;                   )
;;                 )
;;                 (setq prevpt pt)
;;               )
;;             )
;;           )
;;           (princ "\nAll matching blocks processed and lines drawn.")
;;         )
;;         (princ "\nNo blocks selected.")
;;       )
;;     )
;;     (princ "\nNo first block selected.")
;;   )
;;   (princ) ; Clean exit
;; )






;; (defun c:getc1234 ()
;;   ;; Select the first block
;;   (setq blk (car (entsel "\nSelect a block reference: ")))
;;   (setq blk2 (car (entsel "\nSelect a block reference to add after the circle: ")))
;;   ;; Process the first block selection
;;   (if blk
;;     (progn
;;       (setq blkname (cdr (assoc 2 (entget blk))))
;;       ;; Get all blocks in the drawing
;;       (setq ssb (ssget '((0 . "INSERT"))))
;;       (if ssb
;;         (progn
;;           ;; Initialize variables
;;           (setq i 0 midpoints '())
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
;;                 (setq midpoints (append midpoints (list midpt)))
;;                 ;; Insert the second block at the midpoint using entmake
;;                 (entmake
;;                   (list
;;                     (cons 0 "INSERT")           ; Entity type
;;                     (cons 2 (cdr (assoc 2 (entget blk2)))) ; Block name
;;                     (cons 10 midpt)            ; Insertion point
;;                     (cons 41 1.0)             ; Scale X
;;                     (cons 42 1.0)             ; Scale Y
;;                     (cons 43 1.0)             ; Scale Z
;;                     (cons 50 0.0)             ; Rotation angle
;;                     (cons 8 "0")              ; Layer
;;                   )
;;                 )
;;               )
;;             )
;;             ;; Increment the loop counter
;;             (setq i (1+ i))
;;           )
;;           (princ "\nMidpoints calculated.")
;;           ;; Draw horizontal and vertical lines between midpoints
;;           (if (> (length midpoints) 1)
;;             (progn
;;               (foreach p1 midpoints
;;                 (foreach p2 midpoints
;;                   (if (not (equal p1 p2))
;;                     (progn
;;                       ;; Draw horizontal lines if Y coordinates are the same
;;                       (if (equal (cadr p1) (cadr p2))
;;                         (entmake
;;                           (list
;;                             (cons 0 "LINE")       ; Entity type
;;                             (cons 10 p1)         ; Start point
;;                             (cons 11 (list (car p2) (cadr p1))) ; End point
;;                             (cons 8 "0")         ; Layer
;;                             (cons 62 1)         ; Color
;;                           )
;;                         )
;;                       )
;;                       ;; Draw vertical lines if X coordinates are the same
;;                       (if (equal (car p1) (car p2))
;;                         (entmake
;;                           (list
;;                             (cons 0 "LINE")       ; Entity type
;;                             (cons 10 p1)         ; Start point
;;                             (cons 11 (list (car p1) (cadr p2))) ; End point
;;                             (cons 8 "0")         ; Layer
;;                             (cons 62 1)         ; Color
;;                           )
;;                         )
;;                       )
;;                     )
;;                   )
;;                 )
;;               )
;;             )
;;           )
;;           (princ "\nAll matching blocks processed and lines drawn.")
;;         )
;;         (princ "\nNo blocks selected.")
;;       )
;;     )
;;     (princ "\nNo first block selected.")
;;   )
;;   (princ) ; Clean exit
;; )



;; (defun C:GETC123 ()

;;   ;; Select the first block

;;   (setq blk (car (entsel "\nSelect a block reference: ")))

;;   (setq blk2 (car (entsel "\nSelect a block reference to add after the circle: ")))

;;   ;; Process the first block selection

;;   (if blk

;;     (progn

;;       (setq blkname (cdr (assoc 2 (entget blk))))

;;       ;; Get all blocks in the drawing

;;       (setq ssb (ssget '((0 . "INSERT"))))

;;       (if ssb

;;         (progn

;;           ;; Initialize variables

;;           (setq i 0 midpoints '())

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

;;                 (setq midpoints (append midpoints (list midpt)))

;;                 ;; Insert the second block at the midpoint using entmake

;;                 (entmake

;;                   (list

;;                     (cons 0 "INSERT")           ; Entity type

;;                     (cons 2 (cdr (assoc 2 (entget blk2)))) ; Block name

;;                     (cons 10 midpt)            ; Insertion point

;;                     (cons 41 1.0)             ; Scale X

;;                     (cons 42 1.0)             ; Scale Y

;;                     (cons 43 1.0)             ; Scale Z

;;                     (cons 50 0.0)             ; Rotation angle

;;                     (cons 8 "0")              ; Layer

;;                   )

;;                 )

;;               )

;;             )

;;             ;; Increment the loop counter

;;             (setq i (1+ i))

;;           )

;;           (princ "\nMidpoints: ")(princ midpoints)(princ "\n")
 
;;           ;; Draw lines based on conditions (horizontal or vertical)

;;           (foreach p1 midpoints

;;             (foreach p2 midpoints

;;               (cond

;;                 ;; Horizontal line (same Y value)

;;                 ((and (not (equal p1 p2)) (equal (cadr p1) (cadr p2)))

;;                  (entmake

;;                    (list

;;                      (cons 0 "LINE")      ; Entity type

;;                      (cons 10 p1)         ; Start point

;;                      (cons 11 p2)         ; End point

;;                      (cons 8 "0")         ; Layer

;;                      (cons 62 1)          ; Color

;;                    )

;;                  )

;;                 )

;;                 ;; Vertical line (same X value)

;;                 ((and (not (equal p1 p2)) (equal (car p1) (car p2)))

;;                  (entmake

;;                    (list

;;                      (cons 0 "LINE")      ; Entity type

;;                      (cons 10 p1)         ; Start point

;;                      (cons 11 p2)         ; End point

;;                      (cons 8 "0")         ; Layer

;;                      (cons 62 2)          ; Color

;;                    )

;;                  )

;;                 )

;;               )

;;             )

;;           )
 
;;           ;; Message to indicate processing is complete

;;           (princ "\nAll matching blocks processed and lines drawn.")

;;         )

;;         (princ "\nNo blocks selected.")

;;       )

;;     )

;;     (princ "\nNo first block selected.")

;;   )

;;   (princ) ; Clean exit

;; )

 


;; (defun C:GETC123 ()
;;   ;; Select the first block
;;   (setq blk (car (entsel "\nSelect a block reference: ")))
;;   (setq blk2 (car (entsel "\nSelect a block reference to add after the circle: ")))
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
;;                 ;; Insert the second block at the midpoint using entmake
;;                 (entmake
;;                   (list
;;                     (cons 0 "INSERT")           ; Entity type
;;                     (cons 2 (cdr (assoc 2 (entget blk2)))) ; Block name
;;                     (cons 10 midpt)            ; Insertion point
;;                     (cons 41 1.0)             ; Scale X
;;                     (cons 42 1.0)             ; Scale Y
;;                     (cons 43 1.0)             ; Scale Z
;;                     (cons 50 0.0)             ; Rotation angle
;;                     (cons 8 "0")              ; Layer
;;                   )
;;                 )
;;               )
;;             )
;;             ;; Increment the loop counter
;;             (setq i (1+ i))
;;           )
;;           (princ "\nMidpoints: ")(princ midpoints1)(princ "\n")
 
;;           ;; Draw lines based on conditions (horizontal or vertical)
;;           (foreach p1 midpoints1
;;             (foreach p2 midpoints1
;;               (cond
;;                 ;; Horizontal line (same Y value, different X)
;;                 ((and (not (equal p1 p2))
;;                       (equal (cadr p1) (cadr p2))) ; Same Y value
;;                  (entmake
;;                    (list
;;                      (cons 0 "LINE")      ; Entity type
;;                      (cons 10 p1)         ; Start point
;;                      (cons 11 p2)         ; End point
;;                      (cons 8 "0")         ; Layer
;;                      (cons 62 1)          ; Color
;;                    )
;;                  )
;;                 )
;;                 ;; Vertical line (same X value, different Y)
;;                 ((and (not (equal p1 p2))
;;                       (equal (car p1) (car p2))) ; Same X value
;;                  (entmake
;;                    (list
;;                      (cons 0 "LINE")      ; Entity type
;;                      (cons 10 p1)         ; Start point
;;                      (cons 11 p2)         ; End point
;;                      (cons 8 "0")         ; Layer
;;                      (cons 62 2)          ; Color
;;                    )
;;                  )
;;                 )
;;               )
;;             )
;;           )
 
;;           ;; Message to indicate processing is complete
;;           (princ "\nAll matching blocks processed and lines drawn.")
;;         )
;;         (princ "\nNo blocks selected.")
;;       )
;;     )
;;     (princ "\nNo first block selected.")
;;   )
;;   (princ) ; Clean exit
;; )


;; (defun C:GETC12356 ()
;;   ;; Select the first block
;;   (setq blk (car (entsel "\nSelect a block reference: ")))
;;   (setq blk2 (car (entsel "\nSelect a block reference to add after the circle: ")))
;;   ;; Process the first block selection
;;   (if blk
;;     (progn
;;       (setq blkname (cdr (assoc 2 (entget blk))))
;;       ;; Get all blocks in the drawing
;;       (setq ssb (ssget '((0 . "INSERT"))))
;;       (if ssb
;;         (progn
;;           ;; Initialize variables
;;           (setq i 0 midpoints1 '() horiz-midpoints '())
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
;;                 ;; Insert the second block at the midpoint using entmake
;;                 (entmake
;;                   (list
;;                     (cons 0 "INSERT")           ; Entity type
;;                     (cons 2 (cdr (assoc 2 (entget blk2)))) ; Block name
;;                     (cons 10 midpt)            ; Insertion point
;;                     (cons 41 1.0)             ; Scale X
;;                     (cons 42 1.0)             ; Scale Y
;;                     (cons 43 1.0)             ; Scale Z
;;                     (cons 50 0.0)             ; Rotation angle
;;                     (cons 8 "0")              ; Layer
;;                   )
;;                 )
;;               )
;;             )
;;             ;; Increment the loop counter
;;             (setq i (1+ i))
;;           )
;;           (princ "\nMidpoints: ")(princ midpoints1)(princ "\n")

;;           ;; Draw lines based on conditions (horizontal or vertical)
;;           (foreach p1 midpoints1
;;             (foreach p2 midpoints1
;;               (cond
;;                 ;; Horizontal line (same Y value, different X)
;;                 ((and (not (equal p1 p2))
;;                       (equal (cadr p1) (cadr p2))) ; Same Y value
                      
;;                  (progn
;;                    ;; Calculate and store the midpoint of the horizontal line
;;                    (setq horiz-midpt (list (/ (+ (car p1) (car p2)) 2) (cadr p1)))
;;                    (setq horiz-midpoints (append horiz-midpoints (list horiz-midpt)))

;;                    ;; Draw the horizontal line in red
;;                    (entmake
;;                      (list
;;                        (cons 0 "LINE")      ; Entity type
;;                        (cons 10 p1)         ; Start point
;;                        (cons 11 p2)         ; End point
;;                        (cons 8 "0")         ; Layer
;;                        (cons 62 1)          ; Color (Red)
;;                      )
;;                    )
;;                  )
;;                 )
;;                 ;; Vertical line (same X value, different Y)
;;                 ((and (not (equal p1 p2))
;;                       (equal (car p1) (car p2))) ; Same X value
;;                  (entmake
;;                    (list
;;                      (cons 0 "LINE")      ; Entity type
;;                      (cons 10 p1)         ; Start point
;;                      (cons 11 p2)         ; End point
;;                      (cons 8 "0")         ; Layer
;;                      (cons 62 2)          ; Color (Yellow)
;;                    )
;;                  )
;;                 )
;;               )
;;             )
;;           )
;;           (princ "horiz-midpoints: ")(princ horiz-midpoints)(princ "\n")
;;           ;; Draw green lines between horizontal midpoints
;;           (if (> (length horiz-midpoints) 1)
;;             (foreach p1 horiz-midpoints
;;               (foreach p2 horiz-midpoints
;;                 (if (not (equal p1 p2))
;;                   (entmake
;;                     (list
;;                       (cons 0 "LINE")      ; Entity type
;;                       (cons 10 p1)         ; Start point
;;                       (cons 11 p2)         ; End point
;;                       (cons 8 "0")         ; Layer
;;                       (cons 62 3)          ; Color (Green)
;;                     )
;;                   )
;;                 )
;;               )
;;             )
;;           )

;;           ;; Message to indicate processing is complete
;;           (princ "\nAll matching blocks processed and lines drawn.")
;;         )
;;         (princ "\nNo blocks selected.")
;;       )
;;     )
;;     (princ "\nNo first block selected.")
;;   )
;;   (princ) ; Clean exit
;; )




;; (defun C:GET198 ()
;;   ;; Tolerance for approximate equality
;;   (defun approx-equal (a b tol)
;;     (< (abs (- a b)) tol))

;;   ;; Select the first block
;;   (setq blk (car (entsel "\nSelect a block reference: ")))
;;   (setq blk2 (car (entsel "\nSelect a block reference to add after the circle: ")))
;;   ;; Process the first block selection
;;   (if blk
;;     (progn
;;       (setq blkname (cdr (assoc 2 (entget blk))))
;;       ;; Get all blocks in the drawing
;;       (setq ssb (ssget '((0 . "INSERT"))))
;;       (if ssb
;;         (progn
;;           ;; Initialize variables
;;           (setq i 0 midpoints1 '() horiz-midpoints '())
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
;;                 ;; Insert the second block at the midpoint using entmake
;;                 (entmake
;;                   (list
;;                     (cons 0 "INSERT")           ; Entity type
;;                     (cons 2 (cdr (assoc 2 (entget blk2)))) ; Block name
;;                     (cons 10 midpt)            ; Insertion point
;;                     (cons 41 1.0)             ; Scale X
;;                     (cons 42 1.0)             ; Scale Y
;;                     (cons 43 1.0)             ; Scale Z
;;                     (cons 50 0.0)             ; Rotation angle
;;                     (cons 8 "0")              ; Layer
;;                   )
;;                 )
;;               )
;;             )
;;             ;; Increment the loop counter
;;             (setq i (1+ i))
;;           )
;;           (princ "\nMidpoints: ")(princ midpoints1)(princ "\n")

;;           ;; Draw lines based on conditions (horizontal or vertical)
;;           (foreach p1 midpoints1
;;             (foreach p2 midpoints1
;;               (cond
;;                 ;; Horizontal line (same Y value, different X)
;;                 ((and (not (equal p1 p2))
;;                       (approx-equal (cadr p1) (cadr p2) 0.00000009)) ; Same Y value with tolerance
;;                  (progn
;;                    ;; Calculate and store the midpoint of the horizontal line
;;                    (setq horiz-midpt (list (/ (+ (car p1) (car p2)) 2) (cadr p1)))
;;                    (setq horiz-midpoints (append horiz-midpoints (list horiz-midpt)))

;;                    ;; Draw the horizontal line in red
;;                    (entmake
;;                      (list
;;                        (cons 0 "LINE")      ; Entity type
;;                        (cons 10 p1)         ; Start point
;;                        (cons 11 p2)         ; End point
;;                        (cons 8 "0")         ; Layer
;;                        (cons 62 1)          ; Color (Red)
;;                      )
;;                    )
;;                  )
;;                 )
;;                 ;; Vertical line (same X value, different Y)
;;                 ((and (not (equal p1 p2))
;;                       (approx-equal (car p1) (car p2) 0.00000009)) ; Same X value with tolerance
;;                  (entmake
;;                    (list
;;                      (cons 0 "LINE")      ; Entity type
;;                      (cons 10 p1)         ; Start point
;;                      (cons 11 p2)         ; End point
;;                      (cons 8 "0")         ; Layer
;;                      (cons 62 2)          ; Color (Yellow)
;;                    )
;;                  )
;;                 )
;;               )
;;             )
;;           )
;;           (princ "horiz-midpoints: ")(princ horiz-midpoints)(princ "\n")
;;           ;; Draw green lines between horizontal midpoints
;;           (if (> (length horiz-midpoints) 1)
;;             (foreach p1 horiz-midpoints
;;               (foreach p2 horiz-midpoints
;;                 (if (not (equal p1 p2))
;;                   (entmake
;;                     (list
;;                       (cons 0 "LINE")      ; Entity type
;;                       (cons 10 p1)         ; Start point
;;                       (cons 11 p2)         ; End point
;;                       (cons 8 "0")         ; Layer
;;                       (cons 62 3)          ; Color (Green)
;;                     )
;;                   )
;;                 )
;;               )
;;             )
;;           )

;;           ;; Message to indicate processing is complete
;;           (princ "\nAll matching blocks processed and lines drawn.")
;;         )
;;         (princ "\nNo blocks selected.")
;;       )
;;     )
;;     (princ "\nNo first block selected.")
;;   )
;;   (princ) ; Clean exit
;; )


;; (defun C:GET200 ()
;;   ;; Prompt to select a block reference
;;   (setq blk (car (entsel "\nSelect a block reference: ")))
  
;;   (if blk
;;     (progn
;;       ;; Retrieve the block name
;;       (setq blkname (cdr (assoc 2 (entget blk))))
      
;;       ;; Get all blocks in the drawing
;;       (setq ssb (ssget '((0 . "INSERT"))))
      
;;       (if ssb
;;         (progn
;;           ;; Initialize variables
;;           (setq i 0 midpoints '() horiz-midpoints '())
          
;;           ;; Loop through the selection set
;;           (while (< i (sslength ssb))
;;             (setq blk (ssname ssb i))
;;             (setq blkobj (vlax-ename->vla-object blk))
            
;;             ;; Check if the block name matches
;;             (if (= (vla-get-effectivename blkobj) blkname)
;;               (progn
;;                 ;; Get the bounding box of the block
;;                 (vla-getboundingbox blkobj 'MinPt 'MaxPt)
;;                 (setq pt1 (vlax-safearray->list MinPt))
;;                 (setq pt2 (vlax-safearray->list MaxPt))
                
;;                 ;; Calculate the midpoint
;;                 (setq midpt (list (/ (+ (car pt1) (car pt2)) 2) (/ (+ (cadr pt1) (cadr pt2)) 2)))
;;                 (setq midpoints (append midpoints (list midpt)))
;;               )
;;             )
            
;;             ;; Increment the counter
;;             (setq i (1+ i))
;;           )

;;           ;; Classify points into horizontal pairs
;;           (foreach p1 midpoints
;;             (foreach p2 midpoints
;;               (if (and (not (equal p1 p2))
;;                        (equal (cadr p1) (cadr p2))) ; Same Y value
;;                 (setq horiz-midpoints (append horiz-midpoints (list (list p1 p2))))
;;               )
;;             )
;;           )

;;           ;; Draw horizontal lines
;;           (foreach pair horiz-midpoints
;;             (entmake
;;               (list
;;                 (cons 0 "LINE")               ; Entity type
;;                 (cons 10 (car pair))          ; Start point
;;                 (cons 11 (cadr pair))         ; End point
;;                 (cons 8 "0")                  ; Layer
;;                 (cons 62 1)                   ; Color (Red)
;;               )
;;             )
;;           )

;;           (princ "\nHorizontal lines drawn for aligned midpoints.")
;;         )
;;         (princ "\nNo blocks selected.")
;;       )
;;     )
;;     (princ "\nNo block reference selected.")
;;   )
;;   (princ) ; Clean exit
;; )



;; (defun C:GET200 ()
;;   ;; Select the first block
;;   (setq blk (car (entsel "\nSelect the first block reference: ")))
;;   (setq blk2 (car (entsel "\nSelect the second block reference to add after the circle: ")))

;;   ;; Process the first block selection
;;   (if blk
;;     (progn
;;       (setq blkname (cdr (assoc 2 (entget blk))))
;;       ;; Get all blocks in the drawing
;;       (setq ssb (ssget '((0 . "INSERT"))))
;;       (if ssb
;;         (progn
;;           ;; Initialize variables
;;           (setq i 0 midpoints1 '() horiz-midpoints '() vert-midpoints '())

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

;;                 ;; Insert the second block at the midpoint
;;                 (entmake
;;                   (list
;;                     (cons 0 "INSERT")           ; Entity type
;;                     (cons 2 (cdr (assoc 2 (entget blk2)))) ; Block name
;;                     (cons 10 midpt)            ; Insertion point
;;                     (cons 41 1.0)             ; Scale X
;;                     (cons 42 1.0)             ; Scale Y
;;                     (cons 43 1.0)             ; Scale Z
;;                     (cons 50 0.0)             ; Rotation angle
;;                     (cons 8 "0")              ; Layer
;;                   )
;;                 )
;;               )
;;             )

;;             ;; Increment the loop counter
;;             (setq i (1+ i))
;;           )

;;           ;; Classify midpoints into horizontal and vertical groups
;;           (foreach p1 midpoints1
;;             (foreach p2 midpoints1
;;               (cond
;;                 ;; Horizontal pair
;;                 ((and (not (equal p1 p2))
;;                       (equal (cadr p1) (cadr p2))) ; Same Y value
;;                  (setq horiz-midpoints (append horiz-midpoints (list p1 p2))))
;;                 ;; Vertical pair
;;                 ((and (not (equal p1 p2))
;;                       (equal (car p1) (car p2))) ; Same X value
;;                  (setq vert-midpoints (append vert-midpoints (list p1 p2))))
;;               )
;;             )
;;           )

;;           (princ "horiz-midpoints: ")(princ horiz-midpoints)(princ "\n")
;;           (princ "vert-midpoints: ")(princ vert-midpoints)(princ "\n")

;;           ;; Draw horizontal or vertical lines based on alignment
;;           (if (< (length horiz-midpoints) (length vert-midpoints))
;;             (progn
;;               (princ "\nDrawing horizontal lines...\n")
;;               (foreach p1 horiz-midpoints
;;                 (foreach p2 horiz-midpoints
;;                   (if (and (not (equal p1 p2))
;;                            (equal (cadr p1) (cadr p2))) ; Same Y value
;;                     (entmake
;;                       (list
;;                         (cons 0 "LINE")      ; Entity type
;;                         (cons 10 p1)         ; Start point
;;                         (cons 11 p2)         ; End point
;;                         (cons 8 "0")         ; Layer
;;                         (cons 62 1)          ; Color (Red)
;;                       )
;;                     )
;;                   )
;;                 )
;;               )
;;             )
;;             (progn
;;               (princ "\nDrawing vertical lines...\n")
;;               (foreach p1 vert-midpoints
;;                 (foreach p2 vert-midpoints
;;                   (if (and (not (equal p1 p2))
;;                            (equal (car p1) (car p2))) ; Same X value
;;                     (entmake
;;                       (list
;;                         (cons 0 "LINE")      ; Entity type
;;                         (cons 10 p1)         ; Start point
;;                         (cons 11 p2)         ; End point
;;                         (cons 8 "0")         ; Layer
;;                         (cons 62 2)          ; Color (Yellow)
;;                       )
;;                     )
;;                   )
;;                 )
;;               )
;;             )
;;           )

;;           ;; Message to indicate processing is complete
;;           (princ "\nAll matching blocks processed and lines drawn.")
;;         )
;;         (princ "\nNo blocks found in the drawing.")
;;       )
;;     )
;;     (princ "\nNo first block selected.")
;;   )

;;   (princ) ; Clean exit
;; )



(defun remove-duplicates (lst)
  "Removes duplicate points from the given list."
  (if lst
    (cons (car lst) (remove-duplicates (vl-remove (car lst) lst)))
    nil
  )
)

(defun C:GET202 ()
  ;; Select the first block
  (setq blk (car (entsel "\nSelect the first block reference: ")))
  (setq blk2 (car (entsel "\nSelect the second block reference to add after the circle: ")))

  ;; Process the first block selection
  (if blk
    (progn
      (setq blkname (cdr (assoc 2 (entget blk))))
      ;; Get all blocks in the drawing
      (setq ssb (ssget '((0 . "INSERT"))))
      (if ssb
        (progn
          ;; Initialize variables
          (setq i 0 midpoints1 '() horiz-midpoints '() vert-midpoints '() mid '() )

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
                      (equal (cadr p1) (cadr p2))) ; Same Y value
                 (setq horiz-midpoints (append horiz-midpoints (list p1 p2))))
                ;; Vertical pair
                ((and (not (equal p1 p2))
                      (equal (car p1) (car p2))) ; Same X value
                 (setq vert-midpoints (append vert-midpoints (list p1 p2))))
              )
            )
          )
          ;; Draw horizontal or vertical lines based on alignment
          (if (< (length horiz-midpoints) (length vert-midpoints))
            (progn
             (setq horiz-midpoints (remove-duplicates horiz-midpoints))
              (princ "\nDrawing horizontal lines...\n")
              (foreach p1 horiz-midpoints
                (foreach p2 horiz-midpoints
                  (if (and (not (equal p1 p2))
                           (equal (cadr p1) (cadr p2) )) ; Same Y value
                    (progn
                      (entmake
                        (list
                          (cons 0 "LINE")      ; Entity type
                          (cons 10 p1)         ; Start point
                          (cons 11 p2)         ; End point
                          (cons 8 "0")         ; Layer
                          (cons 62 1)          ; Color (Red)
                        )
                      )
                      (setq mid (append mid (list (list (/ (+ (car p1) (car p2)) 2) (cadr p1)))))
                      ;; (princ "midhoriz: ")(princ mid)(princ "\n")
                    )

                  )
                )
              )
            )
            (progn
              (princ "\nDrawing vertical lines...\n")
              (setq vert-midpoints (remove-duplicates vert-midpoints))
              (foreach p1 vert-midpoints
                (foreach p2 vert-midpoints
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
                    (setq mid (append mid (list (list (/ (+ (car p1) (car p2)) 2) (cadr p1)))))
                  )
                )
              )
            )
          )
          (setq mid (remove-duplicates mid))
          (princ "mid: ")(princ mid)(princ "\n")
          
          (foreach p1 mid
            (foreach p2 mid
              (if (and (not (equal p1 p2)))
                (progn 
                  (entmake
                    (list
                      (cons 0 "LINE")      ; Entity type
                        (cons 10 p1)         ; Start point
                        (cons 11 p2)         ; End point
                        (cons 8 "0")        ; Layer
                        (cons 62 3)        ; Color (Green)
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
        (princ "\nNo blocks found in the drawing.")
      )
    )
    (princ "\nNo first block selected.")
  )

  (princ) ; Clean exit
)