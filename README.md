# fab-kernel

The specification for **fab**: a software factory that builds itself.

## Why

Everyone who builds with agents makes different choices: which agents and models, which tracker, how much to review, what good code means, and how much to spend. These choices are not cosmetic. They decide how the whole factory works. And many of them will be different in six months.

So fab does not make those choices. The kernel defines only what any software factory needs, whoever owns it and whenever it runs. Everything else is your decision. The factory asks you, records your answers, and builds itself to fit them. When your answers change, it rebuilds itself to fit again.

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

- **Kernel and choices.** The kernel contains only rules that are the same for everyone. Your choices are separate: the fab asks you for them and records them. The kernel marks each of its rules as an invariant or as a default that your choices can override.
- **Trust root.** Humans own the kernel and your choices. A fab reads both and can propose changes to them, but a fab never applies them. The fab can rebuild everything else.
- **Self-building.** Each component starts as a manual procedure that an agent follows (L0). Then it becomes a simple script (L1). Then it becomes a full implementation (L2).
- **Gates and risk tiers.** Each change goes through gates: tests, lint, reviews, and more. A risk estimate decides if the change merges automatically or if a human must look at it. Your choices set how much risk can merge without you.
- **Friction.** Agents never work around a gate. They report the problem. Changes that make a gate less strict are welcome when the evidence supports them.
- **Kernel sync.** Each fab records which kernel commit it conforms to. When the kernel changes, the fab changes itself until it passes the new acceptance suite.
- **One fab, many projects.** One fab serves all projects that share the same accounts and trust level. The fab is its own first project.

## Contributing

See [`CONTRIBUTING.md`](CONTRIBUTING.md). Agents: see [`AGENTS.md`](AGENTS.md).
