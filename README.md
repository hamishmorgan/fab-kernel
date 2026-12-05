# fab-kernel

The kernel for **fab**, a software factory that builds itself. The kernel is the starting point for each new fab.

## Why

Everyone who builds with agents makes different choices: which agents and models, which tracker, how much to review, what good code means, and how much to spend. These choices shape the whole factory, and many of them change within months.

So the kernel does not make these choices for you. It gives a first charter, made of clauses. We recommend some clauses, some are defaults, and some are open questions that only you can answer. The factory asks you the open questions, writes your answers into its own charter, and builds itself to fit.

From then on, the charter is yours. You can keep it in step with the kernel, or take it somewhere different.

## What the kernel is

The kernel is a small set of markdown documents, with no code. An agent reads it and builds the factory, starting with the agent setup that you already have. Over time, the factory takes over that work and replaces agent steps with code. Then it maintains itself and your other projects.

## How to use it

Start a coding agent in an empty directory, and give it this prompt:

```text
Build a fab in this directory from the kernel at
https://github.com/hamishmorgan/fab-kernel/blob/main/kernel/KERNEL.md
Read that file first and follow it.
```

The agent needs read access to this repository. When it needs a decision from you, it stops and asks.

## Key concepts

This is a summary. The kernel is the authority.

- **Charter.** The principles and decisions that a fab obeys. Bootstrap writes the first charter from the kernel and your answers. After that, the charter belongs to your fab, and it is the main source of trust in the fab.
- **Clauses.** The parts of a charter. Each clause is *recommended* (we think it matters, and we say why), *default* (a reasonable start), or *open* (you decide). You can change every clause.
- **Deliberate friction.** Gates, such as tests, lint, and reviews, add friction to each change. A risk estimate puts friction where it is worth its cost: low-risk changes merge automatically, and high-risk changes wait for you. Your charter sets the threshold. When friction blocks a better solution, agents report it instead of working around it.
- **Trust levels.** Different parts of a fab get different amounts of friction. The charter and the files that protect it get the most: the kernel recommends that only you can approve changes to them.
- **Self-building.** Each job starts with your existing agent setup, then becomes a script, then a full component.
- **Kernel tracking.** This is optional. When the kernel changes, the fab proposes matching changes to its charter, and you accept or reject each one.
- **One fab, many projects.** The fab is its own first project.

## Contributing

See [`CONTRIBUTING.md`](CONTRIBUTING.md). Agents: see [`AGENTS.md`](AGENTS.md).
