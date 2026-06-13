# Verification — adversarial findings, the gate, and the browser loop

Phase 6 of `SKILL.md`. The output is only trustworthy if every behaviour-changing claim
is proven, not reasoned about. Three layers: adversarial verification of findings, a
real-browser check for UI, and the project's quality gate.

## A. Adversarially verify findings — trust nothing on the critical path

Research agents (and you, under time pressure) **hallucinate plausible bugs**, especially
around signs, money, caching, concurrency, and security. Before acting on any finding
that changes behaviour:

1. **Re-derive it by hand from the actual code.** Read the real function and confirm the
   claim is true. (Example: an agent flags an operation and its inverse as "wrongly
   signed/ordered" when the pair actually cancels correctly — "fixing" it would corrupt
   every call. Substitute your domain's equivalent: a balance reversal, an
   increment/decrement, an enable/disable, a push/pop.)
2. **For correctness-critical logic — data integrity, auth/scoping, idempotency,
   concurrency, money/ledgers — lock the correct behaviour with a pure unit test
   *before* changing surrounding code.** The test is the proof, not your confidence.
3. **Record each correction** in the plan doc ("⚠️ agent said X, re-derived as Y, acted
   on Y") so the reasoning is auditable.

For higher assurance on a risky claim, dispatch **multiple independent verifiers with
distinct lenses** (correctness, security, does-it-actually-reproduce) and require a
majority to agree it's real before acting — prompt each to *try to refute* it and default
to "refuted" when unsure. Diversity of lens catches what redundancy can't.

**Watch-list of claims that are often wrong** (domain-agnostic): "the sign/direction is
inverted" on an operation + its inverse that actually cancels correctly; "this operation
lacks a corresponding reverse" on state that was already handled (double-application);
"remove X from the shared cache/state layer" when other code depends on it; "migrate the
whole codebase to library/pattern Y" as a blind wide refactor without re-testing the
affected subsystems. Treat any similar claim with suspicion.

## B. Browser verification for UI (Playwright / Chrome DevTools)

**Applies only if the project has a browser UI.** No UI (CLI, library, service, data/ML
job)? Verify behaviour with the appropriate runtime instead — integration tests, an
API/contract check, a real invocation asserting the actual output/exit code — and skip
to the gate. No browser tooling available even though there is a UI? Fall back to tests +
code review and **mark the visual check deferred** (Section D).

Any user-facing change gets driven in a real browser, not just typechecked:

1. **Find the dev server** (often already running — check the listening port) or start it.
2. **Navigate → screenshot → read it.** Confirm the change actually rendered.
   (Playwright: `browser_navigate`, `browser_take_screenshot`, `browser_snapshot`.)
3. **Exercise the real flow** with clicks/typing/keys (prefer stable selectors: `#id`,
   roles, test ids over brittle text). Don't stop at "it rendered."
4. **Assert the effect, not the appearance.** After editing a value, confirm the
   dependent state/UI actually recomputed (e.g. a derived total, a status, a count).
   After a delete, confirm the row is gone *and* any dependent summary/aggregate moved
   with it.
5. **Confirm no NEW console errors** (`browser_console_messages` at error level). A
   pre-existing, expected error (e.g. a 403 for a non-admin probe) is not a regression —
   know the difference before counting it.
6. **Clean up any test data** you created in shared/dev environments; leave the data and
   state consistent.
7. **If a flow is gated** (onboarding/role/permission you can't satisfy), do the minimal
   safe setup to reach it (a disposable test account, a dev feature flag — note it), or
   fall back to typecheck + careful review and **say so in the doc** — don't claim a
   browser verification you didn't do.

If no browser tooling is available in the environment, state that and rely on the gate +
review — and mark the visual check as deferred.

## C. The quality gate

Every branch passes the project's full gate **before** push. `--no-verify` is forbidden.

1. **Discover the gate** — don't assume. Check, in order: a pre-commit hook
   (`.husky/`, `.pre-commit-config.yaml`, `.git/hooks`), CI config
   (`.github/workflows`, etc.), and package scripts (`package.json`, `Makefile`,
   `justfile`, `pyproject.toml`). The gate is whatever the project runs to accept code.
2. **Typical shape** (run the project's actual commands):
   ```
   <i18n/format check>   # if the project has one (locale parity, etc.)
   <lint>                # warnings usually OK; errors block
   <typecheck>           # run after each edit batch — fastest failure signal
   <tests>               # the project's test runner, in CI mode
   <build>               # if shipping requires a successful build
   ```
3. **Run typecheck after every edit batch** — it's the fastest way to catch a break,
   faster than waiting for the full hook on commit. If a declared dependency is missing
   locally, install deps first.
4. **Migrations:** after a schema change, generate + apply the migration and **confirm
   the change actually took** (query the schema), not just that the tool said
   "up to date." Migration tools can silently skip; "no error" is not proof.
5. The gate runs automatically on `git commit` if a hook exists — but run it manually
   first so a failure doesn't leave a half-made commit.

## D. Verified vs deferred — the honesty rule

These are different claims; keep them distinct everywhere (doc, change-log, summary):

- **Verified** — you observed the correct effect (test passed / browser flow confirmed
  the result / schema query showed the column).
- **Deferred** — you reasoned it's correct but didn't observe it (flow gated, tooling
  unavailable, non-deterministic environment). Say *why* it's deferred and what would close it.

**Deferral is only ever for a *technical* blocker — never time or convenience.** Legit:
the flow is gated by a permission you can't satisfy; the tooling isn't available in this
environment; the system is non-deterministic and can't be reliably asserted. Not legit:
"verification is slow", "moving fast matters", "it probably doesn't need it". State the
exact blocker and what would close it.

Never round a deferred check up to "verified." A skill that lies about what it proved is
worse than one that admits a gap.
