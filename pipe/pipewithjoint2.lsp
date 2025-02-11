(defun c:PIPE (/ osm oldaunits pipesize dia pt1 pt2 pt3 start lin1 lin2 offset1L 
               offset1R offset2L offset2R
              ) 
  ;; Error handler
  (defun *error* (msg) 
    (if (= 'int (type osm)) (setvar 'osmode osm))
    (if (not (wcmatch (strcase msg t) "*break,*cancel*,*exit*")) 
      (princ (strcat "\nError: " msg))
    )
    (princ)
  )

  ;; Save original settings
  (setq osm       (getvar 'osmode)
        olr       (getvar 'clayer)
        oldaunits (getvar 'aunits)
  )
  (setvar 'orthomode 1) ;; Enable ortho mode
  (setvar 'aunits 0) ;; Set angle units to degrees

  ;; Load "Center" linetype if not already loaded
  (if (not (tblsearch "LTYPE" "Center")) 
    (command "-linetype" "load" "Center" "")
  )

  ;; Get the pipe size from the user
  (if 
    (or (not (setq tmp (getenv "GPIPESIZE"))) 
        (not (setq tmp (distof tmp 2)))
    )
    (setenv "GPIPESIZE" (rtos (setq tmp 25) 2 2))
  )
  (initget 4)
  (if 
    (setq pipesize (getreal 
                     (strcat "\nSpecify the pipe size <" (rtos tmp 2 2) ">: ")
                   )
    )
    (setenv "GPIPESIZE" (rtos pipesize 2 2))
    (setq pipesize tmp)
  )
  (setq dia   (/ pipesize 2.0)
        start 0
  )

  ;; Main loop to draw pipe segments
  (if 
    (and 
      (setq pt1 (getpoint "\nStarting point of pipe: "))
      (setq pt2 (getpoint pt1 "\nPick second point: "))
    )
    (progn 
      (while (setq pt3 (getpoint pt2 "\nPick next point: ")) 
        (setvar 'osmode 0)
        (setvar "CMDECHO" 0)
        (cond 
          ((= start 0)
           ;; Draw the first segment of the pipe
           (command "_line" pt1 pt2 "")
           (setq lin1 (entlast))
           (setq ang1 (angtos (angle pt1 pt2)))
           (setq offset1L (vla-offset (vlax-ename->vla-object lin1) dia))
           (setq offset1R (vla-offset (vlax-ename->vla-object lin1) (- 0.0 dia)))
           (vla-put-linetype (vlax-ename->vla-object lin1) "Center")
           (vla-put-linetypescale (vlax-ename->vla-object lin1) 10)
           (setq start 1)
          )
          ((= start 1)
           ;; Update variables for subsequent segments
           (setq pt1      pt2old
                 lin1     lin2
                 offset1L offset2L
                 offset1R offset2R
           )
           (setq ang1 (angtos (angle pt1 pt2)))
          )
        )

        ;; Draw the next segment of the pipe
        (command "_line" pt2 pt3 "")
        (setq lin2 (entlast))
        (setq obj (vlax-ename->vla-object lin2))
        (setq offset2L (vla-offset obj dia))
        (setq offset2R (vla-offset obj (- 0.0 dia)))
        (vla-put-linetype obj "Center")
        (vla-put-linetypescale obj 10)

        ;; Insert fitting based on pipe size
        (setvar 'clayer "01-FITTINGS")
        (cond 
          ((< pipesize 50)
           (command "-insert" 
                    "CHWP+ELBOW-40mm-90°-ELBOW"
                    pt2
                    (/ dia 50.0)
                    (/ dia 50.0)
                    "0"
           )
          )
          ((>= pipesize 50)
           (command "-insert" 
                    "CHWP+ELBOW-40mm-90°-ELBOW"
                    pt2
                    (/ dia 50.0)
                    (/ dia 50.0)
                    "0"
           )
          )
        )

        ;; Prepare for next segment
        (setq pt2old pt2) ;; Store the current pt2 as pt2old
        (setq pt2 pt3)
      )
    )
  )

  ;; Restore settings
  (setvar 'aunits oldaunits)
  (setvar 'osmode osm)
  (princ "\nDraw 2D CHWP Pipe. Type \"PIPE\" to start.")
  (princ)
)



















(defun c:PIPE (/ osm oldaunits pipesize dia pt1 pt2 pt3 start lin1 lin2 offset1L 
               offset1R offset2L offset2R
              ) 
  (defun rtd (angle) 
    (* angle 180.0 (/ 1.0 pi))
  )

  ;; Error handler
  (defun *error* (msg) 
    (if (= 'int (type osm)) (setvar 'osmode osm))
    (if (not (wcmatch (strcase msg t) "*break,*cancel*,*exit*")) 
      (princ (strcat "\nError: " msg))
    )
    (princ)
  )

  ;; Save original settings
  (setq osm       (getvar 'osmode)
        olr       (getvar 'clayer)
        oldaunits (getvar 'aunits)
  )
  (setvar 'orthomode 1) ;; Enable ortho mode
  (setvar 'aunits 0) ;; Set angle units to degrees

  ;; Load "Center" linetype if not already loaded
  (if (not (tblsearch "LTYPE" "Center")) 
    (command "-linetype" "load" "Center" "")
  )

  ;; Get the pipe size from the user
  (if 
    (or (not (setq tmp (getenv "GPIPESIZE"))) 
        (not (setq tmp (distof tmp 2)))
    )
    (setenv "GPIPESIZE" (rtos (setq tmp 25) 2 2))
  )
  (initget 4)
  (if 
    (setq pipesize (getreal 
                     (strcat "\nSpecify the pipe size <" (rtos tmp 2 2) ">: ")
                   )
    )
    (setenv "GPIPESIZE" (rtos pipesize 2 2))
    (setq pipesize tmp)
  )
  (setq dia   (/ pipesize 2.0)
        start 0
  )

  ;; Main loop to draw pipe segments
  (if 
    (and 
      (setq pt1 (getpoint "\nStarting point of pipe: "))
      (setq pt2 (getpoint pt1 "\nPick second point: "))
    )
    (progn 
      (while (setq pt3 (getpoint pt2 "\nPick next point: ")) 
        (setvar 'osmode 0)
        (setvar "CMDECHO" 0)
        (cond 
          ((= start 0)
           ;; Draw the first segment of the pipe
           (command "_line" pt1 pt2 "")
           (setq lin1 (entlast))
           (setq ang1 (angtos (angle pt1 pt2)))
           (setq offset1L (vla-offset (vlax-ename->vla-object lin1) dia))
           (setq offset1R (vla-offset (vlax-ename->vla-object lin1) (- 0.0 dia)))
           (vla-put-linetype (vlax-ename->vla-object lin1) "Center")
           (vla-put-linetypescale (vlax-ename->vla-object lin1) 10)
           (setq start 1)
          )
          ((= start 1)
           ;; Update variables for subsequent segments
           (setq pt1      pt2old
                 lin1     lin2
                 offset1L offset2L
                 offset1R offset2R
           )
           (setq ang1 (angtos (angle pt1 pt2)))
          )
        )

        ;; Draw the next segment of the pipe
        (command "_line" pt2 pt3 "")
        (setq lin2 (entlast))
        (setq obj (vlax-ename->vla-object lin2))
        (setq offset2L (vla-offset obj dia))
        (setq offset2R (vla-offset obj (- 0.0 dia)))
        (vla-put-linetype obj "Center")
        (vla-put-linetypescale obj 10)
        ;; Calculate angle between segments
        (setq ang1 (angle pt1 pt2)) ;; Angle of the first segment
        (setq ang2 (angle pt2 pt3)) ;; Angle of the second segment
        (setq joint-angle (rtos (rtd (- ang2 ang1)) 2 2)) ;; Calculate joint angle (degrees)

        ;; Insert fitting based on pipe size and rotation
        (setvar 'clayer "01-FITTINGS")
        (cond 
          ((< pipesize 50)
           (command "-insert" 
                    "CHWP+ELBOW-40mm-90°-ELBOW"
                    pt2
                    (/ dia 50.0)
                    (/ dia 50.0)
                    joint-angle
           )
          )
          ((>= pipesize 50)
           (command "-insert" 
                    "CHWP+ELBOW-40mm-90°-ELBOW"
                    pt2
                    (/ dia 50.0)
                    (/ dia 50.0)
                    joint-angle
           )
          )
        )


        ; ;; Insert fitting based on pipe size
        ; (setvar 'clayer "01-FITTINGS")
        ; (cond
        ;   ((< pipesize 50)
        ;    (command "-insert"
        ;             "CHWP+ELBOW-40mm-90°-ELBOW"
        ;             pt2
        ;             (/ dia 50.0)
        ;             (/ dia 50.0)
        ;             "0"
        ;    )
        ;   )
        ;   ((>= pipesize 50)
        ;    (command "-insert"
        ;             "CHWP+ELBOW-40mm-90°-ELBOW"
        ;             pt2
        ;             (/ dia 50.0)
        ;             (/ dia 50.0)
        ;             "0"
        ;    )
        ;   )
        ; )

        ;; Prepare for next segment
        (setq pt2old pt2) ;; Store the current pt2 as pt2old
        (setq pt2 pt3)
      )
    )
  )

  ;; Restore settings
  (setvar 'aunits oldaunits)
  (setvar 'osmode osm)
  (princ "\nDraw 2D CHWP Pipe. Type \"PIPE\" to start.")
  (princ)
)


















(defun c:PIPE (/ osm oldaunits pipesize dia pt1 pt2 pt3 start lin1 lin2 offset1L 
               offset1R offset2L offset2R
              ) 
  (defun rtd (angle) 
    (* angle 180.0 (/ 1.0 pi))
  )

  ;; Error handler
  (defun *error* (msg) 
    (if (= 'int (type osm)) (setvar 'osmode osm))
    (if (not (wcmatch (strcase msg t) "*break,*cancel*,*exit*")) 
      (princ (strcat "\nError: " msg))
    )
    (princ)
  )

  ;; Save original settings
  (setq osm       (getvar 'osmode)
        olr       (getvar 'clayer)
        oldaunits (getvar 'aunits)
  )
  (setvar 'orthomode 1) ;; Enable ortho mode
  (setvar 'aunits 0) ;; Set angle units to degrees

  ;; Load "Center" linetype if not already loaded
  (if (not (tblsearch "LTYPE" "Center")) 
    (command "-linetype" "load" "Center" "")
  )

  ;; Get the pipe size from the user
  (if 
    (or (not (setq tmp (getenv "GPIPESIZE"))) 
        (not (setq tmp (distof tmp 2)))
    )
    (setenv "GPIPESIZE" (rtos (setq tmp 25) 2 2))
  )
  (initget 4)
  (if 
    (setq pipesize (getreal 
                     (strcat "\nSpecify the pipe size <" (rtos tmp 2 2) ">: ")
                   )
    )
    (setenv "GPIPESIZE" (rtos pipesize 2 2))
    (setq pipesize tmp)
  )
  (setq dia   (/ pipesize 2.0)
        start 0
  )

  ;; Main loop to draw pipe segments
  (if 
    (and 
      (setq pt1 (getpoint "\nStarting point of pipe: "))
      (setq pt2 (getpoint pt1 "\nPick second point: "))
    )
    (progn 
      (while (setq pt3 (getpoint pt2 "\nPick next point: ")) 
        (setvar 'osmode 0)
        (setvar "CMDECHO" 0)
        (cond 
          ((= start 0)
           ;; Draw the first segment of the pipe
           (command "_line" pt1 pt2 "")
           (setq lin1 (entlast))
           (setq ang1 (angtos (angle pt1 pt2)))
           (setq offset1L (vla-offset (vlax-ename->vla-object lin1) dia))
           (setq offset1R (vla-offset (vlax-ename->vla-object lin1) (- 0.0 dia)))
           (vla-put-linetype (vlax-ename->vla-object lin1) "Center")
           (vla-put-linetypescale (vlax-ename->vla-object lin1) 10)
           (setq start 1)
          )
          ((= start 1)
           ;; Update variables for subsequent segments
           (setq pt1      pt2old
                 lin1     lin2
                 offset1L offset2L
                 offset1R offset2R
           )
           (setq ang1 (angtos (angle pt1 pt2)))
          )
        )

        ;; Draw the next segment of the pipe
        (command "_line" pt2 pt3 "")
        (setq lin2 (entlast))
        (setq obj (vlax-ename->vla-object lin2))
        (setq offset2L (vla-offset obj dia))
        (setq offset2R (vla-offset obj (- 0.0 dia)))
        (vla-put-linetype obj "Center")
        (vla-put-linetypescale obj 10)
        ;; Calculate angle between segments
        (setq ang1 (angle pt1 pt2)) ;; Angle of the first segment
        (setq ang2 (angle pt2 pt3)) ;; Angle of the second segment
        ; (setq joint-angle (rtd (- ang2 ang1))) ;; Calculate joint angle in degrees
        (setq joint-angle (* -1 (rtd (- ang2 ang1))))

        ;; Insert fitting based on pipe size and rotation
        (setvar 'clayer "01-FITTINGS")
        (cond 
          ((< pipesize 50)
           (command "-insert" 
                    "CHWP+ELBOW-40mm-90°-ELBOW"
                    pt2
                    (/ dia 50.0)
                    (/ dia 50.0)
                    joint-angle
           )
          )
          ((>= pipesize 50)
           (command "-insert" 
                    "CHWP+ELBOW-40mm-90°-ELBOW"
                    pt2
                    (/ dia 50.0)
                    (/ dia 50.0)
                    joint-angle
           )
          )
        )


        ; ;; Insert fitting based on pipe size
        ; (setvar 'clayer "01-FITTINGS")
        ; (cond
        ;   ((< pipesize 50)
        ;    (command "-insert"
        ;             "CHWP+ELBOW-40mm-90°-ELBOW"
        ;             pt2
        ;             (/ dia 50.0)
        ;             (/ dia 50.0)
        ;             "0"
        ;    )
        ;   )
        ;   ((>= pipesize 50)
        ;    (command "-insert"
        ;             "CHWP+ELBOW-40mm-90°-ELBOW"
        ;             pt2
        ;             (/ dia 50.0)
        ;             (/ dia 50.0)
        ;             "0"
        ;    )
        ;   )
        ; )

        ;; Prepare for next segment
        (setq pt2old pt2) ;; Store the current pt2 as pt2old
        (setq pt2 pt3)
      )
    )
  )

  ;; Restore settings
  (setvar 'aunits oldaunits)
  (setvar 'osmode osm)
  (princ "\nDraw 2D CHWP Pipe. Type \"PIPE\" to start.")
  (princ)
)















(defun c:PIPE (/ osm oldaunits pipesize dia pt1 pt2 pt3 start lin1 lin2 offset1L 
               offset1R offset2L offset2R ang1 ang2 joint-angle
              ) 
  ;; ... [rest of your existing code] ...

  ;; Main loop to draw pipe segments
  (if 
    (and 
      (setq pt1 (getpoint "\nStarting point of pipe: "))
      (setq pt2 (getpoint pt1 "\nPick second point: "))
    )
    (progn 
      (while (setq pt3 (getpoint pt2 "\nPick next point: ")) 
        (setvar 'osmode 0)
        (setvar "CMDECHO" 0)

        ;; Draw the first segment of the pipe
        (if (= start 0) 
          (progn 
            (command "_line" pt1 pt2 "")
            (setq lin1 (entlast))
            (vla-put-linetype (vlax-ename->vla-object lin1) "Center")
            (vla-put-linetypescale (vlax-ename->vla-object lin1) 10)
            (setq start 1)
          )
        )

        ;; Draw the next segment of the pipe
        (command "_line" pt2 pt3 "")
        (setq lin2 (entlast))
        (setq obj (vlax-ename->vla-object lin2))

        ;; Calculate angles between segments
        (setq ang1 (angle pt1 pt2)) ;; Angle of the first segment
        (setq ang2 (angle pt2 pt3)) ;; Angle of the second segment
        ;; Calculate joint angle difference in degrees
        (setq joint-angle (* -1 (rtd (- ang2 ang1)))) ;; Negate for proper rotation

        ;; Insert fitting based on pipe size and rotation
        (setvar 'clayer "01-FITTINGS")
        ;; Use a single command for all sizes as they seem to be identical in your example
        (command "-insert" 
                 "CHWP+ELBOW-40mm-90°-ELBOW"
                 pt2
                 (/ dia 50.0)
                 (/ dia 50.0)
                 joint-angle
        )

        ;; Prepare for next segment
        (setq pt1 pt2) ;; Update start point for next iteration
        (setq pt2 pt3) ;; Move to next point
      )
    )
  )

  ;; Restore settings
  (setvar 'aunits oldaunits)
  (setvar 'osmode osm)
  (princ "\nDraw 2D CHWP Pipe. Type \"PIPE\" to start.")
  (princ)
)






(defun c:PIPE (/ osm oldaunits pipesize dia pt1 pt2 pt3 start lin1 lin2 offset1L 
               offset1R offset2L offset2R
              ) 
  ;; Convert radians to degrees
  (defun rtd (angle) 
    (* angle 180.0 (/ 1.0 pi))
  )

  ;; Error handler
  (defun *error* (msg) 
    (if (= 'int (type osm)) (setvar 'osmode osm))
    (if (not (wcmatch (strcase msg t) "*break,*cancel*,*exit*")) 
      (princ (strcat "\nError: " msg))
    )
    (princ)
  )

  ;; Save original settings
  (setq osm       (getvar 'osmode)
        olr       (getvar 'clayer)
        oldaunits (getvar 'aunits)
  )
  (setvar 'orthomode 1) ;; Enable ortho mode
  (setvar 'aunits 0) ;; Set angle units to degrees

  ;; Load "Center" linetype if not already loaded
  (if (not (tblsearch "LTYPE" "Center")) 
    (command "-linetype" "load" "Center" "")
  )

  ;; Get the pipe size from the user
  (if 
    (or (not (setq tmp (getenv "GPIPESIZE"))) 
        (not (setq tmp (distof tmp 2)))
    )
    (setenv "GPIPESIZE" (rtos (setq tmp 25) 2 2))
  )
  (initget 4)
  (if 
    (setq pipesize (getreal 
                     (strcat "\nSpecify the pipe size <" (rtos tmp 2 2) ">: ")
                   )
    )
    (setenv "GPIPESIZE" (rtos pipesize 2 2))
    (setq pipesize tmp)
  )
  (setq dia   (/ pipesize 2.0)
        start 0
  )

  ;; Main loop to draw pipe segments
  (if 
    (and 
      (setq pt1 (getpoint "\nStarting point of pipe: "))
      (setq pt2 (getpoint pt1 "\nPick second point: "))
    )
    (progn 
      (while (setq pt3 (getpoint pt2 "\nPick next point: ")) 
        (setvar 'osmode 0)
        (setvar "CMDECHO" 0)
        (cond 
          ((= start 0)
           ;; Draw the first segment of the pipe
           (command "_line" pt1 pt2 "")
           (setq lin1 (entlast))
           (setq start 1)
          )
          ((= start 1)
           ;; Update variables for subsequent segments
           (setq pt1 pt2)
          )
        )

        ;; Draw the next segment of the pipe
        (command "_line" pt2 pt3 "")
        (setq lin2 (entlast))

        ;; Calculate angle between segments
        (setq ang1 (angle pt1 pt2)) ;; Angle of the first segment
        (setq ang2 (angle pt2 pt3)) ;; Angle of the second segment
        (setq joint-angle (rtd (- ang2 ang1))) ;; Calculate joint angle (degrees)

        ;; Insert fitting based on joint angle and pipe size
        (setvar 'clayer "01-FITTINGS")
        (if (and (<= joint-angle 180) (> joint-angle 0))
          (command "-insert" 
                   "CHWP+ELBOW-40mm-90°-ELBOW"
                   pt2
                   (/ dia 50.0)
                   (/ dia 50.0)
                   (rtos joint-angle 2 2)
          )
        )

        ;; Prepare for next segment
        (setq pt2 pt3)
      )
    )
  )

  ;; Restore settings
  (setvar 'aunits oldaunits)
  (setvar 'osmode osm)
  (princ "\nDraw 2D CHWP Pipe. Type \"PIPE\" to start.")
  (princ)
)
