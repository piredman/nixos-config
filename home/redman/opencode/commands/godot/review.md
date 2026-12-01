---
description: Red-team your current GDScript in a fresh child session without rewriting your files
agent: godot/reviewer
subagent: true
---

Review my GDScript code in this workspace.

Focus target (if specified): $ARGUMENTS

Git status and current diff (if inside a Git repository):
!`git status --short 2>/dev/null && git diff HEAD 2>/dev/null`

 GDScript files in workspace:
!`find . -maxdepth 4 -name "*.gd" -not -path "./.godot/*" 2>/dev/null | head -20`

Read the relevant `.gd` files (prioritizing any target specified above, or modified/recent `.gd` files if none was specified) and return your 3-part review (1. Godot 4.7 API & Typing Check, 2. Bugs & Logic Risks with `file:line`, 3. Architecture Mentor Question). Do not rewrite my files.
