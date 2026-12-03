# Mini Redis

Project stub for a minimal Redis-like TCP key-value store.

- **Goal:** Learn network programming, protocol design, and concurrent data structures in C++
- **Milestones:**
  1. **Beginner:** Single-threaded TCP server with GET/SET commands, TTL/expiration
  2. **Intermediate:** Multi-threaded server with connection pooling, persistence (RDB/AOF basic)
  3. **Advanced:** Replication basics, simple sharding, Lua script support
- **How to run:** 
  - Beginner: `cmake --preset dev && cmake --build --preset dev --target mini-redis_main`
  - Grow your own `CMakeLists.txt` when you need multiple targets or libraries
- **Concepts:** TCP protocol, key-value storage, TTL, threading, non-blocking I/O
- **Target naming:** `src/projects/mini-redis/main.cpp` → target `projects_mini-redis_main`
