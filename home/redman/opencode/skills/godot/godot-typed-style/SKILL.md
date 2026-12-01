---
name: Godot 4 Typed GDScript Style & Architecture
description: Conventions for strictly typed GDScript, script organization, node references, and signal architecture in Godot 4.7
---

# Godot 4.7 Typed GDScript Conventions

Enforce these conventions when teaching, reviewing, or showing micro-examples.

## 1. Strict Static Typing
- **Variables**: Always use **explicit static types** (`var health: int = 100`, `var direction: Vector2 = Input.get_vector(...)`). Avoid `:=` type inference because strict project settings (`gdscript/warnings/inferred_declaration=1`) flag `:=` as a warning, and `untyped_declaration=2` treats untyped declarations as a compile error.
- **Arrays & Dictionaries**: Use typed collections whenever elements share a type (`var enemies: Array[Enemy] = []`, `var scores: Dictionary[String, int] = {}`).
- **Functions**: Every function must type all parameters and declare a return type (`-> void`, `-> bool`, `-> Vector2`):
  ```gdscript
  func apply_damage(amount: int, knockback: Vector2) -> void:
  ```
- **Signals**: Type signal parameters in declarations:
  ```gdscript
  signal health_changed(new_health: int, max_health: int)
  ```

## 2. Script Ordering (Official Godot Style Guide)
Order script sections top-to-bottom:
1. `@tool`, `@icon`, `@static_unload`
2. `class_name`
3. `extends`
4. `## Doc comment`
5. `signal` declarations (named in **past tense**, e.g., `died`, `health_changed`, `item_picked_up`)
6. `enum` declarations
7. `const` declarations (`UPPER_SNAKE_CASE`)
8. `@export` variables
9. Public and private regular variables (`_leading_underscore` for private)
10. `@onready` variables
11. Built-in virtual callbacks (`_init`, `_enter_tree`, `_ready`, `_process`, `_physics_process`, `_unhandled_input`)
12. Public methods
13. Private/signal callback methods (`_on_NodeName_signal_name` or `_on_timer_timeout`)

## 3. Scene Tree Architecture ("Call Down, Signal Up")
- **Parents call down**: A parent node may call methods directly on its children (`@onready var anim: AnimationPlayer = $AnimationPlayer`).
- **Children signal up**: A child node should **never** assume its parent (`get_parent().do_thing()`). Instead, the child emits a signal (`died.emit()`) and the parent connects to it.
- **Siblings**: Siblings should not hardcode paths to each other (`$"../OtherSibling"`). Coordinate through their common parent, an `@export var target: Node2D`, or a shared Resource/signal bus.
