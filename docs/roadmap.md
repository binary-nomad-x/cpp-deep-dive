# Roadmap

## Vision

Web development remains the profession; systems engineering is the deep second skill. This repository is the learning lab for that transition - from backend engineering into **Database & Systems Engineering**, with C++/C and DSA as the foundation.

## 3-Year Arc

| Year | Focus | Outcomes |
|---|---|---|
| **Year 1 - Foundations** | C++/C, DSA, memory, computer architecture, OS basics, networking basics | Comfortable implementing core data structures/algorithms, understanding memory/layout/costs, writing clean C++20 practice code |
| **Year 2 - Systems** | DB internals, compilers/interpreters, concurrency, distributed systems, Rust (selectively) | Build small systems projects, read/understand real systems code, reason about correctness and performance |
| **Year 3 - Advanced** | Storage engines, query optimizers, distributed databases, performance engineering | Implement meaningful subsystems (storage, indexing, replication basics), profile/optimize, contribute to serious systems projects |

## 8-Week C++/DSA Plan (45-60 min/day, 5-6 days/week)

| Week | Theme | Key Topics |
|---|---|---|
| **W1** | Fundamentals | syntax, types, I/O, control flow, functions, references, basic debugging |
| **W2** | STL + Complexity | `vector`, `string`, `map/set`, iterators, Big-O, choosing containers |
| **W3** | Arrays/Strings | two pointers, sliding window, prefix sums, in-place updates |
| **W4** | Searching/Sorting | binary search, `lower_bound`/`upper_bound`, comparators, sorting patterns |
| **W5** | Hashing/Recursion/Backtracking | hash maps/sets, recursion tree, subsets/permutations, pruning |
| **W6** | Linked Lists/Stacks/Queues | pointers/references, monotonic stack, priority queue, BFS queue patterns |
| **W7** | Trees/BST/BFS/DFS/Graphs | traversals, BST properties, graph representation, BFS/DFS basics |
| **W8** | DP Basics | memoization, tabulation, state definition, 1D/knapsack-style starter problems |

## Resources

### C++ / DSA
- [learncpp.com](https://www.learncpp.com/) - primary C++ reference/tutorial
- [NeetCode Roadmap](https://neetcode.io/roadmap) - structured problem roadmap
- [CSES Problem Set](https://cses.fi/problemset/) - structured practice
- [USACO Guide](https://usaco.guide/) - guided topic progression
- [cppreference.com](https://en.cppreference.com/) - language/library reference

### Systems
- *Computer Systems: A Programmer's Perspective* (CS:APP)
- [OSTEP](https://pages.cs.wisc.edu/~remzi/OSTEP/) (free)
- [MIT 6.5840 / Distributed Systems](https://pdos.csail.mit.edu/6.824/)
- [Crafting Interpreters](https://craftinginterpreters.com/) (free)
- [CMU 15-445/645 Database Systems](https://15445.courses.cs.cmu.edu/)

## Project Ladder (maps to `src/projects/`)

1. **mini-redis** - TCP server, simple protocol, key operations, TTL/expiration
2. **storage-engine** - pages, B+tree, WAL, basic MVCC concepts
3. **shell** - process spawning, pipes, signals, basic job control
4. **interpreter** - lexer/parser/AST/evaluator (Crafting Interpreters-inspired)
5. **distributed-kv-store** - replication, consensus basics (Raft), failure handling

Start small, keep each project buildable, and document design decisions in the project folder.

## Daily Method (45-60 min)

- **15 min** - concept/reading (one focused topic)
- **35 min** - problem solving / implementation
- **10 min** - write complexity, edge cases, and what to revisit

For every problem, answer four questions:
1. What is the brute force?
2. What is the time complexity?
3. What is the space complexity?
4. What is the optimization / invariant?

**Ratio:** 20% learning / 60% solving / 20% fundamentals review.

**Quality rule:** aim for 100 deeply solved problems, not 500 copied solutions. Re-solve unsolved problems the next day without looking.

## First 10 Problems

1. Two Sum
2. Contains Duplicate
3. Valid Anagram
4. Best Time to Buy and Sell Stock
5. Valid Palindrome
6. Binary Search
7. Merge Sorted Array
8. Move Zeroes
9. Maximum Subarray
10. Longest Substring Without Repeating Characters

## Platforms

- **LeetCode**: 2-3 Easy + 2 Medium/week (consistency over volume)
- **CSES**: structured topic practice
- **NeetCode**: explanations and roadmap sequencing
- **Codeforces**: 800-1000 later for speed/implementation discipline
