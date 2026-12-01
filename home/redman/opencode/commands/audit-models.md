---
description: Audit all OpenCode agents, commands, and skills against the latest OpenCode Go model catalog
agent: build
---

Load the `model-audit` skill and run a full OpenCode Go model audit.

Scope or focus (if specified): $ARGUMENTS

Follow the complete `model-audit` workflow:
1. Query the live OpenCode Go model catalog from `tools.opencode.models` (`provider: "opencode-go"`), `https://opencode.ai/inference/go/v1/models`, `https://opencode.ai/console/go`, and `https://opencode.ai/docs/console/go`.
2. Exclude any model that trains on user request data (`training: true` / Contributor models) from recommendations unless explicitly requested in `$ARGUMENTS`.
3. Inspect all OpenCode V2 model and configuration surfaces across scopes (`opencode.json(c)` root defaults, built-in and hidden maintenance agents `build`/`plan`/`general`/`explore`/`compaction`/`title`/`summary`, custom `agents/`, `commands/`, `skills/`, provider/variant/compaction/warming/policy settings, `AGENTS.md`/instructions, plugins, and active automations).
4. Evaluate whether each agent and command's current model (and `#variant`) is still the best choice for its specific task and loaded skills, or if a different OpenCode Go model is now better suited across capability fit, modalities, 5-hour/monthly allowance efficiency, cross-agent diversity, privacy/ZDR, and inheritance hygiene.
5. Present the structured audit report first without modifying files, then walk me through any recommended changes one by one using the `question` tool—applying each chosen adjustment before asking the next question.
