# Restructure Report

## Summary

- Branch: `chore/repo-restructure`
- Baseline commit: `dac0190` (`chore: baseline - update gitignore and add source inventory`)
- Clean-room verification: `cmake --preset dev && cmake --build --preset dev` **PASS** (43/43 targets)
- Target parity: inventory `main()` count = **43**, discovered/generated = **43**
- Rename integrity: `git diff -M100% --name-status dac0190..HEAD -- '*.cpp' '*.cc' '*.cxx' '*.h' '*.hpp' '*.tpp' '*.inl'` shows only `R100` for pre-existing practice sources; new files are `compat/bits/stdc++.h` and `templates/exercise.cpp`.

## Final Tree (2 levels, excluding generated/cache dirs)

```text
learning-cpp/
├── .clang-format
├── .clang-tidy
├── .editorconfig
├── .gitattributes
├── .gitignore
├── AGENTS.md
├── CMakeLists.txt
├── CMakePresets.json
├── README.md
├── .vscode/
│   ├── extensions.json
│   ├── launch.json
│   ├── settings.json
│   └── tasks.json
├── .zed/
│   ├── debug.json
│   ├── settings.json
│   └── tasks.json
├── cmake/
│   └── AutoTargets.cmake
├── compat/
│   └── bits/stdc++.h
├── docs/
│   ├── conventions.md
│   ├── info.md
│   ├── inventory.md
│   ├── restructure-report.md
│   ├── roadmap.md
│   ├── setup.md
│   └── using-cpp-for-game-programming.md
├── references/
│   ├── .gitkeep
│   └── README.md
├── scripts/
│   ├── build-current.ps1
│   ├── build-current.sh
│   ├── new.ps1
│   ├── new.sh
│   ├── run.ps1
│   └── run.sh
├── src/
│   ├── basics/
│   ├── dsa/
│   ├── exercises/
│   ├── kirch-prinz/
│   ├── playground/
│   ├── projects/
│   └── systems/
└── templates/
    └── exercise.cpp
```

Generated (gitignored, not committed): `build/`, `compile_commands.json`, `cmake-build-*/`, `.cache/`.

## Target Table

