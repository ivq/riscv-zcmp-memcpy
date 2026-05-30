/*
 * memcpy_zcmp.S — RV32 memcpy using Zcmp cm.push/cm.pop
 *
 * Copyright (c) 2026 Chien Wong <m@xv97.com>
 * SPDX-License-Identifier: MIT
 *
 * Register usage:
 *   a0  = dst (input, used as running dst pointer)
 *   a1  = src (input, used as running src pointer)
 *   a2  = count (input, used as remaining)
 *   t0  = scratch for byte tail copy
 *   t1  = saved mstatus (interrupt disable / restore)
 *   t2  = saved frame base
 *   t3  = constant loop size
 *   sp  = dynamically switched between stack frame / src / dst
 *
 * ra,s0-s6 are saved in the prologue via cm.push and restored in the
 * epilogue via cm.pop.  The main loop reuses the same cm.pop/cm.push
 * pair to move data from src to dst by temporarily redirecting sp.
 */

.text
.align 4
.option arch, +zicsr,+zcmp
.globl memcpy_zcmp
.type memcpy_zcmp, @function

memcpy_zcmp:
    # ---- disable interrupts (sp will be redirected to src/dst) ----
    csrrci  t1, mstatus, 8          # t1 = mstatus; clear MIE (bit 3)

    # ---- early exit ----
    beqz    a2, .Ldone0

    # ============================================================
    #  Prologue
    #    Save ra, s0-s6 to the stack, with a 32-byte frame.
    #    t2 = frame base.
    # ============================================================
    cm.push {ra, s0-s6}, -32
    mv      t2, sp                  # t2 = frame base

    # ---- dispatch ----
    li      t3, 128
    bgeu    a2, t3, .Lloop128
    li      t3, 32
    bltu    a2, t3, .Ltail16
    j       .Lloop32

    # ============================================================
    #  Big loop: 128 bytes per iteration (4 × 32 B)
    #
    #  Each block: pop 32 B from src→regs, push regs→dst.
    #  sp is redirected between src and dst for each block.
    # ============================================================
.Lloop128:
    # Block 1: [src+0, src+32)  -> [dst+0, dst+32)
    addi    sp, a1, 0
    cm.pop  {ra, s0-s6}, 32
    addi    sp, a0, 32
    cm.push {ra, s0-s6}, -32

    # Block 2: [src+32, src+64) -> [dst+32, dst+64)
    addi    sp, a1, 32
    cm.pop  {ra, s0-s6}, 32
    addi    sp, a0, 64
    cm.push {ra, s0-s6}, -32

    # Block 3: [src+64, src+96) -> [dst+64, dst+96)
    addi    sp, a1, 64
    cm.pop  {ra, s0-s6}, 32
    addi    sp, a0, 96
    cm.push {ra, s0-s6}, -32

    # Block 4: [src+96, src+128) -> [dst+96, dst+128)
    addi    sp, a1, 96
    cm.pop  {ra, s0-s6}, 32
    addi    sp, a0, 128
    cm.push {ra, s0-s6}, -32

    addi    a0, a0, 128
    addi    a1, a1, 128
    addi    a2, a2, -128
    bgeu    a2, t3, .Lloop128

    # after 128-byte loop: dispatch 32-byte loop or tail
    li      t3, 32
    bgeu    a2, t3, .Lloop32
    j       .Ltail16

    # ============================================================
    #  Loop: 32 bytes per iteration (for 32–127 bytes remaining)
    # ============================================================
.Lloop32:
    addi    sp, a1, 0               # sp = src
    cm.pop  {ra, s0-s6}, 32         # load  32 B from [src,src+32)

    addi    sp, a0, 32              # sp = dst + 32
    cm.push {ra, s0-s6}, -32        # store 32 B to   [dst,dst+32)

    addi    a0, a0, 32
    addi    a1, a1, 32
    addi    a2, a2, -32
    bgeu    a2, t3, .Lloop32
    # fallthrough to .Ltail16

    # ============================================================
    #  Tail: 16-byte block (if remaining >= 16)
    # ============================================================
.Ltail16:
    li      t3, 16
    bltu    a2, t3, .Lbytecopy

    addi    sp, a1, 0
    cm.pop  {ra, s0-s2}, 16         # load  16 B from [src,src+16)

    addi    sp, a0, 16
    cm.push {ra, s0-s2}, -16        # store 16 B to   [dst,dst+16)

    addi    a0, a0, 16
    addi    a1, a1, 16
    addi    a2, a2, -16

    # ============================================================
    #  Tail: byte copy (remaining 0–15 bytes)
    # ============================================================
.Lbytecopy:
    beqz    a2, .Ldone
.Lbytecopy_loop:
    lbu     t0, 0(a1)
    sb      t0, 0(a0)
    addi    a0, a0, 1
    addi    a1, a1, 1
    addi    a2, a2, -1
    bnez    a2, .Lbytecopy_loop

    # ============================================================
    #  Epilogue
    # ============================================================
.Ldone:
    mv      sp, t2                  # restore sp
    cm.pop  {ra, s0-s6}, 32         # restore ra,s0-s6

.Ldone0:
    csrw    mstatus, t1             # restore mstatus
    ret

.size memcpy_zcmp, .-memcpy_zcmp
