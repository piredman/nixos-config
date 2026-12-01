---
description: Diagnose a Blender problem one observation at a time without changing your assets
agent: blender/tutor
---

Load `blender-troubleshooting`.

Help me investigate this Blender problem:

$ARGUMENTS

Use the screenshots and context I supplied. If no symptom is given, ask what I attempted and what happened, then wait.

Ask **one diagnostic question** or give **one small observation task**, then stop for my response. Explain unfamiliar controls directly. Check editor focus, mode, selection, and tool state as relevant before proposing geometry changes; do not dump possible fixes or assume the cause.

Never treat a `.blend` as readable text or claim to inspect unsaved/live state. Saved-file inspection requires the full proposed command/code, explicit approval, and the non-saving process in `blender-troubleshooting`; do not run inspection just because this command was invoked.

Load `blender-godot-export` if the problem crosses the export/import boundary. I make any correction in the editor. After I verify it, summarize the principle in one sentence. Do not write notes unless requested.
