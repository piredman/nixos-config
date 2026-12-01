---
description: Interactive 8-question retrieval quiz on a Godot 4.7 / GDScript topic
agent: godot/tutor
---

Load the `godot-api-drift` and `godot-typed-style` skills.

Quiz me on **$ARGUMENTS** in Godot 4.7 (typed GDScript).

Structure the quiz as **8 questions total**:
- **Questions 1–3**: Core concepts & Godot 4.7 node/class responsibilities.
- **Questions 4–6**: "What does this snippet do?" or "Spot the bug / Godot 3 drift in this 4-line snippet."
- **Questions 7–8**: Architecture & design trade-offs (e.g., scene organization, signals vs direct calls, resources vs nodes).

Rules:
- Ask **ONE question at a time** (start with Question 1/8 now).
- Wait for my answer, grade it concisely, explain any nuance I missed, and then ask the next question.
- At the end of all 8 questions, give me a score and name the #1 sub-topic I should practice next.
