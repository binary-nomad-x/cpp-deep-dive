# AutoTargets.cmake - deterministic auto-discovery for learning-cpp
#
# Rules (stable contract - see docs/conventions.md):
# - Scan root: ${LCPP_SCAN_ROOT} (defaults to ${CMAKE_SOURCE_DIR}/src when it
#   exists, otherwise ${CMAKE_SOURCE_DIR} for the pre-migration bootstrap).
# - Any directory containing its own CMakeLists.txt is added via add_subdirectory()
#   and skipped by auto-discovery (manual escape hatch).
# - Source files: *.cpp, *.cc, *.cxx, grouped by parent directory.
# - A file is a "program" if it contains an `int main(` definition (configure-time
#   regex). Convention: write `int main(` on one line.
# - Each program -> add_executable. Sources = program file + every non-program
#   .cpp/.cc/.cxx in the same directory (helper translation units).
# - Directory with sources but zero programs -> WARNING and skip.
# - target_include_directories(<t> PRIVATE <dir> ${CMAKE_SOURCE_DIR}/src
#   ${CMAKE_SOURCE_DIR}/compat-shim-on-demand>) - see below.
# - Target name = path relative to scan root, extension stripped, every
#   non-[A-Za-z0-9] char replaced by '_'. Collision -> FATAL_ERROR.
# - Every target: cxx_std_20, warnings (-Wall -Wextra -Wpedantic / /W4), NEVER -Werror.
# - CMAKE_RUNTIME_OUTPUT_DIRECTORY = ${CMAKE_BINARY_DIR}/bin

include_guard(GLOBAL)

# ---- configuration ----
if (NOT DEFINED LCPP_SCAN_ROOT)
    if (EXISTS "${CMAKE_SOURCE_DIR}/src")
        set(LCPP_SCAN_ROOT "${CMAKE_SOURCE_DIR}/src")
    else ()
        set(LCPP_SCAN_ROOT "${CMAKE_SOURCE_DIR}")
    endif ()
endif ()

get_filename_component(LCPP_SCAN_ROOT "${LCPP_SCAN_ROOT}" ABSOLUTE)

if (NOT DEFINED LCPP_EXCLUDE_DIR_REGEX)
    # Exclude build dirs, tooling caches, metadata, and non-source areas.
    set(LCPP_EXCLUDE_DIR_REGEX "/(build|cmake-build-[^/]*|\\.git|\\.cache|\\.idea|\\.vscode|\\.zed|cmake|compat|docs|scripts|templates|references|out)(/|$)")
endif ()

# ---- bits/stdc++.h portability shim ----
# Add compat/ only when the toolchain does NOT provide <bits/stdc++.h>.
# This keeps GNU/libstdc++ behavior authoritative on Linux/MSYS2.
include(CheckIncludeFileCXX)
check_include_file_cxx("bits/stdc++.h" LCPP_HAS_BITS_STDCPP_H)
if (NOT LCPP_HAS_BITS_STDCPP_H)
    set(LCPP_COMPAT_INCLUDE_DIR "${CMAKE_SOURCE_DIR}/compat")
    message(STATUS "learning-cpp: <bits/stdc++.h> not found; adding compat shim at ${LCPP_COMPAT_INCLUDE_DIR}")
else ()
    set(LCPP_COMPAT_INCLUDE_DIR "")
    message(STATUS "learning-cpp: native <bits/stdc++.h> available; compat shim not used")
endif ()

# ---- discover source files ----
file(GLOB_RECURSE LCPP_ALL_SOURCES CONFIGURE_DEPENDS
    "${LCPP_SCAN_ROOT}/*.cpp"
    "${LCPP_SCAN_ROOT}/*.cc"
    "${LCPP_SCAN_ROOT}/*.cxx"
)

