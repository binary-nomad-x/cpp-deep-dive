# Interpreter

Project stub for a minimal C++ interpreter (lexer/parser/AST).

- **Goal:** Learn parsing, AST design, and expression evaluation in C++
- **Milestones:**
  1. **Beginner:** Simple expression parser with + and * operators, integer literals
  2. **Intermediate:** Variable support, parentheses, operator precedence, unary minus
  3. **Advanced:** Function calls, multiple statement support, REPL loop, AST dump
- **How to run:** 
  - Beginner: `cmake --preset dev && cmake --build --preset dev --target interpreter_main`
  - Grow your own `CMakeLists.txt` when you need multiple targets or libraries
- **Concepts:** lexer, parser, AST, recursive descent, expression evaluation
- **Target naming:** `src/projects/interpreter/main.cpp` → target `projects_interpreter_main`
