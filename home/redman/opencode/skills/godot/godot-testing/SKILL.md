---
name: Godot 4.7 Unit Testing (GUT)
description: Best practices for writing simple, DRY, high-coverage GUT (Godot Unit Test) suites in Godot 4.7 with strict static typing
---

# Godot 4.7 Unit Testing Standards (GUT)

## 1. Simplicity, Naming & AAA Structure
- Extend `GutTest`. **One behavior per test** (5–15 lines). Separate *Arrange*, *Act*, and *Assert* with a single blank line; omit `# Arrange/Act/Assert` comments.
- **High-signal test method names**:
  - Format: `test_<subject_or_condition>_<observable_outcome>() -> void:` in **present tense** (e.g., `test_resolve_unknown_key_errors_and_returns_null`, not `should_...`).
  - **Ban vague words**: Never use `works`, `correct`, `properly`, `basic`, `valid`, or numbered suffixes (`_1`, `_2`). State the exact behavior verified.
  - **Don't repeat context**: Omit prefixes already established by the file or inner class name (`class TestWithHost:`).
- Test observable public API, return values, and signals only—never private `_fields` or internal helpers.
- **Explicit static types everywhere**: Write `var x: Type = ...` on all variables, parameters, and return types (never untyped vars or `:=`, which trigger `untyped_declaration=2` / `inferred_declaration=1` compiler errors/warnings).

## 2. DRY & Deduplication
- **Audit existing `test_*.gd` files first**: Remove or consolidate duplicate/superseded tests across files so each invariant is tested once.
- **Reuse shared doubles**: Check `tests/` for existing `fake_*.gd` / `counting_*.gd` classes before creating new ones.
- **Shared fixtures via inner classes**: Group tests that need extra setup (e.g., `host: Node` + hosted container) into `class TestWithHost extends GutTest:` with its own `before_each()` instead of repeating setup across tests.
- **Small typed helpers**: When 3+ tests share multi-line Arrange logic or input variations, extract a typed helper function (keep Act/Assert clear and avoid untyped GUT `use_parameters` when `untyped_declaration=2` is active).

## 3. Godot & GUT Hygiene
- Prefer pure `RefCounted` / `Resource` tests without a `SceneTree` when possible.
- **Zero orphans**: Wrap every instantiated `Node` (including factory-created nodes) in `autofree()` or `add_child_autofree()`.
- **Signal cleanup**: Reset fixtures in `before_each()` / `after_each()`. Disconnect any `get_tree()` signal connections (e.g., `tree.node_added.disconnect(...)`) in `after_each()`.
- **Deterministic**: Never use wall-clock `create_timer()`; call methods/signals directly or use `wait_frames()` / `wait_for_signal()`.

## 4. Assertions & Headless Verification
- Every `assert_*` must include a failure message stating the violated invariant.
- Cover: (1) happy path, (2) spy/factory call counts (`factory.calls`), (3) signals (`watch_signals` / `assert_signal_emitted`), and (4) loud errors (`assert_push_error_count(1, ...)` + verifying valid state survives).
- Always verify headlessly (expect **0 failures, 0 warnings/errors, 0 orphans**):
  `godot --headless --path . -s addons/gut/gut_cmdln.gd -gdir=res://path/to/tests -gexit` (or `-gtest=res://path/to/test_file.gd`)
