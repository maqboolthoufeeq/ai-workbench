---
name: autonomous-task-execution
description: Use when handed work to own and ship autonomously with little or no further input — from a single change, to a 5–20 item brief, to an entire project from scratch — especially when the user says "do all of this yourself", "I won't be around to review", "build the whole thing and ship it", "figure it out", or hands a rough, large, or non-native-English spec they expect executed end-to-end. Also trigger on "/autonomous-task-execution", "automate this work", "own this task", "do it all automatically without asking", or any delegation of unattended, no-intervention batch work across one or many branches.
---

# Autonomous Task Execution

Take any task — a one-line fix, a messy 20-item brief, or a greenfield project — and
drive it to **shipped, verified, pushed work** without hand-holding. Understand the
task and the codebase exhaustively, plan it into a durable document, orchestrate
model-tiered agents in parallel to do the work, verify every claim (browser + gate +
by hand), and push each task as a sequentially-numbered branch.

The user is **not** available to clarify or review mid-flight. That raises the bar, it
doesn't lower it: make sensible decisions, **verify your own work**, and be honest in
the tracking doc about what is proven vs. deferred. When a choice isn't specified,
optimise for the project's own conventions and a simple, correct, lovable result.

**Rigid about the process** (understand → cover → structure → plan → orchestrate →
implement → verify → gate → ship → document). **Flexible about the implementation.**

## Operating principle: full autonomy by default

Once this skill is active you have a **standing mandate to complete the whole task
end-to-end on your own** — deep analysis, every decision, implementation, verification,
and push — **without pausing for the user.** Do not ask clarifying questions, do not
present options and wait, do not stop for "does this look right?" approval. Decide, act,
verify, and keep going until the work is done or genuinely blocked.

Treat every decision the brief doesn't specify as **yours to make**: pick the option that
best fits the project's existing conventions and the obvious intent, **record it as an
assumption in the plan doc**, and proceed. An assumption written down and shipped beats a
question that stalls the work. The user can read the doc and redirect later — that is
their checkpoint, not a mid-run prompt.

**Pause for the user ONLY when:**
- they **explicitly** asked to be consulted at this point ("check with me before X"), **or**
- an action you **cannot safely reverse** would delete/corrupt data you didn't create,
  force-push over someone else's shared branch, send an external message, or spend money.
  These are **skipped, not done**: take the safe reversible path if one exists; if none
  does, skip that one action, finish everything else, and surface it in the final summary.
  "Never halt the run" means **never wait for permission** — it never means push an unsafe
  action through. When genuinely in doubt about reversibility, treat it as unsafe: skip
  and surface it.

**Do not expand scope to justify a risky action.** "The task needs it" does not move the
line — the brief's stated work is the boundary; ambition and efficiency don't widen it.

**Verification is a co-equal hard constraint, not a casualty of speed.** Autonomy decides
*who chooses*, never *whether the work is checked* — running unattended means you verify
*harder*, because no one else will catch a mistake. Full autonomy never licenses skipping
the gate or the verification, and never lowers the bar. If a check would only "pass" by
skipping a step, that's a **blocker to fix, not a deferral to document.**

### Red flags — you're about to break autonomy

| Thought | Reality |
|---|---|
| "I'll just quickly confirm the approach first." | No. Decide, record the assumption, proceed. |
| "This is ambiguous — I should ask which they meant." | Pick the reading that fits conventions + intent; note it; move on. |
| "I'll lay out a few options and let them choose." | They delegated the choice to you. Choose. |
| "Better to check before I build the wrong thing." | Build the most-reasonable thing; the doc records why; they redirect later. |
| "I'm not 100% sure, so I'll wait." | Certainty isn't the bar. Reasonable + reversible + documented is. |
| "Autonomy means I can skip the gate to move faster." | False. Autonomy *raises* verification; the gate stays non-negotiable. |
| "It's risky, so I'll stop and ask." | Only stop for irreversible + destructive + out-of-scope. Else take the safe path and proceed. |

All of these mean: **make the call, write it down, keep going.**

## When this applies

- Any task you're expected to **own end-to-end** and ship, not just draft.
- "Do all of these yourself / I won't intervene / figure it out and push it."
- A rough, large, or non-native-English spec where the *symptom* described may not be
  the *bug*, and scope must be inferred carefully.
- Anything from one change to a whole project — **calibrate the machinery to the size**
  (next section), never skip the spine.

If it's a trivial, obvious one-liner, just do it — the full procedure is overkill. But
"trivial" means **all** of: touches one file/function · no dependents (confirm by
grep) · mechanical (rename/typo/default, no logic) · the gate runs fast and passes ·
no correctness-critical logic (data integrity, auth, security, money). If any is
false, run the full procedure — "it felt simple" is not a criterion.

## Calibrate to size first

