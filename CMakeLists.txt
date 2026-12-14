cmake_minimum_required(VERSION 3.16)

project(aoc26 VERSION 1.0.0 LANGUAGES ASM_NASM)

if (DEFINED AOC_OVERRIDE)
    set(AOC_DAY ${AOC_OVERRIDE})

    message(STATUS "Day/part overridden; using ${AOC_DAY}")
else()
    file(GLOB DAYS src/days/*)
    list(GET DAYS -1 LAST_DAY)

    string(REGEX MATCH "(d[0-9]+p[12])$" _ "${LAST_DAY}")
    set(AOC_DAY ${CMAKE_MATCH_1})

    message(STATUS "Using the latest day/part (${AOC_DAY})")
endif()

file(GLOB_RECURSE SOURCES CONFIGURE_DEPENDS
    src/entry.asm
    src/days/${AOC_DAY}/*.asm

    src/macros/*.asm
    src/utils/*.asm
)
add_executable(${PROJECT_NAME} ${SOURCES})

target_include_directories(${PROJECT_NAME} PRIVATE
    src/macros
    src/utils

    src/days/${AOC_DAY}
)

if (${CMAKE_SYSTEM_NAME} STREQUAL Darwin)
    message(STATUS "Running on macOS")
    set(CMAKE_LINKER "/opt/homebrew/opt/x86_64-linux-gnu-binutils/bin/x86_64-linux-gnu-ld")

    set(CMAKE_ASM_NASM_LINK_EXECUTABLE
        "<CMAKE_LINKER> <CMAKE_ASM_NASM_LINK_FLAGS> <LINK_FLAGS> <OBJECTS> -o <TARGET> <LINK_LIBRARIES>"
    )
endif()

# add extra flags and settings here
set(NASM_FLAGS -w+all -w-reloc "-P${CMAKE_SOURCE_DIR}/src/pch/rel.inc" -felf64)
set(SETTINGS
    [["settings": {
        "nasm.extraFlags": []]
)

include(cmake/asm-setup.cmake)