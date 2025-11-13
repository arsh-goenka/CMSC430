#lang racket
(provide compile-op0 compile-op1)
(require "ast.rkt")
(require "types.rkt")
(require "assert.rkt")
(require a86/ast a86/registers)

;; Op0 -> Asm
(define (compile-op0 p)
  (match p
    ['void      (seq (Mov rax (value->bits (void))))]
    ['read-byte (seq (Call 'read_byte))]
    ['peek-byte (seq (Call 'peek_byte))]))

;; TODO: update to signal an error when an integer is too big or small
;; to represent with Extort's encodings.
(define MAX63 (sub1 (expt 2 62)))
(define MIN63 (- (expt 2 62)))
;; Op1 -> Asm
(define (compile-op1 p)
  (match p
    ['add1
     (seq (assert-integer rax)
          (Mov r9 (value->bits MAX63))
          (Cmp rax r9)
          (Je 'err)
          (Add rax (value->bits 1))
          (assert-int-range rax))]
    ['sub1
     (seq (assert-integer rax)
          (Mov r9 (value->bits MIN63))
          (Cmp rax r9)
          (Je 'err)
          (Sub rax (value->bits 1))
          (assert-int-range rax))]
    ['zero?
     (seq (assert-integer rax)
          (Cmp rax 0)
          if-equal)]
    ['char?
     (seq (And rax mask-char)
          (Cmp rax type-char)
          if-equal)]
    ['char->integer
     (seq (assert-char rax)
          (Sar rax char-shift)
          (Sal rax int-shift))]
    ['integer->char
     (seq (assert-codepoint rax)
          (Sar rax int-shift)
          (Sal rax char-shift)
          (Xor rax type-char))]
    ['eof-object?
     (seq (Cmp rax (value->bits eof))
          if-equal)]
    ['write-byte
     (seq (assert-byte rax)
          (Mov rdi rax)
          (Call 'write_byte))]))

;; Register -> Asm
(define (assert-int-range r)
  (seq (Mov r9 (value->bits MIN63))
       (Cmp r r9)
       (Jl 'err)
       (Mov r9 (value->bits MAX63))
       (Cmp r r9)
       (Jg 'err)))

;; Asm
;; set rax to #t or #f if comparison flag is equal
(define if-equal
  (seq (Mov rax (value->bits #f))
       (Mov r9  (value->bits #t))
       (Cmove rax r9)))

