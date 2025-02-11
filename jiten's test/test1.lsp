(defun c:getc ()
  (setq ssb (ssget)) ; Get the selected set
  (if ssb ; Check if selection set is valid
    (progn
      (setq blk (ssname ssb 0)) ; Get the first selected object
      (setq blkobj (vlax-ename->vla-object blk)) ; Get the VLA object
      (vla-getboundingbox blkobj 'MinPt 'MaxPt) ; Get the bounding box
      (setq pt1 (vlax-safearray->list MinPt)) ; Convert MinPt to a list
      (setq pt1 (list (car pt1) (cadr pt1))) ; Ensure pt1 is a 2D point
      (setq pt2 (vlax-safearray->list MaxPt)) ; Convert MaxPt to a list
      (setq pt2 (list (car pt2) (cadr pt2))) ; Ensure pt2 is a 2D point
      (setq midpt (list (/ (+ (car pt1) (car pt2)) 2) (/ (+ (cadr pt1) (cadr pt2)) 2))) ; Calculate midpoint
      (princ midpt) ; Print the midpoint
    )
    (princ "\nNo objects selected.") ; Handle case where no selection is made
  )
  (princ) ; Clean exit
)


(defun c:getc1 () 
  (setq ssb (ssget)) ; Get the selected set
  (princ "ssb : ")(princ ssb)(princ "\n")
  (if ssb ; Check if selection set is valid
    (progn
      (setq blk (ssname ssb 0)) ; Get the first selected object
      (princ "blk : ")(princ blk)(princ "\n")
      (setq blkobj (vlax-ename->vla-object blk)) ; Get the VLA object
      (princ "blkobj : ")(princ blkobj)(princ "\n")
      (vla-getboundingbox blkobj 'MinPt 'MaxPt) ; Get the bounding box
      (setq pt1 (vlax-safearray->list MinPt)) ; Convert MinPt to a list
      (princ "pt1 : ")(princ pt1)(princ "\n")
      (setq pt1 (list (car pt1) (cadr pt1))) ; Ensure pt1 is a 2D point
      (princ "pt11 : ")(princ pt1)(princ "\n")
      (setq pt2 (vlax-safearray->list MaxPt)) ; Convert MaxPt to a list
      (princ "pt2 : ")(princ pt2)(princ "\n")
      (setq pt2 (list (car pt2) (cadr pt2))) ; Ensure pt2 is a 2D point
      (princ "pt22 : ")(princ pt2)(princ "\n")
      (setq midpt (list (/ (+ (car pt1) (car pt2)) 2) (/ (+ (cadr pt1) (cadr pt2)) 2))) ; Calculate midpoint

      ;; Draw a red circle at the midpoint
      (entmake
        (list
          (cons 0 "CIRCLE") ; Entity type
          (cons 8 "0") ; Layer name
          (cons 10 midpt) ; Center point
          (cons 40 5.0) ; Radius (adjust as needed)
          (cons 62 1) ; Color (1 = red)
        )
      )

      (princ (strcat "\nMidpoint: " (rtos (car midpt) 2 2) ", " (rtos (cadr midpt) 2 2))) ; Print the midpoint
    )
    (princ "\nNo objects selected.") ; Handle case where no selection is made
  )
  (princ) ; Clean exit
)


