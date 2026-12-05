# Contributing

This document tells you how work on the kernel is done. It applies to humans and to agents. Agents must also read [`AGENTS.md`](AGENTS.md).

## What we develop here

The kernel is a set of recommendations, defaults, and questions. It is our best current attempt to bootstrap a factory in a healthy state. It has no authority over a fab. Each fab has its own charter, and the owner of the fab decides what goes in it.

We change the guidance when evidence shows a better starting point.

### Kinds of guidance

Each item of guidance in the kernel is one of three kinds:

| Kind | Meaning | What bootstrap does |
|---|---|---|
| **Recommendation** | A principle that we think is important for a healthy fab. It always includes the reason. | Adds it to the charter. If the owner wants to change it, explains the reason first. |
| **Default** | A reasonable starting value. No strong reason to prefer it. | Adds it to the charter. The owner can change it freely. |
| **Question** | A decision that has no principled answer without the owner's context. | Asks the owner, and records the answer in the charter. |

The owner can change all of them. Some are more recommended than others.

Before you add guidance, ask:

1. **Could a reasonable person decide this differently?** If yes, it is probably a default or a question, not a recommendation.
2. **Will this probably be different in six months?** If yes, make it a question, or make it something that a fab discovers.
3. **Can we state the reason?** A recommendation without a reason is a default.

If you are not sure, choose the weaker kind.

## Layout

| Path | Purpose | Rules |
|---|---|---|
| `kernel/` | The kernel. This is the product. | Markdown only. Portable. |
| `tools/` | Tools for work on the kernel, for example the trial harness. | Any language, tool, or service. Never part of the kernel. |
| `.github/` | Issue templates and repository configuration. | GitHub-specific. |
| `README.md` | Overview of the project. | For readers who are new to the project. |
| `CONTRIBUTING.md` | This document. | Applies to work on the kernel, not to fabs. |
| `AGENTS.md` | Additional context and rules for agents. | Applies to work on the kernel, not to fabs. |

### Rules for `kernel/`

- The bootstrap procedure must work in any environment that has these four things:
  1. files on a filesystem
  2. disk read and write
  3. version control with atomic commits and revert
  4. command execution

  These are requirements of the bootstrap procedure. They are not rules for the fab after bootstrap.
- The kernel must not name specific tools, agent harnesses, or services. A fab discovers what is available, and the owner chooses.
- Fabs that track the kernel look only at `kernel/`. A change outside `kernel/` never causes work in a fab.
- An agent starts a bootstrap from one prompt that contains the URL of `kernel/KERNEL.md` (see the README). `KERNEL.md` must therefore tell the agent how to get the kernel, which commit to record, and to use only the `kernel/` directory. Otherwise the agent can mistake these documents or the tools for guidance that applies to it.

## Workflow

1. Work starts from an issue. A small, clear fix can go directly to a pull request.
2. Make each change on a branch. Keep one topic in each pull request.
3. Each pull request explains the change. Where it is relevant, the pull request gives evidence, for example trial results or friction reports.
4. Only the owner of this repository merges into `main`. Agents and fabs can open issues and pull requests. They never merge.
5. Use squash merges. Then each kernel change is one commit, and fabs can compare kernel commits cleanly.

Fabs that track the kernel follow `main`. Kernel development occurs on branches. A trial fab can follow a branch.

## Issues

Trial results, friction reports, decisions, plans, and discussion stay in issues. They never go into files. Closed `decision` issues are the decision log.

| Label | Use |
|---|---|
| `kernel` | Work on the contents of `kernel/`. |
| `trial` | Report from a trial bootstrap. Include the kernel commit, the last milestone reached, each block, each part of the kernel that the agent misread, and usage. |
| `friction` | A gate or rule blocked a solution that seemed better. Include the gate, the blocked solution, the reason, and what was done instead. |
| `spec-gap` | Part of the kernel is unclear, contradictory, or incomplete. |
| `policy` | A change to a recommendation or default about gates, risk, or trust, in either direction. |
| `decision` | A question that the owner of this repository must decide. |
| `tooling` | Work on `tools/` or on repository setup. |

## Review

- All changes are welcome. This includes changes that make a recommendation weaker or a gate less strict. A gate that is too strict causes agents to work around it, and workarounds cause as much damage as weak gates.
- Changes are judged on evidence. A pull request that changes a recommendation about gates, risk, or trust must show:
  - the data: friction reports, trial results, or escaped defects
  - the risk that the change adds
  - why a narrower change is not sufficient
- The owner of this repository reviews each change to `kernel/` carefully.

## Conventions

- **Evergreen.** Each file states the permanent truth, as far as we can tell: how things are and will be. This applies to documents, code, and code comments. There are no exceptions.
  - Write in the present tense.
  - Do not write status notes, dates, or words such as "currently", "for now", "new", "planned", or "not yet".
  - Do not add TODO comments, changelogs, decision logs, ADRs, `old/` directories, or "superseded" documents.
  - When text is no longer true, correct it or delete it. History is in git.
  - Records that belong to a time go in issues: decisions, plans, status, trial results. When the files describe something that does not work yet, an issue records the gap.
- In the kernel, each recommendation states its reason next to it, in the present tense.
- In `kernel/`, use markdown. For structured data, use markdown with frontmatter.
- Write in the style of ASD-STE100 Simplified Technical English: short sentences, active voice, and one term for one concept.

## Terms

| Term | Meaning |
|---|---|
| fab | One instance of the software factory. |
| owner | The person who owns a fab and decides what goes in its charter. |
| kernel | The contents of `kernel/`: recommendations, defaults, questions, and the bootstrap procedure. |
| charter | The principles and decisions of one fab. It lives in the fab. It is the main source of trust in the fab. |
| recommendation | Guidance that we think is important, with its reason. The owner can change it. |
| default | A reasonable starting value. The owner can change it freely. |
| question | A decision that the owner must make, because no principled default exists. |
| trust level | The level of approval that a change to a part of a fab needs. |
| protected path | A part of a fab at the highest trust level, for example the charter. |
| kernel tracking | A fab's choice to receive kernel changes as proposals for its charter. |
| trial instance | A temporary fab that tests a kernel version. It works only on scratch projects. |
| production instance | A fab that does real work. |
| slot | A position in the factory for one component, for example the store or the gates. |
| component | An implementation that fills a slot and obeys the slot's contract. |
| gate | A check that a change must pass, for example tests, lint, or a review. |
| lane | One way to run an agent: an agent harness, its authentication, a model, and an effort level. |
| friction | A case where a gate or rule blocked a solution that seemed better. |
