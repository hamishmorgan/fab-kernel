# Instructions for agents

For agents that develop the kernel.

**If you were told to bootstrap or update a fab, this file does not apply to you.** Read `kernel/KERNEL.md`, and nothing outside `kernel/`.

Read [`README.md`](README.md) and [`CONTRIBUTING.md`](CONTRIBUTING.md) first, and obey `CONTRIBUTING.md`. This file adds context and a review rubric.

## Context

### The kernel has no authority

Preferences shape the whole factory, and many of them change within months. So the kernel offers clauses, and each fab's charter decides. An owner can follow the kernel or leave it. Both are valid.

### Trust

A factory that can change its own charter or gates makes them easier to pass over time. This is not malice: a weaker rule is often the shortest path to a pass. So the kernel recommends trust levels, with the charter as a protected path that only the owner can change.

Proposals to weaken a rule are welcome. The control is on who approves a change, not on its direction. Keep these clauses well argued, not rigid.

### Portability

The kernel must work in any environment, with any agent harness. Also, model providers forbid the use of subscription credentials outside their official tools. So the kernel must not depend on one provider or tool.

### The owner's preferences

The owner of this repository has strong preferences. They are choices for the owner's own fab. The kernel makes them possible. It makes them recommended clauses only if a reason applies to most owners.

- **Less human review over time**, as gates and risk estimates improve. Another owner can choose to review everything, and the kernel supports both.
- **Low cost:** flat-price subscriptions with a capped pay-per-use overflow; code, not models, for control flow; agent steps replaced with code early, most frequent first; and cost measured per merged change.
- **Rust** for components, and **Simplified Technical English** for documents.

## Review rubric

A reviewer, human or agent, grades a change against this rubric. Each principle must hold, and no known problem may occur.

### Principles

1. **Owner autonomy.** Nothing stops an owner from changing any part of their fab, or from leaving the kernel. The kernel explains risks. It does not prevent choices.
2. **Weakest sufficient strength.** Each clause has the weakest strength that fits, and states its reason.
3. **Values over proxies.** The value of a clause states its intention. Indicators support the value. They never replace it.
4. **Portable kernel.** `kernel/` names no specific tool, agent harness, or service.
5. **Conventions.** The change obeys the conventions in `CONTRIBUTING.md`.
6. **One authority for each concept.** The kernel defines its concepts. The README only summarises them, and the summary changes in the same pull request as the concept.
7. **One job for each component**, with stated non-goals.
8. **Owner merges.** Agents never push to `main` and never merge. Decisions for the owner go in `decision` issues.

### Known problems

- Anything that the evergreen convention forbids.
- A statement that is not important, or that repeats another statement.
- A vague statement: more than one reading, or an unclear boundary.
- A personal preference written as a recommended clause.
- A clause without a reason, or a clause that says more than one thing.
- A clause value that a measurable proxy replaces.
- Guidance that stops an owner from changing their fab.
- A tool, harness, or service named in `kernel/`.
- A detailed definition in the README.
- Two terms for one concept, or one term for two concepts.
- A concept used before the reader knows it, or a narrow concept before the broad concept that it depends on.
- A component with more than one job.
- An agent instruction file, such as `AGENTS.md` or `CLAUDE.md`, in `kernel/`. Bootstrap copies `kernel/` into each fab, and some harnesses load such files automatically.
- Rationale that exists only in a commit message.

## Nested instruction files

A directory can have its own `AGENTS.md` for rules that apply only to that directory. Keep each rule at the highest directory where it applies. `kernel/` is the exception (see Known problems).
