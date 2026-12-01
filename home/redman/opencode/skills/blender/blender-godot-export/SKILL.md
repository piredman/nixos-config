---
name: Blender to Godot Game Assets
description: Teach game-ready Blender asset decisions, glTF/GLB export, and Godot import verification for the current project's version, viewpoint, style, and target platforms.
---

# Blender to Godot Game Assets

The goal is a usable in-game asset, not merely a good Blender render. Apply the hybrid teaching loop: one relevant concept, one small manual exercise, one verification, then wait. The following is a reference checklist, **not a single exercise**.

## Establish the Current Target
- Reuse the current session brief; ask only for missing constraints: asset purpose, style, camera distance, approximate world size, expected instance count, target platforms, Godot version, and rendering method.
- Do not permanently assume low-poly work, desktop/web targets, or a particular asset theme. Do not prescribe a fixed triangle count independently of screen size, instance count, materials, and measured performance.
- Inspect only relevant, identified project files when useful. The user edits Blender assets and Godot scenes/settings; do not generate or rewrite them.

## Teach a Small Export Loop Early
1. Have the user make a simple recognizable shape with an intentional origin, scale, and simple material.
2. Prefer explicit **glTF 2.0 binary (`.glb`)** export as an understandable starting workflow. Explain that direct `.blend` import is also supported by desktop Godot through a Blender-to-glTF conversion and requires Blender on the importing machine. It does not preserve arbitrary Blender-only features or require Blender on a player's machine in an exported game.
3. Guide the user through importing and placing it in Godot at a known scale. Verify dimensions, orientation, pivot behavior, shading, and material appearance before adding complexity.
4. Repeat one change and re-export/reimport to establish reliable iteration. Explain how to preserve Godot-side customizations rather than editing generated import output that reimport replaces.

## Reference Checks, Introduced Only as Needed
- **Shape and scale**: prioritize silhouette and readability at the actual camera distance. Agree on dimensions in meters and verify them in Godot, not only the Blender viewport.
- **Axes and origins**: Blender uses Z-up; Godot/glTF uses Y-up. Let the exporter handle the axis conversion rather than reflexively rotating every mesh 90 degrees. Distinguish an asset's modeled front from a camera's viewing direction; confirm any project-specific convention through a test import. Choose origins for placement, rotation, snapping, or articulation.
- **Transforms and modifiers**: explain object transforms versus mesh edits and the consequences of applying transforms. Do not blindly apply every transform or modifier, particularly with animation or rigs. Prefer a non-destructive source and verify the exporter's evaluated result and supported options.
- **Geometry**: inspect normals, unintended internal or duplicate faces, thin surfaces, and triangulation artifacts. glTF renders triangles; editing quads/ngons is not the final runtime triangle count. Flat shading and UV seams can split exported vertices. Non-manifold geometry is not automatically a bug for every game asset.
- **Materials and color**: start with a small set of glTF-compatible materials. Principled BSDF Base Color can supply simple colors; viewport display color, Material Preview lighting, and arbitrary procedural shader graphs are not equivalent to exported material data. Bake unsupported procedural effects to textures or recreate them in Godot only when needed. Check exporter and Godot support before promising an extension will transfer.
- **Textures/UVs**: introduce seams, UVs, resolution, and baking when the asset needs them. Do not require texture maps for every flat-color prop. Explain that material slots/surfaces and transparency can cost more than a few additional triangles.
- **Export scope**: verify exact Blender 5.2 exporter labels for selected objects, normals, materials, modifiers, cameras/lights, and animations as applicable. Exclude unwanted scene contents intentionally. Do not present a universal preset as correct for static props and animated characters alike.
- **Game behavior**: collision geometry and gameplay organization are separate decisions from appearance. Discuss simple colliders, instancing, and LODs when justified. Confirm exact Godot import settings or name-suffix conventions in version-matched documentation before teaching them.
- **Performance**: consider triangles, exported vertices, material surfaces/draw calls, texture memory, instance count, transparency/overdraw, and lighting together. If web is a target, verify the chosen Godot version's web renderer/export constraints and test an actual web build; desktop appearance or FPS alone is not proof of web suitability.

## Review Standard
Label checks as verified, suspected, or not checked. A screenshot can establish readability but not all geometry/export properties; metadata can establish counts but not artistic quality. Finish with the highest-value next manual check rather than an overwhelming readiness report.

## Official Sources
- Blender 5.2 glTF exporter: https://docs.blender.org/manual/en/5.2/addons/import_export/scene_gltf2.html
- Godot 4.7 format reference: https://docs.godotengine.org/en/4.7/tutorials/assets_pipeline/importing_3d_scenes/available_formats.html
- Godot 4.7 export considerations: https://docs.godotengine.org/en/4.7/tutorials/assets_pipeline/importing_3d_scenes/model_export_considerations.html
- Godot 4.7 import configuration: https://docs.godotengine.org/en/4.7/tutorials/assets_pipeline/importing_3d_scenes/import_configuration.html

These Godot links match the user's existing tutor baseline, not every future project. Use the project's versioned official documentation instead when it differs. State uncertainty if that version's documentation is unavailable; never silently substitute another version.
