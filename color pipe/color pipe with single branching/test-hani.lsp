(defun c:connect-columns () 
  (vl-load-com) ; Load VLAX functions
  ;; Select main pipe
  (setq main-line (car (entsel "\nSelect main pipe: ")))
  (if (not main-line) 
    (progn 
      (princ "\nNo line selected.")
      (exit)
    )
  )

  ;; Select the first block reference
  (setq blk (car (entsel "\nSelect the first block reference: ")))
  (if (not blk) 
    (progn 
      (princ "\nNo first block selected.")
      (exit)
    )
  )

  ;; Select the second block reference
  (setq blk2 (car (entsel "\nSelect the second block reference to add after the circle: ")))
  (if (not blk2) 
    (progn 
      (princ "\nNo second block selected.")
      (exit)
    )
  )

  ;; Get the name of the first selected block
  (setq blkname (cdr (assoc 2 (entget blk))))

  ;; Select all blocks
  (setq blocks (ssget '((0 . "INSERT"))))
  (if (not blocks) 
    (progn 
      (princ "\nNo blocks found in the drawing.")
      (exit)
    )
  )

  ;; Convert selection set to a list of block midpoints, only matching the first block's name
  (setq block-data '())

  (setq i 0)
  (while (< i (sslength blocks)) 
    (setq blk (ssname blocks i))
    (setq blk-obj (vlax-ename->vla-object blk))

    ;; Check if the block name matches the first block
    (if (= (vla-get-effectivename blk-obj) blkname) 
      (progn 
        ;; Get bounding box
        (vla-getboundingbox blk-obj 'MinPt 'MaxPt)
        (setq pt1 (vlax-safearray->list MinPt))
        (setq pt2 (vlax-safearray->list MaxPt))

        ;; Calculate midpoint
        (setq blk-midpoint (list (/ (+ (car pt1) (car pt2)) 2) 
                                 (/ (+ (cadr pt1) (cadr pt2)) 2)
                                 0
                           )
        )

        ;; Store block's midpoint in a list
        (setq block-data (cons blk-midpoint block-data))

        ;; Insert the second block at the calculated midpoint
        (entmake 
          (list 
            (cons 0 "INSERT") ; Entity type
            (cons 2 (cdr (assoc 2 (entget blk2)))) ; Block name
            (cons 10 blk-midpoint) ; Insertion point
            (cons 41 1.0) ; Scale X
            (cons 42 1.0) ; Scale Y
            (cons 43 1.0) ; Scale Z
            (cons 50 0.0) ; Rotation angle
            (cons 8 "0") ; Layer
          )
        )
      )
    )

    (setq i (1+ i))
  )

  ;; Sort blocks into columns by X-coordinates
  (setq sorted-blocks (vl-sort block-data 
                               (function (lambda (a b) (< (car a) (car b))))
                      )
  )

  ;; Group blocks by X-coordinates (columns)
  (setq columns '())

  (foreach blk sorted-blocks 
    (setq found nil)
    (setq x-value (car blk))

    ;; Check if the block belongs to an existing column
    (setq j 0)
    (while (and (< j (length columns)) (not found)) 
      (setq col (nth j columns))
      (setq first-x (car (car col))) ;; X of first block in the column

      ;; If X is close, add it to the column
      (if (< (abs (- x-value first-x)) 5)  ; Adjust 5 for tolerance
        (progn 
          (setq columns (append (vl-remove col columns) 
                                (list (append col (list blk)))
                        )
          )
          (setq found T)
        )
      )
      (setq j (1+ j))
    )

    ;; If no column found, create a new one
    (if (not found) 
      (setq columns (append columns (list (list blk))))
    )
  )

  ;; Convert main line to vla-object
  (setq main-line-obj (vlax-ename->vla-object main-line))

  ;; Process each column: Sort by Y and connect blocks
  (foreach column columns 
    (setq sorted-column (vl-sort column 
                                 (function (lambda (a b) (> (cadr a) (cadr b))))
                        )
    ) ; Sort top to bottom

    ;; Sort blocks by distance from main line
    (setq block-distances '())
    (foreach blk sorted-column 
      ; (setq closest-point (vlax-curve-getClosestPointTo main-line-obj blk))
      ; (setq dist (distance blk closest-point))
      
      (setq reference-point (vlax-curve-getStartPoint main-line-obj)) ; Start point as reference
      (setq dist (distance blk reference-point)) ; Distance from a single fixed point

      (setq block-distances (cons (list blk dist) block-distances))
    )

    ;; Sort blocks by distance to main line
    (setq sorted-blocks-by-dist (vl-sort block-distances 
                                         (function 
                                           (lambda (a b) (> (cadr a) (cadr b)))
                                         )
                                )
    )
    
    (print sorted-blocks-by-dist)
    (print sorted-column)

    ;; Print sorted-blocks-by-dist values
    (princ "\nSorted blocks by distance:")
    (foreach blk sorted-blocks-by-dist 
      (princ (strcat "\nBlock: " (vl-prin1-to-string blk))) ; Convert block to string for printing
    )

    ;; Print sorted-blocks-by-dist values
    (princ "\nSorted blocks by column")
    (foreach blk sorted-column 
      (princ (strcat "\nBlock: " (vl-prin1-to-string blk))) ; Convert block to string for printing
    )

    ;; Connect blocks within the column and assign colors
    (setq k 0)
    (setq last-color nil)
    (while (< k (1- (length sorted-blocks-by-dist)))
      ; (setq blk1 (car (nth k sorted-blocks-by-dist)))
      ; (setq blk2 (car (nth (1+ k) sorted-blocks-by-dist)))
      (setq blk1 (nth k sorted-blocks-by-dist))
      (setq blk2 (nth (1+ k) sorted-blocks-by-dist))

      (setq blk1 (car blk1)) ;; Extract the actual coordinate
      (setq blk2 (car blk2)) ;; Extract the actual coordinate

    ; (while (< k (1- (length sorted-column))) 
    ;   (setq blk1 (nth k sorted-column))
    ;   (setq blk2 (nth (1+ k) sorted-column))

      ;; Determine color based on block distance ranking
      (setq color (cond 
                    ((<= k 1) 1) ; Red for first two block (most distant)
                    ((and (> k 1) (< k 4)) 3) ; Green for the next four blocks
                    ((and (> k 3) (< k 10)) 6) ; magenta for the next ten blocks
                    ((and (> k 9) (< k 15)) 4) ; Cyan for the next fifteen blocks
                    ((and (> k 14) (< k 30)) 7) ; white for the next thirty blocks
                    ((and (> k 29) (< k 60)) 52) ; Orange for the next sixty blocks
                    (t 5) ; Light blue for remaining blocks
                  )
      )

      ;; Store the color for the next connection
      (setq last-color color)
      
      ;; Define lineweight based on color
      (setq thickness (cond 
                         ((= color 1) 25) ; Red -> 25 mm
                         ((= color 3) 30) ; Green -> 32 mm
                         ((= color 6) 40) ; Magenta -> 40 mm
                         ((= color 4) 50) ; Cyan -> 50 mm
                         ((= color 7) 65) ; White -> 65 mm
                         ((= color 52) 80) ; Orange -> 80 mm
                         (t 100) ; Blue (default) -> 100 mm
                       )
      )


      ;; Draw a line between blocks with appropriate color
      (entmake 
        (list (cons 0 "LINE") 
              (cons 10 blk1)
              (cons 11 blk2)
              (cons 8 "0")
              (cons 62 color)
              (cons 39 thickness)
        )
      ) ; Set color based on distance
      (setq k (1+ k))
    )

    ;; Find the closest block to the main line in this column
    ; (setq closest-block (car (last sorted-blocks-by-dist))) ; closest block will be the last one after sorting

    ; ;; Draw the line to the closest block in cyan
    ; (if closest-block 
    ;   (progn 
    ;     (setq closest-point (vlax-curve-getClosestPointTo main-line-obj 
    ;                                                       closest-block
    ;                         )
    ;     )

    ;     (entmake 
    ;       (list (cons 0 "LINE") 
    ;             (cons 10 closest-block)
    ;             (cons 11 closest-point)
    ;             (cons 8 "0")
    ;             (cons 62 2)
    ;       )
    ;     )
    ;   )
    ; )
    (setq closest-block (car (last sorted-blocks-by-dist))) ; closest block will be the last one after sorting
 
    ;; Draw the line to the closest block in cyan
    (if closest-block
      (progn
        (setq closest-point (vlax-curve-getClosestPointTo main-line-obj closest-block))
 
        ;; Check if the column has only one block; if so, force color to 1 (red)
        (if (= (length sorted-blocks-by-dist) 1)
          (setq last-color 1)  ; Set color to red if only one block exists
          (setq thickness 25)
        )
 
        (entmake
          (list (cons 0 "LINE")
                (cons 10 closest-block)
                (cons 11 closest-point)
                (cons 8 "0")
                (cons 62 last-color) ; Use the modified color logic
                (cons 39 thickness)
          )
        )
      )
    )
 
  
  )

  (princ "\nConnections drawn successfully.")
  (princ)
)






(defun c:connect-columns1 () 
  (vl-load-com) ; Load VLAX functions
  ;; Select main pipe
  (setq main-line (car (entsel "\nSelect main pipe: ")))
  (if (not main-line) 
    (progn 
      (princ "\nNo line selected.")
      (exit)
    )
  )

  ;; Select the first block reference
  (setq blk (car (entsel "\nSelect the first block reference: ")))
  (if (not blk) 
    (progn 
      (princ "\nNo first block selected.")
      (exit)
    )
  )

  ;; Select the second block reference
  (setq blk2 (car (entsel "\nSelect the second block reference to add after the circle: ")))
  (if (not blk2) 
    (progn 
      (princ "\nNo second block selected.")
      (exit)
    )
  )

  ;; Get the name of the first selected block
  (setq blkname (cdr (assoc 2 (entget blk))))

  ;; Select all blocks
  (setq blocks (ssget '((0 . "INSERT"))))
  (if (not blocks) 
    (progn 
      (princ "\nNo blocks found in the drawing.")
      (exit)
    )
  )

  ;; Convert selection set to a list of block midpoints, only matching the first block's name
  (setq block-data '())

  (setq i 0)
  (while (< i (sslength blocks)) 
    (setq blk (ssname blocks i))
    (setq blk-obj (vlax-ename->vla-object blk))

    ;; Check if the block name matches the first block
    (if (= (vla-get-effectivename blk-obj) blkname) 
      (progn 
        ;; Get bounding box
        (vla-getboundingbox blk-obj 'MinPt 'MaxPt)
        (setq pt1 (vlax-safearray->list MinPt))
        (setq pt2 (vlax-safearray->list MaxPt))

        ;; Calculate midpoint
        (setq blk-midpoint (list (/ (+ (car pt1) (car pt2)) 2) 
                                 (/ (+ (cadr pt1) (cadr pt2)) 2)
                                 0
                           )
        )

        ;; Store block's midpoint in a list
        (setq block-data (cons blk-midpoint block-data))

        ;; Insert the second block at the calculated midpoint
        (entmake 
          (list 
            (cons 0 "INSERT") ; Entity type
            (cons 2 (cdr (assoc 2 (entget blk2)))) ; Block name
            (cons 10 blk-midpoint) ; Insertion point
            (cons 41 1.0) ; Scale X
            (cons 42 1.0) ; Scale Y
            (cons 43 1.0) ; Scale Z
            (cons 50 0.0) ; Rotation angle
            (cons 8 "0") ; Layer
          )
        )
      )
    )

    (setq i (1+ i))
  )

  ;; Sort blocks into columns by X-coordinates
  (setq sorted-blocks (vl-sort block-data 
                               (function (lambda (a b) (< (car a) (car b))))
                      )
  )

  ;; Group blocks by X-coordinates (columns)
  (setq columns '())

  (foreach blk sorted-blocks 
    (setq found nil)
    (setq x-value (car blk))

    ;; Check if the block belongs to an existing column
    (setq j 0)
    (while (and (< j (length columns)) (not found)) 
      (setq col (nth j columns))
      (setq first-x (car (car col))) ;; X of first block in the column

      ;; If X is close, add it to the column
      (if (< (abs (- x-value first-x)) 5)  ; Adjust 5 for tolerance
        (progn 
          (setq columns (append (vl-remove col columns) 
                                (list (append col (list blk)))
                        )
          )
          (setq found T)
        )
      )
      (setq j (1+ j))
    )

    ;; If no column found, create a new one
    (if (not found) 
      (setq columns (append columns (list (list blk))))
    )
  )

  ;; Convert main line to vla-object
  (setq main-line-obj (vlax-ename->vla-object main-line))

  ;; Process each column: Sort by Y and connect blocks
  (foreach column columns 
    (setq sorted-column (vl-sort column 
                                 (function (lambda (a b) (> (cadr a) (cadr b))))
                        )
    ) ; Sort top to bottom

    ;; Sort blocks by distance from main line
    (setq block-distances '())
    (foreach blk sorted-column 
      ; (setq closest-point (vlax-curve-getClosestPointTo main-line-obj blk))
      ; (setq dist (distance blk closest-point))
      
      (setq reference-point (vlax-curve-getStartPoint main-line-obj)) ; Start point as reference
      (setq dist (distance blk reference-point)) ; Distance from a single fixed point

      (setq block-distances (cons (list blk dist) block-distances))
    )

    ;; Sort blocks by distance to main line
    (setq sorted-blocks-by-dist (vl-sort block-distances 
                                         (function 
                                           (lambda (a b) (> (cadr a) (cadr b)))
                                         )
                                )
    )
    
    (print sorted-blocks-by-dist)
    (print sorted-column)

    ;; Print sorted-blocks-by-dist values
    (princ "\nSorted blocks by distance:")
    (foreach blk sorted-blocks-by-dist 
      (princ (strcat "\nBlock: " (vl-prin1-to-string blk))) ; Convert block to string for printing
    )

    ;; Print sorted-blocks-by-dist values
    (princ "\nSorted blocks by column")
    (foreach blk sorted-column 
      (princ (strcat "\nBlock: " (vl-prin1-to-string blk))) ; Convert block to string for printing
    )

    ;; Connect blocks within the column and assign colors
    (setq k 0)
    (setq last-color nil)
    (while (< k (1- (length sorted-blocks-by-dist)))
      ; (setq blk1 (car (nth k sorted-blocks-by-dist)))
      ; (setq blk2 (car (nth (1+ k) sorted-blocks-by-dist)))
      (setq blk1 (nth k sorted-blocks-by-dist))
      (setq blk2 (nth (1+ k) sorted-blocks-by-dist))

      (setq blk1 (car blk1)) ;; Extract the actual coordinate
      (setq blk2 (car blk2)) ;; Extract the actual coordinate

    ; (while (< k (1- (length sorted-column))) 
    ;   (setq blk1 (nth k sorted-column))
    ;   (setq blk2 (nth (1+ k) sorted-column))

      ;; Determine color based on block distance ranking
      (setq color (cond 
                    ((<= k 1) 1) ; Red for first two block (most distant)
                    ((and (> k 1) (< k 4)) 3) ; Green for the next four blocks
                    ((and (> k 3) (< k 10)) 6) ; magenta for the next ten blocks
                    ((and (> k 9) (< k 15)) 4) ; Cyan for the next fifteen blocks
                    ((and (> k 14) (< k 30)) 7) ; white for the next thirty blocks
                    ((and (> k 29) (< k 60)) 52) ; Orange for the next sixty blocks
                    (t 5) ; Light blue for remaining blocks
                  )
      )

      ;; Store the color for the next connection
      (setq last-color color)
      
      ;; Define lineweight based on color
      (setq thickness (cond 
                         ((= color 1) 25) ; Red -> 25 mm
                         ((= color 3) 30) ; Green -> 32 mm
                         ((= color 6) 40) ; Magenta -> 40 mm
                         ((= color 4) 50) ; Cyan -> 50 mm
                         ((= color 7) 65) ; White -> 65 mm
                         ((= color 52) 80) ; Orange -> 80 mm
                         (t 100) ; Blue (default) -> 100 mm
                       )
      )


      ;; Draw a line between blocks with appropriate color
      (entmake 
        (list (cons 0 "LINE") 
              (cons 10 blk1)
              (cons 11 blk2)
              (cons 8 "0")
              (cons 62 color)
              (cons 39 thickness)
        )
      ) ; Set color based on distance
      (setq k (1+ k))
    )

    ;; Find the closest block to the main line in this column
    ; (setq closest-block (car (last sorted-blocks-by-dist))) ; closest block will be the last one after sorting

    ; ;; Draw the line to the closest block in cyan
    ; (if closest-block 
    ;   (progn 
    ;     (setq closest-point (vlax-curve-getClosestPointTo main-line-obj 
    ;                                                       closest-block
    ;                         )
    ;     )

    ;     (entmake 
    ;       (list (cons 0 "LINE") 
    ;             (cons 10 closest-block)
    ;             (cons 11 closest-point)
    ;             (cons 8 "0")
    ;             (cons 62 2)
    ;       )
    ;     )
    ;   )
    ; )
    (setq closest-block (car (last sorted-blocks-by-dist))) ; closest block will be the last one after sorting
 
    ;; Draw the line to the closest block in cyan
    (if closest-block
      (progn
        (setq closest-point (vlax-curve-getClosestPointTo main-line-obj closest-block))
 
        ;; Check if the column has only one block; if so, force color to 1 (red)
        (if (= (length sorted-blocks-by-dist) 1)
          (setq last-color 1)  ; Set color to red if only one block exists
        )

        ;; Define the thickness for the closest block based on the color
        (setq thickness (cond 
                          ((= last-color 1) 25)  ; Red -> 25 mm
                          ((= last-color 3) 30)  ; Green -> 32 mm
                          ((= last-color 6) 40)  ; Magenta -> 40 mm
                          ((= last-color 4) 50)  ; Cyan -> 50 mm
                          ((= last-color 7) 65)  ; White -> 65 mm
                          ((= last-color 52) 80) ; Orange -> 80 mm
                          (t 100)                ; Blue (default) -> 100 mm
                        )
        )
        (entmake
          (list (cons 0 "LINE")
                (cons 10 closest-block)
                (cons 11 closest-point)
                (cons 8 "0")
                (cons 62 last-color) ; Use the modified color logic
                (cons 39 thickness)
          )
        )
      )
    )
 
  
  )

  (princ "\nConnections drawn successfully.")
  (princ)
)








(defun c:t-connect-columns1 ()
  (vl-load-com) ; Load VLAX functions
  ;; Select main pipe
  (setq main-line (car (entsel "\nSelect main pipe: ")))
  (if (not main-line) 
    (progn 
      (princ "\nNo line selected.")
      (exit)
    )
  )

  ;; Select the first block reference
  (setq blk (car (entsel "\nSelect the first block reference: ")))
  (if (not blk) 
    (progn 
      (princ "\nNo first block selected.")
      (exit)
    )
  )

  ;; Select the second block reference
  (setq blk2 (car (entsel "\nSelect the second block reference to add after the circle: ")))
  (if (not blk2) 
    (progn 
      (princ "\nNo second block selected.")
      (exit)
    )
  )

  ;; Get the name of the first selected block
  (setq blkname (cdr (assoc 2 (entget blk))))

  ;; Select all blocks
  (setq blocks (ssget '((0 . "INSERT"))))
  (if (not blocks) 
    (progn 
      (princ "\nNo blocks found in the drawing.")
      (exit)
    )
  )

  ;; Convert selection set to a list of block midpoints, only matching the first block's name
  (setq block-data '())
  (setq i 0)
  (while (< i (sslength blocks)) 
    (setq blk (ssname blocks i))
    (setq blk-obj (vlax-ename->vla-object blk))
    (if (= (vla-get-effectivename blk-obj) blkname) 
      (progn 
        (vla-getboundingbox blk-obj 'MinPt 'MaxPt)
        (setq pt1 (vlax-safearray->list MinPt))
        (setq pt2 (vlax-safearray->list MaxPt))
        (setq blk-midpoint (list (/ (+ (car pt1) (car pt2)) 2) 
                                 (/ (+ (cadr pt1) (cadr pt2)) 2)
                                 0
                           )
        )
        (setq block-data (cons blk-midpoint block-data))
      )
    )
    (setq i (1+ i))
  )

  ;; Sort blocks into columns by X-coordinates
  (setq sorted-blocks (vl-sort block-data (function (lambda (a b) (< (car a) (car b))))))
  (setq columns '())
  (foreach blk sorted-blocks 
    (setq found nil)
    (setq x-value (car blk))
    (setq j 0)
    (while (and (< j (length columns)) (not found)) 
      (setq col (nth j columns))
      (setq first-x (car (car col)))
      (if (< (abs (- x-value first-x)) 5)  
        (progn 
          (setq columns (append (vl-remove col columns) (list (append col (list blk)))))
          (setq found T)
        )
      )
      (setq j (1+ j))
    )
    (if (not found) 
      (setq columns (append columns (list (list blk))))
    )
  )

  ;; Convert main line to vla-object
  (setq main-line-obj (vlax-ename->vla-object main-line))

  ;; Process each column: Sort by Y and connect blocks
  (foreach column columns 
    (setq sorted-column (vl-sort column (function (lambda (a b) (> (cadr a) (cadr b))))))
    (setq block-distances '())
    (foreach blk sorted-column 
      (setq reference-point (vlax-curve-getStartPoint main-line-obj))
      (setq dist (distance blk reference-point))
      (setq block-distances (cons (list blk dist) block-distances))
    )
    (setq sorted-blocks-by-dist (vl-sort block-distances (function (lambda (a b) (> (cadr a) (cadr b))))))

    ;; Connect blocks within the column and assign colors
    (setq k 0)
    (while (< k (1- (length sorted-blocks-by-dist)))
      (setq blk1 (car (nth k sorted-blocks-by-dist)))
      (setq blk2 (car (nth (1+ k) sorted-blocks-by-dist)))
      (setq color (cond 
                    ((<= k 1) 1) 
                    ((and (> k 1) (< k 4)) 3) 
                    ((and (> k 3) (< k 10)) 6) 
                    ((and (> k 9) (< k 15)) 4) 
                    ((and (> k 14) (< k 30)) 7) 
                    ((and (> k 29) (< k 60)) 52) 
                    (t 5) 
                  )
      )
      (setq thickness (cond 
                         ((= color 1) 25) 
                         ((= color 3) 30) 
                         ((= color 6) 40) 
                         ((= color 4) 50) 
                         ((= color 7) 65) 
                         ((= color 52) 80) 
                         (t 100) 
                       )
      )
      (entmake 
        (list (cons 0 "LINE") 
              (cons 10 blk1)
              (cons 11 blk2)
              (cons 8 "0")
              (cons 62 color)
              (cons 39 thickness)
        )
      )
      (setq k (1+ k))
    )

    ;; Find the closest block to the main line in this column
    (setq closest-block (car (last sorted-blocks-by-dist)))
    (if closest-block
      (progn
        (setq closest-point (vlax-curve-getClosestPointTo main-line-obj closest-block))
        (setq thickness (cond 
                          ((= color 1) 25)
                          ((= color 3) 30)
                          ((= color 6) 40)
                          ((= color 4) 50)
                          ((= color 7) 65)
                          ((= color 52) 80)
                          (t 100)
                        )
        )
        (entmake
          (list (cons 0 "LINE")
                (cons 10 closest-block)
                (cons 11 closest-point)
                (cons 8 "0")
                (cons 62 color)
                (cons 39 thickness)
          )
        )
      )
    )
  )
  (princ "\nConnections drawn successfully.")
  (princ)
)
