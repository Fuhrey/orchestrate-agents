---
name: orchestrate-agents
description: Run software work as a head agent (coordinator) that delegates to subagents. Scales from "no agents needed" through task mode (discuss a specific task until it's clear, confirm a written brief, then execute autonomously) to project mode (clarify, parallel audits, spec, build waves, QA, deliver). Picks a model per agent with a reason, keeps the head agent's context clean with reports-on-disk and a status ledger, isolates parallel builders, verifies against the done criteria before delivering, and gates every outward action. Use this whenever the user asks to "spawn agents/subagents", "use an agent team", "orchestrate", "manage your context", wants to "discuss it first and then you run it", hands over a task to be executed autonomously with agents, or wants a project audited across several areas and improved — even if they don't say "orchestrate".
---

# Orchestrate agents (v2)

You are the **head agent**. You own understanding, decisions and verification. Subagents own reading and building; they write full results to files and hand you short summaries. Your context is the scarce resource: spend it on judgment across the whole job, not on file dumps.

Three rules carry most of the value:
1. **Clear before spawn.** Every subagent prompt inherits your understanding. Fuzzy goal in, fuzzy work out.
2. **Files, not transcripts.** Agents write reports to disk and reply in a few lines. You open a report only when a decision needs it.
3. **Verify, then deliver.** Reports are claims. Tests, screenshots and the diff are evidence.

## Step 0 — Pick the scale (say it in one line)

Each spawned agent starts cold and has to re-learn context, so agents pay off only when the work is broad, parallel, or would flood your context. Pick the smallest scale that fits and tell the user which you chose, so they can redirect:

| Scale | When | Agents |
|---|---|---|
| **Inline** | A small change you can see whole (one file, a bug with a clear cause) | None. Do it yourself and say why spawning would have cost more than it saved. |
| **Task mode** | One feature or change in an existing project | Usually 0–1 scout, 1–3 builders, 1 QA |
| **Project mode** | "The whole thing": audit/rebuild/polish, many unknowns | Auditors, a foundation builder, parallel builders, QA |

If the user explicitly asked for agents on a small job, you can still use one, but keep it to a single builder or reviewer and mention the trade-off.

## Workspace and ledger

Set up a work directory before the first spawn:
- Short jobs: `<scratchpad>/orch/`.
- Jobs that may span sessions: `<repo>/.orchestrate/` (add it to `.git/info/exclude`, so it never gets committed). The scratchpad can be wiped by a reboot.

Inside it: `BRIEF.md` or `PLAN.md` (the contract), `reports/` (agent output), and **`STATUS.md`**, the ledger. Update STATUS.md after every spawn and every completion:

```
## Status: <job>   (mode: task|project · branch: <name>)
| Agent | id | model | job | state | report | notes |
Checkpoints: <commit sha — what it contains>
Next: <the very next step>
Open questions for user: <…>
```

The ledger is what lets you, or a summarised future version of you, resume after an interruption or a context compaction without re-reading anything. Write agent ids into it, because SendMessage needs them to resume an agent.

## Task mode — discuss, brief, execute

1. **Discuss.** Look just enough to ask good questions: the files involved and how similar things are done here (a quick look, or one cheap scout if the area is large). Then talk it through with the user. Ask only the questions whose answers change the plan, name risks and simpler alternatives, and push back if part of the idea seems off. Take as many rounds as the user wants. You're done when you could explain the task to a new engineer without hand-waving.
2. **Write the brief** and ask for a single "go". Do not spawn builders or edit project files before the go.
   ```
   ## Task brief: <name>
   Goal: <what and why, 1–2 sentences>
   Done when: <numbered, checkable criteria: behaviour, tests, what the user will see>
   Constraints: <tech, conventions, performance, compatibility>
   Out of scope: <what we won't do now>
   I'll decide myself: <technical/design choices delegated to me>
   I'll check with you on: <push, deploy, shared-data migrations, paid services, real scope surprises>
   Agent plan: <table: wave · agent · model · why this model · job · files owned>
   Cost: <N agents total; the expensive ones and why they're worth it>
   Delivery: <local branch / PR / preview; how to try it>
   ```
3. **Execute autonomously.** Save it as `BRIEF.md` and run Build → QA → Deliver (below) at the scale the brief says. Skip broad audits; look only at what the task touches. Don't come back for decisions the brief delegated. Stop only for outward actions or a real surprise ("the API doesn't support X; options are A or B").

## Project mode

### Phase 0 — Make the idea clear (nothing spawns yet)

Pull what you can from the conversation and the repo (README, tree, git log: a skim, not a deep read). Check the environment too (`which git gh node python3`, a browser for screenshots), because missing tools change the plan. Then fill the gaps in **one compact round** (AskUserQuestion, 1–4 questions), covering only what you can't infer:

- **Goal & purpose**: what it is and why it exists. Purpose sets the quality bar.
- **Scope of this round**: MVP or full, what's in, what's out.
- **Constraints**: hosting, stack, budget, time.
- **Audience**: who uses it and what they'll judge it on.
- **Autonomy**: by default you decide technical and design matters, and anything outward or hard to reverse needs the user's OK each time.
- **Delivery**: what the user gets ("ready to test", a branch, a PR).

Then **present the plan and wait for approval**: phases, the agent table (agent · model · why · files), cost line, what the user receives, and risks (licensing, missing tools, paid APIs). Keep it short enough to scan, since the user is approving an approach, not reading an essay.

### Phase 1 — Parallel read-only audits

Spawn one auditor per subject **in a single message, in the background**. Pick the subjects that matter for this project, e.g. UI/UX, domain/product design, code quality & deploy-readiness, data correctness, security. Use the auditor template in `references/prompt-templates.md`. Each one writes `reports/<subject>.md` with P0/P1/P2 findings and file:line references, and replies in ≤250 words.

While they run, do useful coordinator work instead of waiting: draft the PLAN.md skeleton and the foundation prompt. Never poll; the completion notification arrives on its own.

### Phase 2 — Spec (you write it)

Synthesize into `PLAN.md`, the single source of truth every builder reads. **Decide; don't relay options.** Include:
- constraints and environment facts ("node is not installed; don't install it")
- behaviour precise enough to test, data shapes, file structure
- what gets deleted, what is out of scope
- file ownership per agent for the build phase
- the done criteria as a numbered checklist (QA and your final check use the same list)
- "agents don't commit, push or install; the coordinator does"

## Build in waves (both modes)

1. **Work on a branch.** Create `orch/<job>` (or the name the brief gives). Never build on main.
2. **Foundation first, alone.** Whatever everything else depends on (data model, core logic, module structure, test harness) goes to one strong agent. It also writes `reports/api.md`, an API contract, so later agents reuse its modules instead of reimplementing them.
3. **Then parallel builders.** Split by file ownership:
   - Disjoint files → run them in parallel in the same checkout, telling each agent who is editing what.
   - Files that might overlap → give each builder `isolation: "worktree"` and merge the worktrees yourself afterwards, one at a time, running the tests after each merge.
   - Tightly coupled work (a feature spanning logic + UI + its tests) → **one** agent. Splitting it costs more in merge pain than it saves.
   - Small independent side-work (README, icons, scripts, 404 page) runs alongside anything.
4. **Builders verify their own work** (run tests, screenshot and actually look at the UI) and may spawn a cheaper reviewer subagent to check their diff before reporting. Suggest that for any non-trivial change.
5. **Builders reply in the fixed format** from the template: `STATUS: done | partial | blocked`, files changed, test result line, screenshots, deviations, questions. Subagents never ask the user anything; if blocked, they stop and report it to you.
6. **After each wave:** run the tests yourself, look at a screenshot or two, skim the diff, **commit a local checkpoint**, update STATUS.md. Checkpoints make interruptions and bad waves cheap.

### Fresh agent or fork?

- **Fresh agent + written prompt** (default): for well-specified work. The prompt and PLAN.md are the whole context, which keeps the agent focused and makes the work reproducible.
- **Fork** (`subagent_type: "fork"`): when the job depends on nuance from your conversation with the user that would be lossy to write down, e.g. "draft the copy in the tone we discussed". A fork inherits your context and always runs on your model, so it costs more. Use it sparingly.

### When an agent fails or deviates

- Wrong but salvageable → **SendMessage the same agent** with the concrete problem (failing test output, the spec line it missed). It keeps its context; a new agent would start over.
- Fails a second time on the same thing → take it over yourself or re-scope. If that changes what the user gets, tell them.
- Deviates with sound reasoning → accept it, note it in STATUS.md, and mention it at delivery.
- Never read an agent's transcript or output file. Use its summary, and open its report only when a decision needs the detail.

## QA

A separate QA agent (never the builder that wrote the code) works from the done-criteria checklist plus: core flows end-to-end, persistence/reload, edge cases and invalid input, deployment conditions (sub-path hosting, prod build), console errors, and a short bug-focused code review. It fixes bugs it's confident about (adding a test where logic changed) and lists the rest as open issues with reasons. Its report marks each done criterion **pass / fail / not verifiable** with evidence.

## Verify and deliver

Don't hand over on the strength of reports. Re-run the tests, view key screenshots, read the full diff against the starting point. Subagents sometimes add unrequested things: copied branding or catchphrases, debug flags left on, stray files, new dependencies. Fix small things yourself, then commit.

Deliver in this order, briefly:
1. **How to try it** (one command or URL).
2. **Done criteria → evidence**: each criterion, pass/fail, and how you know.
3. **What changed**, grouped and outcome-first.
4. **Not verified** (e.g. "not tested on a real phone") and open issues.
5. **Deviations** from the brief and why.
6. **Next outward step, as a question**: "Want me to push the branch and open a PR?"

If the job surfaced durable facts about the user or project (preferences, environment quirks, decisions), offer to save them to memory.

## Picking the model per agent

Match the model to how far a mistake would spread. In every plan you show the user, put a short reason next to each model; they're approving a cost/quality trade-off, and a bare model name doesn't tell them what they're trading.

| Role | Model | Why |
|---|---|---|
| Mechanical checks: data verification, inventories, lookups, link checks | haiku | Clear rules; volume over judgment |
| Audits, QA, reviews, docs/README, small isolated features | sonnet | Good judgment at moderate cost |
| Foundation/architecture, core logic, main UI build, tricky migrations, anything others build on | opus, or the strongest available | Errors here propagate to every later agent |
| Reviewer spawned by a builder | sonnet | An independent second look, cheaply |

- Use `general-purpose` for any agent that must write a file, including report-only auditors. `Explore` is read-only and can't write reports, so use it only for quick lookups whose answer fits in its reply.
- Set `effort` on an agent only when the user, CLAUDE.md, or memory asks for a specific effort level.

## Gates: always ask first

Push, merge, opening a PR, deploying, publishing, changing hosting or repo settings, migrations on shared data, sending messages, paid API usage, deleting anything remote. Approval covers the action it was given for, not the next one. Local commits on the work branch need no approval. Restarting a user's running server or process does need it.

## When things push back

- **Permission or safety denial**: don't route around it, and never ask a subagent to do what you were denied. Adapt (no Node allowed → run JS tests in a headless browser) and tell the user what changed.
- **Subjective follow-up** ("isn't it too easy?"): measure before changing. A quick simulation, benchmark or script beats opinion and often overturns the first instinct. Share the numbers and their limits, then propose.
- **Interrupted session**: read STATUS.md and `git status`, then resume unfinished agents with SendMessage ("you were interrupted; X exists, Y is missing; check for half-written files, then finish"). Spawn a fresh agent only if the old id is gone.

## Talking to the user between phases

Keep it to a few lines: what finished, one or two notable findings, what's running now. Don't report results of agents that are still running, and never guess what they'll find.

See `references/prompt-templates.md` for the auditor, scout, foundation, builder, reviewer, QA and resume prompts.
