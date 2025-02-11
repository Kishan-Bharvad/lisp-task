;; Lisp program to count all blocks in the current AutoCAD drawing and list their names
(defun c:CountBlocks()
  (vl-load-com)
  (setq doc (vla-get-ActiveDocument (vlax-get-acad-object)))
  (setq blocks (vla-get-Blocks doc))
  
  (setq block-names '())  ;; List to store block names
  (setq count 0)          ;; Initialize block count

  ;; Iterate through each block in the blocks collection
  (vlax-for blk blocks
    (if (= (vla-get-IsXref blk) :vlax-false)  ;; Exclude Xref blocks
      (progn
        (setq count (1+ count))
        (setq block-names (cons (vla-get-Name blk) block-names))
      )
    )
  )

  ;; Display the count and block names
  (princ (strcat "\nTotal number of blocks: " (itoa count)))
  (princ "\nBlock Names:")
  (foreach name (reverse block-names)  ;; Reverse the list to display in proper order
    (princ (strcat "\n" name))
  )

  ;; Ensure the program exits gracefully
  (princ)
)

;; End of the program
