#lang racket
(provide compile
         compile-e)

(require "ast.rkt")
(require "compile-ops.rkt")
(require "types.rkt")
(require a86/ast a86/registers)

;; Expr -> Asm
(define (compile e)
  (prog (Global 'entry)
        (Label 'entry)
        (compile-e e)
        (Ret)))

;; Expr -> Asm
(define (compile-e e)
  (match e
    [(Lit d) (compile-value d)]
    [(Prim1 p e) (compile-prim1 p e)]
    [(If e1 e2 e3)
     (compile-if e1 e2 e3)]
    [(Cond eqs eas el)
      (let ((lend (gensym 'cond_end)))
       (seq
        (let loop ((cs eqs) (es eas))
          (if (null? cs)
          (compile-e el)
          (let ((lnext (gensym 'cond_next)))
              (seq (compile-e (car cs))
                    (Cmp rax (value->bits #f))
                    (Je lnext)
                    (compile-e (car es))
                    (Jmp lend)
                    (Label lnext)
                    (loop (cdr cs) (cdr es))))))
        (Label lend))) ;; TODO
      ]
    [(Case e ds es el) ;; TODO
      (let* ( [lend (gensym 'case_end)]
              [ldef (gensym 'case_default)]
              [labs (map (lambda (_) (gensym 'case_branch)) ds)])
        (seq 
          (compile-e e)
        (let loop-cases ([dss ds] [ls labs])
          (if (null? dss)
            (Jmp ldef)
            (seq
             (let loop-dats ([alts (car dss)])
              (if (null? alts)
                (seq)
                (seq (Mov r9 (value->bits (car alts)))
                      (Cmp rax r9)
                      (Je (car ls))
                      (loop-dats (cdr alts)))))
            (loop-cases (cdr dss) (cdr ls)))))
      
      (let emit-bodies ([es* es] [ls labs])
        (if (null? es*)
          (seq)
          (seq (Label (car ls))
                (compile-e (car es*))
                (Jmp lend)
                (emit-bodies (cdr es*) (cdr ls)))))
       (Label ldef)
       (compile-e el)
       (Label lend)))]))

;; Value -> Asm
(define (compile-value v)
  (seq (Mov rax (value->bits v))))

;; Op1 Expr -> Asm
(define (compile-prim1 p e)
  (seq (compile-e e)
       (compile-op1 p)))

;; Expr Expr Expr -> Asm
(define (compile-if e1 e2 e3)
  (let ((l1 (gensym 'if))
        (l2 (gensym 'if)))
    (seq (compile-e e1)
         (Cmp rax (value->bits #f))
         (Je l1)
         (compile-e e2)
         (Jmp l2)
         (Label l1)
         (compile-e e3)
         (Label l2))))

