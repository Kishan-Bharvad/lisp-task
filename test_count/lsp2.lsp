;; (defun c:count
;;     (
;;         / all col ins lst row sel tab tg1 tg2 tg3
;;     )
;;     (setq tg1 "1" tg2 "1" tg3 "1")

;;     (setq all (ssget "_X" '((0 . "INSERT"))))

;;     (if (null all)
;;         (progn
;;             (princ "No blocks found in the active drawing.")
;;             (exit)
;;         )
;;     )

;;     (princ "\nSelect blocks to count <all>: ")
;;     (setq sel (ssget))
;;     (if (null sel)
;;         (setq sel all)
;;     )

;;     (princ "\nSpecify point for table: ")
;;     (setq ins (getpoint))
;;     (if (not ins)
;;         (progn
;;             (princ "\nInsertion point not specified. Program aborted.")
;;             (exit)
;;         )
;;     )

;;     (repeat (setq row (sslength sel))
;;         (setq lst (count:assoc++ (cdr (assoc 2 (entget (ssname sel (setq row (1- row)))))) lst))
;;     )

;;     (setq lst (vl-sort lst '(lambda (a b) (< (strcase (car a)) (strcase (car b))))))

;;     (setq tab (vla-addtable
;;                 (vlax-get-property (count:acdoc) (if (= 1 (getvar 'cvport)) 'paperspace 'modelspace))
;;                 (vlax-3D-point (trans ins 1 0))
;;                 (+ (length lst) 2)
;;                 3
;;                 500
;;                 2000))

;;     (vla-put-stylename tab (getvar 'ctablestyle))
;;     (vla-settext tab 0 0 "Block Data")
;;     (vla-settext tab 1 0 "Preview")
;;     (vla-settext tab 1 1 "Name")
;;     (vla-settext tab 1 2 "Count")

;;     (setq row 2)
;;     (foreach itm lst
;;         (count:setblocktablerecord tab row 0 (car itm)) ;; Set block table record for block name
;;         (vla-settext tab row 1 (itoa (cdr itm)))       ;; Set count as plain text
;;       (setq row (1+ row))
;;     )
;;     (princ)
;; )

;; (defun count:assoc++ (key lst)
;;     (if (assoc key lst)
;;         (subst (cons key (1+ (cdr (assoc key lst)))) (assoc key lst) lst)
;;         (cons (cons key 1) lst)
;;     )
;; )

;; (defun count:acdoc nil
;;     (eval (list 'defun 'count:acdoc 'nil (vla-get-activedocument (vlax-get-acad-object))))
;;     (count:acdoc)
;; )

;; (defun count:setblocktablerecord ( obj row col blk )
;;     (eval
;;         (list 'defun 'count:setblocktablerecord '( obj row col blk )
;;             (cons
;;                 (if (vlax-method-applicable-p obj 'setblocktablerecordid32)
;;                     'vla-setblocktablerecordid32
;;                     'vla-setblocktablerecordid
;;                 )
;;                 (list
;;                     'obj 'row 'col
;;                     (list 'count:objectid (list 'vla-item (vla-get-blocks (count:acdoc)) 'blk))
;;                     ':vlax-true
;;                 )
;;             )
;;         )
;;     )
;;     (count:setblocktablerecord obj row col blk)
;; )

;; (defun count:setblockpreview ( obj row col blk )
;;     (let ((blockRef (vla-item (vla-get-blocks (count:acdoc)) blk)))
;;         (if blockRef
;;             (vla-setblocktablerecordid
;;                 obj
;;                 row
;;                 col
;;                 (vla-objectid blockRef)
;;             )
;;         )
;;     )
;; )

;; (defun count:objectid (obj)
;;     (if (vlax-property-available-p obj 'objectid)
;;         (vla-get-objectid obj)
;;         (vla-get-objectid32 obj)
;;     )
;; )

;; (princ)


(defun c:count
    (
        / all col ins lst row sel tab tg1 tg2 tg3
    )
    (setq tg1 "1" tg2 "1" tg3 "1")

    ;; Get all block references
    (setq all (ssget "_X" '((0 . "INSERT"))))

    (if (null all)
        (progn
            (princ "No blocks found in the active drawing.")
            (exit)
        )
    )

    ;; Prompt for user selection
    (princ "\nSelect blocks to count <all>: ")
    (setq sel (ssget))
    (if (null sel)
        (setq sel all)
    )

    ;; Prompt for table insertion point
    (princ "\nSpecify point for table: ")
    (setq ins (getpoint))
    (if (not ins)
        (progn
            (princ "\nInsertion point not specified. Program aborted.")
            (exit)
        )
    )

    ;; Count the blocks and prepare the data
    (repeat (setq row (sslength sel))
        (setq lst (count:assoc++ (cdr (assoc 2 (entget (ssname sel (setq row (1- row)))))) lst))
    )

    ;; Sort the block data by name
    (setq lst (vl-sort lst '(lambda (a b) (< (strcase (car a)) (strcase (car b))))))

    ;; Create the table
    (setq tab (vla-addtable
                (vlax-get-property (count:acdoc) (if (= 1 (getvar 'cvport)) 'paperspace 'modelspace))
                (vlax-3D-point (trans ins 1 0))
                (+ (length lst) 2)
                3
                500
                5000))

    ;; Set table style and headers
    (vla-put-stylename tab (getvar 'ctablestyle))
    (vla-settext tab 0 0 "Block Data")
    (vla-settext tab 1 0 "Preview")
    (vla-settext tab 1 1 "Name")
    (vla-settext tab 1 2 "Count")

    ;; Populate the table rows
    (setq row 2)
    (foreach itm lst
        (count:setblocktablerecord tab row 0 (car itm)) ;; Set preview in the "Preview" column
        (vla-settext tab row 1 (car itm))              ;; Set block name in the "Name" column
        (vla-settext tab row 2 (itoa (cdr itm)))       ;; Set count in the "Count" column
        (setq row (1+ row))
    )
    (princ)
)

(defun count:assoc++ (key lst)
    (if (assoc key lst)
        (subst (cons key (1+ (cdr (assoc key lst)))) (assoc key lst) lst)
        (cons (cons key 1) lst)
    )
)

(defun count:acdoc nil
    (eval (list 'defun 'count:acdoc 'nil (vla-get-activedocument (vlax-get-acad-object))))
    (count:acdoc)
)

(defun count:setblocktablerecord ( obj row col blk )
    (eval
        (list 'defun 'count:setblocktablerecord '( obj row col blk )
            (cons
                (if (vlax-method-applicable-p obj 'setblocktablerecordid32)
                    'vla-setblocktablerecordid32
                    'vla-setblocktablerecordid
                )
                (list
                    'obj 'row 'col
                    (list 'count:objectid (list 'vla-item (vla-get-blocks (count:acdoc)) 'blk))
                    ':vlax-true
                )
            )
        )
    )
    (count:setblocktablerecord obj row col blk)
)

(defun count:objectid (obj)
    (if (vlax-property-available-p obj 'objectid)
        (vla-get-objectid obj)
        (vla-get-objectid32 obj)
    )
)

(princ)




;; (defun c:count
;;     (
;;         / all col ins lst row sel tab tg1 tg2 tg3
;;     )
;;     (setq tg1 "1" tg2 "1" tg3 "1")

;;     ;; Get all block references
;;     (setq all (ssget "_X" '((0 . "INSERT"))))

;;     (if (null all)
;;         (progn
;;             (princ "No blocks found in the active drawing.")
;;             (exit)
;;         )
;;     )

;;     ;; Prompt for user selection
;;     (princ "\nSelect blocks to count <all>: ")
;;     (setq sel (ssget))
;;     (if (null sel)
;;         (setq sel all)
;;     )

;;     ;; Prompt for table insertion point
;;     (princ "\nSpecify point for table: ")
;;     (setq ins (getpoint))
;;     (if (not ins)
;;         (progn
;;             (princ "\nInsertion point not specified. Program aborted.")
;;             (exit)
;;         )
;;     )

;;     ;; Count the blocks and prepare the data
;;     (repeat (setq row (sslength sel))
;;         (setq lst (count:assoc++ (cdr (assoc 2 (entget (ssname sel (setq row (1- row)))))) lst))
;;     )

;;     ;; Sort the block data by name
;;     (setq lst (vl-sort lst '(lambda (a b) (< (strcase (car a)) (strcase (car b))))))
;;     (setq hgt
;;         (vla-gettextheight
;;             (vla-item
;;                 (vla-item (vla-get-dictionaries (count:acdoc)) "acad_tablestyle")
;;                 (getvar 'ctablestyle)
;;             )
;;             acdatarow
;;         )
;;     )
;;     ;; Create the table
;;     (setq tab (vla-addtable
;;                 (vlax-get-property (count:acdoc) (if (= 1 (getvar 'cvport)) 'paperspace 'modelspace))
;;                 (vlax-3D-point (trans ins 1 0))
;;                 (+ (length lst) 2)
;;                 (+ 1 (atoi tg2) (atoi tg3))
;;                 (* 2.5 hgt)
;;                 (* hgt
;;                   (max
;;                       (apply 'max
;;                           (mapcar 'strlen
;;                               (append
;;                                   (if (= "1" "1") (list  "Preview"))
;;                                   (if (= "1" "1") (list "count"))
;;                                   (cons "Block Name") (apply 'append lst))
;;                               )
;;                           )
;;                       )
;;                       (if (= "1" tg1) (/ (strlen "Block Data") (+ 1 (atoi tg2) (atoi tg3))) 0)
;;                   )
;;               ))


;;     ;; Set table style and headers
;;     (vla-put-stylename tab (getvar 'ctablestyle))
;;     (vla-settext tab 0 0 "Block Data")
;;     (vla-settext tab 1 0 "Preview")
;;     (vla-settext tab 1 1 "Block Name")
;;     (vla-settext tab 1 2 "Count")

;;     ;; Populate the table rows
;;     (setq row 2)
;;     (foreach itm lst
;;         (count:setblocktablerecord tab row 0 (car itm)) ;; Set preview in the "Preview" column
;;         (vla-settext tab row 1 (car itm))              ;; Set block name in the "Name" column
;;         (vla-settext tab row 2 (itoa (cdr itm)))       ;; Set count in the "Count" column
;;         (setq row (1+ row))
;;     )
;;     (princ)
;; )

;; (defun count:assoc++ (key lst)
;;     (if (assoc key lst)
;;         (subst (cons key (1+ (cdr (assoc key lst)))) (assoc key lst) lst)
;;         (cons (cons key 1) lst)
;;     )
;; )

;; (defun count:acdoc nil
;;     (eval (list 'defun 'count:acdoc 'nil (vla-get-activedocument (vlax-get-acad-object))))
;;     (count:acdoc)
;; )

;; (defun count:setblocktablerecord ( obj row col blk )
;;     (eval
;;         (list 'defun 'count:setblocktablerecord '( obj row col blk )
;;             (cons
;;                 (if (vlax-method-applicable-p obj 'setblocktablerecordid32)
;;                     'vla-setblocktablerecordid32
;;                     'vla-setblocktablerecordid
;;                 )
;;                 (list
;;                     'obj 'row 'col
;;                     (list 'count:objectid (list 'vla-item (vla-get-blocks (count:acdoc)) 'blk))
;;                     ':vlax-true
;;                 )
;;             )
;;         )
;;     )
;;     (count:setblocktablerecord obj row col blk)
;; )

;; (defun count:objectid (obj)
;;     (if (vlax-property-available-p obj 'objectid)
;;         (vla-get-objectid obj)
;;         (vla-get-objectid32 obj)
;;     )
;; )

;; (princ)
