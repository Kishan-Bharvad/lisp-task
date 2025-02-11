(defun c:t-connect-columns ( / main-line blk blk2 blkname blocks block-data column column-midpoint column-midpoints columns connected-line-midpoint connected-line-points i j k last-color last-forward-pt last-reverse-pt last-rev-color main-line-obj nearest-point pt1 pt2 rev-k sorted-blocks sorted-column x-value) 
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
                                       (function (lambda (a b) (< (car a) (car b))))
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
            (cons 8 "0")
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
          (cons 8 "0")
          (cons 62 151) ; light blue color
          (cons 39 80)
    )
  )
  (defun get-color (index) 
    (cond 
      ((<= index 1) 1) ; Red for first two blocks (most distant)
      ((and (> index 1) (< index 4)) 3) ; Green for the next four blocks
      ((and (> index 3) (< index 10)) 6) ; Magenta for the next ten blocks
      ((and (> index 9) (< index 15)) 4) ; Cyan for the next fifteen blocks
      ((and (> index 14) (< index 30)) 7) ; White for the next thirty blocks
      ((and (> index 29) (< index 60)) 151) ; Light blue for the next sixty blocks
      (t 5) ; blue for remaining blocks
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
                  (cons 8 "0")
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
                  (cons 8 "0")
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
            (cons 8 "0")
            (cons 62 last-color) ; Use last forward color
            (cons 39 thickness) ; Set line thickness
      )
    )
    (setq thickness (get-thickness last-rev-color))
    (entmake 
      (list (cons 0 "LINE") 
            (cons 10 last-reverse-pt)
            (cons 11 column-midpoint)
            (cons 8 "0")
            (cons 62 last-rev-color) ; Use last reverse color
            (cons 39 thickness) ; Set line thickness
      )
    )
  )

  (princ "\nConnections drawn successfully.")
  (princ)
)




(defun split-string (str delimiter / pos result)
  (setq result '())
  (while (setq pos (vl-string-search delimiter str))
    (setq result (append result (list (substr str 1 pos))))
    (setq str (substr str (+ pos 2)))
  )
  (append result (list str))
)

(defun get-line-length (ent)
  (setq entData (entget ent))
  (setq pt1 (cdr (assoc 10 entData)))  ; Start point
  (setq pt2 (cdr (assoc 11 entData)))  ; End point
  (distance pt1 pt2)                   ; Calculate length
)

(defun c:totalLength ( / ss1 layer1 color1 linetype1 layer color linetype ss totalLength i ent entData length)
  ;; Prompt the user to select a line and get its properties
  (setq ss1 (entget (car (entsel "\nSelect a line: "))))
  (setq layer1 (cdr (assoc 8 ss1)))
  (setq color1 (cdr (assoc 62 ss1)))
  (setq linetype1 (cdr (assoc 6 ss1)))

  ;; Handle missing values (default values for ss1)
  (if (null layer1) (setq layer1 "UnknownLayer"))
  (if (null color1) (setq color1 256))  ;; 256 means "ByLayer" in AutoCAD
  (if (null linetype1) (setq linetype1 "ByLayer"))

  ;; Select all lines in the drawing
  (setq ss (ssget "_X" '((0 . "LINE"))))
  (if ss
    (progn
      (setq totalLength 0.0)  ; Initialize total length
      (setq i 0)
      (while (< i (sslength ss))
        (setq ent (ssname ss i))
        (setq entData (entget ent))

        ;; Extract properties safely
        (setq layer (cdr (assoc 8 entData)))
        (setq color (cdr (assoc 62 entData)))
        (setq linetype (cdr (assoc 6 entData)))

        ;; Handle missing values (default values for ss)
        (if (null layer) (setq layer "UnknownLayer"))
        (if (null color) (setq color 256))  ;; 256 means "ByLayer" in AutoCAD
        (if (null linetype) (setq linetype "ByLayer"))

        ;; Check if properties match ss1
        (if (and (eq layer layer1)
                 (eq color color1)
                 (eq linetype linetype1))
          (progn
            ;; Get line length and add to total length
            (setq length (get-line-length ent))
            (setq totalLength (+ totalLength length))
          )
        )

        (setq i (1+ i))
      )

      ;; Print the total length of matching lines
      (princ
        (strcat "\nLayer: " layer1 ", "
                "Color: " (itoa color1) ", "
                "Linetype: " linetype1 ", "
                "Total Length: " (rtos totalLength 2 2) "\n"
        )
      )
    )
    (princ "No lines found in the drawing.\n")
  )
  (princ)
)