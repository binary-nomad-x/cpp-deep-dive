# Systems

Stub for future OS/memory/network experiments.

- **Purpose:** Small, focused experiments in systems programming
- **Typical experiments:** memory alignment, CPU cache locality, process management, threading, synchronization primitives (mutex/atomic), filesystem operations, basic socket communication, serialization, performance benchmarking
- **How to run:** add `.cpp` file(s) with `int main()` in this folder. Same-directory helper `.cpp` files are compiled together with the program (auto-target). For larger experiments, add a `CMakeLists.txt` in this folder.
- **Target naming:** `src/systems/memory/alignment-demo/main.cpp` → target computed from path (e.g., `dsa_systems_memory_alignment-demo_main`)
- **When to use manual CMake:** multiple executables, reusable internal library, tests, platform-specific source selection, custom compile definitions
