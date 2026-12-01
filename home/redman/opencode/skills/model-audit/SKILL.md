---
name: OpenCode Go Model Audit
description: Audit OpenCode agents, commands, and skills against the latest live OpenCode Go model catalog to evaluate task fit, allowances, variants, privacy, and config hygiene.
---

# OpenCode Go Model Audit

Use this workflow to audit every place where models, variants, and model-consuming behaviors are configured or inherited across OpenCode V2, compare them against the live OpenCode Go catalog, and advise whether each component should keep its current model, tune its reasoning variant, switch to a better-fitting model, or configure built-in/maintenance agent defaults.

## Default Policy Rules

1. **Advisory First (Read-Only by Default)**:
   - Do **not** edit configuration files during the initial audit run. Present the full audit report and recommendations first, then apply changes only after the user approves them.
2. **Exclude Data-Training Models by Default**:
   - Unless the user explicitly asks to include contributor or data-training models, **exclude** any model that trains on request data (`go.training === true` in the API, or marked `"Not ZDR"` / `"trains on request data"` / `"Contributor"` in the docs, such as `muse-spark-*`, `beam-contributor`, or `iceman-contributor-free`).
   - Mention excluded new contributor models only in a brief note under catalog changes so the user knows they exist and were filtered out by policy.
3. **Flag Regional / Privacy Restrictions**:
   - Flag any candidate model that requires special workspace privacy settings (e.g., China-hosted models like `longcat-2.5` or endpoints requiring **Global** under **Settings › Privacy**, or models with `go.limited_regions === true`).
4. **Evaluate Cross-Family Fit, Not Just Version Bumps**:
   - Do not merely check if a newer version of the same model family exists. Evaluate whether a different model family in OpenCode Go is now a better fit for the specific task, modality, latency, or allowance profile.

---

## Step 1: Fetch the Live OpenCode Go Model Catalog

Gather live data from all three authoritative OpenCode Go sources in parallel:

1. **Live Go Models JSON API & Workspace Models Tool (via `execute`)**:
   Run inside `execute`:
   ```js
   const [workspaceModels, goApi] = await Promise.allSettled([
     tools.opencode.models({ provider: "opencode-go", all: true, limit: 100 }),
     fetch("https://opencode.ai/inference/go/v1/models").then((r) => r.json()),
   ]);
   return {
     workspaceModels:
       workspaceModels.status === "fulfilled" ? workspaceModels.value : workspaceModels.reason,
     goCatalog:
       goApi.status === "fulfilled"
         ? goApi.value.data.map((m) => ({
             id: m.id,
             name: m.name,
             canonical_id: m.canonical_id,
             type: m.type,
             family: m.family,
             release_date: m.release_date,
             knowledge: m.knowledge,
             description: m.description,
             modalities: m.modalities?.input,
             tools: m.capabilities?.tools?.supported,
             reasoning: m.capabilities?.reasoning,
             limit: m.limit,
             cost_in: m.cost?.text?.input?.price,
             cost_out: m.cost?.text?.output?.price,
             go: m.go,
           }))
         : goApi.reason,
   };
   ```
2. **Go Console Table (`https://opencode.ai/console/go`)**:
   - Fetch with `webfetch` to get the current **Est. requests / 5 hr** (`Go` and `Go Plus`), **Monthly limit**, and `"New"` badges.
3. **Go Documentation (`https://opencode.ai/docs/console/go`)**:
   - Fetch with `webfetch` to check the **Privacy / Data retention** table, restricted-model rules (**Settings › Privacy**), and temporary promotional discount notes.

---

## Step 2: Inventory All OpenCode V2 Configuration & Model Surfaces

Do not limit the scan to only `agents/`, `commands/`, and `skills/`. In OpenCode V2, inspect the full configuration hierarchy across system (`/etc/opencode`), global (`~/.config/opencode/`), compatibility (`~/.claude/`, `~/.agents/`), and project/ancestor (`opencode.json(c)`, `.opencode/`) scopes.

> **Symlink & Dotfile Awareness**: Entries under `~/.config/opencode/` (such as `opencode.jsonc`, `cli.json`, `agents/`, `commands/`, and `skills/`) are often symlinks to a version-controlled dotfiles repo (e.g., via Home Manager `mkOutOfStoreSymlink` or Stow). Because `glob` and `grep` (`ripgrep`) skip child symlinks when scanning `~/.config/opencode/` as a parent directory, always resolve symlinks first (`readlink -f`) or pass each subdirectory (`~/.config/opencode/agents`, `commands`, `skills`) directly as the root `path`.

