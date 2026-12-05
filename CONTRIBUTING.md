# Contributing

This document tells you how work on the kernel is done. It applies to humans and to agents. Agents must also read [`AGENTS.md`](AGENTS.md).

## What we develop here

The kernel is a set of clauses for a first charter, and the procedure to bootstrap a fab from them. It is our best attempt to bootstrap a factory in a healthy state. It has no authority over a fab. Each fab has its own charter, and the owner of the fab decides what goes in it.

We change the guidance when evidence shows a better starting point.

### Clauses

A clause is the smallest unit of a charter. Each clause has a topic, a strength, and a reason. A recommended clause or a default clause also has a value. An open clause has no value until the owner gives one.

| Strength | Meaning | What bootstrap does |
|---|---|---|
| **Recommended** | We think that the value is important for a healthy fab. | Copies the clause into the charter. If the owner wants to change it, explains the reason first. |
| **Default** | A reasonable starting value, with no strong reason to prefer it. | Copies the clause into the charter. The owner can change it freely. |
| **Open** | No principled value exists without the owner's context. | Asks the owner, and records the answer in the charter. |

The owner can change every clause.

Before you add a clause, ask:

1. **Could a reasonable person decide this differently?** If yes, the clause is probably default or open, not recommended.
2. **Will this probably be different in six months?** If yes, make the clause open, or make the value something that a fab discovers.
3. **Can we state a strong reason?** If not, the clause is not recommended.

If you are not sure, choose the weaker strength.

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

## Conventions

- **Evergreen.** Each file states the permanent truth, as far as we can tell: how things are and will be. This applies to documents, code, and code comments. There are no exceptions.
  - Write in the present tense.
  - Do not write status notes, dates, or words such as "currently", "for now", "new", "planned", or "not yet".
  - Do not add TODO comments, changelogs, decision logs, ADRs, `old/` directories, or "superseded" documents.
  - When text is no longer true, correct it or delete it. History is in git.
  - Records that belong to a time go in issues: decisions, plans, status, trial results. When the files describe something that does not work yet, an issue records the gap.
- In the kernel, each clause states its reason next to it, in the present tense.
- In `kernel/`, use markdown. For structured data, use markdown with frontmatter.
- Write in the style of ASD-STE100 Simplified Technical English: short sentences, active voice, and one term for one concept.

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
| `friction` | A friction report: friction blocked a solution that seemed better. Include the gate, the blocked solution, the reason, and what was done instead. |
| `spec-gap` | Part of the kernel is unclear, contradictory, or incomplete. |
| `policy` | A change to a clause about gates, risk, or trust, in either direction. |
| `decision` | A question that the owner of this repository must decide. |
| `tooling` | Work on `tools/` or on repository setup. |

## Review

- All changes are welcome. This includes changes that make a clause weaker or a gate less strict. A gate that is too strict causes agents to work around it, and workarounds cause as much damage as weak gates.
- Changes are judged on evidence. A pull request that changes a clause about gates, risk, or trust must show:
  - the data: friction reports, trial results, or escaped defects
  - the risk that the change adds
  - why a narrower change is not sufficient
- The owner of this repository reviews each change to `kernel/` carefully.

## Terms

| Term | Meaning |
|---|---|
| fab | One instance of the software factory. |
| owner | The person who owns a fab and makes its decisions. |
| charter | The principles and decisions of one fab. The owner controls it. It lives in the fab, and it is the main source of trust in the fab. |
| kernel | The contents of `kernel/`: a first charter, and the procedure to bootstrap a fab from it. |
| clause | The smallest unit of a charter: a topic, a value, and a reason. Each clause also has a strength, and it can have indicators. The value states the intention of the clause precisely. It can be abstract. |
| strength | How strongly the kernel recommends a clause. There are three strengths. **Recommended:** we think that the value is important for a healthy fab; the owner can change it after bootstrap explains the reason. **Default:** a reasonable starting value; the owner can change it freely. **Open:** no principled value exists without the owner's context, so the clause has no value until the owner decides. |
| indicator | A concrete signal that usually agrees with the value of a clause. It is evidence, not the definition. When an indicator and the value disagree, the value wins. |
| friction | The cost that a check or an approval adds to a change. Friction in the right place gives a better result. Friction in the wrong place makes agents work around it. |
| gate | A check that a change must pass, for example tests, lint, or a review. Each gate adds friction. |
| friction report | A record of a case where friction blocked a solution that seemed better. |
| trust level | The level of approval, and so of friction, that a change to a part of a fab needs. |
| protected path | A part of a fab at the highest trust level, for example the charter. |
| kernel tracking | A fab's choice to receive kernel changes as proposals for the clauses in its charter. |
| slot | A position in a fab for one job, for example the store or the gates. |
| component | An implementation that fills a slot and obeys the slot's contract. |
| lane | One way to run an agent: an agent harness, its authentication, a model, and an effort level. |
| production instance | A fab that does real work. |
| trial instance | A temporary fab that tests a kernel version. It works only on scratch projects. |
