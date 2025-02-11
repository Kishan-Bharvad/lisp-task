
(defun t-connect-columns (layer block-name second-block-from-dropdown) 
  (vl-load-com) ; Load VLAX functions

  ;; Start a while loop to allow multiple iterations

  ;; Select main pipe
  (setq main-line (car (entsel "\nSelect main pipe (or press Enter to exit): ")))
  (if (not main-line) 
    (progn 
      (princ "\nNo line selected. Exiting.")
      (exit)
    )
  )

  ;; Select the first block reference
  (setq blk (car (entsel "\nSelect the first block reference: ")))
  (if (not blk) 
    (progn 
      (princ "\nNo first block selected. Exiting.")
      (exit)
    )
  )

  ;; Select the second block reference based on user choice
  (if second-block-from-dropdown 
    (progn 
      ;; Set the second block to the block name from the dropdown
      (setq blk2 block-name) ;; Use the block name from the dropdown
      (princ (strcat "\nSecond block selected from dropdown: " blk2))
    )
    (progn 
      ;; Get the second block from the drawing
      (setq blk2 (car (entsel "\nSelect the second block reference from the drawing: ")))
      (if (not blk2) 
        (progn 
          (princ "\nNo second block selected.")
          (exit)
        )
      )
    )
  )

  (while T 
    ;; Get the name of the first selected block
    (setq blkname (cdr (assoc 2 (entget blk))))

    ;; Select all blocks
    (setq blocks (ssget '((0 . "INSERT"))))
    (if (not blocks) 
      (progn 
        (princ "\nNo blocks found in the drawing. Exiting.")
        (exit)
      )
    )

    ;; Convert selection set to a list of block midpoints, only matching the first block's name
    (setq block-data '())

    ;; Ensure correct UCS and insertion base
    (setvar "INSBASE" '(0.0 0.0 0.0))
    (command "_.UCS" "_World")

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
          (if second-block-from-dropdown 
            (command "._INSERT" blk2 blk-midpoint "1" "1" "1" "0")
            (command "._INSERT" 
                     (cdr (assoc 2 (entget blk2)))
                     blk-midpoint
                     "1"
                     "1"
                     "1"
                     "0"
            )
            ;; (entmake 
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
          )
        )
      )

      (setq i (1+ i))
    )
    (command "._REGEN")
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

    ;; Calculate the midpoint of each column
    (setq column-midpoints '())
    (foreach column columns 
      (setq sorted-column (vl-sort column 
                                   (function (lambda (a b) (> (cadr a) (cadr b))))
                          )
      ) ; Sort top to bottom

      ;; Calculate the midpoint of the column
      (setq column-midpoint (list (car (car sorted-column)) 
                                  (/ 
                                    (+ (cadr (car sorted-column)) 
                                       (cadr (last sorted-column))
                                    )
                                    2
                                  )
                                  0
                            )
      )
      (setq column-midpoints (cons column-midpoint column-midpoints))
    )

    ;; Connect the midpoints of all columns
    (setq connected-line-points (vl-sort column-midpoints 
                                         (function 
                                           (lambda (a b) (< (car a) (car b)))
                                         )
                                )
    )

    ;; Draw lines between the midpoints
    (setq k 0)
    (while (< k (1- (length connected-line-points))) 
      (setq pt1 (nth k connected-line-points))
      (setq pt2 (nth (1+ k) connected-line-points))
      (entmake 
        (list (cons 0 "LINE") 
              (cons 10 pt1)
              (cons 11 pt2)
              (cons 8 (vl-princ-to-string layer))
              (cons 62 151) ; light blue color
              (cons 39 80)
        )
      )
      (setq k (1+ k))
    )

    ;; Calculate the midpoint of the connected line
    (setq connected-line-midpoint (list 
                                    (/ 
                                      (+ (car (car connected-line-points)) 
                                         (car (last connected-line-points))
                                      )
                                      2
                                    )
                                    (/ 
                                      (+ (cadr (car connected-line-points)) 
                                         (cadr (last connected-line-points))
                                      )
                                      2
                                    )
                                    0
                                  )
    )

    ;; Find the nearest point on the main line to the connected line's midpoint
    (setq nearest-point (vlax-curve-getClosestPointTo main-line-obj 
                                                      connected-line-midpoint
                        )
    )

    ;; Draw a line from the connected line's midpoint to the nearest point on the main line
    (entmake 
      (list (cons 0 "LINE") 
            (cons 10 connected-line-midpoint)
            (cons 11 nearest-point)
            (cons 8 (vl-princ-to-string layer))
            (cons 62 151) ; light blue color
            (cons 39 80)
      )
    )

    ;; Draw lines between blocks in each column with the specified color scheme
    (foreach column columns 
      (setq sorted-column (vl-sort column 
                                   (function (lambda (a b) (> (cadr a) (cadr b))))
                          )
      ) ; Sort top to bottom

      ;; Calculate the midpoint of the column
      (setq column-midpoint (list (car (car sorted-column)) 
                                  (/ 
                                    (+ (cadr (car sorted-column)) 
                                       (cadr (last sorted-column))
                                    )
                                    2
                                  )
                                  0
                            )
      )

      ;; Draw lines from the first block to the midpoint
      (setq k          0
            last-color 1
      )
      (while (< k (1- (length sorted-column))) 
        (setq pt1 (nth k sorted-column))
        (setq pt2 (nth (1+ k) sorted-column))

        ;; Stop drawing if pt2 is beyond the midpoint
        (if (> (cadr pt2) (cadr column-midpoint)) 
          (progn 
            (setq color (get-color k))
            (setq last-color color) ; Store last used color before stopping
            (setq thickness (get-thickness color)) ; Get corresponding thickness

            (entmake 
              (list (cons 0 "LINE") 
                    (cons 10 pt1)
                    (cons 11 pt2)
                    (cons 8 (vl-princ-to-string layer))
                    (cons 62 color)
                    (cons 39 thickness) ; Set line thickness
              )
            )
          )
          (setq k (1- (length sorted-column))) ; Force exit loop
        )
        (setq k (1+ k))
      )

      ;; Store last forward block connected before stopping
      (setq last-forward-pt pt1)

      ;; Draw lines from the last block to the midpoint with correct reverse coloring
      (setq k (1- (length sorted-column))) ; Start from last block
      (setq rev-k          0
            last-rev-color 1
      )

      (while (> k 0) 
        (setq pt1 (nth k sorted-column))
        (setq pt2 (nth (1- k) sorted-column))

        ;; Stop drawing if pt2 is beyond the midpoint
        (if (< (cadr pt2) (cadr column-midpoint)) 
          (progn 
            (setq color (get-color rev-k))
            (setq last-rev-color color) ; Store last used color before stopping
            (setq thickness (get-thickness color)) ; Get corresponding thickness

            (entmake 
              (list (cons 0 "LINE") 
                    (cons 10 pt1)
                    (cons 11 pt2)
                    (cons 8 (vl-princ-to-string layer))
                    (cons 62 color)
                    (cons 39 thickness) ; Set line thickness
              )
            )
          )
          (setq k 0) ; Force exit loop
        )
        (setq k (1- k)) ; Move up the list (backwards)
        (setq rev-k (1+ rev-k)) ; Increase color index
      )

      ;; Store last reverse block connected before stopping
      (setq last-reverse-pt pt1)

      ;; Connect the two nearest blocks to the midpoint with last used color
      (setq thickness (get-thickness last-color))
      (entmake 
        (list (cons 0 "LINE") 
              (cons 10 last-forward-pt)
              (cons 11 column-midpoint)
              (cons 8 (vl-princ-to-string layer))
              (cons 62 last-color) ; Use last forward color
              (cons 39 thickness) ; Set line thickness
        )
      )
      (setq thickness (get-thickness last-rev-color))
      (entmake 
        (list (cons 0 "LINE") 
              (cons 10 last-reverse-pt)
              (cons 11 column-midpoint)
              (cons 8 (vl-princ-to-string layer))
              (cons 62 last-rev-color) ; Use last reverse color
              (cons 39 thickness) ; Set line thickness
        )
      )
    )

    (princ "\nConnections drawn successfully.")
  )
  (princ)
)





(defun t-connect-single-columns (layer block-name second-block-from-dropdown) 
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

  (if second-block-from-dropdown 
    (progn 
      ;; Set the second block to the block name from the dropdown
      (setq blk2 block-name) ;; Use the block name from the dropdown
      (princ (strcat "\nSecond block selected from dropdown: " blk2))
    )
    (progn 
      ;; Get the second block from the drawing
      (setq blk2 (car (entsel "\nSelect the second block reference from the drawing: ")))
      (if (not blk2) 
        (progn 
          (princ "\nNo second block selected.")
          (exit)
        )
      )
    )
  )

  (while T 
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

          ;; Store block's midpoint in a list
          (setq block-data (cons blk-midpoint block-data))
          (if second-block-from-dropdown 
            (command "._INSERT" blk2 blk-midpoint "1" "1" "1" "0")
            (command "._INSERT" 
                     (cdr (assoc 2 (entget blk2)))
                     blk-midpoint
                     "1"
                     "1"
                     "1"
                     "0"
            )
          )
        )
      )

      (setq i (1+ i))
    )

    ;; Determine if blocks are in a column (vertical) or row (horizontal)
    (setq x-values (mapcar 'car block-data))
    (setq y-values (mapcar 'cadr block-data))
    (setq x-range (abs (- (apply 'max x-values) (apply 'min x-values))))
    (setq y-range (abs (- (apply 'max y-values) (apply 'min y-values))))

    (if (> x-range y-range) 
      (setq is-row T) ; Blocks are in a row (horizontal)
      (setq is-row nil) ; Blocks are in a column (vertical)
    )

    ;; Sort blocks based on their alignment
    (if is-row 
      (setq sorted-blocks (vl-sort block-data 
                                   (function (lambda (a b) (< (car a) (car b))))
                          )
      )
      (setq sorted-blocks (vl-sort block-data 
                                   (function (lambda (a b) (> (cadr a) (cadr b))))
                          )
      )
    )

    ;; Draw lines between blocks with colors
    (setq k 0)
    (while (< k (1- (length sorted-blocks))) 
      (setq pt1 (nth k sorted-blocks))
      (setq pt2 (nth (1+ k) sorted-blocks))

      (setq color (get-color k))
      (setq thickness (get-thickness color))

      (entmake 
        (list (cons 0 "LINE") 
              (cons 10 pt1)
              (cons 11 pt2)
              (cons 8 (vl-princ-to-string layer))
              (cons 62 color)
              (cons 39 thickness)
        )
      )
      (setq k (1+ k))
    )

    ;; Connect the nearest block to the main line
    (setq main-line-obj (vlax-ename->vla-object main-line))
    (setq nearest-block nil)
    (setq min-distance nil)

    ;; Find the nearest block to the main line
    (foreach pt block-data 
      (setq nearest-point (vlax-curve-getClosestPointTo main-line-obj pt))
      (setq dist (distance pt nearest-point))

      (if (or (not min-distance) (< dist min-distance)) 
        (setq min-distance  dist
              nearest-block pt
        )
      )
    )

    ;; Draw a line from the main line to the nearest block
    (if nearest-block 
      (progn 
        (setq nearest-point (vlax-curve-getClosestPointTo main-line-obj 
                                                          nearest-block
                            )
        )

        (entmake 
          (list (cons 0 "LINE") 
                (cons 10 nearest-point)
                (cons 11 nearest-block)
                (cons 8 (vl-princ-to-string layer))
                (cons 62 151) ; Light blue color
                (cons 39 80)
          )
        )
      )
    )

    (princ "\nConnections drawn successfully.")
  )
  (princ)
)

(defun get-color (index) 
  (cond 
    ((<= index 1) 1) ; Red for first two blocks (most distant)
    ((and (> index 1) (< index 4)) 3) ; Green for the next four blocks
    ((and (> index 3) (< index 10)) 6) ; Magenta for the next ten blocks
    ((and (> index 9) (< index 15)) 4) ; Cyan for the next fifteen blocks
    ((and (> index 14) (< index 30)) 7) ; White for the next thirty blocks
    ((and (> index 29) (< index 60)) 151) ; Light blue for the next sixty blocks
    (t 5) ; Blue for remaining blocks
  )
)

(defun get-thickness (color) 
  (cond 
    ((= color 1) 25) ; Red -> 25 mm
    ((= color 3) 32) ; Green -> 30 mm
    ((= color 6) 40) ; Magenta -> 40 mm
    ((= color 4) 50) ; Cyan -> 50 mm
    ((= color 7) 65) ; White -> 65 mm
    ((= color 151) 80) ; Light blue -> 80 mm
    (t 100) ; Blue (default) -> 100 mm
  )
)


(defun connect-columns (layer block-name second-block-from-dropdown) 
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

  (if second-block-from-dropdown 
    (progn 
      ;; Set the second block to the block name from the dropdown
      (setq blk2 block-name) ;; Use the block name from the dropdown
      (princ (strcat "\nSecond block selected from dropdown: " blk2))
    )
    (progn 
      ;; Get the second block from the drawing
      (setq blk2 (car (entsel "\nSelect the second block reference from the drawing: ")))
      (if (not blk2) 
        (progn 
          (princ "\nNo second block selected.")
          (exit)
        )
      )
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

        ; (command "._INSERT" block-name blk-midpoint "1" "1" "1" "0")

        ;; Store block's midpoint in a list
        (setq block-data (cons blk-midpoint block-data))
        (if second-block-from-dropdown 
          (command "._INSERT" blk2 blk-midpoint "1" "1" "1" "0")
          (command "._INSERT" 
                   (cdr (assoc 2 (entget blk2)))
                   blk-midpoint
                   "1"
                   "1"
                   "1"
                   "0"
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

      (setq blk1 (nth k sorted-blocks-by-dist))
      (setq blk2 (nth (1+ k) sorted-blocks-by-dist))

      (setq blk1 (car blk1)) ;; Extract the actual coordinate
      (setq blk2 (car blk2)) ;; Extract the actual coordinate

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
              (cons 8 (vl-princ-to-string layer))
              (cons 62 color)
              (cons 39 thickness)
        )
      ) ; Set color based on distance
      (setq k (1+ k))
    )

    (setq closest-block (car (last sorted-blocks-by-dist))) ; closest block will be the last one after sorting

    ;; Draw the line to the closest block in cyan
    (if closest-block 
      (progn 
        (setq closest-point (vlax-curve-getClosestPointTo main-line-obj 
                                                          closest-block
                            )
        )

        ;; Check if the column has only one block; if so, force color to 1 (red)
        (if (= (length sorted-blocks-by-dist) 1) 
          (setq last-color 1) ; Set color to red if only one block exists
        )

        ;; Define the thickness for the closest block based on the color
        (setq thickness (cond 
                          ((= last-color 1) 25) ; Red -> 25 mm
                          ((= last-color 3) 30) ; Green -> 32 mm
                          ((= last-color 6) 40) ; Magenta -> 40 mm
                          ((= last-color 4) 50) ; Cyan -> 50 mm
                          ((= last-color 7) 65) ; White -> 65 mm
                          ((= last-color 52) 80) ; Orange -> 80 mm
                          (t 100) ; Blue (default) -> 100 mm
                        )
        )
        (entmake 
          (list (cons 0 "LINE") 
                (cons 10 closest-block)
                (cons 11 closest-point)
                (cons 8 (vl-princ-to-string layer))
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


(defun load-dcl (dcl-file) 
  (setq dcl-id (load_dialog dcl-file))
  (if (not (new_dialog "t_connect_dialog" dcl-id)) 
    (progn 
      (princ "\nError: Unable to load dialog box.")
      (exit)
    )
  )
)


(defun get-block-names-from-folder (folder-path) 
  (setq block-names '())
  (setq files (vl-directory-files folder-path "*.dwg" 1)) ; Get all DWG files in the folder
  (foreach file files 
    (setq block-name (vl-filename-base file)) ; Remove the .dwg extension
    (setq block-names (cons block-name block-names))
  )
  (reverse block-names) ; Return the list in the correct order
)

(defun show-dialog () 
  (load-dcl 
    "C:/Users/Kishan/Desktop/folder of lisp/color pipe/block list/t-connect_final 1.dcl"
  )

  ;; Get all layers in the drawing
  (setq layers (list))
  (vlax-for layer (vla-get-layers (vla-get-activedocument (vlax-get-acad-object))) 
    (setq layers (cons (vla-get-name layer) layers))
  )
  (setq layers (reverse layers)) ;; Reverse to maintain original order

  ;; Populate the drop-down list with layers
  (start_list "layer_list")
  (mapcar 'add_list layers)
  (end_list)

  ;; Set the default layer to the current layer
  (setq current-layer (getvar "clayer"))
  (set_tile "layer_list" (itoa (vl-position current-layer layers))) ;; Set default layer index

  ;; Get block names from the sprinklers folder
  (setq sprinkler-folder "C:/Program Files/Gstarsoft/GstarCAD2018/Support") ;; Update path
  (setq block-names (get-block-names-from-folder sprinkler-folder))

  ;; Populate the drop-down list with block names
  (start_list "sprinkler_list")
  (mapcar 'add_list block-names)
  (end_list)

  ;; Set the default block to the first one in the list
  (set_tile "sprinkler_list" "0")

  ;; Initialize Selected Indices Before Dialog Starts
  (setq selected-layer-index 0) ;; Default to first layer
  (setq selected-sprinkler-index 0) ;; Default to first block
  (setq second-block-from-dropdown T) ;; Default to selecting from dropdown

  ;; Initially disable sprinkler list (hidden)
  (mode_tile "sprinkler_list" 1)

  ;; Store selected index before closing the dialog
  (action_tile "layer_list" "(setq selected-layer-index (atoi $value))")

  (action_tile "second_block_dropdown" 
               "(setq second-block-from-dropdown T) 
     (mode_tile \"sprinkler_list\" 0)"










               ;; Enable sprinkler list
  )

  (action_tile "second_block_drawing" 
               "(setq second-block-from-dropdown nil) 
     (mode_tile \"sprinkler_list\" 1)"










               ;; Disable sprinkler list
  )

  (action_tile "sprinkler_list" "(setq selected-sprinkler-index (atoi $value))")
  (action_tile "multiple_columns" "(setq dialog-exit 1) (done_dialog 1)")
  (action_tile "single_column" "(setq dialog-exit 2) (done_dialog 2)")
  (action_tile "column_wise" "(setq dialog-exit 3) (done_dialog 3)")
  (action_tile "cancel" "(setq dialog-exit 0) (done_dialog 0)")

  (setq result (start_dialog))

  ;; Convert selected index to layer name
  (if 
    (and selected-layer-index 
         (>= selected-layer-index 0)
         (< selected-layer-index (length layers))
    )
    (setq selected-layer (nth selected-layer-index layers))
    (setq selected-layer nil)
  ) ;; In case of an invalid index

  ;; Convert selected index to block name
  (if 
    (and selected-sprinkler-index 
         (>= selected-sprinkler-index 0)
         (< selected-sprinkler-index (length block-names))
    )
    (setq selected-sprinkler (nth selected-sprinkler-index block-names))
    (setq selected-sprinkler nil)
  ) ;; In case of an invalid index

  ;; Debugging Outputs
  (princ "\nSelected Layer: ")
  (princ selected-layer)
  (princ "\nSelected Sprinkler: ")
  (princ selected-sprinkler)
  (princ "\nSecond Block From Dropdown: ")
  (princ second-block-from-dropdown)
  (princ "\n")

  (unload_dialog dcl-id)

  ;; Return the selected layer name, block name, second block selection method, and result
  (list result selected-layer selected-sprinkler second-block-from-dropdown)
)

(defun c:T-Connect () 
  (setq dialog-result (show-dialog))
  (setq choice (car dialog-result))
  (setq selected-layer (cadr dialog-result))
  (setq selected-sprinkler (caddr dialog-result))
  (setq second-block-from-dropdown (cadddr dialog-result))

  (cond 
    ((= choice 1)
     (t-connect-columns 
       selected-layer
       selected-sprinkler
       second-block-from-dropdown
     )
    )
    ((= choice 2)
     (t-connect-single-columns 
       selected-layer
       selected-sprinkler
       second-block-from-dropdown
     )
    )
    ((= choice 3)
     (connect-columns selected-layer selected-sprinkler second-block-from-dropdown)
    )
    (t (princ "\nOperation canceled or invalid choice!"))
  )
  (princ)
)
