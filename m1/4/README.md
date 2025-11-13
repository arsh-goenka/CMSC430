# CMSC 430 Midterm 1, Part 4

## Instructions

Compiler researchers at the University of Virginia have proposed the
following change to the Fraud compiler.  In the spirit of the ``fail
fast'' engineering principle, these researchers have proposed a new
strategy for type checking arguments of binary operations.

In place of the original `compile-prim2` function in `compile.rkt`:

```
;; Op2 Expr Expr CEnv -> Asm
(define (compile-prim2 p e1 e2 c)
  (seq (compile-e e1 c)
       (Push rax)
       (compile-e e2 (cons #f c))
       (compile-op2 p)))
```

They have proposed the following (note that all binary operations in
Fraud take integer arguments):

```
;; Op2 Expr Expr CEnv -> Asm
(define	(compile-prim2 p e1 e2 c)
  (seq (compile-e e1 c)
       (assert-integer rax)       ;; !!!
       (Push rax)
       (compile-e e2 (cons #f c))
       (assert-integer rax)       ;; !!!
       (compile-op2 p)))
```

The code for `compile-op2` in `compile-ops.rkt` can be simplified
since it no longer needs to check the type of primitive arguments, so
instead of:

```
;; Op2 -> Asm
(define (compile-op2 p)
  (match p
    ['+
     (seq (Pop r8)
          (assert-integer r8)
          (assert-integer rax)
          (Add rax r8))]
    ['-
     (seq (Pop r8)
          (assert-integer r8)
          (assert-integer rax)
          (Sub r8 rax)
          (Mov rax r8))]
    ['<
     (seq (Pop r8)
          (assert-integer r8)
          (assert-integer rax)
          (Cmp r8 rax)
          if-lt)]
    ['=
     (seq (Pop r8)
          (assert-integer r8)
          (assert-integer rax)
          (Cmp r8 rax)
          if-equal)]))
```

They have replaced it with:

```
;; Op2 -> Asm
(define (compile-op2 p)
  (match p
    ['+
     (seq (Pop r8)
          (Add rax r8))]
    ['-
     (seq (Pop r8)
          (Sub r8 rax)
          (Mov rax r8))]
    ['<
     (seq (Pop r8)
          (Cmp r8 rax)
          if-lt)]
    ['=
     (seq (Pop r8)
          (Cmp r8 rax)
          if-equal)]))
```

The specification, i.e. the interpreter, has not be changed.

The question for you is: is this compiler correct?

In `fraud/answer.rkt`, modify the definition of `justification` to
indicate your answer.

* if yes, define `justification` to be a string that contains your
  argument for why this compiler is correct.
  
* if no, define `justification` to be an s-expression that is the
  concrete representation of a (closed) Fraud expression that serves
  as a counter-example to correctness.  Note this expression must be
  parseable to receive full credit.
