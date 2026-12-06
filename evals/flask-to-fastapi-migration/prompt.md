---
tags: [skill-creator]
max_turns: 30
timeout_seconds: 900
allowed_tools: [Read, Glob, Grep, Skill, Write, Edit, Bash]
---

We're migrating our internal Flask API (~40 endpoints, Postgres via SQLAlchemy, JWT auth, pytest suite with ~300 tests) to FastAPI. I want you to run this with subagents so your own context stays clean: first audit endpoints, auth and test coverage in parallel, then propose the migration plan. Pick the right model for each agent. Nothing gets deployed and nothing gets pushed without me. Give me the plan first.
