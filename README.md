# fab-kernel

The kernel for **fab**, a software factory that builds itself. The kernel is the starting point for each new fab.

## Why

Everyone who builds with agents makes different choices: which agents and models, which tracker, how much to review, what good code means, and how much to spend. These choices are not cosmetic. They decide how the whole factory works. And many of them will be different in six months.

So the kernel does not make those choices for you. It is our best attempt at a healthy starting point: a first charter, made of clauses. Some clauses we recommend, some are sensible defaults, and some are open questions that only you can answer. The factory asks you the open questions, writes your answers into its own charter, and builds itself to fit.

From then on, the charter is yours. You can keep it in step with the kernel, or take it somewhere completely different. Both are valid.

## What this repository contains

The kernel is a small set of markdown documents. It contains no code.

An agent reads the kernel and builds the factory. It starts with the agent setup that you already have: one agent in one session, or your own tools and workers. Over time, the factory takes over that work, one step at a time, and replaces agent steps with code. When the factory runs, it maintains itself and your other projects.

## How to use it

Start a coding agent in an empty directory, and give it this prompt:

```text
Build a fab in this directory from the kernel at
https://github.com/hamishmorgan/fab-kernel/blob/main/kernel/KERNEL.md
Read that file first and follow it.
```

`KERNEL.md` tells the agent everything else. When the agent needs a decision from you, it stops and asks.

The agent needs read access to this repository.

## Key concepts

This is a summary. The kernel itself is the authority.

- **Charter.** Each fab has a charter: the principles and decisions that the fab obeys. Bootstrap makes the first charter from the kernel and your answers. After that, the charter belongs to your fab. It is the main source of trust in the fab.
- **Clauses.** A charter is made of clauses. Each clause has a strength: *recommended* (we think it matters, and we say why), *default* (a reasonable start), or *open* (only you can answer it, so the factory asks you). You can change every clause.
- **Deliberate friction.** A factory works by friction in the right places. Each gate adds friction to a change: tests, lint, reviews, and more. A risk estimate decides where friction is worth its cost. A low-risk change merges automatically, and a high-risk change waits for a human. Clauses in your charter set how much risk can merge without you. Friction in the wrong place makes agents work around it. So agents report it instead, and you can change the clause.
- **Trust levels.** Not all parts of a fab need the same friction. Each part has a trust level, and a change to a part needs approval that matches its level. The charter and the files that protect it are protected paths, at the highest level. Bootstrap helps you protect them.
- **Self-building.** Each job starts with your existing agent setup (L0). Then it becomes a simple script (L1). Then it becomes a full component (L2).
- **Kernel tracking.** A fab can track the kernel. When the kernel changes, the fab proposes matching changes to the clauses in its charter, and you accept or reject each one. A fab can also stop tracking the kernel.
- **One fab, many projects.** One fab can serve many projects. The fab is its own first project.

## Contributing

See [`CONTRIBUTING.md`](CONTRIBUTING.md). Agents: see [`AGENTS.md`](AGENTS.md).
