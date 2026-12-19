(defun c:len ()
  (setq ss (ssget "X" '((0 . "LINE"))))
  (if ss
      (progn
        ;; Prompt user for the file name
        (setq filename (getstring "\nEnter the name of the file (with .csv extension): "))
        ;; Construct the full file path
        (setq filepath (strcat "C:\\Users\\Kishan\\Desktop\\lisp task\\" filename))
        (setq total-lines (sslength ss))
        (setq i 0)
        (setq fid (open filepath "w"))
        (while (< i total-lines)
          (setq ent (ssname ss i))
          (setq e (vlax-ename->vla-object ent))
          (if (vlax-property-available-p e 'length)
              (progn
                (setq length (vla-get-length e))
                (setq line-number (1+ i))
                ;; Write the line number and length to the CSV file
                (write-line (strcat "line " (rtos line-number) "," (rtos length)) fid)
              )
          )
          (setq i (1+ i))
        )
        (close fid)
      )
      (princ "\nNo lines found.")
  )
  (princ)
)
