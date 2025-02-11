;; (defun c:ListDWGFiles ()
;;   (setq folder "C:/Program Files/Gstarsoft/GstarCAD2023/SUPPORT") ;; Change to your folder path
;;   (setq dwgFiles (vl-directory-files folder "*.dwg" 1)) ;; Get all DWG files
  
;;   (if dwgFiles
;;     (progn
;;       (foreach file dwgFiles
;;         (princ (strcat "\n" file)) ;; Print each file name
;;       )
;;     )
;;     (princ "\nNo DWG files found.")
;;   )
;;   (princ)
;; )



(defun c:InsertBlock (/ blkName insPt)
  ;; (setq blkName "MyBlock")  ;; Change this to the name of your block
  (setq insPt (getpoint "\nSelect insertion point: "))
  (command "_.INSERT" "AEONL_DETECTOR" insPt 1 1 0)  ;; Scale X=1, Scale Y=1, Rotation=0
  ;; (if (and blkName insPt)
     (princ)
    ;; (princ "\nBlock insertion failed.") 
)


