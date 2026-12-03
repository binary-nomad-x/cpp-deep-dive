# Shell

Project stub for a minimal C++ shell.

- **Goal:** Learn process management, pipes, signals, and basic job control
- **Milestones:**
  1. **Beginner:** Command execution with `exec`, basic piping (`|`)
  2. **Intermediate:** Built-in commands (`cd`, `exit`, `echo`), input/output redirection (`>`, `<`)
  3. **Advanced:** Job control (`fg`, `bg`), signal handling (SIGINT, SIGTERM), command history
- **How to run:** 
  - Beginner: `cmake --preset dev && cmake --build --preset dev --target shell_main`
  - Grow your own `CMakeLists.txt` when you need multiple targets or libraries
- **Concepts:** process spawning, pipes, signals, foreground/background, redirection
- **Target naming:** `src/projects/shell/main.cpp` → target `projects_shell_main`
