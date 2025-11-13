# CMSC 430 Midterm 1, Part 6

## Instructions

In our discussion of Fraud, we noted that to be a well-formed Fraud
program, an expression must not only follow the grammar of Fraud, but
additionally the expression must be *closed*, i.e., it must not
contain any free variables.

For this problem, you've been given the AST definition for Fraud and
you are asked to write a function `closed?` that computes whether a
given Fraud expression is closed.

For example,

- the expression `(Var 'x)` is not closed.
- the expression `(Let 'x (Lit 0) (Var 'x))` is closed.

Update the code for `closed?` in `ast.rkt` to implement this
function.
