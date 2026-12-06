# Instructions for agents

For agents that develop the kernel.

**If you were told to bootstrap or update a fab, this file does not apply to you.** Read `kernel/KERNEL.md`, and nothing outside `kernel/`.

Read [`README.md`](README.md) and [`CONTRIBUTING.md`](CONTRIBUTING.md) first, and obey `CONTRIBUTING.md`. This file adds context and a review checklist.

## Context

### Trust

The kernel recommends trust levels, and that only the owner approves changes to the charter. The decisions `charter-first`, `trust-levels`, `protected-paths`, `merges-without-owner`, `protection-mechanism`, and `change-proposals` in [`kernel/charter/`](kernel/charter/README.md) give the reasons. Keep the reasons there, and not here.

### Portability

The kernel must work with any agent harness that has the capabilities in the requirements of `kernel/KERNEL.md`, and it must not depend on one provider. Providers set their own rules for their tools, and these rules change.

### The maintainer's preferences

The maintainer has strong preferences. They are choices for the maintainer's own fab, not kernel decisions. The kernel must make them possible. A preference becomes a made decision in the kernel only if it meets the rules for kernel decisions in `CONTRIBUTING.md`.

- **Less human review over time**, as gates and risk estimates improve. Another owner can review every change, and the kernel must support that too.
- **Low cost.** Flat-price subscriptions, with a capped pay-per-use overflow. Code, not models, for control flow. Agent steps replaced with code early, most frequent first. Cost measured per merged change.
- **Rust** for components, and **Simplified Technical English** for documents.

## Review checklist

A reviewer, human or agent, answers each question for a change. Each answer must be yes.

1. **Owner autonomy.** Can an owner still change any part of their fab, and leave the kernel? Where the kernel thinks a choice is unwise, does it explain the risk instead of preventing the choice?
2. **Open or made.** Is each kernel decision open if a good value depends on the owner, made only if a strong reason that applies to most owners supports one value, and absent from the kernel otherwise?
3. **Values over proxies.** Does each decision value state its intention, with indicators only as evidence?
4. **Kernel rules.** Does `kernel/` obey the rules for `kernel/` in `CONTRIBUTING.md`?
5. **Conventions.** Does the change obey the conventions in `CONTRIBUTING.md`?
6. **One authority.** Does the README only summarise concepts, and does the summary change in the same pull request as the concept?
7. **One job.** Does each component have one job and stated non-goals?
8. **Rationale in files.** Is each reason in a file, and not only in a commit message?
9. **Maintainer merges.** Did agents leave pushes to `main` and merges to the maintainer, and put questions for the maintainer in `maintainer` issues?

## Nested instruction files

A directory can have its own `AGENTS.md` for rules that apply only to that directory. Keep each rule at the highest directory where it applies. `kernel/` is the exception: see the rules for `kernel/` in `CONTRIBUTING.md`.