set(LCPP_SOURCES "")
foreach (_src IN LISTS LCPP_ALL_SOURCES)
    file(TO_CMAKE_PATH "${_src}" _src_norm)
    if (_src_norm MATCHES "${LCPP_EXCLUDE_DIR_REGEX}")
        continue()
    endif ()
    # Skip anything inside a directory that has its own CMakeLists.txt (manual escape hatch).
    get_filename_component(_dir "${_src_norm}" DIRECTORY)
    set(_skip FALSE)
    set(_probe "${_dir}")
    # Walk up to scan root looking for CMakeLists.txt (excluding scan root itself).
    while (NOT _skip)
        file(TO_CMAKE_PATH "${_probe}" _probe_norm)
        file(TO_CMAKE_PATH "${LCPP_SCAN_ROOT}" _scan_norm)
        if (_probe_norm STREQUAL _scan_norm)
            break()
        endif ()
        if (EXISTS "${_probe}/CMakeLists.txt")
            # Register the directory containing CMakeLists.txt as a subdirectory once.
            get_filename_component(_subdir "${_probe}" ABSOLUTE)
            list(APPEND LCPP_MANUAL_SUBDIRS "${_subdir}")
            set(_skip TRUE)
            break()
        endif ()
        get_filename_component(_parent "${_probe}" DIRECTORY)
        if (_parent STREQUAL _probe)
            break()
        endif ()
        set(_probe "${_parent}")
    endwhile ()
    if (_skip)
        continue()
    endif ()
    list(APPEND LCPP_SOURCES "${_src_norm}")
endforeach ()

list(REMOVE_DUPLICATES LCPP_SOURCES)
list(SORT LCPP_SOURCES)

# Add manual subdirectories (deduplicated, sorted for determinism).
if (DEFINED LCPP_MANUAL_SUBDIRS)
    list(REMOVE_DUPLICATES LCPP_MANUAL_SUBDIRS)
    list(SORT LCPP_MANUAL_SUBDIRS)
    foreach (_subdir IN LISTS LCPP_MANUAL_SUBDIRS)
        file(RELATIVE_PATH _sub_rel "${CMAKE_SOURCE_DIR}" "${_subdir}")
        string(REGEX REPLACE "[^A-Za-z0-9]" "_" _sub_name "${_sub_rel}")
        message(STATUS "learning-cpp: add_subdirectory(${_sub_rel}) [manual escape hatch]")
        add_subdirectory("${_subdir}" "${CMAKE_BINARY_DIR}/manual/${_sub_name}")
    endforeach ()
endif ()

# ---- group by directory ----
set(LCPP_DIRS "")
foreach (_src IN LISTS LCPP_SOURCES)
    get_filename_component(_dir "${_src}" DIRECTORY)
    list(APPEND LCPP_DIRS "${_dir}")
endforeach ()
list(REMOVE_DUPLICATES LCPP_DIRS)
list(SORT LCPP_DIRS)

# ---- helper: compute target name ----
function(lcpp_target_name out_var scan_root src_file)
    file(RELATIVE_PATH _rel "${scan_root}" "${src_file}")
    string(REGEX REPLACE "\\.(cpp|cc|cxx)$" "" _base "${_rel}")
    string(REGEX REPLACE "[^A-Za-z0-9]" "_" _name "${_base}")
    # collapse repeated underscores for readability, keep deterministic
    string(REGEX REPLACE "_+" "_" _name "${_name}")
    string(REGEX REPLACE "^_+|_+$" "" _name "${_name}")
    if (_name STREQUAL "")
        set(_name "target")
    endif ()
    set(${out_var} "${_name}" PARENT_SCOPE)
endfunction()

# ---- create targets ----
set(LCPP_TARGET_COUNT 0)
set(LCPP_MAIN_COUNT 0)
set(LCPP_TARGET_NAMES "")
set(LCPP_TARGET_SOURCES "") # parallel list: "name|source"

