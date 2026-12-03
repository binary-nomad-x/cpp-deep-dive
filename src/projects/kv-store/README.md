# Distributed KV Store

Project stub for a distributed key-value store.

- **Goal:** Learn replication, consensus, and distributed systems fundamentals
- **Milestones:**
  1. **Beginner:** Single-node KV store with GET/SET, basic replication
  2. **Intermediate:** Raft consensus, log replication, leader election
  3. **Advanced:** Sharding, fault tolerance, cluster management
- **How to run:** 
  - Beginner: `cmake --preset dev && cmake --build --preset dev --target distributed-kv-store_main`
  - Grow your own `CMakeLists.txt` when you need multiple targets or libraries
- **Concepts:** replication, Raft, consensus, distributed systems, fault tolerance
- **Target naming:** `src/projects/kv-store/main.cpp` → target `projects_kv-store_main`
