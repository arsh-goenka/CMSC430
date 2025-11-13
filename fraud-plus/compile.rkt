#lang racket
(provide compile
         compile-e)

(require "ast.rkt")
(require "compile-ops.rkt")
(require "types.rkt")
(require a86/ast a86/registers)
;; ClosedExpr -> Asm
(define (compile e)
  (prog (Global 'entry)
        (Extern 'peek_byte)
        (Extern 'read_byte)
        (Extern 'write_byte)
        (Extern 'raise_error)
        (Label 'entry)
        ;; save callee-saved register
        (Push r15)
        (compile-e e '())
        ;; restore callee-save register
        (Pop r15)
        (Ret)
        ;; Error handler
        (Label 'err)
        pad-stack
        (Call 'raise_error)))

;; type CEnv = (Listof [Maybe Id])
;; Expr CEnv -> Asm
(define (compile-e e c)  ;; where c closes e
  (match e
    [(Lit d) (compile-datum d)]
    [(Eof) (seq (Mov rax (value->bits eof)))]
    [(Var x) (compile-variable x c)]
    [(Prim0 p) (compile-prim0 p)]
    [(Prim1 p e) (compile-prim1 p e c)]
    [(Prim2 p e1 e2) (compile-prim2 p e1 e2 c)]
    [(If e1 e2 e3)
     (compile-if e1 e2 e3 c)]
    [(Cond eqs eas el)
      (let ((lend (gensym 'cond_end)))
       (seq
        (let loop ((cs eqs) (es eas))
          (if (null? cs)
          (compile-e el c)
          (let ((lnext (gensym 'cond_next)))
              (seq (compile-e (car cs) c)
                    (Cmp rax (value->bits #f))
                    (Je lnext)
                    (compile-e (car es) c)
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
          (compile-e e c)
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
                (compile-e (car es*) c)
                (Jmp lend)
                (emit-bodies (cdr es*) (cdr ls)))))
       (Label ldef)
       (compile-e el c)
       (Label lend)))]
    [(Let xs es body)
     ;; TODO: this works for special case of single binding
     ;; TODO: revise to work for any number of bindings     
     (compile-let xs es body c)]
    [(Let* xs es body)
     ;; TODO: this works for special case of single binding
     ;; TODO: revise to work for any number of bindings
     (compile-let* xs es body c)]
    [(Let (list x) (list e1) e)
     ;; TODO: this works for special case of single binding
     ;; TODO: revise to work for any number of bindings     
     (compile-let (list x) (list e1) e c)]
    [(Let* (list x) (list e1) e)
     ;; TODO: this works for special case of single binding
     ;; TODO: revise to work for any number of bindings
     (compile-let* (list x) (list e1) e c)]
    [(Begin e1 e2)
     (compile-begin e1 e2 c)]))

;; Datum -> Asm
(define (compile-datum d)
  (seq (Mov rax (value->bits d))))

;; Id CEnv -> Asm
(define (compile-variable x c)
  (let ((i (lookup x c)))
    (seq (Mov rax (Mem i rsp)))))

;; Op0 -> Asm
(define (compile-prim0 p)
  (compile-op0 p))

;; Op1 Expr CEnv -> Asm
(define (compile-prim1 p e c)
  (seq (compile-e e c)
       (compile-op1 p)))

;; Op2 Expr Expr CEnv -> Asm
(define (compile-prim2 p e1 e2 c)
  (seq (compile-e e1 c)
       (Push rax)
       (compile-e e2 (cons #f c))
       (compile-op2 p)))
;; Expr Expr Expr CEnv -> Asm
(define (compile-if e1 e2 e3 c)
  (let ((l1 (gensym 'if))
        (l2 (gensym 'if)))
    (seq (compile-e e1 c)
         (Cmp rax (value->bits #f))
         (Je l1)
         (compile-e e2 c)
         (Jmp l2)
         (Label l1)
         (compile-e e3 c)
         (Label l2))))
;; Expr Expr CEnv -> Asm
(define (compile-begin e1 e2 c)
  (seq (compile-e e1 c)
       (compile-e e2 c)))

;; Id Expr Expr CEnv -> Asm
(define (compile-let1 x e1 e2 c)
  (seq (compile-e e1 c)
       (Push rax)
       (compile-e e2 (cons x c))
       (Add rsp 8)))

;; Id CEnv -> Integer
(define (lookup x cenv)
  (match cenv
    ['() (error "undefined variable:" x)]
    [(cons y rest)
     (match (eq? x y)
       [#t 0]
       [#f (+ 8 (lookup x rest))])]))

(define (compile-let xs es body c)
  (define push-code
    (let loop ([es es] [i 0] [acc (seq)])
      (if (null? es)
          acc
          (let ([env-i (append (make-list i #f) c)])
          (loop (cdr es) (add1 i)
                (seq acc (compile-e (car es) env-i) (Push rax)))))))
    (seq
     push-code
     (compile-e body (append (reverse xs) c))
     (Add rsp (* 8 (length xs)))))

(define (compile-let* xs es body c)
  (define-values (push-code c-final)
    (let loop ([xs xs] [es es] [c* c] [acc (seq)])
      (if (null? xs)
          (values acc c*)
          (let ([x (car xs)] [e (car es)])
            (loop (cdr xs) (cdr es)
                (cons x c*)
                (seq acc (compile-e e c*) (Push rax)))))))
  (seq
   push-code
   (compile-e body c-final)
   (Add rsp (* 8 (length xs)))))