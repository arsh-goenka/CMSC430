# CMSC 430 Midterm 1, Part 3

## Instructions

A long standing bug in our compiler has to do with integers that
exceed the number of bits we use to represent them.  In the case of
Extort, that's 63 bits, so we can reprent the signed integers in the
range -2^(63-1) to 2^(63-1) - 1, inclusive.

The right thing to do is to extend the compiler to work with
arbitrarily large integers the way Racket does.  But that's hard.
Instead, we have provided you with a modified specification of the
Extort language.  It will only parse integer literals that fit within
63 bits and it will signal an error whenever a value exceeds the limit
of what can represented by the compiler.  In this way, the
specification is acknowledging the limitations of the compiler, but
also it obligates the compiler to detect and signal when its own
limitations have been encountered.

Your job is to update the compiler to be correct with repsect to the
provided interpreter.  You should emit code that detects this
situation and signals an error (similar to how it detects and signals
errors like `(add1 #f)`).

The only changes have been made in `parse.rkt` and `interp-prims.rkt`.
You should only need to change `compile-ops.rkt` in order to implement
this feature.
