# fab-kernel

This repository is the project to develop the **fab kernel**.

**fab** is a software factory. Agents in the factory build and maintain software projects, and they also build and maintain the factory itself. The kernel is the specification that every fab is built from and must obey.

The product of this repository is the `kernel/` directory. All other files are for work on the kernel.

Agents: read [`AGENTS.md`](AGENTS.md).

## The kernel

The kernel is the trust root for each fab instance. A human owns it. It contains:

- principles and hard requirements
- contracts: data shapes and the task state machine
- a specification for each component
- acceptance scenarios, and acceptance tests that the owner approved
- gate policy and risk tiers
- architecture decision records (ADRs)

A fab reads the kernel. A fab never writes to the kernel. A fab can propose changes to the kernel (see [Workflow](#workflow)).

The kernel must be portable. It can assume only these four things:

1. files on a filesystem
2. disk read and write
3. version control with atomic commits and revert
4. command execution

The kernel must not name specific tools, agent harnesses, or services. A fab discovers what is available and records its choices.

## Layout

| Path | Purpose | Rules |
|---|---|---|
| `kernel/` | The kernel. This is the product. | Markdown only, plus acceptance tests that the owner approved. Portable. Fabs read it at a pinned commit. |
| `tools/` | Tools for work on the kernel, for example the trial harness. | Any language, tool, or service. Never part of the kernel contract. |
| `.github/` | Issue templates and repository configuration. | GitHub-specific. |
| `README.md` | This charter. | Applies to work on the kernel, not to fabs. |
| `AGENTS.md` | Instructions for agents that help to develop the kernel. | Applies to work on the kernel, not to fabs. |
| `CLAUDE.md` | Imports `AGENTS.md` for one agent harness. | Contains nothing else. |

Fabs track changes in `kernel/` only. A change outside `kernel/` never causes work in a fab.

To give the kernel to an agent, give it the `kernel/` directory only. Do not give it the full repository. Otherwise the agent can mistake this charter or the tools for rules that apply to it.

## How fabs use the kernel

- **Bootstrap.** An agent reads `kernel/KERNEL.md` and follows `kernel/BOOTSTRAP.md`. It builds a new fab from nothing.
- **Kernel sync.** Each fab records three kernel commits:
  - `born_from`: the commit that the fab was bootstrapped from. This value never changes.
  - `conforms_to`: the last commit for which the fab passed the full kernel acceptance suite.
  - `target`: the commit that the fab works toward.

  When `kernel/` changes, the fab makes conformance tasks. It updates `conforms_to` only when the acceptance suite at `target` passes.
- **Branches.** Production fabs follow `main`. Kernel development occurs on branches. A trial fab can follow a branch.

## Instances

- **Trial instances** test a kernel version: "Can an agent bootstrap a fab from this kernel?" They are temporary. They work only on scratch projects. Each trial gives a report as an issue.
- **The production instance** does real work. A new instance replaces it only after the new instance passes the factory acceptance suite. The old instance stays available for rollback.

## Workflow

1. Work starts from an issue. A small, clear fix can go directly to a pull request.
2. Make each change on a branch. Keep one topic in each pull request.
3. Each pull request explains the change. Where it is relevant, the pull request gives evidence, for example trial results or friction reports.
4. Only the owner merges into `main`. Agents and fabs can open issues and pull requests. They never merge.
5. Use squash merges. Then each kernel change is one commit, and fabs can pin and compare commits cleanly.

## Issues

Trial results, friction reports, and discussion stay in issues. They never go into files.

| Label | Use |
|---|---|
| `kernel` | Work on the contents of `kernel/`. |
| `trial` | Report from a trial bootstrap. Include the kernel commit, the last milestone reached, each block, each spec that the agent misread, and usage. |
| `friction` | A gate or rule blocked a solution that seemed better. Include the gate, the blocked solution, the reason, and what was done instead. |
| `spec-gap` | Part of the kernel is unclear, contradictory, or incomplete. |
| `policy` | A change to gate policy, risk tiers, or trust rules, in either direction. |
| `decision` | A question that the owner must decide. |
| `tooling` | Work on `tools/` or on repository setup. |

## Review

- All changes are welcome. This includes changes that make a gate or policy less strict. A gate that is too strict causes agents to work around it, and workarounds cause as much damage as weak gates.
- Changes are judged on evidence. A pull request that changes policy must show:
  - the data: friction reports, trial results, or escaped defects
  - the risk that the change adds
  - why a narrower change is not sufficient, for example a smaller scope, or an exception that needs a written reason
- The owner reviews each change to `kernel/` carefully. In this repository, human review is intentional. It is the one place where fab does not try to reduce human review.

## Conventions

- `main` contains only current truth. History is in git.
- Do not add changelogs, `old/` directories, or "superseded" documents. Delete text that is no longer true.
- In `kernel/`, use markdown. For structured data, use markdown with frontmatter.
- Write in the style of ASD-STE100 Simplified Technical English: short sentences, active voice, and one term for one concept.

## Terms

| Term | Meaning |
|---|---|
| fab | One instance of the software factory. |
| kernel | The contents of `kernel/`. The specification and trust root for all fabs. |
| trust root | The part of the system that the factory cannot change. Only the owner changes it. |
| slot | A position in the factory for one component, for example the store or the gates. |
| component | An implementation that fills a slot and obeys the slot's contract. |
| gate | A check that a change must pass, for example tests, lint, or a review. |
| lane | One way to run an agent: an agent harness, its authentication, a model, and an effort level. |
| friction | A case where a gate or rule blocked a solution that seemed better. |

## Tools

There are no tools yet. Each tool in `tools/` is listed here when it is added.
