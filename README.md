# riscv-zcmp-memcpy

RV32 `memcpy` implementation using(abusing) the RISC-V **Zcmp** extension (`cm.push` / `cm.pop` instructions).

## How It Works

Typical RISC-V `memcpy` uses `lw`/`sw` to load and store one word per instruction. Zcmp provides `cm.pop` and `cm.push`, each of which loads or stores **multiple** words in a single instruction. Originally designed for saving and restoring register context in function prologues/epilogues, these instructions are repurposed here as bulk data movers. By temporarily redirecting the stack pointer (`sp`) to the source and destination buffers, each `cm.pop` + `cm.push` pair becomes a bulk transfer. This effectively emulates ARM Cortex-M's `LDM`/`STM` on RISC-V.

## Requirements

- RV32 target with the **Zcmp** ISA extension
- Source and destination pointers must be **16-byte aligned**
- Non-overlapping buffers

## API

```c
void memcpy_zcmp(void *dst, const void *src, size_t n);
```

| Parameter | Description |
|-----------|-------------|
| `dst`     | Destination pointer (16-byte aligned) |
| `src`     | Source pointer (16-byte aligned) |
| `n`       | Number of bytes to copy |

## Build

Requires `riscv32-unknown-elf-gcc` (or equivalent) with Zcmp support. The compiler must be in `PATH`.

```bash
mkdir -p build && cd build
cmake .. \
  -DCMAKE_C_COMPILER=riscv32-unknown-elf-gcc \
  -DCMAKE_ASM_COMPILER=riscv32-unknown-elf-gcc
cmake --build .
```

This produces `libriscv_zcmp_memcpy.a`.

Alternatively, use a CMake toolchain file:

```cmake
# riscv32.cmake
set(CMAKE_SYSTEM_NAME Generic)
set(CMAKE_SYSTEM_PROCESSOR riscv32)
set(CMAKE_C_COMPILER riscv32-unknown-elf-gcc)
set(CMAKE_ASM_COMPILER riscv32-unknown-elf-gcc)
```

```bash
cmake .. -DCMAKE_TOOLCHAIN_FILE=riscv32.cmake
cmake --build .
```

To use the library in your own CMake project:

```cmake
add_subdirectory(path/to/riscv-zcmp-memcpy)
target_link_libraries(your_target PRIVATE riscv_zcmp_memcpy::riscv_zcmp_memcpy)
```

## Tested On

- Raspberry Pi Pico 2 (RP2350-RISC-V)

## License

MIT © 2026 Chien Wong
