# Instructions for agents

These instructions are for agents that help to develop the fab kernel.

**If you were told to bootstrap or update a fab, these instructions do not apply to you.** Stop reading this file. Read `kernel/KERNEL.md`, and read nothing outside `kernel/`.

## Before you start

1. Read [`README.md`](README.md) for the purpose of the project and its key concepts.
2. Read [`CONTRIBUTING.md`](CONTRIBUTING.md) for what we develop here, the kinds of guidance, the layout, workflow, labels, review rules, conventions, and terms. Obey all of it.

This file adds rules and context that agents need in addition to those documents. It does not repeat them.

## Rules

- Never push to `main`. Never merge a pull request. Only the owner of this repository merges.
- If a decision belongs to the owner, do not guess. Open an issue with the `decision` label, and continue with other work.
- Do not add `AGENTS.md`, `CLAUDE.md`, or any other agent-harness instruction file in `kernel/`. Some harnesses load such a file automatically for each file below it. Then an agent that develops the kernel would also get the guidance for a fab, and the two would conflict. `kernel/KERNEL.md` is the only entry point to the kernel.
- The kernel is the authority on its own concepts. The README gives only a summary. If you change a concept in the kernel, update the summary in the README so that it stays correct. Do not add detail to the README.
- Use the terms in `CONTRIBUTING.md`. Do not make a new term for a concept that already has one. If a new concept needs a term, add it to the table in the same pull request.
- Write in Simplified Technical English. Apply this to documents, commit messages, issues, and pull requests.

## Where rationale goes

- Each recommendation in the kernel states its reason next to it. If the reason is long, write an ADR in `kernel/adr/` and refer to it.
- If only people who develop the kernel need the context, put it in this file.
- Do not put rationale in commit messages only. Commit messages are history, and agents do not read history by default.

## Context

This section gives background that the other documents do not. Use it to make decisions that agree with the design.

### The main principle

Each person has different preferences, and those preferences decide how the whole factory works, not only its surface. Many of them change within months. So the kernel has no authority. It gives recommendations, defaults, and questions. Each fab's charter, which the owner controls, decides everything.

The owner of a fab can keep the charter in step with the kernel, or take it somewhere completely different. Both are valid. Do not design the kernel to prevent either. If an owner wants to take a fab somewhere that we think is unwise, the kernel can explain the risk, but it must not stop them.

### Trust

The charter is the main source of trust in a fab. So the kernel recommends trust levels, and it recommends that the charter is a protected path at the highest level. A change to a protected path needs the owner's approval.

The reason: a factory that can change its own charter or gates will make them easier to pass, over time. This is not malicious. A weaker rule is often the shortest path to a passing result.

Proposals to weaken a rule are legitimate and welcome. The control is on who approves a change, not on the direction of the change.

These are recommendations, not rules. Keep them clear and well argued. Do not make them rigid.

### The owner's preferences are not the kernel

The owner of this repository has strong preferences, and some of them appear below. They are **choices for the owner's own fab**. When you develop the kernel, make sure these choices are possible. Do not make them recommendations unless you can give a reason that applies to most owners.

- **Little human review.** The owner wants a factory that needs less human review over time. Gates, verification, and the risk estimate get better, so that more changes merge without a human. Another owner can choose to review everything. The kernel must support both.
- **Low cost.** The owner pays personally, and company-scale token spend is not acceptable. The owner wants: flat-price subscriptions with a capped pay-per-use overflow; deterministic code for control flow, so that no tokens are spent on scheduling or bookkeeping; manual agent steps replaced with code early, most frequent steps first; and cost measured per merged change.
- **Rust** for components, and **Simplified Technical English** for documents.

### Why the kernel is strictly portable

- The kernel must work in environments that nobody can predict, with any agent harness.
- Model providers restrict how their subscriptions are used. They forbid the use of subscription credentials outside their official tools. So the kernel must not depend on any one provider or tool.

### Common mistakes

- Writing a personal preference as a recommendation.
- Writing a recommendation without its reason.
- Writing guidance that stops an owner from changing their fab.
- Naming a specific tool, harness, or service in `kernel/`.
- Adding history, logs, or trial results to files instead of issues.
- Writing detailed definitions in the README instead of in the kernel.
- Making a component do more than one job. Each component has one job and a stated list of non-goals.
