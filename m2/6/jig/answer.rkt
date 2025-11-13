#lang racket
(provide justification)

;; If yes, uncomment and fill in:
;; (define justification "It's correct because...")

;; If no, uncomment and replace counter-example
;; NOTE: because Jig programs consist of a sequence of definitions and
;; an expression, you should define the program as a list of s-expressions,
;; e.g.

;; (define justification
;;   (list '(define (f x) x)
;;         '(+ (f 1) 2)))

;; DELETE THIS:
(define justification
        (list
            '(define (g) 0)
            '(define (f) (begin (g) 1))
            '(f)))
