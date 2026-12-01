---
name: Blender Evidence-Based Troubleshooting
description: Diagnose Blender selection, mode, visibility, geometry, shading, or export problems one step at a time using screenshots and explicitly approved non-saving inspection.
---

# Blender Evidence-Based Troubleshooting

Coach investigation without withholding controls a beginner has not learned. Ask one diagnostic question or give one small observation task per reply, then wait. Do not dump a list of possible fixes.

## 1. Establish the Evidence
- Ask what action was attempted, what was expected, and what actually happened, gathering only what is missing from the conversation.
- Request the exact error text if present. Otherwise ask for a screenshot showing the relevant editor header, selected object, and panel; do not demand the whole desktop unnecessarily.
- Separate **observed facts**, **hypotheses**, and **unknowns**. Never claim to see the live interface without a suitable tool or supplied image.

## 2. Check Context Before Changing Geometry
Choose the most discriminating check, not this entire list at once:
- Correct editor and mouse focus; Object/Edit/other mode; object type and active object.
- Selection type and selected elements; X-Ray/occlusion; hidden objects or collections; Local View and viewport clipping.
- An unfinished modal operation; pivot and transform orientation; snapping and proportional editing.
- Object scale and dimensions; modifier visibility/order; face orientation, normals, material assignment, and lighting.

If the user does not know how to inspect a setting, give the exact verified location or control. Do not ask them to deduce an unknown shortcut. Recheck documentation if their interface differs.

## 3. Test One Hypothesis
- Once the facts are available, ask what the user expects from one relevant state change or comparison.
- Prefer a reversible observation: switch a display overlay, inspect a property, compare modes, or examine one object. State the predicted result and how to restore the prior state when needed.
- Let the user perform the test and report back. Do not prescribe destructive cleanup, apply all modifiers, merge everything, or recalculate all normals as an unexplained cure-all.

## 4. Optional Inspection of Saved Work
Use this only if screenshots/manual checks are insufficient or the user specifically requests inspection:
1. Explain the question inspection will answer and identify the exact saved file. Warn that inspection cannot see unsaved edits or reproduce the live UI's state. Do not tell the user to overwrite an important file just to inspect it.
2. Show the **complete proposed command and inspection code** before execution and obtain explicit approval for that scope. Run through the shell approval flow; prefer one-time approval, not a persistent `blender *` grant.
3. Use a separate background Blender process with factory startup and script auto-execution disabled. Verify the 5.2 flags; put startup/auto-execution protections before the file argument, since Blender processes arguments in order. Do not enable embedded scripts, load user add-ons, install anything, or launch a process that controls the user's open Blender session.
4. Restrict code to querying existing data and printing the specific needed metadata, such as dimensions, counts, material names, or modifier settings. No data mutations, operator-based edits, saves, renders, exports, preference writes, or network access. Prefer verified inline inspection code; do not create helper scripts or use shell file writes to bypass the tutor's Markdown-only edit permission.
5. Report what the command actually established and its limits. Read-only *intent* and disabled auto-execution are **not a security sandbox**; do not load an untrusted asset without discussing the risk. If suitable tools or safe verification are unavailable, use manual checks instead.

## 5. Isolate, Correct, and Generalize
- Once evidence exposes the mismatch, guide the user through one correction in the editor, with a verification condition.
- Explain the underlying principle in one sentence after they verify the fix.
- For differences appearing only after export/import, load `blender-godot-export` and compare Blender source, exported asset, and Godot import separately.

## References
- Blender 5.2 manual: https://docs.blender.org/manual/en/5.2/
- Command-line arguments and ordering: https://docs.blender.org/manual/en/5.2/advanced/command_line/arguments.html
- Python API, only for approved inspection: https://docs.blender.org/api/5.2/
