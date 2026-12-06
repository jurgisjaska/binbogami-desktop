# Agents

## Project Context
- **Purpose**: Desktop client for the Binbogami personal finance management tool.
- **Language**: C++ (`CMAKE_CXX_STANDARD 14` in `CMakeLists.txt`)
- **UI Toolkit**: GTK 3 (`gtk+-3.0` resolved via `pkg-config` in `CMakeLists.txt`)
- **Build System**: CMake (`cmake_minimum_required(VERSION 3.27)`)
- **IDE Conventions**: JetBrains CLion (`.idea`, `cmake-build-debug/`, `cmake-build-release/` in `.gitignore`)
- **Status**: Early scaffold — currently a minimal GTK 3 window entrypoint in `main.cpp` with no automated test suite, formatter config, or CI workflow yet.

## Project Structure
- `CMakeLists.txt`: CMake project definition (`binbogami_desktop` executable target and `gtk+-3.0` dependency via `PkgConfig`)
- `makefile`: GNU Make wrapper around out-of-source CMake configure, build, run, and clean workflows
- `main.cpp`: Application entrypoint and current GTK 3 window bootstrap
- `readme.md`: Project overview
- `.gitignore`: Ignores IDE metadata (`.idea`), CLion CMake build trees (`cmake-build-debug/`, `cmake-build-release/`), and compiled/editor artifacts

## Backend API & Ecosystem
- **Backend Repository**: https://github.com/jurgisjaska/binbogami (Go / Labstack Echo microservices)
- **Web Application**: https://github.com/jurgisjaska/binbogami-web (Vue 3)
- **API Conventions**:
  - JSON payloads use `snake_case` field names.
  - Authenticated `v1/` endpoints use `Authorization: Bearer <token>` JWT headers.
  - Default local backend gateway port is `8101` (`auth`: `8101`, `user`: `8103`, `finance`: `8104`, `receipt`: `8105`).
- Keep `CMakeLists.txt` as the source of truth for the active C++ standard and GTK version. Do not upgrade the C++ standard or migrate from GTK 3 (`gtk+-3.0`) to GTK 4 unless explicitly requested by the user.

## Development Workflow
- **Out-of-source builds only**: Always build in `cmake-build-debug/` or `cmake-build-release/` (which are already in `.gitignore`). Never run in-source CMake builds (`cmake .`), never create untracked `build/` directories, and never invoke `g++`/`clang++` directly instead of CMake.
- **Prerequisites**: CMake 3.27+, a C++14-compatible compiler, `pkg-config`, and GTK 3 development libraries (`gtk+-3.0`).
- **Make**: Use GNU Make (`makefile`) for common workflows (override CMake binary with `CMAKE=/path/to/cmake` or pass extra options with `CMAKE_FLAGS=...`):
  - `make build`: Configure (if needed) and build the Debug binary in `cmake-build-debug/`
  - `make configure`: Re-run CMake Debug configuration in `cmake-build-debug/`
  - `make release`: Configure (if needed) and build the Release binary in `cmake-build-release/`
  - `make run`: Build and launch `./cmake-build-debug/binbogami_desktop` (requires an active desktop display session)
  - `make rebuild`: Clean build directories and run a fresh Debug build
  - `make clean`: Remove `cmake-build-debug/` and `cmake-build-release/`
- **Direct CMake Commands**:
  - Debug: `cmake -S . -B cmake-build-debug -DCMAKE_BUILD_TYPE=Debug` then `cmake --build cmake-build-debug`
  - Release: `cmake -S . -B cmake-build-release -DCMAKE_BUILD_TYPE=Release` then `cmake --build cmake-build-release`
- **Sanitizers (when debugging memory or UB issues)**:
  - Enable AddressSanitizer and UndefinedBehaviorSanitizer via compiler/linker flags in a clean Debug configuration (e.g., `make clean && make configure CMAKE_FLAGS='-DCMAKE_CXX_FLAGS="-fsanitize=address,undefined -fno-omit-frame-pointer"' && make build`) rather than hardcoding sanitizer flags unconditionally in `CMakeLists.txt`.
- **Testing & Formatting**:
  - No test framework (`ctest` / Catch2 / GoogleTest), `.clang-format`, or `.clang-tidy` config is configured yet. Do not assume or claim test or linter runs until those tools are added to the repository.

## Git, Branching & Commits
- **Branching**:
  - Branch off an up-to-date `main` for new work; do not commit directly to `main` unless explicitly requested.
  - Use `<type>/<short-kebab-description>` naming:
    - `feature/` — new functionality (e.g., `feature/auth-signin-dialog`)
    - `fix/` — bug fixes (e.g., `fix/window-destroy-exit`)
    - `refactor/` — internal restructuring without behavior changes
    - `chore/` — tooling, CMake, dependencies, or documentation (e.g., `chore/add-clang-format`)
