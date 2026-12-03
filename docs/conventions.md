# Conventions

## Target Naming Algorithm

This algorithm is implemented in `cmake/AutoTargets.cmake` and mirrored by `scripts/run.*` and `scripts/build-current.*`.

1. **Scan root**: `src/` when it exists (current layout), otherwise the repository root (legacy bootstrap).
2. Compute the file path relative to the scan root.
3. Strip the source extension (`.cpp`, `.cc`, `.cxx`).
4. Replace every character that is **not** `[A-Za-z0-9]` with `_`.
5. Collapse repeated underscores into a single `_`.
6. Trim leading and trailing underscores.
7. If the result is empty, use `target`.

**Examples**

| Source file | Target name |
|---|---|
| `src/basics/01-welcome-text-on-screen-line.cpp` | `basics_01_welcome_text_on_screen_line` |
| `src/playground/main.cpp` | `playground_main` |
| `src/dsa/arrays/two_sum.cpp` | `dsa_arrays_two_sum` |
| `src/exercises/misc/08-longest-consecutive-sequence/WithVectorSolution.cpp` | `exercises_misc_08_longest_consecutive_sequence_WithVectorSolution` |

**Collisions**: if two files produce the same target name, CMake configuration fails with a fatal error naming both files. Rename or move one file, or place the project in a directory with its own `CMakeLists.txt`.

## Single-File vs Multi-File Exercises

### Single-file (default)
- One `.cpp` file containing `int main(` on one line.
- Place it anywhere under `src/` (except inside a directory that has its own `CMakeLists.txt`).
- Reconfigure/build and the file becomes a runnable target automatically.

### Multi-file in the same folder
- Put the program `.cpp` (with `int main(`) and helper `.cpp`/`.hpp` files in the same directory.
- The auto-discovery rule: each program file becomes an executable; sources = the program file **plus every non-program `.cpp/.cc/.cxx` in the same directory**.
- Headers (`.hpp/.h`) are not compiled directly; include them from the program/helper `.cpp` files.
- `target_include_directories` includes the file's directory and `${CMAKE_SOURCE_DIR}/src`, so both `#include "helper.hpp"` and `#include "basics/foo.hpp"` styles can resolve when appropriate.

### Multi-directory / larger project
- Add a `CMakeLists.txt` in that directory. Auto-discovery will `add_subdirectory()` it and skip auto rules inside.
- Use this for projects that need custom libraries, multiple targets, or special build rules.

## `int main(` Detection

- A file is treated as a program if it contains a line matching the regex `int[ \t]+main[ \t]*\(` (configure-time check via `file(STRINGS ... REGEX ...)`).
- **Convention:** write `int main(` on one line. This keeps detection deterministic.

## Complexity Header Block

Every new exercise/solution file should start with this block (see `templates/exercise.cpp`):

```cpp
// Problem:
// Topic / Date:
// Approach (brute -> optimized):
// Time:  O(?)
// Space: O(?)
// Notes:
```

Fill in what you know; use `O(?)` when not yet analyzed.

## Formatting & Style

- `.clang-format`: LLVM base, IndentWidth 4, ColumnLimit 100. **For new code only**; do not reformat existing practice files.
- `.clang-tidy`: conservative checks for new code; never auto-fix existing files.
- `.editorconfig`: 4 spaces for C/C++, LF, final newline.
- Existing practice solutions are preserved as-is unless the owner explicitly requests changes.

## `bits/stdc++.h` and Portability

- **New code:** do not use `<bits/stdc++.h>`. Prefer explicit standard headers.
- **Legacy/existing code:** may include `<bits/stdc++.h>`. CMake prepends `compat/` to the include path **only** when the toolchain does not provide a native `bits/stdc++.h` (MSVC, AppleClang/libc++). On GCC/libstdc++ (Linux, MSYS2 UCRT64), the native header is used.
- **Limitation:** GNU extensions like `<ext/pb_ds/...>` / `__gnu_pbds` are not provided by the shim. Use GCC/libstdc++ for such code.
