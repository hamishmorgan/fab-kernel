# Decisions

[`KERNEL.md`](KERNEL.md) defines a decision, and open and made decisions. The kernel and each fab use this format.

## Open and made decisions

The sections show whether a decision is open or made, so the file does not record it:

- An open decision has a `Question`, and no `Value`.
- A made decision has a `Value`. When the owner answers an open decision, the decision keeps its `Question`, and gets a `Value`.

An open decision never suggests an answer, because a suggestion biases the owner.

Until the owner answers an open decision, it tells agents: do not choose a value, give the question to the owner.

## Conflicts

If two decisions conflict, an agent does not choose between them. It gives the conflict to the owner, and does not do the work that depends on it. The kernel gives no rule for which decision wins, because such a rule chooses for the owner.

## Files

A charter is a directory, with one file for each decision:

```text
charter/
├── README.md        links to each decision
└── <decision>.md    one decision
```

The charter has no subdirectories, because a category in a path forces a choice that does not matter.

- **One decision in each file.** Each decision then has its own history, its own change proposals, and its own trust level. Also, agents that change different decisions at the same time do not conflict.
- **The identity of a decision is its file name,** without the extension, for example `trust-levels`. The identity matches a fab decision to the kernel decision that it came from. So do not rename or move a decision file. To replace a decision, delete it and add a new decision.
- **A graph, not a list.** The `README.md` of the charter links to each decision once, by its file name, in alphabetical order of file name. The decisions have no other order. Where a decision depends on another decision, or on a file in the fab, its text links to it. Then an agent that reads one decision finds what it depends on.
- **Names.** File names are lowercase words, separated by hyphens, and make sense without a category.

## Decision file

A decision file has no frontmatter. It has these sections, in this order:

| Section | Use | Content |
| --- | --- | --- |
| `# <topic>` | Always | The topic of the decision. |
| `## Question` | Decisions that the owner answers | The question that the owner answers. |
| `## Factors` | Decisions that the owner answers, optional | What the owner considers when they answer. State each factor neutrally. Do not suggest an answer, and do not choose or order the factors to favour one. |
| `## Value` | Each made decision | What the decision states. The value is precise, but it can be abstract. |
| `## Reason` | Always | Why the value is correct. In an open decision in the kernel: why no good value exists without the owner's context. |

## Kernel version

The `README.md` of the charter of a fab has frontmatter with one field, `kernel`: the last kernel version that the fab synced with. [`SYNC.md`](SYNC.md) sets it.

```markdown
---
kernel: <kernel version>
---
```
