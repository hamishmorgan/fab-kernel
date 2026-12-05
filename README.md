# fab-kernel

The specification for **fab**: a software factory that builds itself.

## Why

Coding agents can now write most code. The limit has moved to three other places: review, verification, and cost.

Most software factory tools have the same three problems:

- **They do too much in one tool.** You cannot replace one part without the rest.
- **They need a human to review each change in detail.** The factory can go only as fast as its reviewer.
- **They assume one vendor, one agent harness, and a large token budget.**

fab takes the opposite approach to each problem:

- **Small components with one job each**, joined by plain contracts. You can replace each component independently.
- **Strong automatic verification, and a risk estimate for each change.** Humans review only where the risk makes it necessary. The factory earns more trust over time.
- **Portable and economical.** The kernel assumes only files, disk access, version control, and commands. It works with any agent harness, and it is designed to run on flat-price subscriptions.

## What this repository contains

The kernel is a small set of markdown documents. It contains no code.

An agent reads the kernel and builds the factory from nothing. At first, the agent does each job by hand, as the documents describe. Then the factory replaces its manual steps with code, one step at a time. When the factory runs, it maintains itself and your other projects.

## How to use it

> **Status:** early design. The kernel is not complete, and a bootstrap does not work yet. See the [issues](https://github.com/hamishmorgan/fab-kernel/issues).

Start a coding agent in an empty directory, and give it this prompt:

```text
Build a fab in this directory from the kernel at
https://github.com/hamishmorgan/fab-kernel/blob/main/kernel/KERNEL.md
Read that file first and follow it.
```

`KERNEL.md` tells the agent everything else. When the agent needs a decision from you, it stops and asks.

The repository is private at the moment, so the agent must have access to it through your git credentials.

An existing fab updates itself. It finds changes to the kernel and changes itself until it conforms.

## Key concepts

This is a summary. `kernel/KERNEL.md` is the authority.

- **Kernel and trust root.** A human owns the kernel. A fab reads the kernel and can propose changes to it, but a fab never applies them. The fab can rebuild everything else.
- **Self-building.** Each component starts as a manual procedure that an agent follows (L0). Then it becomes a simple script (L1). Then it becomes a full implementation (L2).
- **Gates and risk tiers.** Each change goes through gates: tests, lint, reviews, and more. A risk estimate decides if the change merges automatically or if a human must look at it.
- **Friction.** Agents never work around a gate. They report the problem. Changes that make a gate less strict are welcome when the evidence supports them.
- **Kernel sync.** Each fab records which kernel commit it conforms to. When the kernel changes, the fab changes itself until it passes the new acceptance suite.
- **One fab, many projects.** One fab serves all projects that share the same accounts and trust level. The fab is its own first project.

## Contributing

See [`CONTRIBUTING.md`](CONTRIBUTING.md). Agents: see [`AGENTS.md`](AGENTS.md).
