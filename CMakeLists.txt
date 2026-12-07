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

file(GLOB_RECURSE SOURCES CONFIGURE_DEPENDS "src/days/${AOC_DAY}/*.asm")
add_executable(${PROJECT_NAME} ${SOURCES})

target_include_directories(${PROJECT_NAME} PRIVATE
    src/macros
    src/utils

    src/days/${AOC_DAY}
)

# add extra flags and settings here
set(NASM_FLAGS -w+all -w-reloc "-P${CMAKE_SOURCE_DIR}/src/pch/rel.inc")
set(SETTINGS
    [["settings": {
        "nasm.extraFlags": []]
)

include(cmake/asm-setup.cmake)