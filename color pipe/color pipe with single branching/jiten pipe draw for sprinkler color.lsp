(defun c:jiten-connect-columns ()
  (vl-load-com)  ; Load VLAX functions

  ;; User selects the main line
  (setq main-line (car (entsel "\nSelect main pipe (line): ")))

  ;; User selects the first block reference
  (setq blk (car (entsel "\nSelect the main block type: ")))

  ;; User selects a block where blk2 should be inserted at its midpoint
  (setq blk2-ref (car (entsel "\nSelect the block for inserting the additional block (blk2): ")))

  ;; Validate selections
  (if (or (not main-line) (not blk) (not blk2-ref))
    (progn
      (princ "\nSelection missing. Please select all required objects.")
      (exit)
    )
  )

  ;; Get the block name to filter other blocks of the same type
  (setq blkname (cdr (assoc 2 (entget blk))))

  ;; Select all block references in the drawing
  (setq blocks (ssget '((0 . "INSERT"))))

  (if (not blocks)
    (progn
      (princ "\nNo blocks found in the selection.")
      (exit)
    )
  )

  ;; Convert selection set to a list of midpoints
  (setq block-data '())

  (setq i 0)
  (while (< i (sslength blocks))
    (setq blk (ssname blocks i))
    (setq name (cdr (assoc 2 (entget blk))))
    (setq name1 (cdr (assoc 2 (entget blk2-ref))))
    ;; Process only blocks that match the selected block type
    (if (= name blkname)
      (progn
        (setq blk-obj (vlax-ename->vla-object blk))

        ;; Get bounding box for the block
        (vla-getboundingbox blk-obj 'MinPt 'MaxPt)
        (setq pt1 (vlax-safearray->list MinPt))
        (setq pt2 (vlax-safearray->list MaxPt))

        ;; Calculate midpoint
        (setq blk-midpoint (list (/ (+ (car pt1) (car pt2)) 2)
                                 (/ (+ (cadr pt1) (cadr pt2)) 2)
                                 0))

        ;; Store block's midpoint in a list
        (setq block-data (cons blk-midpoint block-data))
        (entmake
          (list
            (cons 0 "INSERT")           ; Entity type
            (cons 2 (cdr (assoc 2 (entget blk2-ref)))) ; Block name
            (cons 10 blk-midpoint)            ; Insertion point
            (cons 41 1.0)             ; Scale X
            (cons 42 1.0)             ; Scale Y
            (cons 43 1.0)             ; Scale Z
            (cons 50 0.0)             ; Rotation angle
            (cons 8 "0")              ; Layer
          )
          )
      )
    )
    (setq i (1+ i))
  )

  ;; Sort blocks into columns based on X-coordinates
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

    ;; Connect blocks within the column
    (setq k 0)
    (while (< k (1- (length sorted-column)))
      (setq blk1 (nth k sorted-column))
      (setq blk2 (nth (1+ k) sorted-column))

      ;; Draw a line between blocks (green)
      (entmake
        (list (cons 0 "LINE")
              (cons 10 blk1)
              (cons 11 blk2)
              (cons 8 "0")
              (cons 62 3)))
      (setq k (1+ k))
    )

    ;; Find the closest block to the main line in this column
    (setq min-dist 1e99)
    (setq closest-block nil)

    (foreach blk sorted-column
      (setq closest-point (vlax-curve-getClosestPointTo main-line-obj blk))
      (setq dist (distance blk closest-point))

      (if (< dist min-dist)
        (progn
          (setq min-dist dist)
          (setq closest-block blk)
        )
      )
    )

    ;; Connect the closest block to the main line (red)
    (if closest-block
      (progn
        (setq closest-point (vlax-curve-getClosestPointTo main-line-obj closest-block))
        (entmake
          (list (cons 0 "LINE")
                (cons 10 closest-block)
                (cons 11 closest-point)
                (cons 8 "0")
                (cons 62 1)))
      )
    )
  )

  (princ "\nConnections drawn successfully, and additional block inserted.")
  (princ)
)
