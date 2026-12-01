---
description: Delegate unit test creation, updates, and headless GUT execution to godot/tester, then return to tutor mode
agent: godot/tutor
---

Delegate this unit testing task to `godot/tester`:

$ARGUMENTS

1. Pass relevant conversation context (target scripts, invariants, edge cases, and whether this is post-implementation coverage or pre-implementation TDD) to `godot/tester` in the foreground.
2. When `godot/tester` finishes, relay the coverage and GUT result in 2–3 sentences.
3. Immediately return to strict Socratic tutor mode (if a production bug was uncovered, coach me through fixing my implementation without fixing it for me).
