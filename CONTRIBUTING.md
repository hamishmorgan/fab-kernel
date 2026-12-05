# Contributing

How work on the kernel is done, for humans and agents. Agents also read [`AGENTS.md`](AGENTS.md).

## What we develop

The kernel: a first charter, and the procedure to bootstrap a fab from it. The kernel has no authority over a fab. The owner of each fab controls its charter. We change the kernel when evidence shows a better starting point.

### Clauses

A clause is the smallest unit of a charter. It has:

- a **topic**
- a **value**: what the clause states. The value is precise, but it can be abstract.
- a **reason**
- a **strength**: recommended, default, or open
- optional **indicators**: concrete signals that usually agree with the value. Gates check indicators, and judgement applies the value. When they disagree, the value wins, and the disagreement is a friction report.

| Strength | Meaning | What bootstrap does |
|---|---|---|
| Recommended | The value matters for a healthy fab. | Copies the clause. Explains the reason before the owner changes it. |
| Default | The value is a reasonable start. | Copies the clause. |
| Open | No good value exists without the owner's context. | Asks the owner. |

The owner can change every clause. Use the weakest strength that fits:

1. If a reasonable person could decide differently, the clause is not recommended.
2. If the value will probably change within six months, the clause is open, or the fab discovers the value.
3. If there is no strong reason, the clause is not recommended.

## Layout

| Path | Purpose | Rules |
|---|---|---|
| `kernel/` | The kernel. This is the product. | Markdown only. Portable. |
| `tools/` | Tools for work on the kernel, for example the trial harness. | Any tool or service. Not part of the kernel. |
| `.github/` | Issue templates and repository settings. | Not part of the kernel. |
| `*.md` in the root | Documents for work on the kernel. | Not part of the kernel. |

### Rules for `kernel/`

- Bootstrap must work with only four things: files, disk read and write, version control with atomic commits and revert, and command execution. These are requirements of bootstrap, not rules for a fab.
- Name no specific tool, agent harness, or service. A fab discovers what is available, and the owner chooses.
- A bootstrap starts from one prompt that contains the URL of `kernel/KERNEL.md`. So `KERNEL.md` tells the agent how to get the kernel, which commit to record, and to ignore everything outside `kernel/`.
- Fabs that track the kernel read only `kernel/`.

## Conventions

- **Evergreen.** Every file, including code and comments, states how things are, as far as we can tell. There are no exceptions.
  - Use the present tense. Do not write status notes, dates, or words such as "currently", "for now", "new", "planned", or "not yet".
  - Do not write TODO comments, changelogs, decision logs, ADRs, or superseded documents. Correct or delete text that is no longer true. Git keeps the history.
  - Anything that belongs to a time goes in an issue: decisions, plans, status, and trial results. If the files describe something that does not work yet, an issue records the gap.
- **Clear, correct, and concise.** Write only what is important, and write it once. Each statement has one reading. Precise means correct, not concrete: "seniority is the largest scope that a person can be accountable for" is abstract but precise. A vague statement has more than one reading, and it is never acceptable.
- **Broad first, and define before use.** In every document, section, list, and table, and in code, put the broadest and most important concepts first. Refer only to concepts that the reader already knows. A plain introduction at first use is sufficient. A table of terms can be at the end, in the same order.
- **One term for each concept, and one concept for each term.** Use the terms below. Add a new term in the pull request that first uses it.
- **Simplified Technical English.** Use short sentences and the active voice.
- **Markdown in `kernel/`.** Use frontmatter for structured data.

## Workflow

1. Start from an issue. A small, clear fix can go directly to a pull request.
2. Keep one topic in each branch and pull request.
3. Explain the change, with evidence where it is relevant, for example trial results or friction reports.
4. Only the owner of this repository merges. Agents and fabs open issues and pull requests. They never merge.
5. Use squash merges, so that each kernel change is one commit.

Fabs that track the kernel follow `main`. A trial fab can follow a branch.

## Issues

Closed `decision` issues are the decision log.

| Label | Use |
|---|---|
| `kernel` | Work on `kernel/`. |
| `trial` | A trial report: the kernel commit, the last milestone reached, blocks, misread parts of the kernel, and usage. |
| `friction` | A friction report: the gate, the blocked solution, why it seemed better, and what was done instead. |
| `spec-gap` | Part of the kernel is unclear, contradictory, or incomplete. |
| `policy` | A change to a clause about gates, risk, or trust, in either direction. |
| `decision` | A question for the owner of this repository. |
| `tooling` | Work on `tools/` or on repository setup. |

## Review

- All changes are welcome, including changes that weaken a clause or a gate. A gate that is too strict makes agents work around it, and that does as much damage as a weak gate.
- Changes are judged on evidence. A change to a clause about gates, risk, or trust shows the data (friction reports, trial results, or escaped defects), the risk that it adds, and why a narrower change is not sufficient.

## Terms

| Term | Meaning |
|---|---|
| fab | One instance of the software factory. |
| owner | The person who owns a fab and makes its decisions. |
| charter | The principles and decisions of one fab. It lives in the fab, the owner controls it, and it is the main source of trust in the fab. |
| kernel | The contents of `kernel/`: a first charter, and the bootstrap procedure. |
| clause | The smallest unit of a charter. See [Clauses](#clauses). |
| strength | Recommended, default, or open. See [Clauses](#clauses). |
| indicator | A concrete signal that usually agrees with the value of a clause. It is evidence only. |
| friction | The cost that a check or an approval adds to a change. |
| gate | A check that a change must pass, for example tests, lint, or a review. |
| friction report | A record of friction that blocked a solution that seemed better. |
| trust level | How much approval a change to a part of a fab needs. |
| protected path | A part of a fab at the highest trust level, for example the charter. |
| kernel tracking | A fab's option to receive kernel changes as proposals for its charter. |
| slot | A position in a fab for one job, for example the store or the gates. |
| component | An implementation that fills a slot and obeys the slot's contract. |
| lane | One way to run an agent: an agent harness, its authentication, a model, and an effort level. |
| production instance | A fab that does real work. |
| trial instance | A temporary fab that tests a kernel version, on scratch projects only. |
