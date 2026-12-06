# orchestrate-agents

A [Claude Code](https://claude.com/claude-code) skill that turns Claude into a **head agent**: it gets the goal clear with you, writes a plan or task brief, then runs the work with subagents (a model picked per agent, with a reason), verifies the result itself, and asks before anything outward-facing like push, deploy or PR.

## Install

```sh
git clone https://github.com/Fuhrey/orchestrate-agents.git
cd orchestrate-agents && ./install.sh   # symlinks into ~/.claude/skills/orchestrate-agents
```

Then just ask Claude Code things like "spawn agents to rebuild this", "let's discuss it first and then you run it", or "use an agent team".

## How it works

| Scale | When | What happens |
|---|---|---|
| Inline | Small, contained change | No agents. Claude does it and says why. |
| Task mode | One feature or change | Discuss → written brief → you say "go" → scout/builders/QA run autonomously |
| Project mode | Audit/rebuild a whole project | Clarify → parallel read-only audits → spec → build waves → QA → verify → deliver |

Core ideas:
- **Clear before spawn**: nothing spawns until the goal, done criteria and autonomy are agreed.
- **Files, not transcripts**: agents write reports to disk and reply in a few lines, so the head agent's context stays clean.
- **Status ledger** (`STATUS.md`): survives interruptions and context compaction, and stores agent ids so interrupted agents get resumed instead of restarted.
- **Safe parallelism**: disjoint files, or `worktree` isolation with the head agent merging.
- **Verify, then deliver**: every done criterion is mapped to evidence.
- **Gated outward actions**: push, PR, deploy, migrations and paid APIs always need your OK.

Prompt templates for every role are in [`references/prompt-templates.md`](references/prompt-templates.md).

## Evals

`evals/` has cases in the `claude plugin eval` format: vague project requests, a migration, a task-mode feature, a too-small task (no over-spawning), and resuming after an interruption.

## Versions

See [CHANGELOG.md](CHANGELOG.md). `v1.0.0` is the original skill; `v2.0.0` is the refined one.
