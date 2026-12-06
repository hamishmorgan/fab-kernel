# Clauses

A charter is made of clauses. A clause is the smallest unit of a charter: one principle or one decision. This document defines the clause format. The kernel and each fab use the same format.

## Strengths

Each kernel clause has one of two strengths. The sections of the clause show its strength, so the clause does not record it.

| Strength | Meaning | Sections in the kernel |
| --- | --- | --- |
| Open | A good value depends on the owner's context. | `Question`, and no `Value`. Sync gives the question to the owner. |
| Recommended | A strong reason that applies to most owners supports the value. | `Value`, and no `Question`. |

An open clause never suggests an answer. A suggestion biases the owner. If a strong reason supports one answer for most owners, the clause is recommended.

The owner can answer an open clause later. Until then, the clause has no `Value`, and it tells agents: do not make this decision, give it to the owner.

## Conflicts

If two clauses conflict, an agent does not choose between them. It gives the conflict to the owner, and does not do the work that depends on it. The kernel gives no rule for which clause wins, because such a rule makes a decision for the owner.

## Files

A charter is a directory:

```text
charter/
├── README.md         the areas, in order
└── <area>/
    ├── README.md     what the area covers, and its clauses, in order
    └── <clause>.md   one clause
```

- **One clause in each file.** Each clause then has its own history, its own change proposals, and its own trust level. Also, agents that change different clauses at the same time do not conflict.
- **The identity of a clause is its path in the charter,** without the extension, for example `trust/levels`. The identity links a fab clause to the kernel clause that it came from. So do not rename or move a clause file. To replace a clause, delete it and add a new clause.
- **Order.** The `README.md` of the charter lists the areas, and the `README.md` of each area lists its clauses, broadest and most important first. Sync asks the questions of open clauses in this order.
- **Names.** File and directory names are lowercase words, separated by hyphens. The exception is `README.md`.

## Clause file

A clause file has no frontmatter. It has these sections, in this order:

| Section | Use | Content |
| --- | --- | --- |
| `# <topic>` | Always | The topic of the clause, as the title. |
| `## Question` | Open clauses only | The question that the owner answers. |
| `## Factors` | Open clauses, optional | What the owner considers when they answer. State each factor neutrally. Do not suggest an answer, and do not choose or order the factors to favour one. |
| `## Value` | Each clause, except an open clause that the owner has not answered | What the clause states. The value is precise, but it can be abstract. |
| `## Reason` | Always | Why the value is correct. In an open clause in the kernel: why no good value exists without the owner's context. In a fab, the owner can replace the reason with their own. |
| `## Indicators` | Optional | Concrete signals that usually agree with the value. Gates check indicators, and reviewers apply the value. When an indicator and the value disagree, the value wins, and the gate needs a fix. |

## Templates

The templates use placeholders, not real values, so that they do not suggest an answer.

An open clause in the kernel:

```markdown
# <topic>

## Question

<the question that the owner answers>

## Factors

- <a factor>

## Reason

<why no good value exists without the owner's context>
```

The same clause in a fab, after the owner answers:

```markdown
# <topic>

## Question

<the question that the owner answers>

## Factors

- <a factor>

## Value

<the owner's answer>

## Reason

<the owner's reason>
```

A recommended clause, and a clause that the owner adds, have the same form as the fab clause above, without `## Question` and `## Factors`.

## Kernel version

The `README.md` of the charter of a fab has frontmatter with one field, `kernel`: the last kernel version that the fab synced with. [`SYNC.md`](SYNC.md) sets it.

```markdown
---
kernel: <kernel version>
---
```
