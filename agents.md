# Agents

## Project Context

- **Purpose**: Desktop application for the Binbogami personal finance management tool.
- **Language**: C++ (currently C++14).
- **GUI toolkit**: GTK 3 (`gtk+-3.0`), as configured in `CMakeLists.txt`.
- **Build system**: CMake 3.27+.
- **Current state**: Minimal proof-of-concept: `main.cpp` creates a GTK window and button; there is no domain model or API integration yet.
- **Architecture note**: The sibling web application is written in Vue 3 and communicates with the Binbogami backend. The desktop client should eventually provide an equivalent finance workflow while remaining a native GTK application.

## Binbogami Ecosystem

- **Backend**: https://github.com/jurgisjaska/binbogami
  - Main API gateway runs locally on port `8101`.
  - Finance services provide books, categories, locations, and transaction entries.
  - JSON API payloads use `snake_case` names.
  - Authenticated API calls use bearer tokens.
  - Local finance API port: `8104`.
  - Local user API port: `8103`.
- **Web client**: https://github.com/jurgisjaska/binbogami-web
  - Vue 3 reference implementation for desktop-equivalent workflows and API behavior.
  - In a desktop implementation, do not copy JavaScript framework concepts blindly; map them to appropriate C++ models, controllers/services, GTK widgets, and signals.
- **OCR service**: https://github.com/jurgisjaska/binbogami-ocr
  - Relevant when desktop receipt upload or OCR review features are implemented.

## Project Structure

The repository is currently intentionally small:

- `CMakeLists.txt`: Project, language standard, GTK dependency discovery, executable target, and linker configuration.
- `main.cpp`: GTK application entry point and initial proof-of-concept UI.
- `readme.md`: Short project overview; expand it as the application becomes usable.
- `build/`: CMake build directory. This should normally be ignored and generated locally.

As the project grows, prefer a predictable structure rather than placing every feature in `main.cpp`:

- `src/`: Application sources and headers.
- `src/app/`: Application lifecycle and dependency wiring.
- `src/api/`: HTTP client, authentication, JSON conversion, and service clients.
- `src/models/`: Domain entities and DTO/model types.
- `src/ui/`: GTK windows, dialogs, widgets, builders, and signal handlers.
- `src/services/`: Finance-domain operations and application use cases.
- `tests/`: Unit tests and integration tests.
- `resources/`: GtkBuilder `.ui` files, icons, CSS, and other packaged assets.

Do not create this structure prematurely for one isolated change, but move UI and API responsibilities out of `main.cpp` as soon as they become reusable or independently testable.

## Build and Run

### Prerequisites

- CMake 3.27 or newer.
- A C++14-capable compiler.
- GTK 3 development libraries and pkg-config.
- On Linux, install distribution GTK development packages (for example, `gtk3-devel` or `libgtk-3-dev`).
- On macOS, GTK is commonly installed through Homebrew, but ensure it is visible to pkg-config and CMake.

### Configure and build

```sh
cmake -S . -B build
cmake --build build
```

Run the executable:

```sh
./build/binbogami_desktop
```

Prefer CMake Presets or a documented script when platform setup becomes complex. Do not add shell-only build assumptions to `CMakeLists.txt`.

## CMake and Dependency Conventions

- Keep CMake project setup out of application source files.
- Use `target_compile_features(...)` or an explicit `CXX_STANDARD` target setting instead of broad global flags.
- Prefer `target_include_directories(...)`, `target_compile_options(...)`, and `target_link_libraries(...)` over directory-wide legacy functions.
- Discover GTK through pkg-config with `PkgConfig`, and link C++ targets to resolved GTK libraries.
- If GTK 4 migration is requested, update the package discovery and GTK API usage together; GTK 3 and GTK 4 APIs should not be mixed.
- Keep third-party dependencies optional or clearly documented; prefer CMake package discovery or vendoring only after evaluating portability.
- Configure an install target and resource/data paths before relying on assets in released builds.
- Avoid hard-coded absolute paths or developer-specific hostnames.

