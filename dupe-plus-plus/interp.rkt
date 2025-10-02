#lang racket
(provide interp)
(require "ast.rkt")
(require "interp-prim.rkt")

;; type Value =
;; | Integer
;; | Boolean
;; Expr -> Value
(define (interp e)
  (match e
    [(Lit d) d]
    [(Prim1 p e)
     (interp-prim1 p (interp e))]
    [(If e1 e2 e3)
     (if (interp e1)
         (interp e2)
         (interp e3))]
    [(Cond eqs eas el) ;todo
      (let loop ((cs eqs) (es eas))
        (if (null? cs)
            (interp el)
            (if (interp (car cs))
            (interp (car es))
            (loop (cdr cs) (cdr es)))))]
    [(Case e ds es el) ;; TODO
     (let ([v (interp e)])
      (let loop ([dss ds] [ess es])
        (cond
          [(null? dss) (interp el)]
          [(member v (car dss)) (interp (car ess))]
          [else (loop (cdr dss) (cdr ess))])))
     ]))