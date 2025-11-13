#lang racket
(require "ast.rkt")
(provide bound? compute-cenv)

;; type CEnv = [Listof [Maybe Id]]

;; CEnv Id -> Boolean
(define (bound? c x)
  (and (memq x c) #t))

;; Expr -> CEnv
;; Given expression has a single free occurrence of the variable x.
;; Produce the compile-time environment for that expression position.
(define (compute-cenv e)
  (define (compute-cenv-e e env)
    (match e
      [(Var 'x) (and (not (bound? env 'x)) env)]
      [(Var _) #f]
      [(Eof) #f]
      [(Lit _) #f]
      [(Prim0 _) #f]
      [(Prim1 _ e) (compute-cenv-e e env)]
      [(Prim2 _ e1 e2) (or (compute-cenv-e e1 env) (compute-cenv-e e2 (cons #f env)))]
      [(If e1 e2 e3) (or (compute-cenv-e e1 env) (compute-cenv-e e2 env) (compute-cenv-e e3 env))]
      [(Begin e1 e2) (or (compute-cenv-e e1 env) (compute-cenv-e e2 env))] 
      [(Let x e1 e2) (or (compute-cenv-e e1 env) (compute-cenv-e e2 (cons x env)))])
   )
  (or (compute-cenv-e e '()) '()))

(module+ test
  (require rackunit)
  (require "parse.rkt")
  (check-equal? (compute-cenv (parse 'x)) '())
  (check-equal? (compute-cenv (parse '(let ((y 5)) x))) '(y))
)
