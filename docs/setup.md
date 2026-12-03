# Setup Guide

This repository targets a portable C++20 workflow: **CMake + Ninja + a C++20 compiler + clangd**. CMake is the single source of truth; editors consume the same presets and the generated `compile_commands.json`.

## Prerequisites (all platforms)

- **CMake >= 3.28**
- **Ninja** (required by the shared presets)
- **C++20 compiler**: GCC 13+/Clang 16+/MSVC 19.3x+ (recent toolchains recommended)
- **clangd** (for VS Code/Zed IntelliSense; CLion has its own engine)
- **Git**

Optional but useful: `lldb`/CodeLLDB for debugging, `clang-format`, `clang-tidy`.

## Windows

### Option A - MSYS2 UCRT64 (recommended for GCC/libstdc++)
1. Install [MSYS2](https://www.msys2.org/) and open the **MSYS2 UCRT64** shell.
2. Install tools:
   ```bash
   pacman -Syu
   pacman -S --needed mingw-w64-ucrt-x86_64-toolchain mingw-w64-ucrt-x86_64-cmake \
     mingw-w64-ucrt-x86_64-ninja mingw-w64-ucrt-x86_64-clang-tools-extra git
   ```
3. Ensure `C:\msys64\ucrt64\bin` is on your PATH (or run from the UCRT64 shell).
4. Verify:
   ```bash
   g++ --version
   cmake --version
   ninja --version
   clangd --version
   ```

**Why UCRT64:** provides GCC/libstdc++, so `<bits/stdc++.h>` and GNU extensions like `__gnu_pbds` are available natively.

### Option B - MSVC + LLVM/clangd + Ninja
1. Install **Visual Studio Build Tools** (or VS) with “Desktop development with C++”.
2. Install **LLVM** (for `clangd`) and **Ninja** (or use VS-bundled tools).
3. Open a “Developer PowerShell/Command Prompt for VS” so `cl.exe` is on PATH.
4. Configure with CMake presets or a `CMakeUserPresets.json` override if you need a specific generator/toolchain.

**Note:** MSVC does not ship `<bits/stdc++.h>`. This repo includes a compatibility shim in `compat/` that is added automatically when the native header is missing. It does **not** provide `__gnu_pbds` or other GNU extensions.

## macOS

1. Install Xcode Command Line Tools:
   ```bash
   xcode-select --install
   ```
2. Install tools via Homebrew:
   ```bash
   brew install cmake ninja llvm
   ```
3. Add LLVM to PATH if needed (for `clangd`):
   ```bash
   echo 'export PATH="$(brew --prefix llvm)/bin:$PATH"' >> ~/.zshrc
   ```
4. Verify:
   ```bash
   clang++ --version
   cmake --version
   ninja --version
   clangd --version
   ```

**Note:** AppleClang/libc++ does not ship `<bits/stdc++.h>`; the `compat/` shim is used automatically. `__gnu_pbds` requires GCC/libstdc++.

## Linux (Debian/Ubuntu)

```bash
sudo apt update
sudo apt install build-essential cmake ninja-build clangd git
```

Verify:
```bash
g++ --version
cmake --version
ninja --version
clangd --version
```

## First Configure and Build

From the repository root:

```bash
cmake --preset dev
cmake --build --preset dev
```

This generates build output in `build/dev/`, places executables in `build/dev/bin/`, and copies `compile_commands.json` to the repository root for clangd-based editors.

## Per-Machine Overrides (`CMakeUserPresets.json`)

`CMakeUserPresets.json` is gitignored. Use it for local machine differences (different compiler path, generator, or cache variables) without editing shared `CMakePresets.json`.

Example:

```json
{
  "version": 8,
  "configurePresets": [
    {
      "name": "my-local-dev",
      "inherits": "dev",
      "cacheVariables": {
        "CMAKE_CXX_COMPILER": "/path/to/g++"
      }
    }
  ]
}
```

## Troubleshooting

- **`ninja: not found` / CMake cannot find Ninja**: install Ninja and ensure it is on PATH. On Windows, prefer MSYS2 UCRT64 or install Ninja via winget/choco and restart the shell.
- **No autocomplete in VS Code/Zed**: run `cmake --preset dev && cmake --build --preset dev` once to generate `compile_commands.json` at repo root. Confirm clangd is installed and VS Code C/C++ IntelliSense is disabled.
- **`bits/stdc++.h` not found**: use GCC/libstdc++ (MSYS2 UCRT64 or Linux) for native support, or rely on the repo `compat/` shim (auto-added when missing). The shim does not provide GNU extensions.
- **`__gnu_pbds` / `<ext/pb_ds/...>` errors**: these require GCC/libstdc++. Use Linux or MSYS2 UCRT64; MSVC/AppleClang are not compatible.
- **clangd can't find system headers (MSYS2/Windows)**: make sure clangd sees the same compiler environment. You may need `--query-driver` in clangd args pointing to your compiler (set locally, do not hardcode machine-specific paths in shared config), e.g. in user settings.
- **New `.cpp` not appearing as a target**: re-configure (`cmake --preset dev`). CMake uses `CONFIGURE_DEPENDS` globs, but reconfigure is the reliable trigger.
- **Stale root `compile_commands.json`**: rebuild the `dev` preset; the build copies the fresh DB to repo root.
- **ASan preset unavailable on Windows**: the shared `asan` preset is conditioned for non-Windows hosts. MSVC users can configure ASan manually via `CMakeUserPresets.json` and MSVC sanitizers.

## Clean-room Rebuild

```bash
# delete generated output only
rm -rf build compile_commands.json   # bash
# PowerShell: Remove-Item -Recurse -Force build; Remove-Item -Force compile_commands.json -ErrorAction SilentlyContinue
cmake --preset dev
cmake --build --preset dev
```
