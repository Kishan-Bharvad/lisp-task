(defun c:PlaceLightsRepeat (/ ss ent pt1 pt2 len vec norm bulbOrTube radius dist height width repeatTask)
  (setq repeatTask t)  ; Set the repeat flag to true initially
  (while repeatTask  ; Continue looping until repeatTask is false
    (progn
      ;; Prompt user to select multiple lines
      (setq ss (ssget '((0 . "LINE"))))
      ;; Check if the selection set is valid
      (if ss
        (progn
          ;; Get the user input for bulb or tubelight
          (setq bulbOrTube (getstring "\nEnter 'bulb' for circles or 'tubelight' for rectangles (or type 'exit' to quit): "))
          ;; If user enters 'exit', set repeatTask to false to exit loop
          (if (equal bulbOrTube "exit")
            (setq repeatTask nil)
            ;; If not exiting, proceed with placing lights
            (progn
              (setq radius 3)
              (setq dist 20)
              (setq height 2)
              (setq width 10)
              ;; Iterate over each selected line
              (repeat (sslength ss)
                (setq ent (ssname ss 0))
                (setq ss (ssdel ent ss))  ;; Remove the current entity from the selection set
                ;; Get the start and end points of the line
                (setq pt1 (cdr (assoc 10 (entget ent))))
                (setq pt2 (cdr (assoc 11 (entget ent))))
                ;; Calculate the length and direction vector of the line
                (setq len (distance pt1 pt2))
                (setq vec (mapcar '- pt2 pt1))
                ;; Normalize the direction vector
                (setq norm (mapcar '(lambda (x) (/ x len)) vec))
                ;; Initialize the counter
                (setq i 0)
                ;; Loop to place circles or rectangles along the line
                (while (<= (* i dist) len)
                  ;; Calculate the current point along the line
                  (setq pt (mapcar '+ pt1 (mapcar '(lambda (x) (* x (* i dist))) norm)))
                  (cond
                    ;; Place circles if user chose 'bulb'
                    ((equal bulbOrTube "bulb")
                     (command "_CIRCLE" pt radius))
                    ;; Place rectangles if user chose 'tubelight'
                    ((equal bulbOrTube "tubelight")
                     (command "_RECTANG" (mapcar '- pt (list (/ width 2) (/ height 2)))
                                       (mapcar '+ pt (list (/ width 2) (/ height 2))))))
                  ;; Increment the counter
                  (setq i (1+ i))
                )
              )
            )
          )
        )
        ;; No lines selected, exit loop
        (setq repeatTask nil)
      )
    )
  )
  (princ)
)