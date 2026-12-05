# Contributing

This document tells you how work on the kernel is done. It applies to humans and to agents. Agents must also read [`AGENTS.md`](AGENTS.md).

## Layout

| Path | Purpose | Rules |
|---|---|---|
| `kernel/` | The kernel. This is the product. | Markdown only, plus acceptance tests that the owner approved. Portable. Fabs read it at a pinned commit. |
| `tools/` | Tools for work on the kernel, for example the trial harness. | Any language, tool, or service. Never part of the kernel contract. |
| `.github/` | Issue templates and repository configuration. | GitHub-specific. |
| `README.md` | Overview of the project. | For readers who are new to the project. |
| `CONTRIBUTING.md` | This document. | Applies to work on the kernel, not to fabs. |
| `AGENTS.md` | Additional context and rules for agents. | Applies to work on the kernel, not to fabs. |

### What belongs in the kernel

Before you add a rule, a value, or a default to `kernel/`, ask two questions:

1. **Could a reasonable person decide this differently?** If yes, it is a personal choice, not a kernel rule. The kernel can only define the question, and the mechanism that records the answer.
2. **Will this probably be different in six months?** If yes, it does not belong in the kernel. A fab discovers it or asks for it.

This goal is hard to reach completely. So the kernel marks each rule as one of two kinds:

- **Invariant:** the same for every fab. A fab must obey it.
- **Default:** an opinion that applies only when the owner's choices do not override it.

If you are not sure which kind a rule is, make it a default.

### Rules for `kernel/`

- The kernel must be portable. It can assume only these four things:
  1. files on a filesystem
  2. disk read and write
  3. version control with atomic commits and revert
  4. command execution
- The kernel must not name specific tools, agent harnesses, or services. A fab discovers what is available and records its choices.
- Fabs track changes in `kernel/` only. A change outside `kernel/` never causes work in a fab.
- An agent starts a bootstrap from one prompt that contains the URL of `kernel/KERNEL.md` (see the README). `KERNEL.md` must therefore tell the agent how to get the kernel, which commit to record, and to use only the `kernel/` directory. Otherwise the agent can mistake these documents or the tools for rules that apply to it.

## Workflow

1. Work starts from an issue. A small, clear fix can go directly to a pull request.
2. Make each change on a branch. Keep one topic in each pull request.
3. Each pull request explains the change. Where it is relevant, the pull request gives evidence, for example trial results or friction reports.
4. Only the owner merges into `main`. Agents and fabs can open issues and pull requests. They never merge.
5. Use squash merges. Then each kernel change is one commit, and fabs can pin and compare commits cleanly.

Production fabs follow `main`. Kernel development occurs on branches. A trial fab can follow a branch.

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
| trust root | The parts of the system that the factory cannot change: the kernel and the owner's choices. Only humans change them. |
| choices | One owner's decisions for their fab: tools, values, risk appetite, budget. Human-owned and separate from the kernel. |
| invariant | A kernel rule that is the same for every fab. |
| default | A kernel rule that applies only when the owner's choices do not override it. |
| trial instance | A temporary fab that tests a kernel version. It works only on scratch projects. |
| production instance | The fab that does real work. |
| slot | A position in the factory for one component, for example the store or the gates. |
| component | An implementation that fills a slot and obeys the slot's contract. |
| gate | A check that a change must pass, for example tests, lint, or a review. |
| lane | One way to run an agent: an agent harness, its authentication, a model, and an effort level. |
| friction | A case where a gate or rule blocked a solution that seemed better. |