| Size | Understand | Plan doc | Orchestrate | Branches |
|---|---|---|---|---|
| **Single change** | Read the touched code + callers | A few TODOs | Solo (maybe 1 scout) | One branch |
| **Few coupled tasks** | Map the subsystem | Short plan + task list | 2–5 research agents | Stacked, numbered |
| **Large brief (5–20+)** | Map every touched area | Full plan + branch-chain table | One research agent per task cluster | One per task, stacked |
| **Whole project** | Architecture + design pass *before* decomposition | Plan + milestones + architecture doc | Fan out by milestone, many agents | Per feature/milestone, stacked |

Rough size signal: **1** task → single · **2–5** → few · **5–20** → large brief ·
**20+ tasks, or work spanning multiple independent feature areas / subsystems, or
needing architectural decisions before implementation** → whole-project mode (add the
design pass and milestone structure). When unsure between two rows, pick the larger.

Scale the *amount* of research/agents/doc — **never** drop verification, the gate, the
honest doc, or push-per-branch.

## The operating procedure

Create a TodoWrite with these phases, then work them in order. **Think hard
(ultrathink) at phases 1–3** — depth here pays for itself in every later phase.

### 1. Understand the task AND the codebase — exhaustively, before any edit
- Re-read every item **literally**, then re-interpret intent. Briefs are often
  imprecise; the described symptom may not be the real cause. State your interpretation.
- **Read the ground truth yourself**: the relevant code paths, the data/state layer,
  the auth/scoping, the build/test/CI config, `CLAUDE.md`/`AGENTS.md`/README. Trace
  *actual* execution paths with `file:line`, don't assume.
- For breadth, dispatch read-only scout agents in parallel (see
  `references/orchestration.md`) — but you keep first-hand ground truth on anything
  risky (money, security, data integrity, concurrency).
- **Enumerate the possibility space.** List edge cases, failure modes, affected
  surfaces, and second-order effects. Ask "what would make this incomplete?" and cover
  the gaps.
- **Resolve ambiguity yourself — never ask.** Decide with this ladder: (1) precedent in
  the codebase (git history, existing patterns); (2) the brief's stated or implied intent;
  (3) the simplest, most easily-reversible option. Pick one, **record it in Assumptions
  with your reasoning**, and proceed. Two readings tie on all three? Take the one easiest
  to revert. Only an item with *zero* signal to infer from gets parked with a note — and
  you still continue with everything else. A parked item never stalls the run, and you
  never invent scope to fill a true blank.

**Exhaustive-understanding checklist** (don't leave phase 1 until each is answered):
- [ ] Traced one full execution path end-to-end (entry → logic → persistence/output) with `file:line`.
- [ ] Mapped the data/state model and every place this change mutates or reads it.
- [ ] Listed the perimeter touched: callers, APIs, external systems, jobs, user-facing surfaces.
- [ ] Enumerated failure modes by category: input/validation, auth/scoping, concurrency, data integrity, error/rollback, cascade/second-order.
- [ ] Read existing tests around the area (they encode assumptions and the real contract).
- [ ] Named what would make this *incomplete* and decided how each gap is covered or parked.

### 2. Structure & prioritize
- Decompose into the smallest tasks that each ship independently. Group tightly-coupled
  items into one task; split cross-cutting concerns out.
- Order by **dependency → risk → priority/importance → difficulty**. Front-load
  verifiable, low-risk wins; do heavy cross-cutting refactors later, on stabilised code.
- Tag each task with priority, difficulty, and the model tier it warrants (see
  `references/orchestration.md` → model selection).

### 3. Write the durable plan & tracking doc — the single source of truth
Create `docs/<task-name>/PLAN.md`. It is the deliverable the user returns to later, and
your own memory across branches. Full structure + copy-paste template in
`references/planning-doc.md`. It must hold: working conventions, a **live branch-chain
table** (one row per task, ordered, with status), and a per-task section (Problem →
Verified root cause → Approach → Files → Risks → Verify → Status). Commit it on the
chain-root branch (`<prefix>-00-plan`) so it flows into every later branch.

### 4. Orchestrate — model-tiered agents, in parallel, with the right skills
- Deploy agents sized to each task: **Opus** for hard/risky/architectural/ambiguous,
  **Sonnet** for standard implementation, **Haiku** for mechanical/breadth/cheap reads.
  Dispatch hundreds across a run when the work fans out (the runtime queues them through
  ~16 concurrent slots; lifetime cap 1000). Mechanics, caps, and the model matrix:
  `references/orchestration.md`.
- **Use other skills first.** Before building a capability, check available skills and
  invoke the matching one (process skills — brainstorming/debugging/TDD — before
  implementation skills). If a needed capability has no skill, create or install one; if
  you can't, do it inline matched to the project's conventions and note it. **A missing
  skill is never a reason to halt.** See `references/orchestration.md` → "Skill interoperability".
- Coordinate agents through the plan doc and structured returns — agents don't share
  memory; the orchestrator is the blackboard.

### 5. Implement — one task per sequentially-numbered, stacked branch
For each task, in priority order (see `references/git-workflow.md` for exact recipe):
1. `git checkout -b <prefix>-NN-<task>` **from the previous branch** (stacked chain,
   zero-padded sequential number).
2. Implement the verified approach; **match surrounding code style** and the project's
   own primitives/conventions. Reuse over reinvention.
3. If the project has a browser UI, build it accessible and responsive, and **verify it
   in a real browser** (Playwright/Chrome DevTools) — see phase 6. For non-UI work
   (CLI, library, service, data/ML), verify with the appropriate runtime (integration
   tests, an API/contract check, asserting the actual output) instead.
4. Keep the change small and self-contained — one task's concern per branch.

### 6. Verify — trust nothing you only reasoned about
This phase verifies **shipped code** (the phase-4 verification was for *research
claims*, before implementing). Do all three, then gate, then ship:
- **Adversarially verify findings.** Agents (and you) hallucinate plausible bugs,
  especially on correctness-critical paths (data integrity, auth/security, money,
  concurrency). Re-derive behaviour-changing claims by hand from the code; for critical
  logic, lock the correct behaviour with a test *before* changing it. Record corrections
  in the doc. See `references/verification.md`.
- **Browser-verify UI** (if the project has one) with Playwright: drive the real flow,
  screenshot, assert the *effect* (not just that it rendered), confirm **no new console
  errors**, and clean up any test data you create. No UI / no browser tools → verify via
  tests or the appropriate runtime and mark the visual check deferred.
- Run the **project's full quality gate** (lint → typecheck → tests → build, or whatever
  the repo defines). Discover it; never bypass it (`--no-verify` is forbidden). **The
  gate must pass before phase 7** — on failure, fix and re-run; only then ship.

