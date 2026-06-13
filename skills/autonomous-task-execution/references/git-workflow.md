# Git workflow — sequentially-numbered stacked branches, push every task

Phases 5 and 7 of `SKILL.md`. One task per branch; each branch created **from the
previous** so later branches contain all earlier work; **push every branch** as it lands.

## A. The stacked chain

Branches are zero-padded and sequentially numbered so the chain is self-describing and
sorts correctly:

```
git checkout <base-branch>                 # the user's working branch, e.g. dev/main
git checkout -b <prefix>-00-plan           # commit PLAN.md here — the chain root
#   ...commit the plan...
git push -u origin <prefix>-00-plan

git checkout -b <prefix>-01-<task>         # off 00 — first task
#   ...implement → browser-verify → gate → commit...
git push -u origin <prefix>-01-<task>

git checkout -b <prefix>-02-<task>         # off 01 — inherits 00 + 01
#   ...and so on
git push -u origin <prefix>-02-<task>
```

- `<prefix>` is a short kebab name for the whole effort (e.g. `feat/checkout-revamp`).
- `NN` is the zero-padded task number matching the branch-chain table in the plan doc.
- `<task>` is a 2–4 word kebab summary.
- Each branch = **one** task's concern. Keep it small and self-contained.

## B. Commit & push policy

- Commit only after the task's **gate passes** (lint/typecheck/tests/build) and, for UI,
  after **browser verification**. Never `git commit --no-verify`.
- End every commit message with the project's required co-author trailer (check
  `CLAUDE.md`/repo convention for the exact line).
- **Push every task as it lands** — `git push -u origin <branch>`. Don't accumulate
  unpushed branches; the pushed chain is the deliverable.
- After each push, update the plan doc: status → ✅, add the change-log line, record the
  PR or `pull/new/...` URL.

## C. Pull requests (stacked)

- If `gh` is authenticated, open each PR **targeting the previous branch** so reviewers
  see only that task's diff: `gh pr create --base <prefix>-0(N-1)-... --head <prefix>-0N-...`.
- If `gh` isn't available, GitHub prints a `https://github.com/<repo>/pull/new/<branch>`
  URL on push — record each in the plan doc.
- The chain-root (`-00-plan`) PR can target the base branch and carry the plan.

## D. Recovery — when the chain gets tangled

**Forgot to branch and committed on the previous branch by mistake:**
```
git branch <new-branch>                    # capture current HEAD as the new branch
git reset --hard <prev-branch@origin-sha>  # reset the previous branch to its pushed state
git checkout <new-branch>
git push -u origin <new-branch>
```

**A mid-chain branch changed and later branches must pick it up:** rebase the later
branches onto the updated earlier one, in order (`git rebase --onto <new> <old> <later>`),
re-running the gate on each before re-pushing. With many branches this is tedious — which
is why each branch should stay small and the earlier (riskier) tasks should land first.

**Never** force-push over a shared branch someone may have based work on without saying
so. In an unattended solo run on your own chain it's fine; record it in the doc.

## E. When a task fails mid-chain (the autonomous contract)

Unattended, *you* are the one who decides what happens on failure — make it predictable:

- **Gate fails:** fix it inline and re-run the gate; don't retry blindly and don't
  `--no-verify`. Record the fix in the plan doc's Corrections.
- **Hard blocker (the task genuinely can't be implemented):** stop after **one** real
  retry — a second failure of the same kind is a true blocker, not bad luck. Park the
  task `⏸` with the reason in the doc, and mark any later task that depends on it as
  blocked so the chain stays honest.
- **Keep the chain traceable:** commit and push whatever is safely committable (even a
  parked/partial branch, clearly labelled) so the numbered chain has no silent holes.
  Never delete history to hide a failure — document it.

## F. Branch-order discipline

Order matches the plan's branch-chain table: `dependency → risk → priority → difficulty`.
Front-load low-risk verifiable wins so the chain stabilises early; do wide cross-cutting
refactors last, on top of already-verified work. If task B depends on task A, A gets the
lower number and B is branched from it.