| Target | Source | Build |
|---|---|---:|
| `basics_01_welcome_text_on_screen_line` | `src/basics/01-welcome-text-on-screen-line.cpp` | OK |
| `basics_02_sum_of_two_numbers` | `src/basics/02-sum-of-two-numbers.cpp` | OK |
| `basics_03_size_of_fundemental_data_types` | `src/basics/03-size-of-fundemental-data-types.cpp` | OK |
| `basics_04_sum_using_variables` | `src/basics/04-sum-using-variables.cpp` | OK |
| `basics_05_limits_of_integer_types` | `src/basics/05-limits-of-integer-types.cpp` | OK |
| `basics_06_primitive_value_limits` | `src/basics/06-primitive-value-limits.cpp` | OK |
| `basics_07_mixed_data_types_and_arithmatic_operators` | `src/basics/07-mixed-data-types-and-arithmatic-operators.cpp` | OK |
| `basics_08_overflow_and_underflow_arithmetic` | `src/basics/08-overflow-and-underflow-arithmetic.cpp` | OK |
| `basics_09_pre_and_post_increment_and_decrement` | `src/basics/09-pre-and-post-increment-and-decrement.cpp` | OK |
| `basics_10_output_formatting_example` | `src/basics/10-output-formatting-example.cpp` | OK |
| `basics_11_results_of_specific_operations` | `src/basics/11-results-of-specific-operations.cpp` | OK |
| `basics_12_add_two_numbers_from_keyboard` | `src/basics/12-add-two-numbers-from-keyboard.cpp` | OK |
| `basics_13_swap_two_numbers` | `src/basics/13-swap-two-numbers.cpp` | OK |
| `basics_14_volume_of_sphere` | `src/basics/14-volume-of-sphere.cpp` | OK |
| `basics_15_volume_of_cube` | `src/basics/15-volume-of-cube.cpp` | OK |
| `basics_16_volume_of_cylinder` | `src/basics/16-volume-of-cylinder.cpp` | OK |
| `basics_17_area_and_perimeter_of_rectangle` | `src/basics/17-area-and-perimeter-of-rectangle.cpp` | OK |
| `basics_18_triangle_area_using_herons_formula` | `src/basics/18-triangle-area-using-herons-formula.cpp` | OK |
| `basics_19_area_and_circumference_of_circle` | `src/basics/19-area-and-circumference-of-circle.cpp` | OK |
| `basics_20_celsius_to_fahrenheit_conversion` | `src/basics/20-celsius-to-fahrenheit-conversion.cpp` | OK |
| `basics_21_fahrenheit_to_celsius` | `src/basics/21-fahrenheit-to-celsius.cpp` | OK |
| `basics_22_third_angle_of_triangle` | `src/basics/22-third-angle-of-triangle.cpp` | OK |
| `basics_23_kilometers_to_miles_conversion` | `src/basics/23-kilometers-to-miles-conversion.cpp` | OK |
| `basics_24_kelvin_fahrenheit_conversion` | `src/basics/24-kelvin-fahrenheit-conversion.cpp` | OK |
| `basics_25_fahrenheit_to_kelvin_conversion` | `src/basics/25-fahrenheit-to-kelvin-conversion.cpp` | OK |
| `basics_26_celsius_to_kelvin_conversion` | `src/basics/26-celsius-to-kelvin-conversion.cpp` | OK |
| `basics_27_scalene_triangle_area_calculation` | `src/basics/27-scalene-triangle-area-calculation.cpp` | OK |
| `basics_28_quotient_and_remainder` | `src/basics/28-quotient-and-remainder.cpp` | OK |
| `basics_29_total_and_average_of_four_numbers` | `src/basics/29-total-and-average-of-four-numbers.cpp` | OK |
| `basics_30_rectangular_pattern_of_single_digit` | `src/basics/30-rectangular-pattern-of-single-digit.cpp` | OK |
| `basics_31_check_number_sign_positive_negative_zero` | `src/basics/31-check-number-sign-positive-negative-zero.cpp` | OK |
| `basics_32_divide_two_numbers_print_quotient` | `src/basics/32-divide-two-numbers-print-quotient.cpp` | OK |
| `exercises_misc_01_missing_number_program` | `src/exercises/misc/01-missing-number/program.cpp` | OK |
| `exercises_misc_02_two_sum_solution` | `src/exercises/misc/02-two-sum/solution.cpp` | OK |
| `exercises_misc_03_fizz_buzz_solution` | `src/exercises/misc/03-fizz-buzz/solution.cpp` | OK |
| `exercises_misc_04_valid_parentheses_solution` | `src/exercises/misc/04-valid-parentheses/solution.cpp` | OK |
| `exercises_misc_05_longest_substring_solution` | `src/exercises/misc/05-longest-substring/solution.cpp` | OK |
| `exercises_misc_06_container_with_most_water_solution` | `src/exercises/misc/06-container-with-most-water/solution.cpp` | OK |
| `exercises_misc_07_trapping_rain_water_solution` | `src/exercises/misc/07-trapping-rain-water/solution.cpp` | OK |
| `exercises_misc_08_longest_consecutive_sequence_WithVectorSolution` | `src/exercises/misc/08-longest-consecutive-sequence/WithVectorSolution.cpp` | OK |
| `exercises_misc_08_longest_consecutive_sequence_WithoutVectorSolution` | `src/exercises/misc/08-longest-consecutive-sequence/WithoutVectorSolution.cpp` | OK |
| `kirch_prinz_sample` | `src/kirch-prinz/sample.cpp` | OK |
| `playground_main` | `src/playground/main.cpp` | OK |

## Per-Editor Run/Debug

