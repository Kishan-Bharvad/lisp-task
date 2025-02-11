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

(defun c:CountLinesByProperties ()

  (setq ss1 (entget (car (entsel "\nSelect a line: "))))
  (setq layer1 (cdr (assoc 8 ss1)))
  (setq color1 (cdr (assoc 62 ss1)))
  (setq linetype1 (cdr (assoc 6 ss1)))



  (setq ss (ssget "_X" '((0 . "LINE"))))  ; Select all lines in the drawing
  (if ss
    (progn
      (setq countTable '())  ; Initialize an empty association list
      (setq i 0)
      (while (< i (sslength ss))
        (setq ent (ssname ss i))
        (setq entData (entget ent))

        ;; Extract properties safely
        (setq layer (cdr (assoc 8 entData)))
        (setq color (cdr (assoc 62 entData)))
        (setq linetype (cdr (assoc 6 entData)))

        ;; Handle missing values (default values)
        (if (null layer) (setq layer "UnknownLayer"))
        (if (null color) (setq color 256))  ;; 256 means "ByLayer" in AutoCAD
        (if (null linetype) (setq linetype "ByLayer"))

        ;; Generate unique key
        (setq key (strcat layer " | " (itoa color) " | " linetype"\n"))

        ;; Get line length
        (setq length (get-line-length ent))

        ;; Check if key already exists
        (setq found (assoc key countTable))
        (if found
          (setq countTable
            (subst 
              (list key (1+ (cadr found)) (+ (caddr found) length)) 
              found countTable))
          (setq countTable (cons (list key 1 length) countTable))
        )

        (setq i (1+ i))
      )

      ;; Print results
      (foreach entry countTable
        (setq props (split-string (car entry) "|"))
        (princ
          (strcat "Layer: " (nth 0 props) ", "
                  "Color: " (nth 1 props) ", "
                  "Linetype: " (nth 2 props) ", "
                  "Count: " (itoa (nth 1 entry)) ", "
                  "Total Length: " (rtos (nth 2 entry) 2 2) "\n"
          )
        )
      )
    )
    (princ "No lines found in the drawing.\n")
  )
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

(defun c:totalLength ()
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