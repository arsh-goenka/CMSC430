# CMSC 430 Midterm 1, Part 2

## Instructions

You are given a modified version of the Evildoer language.  It has
been extended with the following concrete forms of expressions:

* `(and e1 e2)`
* `(or e1 e2)`

The AST type definition has been updated to represent this new forms
of expression abstract as:

```
;; type Expr = ...
;;           | (OrE Expr Expr)   ;; NEW
;;           | (AndE Expr Expr)  ;; NEW
(struct AndE (e1 e2) #:prefab)
(struct OrE (e1 e2) #:prefab)
```

(The constructor names `AndE` and `OrE` were chosen so as to not
conflict with the a86 instructions `And` and `Or`.)

The parser has been updated to recognize these new kinds of
expressions and the interpreter has been updated to interpret them.

Using this specification, update the compiler to correct compile these
new expression forms.  You should only need to modify `compile.rkt`.

Note that the compiled behavior of these new forms must match the
behavior of the interpreter so it's worth making some small
experiments to make sure you fully understand how `and` and `or` work
first.

Note: In Racket, `and` and `or` can have any number of
sub-expressions, but for this problem they always have exactly two
subexpressions.
