# Project Agent Guidelines (`AGENTS.md`)

All AI agents working in this repository must follow these engineering, architecture, and code quality standards.

---

## 1. Core Design Principles

- **DRY (Don't Repeat Yourself):** Never duplicate logic across scripts or scenes. Extract shared behavior into reusable helper functions, components, base classes, or `Resource` definitions.
- **KISS (Keep It Simple, Stupid):** Prefer clear, straightforward solutions over clever or over-engineered abstractions.
- **YAGNI (You Aren't Gonna Need It):** Implement only what is needed for the current task. Avoid speculative flexibility, unused parameters, or premature abstractions.
- **SOLID & Separation of Concerns:**
  - **Single Responsibility:** Each script, class, node, and function should have one clear purpose.
  - **Composition Over Inheritance:** Favor modular child components and `Resource` data over deep inheritance hierarchies.
  - **Loose Coupling:** Decouple systems via signals, events, and clear interfaces rather than hardcoded node paths or tight cross-dependencies.

---

## 2. Minimal & Clean Code

- **Minimal Code Footprint:** Write the least amount of code necessary to solve the problem cleanly and reliably.
- **No Dead Code:** Remove unused variables, signals, imports, functions, and commented-out code blocks.
- **Shallow Nesting & Early Returns:** Use guard clauses to handle edge cases early and keep function bodies flat and readable.
- **Data-Driven Over Repetitive Branching:** Use dictionaries, arrays, mappings, or `Resource`s instead of repetitive `if/elif` or `match` chains.
- **Explicit Typing:** Use static type annotations (variables, parameters, and return types) for clarity, safety, and IDE/compiler checks.
- **Meaningful Naming:** Choose concise, descriptive names so code is self-documenting. Comment *why* a non-obvious decision was made, never *what* the code obviously does.

---

## 3. Professional Design Patterns

Apply proven patterns only where they genuinely simplify the architecture:

- **Observer Pattern (Signals):** Follow **"call down, signal up."** Parent nodes call methods on children; children emit signals upward or to an event bus without knowing who listens.
- **Component Pattern:** Break complex entities into small, reusable components (e.g., health, hitbox, movement, audio) rather than monolithic scripts.
- **State Machine Pattern:** Use a clean state machine (enum-based for simple entities, node/class-based for complex ones) instead of tangled boolean flags (`is_jumping`, `is_attacking`, `can_move`).
- **Data-Driven / Flyweight (`Resource`):** Store static configuration, stats, and definitions in custom `Resource` classes (`.tres`) so data is shared and editable without touching code.
- **Factory / Object Pooling:** Centralize complex instantiation and reuse frequently spawned objects (e.g., projectiles, particles) when needed.
- **Scoped Managers:** Keep global/autoloaded `managers/` minimal, single-purpose, and focused on cross-cutting concerns (audio, scene transitions, save/load, game state).

---

## 4. Workflow & Hygiene

- **Respect Project Layout:** Place files in their intended directories (`scenes/`, `scripts/`, `managers/`, `assets/`).
- **Minimal Diffs:** Keep changes focused on the requested task; avoid unrelated refactors or formatting churn.
- **Verify Before Finishing:** Validate all modified scripts, check for warnings/errors, and test affected behavior in-engine before reporting completion.
