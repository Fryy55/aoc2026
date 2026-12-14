# Advent of Code 2026 solutions
~~frig~~ nitro made me do this

This repo contains my solutions to [AoC2026](https://adventofcode.com/2026), each level on `main` and default CMake config automatically selects the latest day/part; to build a specific one, set an `AOC_OVERRIDE` CMake variable via CLI `-D`/`CMakeLists.txt` `set` to a desired day and part (e.g. `d1p2`)

All code is built with the included `CMakeLists.txt` with nasm; targets exclusively amd64 Linux, meaning System V AMD64 ABI and Linux syscalls. In other words, this will not run on non-x64 systems/x64 *NIX systems aside from Linux (tested on kernel 7.3.6+, Intel Core i5-11500)

warning code is very slop read at ur own risc (v)

# License
This project is distributed under the **Boost Software License 1.0**.

See `LICENSE` for permissions, conditions and limitations.