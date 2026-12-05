# Clauses

A charter is made of clauses. A clause is the smallest unit of a charter: one principle or one decision. This document defines the clause format. The kernel and each fab use the same format.

## Strengths

Each kernel clause has a strength. The strength tells how strongly the kernel recommends the clause. There are two strengths:

| Strength | Meaning | Effect in a fab |
| --- | --- | --- |
| Open | A good value depends on the owner's context. | Bootstrap asks the owner the question of the clause. The owner can answer later. |
| Recommended | A strong reason that applies to most owners supports the value. | Bootstrap copies the clause. Before the owner changes it, the fab shows the reason. |

An open clause never suggests an answer. A suggestion biases the owner. If a strong reason supports one answer for most owners, the clause is recommended.

The owner can answer an open clause later. Until then, the clause has no value, and the fab asks the owner when it needs the decision.

## Conflicts

If two clauses conflict, an agent does not choose between them. It stops, and asks the owner. The kernel gives no rule for which clause wins, because such a rule makes a decision for the owner.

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
- **Order.** The `README.md` of the charter lists the areas, and the `README.md` of each area lists its clauses, broadest and most important first. Bootstrap asks the questions of open clauses in this order.
- **Names.** File and directory names are lowercase words, separated by hyphens. The exception is `README.md`.

## Clause file

A clause file has frontmatter and a body.

### Frontmatter

| Field | Use | Value |
| --- | --- | --- |
| `strength` | In each clause that came from the kernel | `open` or `recommended` |
| `source` | In a fab, in each clause that came from the kernel | The kernel version that the clause is based on |

A clause that the owner adds to a fab has neither field.

### Body

The body has these sections, in this order:

| Section | Use | Content |
| --- | --- | --- |
| `# <topic>` | Always | The topic of the clause, as the title. |
| `## Question` | Open clauses | The question that the owner answers. |
| `## Factors` | Open clauses, optional | What the owner considers when they answer. State each factor neutrally. Do not suggest an answer, and do not choose or order the factors to favour one. |
| `## Value` | Always, except in an open clause that the owner has not answered | What the clause states. The value is precise, but it can be abstract. |
| `## Reason` | Always | Why the value is correct. In an open clause in the kernel: why no good value exists without the owner's context. In a fab, the owner can replace the reason with their own. |
| `## Indicators` | Optional | Concrete signals that usually agree with the value. Gates check indicators, and reviewers apply the value. When an indicator and the value disagree, the value wins, and the gate needs a fix. |

### Templates

The templates use placeholders, not real values, so that they do not suggest an answer.

An open clause in the kernel:

```markdown
---
strength: open
---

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
---
strength: open
source: <kernel version>
---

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

A recommended clause has the same form as the fab clause above, without `## Question` and `## Factors`. In the kernel, it also has no `source`.

## Kernel tracking

Each fab records the last kernel version that it compared its charter with, in the `kernel` field in the frontmatter of the `README.md` of its charter. If the `README.md` has no frontmatter, the fab adds it. Bootstrap sets the field to the kernel version that it used. In a fab that does not track the kernel, the field stays at that version.

A section of a clause is the owner's in two cases: it is the `Value` or the `Reason` of an open clause, or the owner wrote it. All other sections came from the kernel. The owner changed a clause if a section that came from the kernel differs from the kernel clause at `source`.

When the kernel changes, a fab that tracks the kernel compares the kernel charter at `kernel` with the kernel charter at the new version. For each clause that changed, it makes one proposal:

| Kernel change | Clause in the fab | Proposal |
| --- | --- | --- |
| Clause added | Not applicable | Add the clause. For an open clause, ask its question. |
| Clause changed | Not changed by the owner | Replace the sections that came from the kernel. Keep the owner's sections. If the `Question` or the `Factors` of an open clause changed, ask the owner whether the answer still applies. |
| Clause changed | Changed by the owner | Show the kernel change next to the owner's version. |
| Clause deleted | Present | Delete the clause. If the owner rejects this, the fab keeps the clause as a clause that the owner added: it removes `strength` and `source`. |
| Clause changed or deleted | Deleted by the owner | No proposal. |

If the strength of a clause changed, the proposal shows the kernel change next to the clause in the fab, because the owner's sections can change meaning.

Then the fab sets `kernel` to the new version, so that it does not make the same proposals again. Each proposal stays open until the owner accepts or rejects it. When the owner accepts or rejects a proposal, the fab sets the `source` of the clause to the new version. After a rejection, the clause then differs from the kernel at `source`, so it counts as changed by the owner, and the next kernel change to it does not replace it.

Changes to the `README.md` files and to the order of clauses make no proposals. The `README.md` files are indexes, and the fab keeps its own indexes correct when it adds or deletes a clause. A new area comes with the first clause that is added to it.
