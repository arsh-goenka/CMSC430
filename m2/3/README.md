# CMSC 430 Midterm 2, Part 3

## Instructions

You've been provided a modified implementation of the Hustle language
that was presented in class.

Hustle introduced pairs and boxes.  But in Racket, boxes are mutable
data structures that can updated with the `set-box!` binary operation
which takes a box and a value.  The operation sets the contents of the
box to the given value and produces void.

The modified Hustle language you've been given has a new binary
operation `set-box!`, which has been added to the parser and
interpreter.  Your job is to finish the compiler to match the behavior
or the interpreter.

A small number of test cases have been provided.
