#lang racket
(provide parse)
(require "ast.rkt")

;; S-Expr -> Expr
(define (parse s)
  (match s
    ['eof (Eof)]
    [(? datum?) (Lit s)]
    [(list-rest (? symbol? k) sr)
     (match k
       [(? op0? o)
        (match sr
          ['() (Prim0 o)]
          [_ (error "op0: bad syntax" s)])]
       [(? op1? o)
        (match sr
          [(list s1)
           (Prim1 o (parse s1))]
          [_ (error "op1: bad syntax" s)])]
       ['begin
        (match sr
          [(list s1 s2)
           (Begin (parse s1) (parse s2))]
          [_ (error "begin: bad syntax" s)])]
       ['if
        (match sr
          [(list s1 s2 s3)
           (If (parse s1) (parse s2) (parse s3))]
          [_ (error "if: bad syntax" s)])]
       [_ (error "parse error" s)])]
    [_ (error "parse error" s)]))

(define n 63)

;; Any -> Boolean
(define (datum? x)
  (or (and (exact-integer? x)
           (<= (- (expt 2 (sub1 n))) x (sub1 (expt 2 (sub1 n)))))
      (boolean? x)
      (char? x)))

;; Any -> Boolean
(define (op0? x)
  (memq x '(read-byte peek-byte void)))

(define (op1? x)
  (memq x '(add1 sub1 zero?
                 char? integer->char char->integer
                 write-byte eof-object?)))