- **CLion**: Open repo, select `dev` CMake preset/profile, then Run/Debug any auto-discovered target from the target selector. No project-specific CLion config required.
- **VS Code**: Install recommended extensions (clangd, CMake Tools, CodeLLDB); configure/build with presets. Run via “Run current file” task or debug active target with the CodeLLDB launch config.
- **Zed**: Run `cmake --preset dev && cmake --build --preset dev` once for `compile_commands.json`; use “Run current file” task. Debug via `.zed/debug.json` (CodeLLDB) which builds current file to `build/dev/current(.exe)`.
- **Terminal**: `cmake --preset dev && cmake --build --preset dev --target <target>` then run `build/dev/bin/<target>` (or use `scripts/run.* <file.cpp>`).

## Verification Evidence

- Clean-room rebuild: removed `build/` and root `compile_commands.json`, then `cmake --preset dev && cmake --build --preset dev` -> PASS.
- Target count: 43 discovered / 43 built.
- R100 check: no existing practice source content modified.
- Script smoke tests: `scripts/run.ps1 src/basics/01-welcome-text-on-screen-line.cpp` (PASS), `scripts/run.sh src/basics/02-sum-of-two-numbers.cpp` via Git Bash (PASS), `scripts/build-current.ps1 ...` (PASS), `scripts/new.ps1 ...` + run + cleanup (PASS).
- JSON validation: all `.vscode/*.json`, `.zed/*.json`, `CMakePresets.json` parsed successfully.

## Deviations / Decisions

- **`main.cpp` target rename**: root `main.cpp` moved to `src/playground/main.cpp`; target name changed from `main` to `playground_main` under the scan-root-relative naming rule. This is a deterministic consequence of relocation.
- **Naming normalization**: implementation collapses repeated underscores and trims leading/trailing underscores after non-alnum replacement. This is documented in `docs/conventions.md` and applied consistently in CMake and scripts.
- **Script path normalization uses Python**: `scripts/run.sh` and `scripts/build-current.sh` use `python3`/`python` for robust absolute-path normalization across POSIX/Windows shell environments. Python 3 is widely available; documented implicitly by behavior. If unavailable, scripts may need adjustment.
- **`.sh` tested via Git Bash on Windows**; PowerShell scripts tested natively. Linux/macOS behavior follows the same commands but was not executed in this Windows environment.
- **Zed debug schema**: implemented per prompt and current common Zed CodeLLDB shape; if local Zed version differs, adapt ` .zed/debug.json` and record the delta.

## Unclassified / Preserved Items

- `using-cpp-for-game-programming.md` was an existing root markdown file (not a directory as listed in the prompt's "as-is" snapshot). Moved verbatim to `docs/using-cpp-for-game-programming.md` as owner notes.
- `kirch-prinz/` contained only owner practice code (`sample.cpp`, no `.git`/LICENSE/third-party markers) and was moved to `src/kirch-prinz/`.
- `exercises/gen/problem-*/*.md` (100 files) were moved with `src/exercises/` unchanged.

## Exclusions / Not Auto-Built

- `references/` is excluded from auto-target scanning (read-only third-party area).
- `src/dsa`, `src/systems`, `src/projects` stubs contain README/.gitkeep only (no generated solutions).

## Suggested Follow-ups

- **LICENSE**: no license file exists. Choose one (MIT/Apache-2.0/GPL-3.0/etc.) before broad publishing.
- **CI**: optional GitHub Actions workflow (ubuntu/macos/windows, install ninja, configure+build `dev`) can be added; remote is GitHub (`git@bin-nomad:binary-nomad-x/cpp-deep-dive.git`).
- **MSYS2 UCRT64**: recommended on Windows for native `<bits/stdc++.h>` and `__gnu_pbds` support.
- **clangd path**: if clangd is not on PATH, set it in editor user settings (do not hardcode machine paths in shared repo config).
- **Format-on-save opt-in**: shared config keeps C/C++ format-on-save off to protect practice files; owner can enable locally when desired.
