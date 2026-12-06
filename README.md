# fab-kernel

The kernel for **fab**, a software factory that builds itself. Each fab starts from the kernel.

## Why

Everyone who builds with agents makes different choices: which agents and models, which tracker, how much to review, what good code means, and how much to spend. These choices shape the whole fab, and many of them change within months.

So the kernel does not make these choices for you. It gives your fab a first charter, and from then on the charter is yours to change.

## What the kernel is

The kernel is a small set of markdown documents, with no code. An agent reads the kernel and bootstraps a fab: it builds the fab from nothing.

## How to use it

Start a coding agent in an empty directory, and give it this prompt:

```text
Build a fab in this directory from the kernel at
https://github.com/hamishmorgan/fab-kernel/blob/main/kernel/KERNEL.md
Read that file first and follow it.
```

The agent does not wait for you. It proposes the fab as one change for you to review, with each open decision for you to answer.

## Key concepts

This is a summary. The kernel defines these concepts.

- **Self-building.** A fab starts with the agent setup that you already have. Over time, it replaces agent steps with code: each job becomes a script, then a full component. The fab maintains itself and your other projects.
- **Charter.** The decisions that a fab obeys. Bootstrap writes the first charter from the kernel and your answers. After that, the charter belongs to the fab, and it is the main source of trust in the fab.
- **Decisions.** The parts of a charter. Each decision is *open* (you answer it) or *made* (it has a value and a reason). The kernel makes a decision only when a strong reason applies to most owners, and it says why. You can change every decision.
- **Deliberate friction.** Gates, such as tests, lint, and reviews, add friction to each change. The first charter asks for a review of each change after the other gates, by a reviewer that did not make it. Trust levels decide which changes need your approval. When friction blocks a better solution, agents report it instead of working around it.
- **Trust levels.** Different parts of a fab need different levels of approval. The first charter says that changes to the charter, and to the files that protect it, need yours.
- **Kernel tracking.** This is optional. When the kernel changes, the fab proposes matching changes to its charter, and you accept or reject each one.

## Contributing

See [`CONTRIBUTING.md`](CONTRIBUTING.md). Agents: see [`AGENTS.md`](AGENTS.md).

## License

MIT. See [`LICENSE`](LICENSE).
