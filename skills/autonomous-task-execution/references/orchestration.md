# Orchestration — decomposition, model-tiered agents, parallel fan-out, skills

Concrete mechanics for phases 1, 2, and 4 of `SKILL.md`. Adapt to the host
environment; the shapes are what matter.

## A. Decompose & prioritize

Turn the brief into the smallest tasks that each ship independently.

1. **Cluster** tightly-coupled items into one task — things that change together and
   verify together (e.g. a data entity + its handler + its validation, or a UI component
   + its action + its metadata). **Split** cross-cutting concerns (a shared primitive, a
   data-layer change, a config schema) into their own earlier task so later tasks build
   on them.
2. Score each task on three axes:
   - **Priority/importance** — user impact, does it unblock other tasks.
   - **Difficulty/complexity** — `low | medium | high` (ambiguity counts as difficulty).
   - **Risk** — money, security, data integrity, concurrency, migrations, wide blast radius.
3. **Order** by `dependency → risk → priority → difficulty`. Front-load verifiable
   low-risk wins; defer heavy cross-cutting refactors until the code under them is stable.
4. Record the scores in the plan doc — they drive both branch order and model selection.

## B. Model-selection matrix

Match the model to the task's difficulty × risk. Current model IDs: Opus 4.8
(`claude-opus-4-8`), Sonnet 4.6 (`claude-sonnet-4-6`), Haiku 4.5
(`claude-haiku-4-5`), Fable 5 (`claude-fable-5`).

| Task profile | Model (`agent(..., {model})`) | Why |
|---|---|---|
| Architecture, ambiguous design, correctness-critical paths (data integrity, auth/security, money/ledgers, concurrency), anything risky to get wrong | **opus** | Deepest reasoning where a wrong answer is expensive. |
| Standard, well-scoped implementation; focused refactor; targeted research | **sonnet** | Strong default for most build work. |
| Mechanical edits, broad read-only sweeps, file/keyword discovery, formatting, high-fan-out scouting | **haiku** | Cheap + fast; spend the breadth budget here. |
| Naming, copy, creative/edge exploration | **fable** | Optional; use when variety/voice matters. |

**Default: omit `model`** and the agent inherits the main-loop (session) model — almost
always correct. Then adjust against the matrix: override **down to haiku** when the task
is below the session model's tier (mechanical/breadth), **up to opus** when it's above
(hard/risky). Don't put opus on grep-the-repo, and don't put haiku on a correctness-
critical path. When unsure, omit. Note the chosen tier in the plan doc.

### Layering models within one hard task

A single hard task can use **several models in sequence**, not just one — this is the
high-value orchestration the matrix's one-row-per-task view doesn't show:

- **research (opus)** → deeply understand + propose an approach, returns a structured plan,
- **implement (sonnet)** → execute that plan,
- **verify (opus)** → adversarially check the result against the plan and the code.

Chain them with `pipeline()` so each stage feeds the next (each agent returns a schema'd
object the next stage consumes). Reserve this for genuinely high-difficulty/high-risk
tasks; standard tasks don't need the extra passes.

## C. Parallel fan-out — the real mechanics and limits

Use the **Workflow** tool for deterministic multi-agent orchestration; use individual
**Agent** calls for one-off independent work. Honest limits (state them in the doc, don't
imply more):

- **Concurrency:** ~`min(16, cores-2)` agents run at once *per workflow*; extra calls
  **queue** and run as slots free. You can dispatch **hundreds** in one run and they all
  complete — "100+ agents" means *scheduled across the run*, not 100 literally at once.
- **Lifetime cap:** 1000 agents per workflow run. **Per-call cap:** ≤4096 items in one
  `parallel()`/`pipeline()`.
- **Cost is not free.** Fan out where breadth genuinely helps (independent research,
  per-file transforms, multi-lens verification). Don't fan out tightly-sequential work
  or trivial tasks.

**Default to `pipeline()`** (each item flows through all stages independently, no
barrier) over `parallel()` (barrier — awaits everything). Use a barrier only when a
stage genuinely needs *all* prior results together (dedup/merge, early-exit on zero).