## C++ Coding Standards

### Modern C++ with compatibility

- Preserve C++14 unless there is a clearly approved toolchain migration. Do not use newer language/library features without updating `CMAKE_CXX_STANDARD` and confirming compiler support.
- Use the standard library and RAII rather than manual allocation.
- Prefer `std::unique_ptr`, `std::shared_ptr`, and value types to raw `new`/`delete` ownership.
- GTK objects generally follow a different ownership model: understand GTK and GObject ownership/signals before wrapping or destroying objects.
- Use `nullptr`, strong enum classes, `const`, and `override` where appropriate.
- Prefer `std::string`, `std::vector`, and standard containers over C arrays in application code.
- Avoid unnecessary exceptions at UI boundaries; report GTK/system/API failures explicitly through error codes, status types, or `GError` handling.

### Naming

- Classes and exported types: `PascalCase` (`FinanceEntry`, `ApiClient`).
- Functions and methods: `snake_case` or the repository's established C++ style once one is adopted; be consistent within a module. Until another style is chosen, use `camelCase` for functions to match existing `main.cpp` (`onButtonClicked`).
- Local variables and parameters: `snake_case` or `camelCase`, consistently within a function/module.
- Member variables: prefer private data plus accessors; use a documented suffix such as `_` if consistent across the project.
- Constants: `kPascalCase` or project-defined `UPPER_SNAKE_CASE`; avoid abbreviations unless domain-standard.
- File names: lower_snake_case where practical (`finance_entry.cpp`, `finance_entry.h`) and pair `.h`/`.cpp` files by module.
- Match domain naming from the backend: `book`, `category`, `location`, `entry`, `user`, and `token`.

### Headers and source files

- Prefer forward declarations when they reduce build coupling.
- Keep headers self-contained and use include guards or `#pragma once` consistently.
- Place each public API or cohesive domain group in a dedicated header.
- Do not expose GTK implementation details from domain and API interfaces.
- Include only what a translation unit or header needs.

### GTK UI

- Build UI structure through reusable classes or GtkBuilder files rather than deeply nesting widget construction in `main()`.
- Use `GtkApplication` and application windows for normal desktop app behavior when implementing the real entry point.
- Use scoped signal connections or RAII-style signal management; disconnect or release callbacks when lifetime requires it.
- Never block the GTK main loop with network or disk work. Use asynchronous C++ tasks or a dedicated worker thread.
- Never update GTK widgets from a worker thread; marshal UI updates onto the GTK main loop.
- Handle window close, destroy, and application lifecycle events correctly.
- Use clear GTK CSS or GtkBuilder resources for layout rather than hard-coding visual appearance in C++ where possible.
- Preserve keyboard navigation, sensible tab order, labels, tooltips, and window titles for accessibility.
- Match the web application's existing finance concepts and workflows, unless a native desktop interaction is demonstrably better.

### API and data handling

- Keep HTTP, JSON, authentication, and transport details behind an API/client interface.
- Serialize backend `snake_case` JSON explicitly or via a tested mapping layer; do not leak snake_case field names across UI code unless intentionally aligned.
- Use bearer tokens for authenticated endpoints and clear secrets on logout or authentication failure.
- Store credentials and tokens securely at the OS level when desktop persistence is introduced; do not hard-code or commit secrets.
- Configure API base URLs through environment variables or a local configuration file; provide documented defaults for development.
- Do not log authorization headers, tokens, passwords, receipt contents, or other personal/financial data.
- Map backend and network errors into user-friendly domain/UI states.
- Keep API DTOs separate from desktop UI models when fields or lifecycle differ.

### Security and privacy

