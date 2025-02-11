
(defun c:merged-connect-columns ()
  (vl-load-com)  ; Load VLAX functions

  ;; User selects the main line
  (setq main-line (car (entsel "\nSelect main pipe (line): ")))
  (if (not main-line)
    (progn
      (princ "\nNo main line selected.")
      (exit)
    )
  )

  ;; User selects the first block reference
  (setq blk (car (entsel "\nSelect the main block type: ")))
  (if (not blk)
    (progn
      (princ "\nNo first block selected.")
      (exit)
    )
  )

  ;; User selects the second block reference
  (setq blk2 (car (entsel "\nSelect the second block reference to insert: ")))
  (if (not blk2)
    (progn
      (princ "\nNo second block selected.")
      (exit)
    )
  )

  ;; Get the name of the first selected block
  (setq blkname (cdr (assoc 2 (entget blk))))

  ;; Select all block references in the drawing
  (setq blocks (ssget '((0 . "INSERT"))))
  (if (not blocks)
    (progn
      (princ "\nNo blocks found in the drawing.")
      (exit)
    )
  )

  ;; Convert selection set to a list of block midpoints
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

        ;; Store block's midpoint in a list
        (setq block-data (cons blk-midpoint block-data))

        ;; Insert the second block at the calculated midpoint
        (entmake
          (list
            (cons 0 "INSERT")           ; Entity type
            (cons 2 (cdr (assoc 2 (entget blk2)))) ; Block name
            (cons 10 blk-midpoint)      ; Insertion point
            (cons 41 1.0)               ; Scale X
            (cons 42 1.0)               ; Scale Y
            (cons 43 1.0)               ; Scale Z
            (cons 50 0.0)               ; Rotation angle
            (cons 8 "0")                ; Layer
          )
        )
      )
    )
    (setq i (1+ i))
  )

  ;; Sort blocks into columns by X-coordinates
  (setq sorted-blocks (vl-sort block-data
                               (function (lambda (a b) (< (car a) (car b))))))

  ;; Group blocks into columns dynamically
  (setq columns '())

  (foreach blk sorted-blocks
    (setq found nil)
    (setq x-value (car blk))

    ;; Check if the block belongs to an existing column
    (setq j 0)
    (while (and (< j (length columns)) (not found))
      (setq col (nth j columns))
      (setq first-x (car (car col)))  ;; X of first block in column

      ;; If X is close, add it to the column
      (if (< (abs (- x-value first-x)) 5)  ; Adjust tolerance as needed
        (progn
          (setq columns (append (vl-remove col columns) (list (append col (list blk)))))
          (setq found T)
        )
      )
      (setq j (1+ j))
    )

    ;; If no column found, create a new one
    (if (not found)
      (setq columns (append columns (list (list blk)))))
  )

  ;; Convert main line to VLA object
  (setq main-line-obj (vlax-ename->vla-object main-line))

  ;; Process each column
  (foreach column columns
    ;; Sort column by Y-coordinate (top to bottom)
    (setq sorted-column (vl-sort column
                                 (function (lambda (a b) (> (cadr a) (cadr b))))))

    ;; Calculate distances from the main line
    (setq block-distances '())
    (foreach blk sorted-column
      (setq closest-point (vlax-curve-getClosestPointTo main-line-obj blk))
      (setq dist (distance blk closest-point))
      (setq block-distances (cons (list blk dist) block-distances))
    )

    ;; Sort blocks by distance to main line
    (setq sorted-blocks-by-dist (vl-sort block-distances
                                         (function (lambda (a b) (> (cadr a) (cadr b))))))

    ;; Connect blocks within the column and assign colors
    (setq k 0)
    (setq last-color nil)
    (while (< k (1- (length sorted-blocks-by-dist)))
      (setq blk1 (car (nth k sorted-blocks-by-dist)))
      (setq blk2 (car (nth (1+ k) sorted-blocks-by-dist)))

      ;; Determine color based on block distance ranking
      (setq color (cond
                    ((<= k 1) 1) ; Red for first two blocks (most distant)
                    ((and (> k 1) (< k 4)) 3) ; Green for the next four blocks
                    ((and (> k 3) (< k 10)) 6) ; Magenta for the next ten blocks
                    ((and (> k 9) (< k 15)) 4) ; Cyan for the next fifteen blocks
                    ((and (> k 14) (< k 30)) 7) ; White for the next thirty blocks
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
      )
      (setq k (1+ k))
    )

    ;; Find the closest block to the main line in this column
    (setq closest-block (car (last sorted-blocks-by-dist)))

    ;; Draw the line to the closest block with the last assigned color
    (if closest-block
      (progn
        (setq closest-point (vlax-curve-getClosestPointTo main-line-obj closest-block))
        (entmake
          (list (cons 0 "LINE")
                (cons 10 closest-block)
                (cons 11 closest-point)
                (cons 8 "0")
                (cons 62 last-color)
          )
        )
      )
    )
  )

  (princ "\nConnections drawn successfully.")
  (princ)
)