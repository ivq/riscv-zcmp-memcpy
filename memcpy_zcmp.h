/*
 * Copyright (c) 2026 Chien Wong <m@xv97.com>
 * SPDX-License-Identifier: MIT
 */

#pragma once

#include <stddef.h>

#ifdef __cplusplus
extern "C" {
#endif

/**
 * @brief  Copy n bytes from src to dst using Zcmp push/pop instructions.
 *
 * Preconditions:
 *   - src and dst MUST be 16-byte aligned
 *   - Zcmp ISA extension must be available on the target
 *   - Non-overlapping only
 *
 * @param dst  Destination pointer (must be 16-byte aligned)
 * @param src  Source pointer (must be 16-byte aligned)
 * @param n    Number of bytes to copy
 * @return     None
 */
void memcpy_zcmp(void *dst, const void *src, size_t n);

#ifdef __cplusplus
}
#endif
