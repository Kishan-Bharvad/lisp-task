(defun c:testdiaoption (/ oldosmode oldaunits lst1 dia pt1 start pt2 pt3 fact fact2 
                        d12 dif_scl fact12 lin1 ang1 obj offset1L off1 offset1R off2 
                        pt2old lin2 ang2 d23 fact23 offset2L offset2R blockName
                       )
  (setvar 'orthomode 1)
  (setq oldosmode (getvar 'osmode)) ;snap
  (setq oldaunits (getvar 'aunits))
  (setvar 'aunits 0) ;degrees

  ;; Prompt user for pipe size directly
  (setq dia (/ (getreal "\nEnter pipe diameter (e.g., 50 for 50mm): ") 2.0))

  ;; Calculate factors
  (setq fact (/ dia 50.0))
  (setq fact2 (* fact 102))
  (setq start 0)

  ;; Prompt user to select starting point
  (if 
    (and 
      (setq pt1 (getpoint "\nStarting point of pipe: "))
      (setq pt2 (getpoint pt1 "\nPick second point: "))
    )
    (progn 
      (while (setq pt3 (getpoint pt2 "\nPick next point: ")) 
        (setvar 'osmode 0)
        (cond 
          ;; First segment logic
          ((= start 0)
           (setq d12 (distance pt1 pt2))
           (setq dif_scl (- d12 fact2))
           (setq fact12 (/ dif_scl d12))
           (setvar 'clayer "0")
           (command "_line" pt1 pt2 "")
           (setq lin1 (entlast))
           (command "_scale" lin1 "" pt1 fact12)
           (setq ang1 (angtos (angle pt1 pt2)))
           (setq obj (vlax-ename->vla-object lin1))
           (vla-offset obj dia)
           (setq offset1L (entlast))
           (setq off1 (vlax-ename->vla-object lin1))
           (vla-offset obj (- 0.0 dia))
           (setq offset1R (entlast))
           (setq off2 (vlax-ename->vla-object lin1))
           (vla-put-linetype (vlax-ename->vla-object lin1) "Center")
           (vla-put-linetypescale (vlax-ename->vla-object lin1) 10)
          )
          ;; Next segments logic
          ((= start 1)
           (setq pt1 pt2old)
           (setq lin1 lin2)
           (setq d12 (distance (vlax-curve-getstartPoint lin1) 
                               (vlax-curve-getendPoint lin1)
                     )
           )
           (setq dif_scl (- d12 fact2))
           (setq fact12 (/ dif_scl d12))
           (command "_scale" lin1 "" (vlax-curve-getstartPoint lin1) fact12)
           (setq offset1L offset2L)
           (command "_scale" 
                    offset1L
                    ""
                    (vlax-curve-getstartPoint offset1L)
                    fact12
           )
           (setq offset1R offset2R)
           (command "_scale" 
                    offset1R
                    ""
                    (vlax-curve-getstartPoint offset1R)
                    fact12
           )
           (setq ang1 (angtos (angle pt1 pt2)))
          )
        ) ;cond

        ;; Prompt for block at each iteration
        (setq blockName (getstring T "\nEnter block name to insert: "))

        ;; Insert block logic
        (setq d23 (distance pt2 pt3))
        (setq dif_scl (- d23 fact2))
        (setq fact23 (/ dif_scl d23))
        (setvar 'clayer "0")
        (command "_line" pt2 pt3 "")
        (setq lin2 (entlast))
        (command "_scale" lin2 "" pt3 fact23)
        (setq obj (vlax-ename->vla-object lin2))
        (vla-offset obj dia)
        (setq offset2L (entlast))
        (setq off1 (vlax-ename->vla-object lin2))
        (vla-offset obj (- 0.0 dia))
        (setq offset2R (entlast))
        (setq off2 (vlax-ename->vla-object lin2))
        (vla-put-linetype (vlax-ename->vla-object lin2) "Center")
        (vla-put-linetypescale (vlax-ename->vla-object lin2) 10)

        ;; Determine block angle
        (cond 
          ((= ang1 "0")
           (cond 
             ((< (cadr pt2) (cadr pt3)) (setq ang2 "90"))
             ((> (cadr pt2) (cadr pt3)) (setq ang2 "180"))
           )
          )
          ((= ang1 "180")
           (cond 
             ((< (cadr pt2) (cadr pt3)) (setq ang2 "0"))
             ((> (cadr pt2) (cadr pt3)) (setq ang2 "270"))
           )
          )
          ((= ang1 "90")
           (cond 
             ((< (car pt2) (car pt3)) (setq ang2 "270"))
             ((> (car pt2) (car pt3)) (setq ang2 "180"))
           )
          )
          ((= ang1 "270")
           (cond 
             ((< (car pt2) (car pt3)) (setq ang2 "0"))
             ((> (car pt2) (car pt3)) (setq ang2 "90"))
           )
          )
        ) ;cond

        ;; Insert block with new angle
        (setvar 'clayer "01-FITTINGS")
        (command "-insert" 
                 blockName
                 pt2
                 (/ dia 50.0)
                 (/ dia 50.0)
                 ang2
        )

        ;; Prepare for next iteration
        (setq pt2old pt2)
        (setq pt2 pt3)
        (setq start 1)
      ) ;while
    ) ;progn
  ) ;if

  ;; Restore system variables
  (setvar 'aunits oldaunits)
  (setvar 'osmode oldosmode)
  (princ)
)

























(defun c:testdia (/ oldosmode oldaunits lst1 dia pt1 start pt2 pt3 fact fact2 d12 
                  dif_scl fact12 lin1 ang1 obj offset1L off1 offset1R off2 pt2old lin2 
                  ang2 d23 fact23 offset2L offset2R
                 ) 
  (setvar 'orthomode 1)
  (setq oldosmode (getvar 'osmode)) ;snap
  (setq oldaunits (getvar 'aunits))
  (setvar 'aunits 0) ;degrees

  ;; Prompt user for pipe size directly
  (setq dia (/ (getreal "\nEnter pipe diameter (e.g., 50 for 50mm): ") 2.0))

  ;; Calculate factors
  (setq fact (/ dia 50.0))
  (setq fact2 (* fact 102))
  (setq start 0)

  (if 
    (and 
      (setq pt1 (getpoint "\nStarting point of pipe: "))
      (setq pt2 (getpoint pt1 "\nPick second point: "))
    )
    (progn 
      (while (setq pt3 (getpoint pt2 "\nPick next point: ")) 
        (setvar 'osmode 0)
        (cond 
          ((= start 0)
           (setq d12 (distance pt1 pt2))
           (setq dif_scl (- d12 fact2))
           (setq fact12 (/ dif_scl d12))
           (setvar 'clayer "0")
           (command "_line" pt1 pt2 "")
           (setq lin1 (entlast))
           (command "_scale" lin1 "" pt1 fact12)
           (setq ang1 (angtos (angle pt1 pt2)))
           (setq obj (vlax-ename->vla-object lin1))
           (vla-offset obj dia)
           (setq offset1L (entlast))
           (setq off1 (vlax-ename->vla-object lin1))
           (vla-offset obj (- 0.0 dia))
           (setq offset1R (entlast))
           (setq off2 (vlax-ename->vla-object lin1))
           (vla-put-linetype (vlax-ename->vla-object lin1) "Center")
           (vla-put-linetypescale (vlax-ename->vla-object lin1) 10)
          )
          ((= start 1)
           (setq pt1 pt2old)
           (setq lin1 lin2)
           (setq d12 (distance (vlax-curve-getstartPoint lin1) 
                               (vlax-curve-getendPoint lin1)
                     )
           )
           (setq dif_scl (- d12 fact2))
           (setq fact12 (/ dif_scl d12))
           (command "_scale" lin1 "" (vlax-curve-getstartPoint lin1) fact12)
           (setq offset1L offset2L)
           (command "_scale" 
                    offset1L
                    ""
                    (vlax-curve-getstartPoint offset1L)
                    fact12
           )
           (setq offset1R offset2R)
           (command "_scale" 
                    offset1R
                    ""
                    (vlax-curve-getstartPoint offset1R)
                    fact12
           )
           (setq ang1 (angtos (angle pt1 pt2)))
          )
        ) ;cond
        (setq d23 (distance pt2 pt3))
        (setq dif_scl (- d23 fact2))
        (setq fact23 (/ dif_scl d23))
        (setvar 'clayer "0")
        (command "_line" pt2 pt3 "")
        (setq lin2 (entlast))
        (command "_scale" lin2 "" pt3 fact23)
        (setq obj (vlax-ename->vla-object lin2))
        (vla-offset obj dia)
        (setq offset2L (entlast))
        (setq off1 (vlax-ename->vla-object lin2))
        (vla-offset obj (- 0.0 dia))
        (setq offset2R (entlast))
        (setq off2 (vlax-ename->vla-object lin2))
        (vla-put-linetype (vlax-ename->vla-object lin2) "Center")
        (vla-put-linetypescale (vlax-ename->vla-object lin2) 10)
        (cond 
          ((= ang1 "0")
           (cond 
             ((< (cadr pt2) (cadr pt3))
              (setq ang2 "0")
             )
             ((> (cadr pt2) (cadr pt3))
              (setq ang2 "180")
             )
           ) ;cond
          )
          ((= ang1 "180")
           (cond 
             ((< (cadr pt2) (cadr pt3))
              (setq ang2 "0")
             )
             ((> (cadr pt2) (cadr pt3))
              (setq ang2 "270")
             )
           ) ;cond
          )
          ((= ang1 "90")
           (cond 
             ((< (car pt2) (car pt3))
              (setq ang2 "270")
             )
             ((> (car pt2) (car pt3))
              (setq ang2 "180")
             )
           ) ;cond
          )
          ((= ang1 "270")
           (cond 
             ((< (car pt2) (car pt3))
              (setq ang2 "0")
             )
             ((> (car pt2) (car pt3))
              (setq ang2 "90")
             )
           ) ;cond
          )
        ) ;cond
        (setvar 'clayer "01-FITTINGS")
        (command "-insert" 
                 "CHWP+ELBOW-40mm-90°-ELBOW"
                 pt2
                 (/ dia 50.0)
                 (/ dia 50.0)
                 ang2
        )
        (setq pt2old pt2)
        (setq pt2 pt3)
        (setq start 1)
        (setvar 'aunits oldaunits)
        (setvar 'osmode oldosmode)
      ) ;while
    ) ;progn
  ) ;if
)



















(defun c:testdiaoptionortho (/ oldosmode oldaunits lst1 dia pt1 start pt2 pt3 fact 
                             fact2 d12 dif_scl fact12 lin1 ang1 obj offset1L off1 
                             offset1R off2 pt2old lin2 ang2 d23 fact23 offset2L 
                             offset2R blockName
                            ) 
  (setvar 'orthomode 0)
  (setq oldosmode (getvar 'osmode)) ;snap
  (setq oldaunits (getvar 'aunits))
  (setvar 'aunits 0) ;degrees

  ;; Prompt user for pipe size directly
  (setq dia (/ (getreal "\nEnter pipe diameter (e.g., 50 for 50mm): ") 2.0))

  ;; Calculate factors
  (setq fact (/ dia 50.0))
  (setq fact2 (* fact 102))
  (setq start 0)

  ;; Prompt user to select starting point
  (if 
    (and 
      (setq pt1 (getpoint "\nStarting point of pipe: "))
      (setq pt2 (getpoint pt1 "\nPick second point: "))
    )
    (progn 
      (while (setq pt3 (getpoint pt2 "\nPick next point: ")) 
        (setvar 'osmode 0)
        (cond 
          ;; First segment logic
          ((= start 0)
           (setq d12 (distance pt1 pt2))
           (setq dif_scl (- d12 fact2))
           (setq fact12 (/ dif_scl d12))
           (setvar 'clayer "0")
           (command "_line" pt1 pt2 "")
           (setq lin1 (entlast))
           (command "_scale" lin1 "" pt1 fact12)
           (setq ang1 (angtos (angle pt1 pt2)))
           (setq obj (vlax-ename->vla-object lin1))
           (vla-offset obj dia)
           (setq offset1L (entlast))
           (setq off1 (vlax-ename->vla-object lin1))
           (vla-offset obj (- 0.0 dia))
           (setq offset1R (entlast))
           (setq off2 (vlax-ename->vla-object lin1))
           (vla-put-linetype (vlax-ename->vla-object lin1) "Center")
           (vla-put-linetypescale (vlax-ename->vla-object lin1) 10)
          )
          ;; Next segments logic
          ((= start 1)
           (setq pt1 pt2old)
           (setq lin1 lin2)
           (setq d12 (distance (vlax-curve-getstartPoint lin1) 
                               (vlax-curve-getendPoint lin1)
                     )
           )
           (setq dif_scl (- d12 fact2))
           (setq fact12 (/ dif_scl d12))
           (command "_scale" lin1 "" (vlax-curve-getstartPoint lin1) fact12)
           (setq offset1L offset2L)
           (command "_scale" 
                    offset1L
                    ""
                    (vlax-curve-getstartPoint offset1L)
                    fact12
           )
           (setq offset1R offset2R)
           (command "_scale" 
                    offset1R
                    ""
                    (vlax-curve-getstartPoint offset1R)
                    fact12
           )
           (setq ang1 (angtos (angle pt1 pt2)))
          )
        ) ;cond

        ;; Prompt for block at each iteration
        (setq blockName (getstring T "\nEnter block name to insert: "))

        ;; Insert block logic
        (setq d23 (distance pt2 pt3))
        (setq dif_scl (- d23 fact2))
        (setq fact23 (/ dif_scl d23))
        (setvar 'clayer "0")
        (command "_line" pt2 pt3 "")
        (setq lin2 (entlast))
        (command "_scale" lin2 "" pt3 fact23)
        (setq obj (vlax-ename->vla-object lin2))
        (vla-offset obj dia)
        (setq offset2L (entlast))
        (setq off1 (vlax-ename->vla-object lin2))
        (vla-offset obj (- 0.0 dia))
        (setq offset2R (entlast))
        (setq off2 (vlax-ename->vla-object lin2))
        (vla-put-linetype (vlax-ename->vla-object lin2) "Center")
        (vla-put-linetypescale (vlax-ename->vla-object lin2) 10)

        ;; Insert block logic after angle calculation

        ;; Determine block angle
        (cond
          ;; Default horizontal angle
          ((= ang1 "0")
          (cond
            ((< (cadr pt2) (cadr pt3)) 
              (setq ang2 "90")) ; Vertical line
            ((> (cadr pt2) (cadr pt3)) 
              (setq ang2 "180")) ; Reverse horizontal line
          )
          )
          
          ;; Handle vertical line case (angle = 180)
          ((= ang1 "180")
          (cond
            ((< (cadr pt2) (cadr pt3)) 
              (setq ang2 "0")) ; Horizontal line
            ((> (cadr pt2) (cadr pt3)) 
              (setq ang2 "270")) ; Reverse vertical line
          )
          )

          ;; Handle vertical case (angle = 90)
          ((= ang1 "90")
          (cond
            ((< (car pt2) (car pt3)) 
              (setq ang2 "270")) ; Reverse horizontal line
            ((> (car pt2) (car pt3)) 
              (setq ang2 "180")) ; Horizontal line
          )
          )
          
          ;; Handle reverse vertical (angle = 270)
          ((= ang1 "270")
          (cond
            ((< (car pt2) (car pt3)) 
              (setq ang2 "0")) ; Horizontal line
            ((> (car pt2) (car pt3)) 
              (setq ang2 "90")) ; Vertical line
          )
          )
          
          ;; Fixed angle conditions
          ((or (= blockName "45 D") (= blockName "jointBlock30"))
          (if (= blockName "45 D")
            (setq ang2 "45") ; Fix angle at 45 degrees
            (setq ang2 "30") ; Fix angle at 30 degrees
          )
          )
        )

        ;; Insert block with new angle
        (setvar 'clayer "01-FITTINGS")
        (command "-insert" 
                blockName
                pt2
                (/ dia 50.0)
                (/ dia 50.0)
                ang2
        )


        ; ;; Determine block angle
        ; (cond 
        ;   ((= ang1 "0")
        ;    (cond 
        ;      ((< (cadr pt2) (cadr pt3)) (setq ang2 "90"))
        ;      ((> (cadr pt2) (cadr pt3)) (setq ang2 "180"))
        ;    )
        ;   )
        ;   ((= ang1 "180")
        ;    (cond 
        ;      ((< (cadr pt2) (cadr pt3)) (setq ang2 "0"))
        ;      ((> (cadr pt2) (cadr pt3)) (setq ang2 "270"))
        ;    )
        ;   )
        ;   ((= ang1 "90")
        ;    (cond 
        ;      ((< (car pt2) (car pt3)) (setq ang2 "270"))
        ;      ((> (car pt2) (car pt3)) (setq ang2 "180"))
        ;    )
        ;   )
        ;   ((= ang1 "270")
        ;    (cond 
        ;      ((< (car pt2) (car pt3)) (setq ang2 "0"))
        ;      ((> (car pt2) (car pt3)) (setq ang2 "90"))
        ;    )
        ;   )
        ; ) ;cond

        ; ;; Insert block with new angle
        ; (setvar 'clayer "01-FITTINGS")
        ; (command "-insert" 
        ;          blockName
        ;          pt2
        ;          (/ dia 50.0)
        ;          (/ dia 50.0)
        ;          ang2
        ; )

        ;; Prepare for next iteration
        (setq pt2old pt2)
        (setq pt2 pt3)
        (setq start 1)
      ) ;while
    ) ;progn
  ) ;if

  ;; Restore system variables
  (setvar 'aunits oldaunits)
  (setvar 'osmode oldosmode)
  (princ)
)