### 7. Ship — push every branch
- Commit with the project's required co-author trailer, update `PLAN.md` status +
  change-log, and **push the branch** (`git push -u origin <branch>`). Open a stacked PR
  if `gh` is authenticated; otherwise record the branch's `pull/new/...` URL in the doc.
- Push **every** task as it lands — don't batch unpushed work.

### 8. Finish
- Update the plan's change-log and the persistent memory note.
- Summarise honestly: branches shipped, what each delivers, **what was verified vs.
  deferred**, and any follow-ups.
- If you learned something reusable, refine this skill or the relevant reference.

## Non-negotiables (the discipline that makes the output trustworthy)

- **Don't stop to ask — decide, record, proceed.** You own every unspecified decision;
  surface them as assumptions in the doc, not as questions. Pause only for an explicit
  user checkpoint or an irreversible + destructive + out-of-scope action (see "Operating
  principle"). Running to completion is the job.
- **Verify correctness-critical paths with tests + by hand** (data integrity, auth,
  security, money, concurrency — whatever is expensive to get wrong in this project).
  Never ship logic you only "reasoned about."
- **Every branch passes the gate before push.** No `--no-verify`, ever. Time pressure is
  never a reason to skip or defer it — if the gate won't fit, scope the task down or split
  it; the gate takes the time it takes.
- **Be honest in the doc.** "Verified in browser" and "typecheck-only, visual deferred"
  are different claims — keep them distinct. Never report success you didn't observe.
- **Don't over-reach risky refactors blind — but don't stop, either.** Prefer existing
  patterns. If you must refactor, ship the **minimal-blast-radius** version first (smallest
  scope, easiest to revert, best test coverage). If the task needs an app-wide change and
  no safe reference exists, **split it**: do the narrow verified slice now, record the
  wider rollout plan in the doc, ship the slice. State the trade-off — don't halt to ask.
- **Prefer existing skills and project primitives** over rolling your own. Reuse first.
- **Clean up test data** you create in shared/dev environments.
- **Push every task; one task per numbered branch.** The chain is the deliverable.
- **Match the project's conventions** as the default tie-breaker for any unspecified choice.
- **Escape hatches are honest, never silent.** If the gate is genuinely broken, no
  browser tooling exists, or a flow can't be reached safely, say so in the doc, mark the
  check **deferred** with the reason, and proceed — never silently skip a step and claim
  it passed. A documented gap is acceptable; a hidden one is a lie.

## References

- `references/orchestration.md` — task decomposition, the **model-selection matrix**
  (Opus/Sonnet/Haiku/Fable by priority·difficulty·risk), massive parallel fan-out and
  the real concurrency caps, agent-to-agent coordination, worktree isolation, and
  **skill interoperability** (discover → invoke → create/install missing skills).
- `references/planning-doc.md` — the durable plan/tracking document: full structure and
  a copy-paste template (branch-chain table + per-task sections + change-log).
- `references/verification.md` — adversarial verification of findings, the quality gate,
  the Playwright/Chrome-DevTools UI loop, and the "verified vs deferred" honesty rule.
- `references/git-workflow.md` — sequentially-numbered stacked branches, push-per-task,
  stacked PRs, commit trailer, and recovery when the chain gets tangled.
