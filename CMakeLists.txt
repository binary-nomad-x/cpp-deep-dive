cmake_minimum_required(VERSION 3.28)
project(learning_cpp LANGUAGES CXX)

# ---- global defaults ----
set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)
set(CMAKE_EXPORT_COMPILE_COMMANDS ON)

# Flat, predictable output for scripts and editor launch configs.
set(CMAKE_RUNTIME_OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}/bin")

# ---- auto-discovered practice targets ----
include(cmake/AutoTargets.cmake)

# ---- compilation database at repo root (clangd discovery for VS Code / Zed) ----
# CLion manages its own model; this root copy is for clangd-based editors.
# The file is gitignored.
if (CMAKE_EXPORT_COMPILE_COMMANDS)
    add_custom_target(lcpp_copy_compile_commands ALL
        COMMAND ${CMAKE_COMMAND} -E copy_if_different
        "${CMAKE_BINARY_DIR}/compile_commands.json"
        "${CMAKE_SOURCE_DIR}/compile_commands.json"
        COMMENT "Copying compile_commands.json to repository root for clangd"
        VERBATIM
    )
endif ()