(defun c:getc11 () 
  (setq ssb (ssget '((0 . "INSERT")))) ; Get the selected blocks
  (princ "Selection set: ")(princ ssb)(princ "\n")
  (if ssb ; Check if selection set is valid
    (progn
      (setq i 0)
      ;; Loop through the selection set
      (while (< i (sslength ssb))
        (setq blk (ssname ssb i)) ; Get each selected block
        (princ "Block entity: ")(princ blk)(princ "\n")
        (setq blkobj (vlax-ename->vla-object blk)) ; Get the VLA object
        (princ "Block object: ")(princ blkobj)(princ "\n")

        ;; Check the block name
        (setq blkname (vla-get-effectivename blkobj)) ; Get the block's name
        (princ (strcat "\nProcessing block: " blkname))

        ;; Get the bounding box of the block
        (vla-getboundingbox blkobj 'MinPt 'MaxPt)
        (setq pt1 (vlax-safearray->list MinPt)) ; Convert MinPt to a list
        (princ "Bounding box min point: ")(princ pt1)(princ "\n")
        (setq pt2 (vlax-safearray->list MaxPt)) ; Convert MaxPt to a list
        (princ "Bounding box max point: ")(princ pt2)(princ "\n")

        ;; Calculate the midpoint
        (setq midpt (list (/ (+ (car pt1) (car pt2)) 2) (/ (+ (cadr pt1) (cadr pt2)) 2)))
        (princ "Midpoint: ")(princ midpt)(princ "\n")

        ;; Draw a red circle at the midpoint
        (entmake
          (list
            (cons 0 "CIRCLE") ; Entity type
            (cons 8 "0") ; Layer name
            (cons 10 midpt) ; Center point
            (cons 40 300.0) ; Radius (adjust as needed)
            (cons 62 1) ; Color (1 = red)
          )
        )

        ;; Increment the loop counter
        (setq i (1+ i))
      )
      (princ "\nAll selected blocks processed.")
    )
    (princ "\nNo blocks selected.") ; Handle case where no selection is made
  )
  (princ) ; Clean exit
)


;; (defun c:getc12 () 

;;   (setq ssb (ssget '((0 . "INSERT")))) ; Get the selected blocks
;;   (princ "Selection set: ")(princ ssb)(princ "\n")
;;   (if ssb ; Check if selection set is valid
;;     (progn
;;       (setq i 0)
;;       ;; Loop through the selection set
;;       (while (< i (sslength ssb))
;;         (setq blk (ssname ssb i)) ; Get each selected block
;;         (princ "Block entity: ")(princ blk)(princ "\n")
;;         (setq blkobj (vlax-ename->vla-object blk)) ; Get the VLA object
;;         (princ "Block object: ")(princ blkobj)(princ "\n")

;;         ;; Print the entity list of the block
;;         (princ "\nEntity list of the block:\n")
;;         (princ (entget blk))
;;         (princ "\n")

;;         ;; Check the block name
;;         (setq blkname (vla-get-effectivename blkobj)) ; Get the block's name
;;         (princ (strcat "\nProcessing block: " blkname))

;;         ;; Get the bounding box of the block
;;         (vla-getboundingbox blkobj 'MinPt 'MaxPt)
;;         (setq pt1 (vlax-safearray->list MinPt)) ; Convert MinPt to a list
;;         (princ "Bounding box min point: ")(princ pt1)(princ "\n")
;;         (setq pt2 (vlax-safearray->list MaxPt)) ; Convert MaxPt to a list
;;         (princ "Bounding box max point: ")(princ pt2)(princ "\n")

;;         ;; Calculate the midpoint
;;         (setq midpt (list (/ (+ (car pt1) (car pt2)) 2) (/ (+ (cadr pt1) (cadr pt2)) 2)))
;;         (princ "Midpoint: ")(princ midpt)(princ "\n")

;;         ;; Draw a red circle at the midpoint
;;         (entmake
;;           (list
;;             (cons 0 "CIRCLE") ; Entity type
;;             (cons 8 "0") ; Layer name
;;             (cons 10 midpt) ; Center point
;;             (cons 40 300.0) ; Radius (adjust as needed)
;;             (cons 62 1) ; Color (1 = red)
;;           )
;;         )

;;         ;; Increment the loop counter
;;         (setq i (1+ i))
;;       )
;;       (princ "\nAll selected blocks processed.")
;;     )
;;     (princ "\nNo blocks selected.") ; Handle case where no selection is made
;;   )
;;   (princ) ; Clean exit
;; )


(defun c:getc12 () 
  ;; Proceed with selecting the block and running SS if the server name is "L-11"
  (setq blk (car (entsel "\nSelect a block reference: ")))
  (setq blkName (cdr (assoc 2 (entget blk))))
  (princ (strcat "\nBlock: " blkname "\n"))

  (setq ssb (ssget '((0 . "INSERT")))) ; Get the selected blocks
  (if ssb ; Check if selection set is valid
    (progn
      ;; Loop through the selection set
      (setq i 0)
      (while (< i (sslength ssb))
        (setq blk (ssname ssb i)) ; Get each selected block
        (setq blkobj (vlax-ename->vla-object blk)) ; Get the VLA object

        ;; Check if the block name matches the target name
        (if (= (vla-get-effectivename blkobj) blkname)
          (progn
            ;; Get the bounding box of the block
            (vla-getboundingbox blkobj 'MinPt 'MaxPt)
            (setq pt1 (vlax-safearray->list MinPt)) ; Convert MinPt to a list
            (setq pt2 (vlax-safearray->list MaxPt)) ; Convert MaxPt to a list

            ;; Calculate the midpoint
            (setq midpt (list (/ (+ (car pt1) (car pt2)) 2) (/ (+ (cadr pt1) (cadr pt2)) 2)))

            ;; Draw a red circle at the midpoint
            (entmake
              (list
                (cons 0 "CIRCLE") ; Entity type
                (cons 8 "0") ; Layer name
                (cons 10 midpt) ; Center point
                (cons 40 300.0) ; Radius (adjust as needed)
                (cons 62 1) ; Color (1 = red)
              )
            )
            
          )
        )
        ;; Increment the loop counter
        (setq i (1+ i))
      )
      (princ "\nAll matching blocks processed.")
    )
    (princ "\nNo blocks selected.") ; Handle case where no selection is made
  )
  (princ) ; Clean exit
)


(defun c:getc123 ()
  ;; Select the first block
  (setq blk (car (entsel "\nSelect a block reference: ")))
  (setq blk2 (car (entsel "\nSelect a block reference to add after the circle: ")))

  
  ;; Process the first block selection
  (if blk
    (progn
      (setq blkname (cdr (assoc 2 (entget blk))))
      ;; (princ (strcat "\nFirst Block: " blkname "\n"))

      ;; Get all blocks in the drawing
      (setq ssb (ssget '((0 . "INSERT"))))
      (if ssb
        (progn
          ;; Loop through the selection set
          (setq i 0)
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

                ;; Draw a red circle at the midpoint
                (entmake
                  (list
                    (cons 0 "CIRCLE")
                    (cons 8 "0")
                    (cons 10 midpt)
                    (cons 40 300.0)
                    (cons 62 1)
                  )
                )

                ;; Insert the second block at the midpoint using entmake
                (entmake
                  (list
                    (cons 0 "INSERT")           ; Entity type
                    (cons 2 blkname_2)         ; Block name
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
          (princ "\nAll matching blocks processed.")
        )
        (princ "\nNo blocks selected.")
      )
    )
    (princ "\nNo first block selected.")
  )
  (princ) ; Clean exit
)
