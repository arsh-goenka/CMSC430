# CMSC 430 Midterm 2, Part 5

## Instructions

The Hoax language introduced strings and string literals.  However
there is a small issue with how string *literals* were handled.  The
problem is that is that in Racket (and many other programming
langauges), string literals are "interned."  This means that identical
string literals will be allocated to the same memory address.  This
can be observed with the `eq?` operation which essentially does a
pointer equality operation.

So in Racket, these expression produces true:

```
> (eq? "fred" "fred")
#t
```

It turns out that Hoax also included the `eq?` operation, which means
that this program is a counter-example to correctness for the Hoax
compiler.

There are several ways to solve this problem, but one of the simplest
is to transform a program that possibly involves multiple occurrences
of the same string literal into a different program that has a single
occurrence of that string literal and uses variables to reference it.
So for example, the above program can be transformed into this one:
```
> (let ((x "fred"))
    (eq? x x))
#t
```
which will produces true using our compiler as is.

Following this idea, there has been a single change to the Hoax
compiler.  In the top-level `compile` function, we call a function
`intern` on the given expression before compiling it.  This function
should implement a program transformation that preserves the meaning
of the given expression, except that all string literals occur exactly
once and variable occurrences are used to reference a literal more
than once. Asking if two identical string literals are `eq?` in the
original program should produce true when executing the transformed
program.

The `intern` function is stubbed in `intern.rkt` and this is the only
file you should change.  (You can change other files if it's helpful,
but we will only use `intern.rkt` in testing.)

Hint: the idea here is that the `intern` function should generate a
variable for each distinct string literal in the program and replace
each occurrence of that literal with the variable.  It should then
bind that variable to the literal using a `let` expression around
the whole program.

So suppose an expression `e` has occurrences of string literals `s1`,
`s2`, `s3`, then `(intern e)` would produce something that looks like

```
(let ((x1 s1)) 
  (let ((x2 s2))
    (let ((x3 s3))
	  e*)))
```
where `e*` is just like `e`, except occurrences of string literal `s1`
have been replaced by variable `x1`, etc.

You likely want to develop helper functions so the problem decomposes
nicely.

A small number of test cases have been provided.
