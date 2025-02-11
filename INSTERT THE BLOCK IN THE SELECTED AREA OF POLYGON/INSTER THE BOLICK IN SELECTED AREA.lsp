(setvar 'cmdecho 0)
(setvar 'cmdecho 1)
(vl-load-com)

(defun SS ; = Sprinkler Spacing
  (blkname / *error* ssia doc svnames svvals polyPoints borderDistance minPoint maxPoint)

  ;; Error handling function
  (defun *error* (errmsg)
    (if (not (wcmatch errmsg "Function cancelled,quit / exit abort,console break"))
      (princ (strcat "\nError: " errmsg))
    )
    (mapcar 'setvar svnames svvals)
    (vla-endundomark doc)
    (princ)
  )

  (defun point-in-polygon-p (pt polyPoints / inside i j xi yi xj yj)
    (setq inside nil
          i 0
          j (1- (length polyPoints)))
    (while (< i (length polyPoints))
      (setq xi (car (nth i polyPoints))
            yi (cadr (nth i polyPoints))
            xj (car (nth j polyPoints))
            yj (cadr (nth j polyPoints)))
      (if (and
            (or (and (> yi (cadr pt)) (<= yj (cadr pt)))
                (and (> yj (cadr pt)) (<= yi (cadr pt))))
            (< (car pt)
              (+ xi (* (/ (- xj xi) (- yj yi))
                        (- (cadr pt) yi)))))
        (setq inside (not inside))
      )
      (setq j i i (1+ i))
    )
    inside
  )

  ;; Subroutine for sprinkler insertion
  (defun ssia ( / spcX spcY startX startY xCount yCount position)
    (setq
      spcX userLongSpacing
      spcY userShortSpacing
      startX (+ (car minPoint) borderDistance)
      startY (+ (cadr minPoint) borderDistance)
      xCount 0
      yCount 0
    )

    ;; Place sprinklers based on calculated positions
    (while (< yCount (1+ (/ (- (cadr maxPoint) (cadr minPoint)) spcY)))
      (setq xCount 0)
      (while (< xCount (1+ (/ (- (car maxPoint) (car minPoint)) spcX)))
        (setq position (list (+ startX (* xCount spcX)) (+ startY (* yCount spcY)) 0))
        ;; Place sprinkler if within polygon
        (if (point-in-polygon-p position polyPoints)
          (entmake
            (list
              (cons 0 "INSERT")  ; Entity type: Block Reference
              (cons 2 blkname)   ; Block name
              (cons 10 position) ; Insert point
              (cons 41 1.0)      ; X scale factor
              (cons 42 1.0)      ; Y scale factor
              (cons 43 1.0)      ; Z scale factor
              (cons 50 0.0)      ; Rotation angle
            )
          )
        )
        (setq xCount (1+ xCount))
      )
      (setq yCount (1+ yCount))
    )
  )

  ;; Function to collect points by user selection
  (defun collect-points-by-selection (/ point points)
    (setq points nil)
    (while (setq point (getpoint "\nSpecify a point of the polygon (Enter to finish): "))
      (setq points (append points (list point)))
    )
    points
  )

  ;; Start an undo mark for the operation
  (vla-startundomark (setq doc (vla-get-activedocument (vlax-get-acad-object))))
  
  ;; Store current system variable settings
  (setq svnames '(cmdecho ucsfollow osmode blipmode)
        svvals (mapcar 'getvar svnames))
  (mapcar 'setvar svnames '(0 0))

  ;; Get user input for sprinkler spacing
  (initget 1)
  (setq userLongSpacing (getdist "\nEnter spacing between sprinklers in the long direction: "))
  (initget 1)
  (setq userShortSpacing (getdist "\nEnter spacing between sprinklers in the short direction: "))

  ;; Calculate border distance as half of the user-defined spacings
  (setq borderDistance (/ (+ userLongSpacing userShortSpacing) 4))

  ;; Collect polygon points by user selection
  (setq polyPoints (collect-points-by-selection))

  ;; Check if points were selected and proceed
  (if polyPoints
    (progn
      ;; Calculate bounding box (min and max points)
      (setq minPoint (apply 'mapcar (cons 'min polyPoints)))
      (setq maxPoint (apply 'mapcar (cons 'max polyPoints)))

      ;; Call subroutine to place sprinklers
      (ssia)
    )
    (prompt "\nNo points selected.")
  )

  ;; Restore system variable settings
  (mapcar 'setvar svnames svvals)
  (vla-endundomark doc)
  (princ)
)

(defun C:SS2P3 ()
  (progn
    ;; Proceed with selecting the block and running SS if the server name is "L-11"
    (setq blk (car (entsel "\nSelect a block reference: ")))
    (setq blkName (cdr (assoc 2 (entget blk))))
    (SS blkName)
  )
)
(princ)
