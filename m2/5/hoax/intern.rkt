#lang racket
(provide intern)

(require "ast.rkt" racket/list)

(define (collect-strings e)
  (match e
    [(Lit d) (if (string? d) (list d) '())]
    [(Eof) '()]
    [(Var _) '()]
    [(Prim0 _) '()]
    [(Prim1 _ e1) (collect-strings e1)]
    [(Prim2 _ e1 e2) (append (collect-strings e1)
                      (collect-strings e2))]
    [(Prim3 _ e1 e2 e3) (append (collect-strings e1)
                                (collect-strings e2)
                                (collect-strings e3))]
    [(If e1 e2 e3) (append (collect-strings e1)
                            (collect-strings e2)
                            (collect-strings e3))]
    [(Begin e1 e2) (append (collect-strings e1)
                           (collect-strings e2))]
    [(Let _ e1 e2) (append (collect-strings e1)
                           (collect-strings e2))]))

(define (replace-strings e mapping)
  (match e
    [(Lit d)
      (cond [(and (string? d)
                  (hash-has-key? mapping d))
              (Var (hash-ref mapping d))]
             [else e])]
     [(Eof) e]
     [(Var x) e]
     [(Prim0 p) (Prim0 p)]
     [(Prim1 p e1)
      (Prim1 p (replace-strings e1 mapping))]
     [(Prim2 p e1 e2)
      (Prim2 p (replace-strings e1 mapping)
                (replace-strings e2 mapping))]
      [(Prim3 p e1 e2 e3)
        (Prim3 p (replace-strings e1 mapping)
                  (replace-strings e2 mapping)
                  (replace-strings e3 mapping))]
      [(If e1 e2 e3)
        (If (replace-strings e1 mapping)
            (replace-strings e2 mapping)
            (replace-strings e3 mapping))]
      [(Begin e1 e2)
       (Begin (replace-strings e1 mapping)
              (replace-strings e2 mapping))]
      [(Let x e1 e2)
        (Let x (replace-strings e1 mapping)
                (replace-strings e2 mapping))]))
;; Expr -> Expr
;; Produce an expression equivalent to e but all string literals are interned
(define (intern e)
  (define strings
    (remove-duplicates (collect-strings e)))
  (if (null? strings)
      e
      (let* ([mapping
              (for/hash ([s (in-list strings)])
                (values s (gensym 'str)))]
              [e* (replace-strings e mapping)])
          (foldr (lambda (s body)
                    (Let (hash-ref mapping s)
                          (Lit s)
                          body))
                  e*
                  strings))))
