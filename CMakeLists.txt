# Copyright (c) 2026 Chien Wong <m@xv97.com>
# SPDX-License-Identifier: MIT

cmake_minimum_required(VERSION 3.12)

project(riscv_zcmp_memcpy LANGUAGES C ASM)

add_library(riscv_zcmp_memcpy STATIC
    memcpy_zcmp.S
)

target_include_directories(riscv_zcmp_memcpy PUBLIC ${CMAKE_CURRENT_SOURCE_DIR})

add_library(riscv_zcmp_memcpy::riscv_zcmp_memcpy ALIAS riscv_zcmp_memcpy)
