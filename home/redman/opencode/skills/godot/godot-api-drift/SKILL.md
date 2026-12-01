---
name: Godot 4 API Drift Reference
description: Godot 3 vs Godot 4.7 GDScript API differences and deprecations; load when checking syntax or preventing Godot 3 hallucinations
---

# Godot 3 → Godot 4.7 API Drift Reference

Public LLM training data is heavily polluted with Godot 3 and early Godot 4.0–4.2 tutorials. Always enforce current **Godot 4.7** idioms.

## Core GDScript & Node Mappings

| Godot 3 / Legacy 4.x (DO NOT USE) | Godot 4.7 Idiom (USE THIS) | Notes |
| --- | --- | --- |
| `yield(obj, "signal_name")` | `await obj.signal_name` | Coroutines use `await` on Signal or coroutine call |
| `yield(get_tree().create_timer(1.0), "timeout")` | `await get_tree().create_timer(1.0).timeout` | Signal is a first-class property |
| `export var speed = 100` | `@export var speed: float = 100.0` | Use `@export` annotations + static types |
| `onready var sprite = $Sprite` | `@onready var sprite: Sprite2D = $Sprite2D` | `Sprite` is now `Sprite2D` |
| `KinematicBody2D` / `KinematicBody` | `CharacterBody2D` / `CharacterBody3D` | `velocity` is a built-in property on `CharacterBody*` |
| `velocity = move_and_slide(velocity, Vector2.UP)` | `move_and_slide()` | Takes **no arguments**; uses `self.velocity` and `up_direction` |
| `btn.connect("pressed", self, "_on_pressed")` | `btn.pressed.connect(_on_pressed)` | First-class `Signal` and `Callable` |
| `emit_signal("hit", damage)` | `hit.emit(damage)` | Call `.emit()` directly on the declared signal |
| `scene.instance()` | `scene.instantiate()` | Renamed in Godot 4 |
| `Tween` node (`$Tween.interpolate_property(...)`) | `var tween: Tween = create_tween()` | Use `tween.tween_property(self, "modulate:a", 0.0, 0.5)` |
| `TileMap` node (Godot 3 & Godot 4.0–4.2) | `TileMapLayer` node | `TileMap` was deprecated in 4.3+; each layer is a `TileMapLayer` node |
| `AnimatedSprite` | `AnimatedSprite2D` / `AnimatedSprite3D` | 2D/3D suffixes standardized |
| `Position2D` / `Position3D` | `Marker2D` / `Marker3D` | Renamed in Godot 4 |
| `VisibilityNotifier2D` | `VisibleOnScreenNotifier2D` | Renamed in Godot 4 |
| `RayCast2D.cast_to` | `RayCast2D.target_position` | Property renamed |
| `OS.get_ticks_msec()` | `Time.get_ticks_msec()` | Time singleton split from OS |
| `change_scene("res://...")` | `get_tree().change_scene_to_file("res://...")` | Or `change_scene_to_packed(packed_scene)` |
| `File.new()` / `Directory.new()` | `FileAccess.open(...)` / `DirAccess.open(...)` | Static methods returning ref-counted objects |
| ` deg2rad(x)` / `rad2deg(x)` | `deg_to_rad(x)` / `rad_to_deg(x)` | Math conversion naming standardized |
| `rand_range(a, b)` | `randf_range(a, b)` / `randi_range(a, b)` | Explicit float vs int random ranges |

## Uncertainty Rule
If an API, property, or method is not listed here and you are not 100% certain of its exact Godot 4.7 signature, **do not guess**—launch the `godot/docs` subagent to verify against `docs.godotengine.org`.