Read-only research scout — structured return schema (per task cluster):

```
{ taskId, title, summary,
  relevantFiles: [{path, role}],
  currentBehavior,        // how it works today, WITH file:line
  rootCauseOrGap,         // the precise cause / missing piece
  recommendedApproach,    // grounded, fits existing patterns
  filesToModify: [{path, change}], newFiles?: [{path, purpose}],
  risks: [string], migrationNeeded: bool,
  complexity: "low"|"medium"|"high" }
```

Scout prompt preamble: *"Senior engineer doing DEEP read-only research on <repo>.
Stack: <one-line stack>. Read CLAUDE.md/AGENTS.md first. Trace ACTUAL execution paths
and cite file:line. Do NOT edit. Name exact functions/components/routes/columns. Return
via the structured schema."* Give each scout the relevant skills to load (below).

The canonical review/verify shape (pipeline so each finding verifies as soon as its
research lands — see `references/verification.md` for the verify half):

```js
const results = await pipeline(
  TASKS,
  t => agent(t.researchPrompt, {label: `research:${t.id}`, phase: 'Research',
                                model: t.model, schema: FINDINGS_SCHEMA}),
  found => parallel(found.findings.map(f => () =>
    agent(`Adversarially verify, default to refuted if unsure: ${f.claim}`,
          {label: `verify:${f.id}`, phase: 'Verify', schema: VERDICT_SCHEMA})
      .then(v => ({...f, verdict: v}))))
);
```

## D. Worktree isolation for parallel edits

When multiple agents **mutate files in parallel** and would otherwise collide, give each
its own git worktree: `agent(prompt, {isolation: 'worktree'})` (Workflow) or
`isolation: "worktree"` (Agent tool). It's expensive (disk + setup) and auto-cleaned if
unchanged — use it **only** for genuine parallel writes, not for read-only work.

## E. Agent-to-agent coordination

Agents don't share memory. Coordinate through:
- **Structured returns** — each agent returns data (use `schema`), the orchestrator
  composes it. This is the primary channel.
- **The plan doc** — the durable blackboard for cross-task decisions and findings.
- **A shared findings file** the orchestrator writes between stages, when later agents
  need earlier agents' output. With 10+ agents, make this concrete: write each stage's
  structured results to a file (e.g. `/tmp/<task>-findings.json`), pass its path into the
  next stage's prompts, and update it after each stage completes before dispatching the next.
- **A coordination MCP if present** — if a shared-memory/swarm tool is available in the
  environment (e.g. `memory_store`/`memory_search`, `swarm_init`/`agent_spawn` via
  ToolSearch), use it as the blackboard and tell agents to read/write it. Check for it;
  don't assume it.

Tell every dispatched agent exactly what to return and which skills to load — they start
fresh with no context from this conversation.

## F. Skill interoperability — discover, invoke, create, install

**Always prefer an existing skill over rolling your own.**

1. **Discover.** Check the available-skills list (surfaced in system reminders / the
   Skill tool). Match by capability: process skills *first* (brainstorming, systematic
   debugging, TDD, writing-plans), then implementation skills (frontend-design,
   mcp-builder, deep-research, etc.).
2. **Invoke.** Use the Skill tool in the main loop. **Subagents do not inherit your
   skill list** (the system reminder isn't passed to them), so don't assume they'll find
   the right one — in the agent's prompt, explicitly list the relevant available skills,
   say which one matches, and instruct it to load that skill by name (subagents can use
   skills too).
3. **Create a missing skill.** If a needed, reusable capability has no skill, build one
   with the `skill-creator` (or `plugin-dev:skill-development`) skill, then use it.
   Worth it only when the capability recurs — otherwise just do the work inline.
4. **Install a missing skill/plugin.** If the environment supports plugins/marketplaces
   (e.g. a `/plugin` marketplace, an MCP server that provides tools), install/enable it,
   then use it. If you cannot install in this environment, **say so in the doc** and
   proceed with a hand-rolled equivalent — never silently skip the capability.

Be honest about environment limits: you can't always "download" arbitrary skills at
runtime. Discover and reuse what's there, create what's clearly reusable, and document
what you couldn't get.
