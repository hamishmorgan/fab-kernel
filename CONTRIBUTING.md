# Contributing

How to work on the kernel, for humans and agents. Agents also read [`AGENTS.md`](AGENTS.md).

## What we develop

The kernel: a first charter, and the procedure to bootstrap a fab from it. The kernel has no authority over a fab. The owner of each fab controls its charter.

### Clauses

A clause is the smallest unit of a charter. It has:

- a **topic**
- a **value**: what the clause states. The value is precise, but it can be abstract.
- a **reason**
- a **strength**
- optional **indicators**: concrete signals that usually agree with the value. Gates check indicators, and reviewers apply the value. When an indicator and the value disagree, the value wins, and the gate needs a fix. Report it in an issue.

The strengths, weakest first:

| Strength | Use when | Effect |
| --- | --- | --- |
| Open | A good value depends on the owner's context. | Bootstrap asks the owner. |
| Default | A reasonable value exists, but no strong reason prefers it. | Bootstrap copies the clause. |
| Recommended | A strong reason that applies to most owners supports the value. | Bootstrap copies the clause. Before the owner changes it, the fab shows the reason. |

Choose the weakest strength that fits. If the value will probably change within six months, the clause is open. A fact about the environment, such as which agent harnesses are installed, is not a clause: the fab discovers it.

## Layout

| Path | Purpose |
| --- | --- |
| `kernel/` | The kernel. |
| `tools/` | Tools for work on the kernel, for example the checks and the trial harness. |
| `.github/` | Issue templates and repository settings. |
| `*.md` in the root | Documents for work on the kernel. |
| Other files in the root | Development tools, with pinned versions in `flake.nix`, and settings for the checks. |

Only `kernel/` is part of the kernel.

### Rules for `kernel/`

- Bootstrap needs only four capabilities: files, disk read and write, version control with atomic commits and revert, and command execution. These are requirements of bootstrap, not rules for a fab.
- Name no specific tool, agent harness, or service. A fab discovers what is available, and the owner chooses.
- Use markdown only, with frontmatter for structured data.
- Put no agent instruction file, such as `AGENTS.md` or `CLAUDE.md`, in `kernel/`. Bootstrap copies `kernel/` into each fab, and some agent harnesses load such files automatically.
- A bootstrap starts from one prompt that contains the URL of `kernel/KERNEL.md`. So `KERNEL.md` tells the agent how to get the kernel, which commit to record, and to ignore everything outside `kernel/`.
- Fabs that track the kernel read only `kernel/`.

## Conventions

- **Evergreen.** Every file, including code and comments, states how things are, as far as we know.
  - Use the present tense. Do not use words that mark status or time, such as "currently", "for now", "planned", or "not yet".
  - Do not keep `TODO` comments, changelogs, decision logs, or ADRs in files. Correct or delete text that is no longer true. Git keeps the history.
  - Put anything that belongs to a time in an issue: decisions, plans, status, and trial results. If the files describe something that does not work, an issue records the gap.
- **Clear, correct, and concise.** Write only what is important, and write it once. Each statement has one reading. Precise means correct, not concrete: "seniority is the largest scope that a person can be accountable for" is abstract but precise. A vague statement has more than one reading. Do not write one.
- **Broad first, and define before use.** In every document, section, list, and table, and in code, put the broadest and most important concepts first. Refer only to concepts that the reader already knows. A plain introduction at first use is sufficient. A table of terms can be at the end of a document, and its rows also go broad first.
- **One term for each concept, and one concept for each term.** Use the terms in the table below. Add a term in the pull request that first uses it.
- **Simplified Technical English.** Use short sentences and the active voice.

## Workflow

1. Start from an issue. A change that does not change meaning, such as a typo fix, can go directly to a pull request.
2. Keep one topic in each branch and pull request.
3. Run `tools/check/all.sh` before you push. CI runs the same script. If a tool is missing, the script gets it from the nix development shell in `flake.nix`.
4. Explain the change in the pull request description. Keep the description correct until the merge, because it becomes the commit message.
5. Only the maintainer merges. Agents and fabs open issues and pull requests. They never merge.
6. Each commit on `main` is a complete, reviewed kernel version, and its message describes the change. The repository allows only squash merges, and the pull request title and description become the commit message.

Fabs that track the kernel follow `main`. A trial fab can follow a branch.

## Review

- All changes are welcome, including changes that weaken a clause or a gate. A gate that is too strict makes agents work around it, and that does as much damage as a weak gate.
- We judge changes to `kernel/` on evidence: friction reports, trial results, or escaped defects. A change to a clause about gates, risk, or trust also shows the risk that it adds, and why a narrower change is not sufficient.

## Trials

A trial bootstraps a trial fab from one kernel commit or branch, in an empty directory, with scratch projects only. The trial harness in `tools/` runs trials. Each trial gives a `trial` issue.

## Issues

| Label | Use |
| --- | --- |
| `kernel` | Work on `kernel/`. |
| `decision` | A question for the maintainer. Closed `decision` issues are the decision log. |
| `trial` | A trial report: the kernel commit, how far bootstrap got, where it stopped, which parts of the kernel the agent misread, and usage. |
| `friction` | A friction report: the gate, the blocked solution, why it seemed better, and what was done instead. |
| `spec-gap` | Part of the kernel is unclear, contradictory, or incomplete. |
| `policy` | A change to a clause about gates, risk, or trust, in either direction. |
| `tooling` | Work on `tools/` or on repository setup. |

## Terms

| Term | Meaning |
| --- | --- |
| fab | One instance of the software factory. |
| owner | The person who owns a fab and makes its decisions. |
| charter | The principles and decisions of one fab. It lives in the fab, the owner controls it, and it is the main source of trust in the fab. |
| kernel | The contents of `kernel/`: a first charter, and the bootstrap procedure. |
| bootstrap | The procedure that builds a fab from the kernel. |
| clause | The smallest unit of a charter. See [Clauses](#clauses). |
| strength | Open, default, or recommended. See [Clauses](#clauses). |
| indicator | A concrete signal that usually agrees with the value of a clause. It is evidence only. |
| project | A codebase that a fab builds and maintains. The fab itself is one of its projects. |
| component | A part of a fab that does one job. |
| friction | The cost that a check or an approval adds to a change. |
| gate | A check that a change must pass, for example tests, lint, or a review. |
| friction report | A record of friction that blocked a solution that seemed better. |
| trust level | How much approval a change to a part of a fab needs. |
| protected path | A part of a fab at the highest trust level, for example the charter. |
| kernel tracking | A fab's option to receive kernel changes as proposals for its charter. |
| agent harness | The program that runs an agent and gives it tools. |
| trial fab | A temporary fab that tests one kernel commit or branch. |
| maintainer | The owner of this repository. |
