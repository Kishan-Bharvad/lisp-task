(defun c:hani-connect-columns () 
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

  (princ "\nsorted-blocks: ")(princ sorted-blocks)(princ "\n")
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

  (princ "\ncolumns: ")(princ columns)(princ "\n")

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
      (setq closest-point (vlax-curve-getClosestPointTo main-line-obj blk))
      (princ "\nclosest-point: ")(princ closest-point)(princ "\n")
      (setq dist (distance blk closest-point))
      (princ "\ndist: ")(princ dist)(princ "\n")
      (setq block-distances (cons (list blk dist) block-distances))
      (princ "\nblock-distances: ")(princ block-distances)(princ "\n")
    )

    ;; Sort blocks by distance to main line
    (setq sorted-blocks-by-dist (vl-sort block-distances 
                                          (function 
                                            (lambda (a b) (> (cadr a) (cadr b)))
                                          )
                                )
    )

    ;; Connect blocks within the column and assign colors
    (setq k 0)
    (setq last-color nil)
    (while (< k (1- (length sorted-column))) 
      (setq blk1 (nth k sorted-column))
      (setq blk2 (nth (1+ k) sorted-column))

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


      ;; Draw a line between blocks with appropriate color
      (entmake 
        (list (cons 0 "LINE") 
              (cons 10 blk1)
              (cons 11 blk2)
              (cons 8 "0")
              (cons 62 color)
        )
      ) ; Set color based on distance
      (setq k (1+ k))
    )

    ;; Find the closest block to the main line in this column
    ;; (setq closest-block (car (last sorted-blocks-by-dist))) ; closest block will be the last one after sorting

    ;; Draw the line to the closest block in cyan
    ;; (if closest-block 
    ;;   (progn 
    ;;     (setq closest-point (vlax-curve-getClosestPointTo main-line-obj 
    ;;                                                       closest-block
    ;;                         )
    ;;     )

    ;;     (entmake 
    ;;       (list (cons 0 "LINE") 
    ;;             (cons 10 closest-block)
    ;;             (cons 11 closest-point)
    ;;             (cons 8 "0")
    ;;             (cons 62 last-color)
    ;;       )
    ;;     )
    ;;   )
    ;; )


    ;; Find the closest block to the main line in this column
    (setq closest-block (car (last sorted-blocks-by-dist))) ; closest block will be the last one after sorting

    ;; Draw the line to the closest block in cyan
    (if closest-block 
      (progn 
        (setq closest-point (vlax-curve-getClosestPointTo main-line-obj closest-block))

        ;; Check if the column has only one block; if so, force color to 1 (red)
        (if (= (length sorted-blocks-by-dist) 1)
          (setq last-color 1)  ; Set color to red if only one block exists
        )

        (entmake 
          (list (cons 0 "LINE") 
                (cons 10 closest-block)
                (cons 11 closest-point)
                (cons 8 "0")
                (cons 62 last-color) ; Use the modified color logic
          )
        )
      )
    )

  )

  (princ "\nConnections drawn successfully.")
  (princ)
)









