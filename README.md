# learning-cpp

A portable, editor-agnostic C++ learning monorepo for a backend engineer building a second identity in **systems / database engineering**. CMake is the single source of truth; the same project opens, autocompletes, builds, runs, and debugs in **CLion, VS Code, Zed, and a plain terminal** on **Windows, macOS, and Linux**.

## What this repo is

- **Purpose:** personal C++/DSA/systems learning lab (not a framework, not a package).
- **Focus:** C++20 fundamentals, DSA practice, and a long-term path toward database/systems internals.
- **Rule:** existing practice solutions are preserved; the build system adapts to the code.

## Repository structure

```text
learning-cpp/
├── CMakeLists.txt              # thin root: project() + cmake/AutoTargets.cmake
├── CMakePresets.json           # dev / release / asan (shared)
├── cmake/AutoTargets.cmake     # auto-discovers int main() targets under src/
├── compat/bits/stdc++.h        # portability shim (used only when native header missing)
├── src/
│   ├── basics/                 # migrated practice code (content preserved)
│   ├── exercises/              # migrated practice code + statements
│   ├── kirch-prinz/            # migrated practice code (content preserved)
│   ├── playground/             # scratchpad (main.cpp)
│   ├── dsa/                    # topic stubs (arrays, strings, ..., dp)
│   ├── systems/                # systems experiments stub
│   └── projects/               # project stubs (mini-redis, storage-engine, ...)
├── references/                 # third-party/reference material (read-only, excluded)
├── templates/exercise.cpp      # new exercise template (complexity header)
├── scripts/                    # run/build-current/new (.sh + .ps1)
├── docs/                       # roadmap, setup, conventions, info, reports
├── .vscode/                    # shared VS Code config (clangd + CMake Tools)
├── .zed/                       # shared Zed config
├── .clang-format  .clang-tidy  .editorconfig  .gitattributes
├── AGENTS.md                   # operating manual for future AI agents
└── build/                      # generated (gitignored)
```

## Prerequisites

Core toolchain: **CMake >= 3.28**, **Ninja**, a **C++20 compiler**, and **clangd** (for VS Code/Zed).

| OS | Install (example) | Notes |
|---|---|---|
| **Windows (MSYS2 UCRT64, recommended)** | Install MSYS2, then `pacman -S --needed mingw-w64-ucrt-x86_64-toolchain mingw-w64-ucrt-x86_64-cmake mingw-w64-ucrt-x86_64-ninja mingw-w64-ucrt-x86_64-clang-tools-extra git` | GCC/libstdc++ gives native `<bits/stdc++.h>` and `__gnu_pbds` support. |
| **Windows (MSVC)** | Visual Studio Build Tools (C++), LLVM (clangd), Ninja | `compat/bits/stdc++.h` shim auto-used if missing; `__gnu_pbds` not available. |
| **macOS** | `xcode-select --install` then `brew install cmake ninja llvm` | Add LLVM to PATH for clangd; AppleClang uses shim for `bits/stdc++.h`. |
| **Linux (Debian/Ubuntu)** | `sudo apt install build-essential cmake ninja-build clangd git` | Native GCC/libstdc++ recommended. |

See [docs/setup.md](docs/setup.md) for details and troubleshooting.

## Quickstart (terminal)

```bash
# Configure + build everything (dev preset)
cmake --preset dev
cmake --build --preset dev

# Build one target
cmake --build --preset dev --target basics_01_welcome_text_on_screen_line

# Run a file (builds target if needed)
bash scripts/run.sh src/basics/01-welcome-text-on-screen-line.cpp
# Windows PowerShell:
# pwsh -File scripts/run.ps1 src/basics/01-welcome-text-on-screen-line.cpp
```

Executables are placed in `build/dev/bin/`.

## Quickstart by editor

### CLion
- Open the repository folder. CLion detects `CMakeLists.txt` and `CMakePresets.json` natively.
- Select the `dev` preset/profile, build, and run/debug any discovered target.
- No repo-specific CLion config is required; `.idea/` stays local/ignored.

### VS Code
1. Install recommended extensions: `llvm-vs-code-extensions.vscode-clangd`, `ms-vscode.cmake-tools`, `vadimcn.vscode-lldb`, `twxs.cmake` (workspace also marks `ms-vscode.cpptools` unwanted).
2. Open the folder; CMake Tools uses presets (`cmake.useCMakePresets=always`).
3. Configure/build: run **CMake: Configure** / **CMake: Build** or use tasks. `compile_commands.json` is copied to the repo root for clangd.
4. Run/debug: use **Run current file** task, or debug the active CMake target via the CodeLLDB launch config (`${command:cmake.launchTargetPath}`).

