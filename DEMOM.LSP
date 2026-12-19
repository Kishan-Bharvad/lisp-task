(defun C:LAYOFFDEL (/ lay lname)
  (while (setq lay (tblnext "layer" (not lay)))
    (if
      (and
        (not (wcmatch (setq lname (cdr (assoc 2 lay))) "kishan"))
        (minusp (cdr (assoc 62 lay)))
      )
      (command "_.laydel" "_name" lname "" "_yes")
    )
  )
  (princ)
); defun
