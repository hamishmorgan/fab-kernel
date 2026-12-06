# Contributing

How to work on the kernel, for humans and agents. Agents also read [`AGENTS.md`](AGENTS.md).

## What we develop

The kernel: a first charter, and the tasks that build and update a fab. The kernel has no authority over a fab. The owner of each fab controls its charter.

### Decisions

[`kernel/KERNEL.md`](kernel/KERNEL.md) says which decisions the kernel makes, and which it leaves open. [`kernel/DECISIONS.md`](kernel/DECISIONS.md) defines the decision format. When you add a decision to the kernel, also obey these rules:

- If `KERNEL.md` neither makes the decision nor leaves it open, the decision does not belong in the kernel. The fab chooses the value.
- If the value will probably change within six months, leave the decision open. A fact about the environment, such as which agent harnesses are installed, is not a decision: the fab discovers it.

## Layout

| Path | Purpose |
| --- | --- |
| `kernel/` | The kernel. |
| `tools/` | Tools for work on the kernel, for example the checks and the trial harness. |
| `.github/` | Issue templates and repository settings. |
| `.githooks/` | Git hooks, for example the secret check before each commit. |
| `*.md` in the root | Documents for work on the kernel. |
| `LICENSE` | The license of the repository: MIT. |
| Other files in the root | Development tools, with pinned versions in `flake.nix`, and settings for the checks. |

Only `kernel/` is part of the kernel.

### Rules for `kernel/`

- **Less is more.** The kernel is the minimum that grows a working fab: a seed, not a sapling. Specify nothing that does not matter. If you can remove something with no loss of quality, correctness, or completeness, remove it. Some words in the kernel are also prompts for agents, so a change that keeps the meaning can still change what an agent does. Run a trial before you merge a change to `kernel/`.

- Bootstrap needs only the capabilities in the requirements of [`kernel/KERNEL.md`](kernel/KERNEL.md#requirements). These are requirements of bootstrap, not rules for a fab.
- Name no specific tool, agent harness, or service. A fab discovers what is available, and the owner chooses.
- Use markdown only, with frontmatter for structured data.
- Put each task in its own file. A task that includes another task refers to it, and does not repeat its steps. So the tasks can share parts, and each part has one authority.
- Put no agent instruction file, such as `AGENTS.md` or `CLAUDE.md`, in `kernel/`. Bootstrap copies `kernel/` into each fab, and some agent harnesses load such files automatically.
- A bootstrap starts from one prompt that contains the URL of `kernel/KERNEL.md`. So `KERNEL.md` tells the agent to get only the `kernel/` directory, and to record its version. A fab never has the other files of this repository.
- Fabs that track the kernel read only `kernel/`.

## Conventions

- **Evergreen.** Every file, including code and comments, states how things are, as far as we know.
  - Use the present tense. Do not use words that mark status or time, such as "currently", "for now", "planned", or "not yet".
  - Do not keep `TODO` comments, changelogs, logs of choices, or ADRs in files. Correct or delete text that is no longer true. Git keeps the history.
  - Put anything that belongs to a time in an issue: choices, plans, status, and trial results. If the files describe something that does not work, an issue records the gap.
- **Clear, correct, and concise.** Write only what is important, and write it once. Each statement has one reading. Precise means correct, not concrete: "seniority is the largest scope that a person can be accountable for" is abstract but precise. A vague statement has more than one reading. Do not write one.
- **Broad first, and define before use.** In every document, section, list, and table, and in code, put the broadest and most important concepts first. Refer only to concepts that the reader already knows. A plain introduction at first use is sufficient. A table of terms can be at the end of a document, and its rows also go broad first.
- **One term for each concept, and one concept for each term.** Define a core concept once, in [`kernel/KERNEL.md`](kernel/KERNEL.md), or for this repository in [Terms](#terms). Define a specific term once, in the file where it first matters. Do not define a word that has its ordinary meaning.
- **A `README.md` in each directory where a reader can ask "what is all this?".** It says what the directory contains. Instructions and other subjects go in other files.
- **Do not record what a reader can find again by looking**, for example which tools are installed. Such a record becomes wrong when the facts change, and nothing tells the reader.
- **Small files with one subject each.** When several agents change the same tree at the same time, small files rarely conflict, and a long shared file conflicts often.
- **Simplified Technical English.** Use short sentences and the active voice.

## Workflow

1. Start from an issue. A change that does not change meaning, such as a typo fix, can go directly to a pull request.
2. Keep one topic in each branch and pull request.
3. Run `tools/check/all.sh` before you push. [`tools/check/README.md`](tools/check/README.md) describes the checks.
4. Explain the change in the pull request description. Keep the description correct until the merge, because it becomes the commit message.
5. Before you open the pull request, get the review that [`independent-review`](kernel/charter/independent-review.md) describes, of the change and its description. One reviewer does not check every aspect at once, so use at least two reviewers, and give each one lens: one aspect to check, for example the length of the text, or the scope of the kernel. The reviewers work in parallel, to save time. The [review checklist](AGENTS.md#review-checklist) is one lens, and at least one reviewer has it. All the reviewers of one version of the change make one review. A reviewer checks the text that is there, and can miss what a removal lost. So if the change removes text, a reviewer in the same review checks that nothing needed is lost. If a fix removes text, a reviewer in the next review checks this. If no review follows, record the removal with the findings that remain. Put each finding that remains in the pull request description.
6. Only the maintainer merges. Agents and fabs open issues and pull requests. They never merge.
7. Each commit on `main` is a complete, reviewed kernel version, and its message describes the change. The repository allows only squash merges, and the pull request title and description become the commit message.

Each commit on `main` is a kernel version that a fab can use. A trial fab can use a branch.

## Review

- All changes are welcome, including changes that weaken a decision or a gate. The decision [`change-proposals`](kernel/charter/change-proposals.md) gives the reason.
- We judge changes to `kernel/` on evidence: friction reports, trial results, or escaped defects. A change to a decision about gates, risk, or trust also shows the risk that it adds, and why a narrower change is not sufficient.

## Trials

A trial bootstraps a trial fab from one kernel version, with fixed answers for the owner. [`tools/trial/README.md`](tools/trial/README.md) describes how to run one. Each trial gives a `trial` issue.

## Issues

| Label | Use |
| --- | --- |
| `kernel` | Work on `kernel/`. |
| `maintainer` | A question for the maintainer. Closed `maintainer` issues record the choices of the maintainer. This repository is not a fab, so these choices are not charter decisions. |
| `trial` | A trial report: the kernel commit, how far bootstrap got, where it stopped, which parts of the kernel the agent misread, and usage. |
| `friction` | A friction report: the gate, the blocked solution, why it seemed better, and what was done instead. |
| `spec-gap` | Part of the kernel is unclear, contradictory, or incomplete. |
| `policy` | A change to a decision about gates, risk, or trust, in either direction. |
| `tooling` | Work on `tools/` or on repository setup. |

## Terms

[`kernel/KERNEL.md`](kernel/KERNEL.md) defines the core concepts of the kernel. This repository also uses these terms:

| Term | Meaning |
| --- | --- |
| trial fab | A temporary fab that tests one kernel version. |
| maintainer | The owner of this repository. |