### Zed
1. Open the repository folder. Zed uses clangd via `compile_commands.json` at repo root; run `cmake --preset dev && cmake --build --preset dev` once if needed.
2. Use tasks: **Run current file** / **Run current file (PowerShell)**, **CMake: configure (dev)**, **CMake: build all (dev)**.
3. Debug: use `.zed/debug.json` (CodeLLDB). It builds the current file via `scripts/build-current.*` and launches `build/dev/current(.exe)`.

### Plain terminal / any editor
- Configure: `cmake --preset dev`
- Build all: `cmake --build --preset dev`
- Run any source file: `scripts/run.sh <file.cpp>` or `scripts/run.ps1 <file.cpp>`

## Add a new exercise in 30 seconds

### Single-file exercise
1. Create the file from template:
   ```bash
   bash scripts/new.sh dsa/arrays two-sum
   # or: pwsh -File scripts/new.ps1 dsa/arrays two-sum
   ```
   This creates `src/dsa/arrays/two-sum.cpp` with the complexity header block.
2. Write your solution (include `int main(` on one line).
3. Reconfigure/build and run:
   ```bash
   cmake --preset dev
   cmake --build --preset dev --target dsa_arrays_two_sum
   bash scripts/run.sh src/dsa/arrays/two-sum.cpp
   ```

**Resulting target name:** `dsa_arrays_two_sum` (path relative to `src`, extension stripped, non-alnum -> `_`).

### Multi-file folder (helpers + headers)
1. Create a folder, e.g. `src/dsa/graphs/bfs-demo/`.
2. Add `main.cpp` (contains `int main(`) and helper files like `graph.cpp` / `graph.hpp` in the same folder.
3. Reconfigure/build. The auto-target for `main.cpp` compiles `main.cpp` plus other non-program `.cpp` files in that same directory.

**Example resulting target:** `src/dsa/graphs/bfs-demo/main.cpp` -> `dsa_graphs_bfs_demo_main`.

For larger multi-directory projects with custom build rules, add a `CMakeLists.txt` in that directory (auto-discovery will hand off to it).

## Troubleshooting

| Problem | Fix |
|---|---|
| No autocomplete / red squiggles in VS Code or Zed | Run `cmake --preset dev && cmake --build --preset dev` to generate root `compile_commands.json`. Make sure clangd is installed and C/C++ IntelliSense is disabled in VS Code. |
| `ninja` not found | Install Ninja and ensure it is on PATH (see [docs/setup.md](docs/setup.md)). |
| `bits/stdc++.h` not found on MSVC/macOS | The repo auto-adds `compat/bits/stdc++.h` when the native header is missing. Reconfigure. Prefer standard headers in new code. |
| `__gnu_pbds` / `<ext/pb_ds/...>` errors | Requires GCC/libstdc++ (Linux or MSYS2 UCRT64). Not provided by the compat shim. |
| clangd can't find system headers (MSYS2/Windows) | Ensure clangd uses the same toolchain; add a local `--query-driver` clangd argument if needed (do not hardcode machine paths in shared config). |
| New file not appearing as a target | Re-configure: `cmake --preset dev`. `CONFIGURE_DEPENDS` helps, but reconfigure is reliable. |
| Stale root `compile_commands.json` | Rebuild dev: `cmake --build --preset dev` (build copies fresh DB to repo root). |
| Script says "file must be under src/" | Pass a source file under `src/` (or use an absolute path inside `src/`). |

## Docs

- [docs/setup.md](docs/setup.md) - per-OS toolchain setup
- [docs/conventions.md](docs/conventions.md) - naming, layout, complexity header, formatting
- [docs/roadmap.md](docs/roadmap.md) - learning roadmap and project ladder
- [docs/info.md](docs/info.md) - original C++ build/run/debug notes (moved verbatim)
- [docs/inventory.md](docs/inventory.md) - pre-migration source inventory
- [AGENTS.md](AGENTS.md) - operating manual for future AI agents

## License

No `LICENSE` file is currently included. Before publishing broadly, choose and add a license (MIT, Apache-2.0, GPL-3.0, etc.) that matches your intent.
