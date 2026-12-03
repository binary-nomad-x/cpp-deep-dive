# Source Inventory

Inventory captured before restructure (Phase 0).

| Path | `main()` | `<bits/stdc++.h>` | GNU pbds/ext | Relative `../` includes |
|---|---:|---:|---:|---|
| `basics/01-welcome-text-on-screen-line.cpp` | yes | no | no | - |
| `basics/02-sum-of-two-numbers.cpp` | yes | no | no | - |
| `basics/03-size-of-fundemental-data-types.cpp` | yes | no | no | - |
| `basics/04-sum-using-variables.cpp` | yes | no | no | - |
| `basics/05-limits-of-integer-types.cpp` | yes | no | no | - |
| `basics/06-primitive-value-limits.cpp` | yes | no | no | - |
| `basics/07-mixed-data-types-and-arithmatic-operators.cpp` | yes | no | no | - |
| `basics/08-overflow-and-underflow-arithmetic.cpp` | yes | no | no | - |
| `basics/09-pre-and-post-increment-and-decrement.cpp` | yes | no | no | - |
| `basics/10-output-formatting-example.cpp` | yes | no | no | - |
| `basics/11-results-of-specific-operations.cpp` | yes | no | no | - |
| `basics/12-add-two-numbers-from-keyboard.cpp` | yes | no | no | - |
| `basics/13-swap-two-numbers.cpp` | yes | no | no | - |
| `basics/14-volume-of-sphere.cpp` | yes | no | no | - |
| `basics/15-volume-of-cube.cpp` | yes | no | no | - |
| `basics/16-volume-of-cylinder.cpp` | yes | no | no | - |
| `basics/17-area-and-perimeter-of-rectangle.cpp` | yes | no | no | - |
| `basics/18-triangle-area-using-herons-formula.cpp` | yes | no | no | - |
| `basics/19-area-and-circumference-of-circle.cpp` | yes | no | no | - |
| `basics/20-celsius-to-fahrenheit-conversion.cpp` | yes | no | no | - |
| `basics/21-fahrenheit-to-celsius.cpp` | yes | no | no | - |
| `basics/22-third-angle-of-triangle.cpp` | yes | no | no | - |
| `basics/23-kilometers-to-miles-conversion.cpp` | yes | no | no | - |
| `basics/24-kelvin-fahrenheit-conversion.cpp` | yes | no | no | - |
| `basics/25-fahrenheit-to-kelvin-conversion.cpp` | yes | no | no | - |
| `basics/26-celsius-to-kelvin-conversion.cpp` | yes | no | no | - |
| `basics/27-scalene-triangle-area-calculation.cpp` | yes | no | no | - |
| `basics/28-quotient-and-remainder.cpp` | yes | no | no | - |
| `basics/29-total-and-average-of-four-numbers.cpp` | yes | no | no | - |
| `basics/30-rectangular-pattern-of-single-digit.cpp` | yes | no | no | - |
| `basics/31-check-number-sign-positive-negative-zero.cpp` | yes | no | no | - |
| `basics/32-divide-two-numbers-print-quotient.cpp` | yes | no | no | - |
| `exercises/misc/01-missing-number/program.cpp` | yes | no | no | - |
| `exercises/misc/02-two-sum/solution.cpp` | yes | no | no | - |
| `exercises/misc/03-fizz-buzz/solution.cpp` | yes | no | no | - |
| `exercises/misc/04-valid-parentheses/solution.cpp` | yes | no | no | - |
| `exercises/misc/05-longest-substring/solution.cpp` | yes | no | no | - |
| `exercises/misc/06-container-with-most-water/solution.cpp` | yes | no | no | - |
| `exercises/misc/07-trapping-rain-water/solution.cpp` | yes | no | no | - |
| `exercises/misc/08-longest-consecutive-sequence/WithVectorSolution.cpp` | yes | no | no | - |
| `exercises/misc/08-longest-consecutive-sequence/WithoutVectorSolution.cpp` | yes | no | no | - |
| `kirch-prinz/sample.cpp` | yes | no | no | - |
| `main.cpp` | yes | no | no | - |

**Totals:** 43 source files, 43 with `main()`.

## Unclassified item classification

| Item | Type | Evidence | Decision |
|---|---|---|---|
| `kirch-prinz/` | Owner practice code | Single `sample.cpp`, no `.git`, no LICENSE, no third-party README; personal learning comments (`current page: 32`) | `git mv` to `src/kirch-prinz/` during Phase 2 |
| `using-cpp-for-game-programming.md` | Owner notes (root markdown file, not a directory) | Single markdown file, no third-party license markers; owner learning notes | Move to `docs/using-cpp-for-game-programming.md` during Phase 2 (content preserved verbatim) |

## Notes

- No source files use `<bits/stdc++.h>` or GNU pbds extensions.
- No relative `../` include patterns were found.
- `exercises/gen/problem-*/*.md` files are problem statements (not compiled sources); they remain with their content untouched.
