;; (setq count:version "1-5")

;; (defun c:count
;;     (
;;         /
;;         all
;;         col
;;         ins
;;         lst
;;         row
;;         sel
;;         tab
;;         tg1 tg2 tg3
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
;;                  (vlax-get-property (count:acdoc) (if (= 1 (getvar 'cvport)) 'paperspace 'modelspace))
;;                  (vlax-3D-point (trans ins 1 0))
;;                  (+ (length lst) 2)
;;                  3
;;                  500
;;                  2000))

;;     (vla-put-stylename tab (getvar 'ctablestyle))
;;     (vla-settext tab 0 0 "Block Data")
;;     (vla-settext tab 1 0 "Block Name")
;;     (vla-settext tab 1 1 "Count")

;;     (setq row 2)
;;     (foreach itm lst
;;         (vla-settext tab row 0 (car itm))
;;         (vla-settext tab row 1 (itoa (cdr itm)))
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

;; (princ)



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


(defun c:count
    (
        /
        all
        col
        ins
        lst
        row
        sel
        tab
        tg1 tg2 tg3
    )
    (setq tg1 "1" tg2 "1" tg3 "1")

    (setq all (ssget "_X" '((0 . "INSERT"))))

    (if (null all)
        (progn
            (princ "No blocks found in the active drawing.")
            (exit)
        )
    )

    (princ "\nSelect blocks to count <all>: ")
    (setq sel (ssget))
    (if (null sel)
        (setq sel all)
    )

    (princ "\nSpecify point for table: ")
    (setq ins (getpoint))
    (if (not ins)
        (progn
            (princ "\nInsertion point not specified. Program aborted.")
            (exit)
        )
    )

    (repeat (setq row (sslength sel))
        (setq lst (count:assoc++ (cdr (assoc 2 (entget (ssname sel (setq row (1- row)))))) lst))
    )

    (setq lst (vl-sort lst '(lambda (a b) (< (strcase (car a)) (strcase (car b))))))

    (setq tab (vla-addtable
                (vlax-get-property (count:acdoc) (if (= 1 (getvar 'cvport)) 'paperspace 'modelspace))
                (vlax-3D-point (trans ins 1 0))
                (+ (length lst) 2)
                3
                500
                2000))

    (vla-put-stylename tab (getvar 'ctablestyle))
    (vla-settext tab 0 0 "Block Data")
    (vla-settext tab 1 0 "Block Name")
    (vla-settext tab 1 1 "Count")

    (setq row 2)
    (foreach itm lst
        (count:setblocktablerecord tab row 0 (car itm)) ;; Set block table record for block name
        (vla-settext tab row 1 (itoa (cdr itm))) ;; Set count as plain text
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

(princ)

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
