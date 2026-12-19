(defun c:title_block ()
  ; Input
  (setq width (getint "Enter width of rectangle: "))
  (setq height (getint "Enter height of rectangle: "))
  (setq pt1 (getpoint "Pick lower left corner of rectangle: "))

  ; Processing
  (setq pt2 (polar pt1 0 width))
  (setq pt3 (polar pt2 (/ pi 2) height))
  (setq pt4 (polar pt3 pi width))

  ; Draw outer rectangle
  (command "line" pt1 pt2 pt3 pt4 pt1 "")

  ; Calculate inner rectangle1 points
  (setq inner_width2 (- width 2)) ; Adjust for inner rectangle
  (setq inner_width (/ (* inner_width2 80) 100)) ; Adjust for inner rectangle
  (setq inner_height (- height 2)) ; Adjust for inner rectangle
  (setq pt5 (polar pt1 (/ pi 4) 1)) ; Move slightly inside from pt1
  (setq pt6 (polar pt5 0 inner_width))
  (setq pt7 (polar pt6 (/ pi 2) inner_height))
  (setq pt8 (polar pt7 pi inner_width))

  ; Calculate inner rectangle2 points
  (setq inner_width1 (/ (* inner_width2 20) 100)) ; Adjust for inner rectangle
  (setq pt9 (polar pt2 (/ (* 3 pi) 4) 1)) ; Move slightly inside from pt2
  (setq pt10 (polar pt9 pi inner_width1))
  (setq pt11 (polar pt10 (/ pi 2) inner_height))
  (setq pt12 (polar pt11 0 inner_width1))
  (setq pt13 (polar pt11 (angtof "305") 2)) ; Calculate position for text inside rectangle 2
  (setq pt14 (polar pt13 (/ (* 3 pi) 2) 2))
  (setq pt15 (polar pt14 (/ (* 3 pi) 2) 2))
  (setq pt16 (polar pt15 (/ (* 3 pi) 2) 2))

  ; Draw inner rectangles
  (command "line" pt5 pt6 pt7 pt8 pt5 "") ; Rectangle 1
  (command "line" pt9 pt10 pt11 pt12 pt9 "") ; Rectangle 2

  ; Prompt for name
  (setq user_name1 (getstring "\nDrawnign Name: "))

  (setq user_name (strcat "Drawnign Name: "user_name1"\n"))

  ; Print name inside rectangle 2 using text entity
  (setq text-entity (entmake (list (cons 0 "TEXT")
                                        (cons 10 pt13)
                                        (cons 1 user_name)
                                        (cons 62 2) ; Set color to red
                                        (cons 7 "Arial") ; Set text style
                                        (cons 40 1) ; Set text height
                                        )
                                   )
              )

  (setq cdate_val (rtos (getvar "CDATE") 2 6))

  ; Break up the string into its separate parts
  (setq YYYY (substr cdate_val 1 4)
        M    (substr cdate_val 5 2)
        D    (substr cdate_val 7 2)
        HH   (substr cdate_val 10 2)
        MM   (substr cdate_val 12 2)
        SS   (substr cdate_val 14 2)
  )

  ; Print the date and time using princ
  (setq date_time_string (strcat "Date: " D "/" M "/" YYYY "\n"
                               ;; "Time: " HH ":" MM ":" SS "\n"
                             )
  )

(setq text-entity1 (entmake (list (cons 0 "TEXT")
                                        (cons 10 pt14)
                                        (cons 1 date_time_string)
                                        (cons 62 3) ; Set color to red
                                        (cons 7 "Arial") ; Set text style
                                        (cons 40 1) ; Set text height
                                        )
                                   )
             )

; Prompt for drawing number
  (setq dn1 (getstring "\nDrawnign Number: "))

  (setq dn (strcat "Drawnign Number: "dn1"\n"))

  ; Print name inside rectangle 2 using text entity
  (setq text-entity (entmake (list (cons 0 "TEXT")
                                        (cons 10 pt15)
                                        (cons 1 dn)
                                        (cons 62 6) ; Set color to red
                                        (cons 7 "Arial") ; Set text style
                                        (cons 40 1) ; Set text height
                                        )
                                   )
             )


; Prompt for drawing created by
  (setq dc1 (getstring "\nDrawnign created by: "))

  (setq dc (strcat "Drawnign created by: "dc1"\n"))

  ; Print name inside rectangle 2 using text entity
  (setq text-entity (entmake (list (cons 0 "TEXT")
                                        (cons 10 pt16)
                                        (cons 1 dc)
                                        (cons 62 5) ; Set color to red
                                        (cons 7 "Arial") ; Set text style
                                        (cons 40 1) ; Set text height
                                        )
                                   )
             )
)