- Treat financial records, tokens, emails, and receipts as sensitive.
- Validate API responses and file paths before use.
- Avoid temporary plaintext copies of receipts or financial exports.
- Open local files only in explicitly scoped dialogs and prevent path traversal when handling user-provided names.
- Link against dependencies responsibly and avoid unnecessary privileges or elevated-file operations.

## Testing and Validation

- Add CTest-based tests in `tests/` as the project gains modules.
- Separate pure C++ domain and mapping tests from GTK-dependent tests.
- Mock API interfaces for deterministic service and UI state tests.
- Test HTTP error mapping, JSON conversion, authentication handling, and invalid input.
- Test GTK initialization and window lifecycle on a desktop environment or CI with a virtual display if available.
- Add sanitizer builds (`AddressSanitizer`, `UndefinedBehaviorSanitizer`) for native C++ changes when the toolchain supports them.
- Run the clean build and relevant tests before every merge:

```sh
cmake -S . -B build
cmake --build build
ctest --test-dir build --output-on-failure
```

When no tests exist yet, at minimum configure and build the application and verify startup/shutdown in a GTK environment.

## Git, Branching, and Commits

- Branch off an up-to-date `main` for new work; do not commit directly to `main` unless explicitly requested.
- Use `<type>/<short-kebab-description>` branch names:
  - `feature/` — native desktop functionality.
  - `fix/` — behavioral or crash fixes.
  - `refactor/` — internal restructuring without behavior changes.
  - `chore/` — dependencies, CMake, tooling, or documentation.
- Match sibling repositories' descriptive present-tense commit style: use a clear leading verb (`Add`, `Update`, `Fix`, `Integrate`, `Refactor`, `Remove`).
- Keep subject lines concise (preferably 72 characters or fewer).
- Use an optional body to explain why a change is needed when not obvious.
- Keep commits atomic; do not mix dependency upgrades with unrelated feature work.
- Stage only task-related files; never stage build artifacts, local configuration, credentials, or generated files blindly.
- Never commit automatically, push to `origin`, amend pushed commits, or force-push unless explicitly requested.

## Reusable C++ Project Inspirations

Use established C++ desktop patterns, not copy-paste implementations:

- **Qt**: Separate application logic from widgets, use signals/slots through a clear model, and keep UI state thread-safe.
- **GTK/ GNOME**: Prefer `GtkApplication`, application actions, builder resources, idiomatic GTK CSS, and desktop integration conventions.
- **CMake projects**: Organize targets around `src`, `include`, `tests`, and `resources`; use target-scoped settings and CTest.
- **Media/file tools (FFmpeg, libarchive families)**: Keep native library boundaries explicit and transform third-party types at the edge of the application.
- **Electron-independent desktop applications**: Prefer native widgets and OS resources, and avoid unnecessary runtime or framework dependencies.

These are inspirations for structure and quality; do not import incompatible license requirements or project policies into this repository.

## Agent Instructions

- Inspect `CMakeLists.txt` and `main.cpp` before changing build or startup behavior.
- Keep changes small and verify them with CMake and CTest where applicable.
- Reuse or extend existing classes/functions before creating duplicates.
- Preserve compatibility with GTK 3 until the project explicitly migrates to GTK 4.
- Do not claim GTK 4 support: the current code and dependency are GTK 3.
- Keep `main()` small; move startup, application setup, and UI implementation into cohesive modules.
- Follow the backend's REST semantics and `snake_case` JSON conventions, and prefer the web client as the first reference for Binbogami workflows.
- When generating fixtures or demo data, use Stargate SG-1 theme consistently with the other Binbogami projects.
- Always use Go for helper scripts unless the task is specifically about C++ or CMake and needs native tooling.
- Put temporary scripts under `var/scripts/`; if `var/` does not exist, create it only when needed and keep temporary artifacts out of source directories.
- Place build outputs under `build/` or CMake-defined build directories, and never commit them.
- Never commit secrets, `.env` files, API credentials, personal finance data, or test receipts.
- Update `readme.md` and this file when major build dependencies or architecture conventions change.
