# Changelog

## v2.0.0 — 2026-12-06
- **Step 0: pick the scale.** Inline / task / project, stated in one line. Small jobs no longer spin up an agent team.
- **Status ledger** (`STATUS.md`) with agent ids, checkpoints and the next step, for resuming after interruptions or context compaction. Durable work dir option (`<repo>/.orchestrate/`, git-excluded).
- **Worktree isolation** for parallel builders whose files might overlap; the head agent merges and tests after each merge.
- **Fresh agent vs fork** guidance.
- **Failure policy**: send back once via SendMessage, then take over or re-scope.
- **Fixed reply format** for builders (`STATUS: done|partial|blocked`, files, tests, deviations, questions). Subagents never ask the user; they report blocked.
- **Done criteria → evidence**: QA and final delivery map every criterion to pass/fail with proof.
- Work always on a branch; explicit list of gated outward actions; brief includes a cost line.
- Prompt templates moved to `references/prompt-templates.md` (auditor, scout, foundation, builder, reviewer, QA, resume, send-back) to keep SKILL.md lean.
- New evals: `small-bugfix-no-overspawn`, `resume-after-interruption`, plus a done-criteria/cost grader for task mode.

## v1.0.0
- Original skill: project mode (phases 0–5) and task mode, model-per-agent table, reports-on-disk.
