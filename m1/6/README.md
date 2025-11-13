# CMSC 430 Midterm 1, Part 6

## Instructions

In our discussion of Fraud, we noted that you can compute the
compile-time environment that will be used when compiling any
subexpression of a given program.

For this problem, you are tasked with writing a program to compute
the compile-time environment for a designated subexpression.

The way we will designate a subexpression is we will call your
function with an expression that has a single occurrence of a free
variable `x`.  Your function must produce a compile-time environment
that would be correct for the Fraud compiler to use for any
subexpression we could write in `x`'s place.

```
;; compute-cenv : Expr -> CEnv
;; Compute the compile-time environment that will be used for
;; the single free occurrence of the variable x.
(define (compute-cenv e) ...)
```

Some examples:

* `(compute-cenv (Var 'x))` => `'()`
* `(compute-cenv (Let 'y (Lit 5) (Var 'x))` => `'(y)`

For this problem, you've been given:

* `ast.rkt` which includes the (unmodified) AST definition for Fraud.

* `compute-cenv.rkt` which includes a stub of the `compute-cenv`
  function, a couple of tests based on the examples above, and a
  definition of `bound? : CEnv Id -> Boolean` that determines if a
  given identifier is in the given compile-time environment.

* `parse.rkt`, which includes the (unmodified) parser for Fraud, which
  is provided just to make writing examples in concrete syntax
  convenient.  You don't need to use or modify the parser.

Note: 

* you may **assume** the given expression has exactly one free
  occurrence of the variable `x`.  You do not need to worry about the
  variable not appearing or appearing free multiple times.  This is
  our way of uniquely referring to a subexpression position.
  
* you may write any helper functions that may be useful (this is
  always true!).

Update the code for `compute-cenv` in `ast.rkt` to implement this
function.
