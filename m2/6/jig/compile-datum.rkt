#lang racket
(provide compile-datum compile-strings)

(require "types.rkt")
(require "ast.rkt")
(require a86/ast a86/registers)

;; Datum -> Asm
(define (compile-datum d)
  (cond [(compound-datum? d)
         (compile-compound-datum d)]
        [(string? d)
         (seq (Lea rax (Mem (string-label d) type-str)))]
        [else
         (seq (Mov rax (value->bits d)))]))

;        {:> H1}
;        [(symbol? d)
;         (seq (Lea rax (Mem (string-label d) type-symb)))]

;; Datum -> Boolean
(define (compound-datum? d)
  (or (box? d)
      (cons? d)
      (vector? d)))

;; Datum -> Asm
(define (compile-compound-datum d)
  (match (compile-inner-datum d)
    [(list e is)
     (seq (Data)
          is
          (Text)
          (Lea rax e))]))

;; Datum -> (list Arg Asm)
(define (compile-inner-datum d)
  (match d    
    [(box d1) (compile-inner-box d1)]
    [(cons d1 d2) (compile-inner-cons d1 d2)]
    [(? vector?) (compile-inner-vector (vector->list d))]
    [(? string?)
     (list (Mem (string-label d) type-str)
           (seq))]
    [_
     (list (value->bits d)
           (seq))]))

    ;{:> ZH1}
    ;[(? symbol?)
    ; (list (Mem (string-label s) type-symb)
    ;       (seq))]

;; Datum -> (list Arg Asm)
(define (compile-inner-box d1)
  (match (compile-inner-datum d1)
    [(list e is)
     (let ((l (gensym 'box)))
       (list (Mem l type-box)
             (seq (Label l)
                  (Dq e)
                  is)))]))

;; Datum Datum -> (list Arg Asm)
(define (compile-inner-cons d1 d2)
  (match (compile-inner-datum d1)
    [(list e1 is1)
     (match (compile-inner-datum d2)
       [(list e2 is2)
        (let ((l (gensym 'cons)))
          (list (Mem l type-cons)
                (seq (Label l)
                     (Dq e2)
                     (Dq e1)
                     is1
                     is2)))])]))

;; [Listof Datum] -> (list Arg Asm)
(define (compile-inner-vector ds)
  (let ((l (gensym 'vec)))
    (match (map compile-inner-datum ds)
      [(list (list es iss) ...)          
       (list (Mem l type-vect)
             (seq (Label l)
                  (Dq (length ds))
                  (map Dq es)
                  (apply seq iss)))])))

;; Expr -> Asm
(define (compile-strings e)
  (let ((ss (remove-duplicates (strings e))))
    (append-map
     (lambda (s)
       (let ((n (string-length s)))             
         (seq (Label (string-label s))
              (Dq n)
              (map (lambda (c) (Dd (char->integer c)))
                   (string->list s))
              (if (even? n)
                  (seq)
                  (Dd 0)))))
     ss)))

;; Expr -> [Listof String]
(define (strings e)
  (match e
    [(Lit d) (datum-strings d)]
    [(Var _) '()]
    [(Prim0 op0) '()]
    [(Prim1 op1 e) (strings e)]   
    [(or (Prim2 _ e1 e2) (Begin e1 e2) (Let _ e1 e2))
     (append (strings e1) (strings e2))]
    [(or (Prim3 _ e1 e2 e3) (If e1 e2 e3))
     (append (strings e1) (strings e2) (strings e3))]))
     
;; Datum -> [Listof String]
(define (datum-strings d)
  (match d
    ['() '()]
    [(? string?) (list d)]
    [(? symbol?) (list (symbol->string d))]
    [(cons d1 d2)
     (append (datum-strings d1) (datum-strings d2))]
    [(box d1)
     (datum-strings d1)]
    [(? vector?)
     (apply append (map datum-strings (vector->list d)))]))

;; (U String Symbol) -> Symbol
(define (string-label s)
  (string->symbol
   (string-append "string"
                  (number->string (eq-hash-code s)))))