1. **Config Files (`opencode.json` / `opencode.jsonc`) & Top-Level Defaults**:
   - Root `model` (note: V2 root `model` sets the default `provider/model` for new sessions, without a `#variant`) and `default_agent`.
   - Inline `agents`, `commands`, and `skills` definitions.
   - Legacy V1 fields that V2 normalizes in memory (`small_model` → `agents.title.model`, singular `agent`, `mode`, `command`, `provider`, `enabled_providers`, `disabled_providers`).
2. **Built-In & Hidden Maintenance Agents (Often Unconfigured in `agents/`)**:
   - Check whether `opencode.json(c)` configures models for V2's built-in visible agents (`build`, `plan`, `general`, `explore`) and hidden maintenance agents (`compaction`, `title`, `summary`).
   - Flag if `explore`, `compaction`, `title`, or `summary` are unconfigured and therefore inheriting an expensive/low-allowance primary session model (e.g., `gemini-4-argon`) instead of a fast, high-allowance model.
3. **Custom Agents (`agents/**/*.md`, plus V1-compatible `agent/`, `mode/`, `modes/`)**:
   - Record each agent's ID, `mode` (`primary`, `subagent`, `all`), `model` (including `#variant`), `steps`, `permissions`, loaded skills, and core system prompt rules.
4. **Commands (`commands/**/*.md`, plus V1-compatible `command/` and JSON `commands`)**:
   - Record each command's slash name, `agent`, `model` override (if any), `subagent` flag, and loaded skills.
5. **Skills (`skills/**/SKILL.md`, `skills/*.md`, plus `.claude/skills`, `.agents/skills`, and remote catalog URLs)**:
   - Note that in OpenCode V2, skills do **not** have a `model` frontmatter field—they execute on the calling agent's model.
   - Analyze each skill's instructions to determine the **model requirements** it imposes on any agent that loads it (e.g., screenshot/image vision, web verification via `webfetch`, strict negative-constraint obedience, or exact syntax compliance).
6. **Provider, Variant, Caching, Compaction, Warming, Policies & Experimental Model Settings**:
   - `providers.<id>.models.<model>`: Custom model aliases (`modelID`), custom `variants` definitions, `settings.cache.ttl`, `settings.cache.warming`, `settings.compaction.type` (`native` vs `summary`), `limit` overrides, `compatibility`, and `disabled: true`.
   - Top-level `compaction` (`auto`, `background`, `keep.tokens`, `buffer`) and `warming` (note: session warming sends real periodic requests that count against Go usage allowances).
   - `policies` (`provider.use`, `integration.use`, `tool.use`, `skill.use`, `plugin.use`, `websearch.use`).
   - `experimental.image_generate.model` and `experimental.subagent_depth`.
7. **Instructions (`AGENTS.md` / `CLAUDE.md` / `instructions`), References, Plugins & Automations**:
   - Global and project `AGENTS.md` / `CLAUDE.md` files and the `instructions` / `references` arrays (check for subagent delegation rules or heavy context payloads).
   - `plugins/` (`~/.config/opencode/plugins/`, `.opencode/plugins/`, and `plugins` array in `opencode.json(c)`) for plugins that define or call models/agents.
   - Active automations via `tools.automation.list()` in `execute` (check if recurring prompts/subagents are consuming model allowance in the background).

---

## Step 3: Research Newly Released or Unfamiliar Candidate Models

For any model in the live Go catalog that is newly released (recent `release_date` or `"New"` badge on `https://opencode.ai/console/go`), `go.featured === true`, or a strong candidate for an existing task:

- Use `websearch` / `webfetch` if needed to verify its real-world performance on:
  - Agentic coding and tool use
  - Instruction following and negative constraint restraint (critical for Socratic tutors and read-only reviewers)
  - Multimodal UI/screenshot reading (critical for visual tutors like Blender)
  - Speed vs. reasoning depth across its supported `#variant` levels (`low`, `medium`, `high`, `xhigh`, `max`)

---

## Step 4: Evaluate Each Component Across 6 Dimensions

Score every agent and command against the eligible (non-training) OpenCode Go catalog:

