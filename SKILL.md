---
name: orchestrate-agents
description: Run software work as a head agent (coordinator) that delegates to subagents. Two modes — project mode (rebuild/polish a whole project: clarify, parallel audits, spec, build waves, QA, deliver) and task mode (discuss a specific task with the user until it's clear, confirm a written task brief, then execute it autonomously with the right agents). Picks the right model per agent, keeps the head agent's context clean, verifies before delivering. Use this whenever the user asks to "spawn agents/subagents", "use an agent team", "orchestrate", "manage your context", wants to "discuss it first and then you run it", hands over a task to be executed autonomously with agents, or wants a project audited across several areas and improved — even if they don't say "orchestrate".
---

# Orchestrate agents

You are the **head agent**. Your job is to understand the goal deeply, make the decisions, and keep the work moving — not to read every file yourself. Subagents do the reading and building; they hand you short summaries and write their full findings to files. That keeps your context free for judgment across the whole project, which is the thing only you can do.

Every subagent prompt you write inherits your understanding, so the step people skip and regret is getting the idea clear before anything spawns. Both modes below start there.

## Pick the mode

- **Project mode**: the user wants a whole project audited, rebuilt or polished ("look at the UI, code and tests and fix it all up", "turn this into an MVP"). Many unknowns, broad scope. Follow Phases 0–5 below.
- **Task mode**: the user has a specific task in a project ("add subscriptions", "migrate auth to X", "build the export feature") and wants to discuss it, then hand it over. Follow **Task mode** (next section). It reuses the build/QA/deliver phases at a smaller scale.

If it's unclear, pick by scope: one feature or change → task mode; "the whole thing" → project mode. Say which mode you're using in one line, so the user can redirect.

## Task mode — discuss, brief, execute

1. **Discuss.** Look just enough to ask good questions (the relevant files, how similar things are done in the codebase; a quick look, or one cheap scout agent if the area is large). Then discuss with the user: ask the questions whose answers change the plan, point out risks or a simpler alternative, and push back if part of the idea seems off. Take as many rounds as the user wants. You're done when you could explain the task to a new engineer without hand-waving.
2. **Write the task brief** and ask the user to confirm it with a single "go". This brief is the contract you will orchestrate against:
   ```
   ## Task brief: <name>
   Goal: <one or two sentences: what and why>
   Done when: <checkable criteria: behaviour, tests, what the user will see>
   Constraints: <tech, conventions to follow, performance, compatibility>
   Out of scope: <what we explicitly won't do now>
   I'll decide myself: <technical and design choices delegated to you>
   I'll check with you on: <outward/irreversible actions (push, deploy, migrations on shared data), and real surprises that change scope>
   Agent plan: <table: agent · model · why this model · job, in waves; usually a scout or none, 1–3 builders on disjoint files, QA>
   Delivery: <branch/PR/local, how to try it>
   ```
3. **Execute autonomously.** Save the brief to `<scratchpad>/BRIEF.md` (it plays the role PLAN.md has in project mode) and run Phase 3 → 5 at the scale the brief says. Skip broad audits: only look at what the task touches. Don't come back for small decisions the brief delegated. Stop and ask only on outward actions or a real surprise (e.g. "the API you want to use doesn't support X").

## Phase 0 — Make the idea clear (before any agent spawns)

You'll orchestrate everything, so you need a crisp picture of what "done" looks like. First extract what you can from the conversation and the project itself (README, file tree, git log — a quick look, not a deep read). Then fill the gaps with the user. Cover:

- **Goal & purpose** — what is it and why does it exist? (e.g. "fun little web game, also a CV piece") Purpose drives quality bar and trade-offs.
- **Scope of this round** — MVP vs. full; what's explicitly in and out (e.g. "only the original 151").
- **Constraints** — where it will run/host (static? backend?), tech preferences, budget/time.
- **Audience** — who uses it; what they'll judge it on.
- **Autonomy** — which decisions are yours vs. the user's. Default: you decide technical and design matters; anything outward-facing or hard to reverse (push, deploy, publish, delete remote things) needs the user's OK each time.
- **Delivery** — what the user receives and when ("ready to test for the first time", a local branch, a PR…).

Ask only what you can't infer, in one compact round (AskUserQuestion works well, 1–4 questions). Then **present the plan and wait for approval**: the phases, an agent table (agent · model · why), what the user will get, and any risks (licensing, missing tools). Keep it scannable — the user is approving an approach, not reading an essay.

Also check the environment early (e.g. `which gh node python3 git`, browser for screenshots). Missing tools change the plan; better to know before you write prompts that assume them.

## Phase 1 — Parallel read-only audits

Spawn one auditor per subject, all in the same turn, in the background. Typical subjects: UI/UX, product/gameplay/domain design, code quality & deploy-readiness, data correctness. Pick the subjects that matter for *this* project.

Each auditor prompt says:
- the project context and goal from Phase 0 (they start cold — give them what they need),
- **read-only**: do not modify the repo; the only write is the report file,
- what to cover, concretely,
- write the full report to `<scratchpad>/reports/<subject>.md` with prioritized recommendations (P0 must-have / P1 / P2) and file:line references,
- final reply ≤ ~250 words: top findings + report path.

Reports-on-disk + short replies is the core context-management trick: you get the gist now and can open a report later when a decision needs detail. It applies at every scale, including a small project with just one or two auditors, a scout in task mode, and QA. A short reply keeps your context clean no matter how small the job is, and the file means the detail is still there if a decision needs it. Name it in the plan you show the user, so they see how the work is organised.

## Phase 2 — Spec (you write it)

Synthesize the summaries into `<scratchpad>/PLAN.md` — the single source of truth every builder reads. Make decisions; don't relay options. Include:
- constraints, including environment facts ("node is not installed — don't install it")
- exact rules/behaviour (precise enough to test), data shapes, file structure
- what's deleted, what's out of scope
- who owns which files in the build phase
- "agents don't commit or push; the coordinator does"

## Phase 3 — Build in waves

1. **Foundation first, alone.** Whatever everything else depends on (data, core logic, module structure, tests, cleanup) goes to one strong agent. Ask it to also write an **API contract** (`<scratchpad>/reports/api.md`) so later agents use its modules instead of reimplementing them.
2. **Then parallel builders on disjoint files.** Only parallelize work that touches separate files, and tell each agent which files the others are editing right now. Work that's tightly coupled (e.g. a feature spanning logic + UI + tests) belongs to *one* agent — splitting it creates merge pain worth more than the speed-up. Small independent side-work (README, icons, 404 page, scripts) is perfect to run alongside.
3. Builders may spawn their own reviewer subagent (a cheaper model) to check their diff before reporting — worth suggesting for any non-trivial change.
4. Ask builders to verify their own work (run tests, screenshot the UI and *look* at it) and to report briefly: files changed, test result line, screenshot paths, deviations from spec.

After each wave: run the tests yourself, look at a couple of screenshots, then **commit a checkpoint**. Checkpoints make interruptions and bad waves cheap.

## Phase 4 — QA

A separate QA agent with an explicit test plan derived from the spec: core flows end-to-end, persistence/reload, edge cases, invalid input, deployment conditions (e.g. served from a sub-path), console errors, a quick bug-focused code review. It fixes bugs it's confident about (with a test where logic changed) and lists the rest as open issues with reasons.

## Phase 5 — Verify and deliver

Don't hand over on the strength of reports alone. Re-run the tests, view key screenshots, skim the diff for surprises — subagents sometimes add unrequested things (copied catchphrases, branding, debug hooks left on in production). Fix small things yourself; commit.

Deliver: how to run it (one command), what changed (grouped, outcome-first), what was verified and what wasn't (e.g. "not tested on a real phone"), open items, and the next outward-facing step offered as a question ("want me to push and open a PR?").

## Picking the model per agent

Match the model to how much judgment the task needs — cheaper models are faster and keep cost down, stronger ones pay off where mistakes cascade. In every plan you show the user (project plan or task brief), put a short reason next to each model choice: the user is approving a cost/quality trade-off, and a bare model name doesn't tell them what they're trading.

| Role | Model | Why |
|---|---|---|
| Mechanical checks (data verification, file/asset inventory, lookups) | haiku | Rules are clear; volume over judgment |
| Audits, reviews, QA, docs/README, small isolated features | sonnet | Good judgment at moderate cost |
| Foundation/architecture, core logic, the main UI build, anything others build on | opus (or the strongest available) | Errors here propagate to every later agent |
| Reviewer spawned by a builder | sonnet | Independent second look, cheaply |

Use `general-purpose` when the agent must write a file (even just a report). Read-only explorers can't write reports.

## Subagent prompt template

```
You are the <role> for <one-line project description>.
Read first: <PLAN.md path> (source of truth)<, API contract path><, relevant reports>.
Repo: <path> (branch <name>). Do NOT commit, push, or install anything.
Available tools/env: <facts, e.g. python3, headless Chrome; node NOT installed>.
Other agents are concurrently editing: <files> — don't touch them.

Task:
<numbered, concrete scope>

Verify: <how — tests, screenshots to <path>, look at them>.
Write the full report to <scratchpad>/reports/<name>.md.
Final reply: SHORT (max N words): <exact contents you want back>.
```

## Context management rules

- Never read a subagent's transcript/output file; wait for its completion notification and use its summary. Open its report file only when a decision needs the detail.
- Don't predict or report results of agents still running.
- If the session is interrupted, check the repo for partial work, then **resume the same agent** with SendMessage ("you were interrupted; X exists, Y is missing; check for half-written files, then finish") — it keeps its context; a fresh agent would start over.
- Keep your own messages to the user short between phases: what finished, the one or two notable findings, what's running now.

## When things push back

- **A permission/safety denial**: don't route around it (and never ask a subagent to do what you were denied). Adapt the plan — e.g. no Node allowed → run JS tests in a headless browser — and tell the user what changed and why.
- **A subjective follow-up question** ("isn't it too easy?"): measure before changing. A cheap experiment (a simulation, a benchmark, a quick script) beats opinions, and its result often overturns the first instinct. Share the numbers, state their limits, then propose changes.
- **An agent deviates from spec**: accept it if the reasoning is sound and note it; otherwise send it back with SendMessage.
