# Instructions for agents

These instructions are for agents that help to develop the fab kernel.

**If you were told to bootstrap or update a fab, these instructions do not apply to you.** Stop reading this file. Read `kernel/KERNEL.md`, and read nothing outside `kernel/`.

## Before you start

1. Read [`README.md`](README.md) for the purpose of the project and its key concepts.
2. Read [`CONTRIBUTING.md`](CONTRIBUTING.md) for the layout, workflow, labels, review rules, conventions, and terms. Obey all of it.

This file adds rules and context that agents need in addition to those documents. It does not repeat them.

## Rules

- Never push to `main`. Never merge a pull request. Only the owner merges.
- If a decision belongs to the owner, do not guess. Open an issue with the `decision` label, and continue with other work.
- Do not add `AGENTS.md`, `CLAUDE.md`, or any other agent-harness instruction file in `kernel/`. Some harnesses load such a file automatically for each file below it. Then an agent that develops the kernel would also get the instructions for a fab, and the two sets of rules would conflict. `kernel/KERNEL.md` is the only entry point to the kernel.
- `kernel/KERNEL.md` is the authority on kernel concepts. The README gives only a summary. If you change a concept in the kernel, update the summary in the README so that it stays correct. Do not add detail to the README.
- Use the terms in `CONTRIBUTING.md`. Do not make a new term for a concept that already has one. If a new concept needs a term, add it to the table in the same pull request.
- Write in Simplified Technical English. Apply this to documents, commit messages, issues, and pull requests.

## Where rationale goes

- If a fab needs to know **why** a rule exists, write an ADR in `kernel/adr/`.
- If only people who develop the kernel need the context, put it in this file.
- Do not put rationale in commit messages only. Commit messages are history, and agents do not read history by default.

## Context

This section gives background that the other documents do not. Use it to make decisions that agree with the design.

### The main principle

Each person has different preferences, and those preferences decide how the whole factory works, not only its surface. Many of them change within months. So the kernel tries to define nothing that a reasonable person would decide differently, and nothing that will probably be different in six months. Use the test in `CONTRIBUTING.md` for each rule that you add.

The owner of this repository has strong preferences, and some of them appear below. They are **the owner's choices for the owner's fab**. They are not kernel rules. When you design the kernel, make sure that these choices are possible, but do not make them mandatory.

### The owner's goals

The owner wants a factory that does not depend on human review. Gates, verification, and the risk estimate must get better over time, so that more changes can merge without a human. The kernel must make this possible. Another owner can choose to review everything, and the kernel must make that possible too.

The kernel itself is an exception: the owner reviews all kernel changes on purpose.

### Why the trust root is separate

A factory that can change its own gates will make them easier to pass, over time. This is not malicious. A weaker gate is often the shortest path to a passing result. So the factory can propose any kernel change but cannot apply one. Proposals to make gates less strict are legitimate and welcome. The control is on who applies a change, not on the direction of the change.

### Why the kernel is strictly portable

- The kernel must work in environments that nobody can predict, with any agent harness.
- Model providers restrict how their subscriptions are used. They forbid the use of subscription credentials outside their official tools. So a fab routes each task to an official agent tool. It does not proxy requests. The kernel must not depend on any one provider or tool.

### Why cost matters

The owner pays for this personally. Factories at companies can spend hundreds of dollars a day on tokens. That is not acceptable for this owner. The kernel must make these choices possible:

- run mainly on flat-price subscriptions, with a capped pay-per-use overflow
- use deterministic code for control flow, not a model, so that no tokens are spent on scheduling, polling, or bookkeeping
- replace manual agent steps with code as early as possible, and start with the most frequent steps
- measure cost per merged change, not cost per run

### Common mistakes

- Putting a personal choice in `kernel/` as an invariant, for example a language, a tool, a review policy, or a budget.
- Naming a specific tool, harness, or service in `kernel/`.
- Adding history, logs, or trial results to files instead of issues.
- Writing detailed definitions in the README instead of in the kernel.
- Making a component do more than one job. Each component has one job and a stated list of non-goals.
