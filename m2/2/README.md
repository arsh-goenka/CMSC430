# CMSC 430 Midterm 2, Part 2

## Instructions

You've been provided a modified implementation of the Fraud language
that was presented in class.

Fraud introduced both `let`-expressions and binary operations.  But in
Racket, some operations can take any number of arguments.  The `+`
operation can take zero, one, or more arguments and it will add them
together to produce their sum.

The modified Fraud language you've been given has a new AST
constructor called `PrimN` for representing the application of
so-called "n-ary primitives" that can take any number of arguments.
The status of `+` has changed from a binary operation to an n-ary
operation and the parser and interpreter has been updated accordingly.
Your job is to finish the compiler to match the behavior or the
interpreter.

A new function `compile-primN` has been added and is called in the
appropriate spot within `compile-e`.  That function has been stubbed
out and you need to complete it.  As a convenience, a helper function
`compile-es` has been included which takes a list of expressions and a
compile-time environment and produces a list of instructions that
executes each of the expressions and saves their values on the stack.
If it's helpful you can use this in your solution to `compile-primN`, but
you do not have to.

A small number of test cases have been provided.
