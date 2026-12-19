
(defun c:extract-block-info-loop ()
  (setq acad (vlax-get-acad-object))
  (setq doc (vla-get-ActiveDocument acad))
  (setq break-loop nil) ; Initialize the break-loop flag
  
  (while (not break-loop) ; Start the while loop
    (setq block (car (entsel "\nSelect a block (or type 'break' to exit): "))) ; Use entsel to select a block
    (cond
      ((= block "break") ; Check if the user typed 'break'
       (setq break-loop t)) ; Set the flag to exit the loop
      (block ; If a block is selected
       (setq block-data (entget block)) ; Get the entity data of the selected block
       (setq block-name (cdr (assoc 2 block-data))) ; Extract the block name from the entity data
       (setq block-position (cdr (assoc 10 block-data))) ; Extract the position of the block
       (setq x (cadr block-position))
       (setq sum (+ x 1))  
       (setq block-position (subst sum x block-position))
       ; Create the text entity with the block name at the block position
       (setq text-entity (entmake (list (cons 0 "TEXT")
                                        (cons 10 block-position)
                                        (cons 1 block-name)
                                        (cons 62 1) ; Set color to red
                                        (cons 7 "Arial") ; Set text style
                                        (cons 40 100) ; Set text height
                                        )
                                   )
             )
       (vla-Regen doc)
       (princ (strcat "Block Name: " block-name "\n"))
       (princ (strcat "Block Position: " (vl-princ-to-string block-position) "\n"))
       (princ "Block name text entity created at the block position.")
       )
      (t ; If no block is selected
       (princ "\nNo block selected.")
       )
      )
    )
  (princ "\nExiting the loop.")
  )