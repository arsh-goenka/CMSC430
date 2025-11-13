#lang racket
(require a86)
(provide is)

(define is
  ;; When called with an aligned stack, returns 0 otherwise returns 1
  (seq (Global 'f)
       (Label 'f)
       (Mov 'rax 'rsp)
       (And 'rax 15)
       (Cmp 'rax 8)
       (Je 'valid)
       (Mov 'rax 1)
       (Jmp 'end)
       (Label 'valid)
       (Mov 'rax 0)
       (Label 'end)
       (Ret)))

