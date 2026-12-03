# Storage Engine

Project stub for a minimal C++ storage engine.

- **Goal:** Learn storage layout, B+ trees, WAL, and MVCC concepts
- **Milestones:**
  1. **Beginner:** Page-based storage, simple key-value read/write
  2. **Intermediate:** B+ tree insertion/search, write-ahead log (WAL)
  3. **Advanced:** MVCC, LSM-tree compaction, range queries
- **How to run:** 
  - Beginner: `cmake --preset dev && cmake --build --preset dev --target storage-engine_main`
  - Grow your own `CMakeLists.txt` when you need multiple targets or libraries
- **Concepts:** page layout, B+ tree, WAL, MVCC, LSM-tree
- **Target naming:** `src/projects/storage-engine/main.cpp` → target `projects_storage-engine_main`