- **Commit Messages**:
  - Match the repository's descriptive third-person present-tense style using a clear leading verb (`Adds`, `Updates`, `Fixes`, `Integrates`, `Refactors`, `Removes`), with backticks around key identifiers only when helpful. Do not use conventional-commit prefixes (such as `feat:` or `fix:`).
  - Keep the subject line concise (aim for ≤72 characters) and focused on the primary change — avoid listing every modified file or minor detail in the subject.
  - Use an optional short body (after a blank line) for secondary details or to explain *why* when not obvious from the diff.
  - Keep commits atomic: one logical change per commit.
  - Examples:
    - `Adds working hello world window for GTK`
    - `Fixes window close handler to terminate main loop`
    - `Integrates HTTP client for Binbogami auth API`
- **Commit & Push Guardrails**:
  - Before committing, verify a clean Debug build (`cmake --build cmake-build-debug`) and run any configured tests.
  - Stage only files relevant to the task; never use `git add -A` blindly or commit untracked local artifacts (e.g., `.DS_Store`, `.idea/`, `cmake-build-debug/`, `cmake-build-release/`, compiled binaries or `*.o` files).
  - Never commit automatically, push to `origin`, amend pushed commits, or force-push unless explicitly requested by the user.

## Coding Standards
- **Simplicity First**:
  - Prefer clear, direct C++ over clever template metaprogramming or premature abstraction. Complexity multiplies maintenance cost and memory-safety risk.
  - Do not introduce new third-party dependencies without checking `CMakeLists.txt` and confirming with the user.
- **Memory & Ownership**:
  - Prefer RAII and standard containers (`std::string`, `std::vector`) over manual memory management.
  - Use `std::unique_ptr` for sole ownership and `std::shared_ptr` only when ownership is genuinely shared; avoid raw `new`/`delete`.
  - Treat raw C++ pointers (`T*`) as non-owning observers.
  - Respect GTK/GLib C ownership rules at the UI boundary: never `delete` GTK/GLib-allocated objects; rely on GTK parent-container ownership, `g_object_unref()`, `g_free()`, or dedicated RAII wrappers with custom deleters.
- **Const-Correctness & Types**:
  - Mark non-mutating parameters, local variables, and member functions `const` by default, and pass non-trivial objects by `const&`.
  - Use `nullptr` instead of `NULL` in C++ code (including new GTK signal connections and C API calls).
- **Error Handling & C Boundary Safety**:
  - Never allow C++ exceptions to escape across `extern "C"` GTK/GLib signal callbacks; catch and handle them inside the callback before returning control to GTK.
  - Check `GError*` outputs from GLib/GTK calls and release them with `g_clear_error()` / `g_error_free()`.
- **GTK Threading & Lifecycle**:
  - Create and mutate GTK widgets exclusively on the main GTK thread; marshal results from worker or network threads back onto the main loop (e.g., via `g_idle_add()`).
  - Never block the GTK main loop with synchronous network calls or long-running I/O.
  - Ensure top-level windows disconnect or exit the main loop cleanly on close (e.g., connecting `"destroy"` to `gtk_main_quit`).
- **Headers & Module Boundaries** (as the codebase grows beyond `main.cpp`):
  - Use `#pragma once` in headers, include what you use, and never place `using namespace ...;` in header files.
  - Keep heavy third-party or GTK headers out of domain/API headers so business logic stays testable without a display server.
  - Match surrounding file formatting (4-space indentation, K&R braces as in `main.cpp`) unless a `.clang-format` file is added.
- **Modern CMake**:
  - Prefer target-scoped commands (`target_include_directories`, `target_compile_options`, `target_compile_definitions`, `target_link_libraries`) over directory-wide globals (`include_directories`, `link_directories`, `add_definitions`) when adding new targets or updating `CMakeLists.txt`.

## Agent Instructions
- Always reuse or update existing functions, classes, and types when possible instead of creating duplicate variants.
- Verify C++ and CMake changes with a clean out-of-source CMake build (`cmake --build cmake-build-debug`) whenever the local toolchain is available, and clearly report if a build or GUI launch could not be verified in the current environment.
- Keep UI code decoupled from Binbogami API/domain logic so non-UI modules can be unit tested headlessly once a test target is introduced.
- Always use Go when writing helper scripts for agents.
- When generating fixtures and other demo data always use Stargate SG-1 theme.
- Keep `agents.md` accurate as the project evolves (e.g., when adding `src/` directories, unit tests, `.clang-format`, or migrating GTK / C++ versions).
