#lang racket
(provide interp)
(require "ast.rkt")
(require "interp-prim.rkt")
(require "env.rkt")

;; type Value =
;; | Integer
;; | Boolean
;; | Character
;; | Eof
;; | Void

;; type Answer = Value | 'err

;; type Env = (Listof (List Id Value))

(define (err? x) (eq? x 'err))
;; ClosedExpr -> Answer
(define (interp e)
  (with-handlers ([err? identity])
    (interp-e e '())))
;; Expr Env -> Value { raises 'err }
(define (interp-e e r) ;; where r closes e
  (match e
    [(Var x) (lookup r x)]
    [(Lit d) d]
    [(Eof)   eof]
    [(Prim0 p)
     (interp-prim0 p)]
    [(Prim1 p e)
     (interp-prim1 p (interp-e e r))]
    [(Prim2 p e1 e2)
     (interp-prim2 p
                   (interp-e e1 r)
                   (interp-e e2 r))]
    [(If e1 e2 e3)
     (if (interp-e e1 r)
         (interp-e e2 r)
         (interp-e e3 r))]
    [(Begin e1 e2)
     (begin (interp-e e1 r)
            (interp-e e2 r))]
    [(Cond eqs eas el) ;todo
      (let loop ((cs eqs) (es eas))
        (if (null? cs)
            (interp-e el r)
            (if (interp-e (car cs) r)
            (interp-e (car es) r)
            (loop (cdr cs) (cdr es)))))]
    [(Case e ds es el) ;; TODO
     (let ([v (interp-e e r)])
      (let loop ([dss ds] [ess es])
        (cond
          [(null? dss) (interp-e el r)]
          [(member v (car dss)) (interp-e (car ess) r)]
          [else (loop (cdr dss) (cdr ess))])))
     ]
    [(Let xs es body)
     ;; TODO: this works for special case of single binding
     ;; TODO: revise to work for any number of bindings
     (interp-let xs es body r)]
    [(Let* xs es body)
     ;; TODO: this works for special case of single binding
     ;; TODO: revise work for any number of bindings
     (interp-let* xs es body r)]
    [(Let (list x) (list e1) e2)
     ;; TODO: this works for special case of single binding
     ;; TODO: revise to work for any number of bindings
     (interp-let (list x) (list e1) e2 r)]
    [(Let* (list x) (list e1) e2)
     ;; TODO: this works for special case of single binding
     ;; TODO: revise work for any number of bindings
     (interp-let* (list x) (list e1) e2 r)]))

(define (interp-let xs es body r)
  (unless (= (length xs) (length es)) (raise 'err))
  (define vals (map (lambda (e) (interp-e e r)) es))
  (define (extend-par r* xs* vs*)
    (if (null? xs*)
      r*
      (ext (extend-par r* (cdr xs*) (cdr vs*))
        (car xs*) (car vs*))))
  (define r+ (extend-par r xs vals))
  (interp-e body r+))

(define (interp-let* xs es body r)
  (unless (= (length xs) (length es)) (raise 'err))
  (define r+
    (let loop ([xs xs] [es es] [r* r])
      (if (null? xs)
        r*
        (let* ([x (car xs)]
                [e (car es)]
                [v (interp-e e r*)])
          (loop (cdr xs) (cdr es) (ext r* x v))))))
   (interp-e body r+))