foreach (_dir IN LISTS LCPP_DIRS)
    # Collect sources in this directory
    set(_dir_sources "")
    foreach (_src IN LISTS LCPP_SOURCES)
        get_filename_component(_src_dir "${_src}" DIRECTORY)
        if (_src_dir STREQUAL _dir)
            list(APPEND _dir_sources "${_src}")
        endif ()
    endforeach ()
    list(SORT _dir_sources)

    # Classify: program vs helper
    set(_programs "")
    set(_helpers "")
    foreach (_src IN LISTS _dir_sources)
        file(STRINGS "${_src}" _main_lines REGEX "int[ \t]+main[ \t]*\\(")
        if (_main_lines)
            list(APPEND _programs "${_src}")
            math(EXPR LCPP_MAIN_COUNT "${LCPP_MAIN_COUNT} + 1")
        else ()
            list(APPEND _helpers "${_src}")
        endif ()
    endforeach ()

    if (NOT _programs)
        file(RELATIVE_PATH _dir_rel "${CMAKE_SOURCE_DIR}" "${_dir}")
        message(WARNING "learning-cpp: directory '${_dir_rel}' contains C++ sources but no int main(); skipping auto-target.")
        continue()
    endif ()

    foreach (_prog IN LISTS _programs)
        lcpp_target_name(_tname "${LCPP_SCAN_ROOT}" "${_prog}")

        # Collision detection
        list(FIND LCPP_TARGET_NAMES "${_tname}" _existing_idx)
        if (NOT _existing_idx EQUAL -1)
            list(GET LCPP_TARGET_SOURCES ${_existing_idx} _existing_pair)
            message(FATAL_ERROR "learning-cpp: target name collision '${_tname}'\n  existing: ${_existing_pair}\n  new:      ${_prog}\nRename/move one file or add a manual CMakeLists.txt.")
        endif ()

        add_executable(${_tname} "${_prog}" ${_helpers})
        target_compile_features(${_tname} PRIVATE cxx_std_20)

        # Include dirs: file's own dir, src root (if exists), compat shim if needed.
        set(_inc_dirs "${_dir}")
        if (EXISTS "${CMAKE_SOURCE_DIR}/src")
            list(APPEND _inc_dirs "${CMAKE_SOURCE_DIR}/src")
        endif ()
        if (LCPP_COMPAT_INCLUDE_DIR)
            list(APPEND _inc_dirs "${LCPP_COMPAT_INCLUDE_DIR}")
        endif ()
        list(REMOVE_DUPLICATES _inc_dirs)
        target_include_directories(${_tname} PRIVATE ${_inc_dirs})

        if (MSVC)
            target_compile_options(${_tname} PRIVATE /W4)
        else ()
            target_compile_options(${_tname} PRIVATE -Wall -Wextra -Wpedantic)
        endif ()

        list(APPEND LCPP_TARGET_NAMES "${_tname}")
        list(APPEND LCPP_TARGET_SOURCES "${_tname}|${_prog}")
        math(EXPR LCPP_TARGET_COUNT "${LCPP_TARGET_COUNT} + 1")

        file(RELATIVE_PATH _prog_rel "${CMAKE_SOURCE_DIR}" "${_prog}")
        message(STATUS "learning-cpp: target ${_tname} <- ${_prog_rel}")
    endforeach ()
endforeach ()

# Expose counts for cross-checks
set(LCPP_TARGET_COUNT "${LCPP_TARGET_COUNT}" CACHE INTERNAL "Number of auto-discovered targets")
set(LCPP_MAIN_COUNT "${LCPP_MAIN_COUNT}" CACHE INTERNAL "Number of main() sources discovered")

message(STATUS "learning-cpp: discovered ${LCPP_MAIN_COUNT} main() file(s), generated ${LCPP_TARGET_COUNT} target(s)")

if (NOT LCPP_TARGET_COUNT EQUAL LCPP_MAIN_COUNT)
    message(FATAL_ERROR "learning-cpp: target count (${LCPP_TARGET_COUNT}) != main() count (${LCPP_MAIN_COUNT}). Fix the detector; do not edit source files.")
endif ()
