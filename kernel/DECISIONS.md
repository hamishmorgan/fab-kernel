# Decisions

A charter is a set of decisions. A decision is one topic of a fab, with a value that the fab obeys and the reason for that value. An open decision has no value until the owner answers it. This document defines the decision format. The kernel and each fab use the same format.

## Strengths

Each kernel decision has one of two strengths. The sections of the decision show its strength, so the decision does not record it.

| Strength | Meaning | Sections in the kernel |
| --- | --- | --- |
| Open | A good value depends on the owner's context. | `Question`, and no `Value`. Sync gives the question to the owner. |
| Recommended | A strong reason that applies to most owners supports the value. | `Value`, and no `Question`. |

An open decision never suggests an answer. A suggestion biases the owner. If a strong reason supports one answer for most owners, the decision is recommended.

The owner can answer an open decision later. Until then, the decision has no `Value`, and it tells agents: do not choose a value, give the question to the owner.

## Conflicts

If two decisions conflict, an agent does not choose between them. It gives the conflict to the owner, and does not do the work that depends on it. The kernel gives no rule for which decision wins, because such a rule chooses for the owner.

## Files

A charter is a directory, with one file for each decision:

```text
charter/
├── README.md        the decisions, in order
└── <decision>.md    one decision
```

The charter has no subdirectories. A decision often concerns more than one subject. So a category in its path forces a choice that does not matter. Also, a change of category changes the identity of the decision.

- **One decision in each file.** Each decision then has its own history, its own change proposals, and its own trust level. Also, agents that change different decisions at the same time do not conflict.
- **The identity of a decision is its file name,** without the extension, for example `trust-levels`. The identity links a fab decision to the kernel decision that it came from. So do not rename or move a decision file. To replace a decision, delete it and add a new decision.
- **Order.** The `README.md` of the charter links to each decision once, by its file name, and to no other file in the charter. It lists the decisions, broadest and most important first. Sync gives the questions of open decisions to the owner in this order.
- **Names.** File names are lowercase words, separated by hyphens. A name makes sense without a category, for example `trust-levels` and not `levels`. The exception is `README.md`.

## Decision file

A decision file has no frontmatter. It has these sections, in this order:

| Section | Use | Content |
| --- | --- | --- |
| `# <topic>` | Always | The topic of the decision, as the title. |
| `## Question` | Open decisions only | The question that the owner answers. |
| `## Factors` | Open decisions, optional | What the owner considers when they answer. State each factor neutrally. Do not suggest an answer, and do not choose or order the factors to favour one. |
| `## Value` | Each decision, except an open decision that the owner has not answered | What the decision states. The value is precise, but it can be abstract. |
| `## Reason` | Always | Why the value is correct. In an open decision in the kernel: why no good value exists without the owner's context. In a fab, the owner can replace the reason with their own. |
| `## Indicators` | Optional | Concrete signals that usually agree with the value. Gates check indicators, and reviewers apply the value. When an indicator and the value disagree, the value wins, and the gate needs a fix. |

## Templates

The templates use placeholders, not real values, so that they do not suggest an answer.

An open decision in the kernel:

```markdown
# <topic>

## Question

<the question that the owner answers>

## Factors

- <a factor>

## Reason

<why no good value exists without the owner's context>
```

The same decision in a fab, after the owner answers:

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

A recommended decision, and a decision that the owner adds, have the same form as the fab decision above, without `## Question` and `## Factors`.

## Kernel version

The `README.md` of the charter of a fab has frontmatter with one field, `kernel`: the last kernel version that the fab synced with. [`SYNC.md`](SYNC.md) sets it.

```markdown
---
kernel: <kernel version>
---
```
