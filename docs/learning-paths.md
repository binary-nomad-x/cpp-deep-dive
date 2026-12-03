# Learning Paths

This document maps topics → practice paths → projects so the owner can navigate the repo systematically from C++ fundamentals through systems and database internals.

## Roadmap Overview

| Phase | Focus | Primary Area | Key Folders |
|---|---|---|---|
| **1. C++ Fundamentals** | Syntax, types, I/O, functions, references, basic debugging | `cpp/` (to be added) / `src/basics` | `basics/`, `exercises/misc` |
| **2. STL + Big-O** | `vector`, `string`, `map/set`, iterators, Big-O, choosing containers | `src/dsa` (arrays/strings topics) | `arrays/`, `strings/`, `hashing/`, `sorting/` |
| **3. Core Techniques** | Two pointers, sliding window, prefix sums, binary search, sorting | `src/dsa` (two-pointers, sliding-window, prefix-sum, binary-search) | as above |
| **4. Recursion & Backtracking** | Subsets, permutations, grids, N-Queens, recursive state space | `src/dsa` (recursion, backtracking) | as above |
| **5. Data Structures** | Linked lists, stacks, queues, deque, heap, trees, graphs | `src/dsa` (linked-list, stack-queue, trees, graphs) | as above |
| **6. DP & Greedy** | Memoization, tabulation, state design, exchange arguments | `src/dsa` (dp, greedy) | as above |
| **7. Systems Fundamentals** | Memory layout, stack/heap, alignment, pointers, RAII, CPU/cache | `src/systems` | `systems/` |
| **8. Concurrency** | Threads, mutexes, atomics, parallel algorithms | `src/systems` (to be expanded) | `systems/` |
| **9. Database Internals** | Page layout, buffer pool, B+ Tree, LSM-tree, WAL, MVCC, query execution | `src/projects` (mini-redis → storage-engine) | `projects/mini-redis`, `projects/storage-engine` |
| **10. Distributed Systems** | Replication, Raft, sharding, failure handling, consistency | `src/projects` (distributed-kv-store) | `projects/distributed-kv-store` |

## Weekly Progression (8-week C++/DSA foundation)

| Week | Topic | Folders to practice | Target pattern |
|---|---|---|---|
| **W1** | Syntax & types | `src/basics/` | `basics_01_*`, `basics_02_*` |
| **W2** | STL + Big-O | `src/dsa/arrays/`, `src/dsa/strings/` | `dsa_arrays_*`, `dsa_strings_*` |
| **W3** | Arrays/Strings, two pointers, sliding window | `src/dsa/two-pointers/`, `src/dsa/sliding-window/` | `dsa_two-pointers_*`, `dsa_sliding-window_*` |
| **W4** | Binary search, sorting, comparators | `src/dsa/binary-search/`, `src/dsa/sorting/` | `dsa_binary-search_*`, `dsa_sorting_*` |
| **W5** | Hashing, recursion, backtracking | `src/dsa/hashing/`, `src/dsa/recursion/`, `src/dsa/backtracking/` | `dsa_hashing_*`, `dsa_recursion_*`, `dsa_backtracking_*` |
| **W6** | Linked lists, stacks, queues | `src/dsa/linked-list/`, `src/dsa/stack-queue/` | `dsa_linked-list_*`, `dsa_stack-queue_*` |
| **W7** | Trees, BST, BFS, DFS, graphs | `src/dsa/trees/`, `src/dsa/graphs/` | `dsa_trees_*`, `dsa_graphs_*` |
| **W8** | DP basics, memoization, tabulation | `src/dsa/dp/` | `dsa_dp_*` |

## Project Ladder (maps to `src/projects/`)

| Project | Beginner | Intermediate | Advanced | Suggested path |
|---|---|---|---|---|
| **mini-redis** | TCP server, GET/SET, TTL | Multi-threaded server, persistence | Replication, Lua scripts | `src/projects/mini-redis/main.cpp` → `projects_mini-redis_main` |
| **storage-engine** | Page-based KV store | B+ tree, WAL | MVCC, LSM-tree compaction | `src/projects/storage-engine/main.cpp` → `projects_storage-engine_main` |
| **shell** | `exec` + basic piping | Built-ins + redirection | Job control + signals | `src/projects/shell/main.cpp` → `projects_shell_main` |
| **interpreter** | Expression parser + +/* | Variables + parentheses + precedence | REPL + function calls | `src/projects/interpreter/main.cpp` → `projects_interpreter_main` |
| **distributed-kv-store** | Single-node GET/SET + basic replication | Raft consensus, log replication | Sharding, fault tolerance | `src/projects/kv-store/main.cpp` → `projects_kv-store_main` |

## “Create Anywhere, Run Anywhere” Workflow

### Single-file exercise (preferred)

```bash
# Create the file from template
bash scripts/new.sh dsa/arrays two-sum
# or with explicit src/ prefix:
bash scripts/new.sh src/dsa/arrays two-sum
# PowerShell equivalent:
pwsh -File scripts/new.ps1 dsa/arrays two-sum

# Reconfigure and build
cmake --preset dev
cmake --build --preset dev --target dsa_arrays_two-sum

# Run
bash scripts/run.sh src/dsa/arrays/two-sum.cpp
# or PowerShell:
pwsh -File scripts/run.ps1 src/dsa/arrays/two-sum.cpp
```

### Mini-project folder

```bash
# Create project folder with starter files
bash scripts/new.sh --project projects/mini-redis
# PowerShell:
pwsh -File scripts/new.ps1 --project projects/mini-redis

# Reconfigure and build
cmake --preset dev
cmake --build --preset dev --target projects_mini-redis_main

# Run
./build/dev/bin/projects_mini-redis.exe
# or: bash scripts/run.sh src/projects/mini-redis/main.cpp
```

### Same-folder multi-file demo (no custom CMake needed)

```bash
# Create a folder with main.cpp + helper.cpp + helper.hpp
mkdir -p src/systems/memory/alignment-demo
# Copy or create: main.cpp, layout.hpp, layout.cpp
# Reconfigure and build (auto-target compiles all .cpp in the folder)
cmake --preset dev
cmake --build --preset dev --target dsa_systems_memory_alignment-demo_main

# Run
./build/dev/bin/dsa_systems_memory_alignment-demo.exe
```

## Target Naming Recap

`src/dsa/arrays/two-sum.cpp` → `dsa_arrays_two-sum`
`src/playground/main.cpp` → `playground_main`
`src/exercises/misc/01-missing-number/program.cpp` → `exercises_misc_01_missing_number_program`
`src/dsa/stack-queue/foo.cpp` → `dsa_stack-queue_foo`

The algorithm: path relative to `src/`, strip `.cpp`/`.cc`/`.cxx`, replace non-alnum with `_`, collapse `_+`, trim leading/trailing `_`.

---
For each project, define:
- beginner version
- intermediate version
- advanced version
- suggested folder path
- whether to start single-file, same-folder multi-file, or manual CMake project
- milestones
- what CS concept it teaches
- what "done" means for each milestone