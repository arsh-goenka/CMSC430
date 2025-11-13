# CMSC 430 Midterm 2, Part 6

## Instructions

Compiler researchers at Johns Hopkins recently read about the advanced
function call mechanism included in the Jig language and decided that
our approach could be improved slightly in the case of `begin`
expressions.

They argued that when a `begin` expression is in tail position, *both*
subexpressions can be considered to be in tail position and thus updated
the code for compiling `begin` to:

```
;; Expr Expr CEnv Boolean -> Asm
(define (compile-begin e1 e2 c t?)
  (seq (compile-e e1 c t?) ;; NEW: changed to t? from #f
       (compile-e e2 c t?)))
```

Your job is to figure out if this is a correct change to the compiler
or not.

In `jig/answer.rkt`, modify the definition of `justification` to
indicate your answer.

* if yes, define `justification` to be a string that contains your
  argument for why this compiler is correct.
  
* if no, define `justification` to be an s-expression that is the
  concrete representation of a (closed) Jig program that serves
  as a counter-example to correctness.  Note this program must be
  parseable to receive full credit.
