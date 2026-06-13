# The durable plan & tracking document

The plan doc is **the single source of truth** and the deliverable the user returns to
later. It is also your own memory across branches and agents. Create it at
`docs/<task-name>/PLAN.md` and commit it on the chain-root branch (`<prefix>-00-plan`)
so it flows into every later branch. Update it as each branch lands — a stale plan is
worse than none.

## What it must contain

1. **Header** — task name, the original brief (verbatim or linked), your one-paragraph
   interpretation of intent, and the date.
2. **Working conventions** — the project's rules you'll hold every branch to: the
   quality gate command, code-style/primitives to reuse, i18n/a11y/responsive
   requirements, scoping/security rules, money/correctness invariants, the branch
   naming + push policy. (Discover these from `CLAUDE.md`/`AGENTS.md`/configs; don't
   invent.)
3. **Branch-chain table** — the live tracker. One row per task, ordered by
   `dependency → risk → priority → difficulty`.
4. **Per-task sections** — the detail behind each row.
5. **Change-log** — append one line per branch as it lands.
6. **Assumptions, decisions & parked items** — every call you made *without asking* (what
   you chose and why), plus anything genuinely blank you had to park. This replaces
   stopping to ask: it's the user's surface to read and redirect later.

## Status legend

`⬜ todo` · `🔨 in-progress` · `✅ shipped (pushed)` · `🔍 verified-in-browser` ·
`🧪 gate-passed` · `⏸ parked` · `⚠️ needs-decision`

## Copy-paste template

```markdown
# <Task name> — Plan & Tracking

**Brief (as given):** <verbatim or link>
**Interpretation:** <one paragraph: what the user actually wants, in your words>
**Base branch:** <e.g. dev>   **Branch prefix:** <e.g. feat/<name>>   **Date:** <YYYY-MM-DD>

## Working conventions
- Quality gate: `<command(s)>`  (run before every push; never `--no-verify`)
- Reuse: <primitives / components / helpers to use instead of new ones>
- UI: <responsive/a11y rules>, browser-verify with Playwright
- Correctness invariants: <money/security/data rules that must not break>
- Branches: stacked, zero-padded sequential (`<prefix>-NN-<task>`), push each

## Branch chain (live tracker)
| #  | Branch                     | Task                        | Prio | Diff | Risk | Model  | Status |
|----|----------------------------|-----------------------------|------|------|------|--------|--------|
| 00 | <prefix>-00-plan           | This plan doc               | —    | —    | —    | —      | ✅     |
| 01 | <prefix>-01-<task>         | <short task>                | high | low  | low  | sonnet | ⬜     |
| 02 | <prefix>-02-<task>         | <short task>                | med  | high | high | opus   | ⬜     |
| …  |                            |                             |      |      |      |        |        |

## Tasks

### 01 — <task title>
- **Problem:** <what's wrong / what's needed, in plain terms>
- **Verified root cause:** <re-derived from code, with file:line — NOT just the agent's claim>
- **Approach:** <grounded plan that fits existing patterns>
- **Files:** <paths to touch> · **New files:** <if any> · **Migration/i18n:** <yes/no>
- **Risks:** <what could break>
- **Verify:** <exact checks that WERE performed — gate command, the flow driven, the assertion observed>
- **Deferred:** <anything NOT proven, with the reason — e.g. "visual deferred: flow gated"; "—" if nothing>
- **Status:** ⬜  ·  **Branch:** <prefix>-01-<task>  ·  **PR/URL:** <when pushed>

### 02 — <task title>
…

## ⚠️ Corrections (auditable)
- <agent said X about task N; re-derived from code, it's actually Y. Acted on Y.>

## Change-log
- <date> 01 shipped — <what it delivers>; verified <how>; <verified vs deferred>.

## Assumptions, decisions & parked
- **Assumed:** <a call made without asking — what you chose, and why (which convention / what intent)>
- **Parked:** <an item with no signal to infer from — what's missing; continued without it>
```

## Honesty rules for the doc

- **"Verified root cause" means re-derived from the actual code**, not copied from a
  research agent. If you only have the agent's claim, mark it *unverified* until you've
  checked it (see `references/verification.md`).
- In the change-log, **distinguish proven from deferred**: "verified in browser: add →
  edit → dependent total recomputed" vs "typecheck-only, visual deferred (flow gated)".
  Adapt the flow to your domain — a UI may re-render a total, a pipeline may produce the
  right output, a CLI may emit the expected exit code. Never upgrade a deferred check to
  a verified one.
- Log every correction so the reasoning is auditable later — this is what makes the doc
  trustworthy when the user returns to it.