;; (defun c:connect-columns () 
;;   (vl-load-com)  ; Load VLAX functions
;;   ;; Select main pipe
;;   (setq main-line (car (entsel "\nSelect main pipe: ")))
;;   (if (not main-line) 
;;     (progn 
;;       (princ "\nNo line selected.")
;;       (exit)
;;     )
;;   )

;;   ;; Select the first block reference
;;   (setq blk (car (entsel "\nSelect the first block reference: ")))
;;   (if (not blk) 
;;     (progn 
;;       (princ "\nNo first block selected.")
;;       (exit)
;;     )
;;   )

;;   ;; Select the second block reference
;;   (setq blk2 (car (entsel "\nSelect the second block reference to add after the circle: ")))
;;   (if (not blk2) 
;;     (progn 
;;       (princ "\nNo second block selected.")
;;       (exit)
;;     )
;;   )

;;   ;; Get the name of the first selected block
;;   (setq blkname (cdr (assoc 2 (entget blk))))

;;   ;; Select all blocks
;;   (setq blocks (ssget '((0 . "INSERT"))))
;;   (if (not blocks) 
;;     (progn 
;;       (princ "\nNo blocks found in the drawing.")
;;       (exit)
;;     )
;;   )

;;   ;; Convert selection set to a list of block midpoints, only matching the first block's name
;;   (setq block-data '())

;;   (setq i 0)
;;   (while (< i (sslength blocks)) 
;;     (setq blk (ssname blocks i))
;;     (setq blk-obj (vlax-ename->vla-object blk))

;;     ;; Check if the block name matches the first block
;;     (if (= (vla-get-effectivename blk-obj) blkname) 
;;       (progn 
;;         ;; Get bounding box
;;         (vla-getboundingbox blk-obj 'MinPt 'MaxPt)
;;         (setq pt1 (vlax-safearray->list MinPt))
;;         (setq pt2 (vlax-safearray->list MaxPt))

;;         ;; Calculate midpoint
;;         (setq blk-midpoint (list (/ (+ (car pt1) (car pt2)) 2) 
;;                                  (/ (+ (cadr pt1) (cadr pt2)) 2)
;;                                  0
;;                            )
;;         )

;;         ;; Store block's midpoint in a list
;;         (setq block-data (cons blk-midpoint block-data))

;;         ;; Insert the second block at the calculated midpoint
;;         (entmake 
;;           (list 
;;             (cons 0 "INSERT") ; Entity type
;;             (cons 2 (cdr (assoc 2 (entget blk2)))) ; Block name
;;             (cons 10 blk-midpoint) ; Insertion point
;;             (cons 41 1.0) ; Scale X
;;             (cons 42 1.0) ; Scale Y
;;             (cons 43 1.0) ; Scale Z
;;             (cons 50 0.0) ; Rotation angle
;;             (cons 8 "0") ; Layer
;;           )
;;         )
;;       )
;;     )

;;     (setq i (1+ i))
;;   )

;;   ;; Sort blocks into columns by X-coordinates
;;   (setq sorted-blocks (vl-sort block-data 
;;                                (function (lambda (a b) (< (car a) (car b))))
;;                       )
;;   )

;;   ;; Group blocks by X-coordinates (columns)
;;   (setq columns '())

;;   (foreach blk sorted-blocks 
;;     (setq found nil)
;;     (setq x-value (car blk))

;;     ;; Check if the block belongs to an existing column
;;     (setq j 0)
;;     (while (and (< j (length columns)) (not found)) 
;;       (setq col (nth j columns))
;;       (setq first-x (car (car col))) ;; X of first block in the column

;;       ;; If X is close, add it to the column
;;       (if (< (abs (- x-value first-x)) 5)  ; Adjust 5 for tolerance
;;         (progn 
;;           (setq columns (append (vl-remove col columns) 
;;                                 (list (append col (list blk)))
;;                         )
;;           )
;;           (setq found T)
;;         )
;;       )
;;       (setq j (1+ j))
;;     )

;;     ;; If no column found, create a new one
;;     (if (not found) 
;;       (setq columns (append columns (list (list blk))))
;;     )
;;   )

;;   ;; Convert main line to vla-object
;;   (setq main-line-obj (vlax-ename->vla-object main-line))

;;   ;; Process each column: Sort by Y and connect blocks
;;   (foreach column columns 
;;     (setq sorted-column (vl-sort column 
;;                                  (function (lambda (a b) (> (cadr a) (cadr b))))
;;                         )
;;     ) ; Sort top to bottom

;;     ;; Sort blocks by distance from main line
;;     (setq block-distances '())
;;     (foreach blk sorted-column 
;;       (setq closest-point (vlax-curve-getClosestPointTo main-line-obj blk))
;;       (setq dist (distance blk closest-point))
;;       (setq block-distances (cons (list blk dist) block-distances))
;;     )

;;     ;; Sort blocks by distance to main line
;;     (setq sorted-blocks-by-dist (vl-sort block-distances 
;;                                          (function 
;;                                            (lambda (a b) (> (cadr a) (cadr b)))
;;                                          )
;;                                 )
;;     )

;;     ;; Connect blocks within the column and assign colors
;;     (setq k 0)
;;     (setq last-color nil)
;;     ; (while (< k (1- (length sorted-blocks-by-dist))) 
;;     ;   (setq blk1 (car (nth k sorted-blocks-by-dist)))
;;     ;   (setq blk2 (car (nth (1+ k) sorted-blocks-by-dist)))
;;     (while (< k (1- (length sorted-column))) 
;;       (setq blk1 (nth k sorted-column))
;;       (setq blk2 (nth (1+ k) sorted-column))

;;       ;; Determine color based on block distance ranking
;;       (setq color (cond 
;;                     ((<= k 1) 1) ; Red for first two block (most distant)
;;                     ((and (> k 1) (< k 4)) 3) ; Green for the next four blocks
;;                     ((and (> k 3) (< k 10)) 6) ; magenta for the next ten blocks
;;                     ((and (> k 9) (< k 15)) 4) ; Cyan for the next fifteen blocks
;;                     ((and (> k 14) (< k 30)) 7) ; white for the next thirty blocks
;;                     ((and (> k 29) (< k 60)) 52) ; Orange for the next sixty blocks
;;                     (t 5) ; Light blue for remaining blocks
;;                   )
;;       )

;;       ;; Store the color for the next connection
;;       ; (setq last-color color)


;;       ;; Draw a line between blocks with appropriate color
;;       (entmake 
;;         (list (cons 0 "LINE") 
;;               (cons 10 blk1)
;;               (cons 11 blk2)
;;               (cons 8 "0")
;;               (cons 62 color)
;;         )
;;       ) ; Set color based on distance
;;       (setq k (1+ k))
;;     )

;;     ;; Find the closest block to the main line in this column
;;     (setq closest-block (car (last sorted-blocks-by-dist))) ; closest block will be the last one after sorting

;;     ;; Draw the line to the closest block in cyan
;;     (if closest-block 
;;       (progn 
;;         (setq closest-point (vlax-curve-getClosestPointTo main-line-obj 
;;                                                           closest-block
;;                             )
;;         )

;;         (entmake 
;;           (list (cons 0 "LINE") 
;;                 (cons 10 closest-block)
;;                 (cons 11 closest-point)
;;                 (cons 8 "0")
;;                 (cons 62 2)
;;           )
;;         )
;;       )
;;     )
;;   )

;;   (princ "\nConnections drawn successfully.")
;;   (princ)
;; )




(defun c:hani-connect-columns () 
  ;; Select main pipe
  (setq main-line (car (entsel "\nSelect main pipe: ")))
  (if (not main-line) 
    (progn 
      (princ "\nNo line selected.")
      (exit)
    )
  )
  
  ;; Get main line's Y-coordinate
  (setq main-line-obj (vlax-ename->vla-object main-line))
  (setq main-line-min (vlax-curve-getStartPoint main-line-obj))
  (setq main-line-y (cadr main-line-min))
  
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
                                 0))
        
        ;; Ensure the block is below the main line
        (if (< (cadr blk-midpoint) main-line-y)
          (setq block-data (cons blk-midpoint block-data))
        )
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
      (setq columns (append columns (list (list blk)))))
  )
  
  ;; Process each column: Sort by Y and connect blocks
  (foreach column columns 
    (setq sorted-column (vl-sort column (function (lambda (a b) (> (cadr a) (cadr b))))))
    (setq block-count (length sorted-column))
    
    (setq block-distances '())
    (foreach blk sorted-column 
      (setq closest-point (vlax-curve-getClosestPointTo main-line-obj blk))
      (setq dist (distance blk closest-point))
      (setq block-distances (cons (list blk dist) block-distances))
    )
    
    (setq sorted-blocks-by-dist (vl-sort block-distances (function (lambda (a b) (< (cadr a) (cadr b))))))
    
    (setq k 0)
    (while (< k (1- block-count)) 
      (setq blk1 (nth k sorted-column))
      (setq blk2 (nth (1+ k) sorted-column))
      
      (setq color (cond 
                    ((> k (- block-count 2)) 1)  ; Red for last two blocks
                    ((and (< k (- block-count 2)) (> k (- block-count 4))) 3)  ; Green
                    ((and (< k (- block-count 4)) (> k (- block-count 10))) 6)  ; Magenta
                    ((and (< k (- block-count 10)) (> k (- block-count 15))) 4)  ; Cyan
                    ((and (< k (- block-count 15)) (> k (- block-count 30))) 7)  ; White
                    ((and (< k (- block-count 30)) (> k (- block-count 60))) 52) ; Orange
                    (t 5)))  ; Light blue
      
      (entmake (list (cons 0 "LINE") (cons 10 blk1) (cons 11 blk2) (cons 8 "0") (cons 62 color)))
      (setq k (1+ k))
    )
    
    (setq closest-block (caar sorted-blocks-by-dist))
    (if closest-block 
      (progn 
        (setq closest-point (vlax-curve-getClosestPointTo main-line-obj closest-block))
        (entmake (list 
                      (cons 0 "LINE") 
                      (cons 10 closest-block) 
                      (cons 11 closest-point) 
                      (cons 8 "0") 
                      (cons 62 1)))
      )
    )
  )
  
  (princ "\nConnections drawn successfully.")
  (princ)
)
