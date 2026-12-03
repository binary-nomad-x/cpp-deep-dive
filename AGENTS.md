# C++ Workspace Rules (Agent Operating Manual)

This repository is a portable, editor-agnostic C++ learning monorepo. It is used by a backend engineer (PHP/Laravel/SQL) learning modern C++ as a second identity with focus on DSA first, then systems/database internals.

## Repository Map

- `CMakeLists.txt`, `CMakePresets.json`: CMake as the single source of truth. Presets: `dev`, `release`, `asan` (non-Windows).
- `cmake/AutoTargets.cmake`: auto-discovers runnable targets under the scan root (`src/` when present, else repo root for legacy bootstrap). Detected `.cpp/.cc/.cxx` files with `int main(` become executables.
- `compat/bits/stdc++.h`: injected include-path shim only when the toolchain lacks a native `bits/stdc++.h` (MSVC/AppleClang). GNU extensions such as `__gnu_pbds` still require GCC/libstdc++ (Linux or MSYS2 UCRT64).
- `src/basics/`, `src/exercises/`, `src/kirch-prinz/`: migrated owner practice code (contents never rewritten by agents except explicit user request).
- `src/playground/main.cpp`: scratchpad target.
- `src/dsa/`, `src/systems/`, `src/projects/`: topic/project stubs (README + `.gitkeep`) for the owner to fill.
- `templates/exercise.cpp`: new exercise template with complexity header block.
- `scripts/`: `run`, `build-current`, `new` (each `.sh` and `.ps1`).
- `docs/`: `roadmap.md`, `setup.md`, `conventions.md`, `info.md`, and reports.
- `references/`: third-party/reference material (read-only, excluded from auto-target scanning).
- `build/` and `cmake-build-*`: generated output; never commit.

## Golden Rules (do not violate)

1. **Never rewrite or reformat existing practice solutions** unless the user explicitly asks. Do not run formatters/fixers on pre-existing files. Relocation via `git mv` is allowed; content changes to existing `.cpp/.cc/.cxx/.h/.hpp/.tpp/.inl` are not.
2. **New code:** C++20, standard headers only. Do **not** use `<bits/stdc++.h>` in new code; the portability shim exists only for legacy builds where unavoidable.
3. **Every new exercise file must include the complexity header block** (see `templates/exercise.cpp` and `docs/conventions.md`). If the problem is not solved yet, use `O(?)`.
4. **Helpers live next to their program** (same directory). For multi-file programs in one directory, helpers are `.cpp/.hpp` in that folder and the auto-target includes other `.cpp` in the same directory together with each `main()` file (see `cmake/AutoTargets.cmake`).
5. **Larger multi-directory projects:** add a directory with its own `CMakeLists.txt`; the auto-discovery skips into it (manual escape hatch). Do not force every project into a single file.
6. No `-Werror` / `/WX`. Warnings are tolerated; do not "fix" existing code to silence warnings unless explicitly asked.
7. No mandatory third-party dependencies. Core toolchain is CMake >= 3.28, a C++20 compiler, and Ninja.
8. Cross-platform: prefer CMake + presets. Do not add platform-specific hacks without documenting them.
9. Nothing is deleted by default. Unclassified items must be reported, not removed.

## Exact Commands

Run from the repository root:

- Configure (dev): `cmake --preset dev`
- Build all (dev): `cmake --build --preset dev`
- Build one target: `cmake --build --preset dev --target <target_name>`
- List targets (after configure): inspect `build/dev/CMakeFiles/TargetDirectories.txt` or use `cmake --build --preset dev --target help` (generator-dependent)
- Run a file (script): `bash scripts/run.sh <file.cpp> [args...]` or `pwsh -File scripts/run.ps1 <file.cpp> [args...]`
- Build current file for debugging (script): `bash scripts/build-current.sh <file.cpp>` or `pwsh -File scripts/build-current.ps1 <file.cpp>`
- New exercise from template: `bash scripts/new.sh <dir> <name>` or `pwsh -File scripts/new.ps1 <dir> <name>` (creates `src/<dir>/<name>.cpp`)
- Release build: `cmake --preset release && cmake --build --preset release`
- ASan build (non-Windows): `cmake --preset asan && cmake --build --preset asan`

Notes:
- On Windows, prefer running scripts via `pwsh -File ...` or use a POSIX shell that matches your setup (Git Bash/MSYS2). The scripts are written to be portable in intent.
- If `build/dev` is missing, the run/build-current scripts will configure `dev` automatically.

## Target Naming Algorithm (must match `cmake/AutoTargets.cmake`)

- Scan root is `src/` (if present). The relative path is computed from that scan root.
- Take the relative path of the source file, strip the extension (`.cpp`, `.cc`, `.cxx`).
- Replace every character that is not `[A-Za-z0-9]` with `_`.
- Collapse repeated underscores and trim leading/trailing underscores.
- Example: `src/basics/01-welcome-text-on-screen-line.cpp` -> `basics_01_welcome_text_on_screen_line`
- Example: `src/playground/main.cpp` -> `playground_main`
- Example: `src/dsa/arrays/two_sum.cpp` -> `dsa_arrays_two_sum`
- Collision of computed names is a hard configure error.

## Exclusions

- Do not add or modify targets inside `references/` via auto-discovery (treat as read-only).
- Do not commit `build/`, `build/dev/`, `build/release/`, `cmake-build-*/`, `out/`, `.cache/`, `compile_commands.json` (root), or editor machine state.
- `CMakeUserPresets.json` is local and gitignored.

## Verification Duty

Any change to the build system, scripts, docs, or editor configs must leave the project buildable:

1. `cmake --preset dev`
2. `cmake --build --preset dev`

If a change would require editing existing practice source files to compile, stop and record the constraint violation risk in your notes/report instead of editing those files.

## Commit Conventions

- No build artifacts or editor cache files.
- Small, focused commits (e.g. `build: ...`, `refactor: ...`, `docs: ...`, `chore: ...`).
- Use `git mv` for relocations so history follows moves.
- Do not amend commits that are already pushed unless the user explicitly asks.

## Workflow for Agents

1. **Read the current state**: Check `AGENTS.md`, `README.md`, `docs/conventions.md`, `docs/roadmap.md`, `cmake/AutoTargets.cmake`, scripts, templates, and editor configs before making any changes.
2. **Never rewrite practice sources**: If a target fails to build, relax per-target flags or exclude+document — never edit the source file.
3. **Prefer documented mechanisms**: Use the preset system, the auto-target discovery, and the shared scripts. Do not hardcode local paths.
4. **New exercises**: Use `scripts/new.sh` / `scripts/new.ps1` with the template in `templates/exercise.cpp`. Ensure the new file has the complexity header block.
5. **New projects**: Use `scripts/new.sh --project` / `scripts/new.ps1 --project` for folder starter structures, or create a manual `CMakeLists.txt` in the folder for larger projects.
6. **Verification**: After any change, run `cmake --preset dev && cmake --build --preset dev`. If the build is not green, stop and record the issue.
7. **Path handling**: Scripts accept paths with or without `src/` prefix, forward slashes on Windows, and absolute paths inside `src/`. Reject paths outside `src/` with a helpful message.