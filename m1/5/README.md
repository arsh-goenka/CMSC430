# CMSC 430 Midterm 1, Part 5

## Instructions

We have talked a lot about the System V ABIs requirement that the
stack be aligned before every call to external code.

For this problem, you need to define a sequence of instructions that
when called will return 0 if it was made by a caller that adheres to
the System V ABI's stack alignment requirement and returns 1
otherwise.  Note your function must hold up its end of the ABI even
though the caller may not and should return (and not crash) if called
with an improper stack.  You should not make any other assumptions
about the stack.

(This function returns either the bits 0 or 1, not the value 0 or the
value 1.)

Modify the definition of `is` in `instructions.rkt` to implement this
behavior.