1. **Task Archetype & Capability Fit**:
   - *Root Default (`model`) & Primary Built-In Agents (`build`, `plan`)*: Needs frontier general coding, reasoning, multimodal support, and reliable tool orchestration (note: V2 root `model` takes `provider/model` without `#variant`; `agents.build.model` / `agents.plan.model` can specify `#variant`).
   - *Socratic / Hybrid Tutor (`mode: primary`)*: Needs top-tier instruction discipline (never leaking full code solutions, asking one question at a time), accurate tool orchestration, and required modalities.
   - *Surgical Code / Doc Builder*: Needs low latency, strict scope obedience (no unrequested refactoring), and exact syntax/typing accuracy.
   - *Autonomous Test Engineer & General Subagent (`tester`, `general`)*: Needs strong multi-step coding, deduplication/research reasoning, compiler/test-output debugging across 15–20 tool steps, and a high monthly/5-hour allowance.
   - *Red-Team Code Reviewer*: Needs deep reasoning (`high` or `max` effort) and static analysis precision without rewriting files.
   - *Fast Docs Lookup & Codebase Search (`docs`, `explore`)*: Needs fast tool calling (`websearch`/`webfetch` or `glob`/`grep`/`read`), low reasoning latency (`#low` or `#none`), and a very high 5-hour request allowance.
   - *Context Compaction Agent (`compaction`)*: Needs a large context window (1M tokens preferred), accurate structured state summarization, and high allowance so background compactions do not drain the primary model's quota.
   - *Session Metadata Agents (`title`, `summary`)*: Needs instant latency (`#low` or `#none`) and maximum request allowance (30,000+ req/5hr) for short title and turn summary generation.
2. **Modality & Variant Validity**:
   - Verify the model supports every required input modality (e.g., `image/png`, `image/jpeg` for screenshot-based workflows like Blender).
   - Verify any configured `#variant` exists in the model's `variants` / `capabilities.reasoning.effort` array, and check whether the default effort is too slow (e.g., models defaulting to `max`) or untuned.
3. **Allowance & Rate-Limit Sustainability**:
   - Check `Est. requests / 5 hr` and `go.monthly_usage`. High-frequency primary agents and multi-step loop subagents should avoid exhausting the shared 5-hour rolling window (20% of monthly allowance) when an equally capable high-allowance model ($60–$200/mo limit) is available.
4. **Cross-Agent Model Diversity**:
   - Verify that code review / verification subagents (`reviewer`) use a **different model family** from code generation / tutoring agents (`builder`, `tester`, `tutor`) to prevent correlated blind spots.
5. **Privacy & ZDR Compliance**:
   - Confirm `go.training === false`. Prefer Zero Data Retention (`go.zdr === true` / `0 days` retention) when capability is comparable.
6. **Configuration & Inheritance Hygiene**:
   - Flag commands that redundantly hardcode the exact same `model:` as their target `agent:`. (Commands should omit `model:` when they intend to use the agent's model so the agent file remains the single source of truth.)
   - Flag multi-turn primary-session commands (without `subagent: true`) that set a `model:` override, because doing so permanently switches the user's active session model for subsequent turns.

---

## Step 5: Present the Structured Audit Report

Structure your response in four clear sections:

1. **OpenCode Go Catalog Snapshot & What's New**:
   - Summary table of current eligible (`training: false`) Go chat models with release dates, featured status, variants, modalities, 5-hour request estimates, monthly limits, and ZDR status.
   - Brief note on any newly added models, expiring discounts, and which models were excluded due to `training: true`.
2. **Current Architecture & Model Resolution Map**:
   - Table showing the Root Default (`opencode.json(c)`), Built-In & Hidden Maintenance Agents (`build`, `plan`, `general`, `explore`, `compaction`, `title`, `summary`), Custom Agents (`agents/`), Commands (`commands/`), and Skills (`skills/`), how models inherit/resolve (`Command → Agent → Root/Session`), and the task requirements imposed by loaded skills.
3. **Component-by-Component Audit Verdicts**:
   - Assign one verdict per configured surface (including root `model`, built-in/maintenance agents in `opencode.json(c)`, custom agents, and commands):
     - `KEEP` — Current model and variant remain optimal.
     - `TUNE VARIANT` — Keep the model, but add or adjust `#variant` for better latency or reasoning depth.
     - `CONSIDER SWITCH` / `UPGRADE` — A different Go model offers better task fit, reasoning, or allowance efficiency (list top 1–2 replacements with trade-offs).
     - `CLEAN UP OVERRIDE` — Remove redundant or session-mutating command-level `model:` overrides.
4. **Interactive One-by-One Application of Recommended Changes**:
   - Present a numbered summary checklist of any recommended changes.
   - If there are recommended changes, walk the user through them **one by one** using the `question` tool (with the recommended option listed first and marked `(Recommended)`).
   - After the user answers each question, resolve any symlink on the target file (`readlink -f`) and immediately apply the edit to the canonical target file before asking the next question (so file symlinks like `opencode.jsonc` are never replaced with regular files and edits go straight to the underlying git-tracked source). Provide a final summary once all questions are completed.
